"""Battle Tower card: current points and the stored best (Cur / Max)."""

import pytest

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

SLOTS = 12  # 6 regular + 6 random mode points, same order as the best block
SCREEN_WIDTH = 20


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


@pytest.fixture
def game(town):
    game, snapshot = town
    game.load_state(snapshot)
    game.write("wBattleTowerNormalPoints", bytes(SLOTS))
    game.write("wBattleTowerMaxPoints", bytes(SLOTS))
    return game


def points(game):
    return game.read("wBattleTowerNormalPoints", SLOTS)


def best(game):
    return game.read("wBattleTowerMaxPoints", SLOTS)


def decode(tiles):
    out = ""
    for tile in tiles:
        if 0x80 <= tile <= 0x99:
            out += chr(ord("A") + tile - 0x80)
        elif 0xA0 <= tile <= 0xB9:
            out += chr(ord("a") + tile - 0xA0)
        elif 0xF6 <= tile <= 0xFF:
            out += str(tile - 0xF6)
        else:
            out += " "
    return out


def row(game, y):
    tilemap = game.read("wTilemap", SCREEN_WIDTH * 18)
    return decode(tilemap[y * SCREEN_WIDTH:(y + 1) * SCREEN_WIDTH])


def test_best_follows_points_for_every_mode_slot(game):
    base = game.symbol("wBattleTowerNormalPoints")[1]
    for slot in range(SLOTS):
        call_rom_routine(game, "UpdateBattleTowerMaxPoints",
                         a=10 + slot, hl=base + slot)
    assert best(game) == bytes(10 + slot for slot in range(SLOTS))


def test_best_is_never_lowered(game):
    base = game.symbol("wBattleTowerNormalPoints")[1]
    call_rom_routine(game, "UpdateBattleTowerMaxPoints", a=50, hl=base)
    call_rom_routine(game, "UpdateBattleTowerMaxPoints", a=20, hl=base)
    assert best(game)[0] == 50
    call_rom_routine(game, "UpdateBattleTowerMaxPoints", a=50, hl=base)
    assert best(game)[0] == 50


def test_award_raises_both_and_reset_keeps_best(game):
    call_rom_routine(game, "AwardBattleTowerPoints")
    call_rom_routine(game, "AwardBattleTowerPoints")
    assert points(game)[0] == 6 and best(game)[0] == 6
    game.write("wBattleTowerNormalPoints", bytes(SLOTS))  # failed run
    call_rom_routine(game, "AwardBattleTowerPoints")
    assert points(game)[0] == 3 and best(game)[0] == 6


def test_award_caps_at_100_and_best_matches(game):
    game.write("wBattleTowerNormalPoints", bytes((99,)))
    call_rom_routine(game, "AwardBattleTowerPoints")
    assert points(game)[0] == 100 and best(game)[0] == 100


def test_card_shows_cur_and_max_columns(game):
    game.write("wBattleTowerNormalPoints", bytes((7, 3, 0, 2, 0, 1)))
    game.write("wBattleTowerMaxPoints", bytes((100, 12, 5, 9, 4, 3)))
    call_rom_routine(game, "BattleTowerStreakCard")
    assert row(game, 4).split() == ["Cur", "Max"]
    assert row(game, 5).split() == ["Normal", "7", "100"]
    assert row(game, 6).split() == ["Inverse", "3", "12"]
    assert row(game, 7).split() == ["Trick", "Rm", "0", "5"]
    assert row(game, 10).split() == ["Cur", "Max"]
    assert row(game, 11).split() == ["Normal", "2", "9"]
    assert row(game, 12).split() == ["Inverse", "0", "4"]
    assert row(game, 13).split() == ["Trick", "Rm", "1", "3"]


def test_random_mode_card_uses_its_own_values(game):
    game.write("wBattleTowerRandomModeNormalPoints", bytes((4, 5, 6, 7, 8, 9)))
    game.write("wBattleTowerMaxPoints", bytes(6) + bytes((14, 15, 16, 17, 18, 19)))
    call_rom_routine(game, "BattleTowerRandomModeStreakCard")
    assert row(game, 5).split() == ["Normal", "4", "14"]
    assert row(game, 7).split() == ["Trick", "Rm", "6", "16"]
    assert row(game, 11).split() == ["Normal", "7", "17"]
    assert row(game, 13).split() == ["Trick", "Rm", "9", "19"]
