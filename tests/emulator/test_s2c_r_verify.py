"""S2c-R verification suite: CRC16-collision pre-write guard, unchanged-record skip,
interrupted COW transitions, multi-occupancy repeated PC operations, 2,500+ live
assembly reference-model transitions, and S2c-R before/after benchmarks.
"""
from __future__ import annotations

import random
import statistics
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "tests/emulator") not in sys.path:
    sys.path.insert(0, str(ROOT / "tests/emulator"))

from harness import Game
from test_s2a_packed45 import CYCLES_PER_FRAME_DBL, ref_crc16, ref_encode45
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import (
    RefOwnershipModel,
    V2_ALLOC_CRC,
    V2_ALLOC_STATUS,
    V2_CORRUPT_DETECTS,
    V2_DIR_SIZE,
    V2_ERR_DIR_INVALID,
    V2_ERR_NEED_RECLAIM,
    V2_MIN_MONDB_SLACK,
    V2_PENDING_POOL,
    V2_REBUILD_COUNT,
    V2_RECLAIM_COUNT,
    V2_STAGE,
    V2_VISIBLE_SLOTS,
    invoke_v2,
    make_test_mon,
    read_sram,
    read_wram5,
    read_wram5_u16,
    ref_encode_dir,
    ref_pool_phys_addr,
    reset_v2_state,
    sync_model_to_sram,
    write_sram,
    write_wram5,
)

V2_INCR_UPDATES = 0xD557


def reset_s2cr_state(g: Game):
    syms = reset_v2_state(g)
    write_wram5(g, V2_INCR_UPDATES, bytes(2))
    return syms


# ---------------- Test 1: Forged CRC16-Collision Destructive-Reuse Guard ----------------

def test_s2cr_crc16_collision_guard():
    """Even if an adversary forges a valid CRC16-CCITT + valid tail bits + valid bit 7
    while clearing a protected record's bit in sV2StorageAllocMap, the independent
    pre-write StorageV2_IsRefProtected guard MUST catch it and NEVER overwrite SRAM.
    """
    with Game(V2_ROM) as g:
        syms = reset_s2cr_state(g)
        alloc_addr = syms["sV2StorageAllocMap"][1]

        model = RefOwnershipModel()
        # Protected records across Pool 0 main, B0 overflow, B1 overflow, Pool 1
        # distributed across G-1 (Image B), G (Image A), and W (Working).
        protected_refs = [
            (0, 1),    # G-1 only (Bank 2)
            (0, 183),  # G only (Bank 0 overflow)
            (0, 189),  # W only (Bank 1 overflow)
            (1, 1),    # G & G-1 (Bank 3)
        ]
        for idx, ref in enumerate(protected_refs):
            packed = bytes(ref_encode45(make_test_mon(1000 + idx)))
            model.records[ref] = packed
            if idx == 0:
                model.dir_b[0] = ref
            elif idx == 1:
                model.dir_a[1] = ref
            elif idx == 2:
                model.dir_w[2] = ref
            else:
                model.dir_a[3] = ref
                model.dir_b[3] = ref
                model.dir_w[3] = ref
        model.mirrored = False
        sync_model_to_sram(g, syms, model)

        detects = 0
        for idx, (pool, entry) in enumerate(protected_refs):
            # Forge sV2StorageAllocMap: clear EVERY bit before (pool, entry) is tested,
            # specifically clearing (pool, entry) so ReserveCOWEntry picks it if Pool 0 slot 1
            # or clear all preceding + target bit so ReserveCOWEntry is FORCED to pick (pool, entry)!
            bm = bytearray(read_sram(g, 1, alloc_addr, 48))
            # Mark all slots before (pool, entry) as USED, and mark (pool, entry) as FREE!
            bm[:] = bytes([0xFF] * 48)
            bm[24] &= 0x3F  # valid tail bits
            bm[47] &= 0x3F  # valid tail bits
            # Leave 20 genuinely free tail slots in Pool 1 (163..182) so slack > 10
            for e in range(163, 183):
                b_i = e - 1
                bm[25 + (b_i >> 3)] &= ~(1 << (b_i & 7))
            # Now forge (pool, entry) as FREE (first free slot in scan order!)
            t_i = entry - 1
            t_off = (t_i >> 3) + (25 if pool == 1 else 0)
            bm[t_off] &= ~(1 << (t_i & 7))
            write_sram(g, 1, alloc_addr, bm)

            # Forge V2_ALLOC_CRC to match the lying bitmap!
            forged_crc = ref_crc16(bm)
            write_wram5(g, V2_ALLOC_CRC, bytes([forged_crc & 0xFF, forged_crc >> 8]))
            assert (read_wram5(g, V2_ALLOC_STATUS, 1)[0] & 0x80) != 0

            # VerifyOrRebuildAllocMap alone CANNOT catch a forged CRC16 collision:
            c, a, *_ = invoke_v2(g, "StorageV2_VerifyOrRebuildAllocMap")
            assert not c and a == 0
            assert read_wram5_u16(g, V2_CORRUPT_DETECTS) == detects

            # Now call StorageV2_COWPutSlot: independent pre-write IsRefProtected MUST catch it!
            mon = make_test_mon(2000 + idx)
            c, a, hl, bc, de, _ = invoke_v2(
                g, "StorageV2_COWPutSlot", bc=10 + idx, hl=V2_STAGE, data=mon
            )
            assert not c and a == 0
            allocated = ((de >> 8) & 0xFF, de & 0xFF)
            assert allocated not in protected_refs, (
                f"Forged CRC16 collision caused overwrite of protected {allocated}!"
            )
            detects += 1
            assert read_wram5_u16(g, V2_CORRUPT_DETECTS) == detects

            # Verify ALL protected physical records remain byte-identical in SRAM!
            for pref in protected_refs:
                bank, paddr = ref_pool_phys_addr(*pref)
                assert read_sram(g, bank, paddr, 45) == model.records[pref]


