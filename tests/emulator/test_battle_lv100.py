"""Battle HUD, party menu, and summary screen level 100 use the condensed 3-tile
':L100' graphic instead of overwriting '<LV>'."""

from pathlib import Path

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_trainer_scaling import patch_event_flag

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


def test_party_menu_and_stats_screen_lv100(town_state):
    with Game() as game:
        game.load_state(town_state)
        # level 100 is reachable only once the cap is lifted (GetLevelCap: 50
        # before beating the Elite Four), so Lv99's next level shows :L100
        bank, address, _, beaten = patch_event_flag(game, True)
        game.gb.memory[bank, address] = beaten
        game.write("wPartyMon1Level", bytes((100,)))
        start_wild_battle(game)
        game.tick(60)

        # Open PKMN (party menu) from the battle menu
        game.press("down", MENU_PRESS_FRAMES, 30)
        game.press("a", MENU_PRESS_FRAMES, 90)

        expected_vram = _expand_1bpp_to_2bpp(LV100_1BPP.read_bytes())
        assert _bg_tiles(game, 8, 2, 3) == BATTLE_LV100_TILES
        assert bytes(game.gb.memory[0, 0x8DC0:0x8DC0 + 48]) == expected_vram

        # Open STATS on the lead mon (A -> party submenu, Down -> STATS, A)
        game.press("a", MENU_PRESS_FRAMES, 30)
        game.press("down", MENU_PRESS_FRAMES, 20)
        game.press("a", MENU_PRESS_FRAMES, 90)

        # The level under the pic at (1..3, 9) uses condensed :L100
        assert _bg_tiles(game, 1, 9, 3) == BATTLE_LV100_TILES
        assert bytes(game.gb.memory[0, 0x8DC0:0x8DC0 + 48]) == expected_vram

        # At Lv99, the exp bar's "to" level is 100 and also uses condensed :L100
        game.press("b", MENU_PRESS_FRAMES, 60)
        game.write("wPartyMon1Level", bytes((99,)))
        game.press("a", MENU_PRESS_FRAMES, 30)
        game.press("down", MENU_PRESS_FRAMES, 20)
        game.press("a", MENU_PRESS_FRAMES, 90)
        assert _bg_tiles(game, 1, 9, 3) == bytes((LV_TILE, DIGIT_9, DIGIT_9))
        assert _bg_tiles(game, 16, 17, 3) == BATTLE_LV100_TILES
