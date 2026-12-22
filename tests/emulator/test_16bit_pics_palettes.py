"""PokemonPicPointers and PokemonPalettes read by 16-bit species index
(GetFrontpicPointer, GetMonROMPalettePointer)."""

import pytest

from harness import SPECIES, Game, NUM_POKEMON

EGG = 0xFFFE  # its reserved index
PAL_ENTRY = 8  # 2 colors normal + 2 colors shiny


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.mark.parametrize("species", [*range(0, NUM_POKEMON + 1), EGG, 0xFFFF])
def test_rom_palette_pointer(game, species):
    _, table = game.symbol("PokemonPalettes")
    id_ = game.mon_id(species)
    regs = game.call("GetMonROMPalettePointer", A=id_, B=0x12, C=0x34, D=0x56, E=0x78)
    position = {EGG: -2, 0xFFFF: -1}.get(species, species)  # above the table, as in CSE
    assert regs["HL"] == table + PAL_ENTRY * position
    assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56, 0x78)


def test_frontpic_pointer(game):
    mem = game.gb.memory
    bank, table = game.symbol("PokemonPicPointers")
    unown = SPECIES["UNOWN"]
    for species in [*range(1, NUM_POKEMON + 1), EGG]:
        if species == unown:
            continue
        a = table + 6 * ((-2 if species == EGG else species) - 1)
        regs = game.call("GetFrontpicPointer", writes={"wCurPartySpecies": [species]})
        assert regs["B"] == mem[bank, a], species
        assert regs["HL"] == mem[bank, a + 1] | mem[bank, a + 2] << 8, species
