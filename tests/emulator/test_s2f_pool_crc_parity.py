"""S2f Fixed-Slot GF(2) Incremental Pool CRC32, XOR Parity & Erasure Recovery tests.

Exercises engine/pc/storage_v2_pool_crc.asm integrated with D3 commits in
tests/storage/storage_v2.gbc against an independent Python zlib.crc32 + XOR
parity reference model across all 4 SRAM banks (including Bank-0 and Bank-1
overflow), saturated pools, single/multi-record corruption, and benchmarks.
"""
from __future__ import annotations

import random
import statistics
import struct
import sys
import zlib
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "tests/emulator") not in sys.path:
    sys.path.insert(0, str(ROOT / "tests/emulator"))

from harness import Game
from test_s2a_packed45 import CYCLES_PER_FRAME_DBL, ref_encode45
from test_s2b_layout_pools import V2_ROM, _parse_syms
from test_s2c_alloc_cow import (
    V2_BITMAP,
    V2_CRC,
    V2_PARITY,
    V2_STAGE,
    invoke_v2,
    make_test_mon,
    read_sram,
    read_wram5,
    ref_bitmap_from_refs,
    ref_decode_dir,
    ref_pool_phys_addr,
    write_sram,
    write_wram5,
)
from test_s2e_domains_2pc import V2_DOM_D3_SEL, clear_all_sram

V2_ERR_POOL_CORRUPT = 11
EMPTY_P0_CRC = zlib.crc32(bytes(198 * 45))
EMPTY_P1_CRC = zlib.crc32(bytes(182 * 45))


def ref_pool_crc_and_parity(g: Game, syms: dict, d3_slot: int, pool: int) -> tuple[int, bytes]:
    """Independent reference: read D3 directory, build canonical logical stream 1..N_p,
    compute zlib.crc32 and byte-wise XOR parity.
    """
    bank = 0 if d3_slot == 1 else 1
    dir_addr = syms["sV2CoreImageBDirectory"][1] if d3_slot == 1 else syms["sV2CoreImageADirectory"][1]
    slots = ref_decode_dir(read_sram(g, bank, dir_addr, 594))
    refs = {r for r in slots if r is not None and r[0] == pool}
    n_p = 198 if pool == 0 else 182
    stream = bytearray()
    parity = bytearray(45)
    for e in range(1, n_p + 1):
        if (pool, e) in refs:
            rb, ra = ref_pool_phys_addr(pool, e)
            rec = read_sram(g, rb, ra, 45)
            stream.extend(rec)
            for j in range(45):
                parity[j] ^= rec[j]
        else:
            stream.extend(bytes(45))
    return zlib.crc32(stream), bytes(parity)


def read_d3_pool_meta(g: Game, syms: dict, d3_slot: int) -> tuple[int, int, bytes, bytes]:
    bank = 0 if d3_slot == 1 else 1
    base = syms["sV2CoreImageB"][1] if d3_slot == 1 else syms["sV2CoreImageA"][1]
    hdr = read_sram(g, bank, base, 32)
    p0_crc, p1_crc = struct.unpack("<II", hdr[20:28])
    par_addr = syms["sV2CoreImageBParity"][1] if d3_slot == 1 else syms["sV2CoreImageAParity"][1]
    par = read_sram(g, bank, par_addr, 90)
    return p0_crc, p1_crc, par[:45], par[45:]


# ---------------- Test 1: Mathematical CRC32 & Parity Equivalence Across All Boundaries ----------------

