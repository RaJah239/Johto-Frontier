"""Pokedex orders with 16-bit species (NewPokedexOrder, AlphabeticalPokedexOrder: dw).

Runs Pokedex_OrderMonsByMode in every mode and checks wPokedexOrder (16-bit
species indexes in WRAM bank 3) against the tables parsed from ROM."""

import pytest

from harness import Game

NUM_POKEMON = 253
MAX_DEX_ORDER_LENGTH = 0x200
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
                     reads=[("wDexListingEnd", 1)])
    entries = dex_order(game)
    assert not any(entries[NUM_POKEMON:])
    return entries[:NUM_POKEMON], regs["wDexListingEnd"][0]


@pytest.mark.parametrize("mode,label", [(NEW, "NewPokedexOrder"), (ABC, "AlphabeticalPokedexOrder")])
def test_orders_match_tables(game, mode, label):
    want = table(game, label)
    assert sorted(want) == list(range(1, NUM_POKEMON + 1))
    assert order(game, mode, bytes([0xFF] * 32)) == (want, NUM_POKEMON)


def test_old_order_and_seen_filter(game):
    assert order(game, OLD, bytes([0xFF] * 32)) == (list(range(1, NUM_POKEMON + 1)), NUM_POKEMON)
    alpha = table(game, "AlphabeticalPokedexOrder")
    seen = bytearray(32)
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
    order(game, OLD, bytes([0xFF] * 32))
    regs = game.call("Pokedex_GetSelectedMon", reads=[("wTempSpecies", 1)],
                     writes={"wDexListingCursor": bytes([3]), "wDexListingScrollOffset": bytes([200])})
    assert regs["wTempSpecies"][0] == 204
    game.call("Pokedex_AddSearchResult", A=150, writes={"wDexSearchResultCount": bytes([0])})
    regs = game.call("Pokedex_AddSearchResult", A=150, reads=[("wDexSearchResultCount", 1)])
    assert regs["wDexSearchResultCount"][0] == 1
    assert dex_order(game)[0] == 150