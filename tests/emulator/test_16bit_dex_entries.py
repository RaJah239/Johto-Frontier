"""PokedexDataPointerTable read by 16-bit species index (GetDexEntryPointer)."""

from harness import Game

import pytest

NUM_POKEMON = 253


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def test_get_dex_entry_pointer(game):
    mem = game.gb.memory
    bank, table = game.symbol("PokedexDataPointerTable")
    for species in range(1, NUM_POKEMON + 1):
        a = table + 3 * (species - 1)
        want_bank, want_addr = mem[bank, a], mem[bank, a + 1] | mem[bank, a + 2] << 8
        regs = game.call("GetDexEntryPointer", B=game.mon_id(species), C=0x34, HL=0x9ABC)
        assert regs["B"] == want_bank, species
        assert regs["D"] << 8 | regs["E"] == want_addr, species
        assert (regs["C"], regs["HL"]) == (0x34, 0x9ABC)
