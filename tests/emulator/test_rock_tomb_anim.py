"""Rock Tomb's rocks land at the foot of the target: on the enemy, at the bottom of its
front pic (row 55); on the player, at least one pixel above the textbox (row 96)."""
import pytest

from battle_lab import MOVES, base_battle
from harness import Game

OAM = 0xFE00
TEXTBOX_TOP = 96
ENEMY_PIC_BOTTOM = 55


@pytest.fixture(scope="module")
def battle_state():
    return base_battle()


def rock_rows(game, turn, frames=300):
    """Play Rock Tomb from the next DelayFrame; return (top, bottom) screen rows its sprites cover."""
    gb, rf = game.gb, game.gb.register_file
    delay = game.symbol("DelayFrame")
    bank, address = game.symbol("PlayBattleAnim")
    hrom = game.symbol("hROMBank")[1]
    entered = []

    def enter(_):
        if entered:
            return
        entered.append(1)
        game.write_raw("wFXAnimID", MOVES["ROCK_TOMB"].to_bytes(2, "little"))
        gb.memory[game.symbol("hBattleTurn")[1]] = turn
        rf.SP -= 2
        gb.memory[rf.SP] = delay[1] & 0xFF
        gb.memory[rf.SP + 1] = delay[1] >> 8
        gb.memory[0x2000] = bank
        gb.memory[hrom] = bank
        rf.PC = address

    top, bottom = 999, -1
    gb.hook_register(*delay, enter, None)
    try:
        for _ in range(frames):
            game._tick(1)
            for i in range(40):
                y, x = gb.memory[OAM + i * 4], gb.memory[OAM + i * 4 + 1]
                # sprites above the menu (the menu's own icons sit at rows 112+)
                if 0 < y < TEXTBOX_TOP + 32 and 0 < x < 168:
                    top, bottom = min(top, y - 16), max(bottom, y - 16 + 7)
    finally:
        gb.hook_deregister(*delay)
    assert entered and bottom >= 0, "Rock Tomb drew no sprites"
    return top, bottom


def test_rocks_land_at_enemy_pic_bottom(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        assert rock_rows(game, turn=0)[1] == ENEMY_PIC_BOTTOM


def test_rocks_stay_above_textbox_on_player(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        assert rock_rows(game, turn=1)[1] < TEXTBOX_TOP
