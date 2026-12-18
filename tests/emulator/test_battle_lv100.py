"""Battle HUD level 100 uses the condensed 3-tile ':L100' graphic instead of
overwriting '<LV>'."""

from pathlib import Path

from battle_setup import start_wild_battle
from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

LV_TILE = 0x6E
DIGIT_9 = 0xFF
BATTLE_LV100_TILES = bytes((0xDC, 0xDD, 0xDE))
LV100_1BPP = Path(__file__).resolve().parents[2] / "gfx" / "battle" / "lv100.1bpp"


def _bg_tiles(game, x, y, count):
    addr = 0x9800 + y * 32 + x
    return bytes(game.gb.memory[0, addr:addr + count])


def _expand_1bpp_to_2bpp(data):
    out = bytearray()
    for b in data:
        out.append(b)
        out.append(b)
    return bytes(out)


def test_battle_hud_lv100_tiles_and_vram(town_state):
    with Game() as game:
        game.load_state(town_state)
        # Set lead party mon to level 100 before starting battle.
        game.write("wPartyMon1Level", bytes((100,)))

        def set_wild_lv100(_):
            game.write("wCurPartyLevel", bytes((100,)))

        game.gb.hook_register(*game.symbol("LoadEnemyMon"), set_wild_lv100, None)
        try:
            start_wild_battle(game)
        finally:
            game.gb.hook_deregister(*game.symbol("LoadEnemyMon"))

        game.tick(60)
        assert game.read("wBattleMonLevel")[0] == 100
        assert game.read("wEnemyMonLevel")[0] == 100

        # Player HUD level at (13..15, 8) and enemy HUD level at (4..6, 1)
        assert _bg_tiles(game, 13, 8, 3) == BATTLE_LV100_TILES
        assert _bg_tiles(game, 4, 1, 3) == BATTLE_LV100_TILES

        # VRAM bank 0 tiles $dc-$de ($8dc0-$8def) match BattleLv100GFX
        expected_vram = _expand_1bpp_to_2bpp(LV100_1BPP.read_bytes())
        assert len(expected_vram) == 48
        actual_vram = bytes(game.gb.memory[0, 0x8DC0:0x8DC0 + 48])
        assert actual_vram == expected_vram


def test_battle_hud_lv99_keeps_standard_lv_and_digits(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Level", bytes((99,)))

        def set_wild_lv99(_):
            game.write("wCurPartyLevel", bytes((99,)))

        game.gb.hook_register(*game.symbol("LoadEnemyMon"), set_wild_lv99, None)
        try:
            start_wild_battle(game)
        finally:
            game.gb.hook_deregister(*game.symbol("LoadEnemyMon"))

        game.tick(60)
        assert game.read("wBattleMonLevel")[0] == 99
        assert game.read("wEnemyMonLevel")[0] == 99

        expected = bytes((LV_TILE, DIGIT_9, DIGIT_9))
        assert _bg_tiles(game, 13, 8, 3) == expected
        assert _bg_tiles(game, 4, 1, 3) == expected