# ---------------- Test 2: Unchanged Canonical Record Skip ----------------

def test_s2cr_unchanged_record_skip():
    with Game(V2_ROM) as g:
        syms = reset_s2cr_state(g)
        model = RefOwnershipModel()
        refs = [(0, e) for e in range(1, 199)] + [(1, e) for e in range(1, 163)]
        for s, ref in enumerate(refs):
            model.records[ref] = bytes(ref_encode45(make_test_mon(3000 + s)))
            model.dir_a[s] = ref
            model.dir_b[s] = ref
            model.dir_w[s] = ref
        sync_model_to_sram(g, syms, model)

        # Exhaust slack down to exactly MIN_MONDB_SLACK (10) via 10 distinct edits
        for s in range(10):
            c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=s, hl=V2_STAGE, data=make_test_mon(4000 + s))
            assert not c and a == 0
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == V2_MIN_MONDB_SLACK

        # Writing an UNCHANGED mon to slot 50 MUST succeed with 0 allocations even at free == 10!
        same_mon = make_test_mon(3000 + 50)
        c, a, hl, bc, de, cyc = invoke_v2(
            g, "StorageV2_COWPutSlot", bc=50, hl=V2_STAGE, data=same_mon, double_speed=True
        )
        assert not c and a == 0
        assert ((de >> 8) & 0xFF, de & 0xFF) == refs[50]
        assert cyc < 25_000  # ~0.13f, zero SRAM writes!
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == V2_MIN_MONDB_SLACK


# ---------------- Test 3: Interrupted COW Transitions & Reset Recovery ----------------

