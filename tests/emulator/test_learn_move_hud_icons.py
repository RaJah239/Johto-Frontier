"""Closing the in-battle move-replace screen restores the HUD status icon tiles.

The move list draws its type icons over BG tiles $79-$7c, which the battle HUDs
use for their status icons. Regression: ChooseMoveToForget's teardown rebuilt the
battle screen without reloading them, so the foe's HUD showed part of a type label
next to its level until the HUD was next redrawn."""

import pytest

from battle_setup import start_wild_battle
from harness import ROOT, Game
from opening import reach_town

PLAYER_TILE, ENEMY_TILE = 0x79, 0x7B
TILE = 16
ICON = 2 * TILE  # each status icon is two tiles; icon 0 is a healthy mon's


@pytest.fixture(scope="module")
def battle_state():
    with Game() as game:
        reach_town(game)
        start_wild_battle(game)
        return game.save_state()


def run_with_interrupts(game, name, limit=600):
    """Call routine name on the game's own stack with interrupts on (it waits for
    frames; the battle menu state is inside the VBlank handler, interrupts off),
    through an `ei; jp name` stub, until it returns to a `jr @` at $0100.
    Destroys the game's execution context."""
    gb, rf = game.gb, game.gb.register_file
    bank, address = game.symbol(name)
    gb.memory[0x2000] = bank
    gb.memory[game.symbol("hROMBank")[1]] = bank
    gb.memory[0, 0x100:0x102] = [0x18, 0xFE]
    sp = rf.SP - 2
    gb.memory[sp:sp + 2] = [0x00, 0x01]
    rf.SP = sp
    stub = sp - 8  # below the return address; overwritten once it has run
    gb.memory[stub:stub + 4] = [0xFB, 0xC3, address & 0xFF, address >> 8]
    rf.PC = stub
    # a frame ends in the VBlank handler, so catch the return with a hook
    returned = []
    gb.hook_register(0, 0x100, lambda _: returned.append(rf.SP), None)
    try:
        for _ in range(limit):
            gb.tick(1, False)
            if returned:
                assert returned[0] == sp + 2, name
                return
    finally:
        gb.hook_deregister(0, 0x100)
    raise AssertionError(f"{name} did not return within {limit} frames")


def vram_tiles(game, tile, count):
    start = 0x9000 + tile * TILE
    return bytes(game.gb.memory[0, start:start + count * TILE])


def test_move_replace_teardown_reloads_hud_status_icons(battle_state):
    healthy_player = (ROOT / "gfx/battle/status.2bpp").read_bytes()[:ICON]
    healthy_enemy = (ROOT / "gfx/battle/status-enemy.2bpp").read_bytes()[:ICON]
    with Game() as game:
        game.load_state(battle_state)
        assert game.read("wBattleMode")[0]
        assert game.read("wEnemyMonStatus")[0] == 0
        assert game.read("wBattleMonStatus")[0] == 0
        assert vram_tiles(game, ENEMY_TILE, 2) == healthy_enemy
        assert vram_tiles(game, PLAYER_TILE, 2) == healthy_player

        # the move list's type icons, standing in: junk over the icon tiles
        start = 0x9000 + PLAYER_TILE * TILE
        lcdc = game.gb.memory[0xFF40]
        game.gb.memory[0xFF40] = 0  # LCD off so VRAM takes the writes
        game.gb.memory[0, start:start + 4 * TILE] = [0xA5] * (4 * TILE)
        game.gb.memory[0xFF40] = lcdc
        assert vram_tiles(game, ENEMY_TILE, 2) != healthy_enemy

        run_with_interrupts(game, "ChooseMoveToForget.Teardown")

        assert vram_tiles(game, ENEMY_TILE, 2) == healthy_enemy
        assert vram_tiles(game, PLAYER_TILE, 2) == healthy_player
