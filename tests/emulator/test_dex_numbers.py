"""Dex numbers printed from a species byte show its 16-bit index, not its 8-bit ID.
The trade screen is tested here; the dex entry page and party stats screen use
the same conversion but their routines wait for frames, so game.call can't run them."""

import pytest

from harness import Game, NUM_POKEMON

DIGIT_0 = 0xF6
SPECIES = [1, 99, 100, 199, 255, 256, NUM_POKEMON]


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def digits(number):
    return bytes(DIGIT_0 + int(d) for d in f"{number:03}")


@pytest.mark.parametrize("species", SPECIES)
def test_trade_screen_prints_index(game, species):
    regs = game.call("TrademonStats_PrintSpeciesNumber",
                     D=game.symbol("wPlayerTrademonSpecies")[1] >> 8,
                     E=game.symbol("wPlayerTrademonSpecies")[1] & 0xFF,
                     writes={"wTilemap": bytes(20)},
                     raw_writes={"wPlayerTrademonSpecies": bytes([game.mon_id(species)])},
                     reads=[("wTilemap", 20)])
    assert regs["wTilemap"][10:13] == digits(species), species
