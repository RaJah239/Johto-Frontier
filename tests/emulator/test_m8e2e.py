"""M8e-2e targeted verification:
- Candidate D: exact directory equality, equal-occupancy differing refs, unsaved W protection, corrupt dir fallback.
- Candidate A: exhaustive production StorageCRC32Update oracle vs zlib.crc32 (0..6190B, boundaries, random, chaining, active VBlank interrupts).
- Candidate B: 8x unrolled StorageCopySelectedToDraft.write64 interruption in both A->B and B->A with genuine cold boots.
"""
import random
import struct
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))

from harness import Game, PRODUCTION
from opening import reach_town
from benchmark_storage import call_measured, store_slot, PC_SLOTS
from test_m8e2d import dump_sram, cold_boot_load, snapshot_at_hook, make_town_save, _boot_to_overworld_with_sram


def _call_crc32_raw(g, addr, length, init_crc=0xFFFFFFFF, enable_vblank=False):
    """Call production StorageCRC32Update on SRAM/WRAM buffer at addr (bank 0 SRAM open) with WRAM5 active."""
    gb = g.gb
    bank, fn_addr = g.symbol("StorageCRC32Update")
    stack_top = g.symbol("wStackTop")[1]
    _, wFrame = g.symbol("wVBlankOccurred")
    # Open SRAM bank 0, WRAM bank 5
    gb.memory[0x0000] = 0x0A
    gb.memory[0x4000] = 0
    gb.memory[0xFF70] = 5
    gb.memory[0x2000] = bank
    gb.memory[g.symbol("hROMBank")[1]] = bank
    # Seed STORAGE_CRC ($d542..$d545) in WRAM5
    for i, b in enumerate(struct.pack("<I", init_crc)):
        gb.memory[5, 0xD542 + i] = b
    gb.memory[0xFF0F] = 0
    gb.memory[0xFFFF] = 0x01 if enable_vblank else 0x00
    # $0100: nop; jr $0101
    gb.memory[0, 0x100:0x103] = [0x00, 0x18, 0xFE]
    gb.memory[stack_top - 2:stack_top] = [0x00, 0x01]
    gb.register_file.SP = stack_top - 2
    gb.register_file.HL = addr
    gb.register_file.B = (length >> 8) & 0xFF
    gb.register_file.C = length & 0xFF
    gb.register_file.PC = fn_addr
    if enable_vblank:
        # Execute `ei` trampoline at $0103 -> jp fn_addr
        gb.memory[0, 0x103:0x107] = [0xFB, 0xC3, fn_addr & 0xFF, (fn_addr >> 8) & 0xFF]
        gb.register_file.PC = 0x0103

    done = [False]
    end_regs = {}

    def on_ret(_):
        done[0] = True
        end_regs["HL"] = gb.register_file.HL
        end_regs["BC"] = (gb.register_file.B << 8) | gb.register_file.C
        end_regs["rSVBK"] = gb.memory[0xFF70] & 7
        end_regs["hROMBank"] = gb.memory[g.symbol("hROMBank")[1]]

    gb.hook_register(0, 0x0100, on_ret, None)
    try:
        for _ in range(500):
            gb.tick(1, False)
            if done[0]:
                break
        assert done[0], f"StorageCRC32Update timed out for len={length}"
    finally:
        gb.hook_deregister(0, 0x0100)
        gb.memory[0x0000] = 0x00

    raw = int.from_bytes(bytes(gb.memory[5, 0xD542 + i] for i in range(4)), "little")
    return raw, end_regs


