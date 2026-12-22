"""Oak's radio talk and the Pokegear swarm lookup read 16-bit wild species."""

import pytest

from harness import Game
from test_16bit_wild import read_tables


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


def test_oak_talk_picks_a_middle_grass_slot_of_a_talk_route(game):
    mem = game.gb.memory
    bank, start = game.symbol("OaksPKMNTalkRoutes")
    _, end = game.symbol("OaksPKMNTalkRoutes.End")
    routes = {(mem[bank, p], mem[bank, p + 1]) for p in range(start, end, 2)}
    _, maps = read_tables(game, "JohtoGrassWildMons", True)
    allowed = set()
    for group, number, _, slots in maps:
        if (group, number) in routes:
            for time in range(3):
                allowed |= {sp for _, sp in slots[time * 7 + 2:time * 7 + 5]}
    assert allowed
    picked = 0
    for _ in range(8):
        regs = game.call("OaksPKMNTalk4", writes={"wCurPartySpecies": b"\0"},
                         reads=[("wCurPartySpecies", 1), ("wNamedObjectIndex", 1)])
        species = regs["wCurPartySpecies"][0]
        if species:
            picked += 1
            assert species in allowed
            assert regs["wNamedObjectIndex"][0] == game.mon_id(species)
    assert picked


@pytest.mark.parametrize("label,grass", [("SwarmGrassWildMons", True), ("SwarmWaterWildMons", False)])
def test_swarm_search_returns_first_slot_species(game, label, grass):
    bank, maps = read_tables(game, label, grass)
    length = 2 + 3 + 7 * 3 * 3 if grass else 2 + 1 + 3 * 3
    offset = 2 + 3 + 1 if grass else 2 + 1 + 1
    _, table = game.symbol(label)
    for group, number, _, slots in maps:
        regs = game.call("GetActiveSwarmSpeciesAndMap.Search", HL=table, B=length >> 8,
                         C=length & 0xFF, D=bank, E=offset,
                         writes={"wSwarmMapGroup": bytes([group]), "wSwarmMapNumber": bytes([number])})
        assert regs["carry"] and game.mon_index(regs["D"]) == slots[0][1], (group, number)
        assert (regs["B"], regs["C"]) == (group, number)
    regs = game.call("GetActiveSwarmSpeciesAndMap.Search", HL=table, B=length >> 8,
                     C=length & 0xFF, D=bank, E=offset,
                     writes={"wSwarmMapGroup": b"\x7f", "wSwarmMapNumber": b"\x7f"})
    assert not regs["carry"]


@pytest.mark.parametrize("species", [1, 200, 253])
def test_pokedex_show_picks_a_caught_species(game, species):
    caught = bytearray(64)
    caught[(species - 1) // 8] |= 1 << ((species - 1) % 8)
    regs = game.call("PokedexShow_RandomCaughtMon", writes={"wPokedexCaught": bytes(caught)})
    assert game.mon_index(regs["A"]) == species
