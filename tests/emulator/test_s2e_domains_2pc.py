"""S2e isolated 3-Domain A/B Save Engine, Epoch-Gated 2PC, Rollover-Safe Epoch,
Safe Committed-Image Mirroring & M1 Schema v1 Refusal tests & benchmarks.

Exercises engine/pc/storage_v2_domains.asm inside tests/storage/storage_v2.gbc.
"""
from __future__ import annotations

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
    V2_STAGE,
    invoke_v2,
    make_test_mon,
    read_sram,
    read_wram5,
    reset_v2_state,
    write_sram,
    write_wram5,
)

V2_DOM_D1_SEL = 0xD55B
V2_DOM_D2_SEL = 0xD55C
V2_DOM_D3_SEL = 0xD55D

V2_ERR_UNSUPPORTED_V1 = 7
V2_ERR_DOMAIN_CORRUPT = 8
V2_ERR_NO_VALID_IMAGE = 9


def clear_all_sram(g: Game):
    for bank in range(4):
        write_sram(g, bank, 0xA000, bytes(0x2000))
    reset_v2_state(g)
    write_wram5(g, V2_DOM_D1_SEL, bytes(5))


def snapshot_all_sram(g: Game) -> list[bytes]:
    return [read_sram(g, bank, 0xA000, 0x2000) for bank in range(4)]


# ---------------- Test 1: Rollover-Safe 32-Bit Modular Ordering ----------------

def test_s2e_rollover_safe_u32_and_epoch_ordering():
    with Game(V2_ROM) as g:
        reset_v2_state(g)
        a_addr = 0xD600
        b_addr = 0xD604

        cases = [
            # (A, B, expected: 0=eq, 1=A>B, -1=A<B)
            (0, 0, 0),
            (1, 0, 1),
            (0, 1, -1),
            (0xFFFFFFFF, 0xFFFFFFFE, 1),
            (0x00000000, 0xFFFFFFFF, 1),   # rollover: 0 > 0xFFFFFFFF!
            (0x00000001, 0xFFFFFFFF, 1),   # rollover: 1 > 0xFFFFFFFF!
            (0xFFFFFFFF, 0x00000000, -1),  # rollover: 0xFFFFFFFF < 0!
            (0xFFFFFFFE, 0x00000001, -1),
            (0x7FFFFFFF, 0x00000000, 1),
            (0x80000000, 0x00000000, -1),
        ]
        for va, vb, exp in cases:
            write_wram5(g, a_addr, struct.pack("<I", va))
            write_wram5(g, b_addr, struct.pack("<I", vb))
            c, _, *_ = invoke_v2(g, "StorageV2_CompareU32Mod", hl=a_addr, de=b_addr)
            z = bool(g.gb.register_file.F & 0x80)
            if exp == 0:
                assert z and not c, f"{va:#x} vs {vb:#x}: expected eq"
            elif exp == 1:
                assert not z and not c, f"{va:#x} vs {vb:#x}: expected >"
            else:
                assert not z and c, f"{va:#x} vs {vb:#x}: expected <"

        # IncU32 rollover 0xFFFFFFFE -> 0xFFFFFFFF -> 0x00000000 -> 0x00000001
        write_wram5(g, a_addr, struct.pack("<I", 0xFFFFFFFE))
        for exp_val in (0xFFFFFFFF, 0x00000000, 0x00000001):
            invoke_v2(g, "StorageV2_IncU32", hl=a_addr)
            got = struct.unpack("<I", read_wram5(g, a_addr, 4))[0]
            assert got == exp_val


# ---------------- Test 2: M1 Schema v1 Detection & Safe Refusal ----------------

def test_s2e_m1_schema_v1_detection_and_safe_refusal():
    with Game(V2_ROM) as g:
        for bank, addr in ((1, 0xA000), (0, 0xA600)):
            clear_all_sram(g)
            # Plant M9 v1 header "JF16" + non-zero payload
            v1_hdr = b"JF16\x01\x00\x4e\x18" + bytes(range(1, 25))
            write_sram(g, bank, addr, v1_hdr)
            before = snapshot_all_sram(g)

            c, a, *_ = invoke_v2(g, "StorageV2_CheckSchemaCompatibility")
            assert c and a == V2_ERR_UNSUPPORTED_V1
            assert snapshot_all_sram(g) == before, "M1 refusal mutated SRAM!"

            c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
            assert c and a == V2_ERR_UNSUPPORTED_V1
            assert snapshot_all_sram(g) == before, "ColdLoadSelect mutated v1 SRAM!"


