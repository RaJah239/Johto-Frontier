"""Walking scrolls the screen every frame: no frame is dropped at a step's end.

The frame a step ends counts the step (CountStep) and starts the next one,
which loads the map for it (UpdateOverworldMap). The wild spawns' step work
(WildSpawnStep: a swap, a respawn's search for a spot) runs a frame later
(HandleMap), since all of it in one frame took more than a frame."""

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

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
                    assert game.read("wWildSpawnStepPending")[0]
                if "WildSpawnStep" in game.hits and spawn_frame is None:
                    spawn_frame = frame
        finally:
            game.gb.button_release("left")
        assert step_frame is not None
        assert spawn_frame == step_frame + 1
        assert not game.read("wWildSpawnStepPending")[0]
