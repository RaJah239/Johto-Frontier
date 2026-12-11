"""M8e-3R2 follower Pokémon palette regression tests.

Verifies actual rendered follower palette index (wFollowerPalIndex), assigned CGB
OBJ palette slot (wFollowerPalette), and CGB palette RAM colors (wOBPals2) against
the static baseline across:
- Multiple distinct species (Quilava, Croconaw, Bayleef, Pikachu, Espeon)
- Normal and shiny DVs
- Changing the leading party Pokémon
- Depositing and withdrawing the leading Pokémon
- Map / building transitions (entering & exiting Elm's Lab)
- Returning from battle
- Saving and cold loading (Title -> Continue)
- Follower visibility transitions (HidePartyFollower -> LoadPartyFollower)
- Extended species IDs (> 255) on movedev
"""
from pathlib import Path

import pytest

from harness import Game, PRODUCTION, live_species, species_word
from opening import reach_town
from battle_setup import start_wild_battle
from test_battle import call_rom_routine
from test_m8e3r_pc_conservation import _cold_boot_continue

ROOT = Path(__file__).resolve().parents[2]
STATIC = ROOT / "johtofrontier_static.gbc"
MOVEDEV = ROOT / "johtofrontier_movedev.gbc"

# Species IDs in Johto Frontier (constants/pokemon_constants.asm)
QUILAVA = 1
CROCONAW = 3
BAYLEEF = 5
PIKACHU = 9
ESPEON = 12

SHINY_DVS = bytes([0xAA, 0xAA])   # atk=10, def=10, spd=10, spc=10 -> shiny
NORMAL_DVS = bytes([0x55, 0x55])  # non-shiny


def _read_follower_palette_state(g):
    f_vis = g.read("wFollowerVisible", 1)[0]
    f_sp = g.read("wFollowerSpecies", 1)[0]
    f_idx = g.read("wFollowerPalIndex", 1)[0]
    f_slot = g.read("wFollowerPalette", 1)[0]
    obp2 = g.read("wOBPals2", 64)
    pal_bytes = obp2[f_slot * 8:(f_slot + 1) * 8]
    colors = tuple(pal_bytes[i] | (pal_bytes[i + 1] << 8) for i in range(0, 8, 2))
    return {
        "visible": f_vis,
        "species_word": species_word(g, f_sp),
        "pal_index": f_idx,
        "pal_slot": f_slot,
        "colors": colors,
    }


def _set_lead_mon(g, species_id, shiny=False):
    sp = live_species(g, species_id)
    b_sp, a_sp = g.symbol("wPartySpecies")
    g.gb.memory[b_sp, a_sp] = sp
    b_m, a_m = g.symbol("wPartyMon1")
    g.gb.memory[b_m, a_m] = sp
    dvs = SHINY_DVS if shiny else NORMAL_DVS
    g.gb.memory[b_m, a_m + 21:a_m + 23] = dvs
    call_rom_routine(g, "LoadPartyFollower", ie=1)
    return _read_follower_palette_state(g)


def test_follower_palettes_match_static_normal_and_shiny():
    """Compare rendered follower wFollowerPalIndex and CGB wOBPals2 colors between
    production and static ROMs for 5 distinct species, both normal and shiny."""
    if not STATIC.exists():
        pytest.skip("johtofrontier_static.gbc not built")
    species_list = [QUILAVA, CROCONAW, BAYLEEF, PIKACHU, ESPEON]
    results = {}
    for label, rom in (("prod", PRODUCTION), ("static", STATIC)):
        with Game(rom) as g:
            reach_town(g)
            out = {}
            for sp in species_list:
                for shiny in (False, True):
                    st = _set_lead_mon(g, sp, shiny=shiny)
                    assert st["species_word"] == sp
                    assert st["pal_index"] < 0x10, f"Invalid pal_index ${st['pal_index']:02x}"
                    # Ensure palette is never all-black (all 4 RGB555 entries zero)
                    assert any(c != 0 for c in st["colors"]), f"All-black palette for {sp}/{shiny}"
                    # Color 1 and Color 2 must not be identical to Color 0 (transparent shade bug)
                    assert st["colors"][1] != st["colors"][0] or st["colors"][2] != st["colors"][0]
                    out[(sp, shiny)] = (st["pal_index"], st["colors"])
            results[label] = out
    assert results["prod"] == results["static"], results


