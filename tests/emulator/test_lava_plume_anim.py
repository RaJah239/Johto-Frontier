"""Lava Plume plays the volcanic-rain animation: flames rise from the user, then
the screen darkens and fireballs (BATTLE_ANIM_OBJ_ERUPTION_FIREBALL) fall onto
the target, each bursting into an explosion with a white flash. The rain reaches
the target's side of the screen on either turn, and every sprite is gone and the
palette restored once the animation ends."""
import pytest

from battle_lab import base_battle, play_anim
from harness import Game

FRAMES = 300


@pytest.fixture(scope="module")
def battle_state():
    return base_battle()


def play(game, turn):
    return play_anim(game, "LAVA_PLUME", turn, FRAMES)


def check(frames, on_target):
    drawn = [i for i, (_, sprites) in enumerate(frames) if sprites]
    assert any(on_target(x, y) for _, sprites in frames for x, y in sprites), \
        "no fireball reached the target"
    # the animation runs about 115 frames, then clears every object
    assert drawn[-1] < FRAMES - 100, "sprites left after the animation"
    bgp = [b for b, _ in frames]
    assert 0x1B in bgp, "the screen never darkened"
    # the animation's palettes: from darkening until it restores the normal one
    # (the battle menu it returns to here may change wBGP afterwards)
    start = bgp.index(0x1B)
    end = next((i for i in range(start, len(bgp)) if bgp[i] not in (0x1B, 0)), None)
    assert end is not None and bgp[end] == bgp[0], "palette not restored"
    window = bgp[start:end]
    flashes = sum(1 for a, b in zip(window, window[1:]) if b == 0 and a != 0)
    assert flashes == 6, flashes  # one per explosion


def test_lava_plume_rains_on_enemy(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        check(play(game, turn=0), lambda x, y: x >= 104 and y < 56)


def test_lava_plume_rains_on_player(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        check(play(game, turn=1), lambda x, y: x < 72 and y >= 48)
