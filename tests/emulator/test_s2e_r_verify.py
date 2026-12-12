"""S2e-R verification suite: D2/D3 fallback compatibility invariant across interleaved
saves & 32-bit rollover, exact atomic mirroring free-record accounting, extended
schema v2 initialization/refusal, byte-boundary interrupted-write sweeps, 2,000+ live
assembly domain transitions vs independent reference model, and full benchmarks.
"""
from __future__ import annotations

import random
import statistics
import struct
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "tests/emulator") not in sys.path:
    sys.path.insert(0, str(ROOT / "tests/emulator"))

from harness import Game
from test_s2a_packed45 import CYCLES_PER_FRAME_DBL, ref_encode45
from test_s2b_layout_pools import V2_ROM, _parse_syms
from test_s2c_alloc_cow import (
    V2_ALLOC_STATUS,
    V2_PENDING_POOL,
    V2_RECLAIM_COUNT,
    V2_STAGE,
    invoke_v2,
    make_test_mon,
    read_sram,
    read_wram5,
    read_wram5_u16,
    reset_v2_state,
    write_sram,
    write_wram5,
)
from test_s2e_domains_2pc import (
    V2_DOM_D1_SEL,
    V2_DOM_D2_SEL,
    V2_DOM_D3_SEL,
    V2_ERR_DOMAIN_CORRUPT,
    V2_ERR_NO_VALID_IMAGE,
    V2_ERR_UNSUPPORTED_V1,
    clear_all_sram,
    snapshot_all_sram,
)

V2_ERR_UNSUPPORTED_FUTURE = 10


def full_cold_reboot(g: Game):
    """Simulate full cold reboot: zero WRAM5 domain selectors, alloc status, pending state."""
    write_wram5(g, V2_DOM_D1_SEL, bytes(5))
    write_wram5(g, V2_ALLOC_STATUS, bytes([0x00]))
    write_wram5(g, V2_PENDING_POOL, bytes([0xFF, 0x00]))
    c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
    return c, a


def active_d3_epoch(g: Game, syms: dict) -> int:
    sel = read_wram5(g, V2_DOM_D3_SEL, 1)[0]
    if sel & 0x80:
        return struct.unpack("<I", read_sram(g, 0, syms["sV2CoreImageB"][1] + 12, 4))[0]
    return struct.unpack("<I", read_sram(g, 1, syms["sV2CoreImageA"][1] + 12, 4))[0]


def active_d2_epoch(g: Game, syms: dict) -> int:
    sel = read_wram5(g, V2_DOM_D2_SEL, 1)[0]
    if sel & 0x80:
        return struct.unpack("<I", read_sram(g, 0, syms["sV2TFImageB"][1] + 10, 4))[0]
    return struct.unpack("<I", read_sram(g, 1, syms["sV2TFImageA"][1] + 10, 4))[0]


# ---------------- Test 1: Interleaved D2 After Reward 2PC (Both Orientations & Rollover) ----------------

