"""Pokedex orders with 16-bit species (NewPokedexOrder, AlphabeticalPokedexOrder: dw).

Runs Pokedex_OrderMonsByMode in every mode and checks wPokedexOrder against the
tables parsed from ROM."""

import pytest

from harness import Game

NUM_POKEMON = 253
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


def order(game, mode, seen):
    regs = game.call("Pokedex_OrderMonsByMode", limit=600,
                     writes={"wCurDexMode": bytes([mode]), "wPokedexSeen": seen},
                     reads=[("wPokedexOrder", NUM_POKEMON), ("wDexListingEnd", 1)])
    return list(regs["wPokedexOrder"]), regs["wDexListingEnd"][0]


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