def test_s2cr_interrupted_cow_transitions():
    with Game(V2_ROM) as g:
        syms = reset_s2cr_state(g)
        model = RefOwnershipModel()
        for s in range(20):
            ref = (0, s + 1)
            model.records[ref] = bytes(ref_encode45(make_test_mon(5000 + s)))
            model.dir_a[s] = ref
            model.dir_b[s] = ref
            model.dir_w[s] = ref
        sync_model_to_sram(g, syms, model)
        base_free = model.free_count()  # 360

        def simulate_reset():
            # Lose WRAM volatility: validity bit 7 cleared, pending reservation lost
            write_wram5(g, V2_ALLOC_STATUS, bytes([model.status_mask]))
            write_wram5(g, V2_PENDING_POOL, bytes([0xFF, 0x00]))

        # Transition 1: Interrupted AFTER reservation, BEFORE record write
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_ReserveCOWEntry")
        assert not c and ((de >> 8) & 0xFF, de & 0xFF) == (0, 21)
        simulate_reset()
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == base_free

        # Transition 2: Interrupted DURING partial record write (garbage in unreferenced slot 21)
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_ReserveCOWEntry")
        assert not c
        bank, paddr = ref_pool_phys_addr(0, 21)
        write_sram(g, bank, paddr, bytes([0xAA] * 20))  # torn write
        simulate_reset()
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == base_free
        # Original committed slot 0 still valid and decodable
        c, a, *_ = invoke_v2(g, "StorageV2_ReadRecordDecoded", de=0x0001, hl=V2_STAGE)
        assert not c and read_wram5(g, V2_STAGE, 58) == bytes(make_test_mon(5000))

        # Transition 3: Interrupted AFTER full valid write & readback verify, BEFORE publication
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_ReserveCOWEntry")
        assert not c
        write_sram(g, bank, paddr, bytes(ref_encode45(make_test_mon(5999))))
        simulate_reset()
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == base_free

        # Transition 4: Interrupted DURING split 2-byte directory publication (entry=0, pool=1 torn)
        dir_addr = syms["sV2StorageDirectory"][1]
        torn = bytearray(read_sram(g, 1, dir_addr, V2_DIR_SIZE))
        torn[25] = 0
        torn[33 + 20] |= 1 << (25 - 20)  # box 1 slot 5: entry=0, pool=1 (invalid torn handoff)
        write_sram(g, 1, dir_addr, torn)
        simulate_reset()
        c, a, *_ = invoke_v2(g, "StorageV2_VerifyOrRebuildAllocMap")
        assert c and a == V2_ERR_DIR_INVALID
        # AbortWorking restores clean committed W <- G!
        c, a, *_ = invoke_v2(g, "StorageV2_AbortWorking")
        assert not c and a == 0
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == base_free

        # Transition 5: Interrupted AFTER publication, BEFORE incremental cache update
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=make_test_mon(6000))
        assert not c and ((de >> 8) & 0xFF, de & 0xFF) == (0, 21)
        # Wipe alloc map + simulate reset right after publication
        write_sram(g, 1, syms["sV2StorageAllocMap"][1], bytes(48))
        simulate_reset()
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == base_free - 1  # both committed (0,1) and working (0,21) protected!
        assert read_sram(g, 1, syms["sV2StorageAllocMap"][1], 48)[0] & 1  # (0,1) protected
        assert read_sram(g, 1, syms["sV2StorageAllocMap"][1], 48)[2] & (1 << 4)  # (0,21) protected


# ---------------- Test 4: Repeated PC Operations Across All 6 Occupancies ----------------

def test_s2cr_repeated_pc_operations_all_occupancies():
    summary = []
    with Game(V2_ROM) as g:
        for occ in (0, 160, 320, 350, 359, 360):
            syms = reset_s2cr_state(g)
            model = RefOwnershipModel()
            for s in range(occ):
                ref = (0, s + 1) if s < 198 else (1, s - 197)
                model.records[ref] = bytes(ref_encode45(make_test_mon(7000 + s)))
                model.dir_a[s] = ref
                model.dir_b[s] = ref
                model.dir_w[s] = ref
            sync_model_to_sram(g, syms, model)
            rebuilds_0 = read_wram5_u16(g, V2_REBUILD_COUNT)
            incr_0 = read_wram5_u16(g, V2_INCR_UPDATES)

            # 100 repeated same-mon edits (slot 0)
            min_free = 380
            for i in range(100):
                c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=make_test_mon(8000 + i))
                assert not c and a == 0
                c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
                assert not c
                min_free = min(min_free, free_de)

            # 100 directory-only moves/swaps
            rng = random.Random(1000 + occ)
            for _ in range(100):
                s1, s2 = rng.sample(range(V2_VISIBLE_SLOTS), 2)
                c, a, *_ = invoke_v2(g, "StorageV2_SwapWorkingSlots", bc=s1, de=s2)
                assert not c and a == 0

            # Zero extra full rebuilds during 100 edits + 100 swaps!
            rebuilds_used = read_wram5_u16(g, V2_REBUILD_COUNT) - rebuilds_0
            incr_used = read_wram5_u16(g, V2_INCR_UPDATES) - incr_0
            assert rebuilds_used == 0
            assert incr_used >= 99  # incremental updates handled every replacement

            # Abort and measure max distinct unsaved edits until V2_ERR_NEED_RECLAIM
            invoke_v2(g, "StorageV2_AbortWorking")
            distinct_ok = 0
            refused_code = 0
            for s in range(min(30, max(1, occ))):
                c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=s, hl=V2_STAGE, data=make_test_mon(9000 + s))
                if not c:
                    distinct_ok += 1
                else:
                    refused_code = a
                    break
            if occ == 360:
                assert distinct_ok == 10 and refused_code == V2_ERR_NEED_RECLAIM
            elif occ == 359:
                assert distinct_ok == 11 and refused_code == V2_ERR_NEED_RECLAIM
            elif occ == 350:
                assert distinct_ok == 20 and refused_code == V2_ERR_NEED_RECLAIM
            else:
                assert refused_code == 0

            summary.append((occ, min_free, rebuilds_used, incr_used, distinct_ok, refused_code))

    print("\n=== S2c-R Multi-Occupancy PC Operation Matrix ===")
    for occ, mf, rb, inc, dok, refc in summary:
        print(
            f"  occ={occ:3d}: 100-edit min_free={mf:3d}, full_rebuilds={rb}, "
            f"incr_updates={inc:3d}, distinct_until_save={dok:2d}, refuse_code={refc}"
        )


