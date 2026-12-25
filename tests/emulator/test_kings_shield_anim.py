"""King's Shield has its own animation, no longer Protect's: steel swords
(BATTLE_ANIM_OBJ_SWORDS_DANCE in PAL_BTLCUSTOM_METALLIC) spin up around the user,
then fold into a gold screen (BATTLE_ANIM_OBJ_SCREEN in PAL_BTLCUSTOM_GLOW_YELLOW)
while the user's pic turns metallic. On either turn the user's palette is
restored and every sprite is gone once the animation ends."""
import pytest

from battle_lab import base_battle, play_anim
from harness import Game

# the animation ends near frame 100; the harness's return to the battle menu
# breaks down about 20 frames after any animation (palettes go blank first),
# so stop before that and check the palette as the animation restores it
FRAMES = 112
PAL_BATTLE_OB_GRAY, PAL_BATTLE_OB_YELLOW = 2, 3


def rgb(*colors):
    return b"".join((r | g << 5 | b << 10).to_bytes(2, "little") for r, g, b in colors)


METALLIC = rgb((31, 31, 31), (20, 20, 20), (10, 10, 10), (0, 0, 0))
GLOW_YELLOW = rgb((31, 31, 31), (31, 31, 7), (31, 24, 2), (31, 16, 1))


@pytest.fixture(scope="module")
def battle_state():
    return base_battle()


def pal(game, name, index):
    return game.read_raw(name, 64)[index * 8:index * 8 + 8]


def play(game, move, turn):
    """(sprites, user BG pal, gray OB pal, yellow OB pal) per frame."""
    user = turn  # PAL_BATTLE_BG_PLAYER = 0, PAL_BATTLE_BG_ENEMY = 1
    pals = []
    tick = game._tick

    def watched(n, *args):
        result = tick(n, *args)
        pals.append((pal(game, "wBGPals2", user), pal(game, "wOBPals2", PAL_BATTLE_OB_GRAY),
                     pal(game, "wOBPals2", PAL_BATTLE_OB_YELLOW)))
        return result
    game._tick = watched
    try:
        frames = play_anim(game, move, turn, FRAMES)
    finally:
        game._tick = tick
    return [(sprites, *p) for (_, sprites), p in zip(frames, pals)]


@pytest.mark.parametrize("turn", (0, 1))
def test_kings_shield_steel_swords_then_gold_screen(battle_state, turn):
    with Game() as game:
        game.load_state(battle_state)
        frames = play(game, "KINGS_SHIELD", turn)
    drawn = [i for i, (sprites, *_) in enumerate(frames) if sprites]
    assert any(gray == METALLIC for sprites, _, gray, _ in frames if sprites), "swords not steel"
    assert any(yellow == GLOW_YELLOW for sprites, _, _, yellow in frames if sprites), "screen not gold"
    metallic = [i for i, (_, bg, _, _) in enumerate(frames) if bg == METALLIC]
    assert metallic, "the user never turned metallic"
    assert frames[metallic[-1] + 1][1] == frames[0][1], "the user's palette was not restored"
    assert drawn[-1] < metallic[-1], "sprites left after the animation"


def test_kings_shield_differs_from_protect(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        shield = [s for s, *_ in play(game, "KINGS_SHIELD", 0)]
    with Game() as game:
        game.load_state(battle_state)
        protect = [s for s, *_ in play(game, "PROTECT", 0)]
    assert shield != protect
