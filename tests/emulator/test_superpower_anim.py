"""Superpower (Power Aura Rush): flames flicker around the user, which then
vanishes to rush the target; a 48x48 starburst (a 6x6 block of sprites) bursts
on the target while the user is away, and the user is back in its spot by the
end. Checked on either turn."""
import pytest

from battle_lab import base_battle, play_anim
from harness import Game

FRAMES = 224  # the animation ends near frame 180
WHITE = (248, 248, 248)
USER_PIC = {0: (0, 40, 64, 96), 1: (96, 0, 160, 56)}  # (left, top, right, bottom) on screen
TARGET_PIC = {0: USER_PIC[1], 1: USER_PIC[0]}


@pytest.fixture(scope="module")
def battle_state():
    return base_battle()


def play(game, turn):
    """(sprites, ink in the user's pic) per frame."""
    left, top, right, bottom = USER_PIC[turn]
    ink = []
    tick = game._tick

    def watched(n, *args):
        result = tick(n, True)
        image = game.gb.screen.image.convert("RGB")
        ink.append(sum(image.getpixel((x, y)) != WHITE
                       for x in range(left, right, 2) for y in range(top, bottom, 2)))
        return result
    game._tick = watched
    try:
        frames = play_anim(game, "SUPERPOWER", turn, FRAMES)
    finally:
        game._tick = tick
    return [(sprites, n) for (_, sprites), n in zip(frames, ink)]


def star(sprites):
    """Top-left of a 6x6 block of sprites, or None."""
    placed = set(sprites)
    for x, y in placed:
        if all((x + 8 * i, y + 8 * j) in placed for i in range(6) for j in range(6)):
            return x, y
    return None


def near(box, x, y, margin=16):
    left, top, right, bottom = box
    return left - margin <= x <= right + margin and top - margin <= y <= bottom + margin


@pytest.mark.parametrize("turn", (0, 1))
def test_superpower_aura_then_starburst_on_target(battle_state, turn):
    with Game() as game:
        game.load_state(battle_state)
        frames = play(game, turn)
    shown = frames[0][1]
    assert shown > 50, "the user's pic was not on screen to begin with"
    seen = [i for i, (sprites, _) in enumerate(frames) if star(sprites)]
    assert seen, "the starburst never appeared"
    first = seen[0]
    aura = [s for sprites, _ in frames[:first] for s in sprites]
    assert len(aura) > 100, "no flame aura before the rush"
    flames = [s for s in aura if near(USER_PIC[turn], *s)]
    assert len(flames) > len(aura) * 3 // 4, "the aura was not around the user"
    x, y = star(frames[first][0])
    left, top, right, bottom = TARGET_PIC[turn]
    assert left <= x + 24 <= right and top <= y + 24 <= bottom, \
        f"the starburst was centred at ({x + 24}, {y + 24}), off the target's pic"
    assert all(n < shown // 10 for i, (_, n) in enumerate(frames) if i in seen), \
        "the user was on screen during the starburst"
    assert any(abs(n - shown) <= shown // 20 for _, n in frames[seen[-1]:]), \
        "the user did not return to its spot"
