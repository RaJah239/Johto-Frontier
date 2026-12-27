"""Pokédex evolution (EVO) page."""

import pytest

from harness import SPECIES, Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_dex_options import STARTMENUITEM_POKEDEX, select_start_menu_item

DEXSTATE_UPDATE_DEX_ENTRY_SCR = 3  # Pokedex_UpdateDexEntryScreen
EVO_TAB = 4  # DexEntryScreen_ArrowCursorData: INFO STAT MOVES AREA EVO PICS


def fill_dex(game):
    for name in ("wPokedexSeen", "wPokedexCaught"):
        start = game.symbol(name)[1]
        end = game.symbol("wEndPokedex" + name[8:])[1]
        game.write_raw(name, bytes([0xFF]) * (end - start))


def dex_order(game):
    bank, address = game.symbol("wPokedexOrder")
    length = int.from_bytes(game.read_raw("wDexListingEnd", 2), "little")
    raw = game.gb.memory[bank, address:address + 2 * length]
    return [raw[i] | raw[i + 1] << 8 for i in range(0, len(raw), 2)]


def open_evo_page(game, name):
    """The EVO page of species name, from the Start Menu."""
    fill_dex(game)
    game.press("start", 2, 40)
    select_start_menu_item(game, STARTMENUITEM_POKEDEX)
    game.press("a", 2, 120)
    position = dex_order(game).index(SPECIES[name])
    game.write_raw("wDexListingScrollOffset", position.to_bytes(2, "little"))
    game.write_raw("wDexListingCursor", b"\0")
    game.press("a", 2, 90)  # its entry
    assert game.read_species("wTempSpecies") == SPECIES[name]
    for _ in range(EVO_TAB):
        game.press("right", 2, 8)
    assert game.read("wDexArrowCursorPosIndex")[0] == EVO_TAB
    game.hook("Evos_Page.evopage_loop")
    game.press("a", 2, 0)
    game.until(lambda: "Evos_Page.evopage_loop" in game.hits, limit=300, step=1)
    game.tick(30)


@pytest.fixture(scope="module")
def evo_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_evo_page(game, "CHIKORITA")
        return game.save_state()


def test_holding_down_keeps_the_music_going(evo_state):
    # Regression: each new mon's page was drawn with the LCD off (no VBlank,
    # so no music updates) for a few frames: the music slowed down.
    with Game() as game:
        game.load_state(evo_state)
        updates = []
        game.gb.hook_register(*game.symbol("_UpdateSound"), updates.append, None)
        lcd_off = 0
        frames = 240
        game.gb.button_press("down")
        for _ in range(frames):
            game.tick(1)
            lcd_off += not game.gb.memory[0xFF40] & 0x80
        game.gb.button_release("down")
        count = len(updates)
        game.tick(30)
        assert game.read_species("wTempSpecies") != SPECIES["CHIKORITA"]
        assert lcd_off > 20  # it did switch mons, with the LCD off
        # about one update a frame: none missed, none doubled
        assert frames - 4 <= count <= frames + 2, count


def test_music_resumes_its_rate_after_the_page(evo_state):
    # The timer plays the music only while the LCD is off: once back on the
    # entry screen, VBlank alone does (one update a frame, not two).
    with Game() as game:
        game.load_state(evo_state)
        game.press("down", 2, 30)
        game.press("b", 2, 90)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_DEX_ENTRY_SCR
        assert game.gb.memory[0xFF06] == 0  # rTMA, as Init sets it
        updates = []
        game.gb.hook_register(*game.symbol("_UpdateSound"), updates.append, None)
        game.tick(120)
        assert 119 <= len(updates) <= 121, len(updates)


def test_new_mon_page_matches_a_fresh_one(evo_state):
    # Switching mon on the page draws the same page as opening it for that mon.
    with Game() as game:
        game.load_state(evo_state)
        game.press("down", 2, 60)
        species = game.read_species("wTempSpecies")
        switched = (game.read_raw("wTilemap", 360), game.read_raw("wAttrmap", 360))
        game.press("b", 2, 90)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_DEX_ENTRY_SCR
        assert game.read_species("wTempSpecies") == species
        game.hook("Evos_Page.evopage_loop")
        game.hits.discard("Evos_Page.evopage_loop")
        game.press("a", 2, 0)  # the cursor is still on EVO
        game.until(lambda: "Evos_Page.evopage_loop" in game.hits, limit=300, step=1)
        game.tick(30)
        assert (game.read_raw("wTilemap", 360), game.read_raw("wAttrmap", 360)) == switched
