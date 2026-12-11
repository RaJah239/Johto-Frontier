"""S2d isolated 18-box / 360-slot PC directory and gameplay integration tests.

Exercises engine/pc/storage_v2_dir.asm inside tests/storage/storage_v2.gbc
against all 360 logical slots, Boxes 17 & 18 metadata/navigation, full-PC vs
reserve-exhaustion distinction, party-to-box transaction safety, extended
species/moves (>255, 331, 512, 4095), owned-species search, and benchmarks.
"""
from __future__ import annotations

import statistics
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "tests/emulator") not in sys.path:
    sys.path.insert(0, str(ROOT / "tests/emulator"))

from harness import Game
from test_s2a_packed45 import (
    BALL_TABLE,
    CYCLES_PER_FRAME_DBL,
    make_staging,
    ref_encode45,
)
from test_s2b_layout_pools import V2_ROM, _parse_syms
from test_s2c_alloc_cow import (
    RefOwnershipModel,
    V2_ERR_BAD_SLOT,
    V2_ERR_NEED_RECLAIM,
    V2_ERR_WRITE_VERIFY,
    V2_MIN_MONDB_SLACK,
    V2_STAGE,
    invoke_v2,
    make_test_mon,
    read_sram,
    read_wram5,
    reset_v2_state,
    sync_model_to_sram,
    write_sram,
    write_wram5,
)

# Pokémon Crystal charmap for "BOX n@" verification
CHAR_MAP = {
    "B": 0x81, "O": 0x8E, "X": 0x97, " ": 0x7F, "@": 0x50,
    "0": 0xF6, "1": 0xF7, "2": 0xF8, "3": 0xF9, "4": 0xFA,
    "5": 0xFB, "6": 0xFC, "7": 0xFD, "8": 0xFE, "9": 0xFF,
    "A": 0x80, "C": 0x82, "D": 0x83, "E": 0x84, "F": 0x85,
}
THEME_STEEL = 15   # constants/pc_constants.asm
THEME_POKEDEX = 0  # constants/pc_constants.asm
NUM_THEMES = 24


def encode_gb_text(s: str, width: int = 9) -> bytes:
    raw = [CHAR_MAP[ch] for ch in s]
    while len(raw) < width:
        raw.append(0x50)
    return bytes(raw[:width])


# ---------------- Test 1: Exhaustive 360-Slot Logical Addressing ----------------

def test_s2d_exhaustive_360_slot_addressing():
    with Game(V2_ROM) as g:
        reset_v2_state(g)
        c, a, *_ = invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x0F)
        assert not c

        # Verify all 360 (box 1..18, slot 1..20) -> virtual 0..359
        seen = set()
        for box in range(1, 19):
            for slot in range(1, 21):
                exp_virt = (box - 1) * 20 + (slot - 1)
                c, a, hl, bc, de, _ = invoke_v2(
                    g, "StorageV2_BoxSlotToVirtual", bc=(box << 8) | slot
                )
                assert not c and a == 0
                assert bc == exp_virt
                seen.add(bc)
        assert len(seen) == 360
        for boundary in (0, 19, 20, 255, 256, 319, 320, 359):
            assert boundary in seen

        # Verify invalid box/slot pairs rejected with V2_ERR_BAD_SLOT
        for bad_box, bad_slot in (
            (0, 1), (19, 1), (20, 1), (255, 1),
            (1, 0), (1, 21), (18, 0), (18, 21), (18, 255), (0, 0),
        ):
            c, a, *_ = invoke_v2(
                g, "StorageV2_BoxSlotToVirtual", bc=(bad_box << 8) | bad_slot
            )
            assert c and a == V2_ERR_BAD_SLOT


# ---------------- Test 2: Boxes 17 & 18 Metadata, Renaming & Wrapping ----------------

