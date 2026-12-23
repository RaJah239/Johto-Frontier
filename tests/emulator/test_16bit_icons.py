"""Mon icon tables read by 16-bit species index: IconPointers (and the icon
bank split), MiniIconPointers, MiniMaskPointers and MonMenuIconPals."""

import re

import pytest

from harness import ROOT, Game, NUM_POKEMON

EGG = 0xFFFE  # its reserved index
ALL = [*range(0, NUM_POKEMON + 1), EGG]


def icon_labels():
    """{index: icon label} from IconPointers (0 = NullIcon), EGG's EggIcon."""
    text = (ROOT / "data/pokemon/icon_pointers.asm").read_text(encoding="utf-8")
    table = text.split("table_width 2, IconPointers", 1)[1]
    labels = re.findall(r"^\s*dw (\w+)", table, re.M)
    return {**dict(enumerate(labels)), EGG: "EggIcon"}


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
    # GetIconBank must give the bank each icon was placed in ("Mon Icons 1"-"3")
    labels = icon_labels()
    assert len({game.symbol(label)[0] for label in labels.values()}) == 3
    for species in ALL:
        id_ = game.mon_id(species)
        regs = game.call("_LoadOverworldMonIcon", A=id_, writes={"wCurIcon": bytes([id_])})
        assert regs["D"] << 8 | regs["E"] == word(mem, bank, table + 2 * position(species)), species
        assert regs["B"] == game.symbol(labels[species])[0], species
        assert regs["C"] == 8


@pytest.mark.parametrize("table", ["MiniIconPointers", "MiniMaskPointers"])
def test_mini_species_entry(game, table):
    mem = game.gb.memory
    bank, addr = game.symbol(table)
    for species in ALL:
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
                         writes={"wCurPartySpecies": [species]})
        want = mem[bank, table + position(species) - 1]
        assert regs["E"] in (want, (want >> 4 | want << 4) & 0xFF), species
        assert regs["D"] == 0x56