# ---------------- Test 3: Independent D1/D2/D3 Commits & Single-Domain Corruption ----------------

def test_s2e_independent_d1_d2_d3_commits_and_single_domain_corruption():
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")

        # Initial commits: D3A (gen 1, ep 1), D2A (gen 1, ep 1), D1A (gen 1)
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert not c and a == 0
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x11] * 20))
        write_sram(g, 1, syms["sV2StorageFactoryControls"][1], bytes([0x22] * 12))
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD2", a=0)
        assert not c and a == 0
        opt1 = bytes(range(0x10, 0x20))
        write_wram5(g, 0xD600, opt1)
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)
        assert not c and a == 0

        # Second commits: D3B (gen 2, w/ mon in Box 18 Slot 20), D2B (gen 2), D1B (gen 2)
        mon18 = make_test_mon(512)
        c, a, *_ = invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE, data=mon18)
        assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert not c and a == 0

        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x33] * 20))
        write_sram(g, 1, syms["sV2StorageFactoryControls"][1], bytes([0x44] * 12))
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD2", a=0)
        assert not c and a == 0

        opt2 = bytes(range(0xA0, 0xB0))
        write_wram5(g, 0xD600, opt2)
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)
        assert not c and a == 0

        # Cold load selects B for all 3 domains (gen 2)
        write_wram5(g, V2_DOM_D1_SEL, bytes(5))
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c and a == 0
        assert read_wram5(g, V2_DOM_D1_SEL, 1)[0] == 0x83
        assert read_wram5(g, V2_DOM_D2_SEL, 1)[0] == 0x83
        assert read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x83
        assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == bytes([0x33] * 20)

        # Single-domain corruption: corrupt D1B -> D1 falls back to A, D2B & D3B unaffected!
        d1b_addr = syms["sV2OptImageB"][1]
        saved_d1b = read_sram(g, 0, d1b_addr, 32)
        write_sram(g, 0, d1b_addr + 20, bytes([saved_d1b[20] ^ 0xFF]))
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c
        assert read_wram5(g, V2_DOM_D1_SEL, 1)[0] == 0x01  # D1A only
        assert read_wram5(g, V2_DOM_D2_SEL, 1)[0] == 0x83  # D2B intact
        assert read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x83  # D3B intact
        write_sram(g, 0, d1b_addr, saved_d1b)

        # Single-domain corruption: corrupt D2B -> D2 falls back to A (0x11), D1B & D3B intact!
        d2b_addr = syms["sV2TFImageB"][1]
        saved_d2b = read_sram(g, 0, d2b_addr, 916)
        write_sram(g, 0, d2b_addr + 100, bytes([saved_d2b[100] ^ 0x01]))
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c
        assert read_wram5(g, V2_DOM_D2_SEL, 1)[0] == 0x01  # D2A only
        assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == bytes([0x11] * 20)
        assert read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x83
        write_sram(g, 0, d2b_addr, saved_d2b)

        # Comprehensive source-envelope check: corrupt active D3B -> CommitD3 refuses BEFORE touching D3A!
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c and read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x83
        d3b_addr = syms["sV2CoreImageB"][1]
        d3a_before = read_sram(g, 1, syms["sV2CoreImageA"][1], 5381)
        b_byte = read_sram(g, 0, d3b_addr + 100, 1)[0]
        write_sram(g, 0, d3b_addr + 100, bytes([b_byte ^ 0x80]))
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert c and a == V2_ERR_DOMAIN_CORRUPT
        # Healthy fallback D3A is 100% untouched!
        assert read_sram(g, 1, syms["sV2CoreImageA"][1], 5381) == d3a_before
        # ColdLoadSelect cleanly recovers healthy D3A!
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c and read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x01


