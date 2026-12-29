"""Pokédex cries: selecting a mon, and changing mon with up/down on the entry
screen and the EVO and PICS pages, are silent; opening PICS and START there
cry."""

import pytest

from harness import SPECIES, Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_dex_evo_page import DEXSTATE_UPDATE_DEX_ENTRY_SCR, dex_order, fill_dex
from test_dex_options import STARTMENUITEM_POKEDEX, select_start_menu_item

EVO_TAB = 4
PICS_TAB = 5


def cried(game, action):
    game.hits.discard("PlayCry")
    action()
    return "PlayCry" in game.hits


@pytest.fixture(scope="module")
def grid_state(town_state):
    """The grid, the cursor on CHIKORITA."""
    with Game() as game:
        game.load_state(town_state)
        fill_dex(game)
        game.press("start", 2, 40)
        select_start_menu_item(game, STARTMENUITEM_POKEDEX)
        game.press("a", 2, 120)
        position = dex_order(game).index(SPECIES["CHIKORITA"])
        game.write_raw("wDexListingScrollOffset", position.to_bytes(2, "little"))
        game.write_raw("wDexListingCursor", b"\0")
        return game.save_state()


def open_entry(game, state):
    game.load_state(state)
    game.hook("PlayCry")
    assert not cried(game, lambda: game.press("a", 2, 90))  # its entry: silent
    assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_DEX_ENTRY_SCR
    assert game.read_species("wTempSpecies") == SPECIES["CHIKORITA"]


def open_tab(game, tab, loop):
    for _ in range(tab):
        game.press("right", 2, 8)
    assert game.read("wDexArrowCursorPosIndex")[0] == tab
    game.hook(loop)
    game.hits.discard(loop)
    game.press("a", 2, 0)
    game.until(lambda: loop in game.hits, limit=300, step=1)
    game.tick(120)  # (the PICS frontpic animation)


def test_selecting_a_mon_is_silent(grid_state):
    with Game() as game:
        open_entry(game, grid_state)


def test_entry_screen_up_down_is_silent(grid_state):
    with Game() as game:
        open_entry(game, grid_state)
        assert not cried(game, lambda: game.press("down", 2, 90))
        assert game.read_species("wTempSpecies") != SPECIES["CHIKORITA"]
        assert not cried(game, lambda: game.press("up", 2, 90))
        assert game.read_species("wTempSpecies") == SPECIES["CHIKORITA"]


def test_evo_page_up_down_is_silent(grid_state):
    with Game() as game:
        open_entry(game, grid_state)
        assert not cried(game, lambda: open_tab(game, EVO_TAB, "Evos_Page.evopage_loop"))
        assert not cried(game, lambda: game.press("down", 2, 90))
        assert game.read_species("wTempSpecies") != SPECIES["CHIKORITA"]
        # back to the entry screen for the new mon: still silent
        assert not cried(game, lambda: game.press("b", 2, 90))
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_DEX_ENTRY_SCR


def test_pics_page_cries_on_open_and_start_only(grid_state):
    with Game() as game:
        open_entry(game, grid_state)
        assert cried(game, lambda: open_tab(game, PICS_TAB, "Pics_Page.spritepage_loop"))
        assert not cried(game, lambda: (game.press("down", 2, 180)))
        assert game.read_species("wTempSpecies") != SPECIES["CHIKORITA"]
        assert cried(game, lambda: game.press("start", 2, 30))
        assert not cried(game, lambda: game.press("b", 2, 90))
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_DEX_ENTRY_SCR
        # reopening the page for the new mon cries again (the cursor stays on PICS)
        assert game.read("wDexArrowCursorPosIndex")[0] == PICS_TAB
        assert cried(game, lambda: game.press("a", 2, 150))
