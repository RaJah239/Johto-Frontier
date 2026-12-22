"""Pokedex orders with 16-bit species (NewPokedexOrder, AlphabeticalPokedexOrder: dw).

Runs Pokedex_OrderMonsByMode in every mode and checks wPokedexOrder (16-bit
species indexes in WRAM bank 3) against the tables parsed from ROM."""

import pytest

from harness import Game, NUM_POKEMON

MAX_DEX_ORDER_LENGTH = 0x200
SEEN = (NUM_POKEMON + 7) // 8  # wPokedexSeen bytes
NEW, OLD, ABC = 0, 1, 2


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def table(game, label):
    mem = game.gb.memory
    bank, a = game.symbol(label)
    return [mem[bank, a + 2 * i] | mem[bank, a + 2 * i + 1] << 8 for i in range(NUM_POKEMON)]


def dex_order(game):
    """All of wPokedexOrder, as 16-bit indexes."""
    mem = game.gb.memory
    bank, a = game.symbol("wPokedexOrder")
    return [mem[bank, a + 2 * i] | mem[bank, a + 2 * i + 1] << 8
            for i in range(MAX_DEX_ORDER_LENGTH)]


def order(game, mode, seen):
    regs = game.call("Pokedex_OrderMonsByMode", limit=600,
                     writes={"wCurDexMode": bytes([mode]), "wPokedexSeen": seen},
                     reads=[("wDexListingEnd", 2)])
    entries = dex_order(game)
    assert not any(entries[NUM_POKEMON:])
    return entries[:NUM_POKEMON], int.from_bytes(regs["wDexListingEnd"], "little")


@pytest.mark.parametrize("mode,label", [(NEW, "NewPokedexOrder"), (ABC, "AlphabeticalPokedexOrder")])
def test_orders_match_tables(game, mode, label):
    want = table(game, label)
    assert sorted(want) == list(range(1, NUM_POKEMON + 1))
    assert order(game, mode, bytes([0xFF] * SEEN)) == (want, NUM_POKEMON)


