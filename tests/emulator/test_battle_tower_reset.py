"""Battle Tower: resetting out of a run forfeits its streak, through the real scripts.

A real save is made first (the tower only trusts a loaded, matching save file).
The state a reset in the middle of a run leaves behind is then written the way
the game writes it: challenge state IN_PROGRESS plus the streak slot in SRAM.
"""

from contextlib import contextmanager

import pytest

from battle_setup import queue_script, queue_warp
from harness import Game
from opening import reach_town

PLAZA_GROUP = 17
BATTLE_TOWER_1F = 4
SCENE_CHECKSTATE = 0
NO_CHALLENGE, SAVED_AND_LEFT, IN_PROGRESS = 0, 1, 2
SAVED_POINTS, SAVED_BEST = 33, 60


def state(game):
    return game.read("sBattleTowerChallengeState")[0]


def points(game):
    return game.read("wBattleTowerNormalPoints")[0]


def best(game):
    return game.read("wBattleTowerMaxPoints")[0]


@pytest.fixture(scope="module")
def cartridge():
    """A saved game holding 33 current / 60 best points in the Normal slot."""
    with Game() as game:
        reach_town(game)
        game.write("wBattleTowerNormalPoints", bytes((SAVED_POINTS,)))
        game.write("wBattleTowerMaxPoints", bytes((SAVED_BEST,)))
        game.hook("SaveGameData")
        game.hook("SaveBackupChecksum")
        game.write("wOptions3", bytes((game.read("wOptions3")[0] | 8,)))
        game.press("start", 60, 100)
        game.until(lambda: "SaveBackupChecksum" in game.hits, limit=2000,
                   button="a")
        game.tick(120)
        return game.export_cartridge()


@contextmanager
def loaded(cartridge, expect_points=SAVED_POINTS):
    ram, rtc = cartridge
    with Game(ram=ram, rtc=rtc) as game:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue",
                     "PlayerEvents"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000,
                   button="start")
        game.until(lambda: "Continue" in game.hits, limit=2000, button="a")
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")
        assert points(game) == expect_points and best(game) == SAVED_BEST
        yield game


def leave_run_in_progress(game):
    """What resetting mid-run leaves: SRAM says in progress, Normal slot at stake."""
    game.write("sBattleTowerChallengeState", bytes((IN_PROGRESS,)))
    game.write("sBattleTowerStreakSlot", bytes((0,)))


def record_saves(game):
    """Log (challenge state, current points) at every save."""
    saves = []
    game.gb.hook_register(
        *game.symbol("SaveGameData"),
        lambda _: saves.append((state(game), points(game))), None)
    return saves


def test_reloading_after_a_reset_forfeits_the_streak_and_saves_it(cartridge):
    with loaded(cartridge) as game:
        leave_run_in_progress(game)
        game.write("wBattleTower1FSceneID", bytes((SCENE_CHECKSTATE,)))
        saves = record_saves(game)
        game.hook("ForfeitBattleTowerStreak")
        queue_warp(game, PLAZA_GROUP, BATTLE_TOWER_1F, 7, 7)
        game.until(lambda: state(game) == NO_CHALLENGE, limit=6000, button="a")
        assert "ForfeitBattleTowerStreak" in game.hits
        assert points(game) == 0 and best(game) == SAVED_BEST
        # the zeroed streak was saved while the run still counted as in progress
        assert saves and saves[-1] == (IN_PROGRESS, 0)
        game.tick(60)
        ram, rtc = game.export_cartridge()

    # resetting again after the forfeit must not bring the old streak back
    with loaded((ram, rtc), expect_points=0) as again:
        assert best(again) == SAVED_BEST
        assert state(again) == NO_CHALLENGE


def test_a_reset_during_the_loss_script_still_forfeits(cartridge):
    with loaded(cartridge) as game:
        leave_run_in_progress(game)
        saves = record_saves(game)
        queue_script(game, "Script_FailedBattleTowerChallenge")
        game.until(lambda: state(game) == NO_CHALLENGE, limit=6000, button="a")
        assert points(game) == 0 and best(game) == SAVED_BEST
        # the challenge is only cancelled after the zeroed streak is saved
        assert saves and saves[-1] == (IN_PROGRESS, 0)


def test_a_saved_and_left_challenge_is_not_forfeited(cartridge):
    with loaded(cartridge) as game:
        game.write("sBattleTowerChallengeState", bytes((SAVED_AND_LEFT,)))
        game.write("sBattleTowerStreakSlot", bytes((0,)))
        game.write("wBattleTower1FSceneID", bytes((SCENE_CHECKSTATE,)))
        game.hook("ForfeitBattleTowerStreak")
        queue_warp(game, PLAZA_GROUP, BATTLE_TOWER_1F, 7, 7)
        game.tick(900)
        assert "ForfeitBattleTowerStreak" not in game.hits
        assert points(game) == SAVED_POINTS
        assert state(game) == SAVED_AND_LEFT
