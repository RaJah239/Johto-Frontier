"""Pokédex list and grid positions are 16-bit: wDexListingScrollOffset,
wDexListingEnd, wDexSearchResultCount and wDexGridIndex are words, so a list
past 255 entries scrolls, pages and moves the grid cursor correctly."""

import pytest

from harness import Game

ROWS = 7  # listing height
COLS = 5  # grid columns
GRID_BANK = 5


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


def word(n):
    return n.to_bytes(2, "little")


def listing(regs):
    return int.from_bytes(regs["wDexListingScrollOffset"], "little"), regs["wDexListingCursor"][0]


LISTING = [("wDexListingScrollOffset", 2), ("wDexListingCursor", 1)]


@pytest.mark.parametrize("end,pos,want", [
    (400, 0, (0, 0)), (400, 300, (300, 0)), (400, 393, (393, 0)), (400, 399, (393, 6)),
    (5, 3, (0, 3)), (7, 6, (0, 6)), (260, 258, (253, 5)),
])
def test_set_listing_position(game, end, pos, want):
    regs = game.call("Pokedex_SetListingPosition", HL=pos, writes={"wDexListingEnd": word(end)},
                     reads=LISTING)
    assert listing(regs) == want


def move(game, routine, scroll, cursor, end):
    regs = game.call(routine, D=ROWS, reads=LISTING,
                     writes={"wDexListingEnd": word(end), "wDexListingScrollOffset": word(scroll),
                             "wDexListingCursor": bytes([cursor])})
    return regs["carry"], listing(regs)


def test_cursor_moves_across_256(game):
    assert move(game, "Pokedex_ListingMoveCursorDown", 255, 6, 400) == (True, (256, 6))
    assert move(game, "Pokedex_ListingMoveCursorDown", 300, 2, 400) == (True, (300, 3))
    assert move(game, "Pokedex_ListingMoveCursorDown", 393, 6, 400) == (False, (393, 6))
    assert move(game, "Pokedex_ListingMoveCursorDown", 0, 2, 3) == (False, (0, 2))
    assert move(game, "Pokedex_ListingMoveCursorUp", 256, 0, 400) == (True, (255, 0))
    assert move(game, "Pokedex_ListingMoveCursorUp", 256, 3, 400) == (True, (256, 2))
    assert move(game, "Pokedex_ListingMoveCursorUp", 0, 0, 400) == (False, (0, 0))


def test_pages_across_256(game):
    assert move(game, "Pokedex_ListingMoveDownOnePage", 250, 0, 400) == (True, (257, 0))
    assert move(game, "Pokedex_ListingMoveDownOnePage", 380, 0, 400) == (True, (387, 0))
    assert move(game, "Pokedex_ListingMoveDownOnePage", 390, 0, 400) == (True, (393, 0))
    assert move(game, "Pokedex_ListingMoveUpOnePage", 260, 0, 400) == (True, (253, 0))
    assert move(game, "Pokedex_ListingMoveUpOnePage", 3, 0, 400) == (True, (0, 0))
    assert move(game, "Pokedex_ListingMoveUpOnePage", 0, 0, 400) == (False, (0, 0))


def order_with(entries):
    """wPokedexOrder (512 words) with {position: index}."""
    data = bytearray(1024)
    for pos, index in entries.items():
        data[2 * pos:2 * pos + 2] = word(index)
    return bytes(data)


def test_selected_mon_past_256(game):
    regs = game.call("Pokedex_GetSelectedMon", reads=[("wTempSpecies", 1)],
                     writes={"wPokedexOrder": order_with({302: 77}),
                             "wDexListingScrollOffset": word(300), "wDexListingCursor": bytes([2])})
    assert regs["wTempSpecies"][0] == 77


def test_init_cursor_finds_an_entry_past_256(game):
    regs = game.call("Pokedex_InitCursorPosition", limit=600, reads=LISTING,
                     writes={"wPokedexOrder": order_with({350: 77, 398: 78}),
                             "wDexListingEnd": word(400), "wPrevDexEntry": bytes([game.mon_id(77)]),
                             "wDexListingScrollOffset": word(0), "wDexListingCursor": b"\0"})
    assert listing(regs) == (350, 0)
    regs = game.call("Pokedex_InitCursorPosition", limit=600, reads=LISTING,
                     writes={"wPrevDexEntry": bytes([game.mon_id(78)]),
                             "wDexListingScrollOffset": word(0), "wDexListingCursor": b"\0"})
    assert listing(regs) == (393, 5)
    # not in the list: the list stays at its start
    regs = game.call("Pokedex_InitCursorPosition", limit=600, reads=LISTING,
                     writes={"wPrevDexEntry": bytes([game.mon_id(79)]),
                             "wDexListingScrollOffset": word(0), "wDexListingCursor": b"\0"})
    assert listing(regs) == (0, 0)


