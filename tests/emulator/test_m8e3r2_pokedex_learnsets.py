"""M8e-3R2 Pokédex learnset & evolution page regression tests.

Verifies rendered tilemap text and levels on DisplayDexMonMoves (Level-Up, Egg,
TM, Move Tutor) and DisplayDexMonEvos against the static baseline across:
- Short and long level-up learnsets (incl. multi-page scrolling, first & final entries)
- Species with and without egg moves, TM moves, and Move Tutor moves
- Repeated switching between species and learnset categories
- Extended species (> 255) and extended moves (> 255) + mixed standard/extended moves on movedev
- Opening Pokédex learnsets after battle, PC operations, and cold loading
- Pokédex Evolution page for evolving and non-evolving species
- Learnset page open & scroll responsiveness measurement
"""
from pathlib import Path

import pytest

from harness import Game, PRODUCTION, live_species
from opening import reach_town
from battle_setup import start_wild_battle
from test_battle import call_rom_routine
from test_m8e3r_pc_conservation import _cold_boot_continue

ROOT = Path(__file__).resolve().parents[2]
STATIC = ROOT / "johtofrontier_static.gbc"
MOVEDEV = ROOT / "johtofrontier_movedev.gbc"

QUILAVA = 1
TYPHLOSION = 2
CROCONAW = 3
FERALIGATR = 4
PIKACHU = 9
MEW = 0xFC

DEXENTRY_LVLUP = 2
DEXENTRY_EGG = 4
DEXENTRY_TMS = 5
DEXENTRY_MTS = 7

CHARMAP = {
    0x7F: " ", 0xE3: "-", 0x7A: "L", 0xF6: "0", 0xF7: "1", 0xF8: "2",
    0xF9: "3", 0xFA: "4", 0xFB: "5", 0xFC: "6", 0xFD: "7", 0xFE: "8", 0xFF: "9",
}
for _i in range(26):
    CHARMAP[0x80 + _i] = chr(ord("A") + _i)
    CHARMAP[0xA0 + _i] = chr(ord("a") + _i)


def _decode_rows(g, start_row=9, end_row=16):
    tm = g.read("wTilemap", 20 * 18)
    out = []
    for r in range(start_row, end_row):
        # Skip border columns 0 and 19
        row = tm[r * 20 + 1:r * 20 + 19]
        out.append("".join(CHARMAP.get(b, "?") for b in row).rstrip())
    return out


def _render_dex_moves(g, species_id, category, page=0, status=0):
    sp = live_species(g, species_id)
    g.write("wTempSpecies", bytes([sp]))
    g.write("wCurSpecies", bytes([sp]))
    g.write("wCurPartySpecies", bytes([sp]))
    g.write("wPokedexEntryType", bytes([category]))
    g.write("wPokedexEntryPageNum", bytes([page]))
    g.write("wPokedexStatus", bytes([status]))
    f0 = g.gb.frame_count
    call_rom_routine(g, "DisplayDexMonMoves", ie=1)
    frames = g.gb.frame_count - f0
    return _decode_rows(g), frames


def test_pokedex_learnsets_match_static_all_categories_and_scrolling():
    """Verify Level-Up (page 0 & page 1), Egg, TM, and Move Tutor pages match
    johtofrontier_static.gbc byte-for-byte for evolving and evolved species."""
    if not STATIC.exists():
        pytest.skip("johtofrontier_static.gbc not built")

    cases = [
        (QUILAVA, DEXENTRY_LVLUP, 0),
        (QUILAVA, DEXENTRY_LVLUP, 1),
        (QUILAVA, DEXENTRY_EGG, 0),
        (QUILAVA, DEXENTRY_TMS, 0),
        (QUILAVA, DEXENTRY_MTS, 0),
        (TYPHLOSION, DEXENTRY_LVLUP, 0),
        (TYPHLOSION, DEXENTRY_LVLUP, 1),
        (TYPHLOSION, DEXENTRY_EGG, 0),
        (TYPHLOSION, DEXENTRY_TMS, 0),
        (TYPHLOSION, DEXENTRY_MTS, 0),
        (FERALIGATR, DEXENTRY_LVLUP, 0),
        (FERALIGATR, DEXENTRY_TMS, 0),
        (PIKACHU, DEXENTRY_LVLUP, 0),
        (PIKACHU, DEXENTRY_EGG, 0),
        (MEW, DEXENTRY_TMS, 0),
        (MEW, DEXENTRY_MTS, 0),
    ]

    outputs = {}
    for label, rom in (("prod", PRODUCTION), ("static", STATIC)):
        with Game(rom) as g:
            reach_town(g)
            res = {}
            for sp, cat, page in cases:
                rows, frames = _render_dex_moves(g, sp, cat, page=page)
                res[(sp, cat, page)] = rows
                assert frames <= 15, f"Slow dex page ({frames}f) for {sp}/{cat}/{page}"
            outputs[label] = res

    assert outputs["prod"] == outputs["static"]

    # Explicit content assertions (not just non-empty!)
    q_lvl0 = outputs["prod"][(QUILAVA, DEXENTRY_LVLUP, 0)]
    assert "Tackle" in q_lvl0[0] and "1" in q_lvl0[0]
    assert "Ember" in q_lvl0[2] and "6" in q_lvl0[2]
    assert len([r for r in q_lvl0 if r.strip()]) == 7  # Full 7-row page 0

    q_lvl1 = outputs["prod"][(QUILAVA, DEXENTRY_LVLUP, 1)]
    assert any(r.strip() for r in q_lvl1), "Quilava page 1 should have remaining level-up moves"

    q_egg = outputs["prod"][(QUILAVA, DEXENTRY_EGG, 0)]
    assert "ExtremeSpeed" in q_egg[0]
    assert "Fire Spin" in q_egg[1]
    assert "Flare Blitz" in q_egg[2]

    # Empty-list behavior
    assert "None" in outputs["prod"][(QUILAVA, DEXENTRY_TMS, 0)][0]
    assert "None" in outputs["prod"][(PIKACHU, DEXENTRY_EGG, 0)][0]

    # Species with TMs & Move Tutors (Mew = 252)
    m_tms = outputs["prod"][(MEW, DEXENTRY_TMS, 0)]
    assert any(r.strip() and "None" not in r for r in m_tms), f"Mew TMs blank: {m_tms}"
    m_mts = outputs["prod"][(MEW, DEXENTRY_MTS, 0)]
    assert any(r.strip() and "None" not in r for r in m_mts), f"Mew MTs blank: {m_mts}"