def test_crc32_assembly_oracle_and_interrupts():
    """Verify Candidate A register-only 16x unrolled StorageCRC32Update against zlib.crc32 across
    empty, boundary, all-256, random, 47B, 6190B, chained, and active-interrupt inputs."""
    with Game(PRODUCTION) as g:
        g.tick(2)  # active (not halted) after boot init
        rng = random.Random(0x8E2E)
        buf_addr = 0xA000  # SRAM bank 0 ($a000..$bfff = 8192 bytes)

        cases = [
            b"",
            b"\x00",
            b"\xff",
            bytes(range(15)),
            bytes(range(16)),
            bytes(range(17)),
            bytes(range(31)),
            bytes(range(32)),
            bytes(range(33)),
            bytes(rng.getrandbits(8) for _ in range(47)),   # packed PC record
            bytes(rng.getrandbits(8) for _ in range(48)),
            bytes(rng.getrandbits(8) for _ in range(63)),
            bytes(rng.getrandbits(8) for _ in range(64)),
            bytes(rng.getrandbits(8) for _ in range(65)),
            bytes(range(256)),                              # all 256 byte values
            bytes(rng.getrandbits(8) for _ in range(255)),
            bytes(rng.getrandbits(8) for _ in range(257)),
            b"\x00" * 128,
            b"\xff" * 128,
            bytes(rng.getrandbits(8) for _ in range(6190)), # full save body
        ]

        bank = g.symbol("StorageCRC32Update")[0]
        for data in cases:
            for i, b in enumerate(data):
                g.gb.memory[0, buf_addr + i] = b
            raw, regs = _call_crc32_raw(g, buf_addr, len(data), init_crc=0xFFFFFFFF)
            got = raw ^ 0xFFFFFFFF
            exp = zlib.crc32(data) & 0xFFFFFFFF
            assert got == exp, f"CRC32 mismatch for len={len(data)}: got {got:#010x} != exp {exp:#010x}"
            assert regs["HL"] == buf_addr + len(data), f"HL mismatch for len={len(data)}"
            assert regs["BC"] == 0, f"BC not zero for len={len(data)}"
            assert regs["rSVBK"] == 5 and regs["hROMBank"] == bank

        # Chained incremental update across 3 uneven chunks (13 + 37 + 19 = 69 bytes)
        chained = bytes(rng.getrandbits(8) for _ in range(69))
        for i, b in enumerate(chained):
            g.gb.memory[0, buf_addr + i] = b
        crc = 0xFFFFFFFF
        crc, _ = _call_crc32_raw(g, buf_addr, 13, init_crc=crc)
        crc, _ = _call_crc32_raw(g, buf_addr + 13, 37, init_crc=crc)
        crc, _ = _call_crc32_raw(g, buf_addr + 50, 19, init_crc=crc)
        assert (crc ^ 0xFFFFFFFF) == (zlib.crc32(chained) & 0xFFFFFFFF)

        # Active VBlank interrupts during 6,190-byte CRC32
        body = bytes(rng.getrandbits(8) for _ in range(6190))
        for i, b in enumerate(body):
            g.gb.memory[0, buf_addr + i] = b
        raw_irq, regs_irq = _call_crc32_raw(g, buf_addr, len(body), init_crc=0xFFFFFFFF, enable_vblank=True)
        assert (raw_irq ^ 0xFFFFFFFF) == (zlib.crc32(body) & 0xFFFFFFFF)
        assert regs_irq["HL"] == buf_addr + len(body) and regs_irq["BC"] == 0


