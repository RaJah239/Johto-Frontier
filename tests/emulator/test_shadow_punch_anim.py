"""Shadow Punch: the user lunges forward and vanishes, the screen goes dark
(wBGP $1b) while the punch lands, then the palette is restored and the user
reappears in its usual spot. Checked on either turn."""
import pytest

from battle_lab import base_battle, play_anim
from harness import Game

FRAMES = 95  # the animation ends near frame 85
DARK, NORMAL = 0x1B, 0xE4
WHITE = (248, 248, 248)
USER_PIC = {0: (0, 40, 64, 96), 1: (96, 0, 160, 56)}  # (left, top, right, bottom) on screen
TARGET_PIC = {0: USER_PIC[1], 1: USER_PIC[0]}


@pytest.fixture(scope="module")
def battle_state():
    return base_battle()


def play(game, turn):
    """(wBGP, sprites, ink in the user's pic, the target's pic) per frame."""
    left, top, right, bottom = USER_PIC[turn]
    ink, target = [], []
    tick = game._tick

    def watched(n, *args):
        result = tick(n, True)
        image = game.gb.screen.image.convert("RGB")
        ink.append(sum(image.getpixel((x, y)) != WHITE
                       for x in range(left, right, 2) for y in range(top, bottom, 2)))
        target.append(image.crop(TARGET_PIC[turn]).tobytes())
        return result
    game._tick = watched
    try:
        frames = play_anim(game, "SHADOW_PUNCH", turn, FRAMES)
    finally:
        game._tick = tick
    return [(bgp, sprites, n, t) for (bgp, sprites), n, t in zip(frames, ink, target)]


@pytest.mark.parametrize("turn", (0, 1))
def test_shadow_punch_vanish_dark_punch_return(battle_state, turn):
    with Game() as game:
        game.load_state(battle_state)
        frames = play(game, turn)
    bgp = [b for b, *_ in frames]
    shown = frames[0][2]
    assert shown > 50, "the user's pic was not on screen to begin with"
    dark = bgp.index(DARK)
    assert frames[dark - 1][2] < shown // 10, "the user did not vanish before the dark"
    # the user's lunge scrolls whole rows; the target shares some of them but must not move
    moved = [i for i in range(dark) if frames[i][3] != frames[0][3]]
    assert not moved, f"the target moved with the user's lunge on frames {moved}"
    back = next(i for i in range(dark, len(bgp)) if bgp[i] != DARK)
    assert any(sprites for _, sprites, *_ in frames[dark:back]), "the punch did not land in the dark"
    assert bgp[back] == NORMAL and DARK not in bgp[back:], "the palette was not restored"
    # the restored palette shows a frame later; the user is still away then
    assert frames[back + 2][2] < shown // 10, "the user reappeared before the screen returned"
    # (the harness blanks the screen some frames after any animation ends)
    assert any(abs(n - shown) <= shown // 20 for _, _, n, _ in frames[back + 2:]), \
        "the user did not reappear in its spot"
