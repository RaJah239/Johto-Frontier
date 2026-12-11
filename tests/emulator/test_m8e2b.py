"""M8e-2b verification: assembly GF(2) incremental CRC32 oracle and A1 session lifecycle/corruption."""
import random
import struct
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))

from harness import Game
from opening import reach_town
from benchmark_storage import call_measured, store_slot, PC_SLOTS
from test_m8d2 import _run_stub


BODY_LEN = 0x182E  # 6190 bytes ($20..$184d)


def _call_kernel_fn(g, name, *, bc=0, de=0, hl=0, sram_bank=1):
    """Call a Storage Kernel routine in WRAM5 with SRAM enabled & sram_bank selected."""
    bank, addr = g.symbol(name)
    _, rst_bfc = g.symbol("BetterFarCall")
    # Place stub in WRAM0 ($c500, wTilemap tail) so switching rSVBK=5 never unmaps PC!
    stub_addr = 0xC500
    saved_wram0 = bytes(g.gb.memory[stub_addr + i] for i in range(32))
    code = bytes([
        0xF5,                                      # push af
        0x3E, 0x0A, 0xEA, 0x00, 0x00,              # ld a, $0a; ld [$0000], a
        0x3E, sram_bank, 0xEA, 0x00, 0x40,         # ld a, sram_bank; ld [$4000], a
        0x3E, 0x05, 0xE0, 0x70,                    # ld a, 5; ldh [rSVBK], a
        0xF1,                                      # pop af
        0xC7 + rst_bfc, bank, addr & 0xFF, addr >> 8,
        0x3E, 0x01, 0xE0, 0x70,                    # ld a, 1; ldh [rSVBK], a
        0xAF, 0xEA, 0x00, 0x00,                    # xor a; ld [$0000], a
        0xC9,                                      # ret
    ])
    for i, b in enumerate(code):
        g.gb.memory[stub_addr + i] = b
    delay_bank, delay_addr = g.symbol("DelayFrame")
    rf = g.gb.register_file
    res, saved = {}, {}

    def on_delay(_):
        if "done" in res:
            return
        if "started" in res:
            res["done"] = True
            rf.A, rf.F = saved["A"], saved["F"]
            rf.B, rf.C = saved["B"], saved["C"]
            rf.D, rf.E = saved["D"], saved["E"]
            rf.HL = saved["HL"]
            return
        res["started"] = True
        saved["A"], saved["F"] = rf.A, rf.F
        saved["B"], saved["C"] = rf.B, rf.C
        saved["D"], saved["E"] = rf.D, rf.E
        saved["HL"] = rf.HL
        rf.SP -= 2
        g.gb.memory[rf.SP] = delay_addr & 0xFF
        g.gb.memory[rf.SP + 1] = delay_addr >> 8
        rf.B, rf.C = bc >> 8, bc & 0xFF
        rf.D, rf.E = de >> 8, de & 0xFF
        rf.HL = hl
        rf.PC = stub_addr

    g.gb.hook_register(delay_bank, delay_addr, on_delay, None)
    try:
        for _ in range(30):
            g.gb.tick(1, False)
            if "done" in res:
                break
    finally:
        g.gb.hook_deregister(delay_bank, delay_addr)
        for i, b in enumerate(saved_wram0):
            g.gb.memory[stub_addr + i] = b
    assert "done" in res
    return res


def _read_u32(mem, bank, addr):
    if bank is None:
        return int.from_bytes(bytes(mem[addr + i] for i in range(4)), "little")
    return int.from_bytes(bytes(mem[bank, addr + i] for i in range(4)), "little")


def _write_u32(mem, bank, addr, val):
    raw = val.to_bytes(4, "little")
    for i, b in enumerate(raw):
        if bank is None:
            mem[addr + i] = b
        else:
            mem[bank, addr + i] = b