def test_s2f_reference_crc32_and_parity_equivalence_all_boundaries():
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)

        # 1. Empty PC commit -> exact empty CRC32 constants & 0^90 parity
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert not c and a == 0
        p0c, p1c, p0p, p1p = read_d3_pool_meta(g, syms, 0)
        assert p0c == EMPTY_P0_CRC and p1c == EMPTY_P1_CRC
        assert p0p == bytes(45) and p1p == bytes(45)

        # 2. Test SlotCRC32Contribution directly at ALL boundary & overflow slots:
        #    Pool 0: 1, 182 (last B2), 183 (first B0 ov), 188 (last B0 ov), 189 (first B1 ov), 198 (last B1 ov)
        #    Pool 1: 1, 182 (last B3)
        rec = bytes(ref_encode45(make_test_mon(512)))
        for pool, entry in ((0, 1), (0, 182), (0, 183), (0, 188), (0, 189), (0, 198), (1, 1), (1, 182)):
            write_wram5(g, V2_STAGE + 4, rec)
            c, a, *_ = invoke_v2(
                g, "StorageV2_SlotCRC32Contribution", de=(pool << 8) | entry, hl=V2_STAGE + 4
            )
            got_delta = struct.unpack("<I", read_wram5(g, V2_CRC, 4))[0]
            n_p = 198 if pool == 0 else 182
            empty_c = EMPTY_P0_CRC if pool == 0 else EMPTY_P1_CRC
            stream = bytearray(n_p * 45)
            stream[(entry - 1) * 45:entry * 45] = rec
            exp_delta = empty_c ^ zlib.crc32(stream)
            assert got_delta == exp_delta, f"Slot ({pool},{entry}) delta mismatch: {got_delta:#x} vs {exp_delta:#x}"

        # 3. Order-sensitivity proof: slot (0,1) vs slot (0,198) produce DIFFERENT CRC32 deltas!
        write_wram5(g, V2_STAGE + 4, rec)
        invoke_v2(g, "StorageV2_SlotCRC32Contribution", de=0x0001, hl=V2_STAGE + 4)
        d_first = struct.unpack("<I", read_wram5(g, V2_CRC, 4))[0]
        write_wram5(g, V2_STAGE + 4, rec)
        invoke_v2(g, "StorageV2_SlotCRC32Contribution", de=0x00C6, hl=V2_STAGE + 4)  # 198
        d_last = struct.unpack("<I", read_wram5(g, V2_CRC, 4))[0]
        assert d_first != d_last

        # 4. Populate 360 visible mons (spanning Bank 2, Bank 0 ov, Bank 1 ov, Bank 3) and commit!
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
        for s in range(360):
            c, a, *_ = invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(((s // 20) + 1) << 8) | ((s % 20) + 1),
                hl=V2_STAGE, data=make_test_mon(1000 + s)
            )
            assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3A (fresh full)
        assert not c
        p0c, p1c, p0p, p1p = read_d3_pool_meta(g, syms, 0)
        exp0c, exp0p = ref_pool_crc_and_parity(g, syms, 0, 0)
        exp1c, exp1p = ref_pool_crc_and_parity(g, syms, 0, 1)
        assert (p0c, p0p) == (exp0c, exp0p)
        assert (p1c, p1p) == (exp1c, exp1p)

        # 5. Unreferenced / working-only write does NOT invalidate committed D3A!
        c, a, *_ = invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 1, hl=V2_STAGE, data=make_test_mon(9999))
        assert not c
        for pool in (0, 1):
            c, a, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=0, bc=(pool << 8))
            assert not c and a == 0  # D3A still 100% healthy!

        # 6. Incremental steady-state CommitD3 (D3A -> D3B) matches independent zlib.crc32 bit-for-bit!
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3B (incremental!)
        assert not c
        p0c, p1c, p0p, p1p = read_d3_pool_meta(g, syms, 1)
        exp0c, exp0p = ref_pool_crc_and_parity(g, syms, 1, 0)
        exp1c, exp1p = ref_pool_crc_and_parity(g, syms, 1, 1)
        assert (p0c, p0p) == (exp0c, exp0p)
        assert (p1c, p1p) == (exp1c, exp1p)


# ---------------- Test 2: XOR Parity Erasure Recovery Across All 4 Banks & Saturated Pool ----------------

