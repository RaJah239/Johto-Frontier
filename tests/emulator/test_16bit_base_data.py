"""16-bit table indexing (GetIndexedTableEntry and its species/move wrappers) and the
base stats readers that use it (GetBaseData)."""

import pytest

from harness import Game, NUM_POKEMON

from test_16bit_move_checks import NUM_ATTACKS  # the release ROM's moves


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.mark.parametrize("index,size", [(1, 32), (2, 7), (253, 32), (256, 1), (257, 3),
                                        (300, 32), (1000, 9), (2047, 2)])
def test_indexed_table_entry(game, index, size):
    regs = game.call("GetIndexedTableEntry", HL=index, D=0x40, E=0x10, B=size >> 8, C=size & 0xFF)
    assert regs["HL"] == (0x4010 + size * (index - 1)) & 0xFFFF
    assert (regs["B"] << 8 | regs["C"], regs["D"], regs["E"]) == (size, 0x40, 0x10)


@pytest.mark.parametrize("index,entry", [(0xFFFE, -3), (0xFFFF, -2), (0, -1)])
def test_reserved_indexes_read_above_the_table(game, index, entry):
    """As in CSE, EGG (-2), -1 and 0 give the entries just above the table."""
    regs = game.call("GetIndexedTableEntry", HL=index, D=0x40, E=0, B=0, C=10)
    assert regs["HL"] == 0x4000 + 10 * entry


def test_species_and_move_wrappers(game):
    for label, n in (("GetSpeciesTableEntry", NUM_POKEMON), ("GetMoveTableEntry", NUM_ATTACKS)):
        for i in (1, 100, n):
            id_ = game.mon_id(i) if label == "GetSpeciesTableEntry" else game.move_id(i)
            regs = game.call(label, A=id_, D=0x50, E=0, B=0, C=6)
            assert regs["HL"] == 0x5000 + 6 * (i - 1), (label, i)


def test_get_base_data(game):
    mem = game.gb.memory
    bank, table = game.symbol("BaseData")
    size = game.symbol("wCurBaseDataEnd")[1] - game.symbol("wCurBaseData")[1]
    for species in range(1, NUM_POKEMON + 1):
        regs = game.call("GetBaseData", writes={"wCurSpecies": [species]},
                         reads=[("wCurBaseData", size)])
        want = bytes(mem[bank, table + size * (species - 1) + i] for i in range(size))
        # GetBaseData replaces the first byte (dex number) with the species
        assert regs["wCurBaseData"][1:] == want[1:], species
        assert regs["wCurBaseData"][0] == game.mon_id(species)