def test_incremental_crc32_assembly_oracle():
    """Verify actual assembly StorageCRC32DraftSpanXor against zlib.crc32 and StorageCRC32."""
    with Game() as g:
        reach_town(g)
        _, wDraftCRC = g.symbol("wStorageDraftCRC")
        _, sTarget = g.symbol("STORAGE_TARGET") if _has(g, "STORAGE_TARGET") else (0, 0xD547)
        _, sCRC = g.symbol("STORAGE_CRC") if _has(g, "STORAGE_CRC") else (0, 0xD542)

        def call_span_xor(offset, length):
            g.gb.memory[5, sTarget] = 1
            _call_kernel_fn(g, "StorageCRC32DraftSpanXor", de=offset, bc=length, sram_bank=1)

        def call_full_crc():
            _call_kernel_fn(g, "StorageCRC32", hl=0xA020, bc=BODY_LEN, sram_bank=1)
            return _read_u32(g.gb.memory, 5, sCRC)

        rng = random.Random(0x8E2B)
        # Test all-0, all-FF, and 20 randomized multi-span/boundary/overlap/cancel cases
        test_bases = [bytes(BODY_LEN), bytes([0xFF] * BODY_LEN), rng.randbytes(BODY_LEN)]
        for base_idx, base in enumerate(test_bases):
            # Write base image body into SRAM bank 1 at $a020..$b84d
            g.gb.memory[1, 0xA020:0xA020 + BODY_LEN] = list(base)
            c_init = zlib.crc32(base) & 0xFFFFFFFF
            assert call_full_crc() == c_init
            _write_u32(g.gb.memory, 5, wDraftCRC, c_init)
            img = bytearray(base)

            spans = [
                (0, 0),            # empty span
                (0, 1),            # offset 0, single byte
                (1, 1),            # offset 1, single byte
                (BODY_LEN - 1, 1), # last protected byte (6189)
                (0, 7),            # Options span 1
                (0xD15 - 0x20, 2), # Options span 2
                (0x132D - 0x20, 888),  # Tower/Factory contiguous span
                (0x132D - 0x20 + 100, 50),  # overlapping span
                (0x132D - 0x20 + 100, 50),  # repeated overwrite of same span
            ]
            if base_idx == 2:
                # Add 8 random disjoint/overlapping spans + full-length replace
                for _ in range(8):
                    off = rng.randint(0, BODY_LEN - 1)
                    ln = rng.randint(1, min(300, BODY_LEN - off))
                    spans.append((off, ln))
                spans.append((0, BODY_LEN))  # max-length replace

            for off, ln in spans:
                call_span_xor(0x20 + off, ln)
                new_bytes = rng.randbytes(ln)
                img[off:off + ln] = new_bytes
                if ln > 0:
                    g.gb.memory[1, 0xA020 + off:0xA020 + off + ln] = list(new_bytes)
                call_span_xor(0x20 + off, ln)
                got = _read_u32(g.gb.memory, 5, wDraftCRC)
                exp = zlib.crc32(img) & 0xFFFFFFFF
                assert got == exp, f"base={base_idx} off={off} ln={ln}: got {got:08x} != {exp:08x}"

            # Verify canceling write restores exact CRC32 and matches assembly StorageCRC32
            assert call_full_crc() == (zlib.crc32(img) & 0xFFFFFFFF)


