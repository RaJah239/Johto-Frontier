"""Pokédex option screen (Select on the main screen): layout."""

import pytest

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

SCREEN_WIDTH = 20
DEXSTATE_UPDATE_OPTION_SCR = 8
UNOWN_DEX_FLAG = 1 << 1  # STATUSFLAGS_UNOWN_DEX_F


def open_options(game, unown=False):
    if unown:
        game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] | UNOWN_DEX_FLAG,)))
    game.press("start", 2, 40)
    game.press("a", 2, 120)  # Pokédex
    game.press("select", 2, 60)
    assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_OPTION_SCR


def row(game, y):
    addr = game.symbol("wTilemap")[1] + y * SCREEN_WIDTH
    return bytes(game.gb.memory[addr + 1:addr + SCREEN_WIDTH - 1])


@pytest.fixture(scope="module")
def options_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_options(game)
        return game.save_state()


@pytest.fixture(scope="module")
def unown_options_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_options(game, unown=True)
        return game.save_state()


def blank(line):
    return all(tile == 0x7F for tile in line)  # " "


@pytest.mark.parametrize("unown", (False, True))
def test_modes_have_a_blank_row_between_them(options_state, unown_options_state, unown):
    with Game() as game:
        game.load_state(unown_options_state if unown else options_state)
        filled = (3, 5, 7, 9) if unown else (3, 5, 7)
        for y in filled:
            assert not blank(row(game, y)), y
        for y in (4, 6, 8):
            assert blank(row(game, y)), y
