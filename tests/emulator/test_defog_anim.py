"""Defog has its own animation, no longer Whirlwind's: four fog clouds
(BATTLE_ANIM_OBJ_DEFOG) hang over the target while gusts leave the user; when the
gusts arrive, the fog is blown off the far side of the screen, then the screen
flashes white. Checked on either turn."""
import pytest

from battle_lab import base_battle, play_anim
from harness import Game

# the animation ends near frame 185; the harness's return to the battle menu
# breaks down about 20 frames after any animation, so stop before that
FRAMES = 195
FOG_UP = 20      # the clouds are drawn, the gusts not yet
GUSTS_OUT = 60   # the first gusts have left the user


@pytest.fixture(scope="module")
def battle_state():
    return base_battle()


def play(game, move, turn):
    return play_anim(game, move, turn, FRAMES)


def gust_rows(frames, is_gust, frame):
    return [y for x, y in frames[frame][1] if is_gust(x, y)]


def check(frames, on_target, near_user, past_target):
    fog = frames[FOG_UP][1]
    assert len(fog) == 16 and all(on_target(x, y) for x, y in fog), fog  # 4 clouds of 4 tiles
    assert any(near_user(x, y) for x, y in frames[GUSTS_OUT][1]), "no gust left the user"
    assert any(past_target(x, y) for _, sprites in frames[FOG_UP:] for x, y in sprites), \
        "the fog was not blown away from the user"
    drawn = [i for i, (_, sprites) in enumerate(frames) if sprites]
    assert drawn[-1] < FRAMES - 10, "sprites left after the animation"
    assert 0 in [bgp for bgp, _ in frames[drawn[-1]:]], "no white flash once the fog cleared"


def test_defog_clears_enemy_side(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        check(play(game, "DEFOG", 0),
              lambda x, y: x >= 96 and y < 48,
              lambda x, y: x < 72 and y >= 48,
              lambda x, y: x >= 154)


def test_defog_clears_player_side(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        check(play(game, "DEFOG", 1),
              lambda x, y: x < 64 and y >= 40,
              lambda x, y: x >= 88 and y < 48,
              lambda x, y: x < 0)


@pytest.mark.parametrize("turn", (0, 1))
def test_defog_gusts_head_for_the_target(battle_state, turn):
    """The player's gusts rise towards the foe; the foe's fall towards the player
    (Whirlwind's rise on either turn), starting on screen."""
    with Game() as game:
        game.load_state(battle_state)
        frames = play(game, "DEFOG", turn)
    is_gust = (lambda x, y: x < 88) if turn == 0 else (lambda x, y: x >= 80)  # clear of the fog
    first, later = gust_rows(frames, is_gust, 32)[0], gust_rows(frames, is_gust, 64)[0]
    assert first >= 0
    assert (later < first - 24) if turn == 0 else (later > first + 24), (first, later)


def test_defog_differs_from_whirlwind(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        defog = [s for _, s in play(game, "DEFOG", 0)]
    with Game() as game:
        game.load_state(battle_state)
        whirlwind = [s for _, s in play(game, "WHIRLWIND", 0)]
    assert defog != whirlwind