# ---------------- Test 5: 10,000 Live Assembly Reference-Model Transitions ----------------

def test_s2cr_extended_live_assembly_10000_transitions():
    """10,000 live PyBoy assembly transitions across 5 reproducible seeds (2,000 each),
    verifying incremental sV2StorageAllocMap against independent RefOwnershipModel
    AND full assembly reconstruction after EVERY transition.
    """
    seeds = (0x52C1, 0x52C2, 0x52C3, 0x52C4, 0x52C5)
    total_transitions = 0
    total_corruptions_caught = 0

    with Game(V2_ROM) as g:
        for seed_idx, seed in enumerate(seeds):
            syms = reset_s2cr_state(g)
            alloc_addr = syms["sV2StorageAllocMap"][1]
            rng = random.Random(seed)
            model = RefOwnershipModel()

            # Vary starting occupancy across seeds: 0, 180, 320, 348, 355
            start_occ = (0, 180, 320, 348, 355)[seed_idx]
            for s in range(start_occ):
                ref = (0, s + 1) if s < 198 else (1, s - 197)
                packed = bytes(ref_encode45(make_test_mon(10000 + seed_idx * 1000 + s)))
                model.records[ref] = packed
                model.dir_a[s] = ref
                model.dir_b[s] = ref
                model.dir_w[s] = ref
            sync_model_to_sram(g, syms, model)

            tag = 50000 + seed_idx * 10000
            for step in range(2000):
                # Inject silent SRAM bitmap corruption every 100 steps
                if step % 100 == 25:
                    bm = bytearray(read_sram(g, 1, alloc_addr, 48))
                    bm[rng.randrange(48)] ^= (1 << rng.randrange(6))
                    write_sram(g, 1, alloc_addr, bm)

                op = rng.choices(
                    ["put", "put_same", "release", "swap", "abort", "commit", "reclaim"],
                    weights=[42, 6, 12, 22, 5, 9, 4],
                )[0]
                if op == "put":
                    slot = rng.randrange(V2_VISIBLE_SLOTS)
                    mon = make_test_mon(tag)
                    packed = bytes(ref_encode45(mon))
                    tag += 1
                    exp_ok, exp_res = model.cow_put(slot, packed)
                    c, a, hl, bc, de, _ = invoke_v2(
                        g, "StorageV2_COWPutSlot", bc=slot, hl=V2_STAGE, data=mon
                    )
                    assert (not c) == exp_ok, f"seed={seed:#x} step={step}: asm c={c} a={a}, exp={exp_ok}/{exp_res}"
                    if exp_ok:
                        assert ((de >> 8) & 0xFF, de & 0xFF) == exp_res
                    else:
                        assert a == exp_res
                elif op == "put_same":
                    # Re-write exact same mon to an occupied slot -> must skip alloc!
                    occ_slots = [i for i, r in enumerate(model.dir_w) if r is not None]
                    if occ_slots:
                        slot = rng.choice(occ_slots)
                        ref = model.dir_w[slot]
                        # Decode existing packed record back to 58B staging via assembly
                        c, a, *_ = invoke_v2(
                            g, "StorageV2_ReadRecordDecoded",
                            de=(ref[0] << 8) | ref[1], hl=V2_STAGE
                        )
                        assert not c
                        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_COWPutSlot", bc=slot)
                        assert not c and ((de >> 8) & 0xFF, de & 0xFF) == ref
                elif op == "release":
                    slot = rng.randrange(V2_VISIBLE_SLOTS)
                    model.release(slot)
                    c, a, *_ = invoke_v2(g, "StorageV2_ReleaseWorkingSlot", bc=slot)
                    assert not c and a == 0
                elif op == "swap":
                    s1, s2 = rng.randrange(V2_VISIBLE_SLOTS), rng.randrange(V2_VISIBLE_SLOTS)
                    model.swap(s1, s2)
                    c, a, *_ = invoke_v2(g, "StorageV2_SwapWorkingSlots", bc=s1, de=s2)
                    assert not c and a == 0
                elif op == "abort":
                    model.abort()
                    c, a, *_ = invoke_v2(g, "StorageV2_AbortWorking")
                    assert not c and a == 0
                elif op == "commit":
                    model.commit_ping_pong()
                    sync_model_to_sram(g, syms, model)
                elif op == "reclaim":
                    exp_ok = model.reclaim_ping_pong()
                    c, a, *_ = invoke_v2(g, "StorageV2_ReclaimPingPongSlack")
                    assert (not c) == exp_ok

                total_transitions += 1
                # Verify exact bitmap, CRC16, tail bits, pending state, and free count!
                c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
                assert not c and free_de == model.free_count()
                hw_bm = read_sram(g, 1, alloc_addr, 48)
                assert hw_bm == bytes(model.bitmap()), f"seed={seed:#x} step={step} bitmap divergence!"
                assert (hw_bm[24] & 0xC0) == 0 and (hw_bm[47] & 0xC0) == 0
                assert read_wram5_u16(g, V2_ALLOC_CRC) == ref_crc16(hw_bm)
                assert read_wram5(g, V2_PENDING_POOL, 1)[0] == 0xFF

            total_corruptions_caught += read_wram5_u16(g, V2_CORRUPT_DETECTS)
            # Final audit per seed: EVERY protected physical record intact + full rebuild matches!
            for ref in model.protected_set():
                bank, paddr = ref_pool_phys_addr(*ref)
                assert read_sram(g, bank, paddr, 45) == model.records[ref]
            pre_bm = read_sram(g, 1, alloc_addr, 48)
            c, a, *_ = invoke_v2(g, "StorageV2_BuildAllocationMap", a=model.status_mask)
            assert not c and read_sram(g, 1, alloc_addr, 48) == pre_bm

    assert total_transitions == 10_000
    assert total_corruptions_caught > 0
    print(f"\n=== S2c-R Live Assembly Equivalence: {total_transitions} transitions PASS ({total_corruptions_caught} corruptions caught) ===")