def test_s2d_boxes_17_18_metadata_and_navigation():
    with Game(V2_ROM) as g:
        reset_v2_state(g)
        c, a, *_ = invoke_v2(g, "StorageV2_InitBoxes")
        assert not c and a == 0

        # Verify all 18 default box names ("BOX 1".."BOX 18")
        buf_addr = 0xD600
        for box in range(1, 19):
            c, a, *_ = invoke_v2(g, "StorageV2_GetBoxName", bc=(box << 8), hl=buf_addr)
            assert not c and a == 0
            got = read_wram5(g, buf_addr, 10)
            exp = encode_gb_text(f"BOX {box}", 9) + b"\x50"
            assert got == exp, f"Box {box} name mismatch: {got.hex()} vs {exp.hex()}"

        # Verify Box 17 = THEME_STEEL (15) and Box 18 = THEME_POKEDEX (0)
        c, a17, *_ = invoke_v2(g, "StorageV2_GetBoxTheme", a=16)
        assert not c and a17 == THEME_STEEL
        c, a18, *_ = invoke_v2(g, "StorageV2_GetBoxTheme", a=17)
        assert not c and a18 == THEME_POKEDEX
        # Invalid box theme index rejected
        c, a, *_ = invoke_v2(g, "StorageV2_GetBoxTheme", a=18)
        assert c and a == V2_ERR_BAD_SLOT

        # Rename Box 17 and Box 18 & change themes
        custom17 = encode_gb_text("A17", 9)
        custom18 = encode_gb_text("B18", 9)
        write_wram5(g, buf_addr, custom17)
        c, a, *_ = invoke_v2(g, "StorageV2_SetBoxName", bc=(17 << 8), hl=buf_addr)
        assert not c
        write_wram5(g, buf_addr, custom18)
        c, a, *_ = invoke_v2(g, "StorageV2_SetBoxName", bc=(18 << 8), hl=buf_addr)
        assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_GetBoxName", bc=(17 << 8), hl=buf_addr)
        assert not c and read_wram5(g, buf_addr, 9) == custom17
        c, a, *_ = invoke_v2(g, "StorageV2_GetBoxName", bc=(18 << 8), hl=buf_addr)
        assert not c and read_wram5(g, buf_addr, 9) == custom18

        c, a, *_ = invoke_v2(g, "StorageV2_SetBoxTheme", a=16, bc=5)
        assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_GetBoxTheme", a=16)
        assert not c and a == 5
        # Invalid theme >= NUM_THEMES rejected without mutating Box 17
        c, a, *_ = invoke_v2(g, "StorageV2_SetBoxTheme", a=16, bc=NUM_THEMES)
        assert c and a == V2_ERR_BAD_SLOT
        c, a, *_ = invoke_v2(g, "StorageV2_GetBoxTheme", a=16)
        assert not c and a == 5

        # Forward and backward box wrapping across 16 -> 17 -> 18 -> 1 and 1 -> 18 -> 17 -> 16
        cur = 0
        for step in range(18):
            c, nxt, *_ = invoke_v2(g, "StorageV2_StepCurBox", a=cur, bc=(1 << 8))
            assert not c and nxt == (cur + 1) % 18
            cur = nxt
        assert cur == 0
        for step in range(18):
            c, nxt, *_ = invoke_v2(g, "StorageV2_StepCurBox", a=cur, bc=(0xFF << 8))
            assert not c and nxt == (cur - 1) % 18
            cur = nxt
        assert cur == 0
        # Invalid box index >= 18 rejected
        c, a, *_ = invoke_v2(g, "StorageV2_StepCurBox", a=18, bc=(1 << 8))
        assert c and a == V2_ERR_BAD_SLOT


# ---------------- Test 3: Full 360 Capacity vs Physical Reserve Exhaustion ----------------

