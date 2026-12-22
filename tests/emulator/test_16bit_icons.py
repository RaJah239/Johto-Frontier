"""Mon icon tables read by 16-bit species index: IconPointers (and the icon
bank split), MiniIconPointers, MiniMaskPointers and MonMenuIconPals."""

import pytest

from harness import Game
from test_16bit_wild import species_ids

NUM_POKEMON, EGG = 253, 0xFE
SPECIES = [*range(0, NUM_POKEMON + 1), EGG]


def position(species):
    """The entry number: EGG (-2) reads above the table (as in CSE)."""
    return -2 if species == EGG else species


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def word(mem, bank, addr):
    return mem[bank, addr] | mem[bank, addr + 1] << 8


def test_overworld_mon_icon(game):
    mem = game.gb.memory
    bank, table = game.symbol("IconPointers")
    mr_mime = species_ids()["MR__MIME"]
    icons2_bank, _ = game.symbol("MrMimeIcon")  # first icon in "Mon Icons 2"
    for species in SPECIES:
        id_ = game.mon_id(species)
        regs = game.call("_LoadOverworldMonIcon", A=id_, writes={"wCurIcon": bytes([id_])})
        assert regs["D"] << 8 | regs["E"] == word(mem, bank, table + 2 * position(species)), species
        assert (regs["B"] == icons2_bank) == (species >= mr_mime), species
        assert regs["C"] == 8


@pytest.mark.parametrize("table", ["MiniIconPointers", "MiniMaskPointers"])
def test_mini_species_entry(game, table):
    mem = game.gb.memory
    bank, addr = game.symbol(table)
    for species in SPECIES:
        regs = game.call("GetMiniSpeciesEntry", A=game.mon_id(species), D=addr >> 8, E=addr & 0xFF)
        entry = addr + 3 * position(species)
        assert regs["B"] == mem[bank, entry], species
        assert regs["D"] << 8 | regs["E"] == word(mem, bank, entry + 1), species
        assert regs["C"] == 8


def test_menu_icon_palette(game):
    mem = game.gb.memory
    bank, table = game.symbol("MonMenuIconPals")
    for species in [*range(1, NUM_POKEMON + 1), EGG]:
        regs = game.call("GetMenuMonIconPalette_PredeterminedShininess", D=0x56,
                         writes={"wCurPartySpecies": bytes([species])})
        want = mem[bank, table + position(species) - 1]
        assert regs["E"] in (want, (want >> 4 | want << 4) & 0xFF), species
        assert regs["D"] == 0x56