def test_search_count_is_16bit(game):
    order = order_with({i: i + 1 for i in range(300)})
    regs = game.call("Pokedex_AddSearchResult", B=0x01, C=0x2C, limit=600,
                     writes={"wPokedexOrder": order, "wDexSearchResultCount": word(300)},
                     reads=[("wDexSearchResultCount", 2)])
    assert int.from_bytes(regs["wDexSearchResultCount"], "little") == 300  # 300 is at 299
    regs = game.call("Pokedex_AddSearchResult", B=0x01, C=0x40, limit=600,
                     reads=[("wDexSearchResultCount", 2), ("wPokedexOrder", 2 * 301)])
    assert int.from_bytes(regs["wDexSearchResultCount"], "little") == 301
    assert regs["wPokedexOrder"][600:602] == word(0x140)


@pytest.mark.parametrize("n", [0, 4, 5, 254, 255, 256, 299, 300, 511, 1000])
def test_div_mod_5_word(game, n):
    regs = game.call("DexGrid_DivMod5Word", HL=n, B=0x12, D=0x34, E=0x56, wram_bank=GRID_BANK)
    assert (regs["C"], regs["A"]) == divmod(n, 5)
    assert (regs["B"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56)


def grid(game, routine, index, end, top=0, joy=0, **regs):
    out = game.call(routine, wram_bank=GRID_BANK,
                    writes={"wDexListingEnd": word(end), "wDexGridIndex": word(index),
                            "wDexGridTopRow": bytes([top]), "hJoyLast": bytes([joy])},
                    reads=[("wDexGridIndex", 2), ("wDexGridTopRow", 1)], **regs)
    return out, int.from_bytes(out["wDexGridIndex"], "little"), out["wDexGridTopRow"][0]


D_RIGHT, D_LEFT, D_UP, D_DOWN = 0x10, 0x20, 0x40, 0x80


@pytest.mark.parametrize("index,joy,end,want", [
    (299, D_RIGHT, 400, 299),  # 299 is the last column
    (300, D_RIGHT, 400, 301), (300, D_LEFT, 400, 300), (301, D_LEFT, 400, 300),
    (300, D_UP, 400, 295), (253, D_UP, 400, 248), (300, D_DOWN, 400, 305),
    (398, D_DOWN, 402, 401), (400, D_DOWN, 402, 400), (400, D_RIGHT, 402, 401),
    (401, D_RIGHT, 402, 401),
])
def test_grid_cursor_across_256(game, index, joy, end, want):
    out, got, top = grid(game, "DexGrid_HandleDPad", index, end, top=max(0, index // 5 - 1), joy=joy)
    assert got == want
    assert out["carry"] == (want != index)
    row = got // 5
    assert top <= row <= top + 2


def test_grid_scroll_and_clamp(game):
    _, index, top = grid(game, "DexGrid_ScrollToIndex", 300, 400, top=0)
    assert (index, top) == (300, 58)
    _, index, top = grid(game, "DexGrid_ScrollToIndex", 399, 400, top=0)
    assert top == 77  # rows 0-79: the last three
    out = game.call("DexGrid_ClampIndex", HL=450, wram_bank=GRID_BANK,
                    writes={"wDexListingEnd": word(400)})
    assert out["HL"] == 399
    out = game.call("DexGrid_ClampIndex", HL=300, wram_bank=GRID_BANK,
                    writes={"wDexListingEnd": word(400)})
    assert out["HL"] == 300
    out, _, _ = grid(game, "DexGrid_CursorCell", 307, 400, top=60)
    assert out["A"] == 7
    out, _, _ = grid(game, "DexGrid_NumRows", 0, 401)
    assert out["A"] == 81


def test_grid_species_past_256(game):
    order = order_with({300: 77, 307: 78})
    out = game.call("DexGrid_GetListSpecies", HL=300, wram_bank=GRID_BANK,
                    writes={"wPokedexOrder": order, "wDexListingEnd": word(400)})
    assert game.mon_index(out["A"]) == 77
    out = game.call("DexGrid_GetCellIndex", A=7, wram_bank=GRID_BANK,
                    writes={"wDexGridTopRow": bytes([60])})
    assert (out["B"] << 8 | out["C"], out["zero"]) == (78, False)  # cell 7: position 307
    out = game.call("DexGrid_GetCellIndex", A=14, wram_bank=GRID_BANK,
                    writes={"wDexGridTopRow": bytes([79])})  # position 409: past the end
    assert (out["B"] << 8 | out["C"], out["zero"]) == (0, True)
    out = game.call("DexGrid_GetListSpecies", HL=400, wram_bank=GRID_BANK)
    assert out["A"] == 0


def test_grid_sets_the_listing(game):
    _, _, _ = grid(game, "DexGrid_SetListingFromIndex", 399, 400)
    assert listing({"wDexListingScrollOffset": game.read("wDexListingScrollOffset", 2),
                    "wDexListingCursor": game.read("wDexListingCursor")}) == (393, 6)
