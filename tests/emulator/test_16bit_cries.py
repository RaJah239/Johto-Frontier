"""PokemonCries read by 16-bit species index: GetCryIndex and LoadCry."""

import pytest

from harness import Game, NUM_POKEMON

MON_CRY_LENGTH = 6


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def cry(game, species):
    mem = game.gb.memory
    bank, table = game.symbol("PokemonCries")
    a = table + MON_CRY_LENGTH * (species - 1)
    return [mem[bank, a + i] | mem[bank, a + i + 1] << 8 for i in (0, 2, 4)]


def test_get_cry_index(game):
    for species in range(1, NUM_POKEMON + 1):
        regs = game.call("GetCryIndex", A=game.mon_id(species), D=0x56, E=0x78, HL=0x9ABC)
        assert not regs["carry"], species
        assert regs["B"] << 8 | regs["C"] == species - 1
        assert (regs["D"], regs["E"], regs["HL"]) == (0x56, 0x78, 0x9ABC)


@pytest.mark.parametrize("species", [0, 0xFD, 0xFE, 0xFF])  # 0xFD: past MAX_SPECIES_ID
def test_get_cry_index_rejects(game, species):
    assert game.call("GetCryIndex", A=species)["carry"]


def test_load_cry(game):
    for species in range(1, NUM_POKEMON + 1):
        regs = game.call("LoadCry", A=game.mon_id(species), reads=[("wCryPitch", 2), ("wCryLength", 2)])
        cry_id, pitch, length = cry(game, species)
        assert not regs["carry"], species
        assert regs["D"] << 8 | regs["E"] == cry_id, species
        assert int.from_bytes(regs["wCryPitch"], "little") == pitch, species
        assert int.from_bytes(regs["wCryLength"], "little") == length, species
