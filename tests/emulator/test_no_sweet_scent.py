"""Sweet Scent has no field use and there is no Roselia Call: the PPS card
lists 9 Calls, the key item's slot is a placeholder (ITEM_82), and the Route 6
gate's teacher gives nothing. Sweet Scent stays a battle move."""

import re
from pathlib import Path

from harness import Game

ROOT = Path(__file__).resolve().parents[2]
ITEM_82 = 0x82
CHARMAP_TERMINATOR = 0x50  # "@"


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


def test_sweet_scent_field_and_roselia_call_code_is_gone():
    with Game() as game:
        for name in ("SweetScentFromMenu", "SweetScentSpawns", "TangelaCallEffect", "_UseSweetScentText",
                     "_SweetScentNothingText", "SweetScentEncounter", "CanEncounterWildMon",
                     "GetMapEncounterRate", "ChooseWildEncounter_Safari", "BugCatchingContestBattleScript",
                     "LoadWildMonData", "CheckGrassCollision", "wMornEncounterRate"):
            try:
                game.symbol(name)
            except Exception:
                continue
            raise AssertionError(name)


def test_pps_card_lists_nine_calls_without_roselia():
    with Game() as game:
        bank, start = game.symbol("PagerCardNames")
        end = game.symbol("PagerMissingName")[1]
        names = bytes(game.gb.memory[bank, start:end])
        assert names.count(CHARMAP_TERMINATOR) == 9
        species = game.symbol("PagerCardIconSpecies")[1]
        effects = game.symbol("PagerCallEffects")[1]
        assert (effects - species) // 2 == 9
    text = read("data/pager_system.asm")
    assert "Roselia" not in text and "SWEET_SCENT" not in text
    assert "DEF NUM_PAGER_ROWS EQU 9" in read("constants/wram_constants.asm")


def test_roselia_call_item_slot_is_a_placeholder():
    consts = read("constants/item_constants.asm")
    assert re.search(r"^\tconst ITEM_82 +; 82: placeholder$", consts, re.M)
    assert "TANGELA_CALL" not in consts
    assert "Roselia Call" not in read("data/items/names.asm")
    with Game() as game:
        # no effect: the item table's entry is NoEffect's
        bank, table = game.symbol("ItemEffects")
        entry = table + (ITEM_82 - 1) * 2
        pointer = game.gb.memory[bank, entry] | game.gb.memory[bank, entry + 1] << 8
        assert pointer == game.symbol("NoEffect")[1]


def test_route_6_gate_teacher_gives_no_call():
    script = read("maps/routes/asm/Route6IlexForestGate.asm")
    assert "ENGINE_PAGER" not in script and "TANGELA_CALL" not in script