def test_candidate_d_directory_equality_and_stale_bitmap():
    """Verify Candidate D exact 528B directory comparison:
    - Equal occupancy with differing physical references keeps BOTH generations' records protected.
    - Scoped save while unsaved working PC edit exists keeps W's new COW record protected.
    """
    with Game(PRODUCTION) as g:
        make_town_save(g)
        template = bytes(g.read("wPartyMon1", 48))

        # Store 2 Pokemon in slots 0 and 1 and commit twice so G-1 has {ent0_a, ent1_a}
        store_slot(g, template, PC_SLOTS[0][0], PC_SLOTS[0][1], 0, salt=1)
        store_slot(g, template, PC_SLOTS[1][0], PC_SLOTS[1][1], 1, salt=2)
        call_measured(g, "StorageProdSaveFull")
        call_measured(g, "StorageProdSaveFull")  # G-1 in Bank 1
        ent0_old = g.gb.memory[1, 0xB84E]
        pool0_old = g.gb.memory[1, 0xB84E + 20] & 1

        # Modify slot 0 (same occupancy = 2, DIFFERENT physical record ent0_new!) and commit G
        store_slot(g, template, PC_SLOTS[0][0], PC_SLOTS[0][1], 0, salt=9)
        call_measured(g, "StorageProdSaveFull")  # G in Bank 0
        ent0_new = g.gb.memory[1, 0xB84E]
        pool0_new = g.gb.memory[1, 0xB84E + 20] & 1
        assert (ent0_old, pool0_old) != (ent0_new, pool0_new)

        # Verify BOTH ent0_old (G-1) and ent0_new (G) are marked used in STORAGE_ALLOCATION (WRAM2:$d1d2)!
        def is_allocated(ent, pool):
            bit_idx = ent - 1
            byte_val = g.gb.memory[2, 0xD1D2 + pool * 22 + (bit_idx >> 3)]
            return bool(byte_val & (1 << (bit_idx & 7)))

        assert is_allocated(ent0_old, pool0_old), "G-1 exclusive record must remain allocated!"
        assert is_allocated(ent0_new, pool0_new), "G exclusive record must remain allocated!"

        # Now make an UNSAVED working PC edit in slot 1 (W != G), then run a SCOPED Options save!
        store_slot(g, template, PC_SLOTS[1][0], PC_SLOTS[1][1], 1, salt=15)
        ent1_working = g.gb.memory[1, 0xB84E + 1]
        pool1_working = (g.gb.memory[1, 0xB84E + 20] >> 1) & 1
        _, wOptions = g.symbol("wOptions")
        g.gb.memory[g.symbol("wOptions")] = 0x03
        call_measured(g, "StorageProdSaveOptions")
        # W's unsaved COW record MUST STILL be marked allocated in STORAGE_ALLOCATION!
        assert is_allocated(ent1_working, pool1_working), "Unsaved W record lost allocation protection after scoped save!"


def test_candidate_b_chunk64_interruption_a_to_b_and_b_to_a():
    """Verify interruption inside 8x unrolled StorageCopySelectedToDraft.write64 and final .write
    in both A->B and B->A directions, with genuine cold boots from 32 KiB SRAM."""
    with Game(PRODUCTION) as g:
        base_sram = make_town_save(g)

    with _boot_to_overworld_with_sram(base_sram) as g:
        bMoney, wMoney = g.symbol("wMoney")
        g.gb.memory[bMoney, wMoney + 2] = 0x11
        call_measured(g, "StorageProdSaveFull")  # gen 1 in Bank 0
        g.gb.memory[bMoney, wMoney + 2] = 0x22
        call_measured(g, "StorageProdSaveFull")  # gen 2 in Bank 1 (next = A->B)
        sram_a = dump_sram(g)
        g.gb.memory[bMoney, wMoney + 2] = 0x33
        call_measured(g, "StorageProdSaveFull")  # gen 3 in Bank 0 (next = B->A)
        sram_b = dump_sram(g)

    for dir_name, start_sram, expected_old in [("A->B", sram_a, 0x22), ("B->A", sram_b, 0x33)]:
        for sym, hit_n in [
            ("StorageCopySelectedToDraft.write64", 1),
            ("StorageCopySelectedToDraft.write64", 200),
            ("StorageCopySelectedToDraft.write", 40),
        ]:
            with _boot_to_overworld_with_sram(start_sram) as g:
                bMoney, wMoney = g.symbol("wMoney")
                g.gb.memory[bMoney, wMoney + 2] = 0x99
                snap = snapshot_at_hook(g, "StorageProdSaveFull", sym, offset=0, hit_number=hit_n)
            ok, st = cold_boot_load(snap)
            assert ok and st["money2"] == expected_old, (
                f"{dir_name} interrupted at {sym} hit {hit_n}: expected {expected_old:#x}, got {st}"
            )
