"""Rock Tomb's rocks land at the foot of the target: on the enemy, at the bottom of its
front pic (row 55); on the player, at least one pixel above the textbox (row 96)."""
import pytest

from battle_lab import base_battle, play_anim
from harness import Game

TEXTBOX_TOP = 96
ENEMY_PIC_BOTTOM = 55


@pytest.fixture(scope="module")
def battle_state():
    return base_battle()


def rock_rows(game, turn, frames=300):
    """Play Rock Tomb; return (top, bottom) screen rows its sprites cover."""
    rows = [y for _, sprites in play_anim(game, "ROCK_TOMB", turn, frames)
            for _, y in sprites]
    return min(rows), max(rows) + 7


def test_rocks_land_at_enemy_pic_bottom(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        assert rock_rows(game, turn=0)[1] == ENEMY_PIC_BOTTOM


def test_rocks_stay_above_textbox_on_player(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        assert rock_rows(game, turn=1)[1] < TEXTBOX_TOP