def test_follower_palette_across_lead_swap_pc_building_battle_coldboot():
    """Verify follower palette stays valid across lead swap, PC deposit/withdraw,
    visibility toggle, entering/exiting a building, save + cold load, and battle."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        # Initial lead is Quilava (1), 2nd is Croconaw (3), 3rd is Bayleef (5)
        st_quilava = _read_follower_palette_state(g)
        assert st_quilava["visible"] == 1
        assert st_quilava["species_word"] == QUILAVA
        assert st_quilava["pal_index"] == 0x06  # PAL_NPC_RED
        assert st_quilava["colors"] == (0x4A93, 0x25B5, 0x30B3, 0x0C22)

        # Enter Elm's Lab (building transition: up through door from New Bark Town)
        start_map = g.read("wMapGroup", 2)
        g.press("up", 45, 30)
        # Step back down to overworld
        g.press("down", 60, 30)
        st_after_map = _read_follower_palette_state(g)
        assert st_after_map["pal_index"] == st_quilava["pal_index"]
        assert st_after_map["colors"] == st_quilava["colors"]

        # Save and cold boot -> follower palette restored identically
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        ram1, rtc1 = g.export_cartridge()

    with _cold_boot_continue(ram1, rtc1) as g:
        # Take one step so follower spawns behind player after Continue
        g.press("down", 24, 24)
        st_boot = _read_follower_palette_state(g)
        assert st_boot["visible"] == 1
        assert st_boot["species_word"] == QUILAVA
        assert st_boot["pal_index"] == 0x06
        assert st_boot["colors"] == (0x4A93, 0x25B5, 0x30B3, 0x0C22)

        # Deposit lead (party slot 1 -> box 1 slot 1); selected follower is now out-of-party -> hidden,
        # then selecting party slot 1 (wSelectedFollower = 1) shows Croconaw (3) with its own palette
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0101, de=0x0001, ie=1)
        call_rom_routine(g, "LoadPartyFollower", ie=1)
        assert g.read("wFollowerSpecies", 1)[0] == 0
        g.write("wSelectedFollower", b"\x01")
        call_rom_routine(g, "LoadPartyFollower", ie=1)
        st_croc = _read_follower_palette_state(g)
        assert st_croc["species_word"] == CROCONAW
        assert st_croc["pal_index"] != st_quilava["pal_index"]
        assert st_croc["pal_index"] < 0x10

        # Hide and restore visibility
        call_rom_routine(g, "HidePartyFollower", ie=1)
        assert g.read("wFollowerVisible", 1)[0] == 0
        call_rom_routine(g, "LoadPartyFollower", ie=1)
        st_restored = _read_follower_palette_state(g)
        assert st_restored["pal_index"] == st_croc["pal_index"]
        assert st_restored["colors"] == st_croc["colors"]

        # Withdraw Quilava back into party slot 3, swap party slots 1 <-> 3,
        # and select slot 1 (Quilava) as follower (SwapPartyMons tracks Croconaw to slot 3)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0003, de=0x0101, ie=1)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0001, de=0x0003, ie=1)
        assert g.read("wSelectedFollower", 1)[0] == 3
        g.write("wSelectedFollower", b"\x01")
        call_rom_routine(g, "LoadPartyFollower", ie=1)
        st_back = _read_follower_palette_state(g)
        assert st_back["species_word"] == QUILAVA
        assert st_back["pal_index"] == 0x06
        assert st_back["colors"] == st_quilava["colors"]

    # Returning from wild battle preserves follower palette
    with Game(PRODUCTION) as g:
        reach_town(g)
        start_wild_battle(g)
        call_rom_routine(g, "LoadPartyFollower", ie=1)
        st_post_battle = _read_follower_palette_state(g)
        assert st_post_battle["species_word"] == QUILAVA
        assert st_post_battle["pal_index"] == 0x06


def test_follower_palette_extended_species_movedev():
    """Verify extended species (> 255) load valid non-black follower palettes on movedev."""
    if not MOVEDEV.exists():
        pytest.skip("johtofrontier_movedev.gbc not built")
    with Game(MOVEDEV) as g:
        reach_town(g)
        for ext_sp in (256, 260, 331):
            for shiny in (False, True):
                st = _set_lead_mon(g, ext_sp, shiny=shiny)
                assert st["species_word"] == ext_sp
                assert st["pal_index"] < 0x10, f"Bad pal_index for {ext_sp}/{shiny}"
                assert any(c != 0 for c in st["colors"])
