"""The "Time Tint" option (wOptions5 NO_TOD_TINT) keeps automatic-palette maps on
the day palette; fixed-palette maps keep their palette."""

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

NO_TOD_TINT = 1 << 5
PALETTE_AUTO, PALETTE_DAY, PALETTE_NITE = 0, 1, 2
NITE_F = 2


def palset(game, map_palette, options5):
    game.write("wOptions5", bytes((options5,)))
    game.write("wMapTimeOfDay", bytes((map_palette,)))
    game.write("wTimeOfDay", bytes((NITE_F,)))
    call_rom_routine(game, "ReplaceTimeOfDayPals")
    return game.read("wTimeOfDayPalset")[0]


def test_time_tint_option():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        day = palset(game, PALETTE_DAY, 0)
        auto_on = palset(game, PALETTE_AUTO, 0)
        auto_off = palset(game, PALETTE_AUTO, NO_TOD_TINT)
        fixed_night_off = palset(game, PALETTE_NITE, NO_TOD_TINT)
        assert auto_on != day
        assert auto_off == day
        assert fixed_night_off != day