def test_a1_session_lifecycle_and_corruption_safeguards():
    """Verify A1 session establishment, invalidation, fallback, and non-legitimisation of corruption."""
    with Game() as g:
        reach_town(g)
        _, wMagic = g.symbol("wStorageSessionMagic")
        _, wFlags = g.symbol("wStorageSessionFlags")
        _, wGen = g.symbol("wStorageSessionGen")
        _, wSaveExists = g.symbol("wSaveFileExists")

        # 1. Fresh boot has invalidated session
        assert g.gb.memory[5, wMagic] == 0 and g.gb.memory[5, wMagic + 1] == 0

        # 2. First full save establishes valid session
        call_measured(g, "StorageProdSaveFull")
        g.gb.memory[wSaveExists] = 1
        assert bytes([g.gb.memory[5, wMagic], g.gb.memory[5, wMagic + 1]]) == b"SV"
        assert (g.gb.memory[5, wFlags] & 3) == 3

        # 3. Store 4 PC mons and save so PC pool 0 is non-empty
        template = bytes(g.read("wPartyMon1", 48))
        for i in range(4):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=0)
        call_measured(g, "StorageProdSaveFull")
        assert bytes([g.gb.memory[5, wMagic], g.gb.memory[5, wMagic + 1]]) == b"SV"

        # 4. Warm scoped save skips StorageScanPool completely (0 calls!)
        m = call_measured(g, "StorageProdSaveOptions", watch_names=("StorageScanPool",))
        assert m["StorageScanPool"]["calls"] == 0

        # 5. Stale session generation triggers fallback to full validation (2 StorageScanPool calls)
        g.gb.memory[5, wGen] ^= 0xFF
        m = call_measured(g, "StorageProdSaveOptions", watch_names=("StorageScanPool",))
        assert m["StorageScanPool"]["calls"] == 2
        assert bytes([g.gb.memory[5, wMagic], g.gb.memory[5, wMagic + 1]]) == b"SV"

        # 6. Silent corruption of the active committed image payload (unchanged header) MUST NOT be legitimised:
        #    - StorageSelectSessionFast runs StorageCheckEnvelope on the active bank, catches the corruption,
        #      falls back to full StorageSelectCommittedImage (which selects the intact peer!),
        #      and commits cleanly from the intact peer without legitimising the corrupted byte!
        _, wSessBank = g.symbol("wStorageSessionBank")
        active_bank = g.gb.memory[5, wSessBank]
        active_base = 0xA000 if active_bank == 1 else 0xA600
        orig_byte = g.gb.memory[active_bank, active_base + 0x200]
        g.gb.memory[active_bank, active_base + 0x200] = orig_byte ^ 0x55
        m = call_measured(g, "StorageProdSaveOptions", watch_names=("StorageScanPool",))
        assert m["StorageScanPool"]["calls"] >= 2, "Corrupted active image must trigger full fallback!"
        new_bank = g.gb.memory[5, wSessBank]
        new_base = 0xA000 if new_bank == 1 else 0xA600
        assert g.gb.memory[new_bank, new_base + 0x200] == orig_byte, "Fallback must recover original byte from peer, never legitimise corruption!"
        assert bytes([g.gb.memory[5, wMagic], g.gb.memory[5, wMagic + 1]]) == b"SV"

        # 7. Silent corruption of an allocated PC record (unchanged directory):
        #    - Next warm SaveOptions succeeds (approved delayed detection) WITHOUT recomputing pool CRC/parity
        #    - Subsequent cold load DETECTS and REPAIRS the corrupted PC record via XOR parity!
        slot_num = g.gb.memory[1, 0xB84E]
        pool_bit = g.gb.memory[1, 0xB84E + 20] & 1
        assert 1 <= slot_num <= 174
        pool_bank = 2 + pool_bit
        rec_addr = 0xA000 + (slot_num - 1) * 47 + 5
        orig_pc_byte = g.gb.memory[pool_bank, rec_addr]
        g.gb.memory[pool_bank, rec_addr] = orig_pc_byte ^ 0xAA
        m = call_measured(g, "StorageProdSaveOptions", watch_names=("StorageScanPool",))
        assert m["StorageScanPool"]["calls"] == 0
        # Corrupt byte is still in pool bank (not legitimised into pool CRC/parity!)
        assert g.gb.memory[pool_bank, rec_addr] == (orig_pc_byte ^ 0xAA)
        # Cold load runs full validation, detects Pool CRC mismatch, and COW-repairs via XOR parity!
        m_load = call_measured(g, "StorageProdLoad", watch_names=("StorageRepairAndRecover",))
        assert m_load["StorageRepairAndRecover"]["calls"] == 1, "Cold load must detect PC corruption and invoke parity repair!"
        new_slot = g.gb.memory[1, 0xB84E]
        new_pool_bank = 2 + (g.gb.memory[1, 0xB84E + 20] & 1)
        new_rec_addr = 0xA000 + (new_slot - 1) * 47 + 5
        assert g.gb.memory[new_pool_bank, new_rec_addr] == orig_pc_byte, "Repaired PC record must match original uncorrupted byte!"


def _has(g, name):
    try:
        g.symbol(name)
        return True
    except ValueError:
        return False