def test_s2d_full_360_capacity_and_reserve_distinction():
    with Game(V2_ROM) as g:
        syms = reset_v2_state(g)
        invoke_v2(g, "StorageV2_InitBoxes")

        # Seed 359 visible Pokémon (Boxes 1..17 full + Box 18 slots 1..19); leave Box 18 slot 20 empty
        model = RefOwnershipModel()
        for s in range(359):
            ref = (0, s + 1) if s < 198 else (1, s - 197)
            model.records[ref] = bytes(ref_encode45(make_test_mon(1000 + s)))
            model.dir_a[s] = ref
            model.dir_b[s] = ref
            model.dir_w[s] = ref
        sync_model_to_sram(g, syms, model)

        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_CountOccupiedSlots")
        assert not c and de == 359
        c, free_res, *_ = invoke_v2(g, "StorageV2_FreeReserveEntries")
        assert not c and free_res == 11  # 380 - 359 - 10 = 11

        # FindFreeSlot from Box 1 (A=0) wraps to Box 18 Slot 20 (nc | nz)
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_FindFreeSlot", a=0)
        z_flag = bool(g.gb.register_file.F & 0x80)
        assert not c and not z_flag
        assert ((bc >> 8) & 0xFF, bc & 0xFF) == (18, 20)

        # FindFreeSlot from Box 18 (A=17) finds active box (nc | z)
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_FindFreeSlot", a=17)
        z_flag = bool(g.gb.register_file.F & 0x80)
        assert not c and z_flag
        assert ((bc >> 8) & 0xFF, bc & 0xFF) == (18, 20)

        # Deposit 360th Pokémon into Box 18 Slot 20 (final visible slot 359)
        mon360 = make_test_mon(1359)
        c, a, hl, bc, de, _ = invoke_v2(
            g, "StorageV2_WriteBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE, data=mon360
        )
        assert not c and a == 0
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_CountOccupiedSlots")
        assert not c and de == 360

        # 361st deposit check: FindFreeSlot MUST return c | z (logical PC completely full!)
        for start_box in (0, 15, 16, 17):
            c, a, *_ = invoke_v2(g, "StorageV2_FindFreeSlot", a=start_box)
            z_flag = bool(g.gb.register_file.F & 0x80)
            assert c and z_flag, f"Expected logical PC full (c|z) from box {start_box}"

        # Now release Box 17 Slot 10 (committed mon -> record still pinned in G/G-1!),
        # and exhaust the remaining 10 reserve entries via 10 distinct COW edits on Box 1 slots 1..10.
        c, a, *_ = invoke_v2(g, "StorageV2_ReleaseBoxSlot", bc=(17 << 8) | 10)
        assert not c
        for s in range(1, 11):
            c, a, *_ = invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | s, hl=V2_STAGE, data=make_test_mon(2000 + s)
            )
            assert not c
        c, free_res, *_ = invoke_v2(g, "StorageV2_FreeReserveEntries")
        assert not c and free_res == 0

        # Logical slot (17, 10) IS empty, but physical reserve is exhausted!
        # FindFreeSlot MUST return c | nz (save required — NOT logical PC full!)
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_FindFreeSlot", a=0)
        z_flag = bool(g.gb.register_file.F & 0x80)
        assert c and not z_flag, "Expected physical reserve exhaustion (c|nz), not logical PC full (c|z)!"
        assert ((bc >> 8) & 0xFF, bc & 0xFF) == (17, 10)

        # Directory-only swaps across Boxes 16, 17, 18 STILL succeed at free == 10!
        c, a, *_ = invoke_v2(
            g, "StorageV2_SwapBoxSlots", bc=(16 << 8) | 20, de=(18 << 8) | 20
        )
        assert not c and a == 0
        c, a, *_ = invoke_v2(
            g, "StorageV2_SwapBoxSlots", bc=(17 << 8) | 1, de=(18 << 8) | 1
        )
        assert not c and a == 0


# ---------------- Test 4: Party-to-Box Transaction Safety & Save-Confirm Fixture ----------------

