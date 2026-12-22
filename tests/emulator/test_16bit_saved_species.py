"""Saved species fields hold 16-bit indexes, never 8-bit IDs: the Dex Tracker's
chain, Dex Lock's last KO and the wild pokepic's species (StoreSpeciesIndex,
CompareSpeciesIndex). The grid's cells keep indexes too, so drawing them
allocates no IDs."""

import pytest

from harness import SPECIES, Game

MAGIKARP = SPECIES["MAGIKARP"]
PIKACHU = SPECIES["PIKACHU"]
GRID_BANK = 5
SEEN, CAUGHT = 1, 2  # DEXGRID_SEEN_F, DEXGRID_CAUGHT_F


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


def test_store_species_index(game):
    regs = game.call("StoreSpeciesIndex", A=game.mon_id(MAGIKARP), HL=game.symbol("wLastKOWildSpecies")[1],
                     B=0x12, C=0x34, D=0x56, E=0x78, writes={"wLastKOWildSpecies": b"\xff\xff"},
                     reads=[("wLastKOWildSpecies", 2)])
    assert regs["wLastKOWildSpecies"] == word(MAGIKARP)
    assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56, 0x78)
    assert regs["HL"] == game.symbol("wLastKOWildSpecies")[1]


@pytest.mark.parametrize("stored,same", [
    (MAGIKARP, True), (0x100 | MAGIKARP, False), (MAGIKARP + 1, False), (0, False),
])
def test_compare_species_index(game, stored, same):
    hl = game.symbol("wPokepicWildSpecies")[1]
    regs = game.call("CompareSpeciesIndex", A=game.mon_id(MAGIKARP), HL=hl, B=0x12, C=0x34, D=0x56, E=0x78,
                     writes={"wPokepicWildSpecies": word(stored)})
    assert regs["zero"] == same
    assert (regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == (0x12, 0x34, 0x56, 0x78, hl)


def test_pokepic_preroll_stores_the_index(game):
    regs = game.call("PrerollWildPokepic", reads=[("wPokepicWildSpecies", 2)],
                     writes={"wScriptVar": bytes((game.mon_id(MAGIKARP),)), "wBattleType": b"\x00"})
    assert regs["wPokepicWildSpecies"] == word(MAGIKARP)


def flag_bytes(*indexes):
    data = bytearray(64)
    for index in indexes:
        data[(index - 1) // 8] |= 1 << ((index - 1) % 8)
    return bytes(data)


def test_grid_cells_cache_indexes(game):
    # cells 0-2 at list positions 300-302 hold indexes above 255; no ID is needed
    order = bytearray(1024)
    for pos, index in ((300, 0x12C), (301, 0x1F0), (302, PIKACHU)):
        order[2 * pos:2 * pos + 2] = word(index)
    regs = game.call("DexGrid_BuildCellCache", wram_bank=GRID_BANK, limit=600,
                     writes={"wPokedexOrder": bytes(order), "wDexListingEnd": word(302),
                             "wDexGridTopRow": bytes([60]),
                             "wPokedexSeen": flag_bytes(0x12C, 0x1F0),
                             "wPokedexCaught": flag_bytes(0x1F0)},
                     reads=[("wDexGridCellMon", 30), ("wDexGridCellFlags", 15)])
    mons = regs["wDexGridCellMon"]
    assert [int.from_bytes(mons[2 * i:2 * i + 2], "little") for i in range(4)] == \
        [0x12C, 0x1F0, 0, 0]  # 302 is past the end
    flags = regs["wDexGridCellFlags"]
    assert list(flags[:4]) == [SEEN, SEEN | CAUGHT, 0, 0]
    info = game.call("DexGrid_CellInfo", A=1, B=0x12, HL=0x3456, wram_bank=GRID_BANK)
    assert (info["D"] << 8 | info["E"], info["C"], info["zero"]) == (0x1F0, flags[1], False)
    assert (info["B"], info["HL"]) == (0x12, 0x3456)
    info = game.call("DexGrid_CellInfo", A=3, wram_bank=GRID_BANK)
    assert info["zero"]


def test_palette_by_index_matches_by_id(game):
    by_id = game.call("GetMonROMPalettePointer", A=game.mon_id(PIKACHU))
    by_index = game.call("GetMonPalettePointerByIndex", HL=PIKACHU, D=0x12, E=0x34)
    assert by_index["HL"] == by_id["HL"]
    assert (by_index["D"], by_index["E"]) == (0x12, 0x34)