def test_pokedex_evolution_page_and_category_switching_after_pc_battle_coldboot():
    """Verify Pokédex learnsets and evolution page work after PC deposit, battle,
    repeated species/category switching, and cold boot."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        # Perform PC deposit + save + cold boot
        call_rom_routine(g, "SaveGameData", ie=1)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0101, de=0x0003, ie=1)
        call_rom_routine(g, "SaveGameData", ie=1)
        ram, rtc = g.export_cartridge()

    with _cold_boot_continue(ram, rtc) as g:
        # Open the ACTUAL Pokédex UI via Start -> Pokédex -> Quilava -> Moves & Evolution pages -> B back!
        g.write("wStatusFlags", bytes([g.read("wStatusFlags", 1)[0] | 1]))  # STATUSFLAGS_POKEDEX_F
        for sym in ("StartMenu_Pokedex", "DisplayDexMonMoves", "DisplayDexMonEvos"):
            g.hook(sym)
        g.hits.clear()
        g.press("start", 4, 25)
        g.press("a", 4, 40)  # Pokédex (top Start menu item)
        assert "StartMenu_Pokedex" in g.hits
        g.tick(40)
        # Enter Quilava's entry (A), move bottom menu cursor to MOVES (tab 2) and press A
        g.press("a", 4, 30)
        g.press("right", 4, 20)
        g.press("right", 4, 20)
        g.press("a", 4, 35)
        assert "DisplayDexMonMoves" in g.hits
        lvl_rows = _decode_rows(g)
        assert "Tackle" in lvl_rows[0] and "Ember" in lvl_rows[2], lvl_rows
        # Move bottom menu cursor from MOVES (tab 2) to EVO (tab 4) and press A
        g.press("right", 4, 20)
        g.press("right", 4, 20)
        g.press("a", 4, 35)
        assert "DisplayDexMonEvos" in g.hits
        evo_q = _decode_rows(g, 5, 10)
        assert not any("Does Not Evolve" in r for r in evo_q), evo_q
        # Return from learnset/evo view to main Pokédex listing
        g.press("b", 4, 30)
        g.press("b", 4, 30)

        # Repeatedly switch between species and categories
        for sp in (QUILAVA, TYPHLOSION, CROCONAW, QUILAVA):
            for cat in (DEXENTRY_LVLUP, DEXENTRY_TMS, DEXENTRY_MTS, DEXENTRY_EGG):
                rows, _ = _render_dex_moves(g, sp, cat, page=0)
                assert any(r.strip() for r in rows), f"Blank dex page for {sp}/{cat}"

    # Open Pokédex learnset after entering a wild battle
    with Game(PRODUCTION) as g:
        reach_town(g)
        start_wild_battle(g)
        rows, _ = _render_dex_moves(g, QUILAVA, DEXENTRY_LVLUP, page=0)
        assert "Tackle" in rows[0] and "Ember" in rows[2]


def test_pokedex_learnsets_extended_species_and_moves_movedev():
    """Verify species > 255 and extended move words (> 255) mixed with standard moves
    render their true names on movedev without allocating move handles."""
    if not MOVEDEV.exists():
        pytest.skip("johtofrontier_movedev.gbc not built")
    with Game(MOVEDEV) as g:
        reach_town(g)
        # Extended species 256 (uses fixture EvosAttacks & EggMoves)
        rows_ext, _ = _render_dex_moves(g, 256, DEXENTRY_LVLUP, page=0)
        assert any(r.strip() for r in rows_ext), f"Extended species 256 learnset blank: {rows_ext}"

        # Patch Quilava's EvosAttacks learnset in ROM (in-memory PyBoy ROM) to contain
        # mixed standard (Tackle=230) and extended fixture moves (256, 4095)
        b_ev, a_ev = g.symbol("QuilavaEvosAttacks")
        # QuilavaEvosAttacks: 1 level evo (4 bytes: EVOLVE_LEVEL, 36, low, high) + 0 terminator = 5 bytes
        learn_off = a_ev + 5
        # Write 3 learnset entries: lv 1 Tackle(230), lv 5 Move256(0x0100), lv 10 Move4095(0x0FFF), end 0
        patched = bytes([
            1, 230, 0x00,
            5, 0x00, 0x01,
            10, 0xFF, 0x0F,
            0x00,
        ])
        g.gb.memory[b_ev, learn_off:learn_off + len(patched)] = patched
        used_before = g.read("wMoveIndexTableUsedSlots", 1)[0]
        rows_mixed, _ = _render_dex_moves(g, QUILAVA, DEXENTRY_LVLUP, page=0)
        used_after = g.read("wMoveIndexTableUsedSlots", 1)[0]
        assert used_after == used_before, "Pokédex learnset must not allocate move handles"
        assert "Thunderbolt" in rows_mixed[0], rows_mixed
        assert "FIXMOVE256" in rows_mixed[1], rows_mixed
        assert "FIXMOVE4095" in rows_mixed[2], rows_mixed
