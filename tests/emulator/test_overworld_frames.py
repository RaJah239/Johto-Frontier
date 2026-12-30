"""Walking scrolls the screen every frame: no frame is dropped at a step's end.

The frame a step ends counts the step (CountStep) and starts the next one,
which loads the map for it (UpdateOverworldMap). The wild spawns' step work
(WildSpawnStep) runs a frame later, and a new spawn's search for a spot
(WILD_SPAWN_TRIES random spots) is spread over the frames after it, never on
the frame a step ends (WildSpawnFrame): all of it in one frame took more than
a frame."""

import pytest

from battle_setup import enter_route1_grass, remove_wild_spawns
from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

PENDING_STEP, PENDING_SWAP, PENDING_RESPAWN = 1 << 0, 1 << 1, 1 << 2
ROUND = 1 << 6
FRAME_TRIES, TRIES = 16, 48
ARRIVING, RETRY = 1 << 6, 1 << 7

SCX, SCY = 0xFF43, 0xFF42


def walk(game, button, frames):
    """Hold button; the background scroll each frame."""
    scroll = []
    game.gb.button_press(button)
    try:
        for _ in range(frames):
            game.tick(1)
            scroll.append((game.gb.memory[SCX], game.gb.memory[SCY]))
    finally:
        game.gb.button_release(button)
    game.tick(24)
    return scroll


def dropped(scroll):
    """Frames, between the first and last scroll change, that didn't scroll."""
    changes = [i for i in range(1, len(scroll)) if scroll[i] != scroll[i - 1]]
    return [i for i in range(changes[0], changes[-1] + 1) if scroll[i] == scroll[i - 1]]


def test_walking_drops_no_frames(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.tick(60)
        x = game.read("wXCoord")[0]
        stalls = []
        for _ in range(6):  # 60 steps: the spawns' swaps and respawn tries come up
            for button in ("left", "right"):
                stalls += dropped(walk(game, button, 5 * 16 + 8))
        assert game.read("wXCoord")[0] == x + 1  # it walked (4 left, then 5 right)
        assert stalls == []


def test_spawn_step_runs_the_frame_after_the_step(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.tick(60)
        game.hook("WildSpawnStep")
        game.hook("CountStep")
        step_frame = spawn_frame = None
        game.gb.button_press("left")
        try:
            for frame in range(40):
                game.hits.clear()
                game.tick(1)
                if "CountStep" in game.hits and step_frame is None:
                    step_frame = frame
                    assert "WildSpawnStep" not in game.hits
                    assert game.read("wWildSpawnStepPending")[0] & PENDING_STEP
                if "WildSpawnStep" in game.hits and spawn_frame is None:
                    spawn_frame = frame
        finally:
            game.gb.button_release("left")
        assert step_frame is not None
        assert spawn_frame == step_frame + 1
        assert not game.read("wWildSpawnStepPending")[0] & PENDING_STEP


@pytest.fixture(scope="module")
def route_grass_state(town_state):
    """In Route 1's grass, with no grass battles: the wild spawns stay."""
    with Game() as game:
        game.load_state(town_state)
        enter_route1_grass(game)
        for name in ("wMornEncounterRate", "wDayEncounterRate", "wNiteEncounterRate"):
            game.write(name, b"\x00")
        game.tick(60)
        return game.save_state()


def test_walking_on_a_route_with_spawns_drops_no_frames(route_grass_state):
    with Game() as game:
        game.load_state(route_grass_state)
        stalls = []
        for _ in range(8):  # with the spawns' swaps and respawns
            for button in ("left", "right"):
                stalls += dropped(walk(game, button, 4 * 16 + 8))
        assert not game.read("wBattleMode")[0]
        assert stalls == []


def count_tries(game):
    """Count the spots tried (CheckSpawnSpot) into the returned list's item."""
    tries = [0]
    game.gb.hook_register(*game.symbol("CheckSpawnSpot"), lambda _: tries.__setitem__(0, tries[0] + 1), None)
    return tries


def test_a_respawn_searches_a_third_of_its_spots_a_frame(route_grass_state):
    with Game() as game:
        game.load_state(route_grass_state)
        bank, base = game.symbol("wPlayerStruct")
        steps = base + 0x23 + 1  # wWildSpawnSteps (OBJECT_SPAWN_DY + 1)
        remove_wild_spawns(game)  # room for one
        game.gb.memory[bank, steps] = 0
        # standing still: each frame searches; every spot is outside the map
        game.write("wMapWidth", b"\x00")
        game.write("wMapHeight", b"\x00")
        tries = count_tries(game)
        game.write("wWildSpawnStepPending", bytes((PENDING_RESPAWN,)))
        counts = []
        for _ in range(5):
            tries[0] = 0
            game.tick(1)
            counts.append(tries[0])
        assert counts == [FRAME_TRIES] * (TRIES // FRAME_TRIES) + [0, 0]
        assert game.read("wWildSpawnStepPending")[0] == 0  # it gave up
        assert game.gb.memory[bank, steps] & RETRY  # and tries again after WILD_SPAWN_RETRY_STEPS


def test_no_spawn_search_on_the_frame_a_step_ends(route_grass_state):
    with Game() as game:
        game.load_state(route_grass_state)
        remove_wild_spawns(game)  # room for one
        tries = count_tries(game)
        game.call("WildSpawnFrame", raw_writes={  # PLAYERSTEP_STOP: a step just ended
            "wWildSpawnStepPending": bytes((PENDING_RESPAWN,)), "wPlayerStepFlags": bytes((1 << 6,))})
        assert tries[0] == 0
        assert game.read("wWildSpawnStepPending")[0] == PENDING_RESPAWN
        game.write("wPlayerStepFlags", b"\x00")
        game.call("WildSpawnFrame")  # any other frame: its share of the search
        assert 0 < tries[0] <= FRAME_TRIES