def test_old_order_and_seen_filter(game):
    assert order(game, OLD, bytes([0xFF] * SEEN)) == (list(range(1, NUM_POKEMON + 1)), NUM_POKEMON)
    alpha = table(game, "AlphabeticalPokedexOrder")
    seen = bytearray(SEEN)
    picked = alpha[::9]
    for species in picked:
        seen[(species - 1) // 8] |= 1 << ((species - 1) % 8)
    got, end = order(game, ABC, bytes(seen))
    assert end == len(picked) and got[:end] == picked
    new = table(game, "NewPokedexOrder")
    _, end = order(game, NEW, bytes(seen))
    assert end == max(new.index(s) for s in picked) + 1


def test_order_lives_in_bank_3(game):
    assert game.symbol("wPokedexOrder")[0] == 3


def test_selected_mon_and_search_result(game):
    """Pokedex_GetSelectedMon reads an entry; Pokedex_AddSearchResult appends one once."""
    order(game, OLD, bytes([0xFF] * SEEN))
    regs = game.call("Pokedex_GetSelectedMon", reads=[("wTempSpecies", 1)],
                     writes={"wDexListingCursor": bytes([3]), "wDexListingScrollOffset": bytes([200, 0])})
    assert regs["wTempSpecies"][0] == 204
    game.call("Pokedex_AddSearchResult", B=0, C=150, writes={"wDexSearchResultCount": bytes(2)})
    regs = game.call("Pokedex_AddSearchResult", B=0, C=150, reads=[("wDexSearchResultCount", 2)])
    assert int.from_bytes(regs["wDexSearchResultCount"], "little") == 1
    # an index past 255 is told apart from one sharing its low byte
    regs = game.call("Pokedex_AddSearchResult", B=1, C=150, reads=[("wDexSearchResultCount", 2)])
    assert int.from_bytes(regs["wDexSearchResultCount"], "little") == 2
    assert dex_order(game)[:2] == [150, 0x196]


def base_types(game):
    """species index -> (type 1, type 2), read from BaseData."""
    mem = game.gb.memory
    bank, base = game.symbol("BaseData")
    size = game.symbol("wCurBaseDataEnd")[1] - game.symbol("wCurBaseData")[1]
    at = game.symbol("wBaseType1")[1] - game.symbol("wCurBaseData")[1]
    return {i: (mem[bank, base + (i - 1) * size + at], mem[bank, base + (i - 1) * size + at + 1])
            for i in range(1, NUM_POKEMON + 1)}


def test_type_check_reads_base_data_by_index(game):
    types = base_types(game)
    for species in (1, 25, 150, NUM_POKEMON):
        regs = game.call("Pokedex_IndexHasSearchType", B=species >> 8, C=species & 0xFF, D=0x12, E=0x34, HL=0x5678,
                         writes={"wDexConvertedMonType": bytes([types[species][1]])})
        assert regs["zero"], species
        assert (regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == (species >> 8, species & 0xFF, 0x12, 0x34, 0x5678)
        other = next(t for t in range(32) if t not in types[species])
        regs = game.call("Pokedex_IndexHasSearchType", B=species >> 8, C=species & 0xFF,
                         writes={"wDexConvertedMonType": bytes([other])})
        assert not regs["zero"], species


def test_type_search_keeps_seen_mons_of_the_type(game):
    types = base_types(game)
    seen = bytearray(SEEN)
    for species in range(1, NUM_POKEMON + 1, 2):
        seen[(species - 1) // 8] |= 1 << ((species - 1) % 8)
    order(game, OLD, bytes(seen))
    mem = game.gb.memory
    bank, table = game.symbol("PokedexTypeSearchConversionTable")
    search = 1  # the search menu's first type
    wanted = mem[bank, table + search - 1]
    regs = game.call("Pokedex_SearchForMons.Search", A=search, limit=600,
                     writes={"wPokedexSeen": bytes(seen)}, reads=[("wDexSearchResultCount", 2)])
    want = [s for s in range(1, NUM_POKEMON + 1, 2) if wanted in types[s]]
    assert want
    assert int.from_bytes(regs["wDexSearchResultCount"], "little") == len(want)
    assert dex_order(game)[:NUM_POKEMON] == want + [0] * (NUM_POKEMON - len(want))

@pytest.mark.parametrize("species", [1, 25, 200, NUM_POKEMON])
def test_listing_entry_prints_number_and_name_by_index(game, species):
    seen = bytearray(SEEN)
    seen[(species - 1) // 8] |= 1 << ((species - 1) % 8)
    caught = bytes(seen)
    tilemap = game.symbol("wTilemap")[1]
    row = tilemap + 20 * 3
    name = game.call("GetPokemonName", writes={"wNamedObjectIndex": bytes([game.mon_id(species)])},
                     reads=[("wStringBuffer1", 11)])["wStringBuffer1"]
    name = name[:name.index(0x50)]
    regs = game.call("Pokedex_PrintListing.PrintEntry", B=species >> 8, C=species & 0xFF, HL=row + 3,
                     writes={"wCurDexMode": bytes([OLD]), "wPokedexSeen": bytes(seen),
                             "wPokedexCaught": caught, "wTilemap": bytes(20 * 18)},
                     reads=[("wTilemap", 20 * 18)])
    screen = regs["wTilemap"]
    digits = game.call("DexGrid_NumberString16", B=0, C=0, wram_bank=game.symbol("wDexGridNumBuf")[0],
                       reads=[("wDexGridNumBuf", 1)])["wDexGridNumBuf"][0]
    number = bytes(digits + int(d) for d in f"{species:03}")
    assert screen[20 * 2 + 3:20 * 2 + 6] == number
    assert screen[20 * 3 + 4:20 * 3 + 4 + len(name)] == name  # after the caught symbol