# ---------------- Test 6: S2c-R Detailed Performance Benchmarks ----------------

def test_s2cr_detailed_benchmarks():
    reps = 3
    results: dict[str, list[int]] = {}

    def rec(label: str, cyc: int):
        results.setdefault(label, []).append(cyc)

    for _ in range(reps):
        with Game(V2_ROM) as g:
            syms = reset_s2cr_state(g)
            model = RefOwnershipModel()
            refs = [(0, e) for e in range(1, 199)] + [(1, e) for e in range(1, 163)]
            for s, ref in enumerate(refs):
                model.records[ref] = bytes(ref_encode45(make_test_mon(1000 + s)))
                model.dir_a[s] = ref
                model.dir_b[s] = ref
                model.dir_w[s] = ref
            sync_model_to_sram(g, syms, model)

            # IsRefProtected worst-case (absent from all 3 full 360-mon dirs)
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_IsRefProtected", de=0x01B6, double_speed=True  # (1, 182) absent
            )
            assert not c
            rec("S2cR_IsRefProtected_Absent360", cyc)

            # COWPutSlot unchanged skip (0 allocs)
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=make_test_mon(1000), double_speed=True
            )
            assert not c
            rec("S2cR_COWPut_UnchangedSkip", cyc)

            # COWPutSlot replacing committed mon at 360/360
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=make_test_mon(9900), double_speed=True
            )
            assert not c
            rec("S2cR_COWPut_CommittedReplace360", cyc)

            # COWPutSlot replacing working-only mon at 360/360 (reclaims previous working-only ref)
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=make_test_mon(9901), double_speed=True
            )
            assert not c
            rec("S2cR_COWPut_WorkingReplace360", cyc)

            # ReleaseWorkingSlot (working-only reclaim at 360/360)
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_ReleaseWorkingSlot", bc=0, double_speed=True
            )
            assert not c
            rec("S2cR_Release_WorkingReclaim360", cyc)

            # ReleaseWorkingSlot (committed retained at 360/360)
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_ReleaseWorkingSlot", bc=1, double_speed=True
            )
            assert not c
            rec("S2cR_Release_CommittedRetain360", cyc)

            # SwapWorkingSlots at 360/360
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_SwapWorkingSlots", bc=2, de=359, double_speed=True
            )
            assert not c
            rec("S2cR_Swap_360mon", cyc)

            # BuildAllocationMap at 360/360
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_BuildAllocationMap", a=0x0F, double_speed=True
            )
            assert not c
            rec("S2cR_BuildAllocMap_360mon", cyc)

    print("\n=== S2c-R Detailed CGB Double-Speed Benchmarks (3 reps; 140,448 cyc/frame) ===")
    for k, vals in results.items():
        med = statistics.median(vals)
        print(
            f"  {k:34s}: min={min(vals):7d}  med={med:8.1f}  max={max(vals):7d}  "
            f"({med / CYCLES_PER_FRAME_DBL:.3f} f)"
        )
    assert all(len(v) == reps for v in results.values())