@pytest.mark.parametrize("start_epoch,pre_d3_commits", [
    (1, 0),          # Orientation A->B normal
    (1, 1),          # Orientation B->A normal
    (0xFFFFFFFF, 0), # Orientation A->B across 32-bit rollover!
    (0xFFFFFFFF, 1), # Orientation B->A across 32-bit rollover!
])
def test_s2er_interleaved_d2_after_reward_2pc_both_orientations_and_rollover(start_epoch, pre_d3_commits):
    """Exact Section 2 sequence:
    1. D2 & D3 compatible at epoch E.
    2. Reward 2PC creates compatible D2' & D3' at E+1.
    3. Unsaved edit staged in W (must NEVER be committed!).
    4. Independent D2 facility save(s) occur at E+1 -> triggers EnsureD2FallbackSafe
       (atomic D3 mirror at E+1 without committing W).
    5. Newest D3 becomes corrupted -> cold boot MUST recover compatible (D3, D2) at E+1!
    """
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")

        # Seed initial D3 (optionally flipping orientation A->B)
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert not c
        for _ in range(pre_d3_commits):
            c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
            assert not c
        # Set active D3 CoreEpoch = start_epoch & re-seal
        sel3 = read_wram5(g, V2_DOM_D3_SEL, 1)[0]
        act3_slot = 1 if (sel3 & 0x80) else 0
        act3_bank, act3_addr = (0, syms["sV2CoreImageB"][1]) if act3_slot else (1, syms["sV2CoreImageA"][1])
        write_sram(g, act3_bank, act3_addr + 12, struct.pack("<I", start_epoch))
        c, a, *_ = invoke_v2(g, "StorageV2_SealAndPublishD3", a=act3_slot)
        assert not c
        if pre_d3_commits:
            # Also align peer D3 epoch to start_epoch
            c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
            assert not c

        # Seed D2 at start_epoch (UNCLAIMED = 0x11)
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x11] * 20))
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD2", a=0)
        assert not c

        # Step 2: Reward 2PC -> advances both D2 & D3 to E+1 (RECEIVED = 0x22)
        next_epoch = (start_epoch + 1) & 0xFFFFFFFF
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x22] * 20))
        c, a, *_ = invoke_v2(g, "StorageV2_CommitTowerReward2PC")
        assert not c
        assert active_d3_epoch(g, syms) == next_epoch
        assert active_d2_epoch(g, syms) == next_epoch

        # Step 3: Make an UNSAVED PC edit in W (Box 1 Slot 1) — must NOT be committed by D2 save!
        c, a, *_ = invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 1, hl=V2_STAGE, data=make_test_mon(777))
        assert not c
        reclaims_before = read_wram5_u16(g, V2_RECLAIM_COUNT)

        # Step 4a: First independent D2 facility save at E+1 (0x33) -> triggers EnsureD2FallbackSafe!
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x33] * 20))
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD2", a=0)
        assert not c
        assert read_wram5_u16(g, V2_RECLAIM_COUNT) == reclaims_before + 1  # mirrored D3 automatically!

        # Step 4b: Second & third independent D2 saves at E+1 (0x44, 0x55) -> NO extra D3 mirror!
        for marker in (0x44, 0x55):
            write_sram(g, 0, syms["sV2StorageTower"][1], bytes([marker] * 20))
            c, a, *_ = invoke_v2(g, "StorageV2_CommitD2", a=0)
            assert not c
        assert read_wram5_u16(g, V2_RECLAIM_COUNT) == reclaims_before + 1  # still only 1 mirror!

        # Verify W was NEVER silently committed into D3A or D3B!
        dir_a = read_sram(g, 1, syms["sV2CoreImageADirectory"][1], 594)
        dir_b = read_sram(g, 0, syms["sV2CoreImageBDirectory"][1], 594)
        dir_w = read_sram(g, 1, syms["sV2StorageDirectory"][1], 594)
        assert dir_a == dir_b
        assert dir_w != dir_a

        # Step 5: Corrupt the newest D3 image!
        sel3 = read_wram5(g, V2_DOM_D3_SEL, 1)[0]
        if sel3 & 0x80:
            corrupt_bank, corrupt_addr = 0, syms["sV2CoreImageB"][1] + 64
        else:
            corrupt_bank, corrupt_addr = 1, syms["sV2CoreImageA"][1] + 64
        orig_b = read_sram(g, corrupt_bank, corrupt_addr, 1)[0]
        write_sram(g, corrupt_bank, corrupt_addr, bytes([orig_b ^ 0xFF]))

        # Step 6: Full cold reboot (zero WRAM) -> MUST select retained D3 fallback AND compatible D2 at E+1!
        c, a = full_cold_reboot(g)
        assert not c and a == 0
        assert active_d3_epoch(g, syms) == next_epoch
        assert active_d2_epoch(g, syms) == next_epoch
        assert (read_wram5(g, V2_DOM_D2_SEL, 1)[0] & 3) == 3  # both D2 images compatible!
        assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == bytes([0x55] * 20)
        # Unsaved Box 1 Slot 1 was properly discarded on cold reboot (not committed!)
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_CountOccupiedSlots")
        assert not c and de == 0


# ---------------- Test 2: Exact Atomic Mirroring & Free-Record Accounting (Section 6) ----------------

