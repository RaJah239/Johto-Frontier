"""Play the normal opening through the first controllable outdoor map."""

from harness import Game
from opening import reach_town


def test_new_game_starters_and_movement():
    with Game() as game:
        reach_town(game)
        before = game.read("wYCoord")[0]
        game.press("down", 16, 20)
        assert game.read("wYCoord")[0] > before, "outdoor movement failed"
