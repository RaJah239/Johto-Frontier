"""The Move Dex's list of every move holds 16-bit move indexes (a word list,
SCROLLINGMENU_ITEMS_MOVE_INDEX) with a 16-bit scroll position, so the debug
ROM's PLACEHOLDER_MOVE_254-256 are in it and the list still wraps."""

from harness import Game
from test_debug_menu import DEBUG_ROM, NUM_ATTACKS, needs_debug_rom, new_debug_game, open_editor
from test_dex_options import open_move_dex, open_options

ROWS = 5  # MOVE_DEX_ROWS
LAST_SCROLL = NUM_ATTACKS + 1 - ROWS  # the cancel row at the bottom
STATUSFLAGS_POKEDEX = 1


def scroll(game):
    return int.from_bytes(game.read("wMenuScrollPosition", 2), "little")


def cursor(game):
    return game.read("wMenuCursorY")[0]


def selection(game):
    """The cursor's move index; -1 on the cancel row."""
    raw = game.read("wMenuSelection")[0]
    return -1 if raw == 0xFF else game.move_index(raw)


def press(game, button, times=1):
    for _ in range(times):
        game.press(button, 2, 12)


@needs_debug_rom
def test_move_dex_reaches_the_moves_past_255_and_wraps():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_editor(game, 0)
        game.press("a", 2, 60)  # a mon: the start menu's Pokédex needs a party
        game.press("a", 2, 60)  # the text: back to #mon & Item
        for _ in range(3):      # the Debug menu, the start menu, the overworld
            game.press("b", 2, 60)
        assert game.read("wPartyCount")[0] == 1
        game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] | STATUSFLAGS_POKEDEX,)))
        open_options(game)
        open_move_dex(game)
        assert (scroll(game), cursor(game), selection(game)) == (0, 1, 1)

        press(game, "up")  # the top wraps to the bottom: the cancel row
        assert (scroll(game), cursor(game), selection(game)) == (LAST_SCROLL, ROWS, -1)
        for index in (NUM_ATTACKS, NUM_ATTACKS - 1, NUM_ATTACKS - 2):
            press(game, "up")
            assert selection(game) == index
        press(game, "up")  # the top row
        assert (scroll(game), cursor(game), selection(game)) == (LAST_SCROLL, 1, NUM_ATTACKS - 3)
        press(game, "up")  # scrolls up one position
        assert (scroll(game), cursor(game), selection(game)) == (LAST_SCROLL - 1, 1, NUM_ATTACKS - 4)
        press(game, "down", 4)  # the bottom row
        assert (scroll(game), cursor(game), selection(game)) == (LAST_SCROLL - 1, ROWS, NUM_ATTACKS)
        press(game, "down")  # scrolls down to the cancel row
        assert (scroll(game), cursor(game), selection(game)) == (LAST_SCROLL, ROWS, -1)
        press(game, "down")  # and wraps to the top
        assert (scroll(game), cursor(game), selection(game)) == (0, 1, 1)

        # Left and Right page by five positions, wrapping by the number of positions
        press(game, "left")
        assert scroll(game) == LAST_SCROLL + 1 - ROWS
        press(game, "right")  # past the last position: wraps
        assert scroll(game) == 0
        press(game, "right")
        assert scroll(game) == ROWS