def test_s2d_reserve_exhaustion_confirmation_and_party_tx_safety():
    with Game(V2_ROM) as g:
        syms = reset_v2_state(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        model = RefOwnershipModel()
        for s in range(360):
            ref = (0, s + 1) if s < 198 else (1, s - 197)
            model.records[ref] = bytes(ref_encode45(make_test_mon(3000 + s)))
            model.dir_a[s] = ref
            model.dir_b[s] = ref
            model.dir_w[s] = ref
        sync_model_to_sram(g, syms, model)

        # Exhaust all 10 unsaved COW edits so free == 10 (mirrored)
        for s in range(1, 11):
            c, a, *_ = invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | s, hl=V2_STAGE, data=make_test_mon(4000 + s)
            )
            assert not c

        # Simulate party <-> Box 18 Slot 20 swap (SwapStorageBoxSlots ordering):
        party_mon = make_test_mon(9999)
        orig_box_mon = make_test_mon(3359)

        # Step 1: Attempt COW write of party_mon into Box 18 Slot 20 -> refuses with V2_ERR_NEED_RECLAIM (1)
        c, a, *_ = invoke_v2(
            g, "StorageV2_WriteBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE, data=party_mon
        )
        assert c and a == V2_ERR_NEED_RECLAIM
        # Player selects "No" on BillsPC_MustSaveToContinue -> box mon untouched, party mon untouched!
        c, a, *_ = invoke_v2(g, "StorageV2_ReadBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE)
        assert not c and read_wram5(g, V2_STAGE, 58) == bytes(orig_box_mon)

        # Step 2: Player selects "Yes" -> isolated commit fixture mirrors W -> G & G-1 and rebuilds map
        dir_w = read_sram(g, 1, syms["sV2StorageDirectory"][1], 594)
        write_sram(g, 0, syms["sV2CoreImageBDirectory"][1], dir_w)
        write_sram(g, 1, syms["sV2CoreImageADirectory"][1], dir_w)
        c, a, *_ = invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x0F)
        assert not c
        # Retry party -> Box 18 Slot 20 swap: succeeds cleanly!
        c, a, *_ = invoke_v2(
            g, "StorageV2_WriteBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE, data=party_mon
        )
        assert not c and a == 0
        c, a, *_ = invoke_v2(g, "StorageV2_ReadBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE)
        assert not c and read_wram5(g, V2_STAGE, 58) == bytes(party_mon)

        # Step 3: Injected SRAM write-verify failure during party->box write -> box untouched!
        write_bank, write_addr = g.symbol("StorageV2_WriteRecordRaw")
        def fail_sram(_):
            g.gb.memory[0x0000] = 0x00
        g.gb.hook_register(write_bank, write_addr, fail_sram, None)
        try:
            c, a, *_ = invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE, data=make_test_mon(8888)
            )
        finally:
            g.gb.hook_deregister(write_bank, write_addr)
        g.gb.memory[0x0000] = 0x0A
        assert c and a == V2_ERR_WRITE_VERIFY
        c, a, *_ = invoke_v2(g, "StorageV2_ReadBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE)
        assert not c and read_wram5(g, V2_STAGE, 58) == bytes(party_mon)


# ---------------- Test 5: Extended Species/Moves & Owned-Species Search Across Boxes 17-18 ----------------

def test_s2d_extended_species_moves_and_owned_search():
    with Game(V2_ROM) as g:
        reset_v2_state(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x0F)

        ot_id = 0x4269
        cases = [
            # (box, slot, canonical staging)
            (1, 1, make_staging(species=255, moves=(255, 256, 4095, 0), ot_id=ot_id, exp=0, level=1)),
            (16, 20, make_staging(species=256, moves=(4095, 1, 256, 512), ot_id=ot_id, exp=1_250_000, level=100)),
            (17, 15, make_staging(species=331, moves=(4095, 4094, 256, 1), ot_id=ot_id, exp=2_097_151, level=127, caught_ball=BALL_TABLE[15])),
            (18, 20, make_staging(species=512, moves=(4095, 2048, 1024, 512), ot_id=ot_id, exp=1_000_000, level=50, item=0x55, pp_ups=0xFF)),
            (18, 1, make_staging(species=201, moves=(237, 0, 0, 0), ot_id=ot_id, unown_form=25, level=25)),
            (18, 2, make_staging(species=512, moves=(33, 0, 0, 0), ot_id=ot_id, egg=1, level=5)),  # Egg of species 512
        ]
        for box, slot, mon in cases:
            c, a, *_ = invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(box << 8) | slot, hl=V2_STAGE, data=mon
            )
            assert not c and a == 0

        # Swap Box 16 Slot 20 <-> Box 17 Slot 1 and back, verifying byte-exact preservation
        c, a, *_ = invoke_v2(g, "StorageV2_SwapBoxSlots", bc=(16 << 8) | 20, de=(17 << 8) | 1)
        assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_ReadBoxSlot", bc=(17 << 8) | 1, hl=V2_STAGE)
        assert not c and read_wram5(g, V2_STAGE, 58) == bytes(cases[1][2])
        c, a, *_ = invoke_v2(g, "StorageV2_SwapBoxSlots", bc=(16 << 8) | 20, de=(17 << 8) | 1)
        assert not c

        # Verify all 6 boundary records read back byte-identical
        for box, slot, mon in cases:
            c, a, *_ = invoke_v2(g, "StorageV2_ReadBoxSlot", bc=(box << 8) | slot, hl=V2_STAGE)
            assert not c and read_wram5(g, V2_STAGE, 58) == bytes(mon)

        # Owned-species search finds species 331 in Box 17 Slot 15
        c, a, hl, bc, de, _ = invoke_v2(
            g, "StorageV2_SearchOwnedSpecies", de=331, bc=ot_id
        )
        assert c and ((bc >> 8) & 0xFF, bc & 0xFF) == (17, 15)

        # Owned-species search skips Egg of 512 at (18, 2) and finds real 512 at (18, 20)!
        c, a, hl, bc, de, _ = invoke_v2(
            g, "StorageV2_SearchOwnedSpecies", de=512, bc=ot_id
        )
        assert c and ((bc >> 8) & 0xFF, bc & 0xFF) == (18, 20)

        # Wrong OT ID does NOT match
        c, a, *_ = invoke_v2(g, "StorageV2_SearchOwnedSpecies", de=512, bc=ot_id ^ 1)
        assert not c

        # 8-bit truncation check: species 331 & 0xFF = 75 MUST NOT match 331!
        c, a, *_ = invoke_v2(g, "StorageV2_SearchOwnedSpecies", de=75, bc=ot_id)
        assert not c


