"""Lava Plume plays the volcanic-rain animation: flames rise from the user, then
the screen darkens and fireballs (BATTLE_ANIM_OBJ_ERUPTION_FIREBALL) fall onto
the target, each bursting into an explosion with a white flash. The rain reaches
the target's side of the screen on either turn, and every sprite is gone and the
palette restored once the animation ends."""
import pytest

from battle_lab import MOVES, base_battle
from harness import Game

OAM = 0xFE00
MENU_TOP = 128  # the menu's own icons sit below this row
FRAMES = 300


@pytest.fixture(scope="module")
def battle_state():
    return base_battle()


def play(game, turn):
    """Play Lava Plume from the next VBlank interrupt; return each frame's (wBGP, sprites as (x, y)).

    The overworld does not call DelayFrame, so the animation is entered at the VBlank
    entry ($0040) and returns there. Interrupts are off inside the handler, but the
    animation waits on VBlank, so it starts through a stub on the stack: ei, jp PlayBattleAnim."""
    gb, rf = game.gb, game.gb.register_file
    vblank = (0, 0x0040)
    bank, address = game.symbol("PlayBattleAnim")
    hrom = game.symbol("hROMBank")[1]
    entered = []

    def enter(_):
        if entered:
            return
        entered.append(1)
        game.write_raw("wFXAnimID", MOVES["LAVA_PLUME"].to_bytes(2, "little"))
        gb.memory[game.symbol("hBattleTurn")[1]] = turn
        rf.SP -= 2
        gb.memory[rf.SP] = vblank[1] & 0xFF
        gb.memory[rf.SP + 1] = vblank[1] >> 8
        gb.memory[0x2000] = bank
        gb.memory[hrom] = bank
        stub = rf.SP - 8  # below the return address; overwritten once it has run
        for i, byte in enumerate((0xFB, 0xC3, address & 0xFF, address >> 8)):
            gb.memory[stub + i] = byte
        rf.PC = stub

    frames = []
    gb.hook_register(*vblank, enter, None)
    try:
        for _ in range(FRAMES):
            game._tick(1)
            sprites = [(gb.memory[OAM + i * 4 + 1] - 8, gb.memory[OAM + i * 4] - 16)
                       for i in range(40)
                       if 0 < gb.memory[OAM + i * 4] < MENU_TOP
                       and 0 < gb.memory[OAM + i * 4 + 1] < 168]
            frames.append((game.read("wBGP")[0], sprites))
    finally:
        gb.hook_deregister(*vblank)
    assert entered and any(s for _, s in frames), "Lava Plume drew no sprites"
    return frames


def check(frames, on_target):
    drawn = [i for i, (_, sprites) in enumerate(frames) if sprites]
    assert any(on_target(x, y) for _, sprites in frames for x, y in sprites), \
        "no fireball reached the target"
    # the animation runs about 115 frames, then clears every object
    assert drawn[-1] < FRAMES - 100, "sprites left after the animation"
    bgp = [b for b, _ in frames]
    assert 0x1B in bgp, "the screen never darkened"
    # the animation's palettes: from darkening until it restores the normal one
    # (the overworld it returns to here may change wBGP afterwards)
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