def test_s2f_xor_parity_erasure_recovery_all_banks_and_saturated_pool():
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)

        # Populate 360 visible mons (Pool 0 1..198 + Pool 1 1..162), then commit D3A
        for s in range(360):
            c, a, *_ = invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(((s // 20) + 1) << 8) | ((s % 20) + 1),
                hl=V2_STAGE, data=make_test_mon(2000 + s)
            )
            assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3A (Pool 0 saturated at 198/198!)
        assert not c

        # Corrupt and recover a single record in EVERY Pool 0 bank region (Bank 2, Bank 0 ov, Bank 1 ov)
        # AND in Pool 1 (Bank 3)!
        targets = [
            (0, 1),    # Bank 2 first (Pool 0 saturated at 198/198!)
            (0, 182),  # Bank 2 last
            (0, 183),  # Bank 0 overflow first
            (0, 188),  # Bank 0 overflow last
            (0, 189),  # Bank 1 overflow first
            (0, 198),  # Bank 1 overflow last
            (1, 1),    # Bank 3 first
            (1, 162),  # Bank 3 last occupied
        ]
        for pool, entry in targets:
            rb, ra = ref_pool_phys_addr(pool, entry)
            orig = read_sram(g, rb, ra, 45)
            # Obliterate all 45 bytes with 0xFF!
            write_sram(g, rb, ra, bytes([0xFF] * 45))
            c, a, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=0, bc=(pool << 8))
            assert not c and a == 1, f"Failed to recover ({pool},{entry}): c={c} a={a}"
            assert read_sram(g, rb, ra, 45) == orig, f"Recovered bytes mismatch at ({pool},{entry})"
            # Subsequent verify reports healthy (A = 0)
            c, a, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=0, bc=(pool << 8))
            assert not c and a == 0

        # Negative Case 1: TWO damaged records in Pool 0 -> unrecoverable (0 SRAM writes!)
        rb1, ra1 = ref_pool_phys_addr(0, 1)
        rb2, ra2 = ref_pool_phys_addr(0, 189)
        orig1, orig2 = read_sram(g, rb1, ra1, 45), read_sram(g, rb2, ra2, 45)
        write_sram(g, rb1, ra1, bytes([0xAA] * 45))
        write_sram(g, rb2, ra2, bytes([0x55] * 45))
        c, a, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=0, bc=(0 << 8))
        assert c and a == V2_ERR_POOL_CORRUPT
        assert read_sram(g, rb1, ra1, 45) == bytes([0xAA] * 45)  # untouched!
        write_sram(g, rb1, ra1, orig1)
        write_sram(g, rb2, ra2, orig2)

        # Negative Case 2: Corrupted parity + 1 damaged record -> rejected (0 SRAM writes!)
        par_addr = syms["sV2CoreImageAParity"][1]
        orig_par = read_sram(g, 1, par_addr, 45)
        write_sram(g, 1, par_addr, bytes([orig_par[0] ^ 0xFF]) + orig_par[1:])
        write_sram(g, rb1, ra1, bytes([0xAA] * 45))
        c, a, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=0, bc=(0 << 8))
        assert c and a == V2_ERR_POOL_CORRUPT
        assert read_sram(g, rb1, ra1, 45) == bytes([0xAA] * 45)
        write_sram(g, 1, par_addr, orig_par)
        write_sram(g, rb1, ra1, orig1)

        # Negative Case 3: Corrupted PoolCRC32 metadata with 0 damaged records -> rejected!
        d3a = syms["sV2CoreImageA"][1]
        orig_crc = read_sram(g, 1, d3a + 20, 4)
        write_sram(g, 1, d3a + 20, bytes([orig_crc[0] ^ 0x01]) + orig_crc[1:])
        c, a, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=0, bc=(0 << 8))
        assert c and a == V2_ERR_POOL_CORRUPT
        write_sram(g, 1, d3a + 20, orig_crc)


# ---------------- Test 3: Corrupted Record Never Legitimized During Incremental Commit ----------------

def test_s2f_corrupted_record_never_legitimized_on_commit():
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 1, hl=V2_STAGE, data=make_test_mon(100))
        invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3A has (0, 1)

        # Edit slot (1,1) -> allocates (0, 2) in W; then corrupt (0, 2) in SRAM BEFORE CommitD3!
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 1, hl=V2_STAGE, data=make_test_mon(200))
        rb, ra = ref_pool_phys_addr(0, 2)
        orig2 = read_sram(g, rb, ra, 45)
        write_sram(g, rb, ra, bytes([orig2[0] ^ 0xFF]) + orig2[1:])

        # CommitD3 MUST catch bad CRC16 during incremental update and refuse to publish D3B!
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert c and a == V2_ERR_POOL_CORRUPT
        # D3B CommitByte must NOT be $a5, and D3A remains 100% healthy!
        assert read_sram(g, 0, syms["sV2CoreImageB"][1] + 31, 1)[0] != 0xA5
        c, a, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=0, bc=(0 << 8))
        assert not c and a == 0


# ---------------- Test 4: 10,000 GF(2) Model + Live Assembly Integrity Transitions ----------------