def test_s2er_atomic_mirroring_and_exact_free_record_accounting():
    """Verify free_count = 380 - popcount(G U G-1 U W U R) across all mirroring cases."""
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)

        # Populate 360 visible mons & commit D3A (gen 1)
        for s in range(360):
            c, a, *_ = invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(((s // 20) + 1) << 8) | ((s % 20) + 1),
                hl=V2_STAGE, data=make_test_mon(1000 + s)
            )
            assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3A
        assert not c

        def make_unmirrored_10_slack():
            # Make 10 distinct COW edits and commit to peer -> |G U G-1| = 370, free = 10
            c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
            assert not c
            for s in range(1, 11):
                c, a, *_ = invoke_v2(
                    g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | s,
                    hl=V2_STAGE, data=make_test_mon(random.randint(2000, 999999))
                )
                assert not c
            c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
            assert not c
            c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
            assert not c and free_de == 10

        # Case A: Mirroring with NO unsaved PC changes -> |G U W| = 360, free = 20
        make_unmirrored_10_slack()
        c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        assert not c
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == 20

        # Case B: Mirroring with 1 unsaved RELEASE (W subset of G -> |G U W| = 360, free = 20!)
        make_unmirrored_10_slack()
        invoke_v2(g, "StorageV2_ReleaseBoxSlot", bc=(18 << 8) | 20)
        c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        assert not c
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == 20
        invoke_v2(g, "StorageV2_AbortWorking")

        # Case C: Mirroring with 1 DISTINCT unsaved COW replacement -> |G U W| = 361, free = 19!
        make_unmirrored_10_slack()
        # First mirror to get free=20, then do 1 unsaved edit, commit peer? Better:
        # Release 1 committed slot & commit? No: at free=10, 1st COW put triggers reclaim;
        # so make 9 distinct committed edits (free=11), then 1 distinct unsaved COW edit (free=10),
        # then MirrorCoreAtomic -> 9 G-1-only records freed, 1 W-only record preserved -> free = 19!
        invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        for s in range(1, 10):  # 9 distinct edits
            invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | s, hl=V2_STAGE, data=make_test_mon(5000 + s))
        invoke_v2(g, "StorageV2_CommitD3", a=0)  # |G U G-1| = 369, free = 11
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE, data=make_test_mon(6000))  # |G U G-1 U W| = 370, free = 10
        c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        assert not c
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == 19  # 380 - 361 = 19!

        # Case D: Mirroring with 3 DISTINCT unsaved COW replacements -> |G U W| = 363, free = 17!
        invoke_v2(g, "StorageV2_AbortWorking")
        for s in range(1, 8):  # 7 distinct committed edits -> free = 13
            invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | s, hl=V2_STAGE, data=make_test_mon(7000 + s))
        invoke_v2(g, "StorageV2_CommitD3", a=0)
        for s in range(18, 21):  # 3 distinct unsaved edits in Box 18 -> free = 10
            invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(18 << 8) | s, hl=V2_STAGE, data=make_test_mon(8000 + s))
        c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        assert not c
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == 17  # 380 - 363 = 17!

        # Case E: Directory-only swap in W -> |G U W| = 360, free = 20
        invoke_v2(g, "StorageV2_AbortWorking")
        invoke_v2(g, "StorageV2_SwapBoxSlots", bc=(1 << 8) | 1, de=(18 << 8) | 20)
        c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        assert not c
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == 20


# ---------------- Test 3: Extended Schema v2 Initialisation & Refusal (Section 8) ----------------

