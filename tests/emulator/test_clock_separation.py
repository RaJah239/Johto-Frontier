"""Phase 1: the adjustable game clock is an offset over an untouched raw RTC.

Game time = hRTC* (raw RTC) + wStart* (the persistent offset). Editing the offset
(what the Pokegear clock card does) must change weekday, hour, minute and time of
day, and must never change the raw RTC that the reward cooldowns will use.
"""

import random

from harness import Game
from opening import reach_town

RAW = ("hRTCDayLo", "hRTCHours", "hRTCMinutes", "hRTCSeconds")
MORN_HOUR, DAY_HOUR, EVE_HOUR, NITE_HOUR = 5, 10, 17, 20
MORN_F, DAY_F, NITE_F = 0, 1, 2
EVE_F = 3  # constants/time_constants: MORN, DAY, NITE, EVE


def hram(game, name):
    return game.gb.memory[game.symbol(name)[1]]


def raw_rtc(game):
    return tuple(hram(game, name) for name in RAW)


def game_clock(game):
    return (game.read("wCurDay")[0], hram(game, "hHours"),
            hram(game, "hMinutes"), hram(game, "hSeconds"))


def set_offset(game, day, hour, minute, second):
    game.write("wStartDay", bytes((day, hour, minute, second)))
    game.tick(30)  # UpdateTime runs every overworld frame


def expected_clock(raw, offset):
    """Reference model of FixTime (home/time.asm)."""
    rday, rh, rm, rs = raw
    oday, oh, om, os_ = offset
    s = rs + os_
    carry, s = divmod(s, 60)
    m = rm + om + carry
    carry, m = divmod(m, 60)
    h = rh + oh + carry
    carry, h = divmod(h, 24)
    return ((rday + oday + carry) & 0xFF, h, m, s)


def time_of_day(hour):
    if hour < MORN_HOUR:
        return NITE_F
    if hour < DAY_HOUR:
        return MORN_F
    if hour < EVE_HOUR:
        return DAY_F
    if hour < NITE_HOUR:
        return EVE_F
    return NITE_F


def make_game():
    game = Game()
    game.gb.rtc_lock_experimental(True)  # raw RTC cannot move with host time
    reach_town(game)
    game.tick(60)
    return game


def test_clock_offset_leaves_raw_rtc_untouched():
    with make_game() as game:
        base = raw_rtc(game)
        rng = random.Random(1234)
        for _ in range(40):
            offset = (rng.randrange(7), rng.randrange(24), rng.randrange(60),
                      rng.randrange(60))
            set_offset(game, *offset)
            assert raw_rtc(game) == base, offset
            assert game_clock(game) == expected_clock(base, offset), offset
            assert game.read("wTimeOfDay")[0] == time_of_day(game_clock(game)[1])
            assert game.read("wCurDay")[0] % 7 == game_clock(game)[0] % 7


def test_weekday_hour_minute_edits_are_reversible():
    with make_game() as game:
        base = raw_rtc(game)
        original = tuple(game.read("wStartDay", 4))
        set_offset(game, 3, 21, 5, 0)
        set_offset(game, 6, 4, 59, 0)
        set_offset(game, *original)
        assert raw_rtc(game) == base
        assert game_clock(game) == expected_clock(base, original)


def test_time_of_day_follows_game_clock_only():
    with make_game() as game:
        base = raw_rtc(game)
        for hour in (0, 4, 5, 9, 10, 16, 17, 19, 20, 23):
            # choose the offset so the game hour is exactly `hour`
            offset_hour = (hour - base[1]) % 24
            set_offset(game, 0, offset_hour, 0, 0)
            assert raw_rtc(game) == base
            assert game_clock(game)[1] == expected_clock(
                base, (0, offset_hour, 0, 0))[1]
            assert game.read("wTimeOfDay")[0] == time_of_day(game_clock(game)[1])
