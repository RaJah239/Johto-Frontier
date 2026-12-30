"""Battle info pages 3 and 4 (party HP bar views) show each mon's level
right after the 10-character name column (column 13, leaving 1 space)."""

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

LV_TILE = 0x6E
SPACE_TILE = 0x7F
DIGIT_0 = 0xF6
BATTLE_LV100_TILES = bytes((0xDC, 0xDD, 0xDE))


def _bg_tiles(game, x, y, count):
    addr = 0x9800 + y * 32 + x
    return bytes(game.gb.memory[0, addr:addr + count])


def _lv_tiles(level):
    if level == 100:
        return BATTLE_LV100_TILES
    if level < 10:
        return bytes((LV_TILE, DIGIT_0 + level, SPACE_TILE))
    return bytes((LV_TILE, DIGIT_0 + (level // 10), DIGIT_0 + (level % 10)))


def test_battle_info_party_pages_show_levels(town_state):
    with Game() as game:
        game.load_state(town_state)
        # Lead mon Lv100 with a full 10-character nickname ("FERALIGATR"),
        # plus a second party mon at Lv42.
        mon_struct_len = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
        mon1 = game.read("wPartyMon1", mon_struct_len)
        game.write("wPartyCount", bytes((2,)))
        game.write("wPartySpecies", bytes((mon1[0], mon1[0], 0xFF)))
        game.write("wPartyMon1Level", bytes((100,)))
        game.write("wPartyMon2", mon1)
        game.write("wPartyMon2Level", bytes((42,)))
        # 10-char nickname: "ABCDEFGHIJ@" ($80..$89, $50)
        game.write("wPartyMon1Nickname", bytes((0x80, 0x81, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89, 0x50)))

        def set_wild_lv57(_):
            game.write("wCurPartyLevel", bytes((57,)))

        game.gb.hook_register(*game.symbol("LoadEnemyMon"), set_wild_lv57, None)
        try:
            start_wild_battle(game)
        finally:
            game.gb.hook_deregister(*game.symbol("LoadEnemyMon"))

        game.tick(60)
        # Switch to trainer-battle mode with 2 seen enemy mons (Lv57 active, Lv7 benched)
        # so selecting RUN/INFO opens TrainerBattleInfo and page 4 shows both enemy slots.
        ot_mon1 = game.read("wOTPartyMon1", mon_struct_len)
        game.write("wBattleMode", bytes((2,)))
        game.write("wOTPartyCount", bytes((2,)))
        game.write("wOTPartyMon2", ot_mon1)
        game.write("wOTPartyMon2Level", bytes((7,)))
        game.write("wTrainerInfoSeenEnemyMons", bytes((0b11,)))

        # Open Battle Info (RUN/INFO is bottom-right of battle menu)
        game.press("down", MENU_PRESS_FRAMES, 15)
        game.press("right", MENU_PRESS_FRAMES, 15)
        game.press("a", MENU_PRESS_FRAMES, 45)

        # Page 3/4 (Player Info), View 3/3 (Party HP bars)
        game.press("right", MENU_PRESS_FRAMES, 20)
        game.press("right", MENU_PRESS_FRAMES, 20)
        game.press("select", MENU_PRESS_FRAMES, 20)
        game.press("select", MENU_PRESS_FRAMES, 30)

        # Row 3: 10-char name at cols 2..11, space at col 12, condensed :L100 at cols 13..15
        assert _bg_tiles(game, 2, 3, 10) == bytes(range(0x80, 0x8A))
        assert _bg_tiles(game, 12, 3, 1) == bytes((SPACE_TILE,))
        assert _bg_tiles(game, 13, 3, 3) == _lv_tiles(100)
        # Row 5: benched party mon Lv42 at cols 13..15
        assert _bg_tiles(game, 13, 5, 3) == _lv_tiles(42)

        # Page 4/4 (Enemy Info), View 3/3 (Party HP bars)
        game.press("right", MENU_PRESS_FRAMES, 20)
        game.press("select", MENU_PRESS_FRAMES, 20)
        game.press("select", MENU_PRESS_FRAMES, 30)

        # The Foe Count (page 4, view 1) of a party with no HP left is "0": its
        # old string table was read out of range, and the string ran past the
        # tilemap into wCurOTMon.
        assert game.read("wCurOTMon")[0] == 0
        # Row 3: active enemy mon Lv57 at cols 13..15
        assert _bg_tiles(game, 13, 3, 3) == _lv_tiles(57)
        # Row 5: second seen enemy mon Lv7 at cols 13..15
        assert _bg_tiles(game, 13, 5, 3) == _lv_tiles(7)