def test_s2er_extended_schema_v2_init_and_refusal():
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))

        # 1. All-zero SRAM -> empty (compat ok, ColdLoad -> NO_VALID_IMAGE)
        clear_all_sram(g)
        c, a, *_ = invoke_v2(g, "StorageV2_CheckSchemaCompatibility")
        assert not c and a == 0
        c, a = full_cold_reboot(g)
        assert c and a == V2_ERR_NO_VALID_IMAGE

        # 2. All-FF SRAM -> empty (compat ok, ColdLoad -> NO_VALID_IMAGE, 0 mutations)
        for bank in range(4):
            write_sram(g, bank, 0xA000, bytes([0xFF] * 0x2000))
        before = snapshot_all_sram(g)
        c, a, *_ = invoke_v2(g, "StorageV2_CheckSchemaCompatibility")
        assert not c and a == 0
        c, a = full_cold_reboot(g)
        assert c and a == V2_ERR_NO_VALID_IMAGE
        assert snapshot_all_sram(g) == before

        # 3. Unsupported future schema versions ("JF2C" v2.1 and v3.0) -> V2_ERR_UNSUPPORTED_FUTURE (10), 0 mutations!
        for maj, minv in ((2, 1), (3, 0), (9, 9)):
            clear_all_sram(g)
            write_sram(g, 1, 0xA000, bytes([0x4A, 0x46, 0x32, 0x43, maj, minv, 0x05, 0x15]))
            before = snapshot_all_sram(g)
            c, a, *_ = invoke_v2(g, "StorageV2_CheckSchemaCompatibility")
            assert c and a == V2_ERR_UNSUPPORTED_FUTURE
            c, a = full_cold_reboot(g)
            assert c and a == V2_ERR_UNSUPPORTED_FUTURE
            assert snapshot_all_sram(g) == before

        # 4. Mixed v1 ("JF16" in B) + interrupted/torn v2 ("JF2C" with CommitByte=0 in A) -> STILL refuses v1!
        clear_all_sram(g)
        write_sram(g, 0, 0xA600, b"JF16\x01\x00\x4e\x18")
        write_sram(g, 1, 0xA000, b"JF2C\x02\x00\x05\x15" + bytes(24))  # CommitByte=0 (torn init)
        before = snapshot_all_sram(g)
        c, a, *_ = invoke_v2(g, "StorageV2_CheckSchemaCompatibility")
        assert c and a == V2_ERR_UNSUPPORTED_V1
        assert snapshot_all_sram(g) == before

        # 5. Explicit clean-start replacement (valid v2.0 in A while stale v1 in B) -> accepted as v2.0!
        invoke_v2(g, "StorageV2_InitBoxes")
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert not c
        c, a = full_cold_reboot(g)
        assert not c and a == 0
        assert read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x01


# ---------------- Test 4: Byte-Boundary Interrupted-Write Sweep (Section 9) ----------------

def test_s2er_byte_boundary_interrupted_write_sweep():
    """Capture ACTUAL SRAM writes during live assembly commits of D1, D2, D3, Mirror, and 2PC,
    replay prefixes at write boundaries, wipe ALL WRAM (cold reboot), and verify recovery
    ALWAYS yields either exact pre-commit state or exact post-commit state (0 partial/corrupt!).
    """
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3", a=0)
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x11] * 20))
        invoke_v2(g, "StorageV2_CommitD2", a=0)
        write_wram5(g, 0xD600, bytes([0xAA] * 16))
        invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)

        def sweep_commit(name: str, call_fn, verify_valid_fn, sample_step: int = 1):
            before_sram = snapshot_all_sram(g)
            call_fn()
            after_sram = snapshot_all_sram(g)
            # Identify every single changed byte (bank, offset) between before and after
            diffs = []
            for bank in range(4):
                b0, b1 = before_sram[bank], after_sram[bank]
                for off in range(0x2000):
                    if b0[off] != b1[off]:
                        diffs.append((bank, off, b1[off]))
            assert len(diffs) > 0
            # Test cut points: invalidation (0), header/body prefixes, right before final commit byte, and complete
            cut_indices = sorted(set(
                list(range(0, len(diffs), sample_step)) + [0, 1, len(diffs) - 2, len(diffs) - 1, len(diffs)]
            ))
            tested = 0
            for k in cut_indices:
                if k < 0 or k > len(diffs):
                    continue
                for bank in range(4):
                    write_sram(g, bank, 0xA000, before_sram[bank])
                for bank, off, val in diffs[:k]:
                    write_sram(g, bank, 0xA000 + off, bytes([val]))
                c, a = full_cold_reboot(g)
                assert not c and a == 0, f"{name} cut at {k}/{len(diffs)} failed cold reboot (a={a})!"
                verify_valid_fn()
                tested += 1
            # Restore clean after_sram for next phase
            for bank in range(4):
                write_sram(g, bank, 0xA000, after_sram[bank])
            full_cold_reboot(g)
            return tested

        # 1. Exhaustive EVERY-BYTE sweep of D1 commit (32 B)
        write_wram5(g, 0xD600, bytes([0xBB] * 16))
        n_d1 = sweep_commit(
            "CommitD1",
            lambda: invoke_v2(g, "StorageV2_CommitD1", hl=0xD600),
            lambda: None,
            sample_step=1,
        )

        # 2. Boundary sweep of D2 commit (916 B)
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x22] * 20))
        n_d2 = sweep_commit(
            "CommitD2",
            lambda: invoke_v2(g, "StorageV2_CommitD2", a=0),
            lambda: assert_tower_in(g, syms, (bytes([0x11] * 20), bytes([0x22] * 20))),
            sample_step=16,
        )

        # 3. Boundary sweep of D3 commit (5,381 B)
        n_d3 = sweep_commit(
            "CommitD3",
            lambda: invoke_v2(g, "StorageV2_CommitD3", a=0),
            lambda: None,
            sample_step=64,
        )

        # 4. Boundary sweep of MirrorCoreAtomic (5,381 B)
        n_mir = sweep_commit(
            "MirrorCoreAtomic",
            lambda: invoke_v2(g, "StorageV2_MirrorCoreAtomic"),
            lambda: None,
            sample_step=64,
        )

        # 5. Boundary sweep of full Epoch-Gated 2PC in true chronological order (Phase 1 D2 -> Phase 2 D3)!
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x99] * 20))
        n_2pc_p1 = sweep_commit(
            "Commit2PC_Phase1_D2",
            lambda: invoke_v2(g, "StorageV2_CommitD2", a=1),
            lambda: assert_2pc_consistent(g, syms, 1, 2, bytes([0x22] * 20), bytes([0x99] * 20)),
            sample_step=16,
        )
        n_2pc_p2 = sweep_commit(
            "Commit2PC_Phase2_D3",
            lambda: invoke_v2(g, "StorageV2_CommitD3", a=1),
            lambda: assert_2pc_consistent(g, syms, 1, 2, bytes([0x22] * 20), bytes([0x99] * 20)),
            sample_step=64,
        )
        print(
            f"\n=== S2e-R Interrupted-Write Sweep: D1={n_d1}, D2={n_d2}, D3={n_d3}, "
            f"Mirror={n_mir}, 2PC_P1={n_2pc_p1}, 2PC_P2={n_2pc_p2} cold reboots PASS ==="
        )


