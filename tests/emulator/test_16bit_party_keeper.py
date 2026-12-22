"""Grand Gauntlet Party Keeper list with 16-bit species (dw, end dw -1).

Parses PartyKeeperSpeciesList from ROM, draws teams with RerollPartyKeeperTeam and
runs the fallback sweep of PickPartyKeeperSpecies past species already in the party."""

import pytest

from harness import Game, NUM_POKEMON


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.fixture(scope="module")
def species(game):
    mem = game.gb.memory
    bank, a = game.symbol("PartyKeeperSpeciesList")
    out = []
    while (s := mem[bank, a] | mem[bank, a + 1] << 8) != 0xFFFF:
        assert 1 <= s <= NUM_POKEMON
        out.append(s)
        a += 2
    assert len(out) >= 6 and len(set(out)) == len(out)
    return out


def test_reroll_team(game, species):
    for _ in range(4):
        regs = game.call("RerollPartyKeeperTeam", limit=1200,
                         reads=[("wPartyCount", 1), ("wPartySpecies", 7), ("wPartyMon1Level", 1)])
        team = list(regs["wPartySpecies"][:6])
        assert regs["wPartyCount"][0] == 6 and regs["wPartySpecies"][6] == 0xFF
        assert len(set(team)) == 6 and set(team) <= set(species), team
        assert regs["wPartyMon1Level"][0] == 5


def test_sweep_skips_party_species(game, species):
    _, table = game.symbol("PartyKeeperSpeciesList")
    for taken in (0, 1, 5):
        party = species[:taken]
        regs = game.call("PickPartyKeeperSpecies.sweep", HL=table, B=len(species),
                         writes={"wPartyCount": bytes([taken]),
                                 "wPartySpecies": bytes(party + [0xFF])})
        assert game.mon_index(regs["A"]) == species[taken], taken