# ---------------- Test 4: Epoch-Gated 2PC Reward Duplication & Loss Prevention ----------------

def test_s2e_epoch_gated_2pc_reward_duplication_and_loss_prevention():
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")

        # Initial D3A + D2A at CoreEpoch = 1, then advance CoreEpoch to 0xFFFFFFFF to test rollover during 2PC!
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert not c
        # Patch D3A CoreEpoch = 0xFFFFFFFF & re-seal via SealAndPublishD3 (internal test setup)
        d3a = syms["sV2CoreImageA"][1]
        write_sram(g, 1, d3a + 12, struct.pack("<I", 0xFFFFFFFF))
        c, a, *_ = invoke_v2(g, "StorageV2_SealAndPublishD3", a=0)
        assert not c

        # Commit D2A with Tower reward = UNCLAIMED (0x01) at CoreEpoch = 0xFFFFFFFF
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x01] * 20))
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD2", a=0)
        assert not c

        # --- Fault A: Power cut AFTER Phase 1 (D2B committed w/ RECEIVED_REWARD & CoreEpoch=0x00000000),
        #              BEFORE Phase 2 (D3B not committed, D3A stays at CoreEpoch=0xFFFFFFFF) ---
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x99] * 20))  # RECEIVED_REWARD
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD2", a=1)  # Phase 1 only (bumps CoreEpoch -> 0x00000000)
        assert not c
        # Verify D2B has CoreEpoch == 0x00000000
        d2b_ep = struct.unpack("<I", read_sram(g, 0, syms["sV2TFImageB"][1] + 10, 4))[0]
        assert d2b_ep == 0x00000000

        # Cold boot! D3A is at 0xFFFFFFFF; D2B is at 0x00000000 (> 0xFFFFFFFF modular) -> MUST BE IGNORED!
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c
        assert read_wram5(g, V2_DOM_D2_SEL, 1)[0] == 0x01  # D2A selected, D2B rejected!
        assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == bytes([0x01] * 20)  # reward still UNCLAIMED!

        # --- Fault B: Complete 2PC cleanly across rollover (0xFFFFFFFF -> 0x00000000) ---
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x99] * 20))  # RECEIVED_REWARD
        c, a, *_ = invoke_v2(g, "StorageV2_CommitTowerReward2PC")
        assert not c and a == 0
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c
        # Both D3B (CoreEpoch=0) and D2B (CoreEpoch=0, RECEIVED_REWARD) selected!
        assert read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x83
        assert read_wram5(g, V2_DOM_D2_SEL, 1)[0] == 0x83
        assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == bytes([0x99] * 20)

        # --- Fault C: Post-2PC corruption of newest D3B (CoreEpoch=0) ---
        # D3 falls back to D3A (CoreEpoch=0xFFFFFFFF) -> D2 MUST automatically roll back to D2A (UNCLAIMED)!
        d3b = syms["sV2CoreImageB"][1]
        saved_b = read_sram(g, 0, d3b + 64, 1)[0]
        write_sram(g, 0, d3b + 64, bytes([saved_b ^ 0xFF]))
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c
        assert read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x01  # fell back to D3A
        assert read_wram5(g, V2_DOM_D2_SEL, 1)[0] == 0x01  # automatically rolled back to D2A!
        assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == bytes([0x01] * 20)
        write_sram(g, 0, d3b + 64, bytes([saved_b]))

        # --- 5 repeated 2PC cycles across rollover ---
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c
        for cycle in range(1, 6):
            write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x50 + cycle] * 20))
            c, a, *_ = invoke_v2(g, "StorageV2_CommitTowerReward2PC")
            assert not c
            c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
            assert not c
            assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == bytes([0x50 + cycle] * 20)


# ---------------- Test 5: Safe Full-Envelope Atomic Core Mirroring ----------------