# ---------------- Test 6: S2d Gameplay-Facing Benchmarks (320 & 360) ----------------

def test_s2d_benchmarks_320_and_360():
    reps = 3
    results: dict[str, list[int]] = {}

    def rec(label: str, cyc: int):
        results.setdefault(label, []).append(cyc)

    for _ in range(reps):
        with Game(V2_ROM) as g:
            syms = reset_v2_state(g)
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_InitBoxes", double_speed=True)
            assert not c
            rec("S2d_InitBoxes_18", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_BoxSlotToVirtual", bc=(18 << 8) | 20, double_speed=True
            )
            assert not c
            rec("S2d_BoxSlotToVirtual_18_20", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_GetBoxName", bc=(18 << 8), hl=0xD600, double_speed=True
            )
            assert not c
            rec("S2d_GetBoxName_Box18", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_GetBoxTheme", a=17, double_speed=True
            )
            assert not c
            rec("S2d_GetBoxTheme_Box18", cyc)

            # Seed 360/360 full PC (with unique target at Box 18 Slot 20)
            model = RefOwnershipModel()
            for s in range(360):
                ref = (0, s + 1) if s < 198 else (1, s - 197)
                if s == 359:
                    mon = make_staging(species=512, ot_id=0xCAFE)
                else:
                    mon = make_test_mon(1000 + s)
                model.records[ref] = bytes(ref_encode45(mon))
                model.dir_a[s] = ref
                model.dir_b[s] = ref
                model.dir_w[s] = ref
            sync_model_to_sram(g, syms, model)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_FindFreeSlot", a=0, double_speed=True)
            assert c  # full 360 scan
            rec("S2d_FindFreeSlot_Full360", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CountOccupiedSlots", double_speed=True)
            assert not c and de == 360
            rec("S2d_CountOccupied_360", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_FreeReserveEntries", double_speed=True)
            assert not c
            rec("S2d_FreeReserveEntries_360", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_ReadBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE, double_speed=True
            )
            assert not c
            rec("S2d_ReadBoxSlot_18_20", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE,
                data=make_staging(species=512, ot_id=0xCAFE), double_speed=True
            )
            assert not c
            rec("S2d_WriteBoxSlot_Unchanged", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(18 << 8) | 20, hl=V2_STAGE,
                data=make_staging(species=512, ot_id=0xCAFE, level=99), double_speed=True
            )
            assert not c
            rec("S2d_WriteBoxSlot_COW_360", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_SwapBoxSlots", bc=(17 << 8) | 1, de=(18 << 8) | 20, double_speed=True
            )
            assert not c
            rec("S2d_SwapBoxSlots_17_18_360", cyc)

            # Worst-case owned-species search across all 360 mons (match at slot 360)
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_SwapBoxSlots", bc=(17 << 8) | 1, de=(18 << 8) | 20, double_speed=True
            )
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_SearchOwnedSpecies", de=512, bc=0xCAFE, double_speed=True
            )
            assert c and ((bc >> 8) & 0xFF, bc & 0xFF) == (18, 20)
            rec("S2d_SearchOwned_Worst360", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_ReleaseBoxSlot", bc=(18 << 8) | 20, double_speed=True
            )
            assert not c
            rec("S2d_ReleaseBoxSlot_18_20", cyc)

            # FindFreeSlot wrapping from Box 1 to Box 18 Slot 20
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_FindFreeSlot", a=0, double_speed=True)
            assert not c and ((bc >> 8) & 0xFF, bc & 0xFF) == (18, 20)
            rec("S2d_FindFreeSlot_WrapTo18", cyc)

    print("\n=== S2d Gameplay-Facing Benchmarks (3 reps; CGB double-speed 140,448 cyc/f) ===")
    for k, vals in results.items():
        med = statistics.median(vals)
        print(
            f"  {k:30s}: min={min(vals):7d}  med={med:8.1f}  max={max(vals):7d}  "
            f"({med / CYCLES_PER_FRAME_DBL:.3f} f)"
        )
    assert all(len(v) == reps for v in results.values())
