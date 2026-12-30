"""Idle Spin option: the idle player turns clockwise every 5 frames in the
overworld and rolls for a wild encounter on every turn (IdleSpin)."""

import pytest

from battle_setup import enter_route1_grass, remove_wild_spawns
from harness import Game
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)

IDLE_SPIN = 1 << 6  # wTextboxFrame
OTHER_BIT = 1 << 7  # an unrelated wTextboxFrame bit
DOWN, UP, LEFT, RIGHT = range(4)
NEXT_CLOCKWISE = {UP: RIGHT, RIGHT: DOWN, DOWN: LEFT, LEFT: UP}
PLAYER_BIKE = 1
RATES = ("wMornEncounterRate", "wDayEncounterRate", "wNiteEncounterRate")
GRASS = (0x14, 0x18)  # COLL_LONG_GRASS, COLL_TALL_GRASS
STEP_STATE =("wStepCount", "wPoisonStepCount", "wRepelEffect")


def facing(game):
    return (game.read("wPlayerDirection")[0] >> 2) & 3


def spin_on(game, on=True):
    value = game.read("wTextboxFrame")[0] & ~IDLE_SPIN
    game.write("wTextboxFrame", bytes((value | (IDLE_SPIN if on else 0),)))


def watch_turns(game, frames):
    """Return (frame, direction) for every change of facing."""
    turns, last = [], facing(game)
    for frame in range(1, frames + 1):
        game.tick(1)
        now = facing(game)
        if now != last:
            turns.append((frame, now))
            last = now
    return turns


def step_state(game):
    return tuple(game.read(name) for name in STEP_STATE)


def test_idle_player_spins_clockwise_every_5_frames(town_state):
    with Game() as game:
        game.load_state(town_state)
        spin_on(game)
        start = facing(game)
        turns = watch_turns(game, 100)
        assert len(turns) >= 18, turns
        frames = [frame for frame, _ in turns]
        assert [b - a for a, b in zip(frames, frames[1:])] == [5] * (len(frames) - 1)
        expected = start
        for _, direction in turns:
            expected = NEXT_CLOCKWISE[expected]
            assert direction == expected, turns


def test_every_spin_turn_rolls_for_an_encounter(town_state):
    with Game() as game:
        game.load_state(town_state)
        rolls = []
        game.gb.hook_register(*game.symbol("RandomEncounter"), rolls.append, None)
        spin_on(game)
        turns = watch_turns(game, 100)
        assert len(turns) >= 18, turns
        assert len(rolls) == len(turns)


def test_spin_is_off_by_default(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert not game.read("wTextboxFrame")[0] & IDLE_SPIN
        assert watch_turns(game, 60) == []
        assert game.read("wIdleSpinTimer") == b"\x00"


@pytest.mark.parametrize("button", ("a", "b"))
def test_holding_a_button_stops_the_spin(town_state, button):
    with Game() as game:
        game.load_state(town_state)
        spin_on(game)
        game.gb.button_press(button)
        try:
            assert watch_turns(game, 60) == []
        finally:
            game.gb.button_release(button)
        assert watch_turns(game, 30) != []  # released: it spins again


@pytest.mark.parametrize("button", ("start", "select"))
def test_menus_stop_the_spin(town_state, button):
    with Game() as game:
        game.load_state(town_state)
        spin_on(game)
        game.press(button, 2, 20)
        assert game.read("wScriptRunning") != b"\x00"  # the menu runs as a script
        assert watch_turns(game, 60) == []


def test_spin_works_on_the_bicycle(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPlayerState", bytes((PLAYER_BIKE,)))
        spin_on(game)
        assert len(watch_turns(game, 40)) >= 7


def test_spinning_is_not_counted_as_steps(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wRepelEffect", b"\x0a")
        before = step_state(game)
        spin_on(game)
        assert len(watch_turns(game, 200)) >= 38
        assert step_state(game) == before


def stand_in_route1_grass(game):
    enter_route1_grass(game)
    for name in RATES:
        game.write(name, b"\x00")  # no battle on the way in
    game.press("left", 300, 30)
    for _ in range(4):  # the first press only turns to face down
        if game.read("wPlayerTileCollision")[0] in GRASS:
            break
        game.press("down", 16, 30)
    assert game.read("wPlayerTileCollision")[0] in GRASS


def test_spinning_in_grass_finds_a_wild_mon_without_a_press(town_state):
    with Game() as game:
        game.load_state(town_state)
        stand_in_route1_grass(game)
        game.hook("StartBattle")
        game.hits.discard("StartBattle")
        before = step_state(game)
        position = game.read("wXCoord", 2)
        for name in RATES:
            game.write(name, b"\xff")
        spin_on(game)
        game.until(lambda: "StartBattle" in game.hits, limit=200, step=1)
        assert "StartBattle" in game.hits
        assert game.read("wXCoord", 2) == position  # it never moved
        assert step_state(game) == before


def test_no_encounter_in_grass_with_the_option_off(town_state):
    with Game() as game:
        game.load_state(town_state)
        stand_in_route1_grass(game)
        remove_wild_spawns(game)  # a grass encounter only, not a spawn that spots the player
        game.hook("StartBattle")
        game.hits.discard("StartBattle")
        for name in RATES:
            game.write(name, b"\xff")
        game.tick(200)
        assert "StartBattle" not in game.hits


def test_option_toggles_on_left_or_right(town_state):
    D_RIGHT, D_LEFT = 0x10, 0x20
    with Game() as game:
        game.load_state(town_state)
        game.write("wTextboxFrame", bytes((OTHER_BIT | 2,)))
        for press, on in ((D_RIGHT, True), (0, True), (D_LEFT, False), (0, False)):
            game.gb.memory[game.symbol("hJoyPressed")[1]] = press
            call_rom_routine(game, "Options_IdleSpin")
            value = game.read("wTextboxFrame")[0]
            assert bool(value & IDLE_SPIN) == on
            assert value & ~IDLE_SPIN == OTHER_BIT | 2  # other settings untouched


def test_frame_option_keeps_the_idle_spin_setting(town_state):
    D_RIGHT = 0x10
    with Game() as game:
        game.load_state(town_state)
        game.write("wTextboxFrame", bytes((IDLE_SPIN | 7,)))  # frame 8 wraps to 1
        game.gb.memory[game.symbol("hJoyPressed")[1]] = D_RIGHT
        call_rom_routine(game, "Options_Frame")
        assert game.read("wTextboxFrame") == bytes((IDLE_SPIN,))
