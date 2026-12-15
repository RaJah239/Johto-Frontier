"""Battle Tower card: current points and the stored best (Cur / Max)."""

from pathlib import Path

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


AWARDS = (("AwardBattleTowerPoints", False, False),
          ("AwardBattleTowerHardModePoints", False, True),
          ("AwardBattleTowerRandomModePoints", True, False),
          ("AwardBattleTowerRandomModeHardModePoints", True, True))


@pytest.mark.parametrize("routine,mirror,hard", AWARDS)
@pytest.mark.parametrize("mode", (0, 1, 2))
def test_every_award_routine_raises_points_and_best_of_its_slot(
        game, routine, mirror, hard, mode):
    set_mode(game, mirror=mirror, hard=hard, mode=mode)
    slot = mirror * 6 + hard * 3 + mode
    call_rom_routine(game, routine)
    call_rom_routine(game, routine)
    expected = bytearray(SLOTS)
    expected[slot] = 6
    assert points(game) == bytes(expected)
    assert best(game) == bytes(expected)
    game.write("wBattleTowerNormalPoints", bytes(SLOTS))  # failed run
    call_rom_routine(game, routine)
    expected_points = bytearray(SLOTS)
    expected_points[slot] = 3
    assert points(game) == bytes(expected_points)
    assert best(game) == bytes(expected)  # best survives the reset


def test_award_caps_at_100_and_best_matches(game):
    game.write("wBattleTowerNormalPoints", bytes((99,)))
    call_rom_routine(game, "AwardBattleTowerPoints")
    assert points(game)[0] == 100 and best(game)[0] == 100


def event_index(name):
    """Index of an event flag in constants/event_flags.asm (const / const_next)."""
    index = 0
    path = Path(__file__).resolve().parents[2] / "constants/event_flags.asm"
    for line in path.read_text(encoding="utf-8").splitlines():
        text = line.split(";")[0].split()
        if len(text) == 2 and text[0] == "const_next":
            index = int(text[1])
        elif len(text) == 2 and text[0] == "const":
            if text[1] == name:
                return index
            index += 1
    raise KeyError(name)


def set_mode(game, *, mirror=False, hard=False, mode=0):
    """mode: 0 normal, 1 inverse, 2 trick room."""
    flags = bytearray(game.read("wEventFlags", 0x100))
    for name, on in (("EVENT_BATTLE_TOWER_INVERSE_MODE", mode == 1),
                     ("EVENT_BATTLE_TOWER_TRICK_ROOM_MODE", mode == 2)):
        i = event_index(name)
        if on:
            flags[i // 8] |= 1 << (i % 8)
        else:
            flags[i // 8] &= ~(1 << (i % 8))
    game.write("wEventFlags", bytes(flags))
    options = game.read("wOptions2")[0] & ~0x10
    game.write("wOptions2", bytes((options | (0x10 if hard else 0),)))
    game.write("wCopyEnemyParty", bytes((1 if mirror else 0,)))


@pytest.mark.parametrize("mirror", (False, True))
@pytest.mark.parametrize("hard", (False, True))
@pytest.mark.parametrize("mode", (0, 1, 2))
def test_slot_matches_the_points_byte_of_each_mode(game, mirror, hard, mode):
    set_mode(game, mirror=mirror, hard=hard, mode=mode)
    call_rom_routine(game, "GetBattleTowerPointsSlot")
    assert game.gb.register_file.A == mirror * 6 + hard * 3 + mode


def test_abandoned_run_forfeits_only_its_own_slot(game):
    game.write("wBattleTowerNormalPoints", bytes(range(30, 30 + SLOTS)))
    game.write("wBattleTowerMaxPoints", bytes(range(60, 60 + SLOTS)))
    set_mode(game, mirror=True, hard=True, mode=1)  # slot 10
    call_rom_routine(game, "MarkBattleTowerStreakAtStake")
    set_mode(game)  # the loaded save may not know the mode: slot comes from SRAM
    call_rom_routine(game, "ForfeitBattleTowerStreak")
    expected = bytearray(range(30, 30 + SLOTS))
    expected[10] = 0
    assert points(game) == bytes(expected)
    assert best(game) == bytes(range(60, 60 + SLOTS))  # best is kept


def test_forfeit_reaches_the_last_slot_without_overrun(game):
    game.write("wBattleTowerNormalPoints", bytes(range(30, 30 + SLOTS)))
    game.write("wChartScrollDelay", bytes((77,)))  # byte right after the block
    set_mode(game, mirror=True, hard=True, mode=2)  # slot 11
    call_rom_routine(game, "MarkBattleTowerStreakAtStake")
    call_rom_routine(game, "ForfeitBattleTowerStreak")
    assert points(game)[11] == 0 and points(game)[:11] == bytes(range(30, 41))
    assert game.read("wChartScrollDelay")[0] == 77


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
