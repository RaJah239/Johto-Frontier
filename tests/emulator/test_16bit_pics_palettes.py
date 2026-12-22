"""PokemonPicPointers and PokemonPalettes read by 16-bit species index
(GetFrontpicPointer, GetMonROMPalettePointer)."""

import pytest

from harness import Game
from test_16bit_wild import species_ids

NUM_POKEMON, EGG = 253, 0xFE
PAL_ENTRY = 8  # 2 colors normal + 2 colors shiny


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.mark.parametrize("species", [*range(0, NUM_POKEMON + 1), EGG, 0xFF])
def test_rom_palette_pointer(game, species):
    _, table = game.symbol("PokemonPalettes")
    id_ = species if species in (0, EGG, 0xFF) else game.mon_id(species)
    regs = game.call("GetMonROMPalettePointer", A=id_, B=0x12, C=0x34, D=0x56, E=0x78)
    position = {EGG: -2, 0xFF: -1}.get(species, species)  # above the table, as in CSE
    assert regs["HL"] == table + PAL_ENTRY * position
    assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56, 0x78)


def test_frontpic_pointer(game):
    mem = game.gb.memory
    bank, table = game.symbol("PokemonPicPointers")
    unown = species_ids()["UNOWN"]
    for species in [*range(1, NUM_POKEMON + 1), EGG]:
        if species == unown:
            continue
        a = table + 6 * ((-2 if species == EGG else species) - 1)
        regs = game.call("GetFrontpicPointer", writes={"wCurPartySpecies": bytes([species])})
        assert regs["B"] == mem[bank, a], species
        assert regs["HL"] == mem[bank, a + 1] | mem[bank, a + 2] << 8, species
