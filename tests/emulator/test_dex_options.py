"""Pokédex option screen (Select on the main screen): layout and Move Dex."""

import pytest

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

SCREEN_WIDTH = 20
DEXSTATE_MAIN_SCR = 0
DEXSTATE_UPDATE_MAIN_SCR = 1
DEXSTATE_UPDATE_OPTION_SCR = 8
UNOWN_DEX_FLAG = 1 << 1  # STATUSFLAGS_UNOWN_DEX_F
BLANK = 0x7F  # " "


def open_options(game, unown=False):
    if unown:
        game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] | UNOWN_DEX_FLAG,)))
    game.press("start", 2, 40)
    game.press("a", 2, 120)  # Pokédex
    game.press("select", 2, 60)
    assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_OPTION_SCR


def open_move_dex(game, unown=False):
    """From the option screen: Move Dex is the last entry."""
    game.hook("OpenAllMovesDetailsScreen")
    for _ in range(4 if unown else 3):
        game.press("down", 2, 10)
    game.press("a", 2, 0)
    game.until(lambda: "OpenAllMovesDetailsScreen" in game.hits, limit=300, step=1)
    game.tick(60)


def row(game, y):
    addr = game.symbol("wTilemap")[1] + y * SCREEN_WIDTH
    return bytes(game.gb.memory[addr + 1:addr + SCREEN_WIDTH - 1])


def text(game, y):
    return row(game, y)[2:].rstrip(bytes((BLANK,)))


def blank(line):
    return all(tile == BLANK for tile in line)


def options_snapshot(town_state, unown):
    with Game() as game:
        game.load_state(town_state)
        open_options(game, unown)
        return game.save_state()


@pytest.fixture(scope="module")
def options_state(town_state):
    return options_snapshot(town_state, False)


@pytest.fixture(scope="module")
def unown_options_state(town_state):
    return options_snapshot(town_state, True)


@pytest.fixture(params=(False, True), ids=("no_unown", "unown"))
def option_case(request, options_state, unown_options_state):
    unown = request.param
    return unown, unown_options_state if unown else options_state


def test_modes_have_a_blank_row_between_them(option_case):
    unown, state = option_case
    with Game() as game:
        game.load_state(state)
        filled = (3, 5, 7, 9, 11) if unown else (3, 5, 7, 9)
        for y in filled:
            assert not blank(row(game, y)), y
        for y in range(4, 12, 2):
            assert blank(row(game, y)), y
        if not unown:
            assert blank(row(game, 10)) and blank(row(game, 11))


def test_move_dex_is_last_and_returns_to_options(option_case):
    unown, state = option_case
    with Game() as game:
        game.load_state(state)
        move_dex_row = 11 if unown else 9
        options = [text(game, y) for y in range(3, 12)]
        open_move_dex(game, unown)
        assert game.gb.memory[game.symbol("hSCX")[1]] == 0
        game.hook("Pokedex_InitOptionScreen.keep_cursor")
        game.press("b", 2, 0)  # close the move list
        game.until(lambda: "Pokedex_InitOptionScreen.keep_cursor" in game.hits,
                   limit=300, step=1)
        game.tick(60)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_OPTION_SCR
        # the cursor stays on Move Dex and the screen is redrawn as before
        assert game.read("wDexArrowCursorPosIndex")[0] == (4 if unown else 3)
        assert [text(game, y) for y in range(3, 12)] == options
        assert not blank(row(game, move_dex_row))

        # The Pokédex still works: back to the main screen, then open again.
        game.press("b", 2, 120)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_MAIN_SCR
        game.press("select", 2, 60)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_OPTION_SCR


def test_move_dex_preview_returns_to_list(options_state):
    with Game() as game:
        game.load_state(options_state)
        open_move_dex(game)
        game.hook("MoveDetailsMenu_Run.input_loop")
        game.hook("PlayMoveDexBattleAnim")
        game.press("a", 2, 0)  # view the first move
        game.until(lambda: "PlayMoveDexBattleAnim" in game.hits, limit=300, step=1)
        game.hits.discard("MoveDetailsMenu_Run.input_loop")
        game.until(lambda: "MoveDetailsMenu_Run.input_loop" in game.hits, limit=3000)
        game.press("b", 2, 120)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_OPTION_SCR