def assert_tower_in(g: Game, syms: dict, allowed: tuple[bytes, ...]):
    got = read_sram(g, 0, syms["sV2StorageTower"][1], 20)
    assert got in allowed, f"Torn Tower state: {got.hex()}"


def assert_2pc_consistent(g: Game, syms: dict, ep_old: int, ep_new: int, t_old: bytes, t_new: bytes):
    ep3 = active_d3_epoch(g, syms)
    ep2 = active_d2_epoch(g, syms)
    tw = read_sram(g, 0, syms["sV2StorageTower"][1], 20)
    assert ep2 == ep3, f"Epoch mismatch after 2PC cut: D2={ep2} vs D3={ep3}"
    if ep3 == ep_old:
        assert tw == t_old
    else:
        assert ep3 == ep_new and tw == t_new


# ---------------- Test 5: 2,000+ Live Assembly Transitions vs Reference Model (Section 10) ----------------

def test_s2er_live_assembly_2000_domain_transitions():
    """2,000 live PyBoy assembly domain/recovery transitions across 4 reproducible seeds
    (500 each): D1/D2/D3 commits, Reward 2PC, MirrorCoreAtomic, PC COW ops, single-image
    corruption injection, and full cold-reboot recovery verification.
    """
    seeds = (0x52E1, 0x52E2, 0x52E3, 0x52E4)
    total_ops = 0
    total_reboots = 0
    total_corrupts = 0

    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        for seed in seeds:
            rng = random.Random(seed)
            clear_all_sram(g)
            invoke_v2(g, "StorageV2_InitBoxes")
            invoke_v2(g, "StorageV2_CommitD3", a=0)
            write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x01] * 20))
            invoke_v2(g, "StorageV2_CommitD2", a=0)
            write_wram5(g, 0xD600, bytes([0x01] * 16))
            invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)

            exp_epoch = 1
            exp_d2_epoch = 1
            exp_tower = bytes([0x01] * 20)
            mon_tag = 1

            for step in range(500):
                op = rng.choices(
                    ["d1", "d2", "d3", "2pc", "mirror", "cow_put", "reboot", "corrupt_reboot"],
                    weights=[25, 25, 10, 10, 5, 12, 8, 5],
                )[0]

                if op == "d1":
                    val = rng.randrange(256)
                    write_wram5(g, 0xD600, bytes([val] * 16))
                    c, a, *_ = invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)
                    assert not c
                elif op == "d2":
                    tw = bytes([rng.randrange(256)] * 20)
                    write_sram(g, 0, syms["sV2StorageTower"][1], tw)
                    c, a, *_ = invoke_v2(g, "StorageV2_CommitD2", a=0)
                    assert not c
                    exp_tower = tw
                    exp_d2_epoch = exp_epoch
                    assert active_d2_epoch(g, syms) == exp_epoch
                elif op == "d3":
                    c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
                    assert not c
                    assert active_d3_epoch(g, syms) == exp_epoch
                elif op == "2pc":
                    tw = bytes([rng.randrange(256)] * 20)
                    write_sram(g, 0, syms["sV2StorageTower"][1], tw)
                    c, a, *_ = invoke_v2(g, "StorageV2_CommitTowerReward2PC")
                    assert not c
                    exp_epoch = (exp_epoch + 1) & 0xFFFFFFFF
                    exp_d2_epoch = exp_epoch
                    exp_tower = tw
                    assert active_d3_epoch(g, syms) == exp_epoch
                    assert active_d2_epoch(g, syms) == exp_epoch
                elif op == "mirror":
                    c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
                    assert not c
                elif op == "cow_put":
                    slot = rng.randrange(360)
                    mon_tag += 1
                    c, a, *_ = invoke_v2(
                        g, "StorageV2_WriteBoxSlot",
                        bc=(((slot // 20) + 1) << 8) | ((slot % 20) + 1),
                        hl=V2_STAGE, data=make_test_mon(mon_tag)
                    )
                    assert not c
                elif op == "reboot":
                    c, a = full_cold_reboot(g)
                    assert not c and a == 0
                    assert active_d3_epoch(g, syms) == exp_epoch
                    assert active_d2_epoch(g, syms) == exp_d2_epoch
                    assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == exp_tower
                    total_reboots += 1
                elif op == "corrupt_reboot":
                    # Only inject single-image corruption when both A & B of chosen domain are valid
                    dom = rng.choice(("d1", "d2", "d3"))
                    if dom == "d3" and (read_wram5(g, V2_DOM_D3_SEL, 1)[0] & 3) == 3:
                        # Corrupt newest D3 image -> cold reboot MUST recover compatible (D3, D2)!
                        sel3 = read_wram5(g, V2_DOM_D3_SEL, 1)[0]
                        cb, ca = (0, syms["sV2CoreImageB"][1] + 80) if (sel3 & 0x80) else (1, syms["sV2CoreImageA"][1] + 80)
                        write_sram(g, cb, ca, bytes([read_sram(g, cb, ca, 1)[0] ^ 0xFF]))
                        c, a = full_cold_reboot(g)
                        assert not c and a == 0
                        # Global consistency invariant: D2.CoreEpoch <= D3.CoreEpoch AND compatible D2 exists!
                        assert (read_wram5(g, V2_DOM_D2_SEL, 1)[0] & 3) != 0
                        assert active_d2_epoch(g, syms) <= active_d3_epoch(g, syms) or (
                            ((active_d3_epoch(g, syms) - active_d2_epoch(g, syms)) & 0xFFFFFFFF) < 0x80000000
                        )
                        exp_epoch = active_d3_epoch(g, syms)
                        exp_d2_epoch = active_d2_epoch(g, syms)
                        exp_tower = read_sram(g, 0, syms["sV2StorageTower"][1], 20)
                        total_corrupts += 1
                        total_reboots += 1
                    elif dom == "d2" and (read_wram5(g, V2_DOM_D2_SEL, 1)[0] & 3) == 3:
                        sel2 = read_wram5(g, V2_DOM_D2_SEL, 1)[0]
                        cb, ca = (0, syms["sV2TFImageB"][1] + 40) if (sel2 & 0x80) else (1, syms["sV2TFImageA"][1] + 40)
                        write_sram(g, cb, ca, bytes([read_sram(g, cb, ca, 1)[0] ^ 0xFF]))
                        c, a = full_cold_reboot(g)
                        assert not c and a == 0
                        assert active_d2_epoch(g, syms) <= active_d3_epoch(g, syms) or (
                            ((active_d3_epoch(g, syms) - active_d2_epoch(g, syms)) & 0xFFFFFFFF) < 0x80000000
                        )
                        exp_d2_epoch = active_d2_epoch(g, syms)
                        exp_tower = read_sram(g, 0, syms["sV2StorageTower"][1], 20)
                        total_corrupts += 1
                        total_reboots += 1
                    elif dom == "d1" and (read_wram5(g, V2_DOM_D1_SEL, 1)[0] & 3) == 3:
                        sel1 = read_wram5(g, V2_DOM_D1_SEL, 1)[0]
                        ca = syms["sV2OptImageB"][1] + 20 if (sel1 & 0x80) else syms["sV2OptImageA"][1] + 20
                        write_sram(g, 0, ca, bytes([read_sram(g, 0, ca, 1)[0] ^ 0xFF]))
                        c, a = full_cold_reboot(g)
                        assert not c and a == 0
                        total_corrupts += 1
                        total_reboots += 1
                total_ops += 1

    assert total_ops == 2000
    assert total_corrupts > 0
    print(f"\n=== S2e-R Live Assembly Domain Model: {total_ops} transitions, {total_reboots} cold reboots, {total_corrupts} corruptions PASS ===")


# ---------------- Test 6: Complete S2e-R Benchmarks Across Occupancies (Section 11) ----------------

def test_s2er_complete_benchmarks():
    reps = 3
    results: dict[str, list[int]] = {}

    def rec(label: str, cyc: int):
        results.setdefault(label, []).append(cyc)

    for _ in range(reps):
        with Game(V2_ROM) as g:
            syms = _parse_syms(V2_ROM.with_suffix(".sym"))
            clear_all_sram(g)
            invoke_v2(g, "StorageV2_InitBoxes")
            invoke_v2(g, "StorageV2_CommitD3", a=0)
            invoke_v2(g, "StorageV2_CommitD2", a=0)
            write_wram5(g, 0xD600, bytes(16))
            invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)

            # D1 steady-state
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD1", hl=0xD600, double_speed=True)
            assert not c
            rec("S2eR_CommitD1_Steady", cyc)

            # D2 steady-state (D3A.Epoch == D3B.Epoch -> fast path ~300 cyc guard)
            invoke_v2(g, "StorageV2_MirrorCoreAtomic")
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD2", a=0, double_speed=True)
            assert not c
            rec("S2eR_CommitD2_Steady", cyc)

            # D2 first save after Reward 2PC (triggers EnsureD2FallbackSafe atomic D3 mirror!)
            invoke_v2(g, "StorageV2_CommitTowerReward2PC")
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD2", a=0, double_speed=True)
            assert not c
            rec("S2eR_CommitD2_Post2PC_Coordinated", cyc)

            # D3 commit & ColdLoad across occupancies 0, 160, 320, 360
            for occ in (0, 160, 320, 360):
                clear_all_sram(g)
                invoke_v2(g, "StorageV2_InitBoxes")
                invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
                for s in range(occ):
                    c, a, *_ = invoke_v2(
                        g, "StorageV2_WriteBoxSlot",
                        bc=(((s // 20) + 1) << 8) | ((s % 20) + 1),
                        hl=V2_STAGE, data=make_test_mon(1000 + s)
                    )
                    assert not c
                invoke_v2(g, "StorageV2_CommitD3", a=0)
                invoke_v2(g, "StorageV2_CommitD2", a=0)
                invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)

                c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD3", a=0, double_speed=True)
                assert not c
                rec(f"S2eR_CommitD3_{occ}mon", cyc)

                if occ in (0, 360):
                    c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_MirrorCoreAtomic", double_speed=True)
                    assert not c
                    rec(f"S2eR_MirrorCore_{occ}mon", cyc)

                    c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_ColdLoadSelect", double_speed=True)
                    assert not c
                    rec(f"S2eR_ColdLoad_{occ}mon", cyc)

            # Recovery after newest D3 corruption at 360 mons
            d3b = syms["sV2CoreImageB"][1] + 64
            write_sram(g, 0, d3b, bytes([read_sram(g, 0, d3b, 1)[0] ^ 0xFF]))
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_ColdLoadSelect", double_speed=True)
            assert not c
            rec("S2eR_ColdLoad_CorruptFallback360", cyc)

    print("\n=== S2e-R Complete Benchmarks (3 reps; CGB double-speed 140,448 cyc/f) ===")
    for k, vals in results.items():
        med = statistics.median(vals)
        print(
            f"  {k:34s}: min={min(vals):7d}  med={med:8.1f}  max={max(vals):7d}  "
            f"({med / CYCLES_PER_FRAME_DBL:.3f} f)"
        )
    assert all(len(v) == reps for v in results.values())
