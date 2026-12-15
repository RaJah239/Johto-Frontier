"""The "Battle Tint" option (wOptions5 NO_BATTLE_TINT) gives battles outdoors at
night the night background colour; it is On by default."""

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

NO_BATTLE_TINT = 1 << 6
DAY_F, NITE_F = 1, 2
WHITE = bytes((0xFF, 0x7F))
NIGHT = bytes((0x39, 0x7F))  # palred 25 + palgreen 25 + palblue 31


def battle_time_of_day(game, time_of_day, options5):
    game.write("wOptions5", bytes((options5,)))
    game.write("wTimeOfDay", bytes((time_of_day,)))
    game.write("wBattleTimeOfDay", b"\xff")
    call_rom_routine(game, "SetBattleTimeOfDay")
    return game.read("wBattleTimeOfDay")[0]


def palette_color0(game, night):
    game.write("wBattleTimeOfDay", bytes((night,)))
    bank, address = game.symbol("wBGPals1")
    call_rom_routine(game, "LoadPalette_White_Col1_Col2_Black",
                     de=address, hl=game.symbol("ExpBarPalette")[1],
                     wram_bank=bank)
    return bytes(game.gb.memory[bank, address:address + 2])


def test_battle_tint_defaults_on():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        assert game.read("wOptions5")[0] & NO_BATTLE_TINT == 0


def test_battle_time_of_day_choice():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        assert battle_time_of_day(game, NITE_F, 0) == 1
        assert battle_time_of_day(game, DAY_F, 0) == 0
        assert battle_time_of_day(game, NITE_F, NO_BATTLE_TINT) == 0


def test_night_battle_palette_color0():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        assert palette_color0(game, 0) == WHITE
        assert palette_color0(game, 1) == NIGHT
