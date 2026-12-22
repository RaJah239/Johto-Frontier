"""EvosAttacksPointers and EggMovePointers read by 16-bit species index
(GetEvosAttacksPointer, GetEggMovesPointer) and GetPreEvolution's search."""

import pytest

from harness import Game

NUM_POKEMON = 253
EVOLVE_STAT = 5


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def pointer_table(game, label):
    mem = game.gb.memory
    bank, table = game.symbol(label)
    return bank, [mem[bank, table + 2 * i] | mem[bank, table + 2 * i + 1] << 8
                  for i in range(NUM_POKEMON)]


@pytest.mark.parametrize("routine,table", [("GetEvosAttacksPointer", "EvosAttacksPointers"),
                                           ("GetEggMovesPointer", "EggMovePointers")])
def test_pointer_helpers(game, routine, table):
    _, want = pointer_table(game, table)
    for species in range(1, NUM_POKEMON + 1):
        regs = game.call(routine, A=game.mon_id(species), B=0x12, C=0x34, D=0x56, E=0x78)
        assert regs["HL"] == want[species - 1], (routine, species)
        assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56, 0x78)


def evolutions(game):
    """species -> list of species it evolves into, parsed from the ROM."""
    mem = game.gb.memory
    bank, pointers = pointer_table(game, "EvosAttacksPointers")
    evos = {}
    for species, addr in enumerate(pointers, 1):
        targets = []
        while (method := mem[bank, addr]) != 0:
            addr += 2 if method == EVOLVE_STAT else 1
            addr += 1
            targets.append(mem[bank, addr] | mem[bank, addr + 1] << 8)
            addr += 2
        evos[species] = targets
    return evos


def test_get_pre_evolution(game):
    evos = evolutions(game)
    assert any(evos.values())
    for species in range(1, NUM_POKEMON + 1):
        pre = next((s for s in range(1, NUM_POKEMON + 1) if species in evos[s]), None)
        regs = game.call("GetPreEvolution", writes={"wCurPartySpecies": bytes([species])},
                         reads=[("wCurPartySpecies", 1)])
        if pre is None:
            assert not regs["carry"], species
            assert regs["wCurPartySpecies"][0] == species
        else:
            assert regs["carry"], species
            assert regs["wCurPartySpecies"][0] == pre, species
