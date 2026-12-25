"""Sticky Web has its own animation, no longer Spider Web's: three silk bundles
(BATTLE_ANIM_OBJ_STICKY_WEB_SILK) arc onto the target's ground, strands
(BATTLE_ANIM_OBJ_STICKY_WEB_STRAND) net them together there, then dew glints
(BATTLE_ANIM_OBJ_STICKY_WEB_DEW) twinkle on the net. On either turn the net stays
at the target's feet, above the textbox, and every sprite is gone at the end."""
import pytest

from battle_lab import base_battle, play_anim
from harness import Game

FRAMES = 140      # the animation ends near frame 125
LANDED = 64       # all three bundles are down, no strands yet
NETTED = 88       # strands are up, no dew yet
DEW = range(92, 121)
TEXTBOX_TOP = 96


@pytest.fixture(scope="module")
def battle_state():
    return base_battle()


def play(game, move, turn):
    return [sprites for _, sprites in play_anim(game, move, turn, FRAMES)]


@pytest.mark.parametrize("turn, on_ground", (
    (0, lambda x, y: x >= 80 and 44 <= y < 72),   # the foe's feet
    (1, lambda x, y: x < 80 and 72 <= y < TEXTBOX_TOP - 7),  # the player's feet
))
def test_sticky_web_nets_the_targets_ground(battle_state, turn, on_ground):
    with Game() as game:
        game.load_state(battle_state)
        frames = play(game, "STICKY_WEB", turn)
    silk = frames[LANDED]
    assert len(silk) == 3 and all(on_ground(x, y) for x, y in silk), silk
    net = frames[NETTED]
    assert len(net) > len(silk) and all(on_ground(x, y) for x, y in net), net
    assert max(len(frames[i]) for i in DEW) > len(net), "no dew glinted"
    drawn = [i for i, sprites in enumerate(frames) if sprites]
    assert drawn[-1] < FRAMES - 8, "sprites left after the animation"


def test_sticky_web_differs_from_spider_web(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        sticky = play(game, "STICKY_WEB", 0)
    with Game() as game:
        game.load_state(battle_state)
        spider = play(game, "SPIDER_WEB", 0)
    assert sticky != spider