def test_s2e_atomic_committed_image_mirroring_and_cow_slack():
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)

        # Populate 360 visible mons and commit D3A
        for s in range(360):
            box = (s // 20) + 1
            slot = (s % 20) + 1
            c, a, *_ = invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(box << 8) | slot, hl=V2_STAGE, data=make_test_mon(1000 + s))
            assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3A (gen 1)
        assert not c

        # Make 10 distinct COW edits and commit D3B (gen 2) -> |D3A U D3B| = 370, free = 10
        for s in range(1, 11):
            c, a, *_ = invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | s, hl=V2_STAGE, data=make_test_mon(2000 + s))
            assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3B (gen 2)
        assert not c
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == 10

        # Release Box 18 Slot 20 in working directory W ONLY (unsaved edit!)
        c, a, *_ = invoke_v2(g, "StorageV2_ReleaseBoxSlot", bc=(18 << 8) | 20)
        assert not c

        # Full-envelope atomic mirror (D3B -> D3A): MUST reclaim 10 D3A-only records AND NEVER commit W!
        c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        assert not c and a == 0
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == 20  # reclaimed all 10 obsolete D3A records!
        # Verify D3A == D3B byte-for-byte (5,381 B) and W != D3B (unsaved release NOT committed!)
        d3a_bytes = read_sram(g, 1, syms["sV2CoreImageA"][1], 5381)
        d3b_bytes = read_sram(g, 0, syms["sV2CoreImageB"][1], 5381)
        assert d3a_bytes == d3b_bytes
        dir_w = read_sram(g, 1, syms["sV2StorageDirectory"][1], 594)
        dir_b = read_sram(g, 0, syms["sV2CoreImageBDirectory"][1], 594)
        assert dir_w != dir_b

        # Corrupt D3B -> ColdLoadSelect recovers full mirrored D3A (still has Box 18 Slot 20!)
        write_sram(g, 0, syms["sV2CoreImageB"][1] + 50, bytes([d3b_bytes[50] ^ 0xFF]))
        c, a, *_ = invoke_v2(g, "StorageV2_ColdLoadSelect")
        assert not c and read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x01
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_CountOccupiedSlots")
        assert not c and de == 360


# ---------------- Test 6: S2e Domain Save & Cold-Load Benchmarks ----------------

def test_s2e_benchmarks_d1_d2_d3_and_cold_load():
    reps = 3
    results: dict[str, list[int]] = {}

    def rec(label: str, cyc: int):
        results.setdefault(label, []).append(cyc)

    for _ in range(reps):
        with Game(V2_ROM) as g:
            clear_all_sram(g)
            invoke_v2(g, "StorageV2_InitBoxes")

            # Seed fresh A images for D3, D2, D1 so benchmarks measure steady-state A/B commits
            invoke_v2(g, "StorageV2_CommitD3", a=0)
            invoke_v2(g, "StorageV2_CommitD2", a=0)
            write_wram5(g, 0xD600, bytes(16))
            invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CheckSchemaCompatibility", double_speed=True)
            assert not c
            rec("S2e_CheckSchemaCompat", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD1", hl=0xD600, double_speed=True)
            assert not c
            rec("S2e_CommitD1_Options32B", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD2", a=0, double_speed=True)
            assert not c
            rec("S2e_CommitD2_TF916B", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitD3", a=0, double_speed=True)
            assert not c
            rec("S2e_CommitD3_Core5381B_0mon", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_MirrorCoreAtomic", double_speed=True)
            assert not c
            rec("S2e_MirrorCoreAtomic_0mon", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitTowerReward2PC", double_speed=True)
            assert not c
            rec("S2e_CommitTowerReward2PC", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_ColdLoadSelect", double_speed=True)
            assert not c
            rec("S2e_ColdLoadSelect_0mon", cyc)

    print("\n=== S2e Domain Save & Load Benchmarks (3 reps; CGB double-speed 140,448 cyc/f) ===")
    for k, vals in results.items():
        med = statistics.median(vals)
        print(
            f"  {k:30s}: min={min(vals):7d}  med={med:8.1f}  max={max(vals):7d}  "
            f"({med / CYCLES_PER_FRAME_DBL:.3f} f)"
        )
    assert all(len(v) == reps for v in results.values())