def test_s2f_10000_gf2_and_live_assembly_integrity_transitions():
    # Part A: 10,000 seeded randomized GF(2) incremental integrity transitions in Python oracle
    rng_m = random.Random(0x52F_10000)
    p0_slots: dict[int, bytes] = {}
    p1_slots: dict[int, bytes] = {}
    p0_crc, p1_crc = EMPTY_P0_CRC, EMPTY_P1_CRC
    p0_par, p1_par = bytearray(45), bytearray(45)

    for step in range(10_000):
        pool = rng_m.randrange(2)
        n_p = 198 if pool == 0 else 182
        e = rng_m.randint(1, n_p)
        slots = p0_slots if pool == 0 else p1_slots
        empty_c = EMPTY_P0_CRC if pool == 0 else EMPTY_P1_CRC
        if e in slots and rng_m.random() < 0.45:
            rec = slots.pop(e)
        else:
            rec = bytes(rng_m.randrange(256) for _ in range(45))
            if e in slots:
                old = slots[e]
                # Remove old first
                delta = bytes(a ^ b for a, b in zip(old, rec))
            else:
                delta = rec
            slots[e] = rec
            rec = delta
        # Apply linear GF(2) delta
        stream = bytearray(n_p * 45)
        stream[(e - 1) * 45:e * 45] = rec
        d_crc = empty_c ^ zlib.crc32(stream)
        if pool == 0:
            p0_crc ^= d_crc
            for j in range(45):
                p0_par[j] ^= rec[j]
        else:
            p1_crc ^= d_crc
            for j in range(45):
                p1_par[j] ^= rec[j]
        # Every 1,000 steps cross-check against full zlib.crc32 recomputation
        if (step + 1) % 1000 == 0:
            for p_chk, sl, got_c, got_p, np_chk in (
                (0, p0_slots, p0_crc, p0_par, 198),
                (1, p1_slots, p1_crc, p1_par, 182),
            ):
                full_s = bytearray(np_chk * 45)
                full_p = bytearray(45)
                for idx, rbytes in sl.items():
                    full_s[(idx - 1) * 45:idx * 45] = rbytes
                    for j in range(45):
                        full_p[j] ^= rbytes[j]
                assert got_c == zlib.crc32(full_s)
                assert bytes(got_p) == bytes(full_p)

    # Part B: 200 live PyBoy assembly CommitD3 + COW + Swap + Release + Mirror transitions
    # verifying assembly incremental Pool0/Pool1 CRC32 & Parity == independent zlib.crc32 after EVERY commit!
    rng_hw = random.Random(0x52F_200)
    commits_verified = 0
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
        invoke_v2(g, "StorageV2_CommitD3", a=0)
        tag = 1
        for step in range(200):
            op = rng_hw.choices(["put", "release", "swap", "commit", "mirror"], weights=[40, 12, 18, 22, 8])[0]
            if op == "put":
                s = rng_hw.randrange(360)
                tag += 1
                invoke_v2(
                    g, "StorageV2_WriteBoxSlot",
                    bc=(((s // 20) + 1) << 8) | ((s % 20) + 1),
                    hl=V2_STAGE, data=make_test_mon(tag)
                )
            elif op == "release":
                s = rng_hw.randrange(360)
                invoke_v2(g, "StorageV2_ReleaseBoxSlot", bc=(((s // 20) + 1) << 8) | ((s % 20) + 1))
            elif op == "swap":
                s1, s2 = rng_hw.randrange(360), rng_hw.randrange(360)
                invoke_v2(
                    g, "StorageV2_SwapBoxSlots",
                    bc=(((s1 // 20) + 1) << 8) | ((s1 % 20) + 1),
                    de=(((s2 // 20) + 1) << 8) | ((s2 % 20) + 1),
                )
            elif op == "commit":
                c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
                assert not c
                sel3 = read_wram5(g, V2_DOM_D3_SEL, 1)[0]
                act_slot = 1 if (sel3 & 0x80) else 0
                p0c, p1c, p0p, p1p = read_d3_pool_meta(g, syms, act_slot)
                exp0c, exp0p = ref_pool_crc_and_parity(g, syms, act_slot, 0)
                exp1c, exp1p = ref_pool_crc_and_parity(g, syms, act_slot, 1)
                assert (p0c, p0p) == (exp0c, exp0p)
                assert (p1c, p1p) == (exp1c, exp1p)
                commits_verified += 1
            elif op == "mirror":
                c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
                assert not c
    assert commits_verified >= 20
    print(f"\n=== S2f Equivalence: 10,000 GF(2) model + 200 live assembly ops ({commits_verified} D3 commits verified bit-exact) PASS ===")


# ---------------- Test 5: S2f Complete Performance Benchmarks (Section 14) ----------------

def test_s2f_complete_benchmarks():
    reps = 3
    results: dict[str, list[int]] = {}

    def rec(label: str, cyc: int):
        results.setdefault(label, []).append(cyc)

    for _ in range(reps):
        with Game(V2_ROM) as g:
            syms = _parse_syms(V2_ROM.with_suffix(".sym"))
            clear_all_sram(g)
            invoke_v2(g, "StorageV2_InitBoxes")
            invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
            invoke_v2(g, "StorageV2_CommitD3", a=0)

            # Empty pool fast verify
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=0, bc=0, double_speed=True)
            assert not c and a == 0
            rec("S2f_VerifyPool0_EmptyFast", cyc)

            # Single fixed-slot GF(2) CRC32 contribution (worst-case slot 1 vs slot 198)
            mon_bytes = bytes(ref_encode45(make_test_mon(512)))
            write_wram5(g, V2_STAGE + 4, mon_bytes)
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_SlotCRC32Contribution", de=0x0001, hl=V2_STAGE + 4, double_speed=True
            )
            rec("S2f_SlotCRC32_P0_Slot1_Worst", cyc)

            write_wram5(g, V2_STAGE + 4, mon_bytes)
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_SlotCRC32Contribution", de=0x00C6, hl=V2_STAGE + 4, double_speed=True
            )
            rec("S2f_SlotCRC32_P0_Slot198_Zero", cyc)

            # Populate 360/360 full PC & commit D3A
            for s in range(360):
                invoke_v2(
                    g, "StorageV2_WriteBoxSlot", bc=(((s // 20) + 1) << 8) | ((s % 20) + 1),
                    hl=V2_STAGE, data=make_test_mon(3000 + s)
                )
            # Bulk setup includes 360 new-record witness classifications.
            invoke_v2(g, "StorageV2_CommitD3", a=0, limit=400)  # D3B (360 mons; D3A was empty)

            # Full Pool 0 (198) & Pool 1 (162) verify at 360/360 (on D3B, slot=1)
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=1, bc=(0 << 8), double_speed=True)
            assert not c and a == 0
            rec("S2f_VerifyPool0_Full198", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=1, bc=(1 << 8), double_speed=True)
            assert not c and a == 0
            rec("S2f_VerifyPool1_162mon", cyc)

            # Single-record XOR parity reconstruction in Bank-1 overflow (slot 198)
            rb, ra = ref_pool_phys_addr(0, 198)
            write_sram(g, rb, ra, bytes([0xFF] * 45))
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=1, bc=(0 << 8), double_speed=True)
            assert not c and a == 1
            rec("S2f_ParityRecover_P0_OvB1_198", cyc)

            # Unchanged-PC D3 save at 360/360 (0 dirty pool slots!)
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD3", a=0, double_speed=True)
            assert not c
            rec("S2f_CommitD3_360_Unchanged", cyc)

            # Directory-only swap D3 save at 360/360 (0 dirty pool slots!)
            invoke_v2(g, "StorageV2_SwapBoxSlots", bc=(1 << 8) | 1, de=(18 << 8) | 20)
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD3", a=0, double_speed=True)
            assert not c
            rec("S2f_CommitD3_360_DirSwapOnly", cyc)

            # 1-mon PC edit D3 save at 360/360 (vs M9's 69f!)
            invoke_v2(g, "StorageV2_MirrorCoreAtomic")
            invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 1, hl=V2_STAGE, data=make_test_mon(8888))
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD3", a=0, double_speed=True)
            assert not c
            rec("S2f_CommitD3_360_1MonEdit", cyc)

            # 5-mon PC edit D3 save at 360/360
            invoke_v2(g, "StorageV2_MirrorCoreAtomic")
            for s in range(1, 6):
                invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | s, hl=V2_STAGE, data=make_test_mon(8900 + s))
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD3", a=0, double_speed=True)
            assert not c
            rec("S2f_CommitD3_360_5MonEdit", cyc)

            # 10-mon PC edit D3 save at 360/360
            invoke_v2(g, "StorageV2_MirrorCoreAtomic")
            for s in range(1, 11):
                invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | s, hl=V2_STAGE, data=make_test_mon(8950 + s))
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD3", a=0, double_speed=True)
            assert not c
            rec("S2f_CommitD3_360_10MonEdit", cyc)

    print("\n=== S2f Pool CRC32, Parity & Save Benchmarks (3 reps; CGB double-speed 140,448 cyc/f) ===")
    for k, vals in results.items():
        med = statistics.median(vals)
        print(
            f"  {k:32s}: min={min(vals):7d}  med={med:8.1f}  max={max(vals):7d}  "
            f"({med / CYCLES_PER_FRAME_DBL:.3f} f)"
        )
    assert all(len(v) == reps for v in results.values())
