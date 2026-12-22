"""NPC trades with 16-bit species (NPCTRADE_GIVEMON/GETMON: dw, 34-byte entries).

Parses NPCTrades from ROM and calls GetTradeAttr, GetTradeMonNames, DoNPCTrade and
the Pokedex area check Dex_Check_npctrades against it."""

import pytest

from harness import Game

NUM_NPC_TRADES = 4
ENTRY = 34
GIVEMON, GETMON = 1, 3


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.fixture(scope="module")
def trades(game):
    mem = game.gb.memory
    bank, a = game.symbol("NPCTrades")
    out = []
    for i in range(NUM_NPC_TRADES):
        e = a + ENTRY * i
        give = mem[bank, e + GIVEMON] | mem[bank, e + GIVEMON + 1] << 8
        get = mem[bank, e + GETMON] | mem[bank, e + GETMON + 1] << 8
        assert 1 <= give <= 253 and 1 <= get <= 253
        out.append((e, give, get))
    return out


def name(game, species):
    regs = game.call("GetPokemonName", writes={"wNamedObjectIndex": bytes([game.mon_id(species)])},
                     reads=[("wStringBuffer1", 11)])
    return regs["wStringBuffer1"].split(b"\x50")[0]


def test_get_trade_attr(game, trades):
    for i, (entry, _, _) in enumerate(trades):
        for field in (0, GIVEMON, GETMON, ENTRY - 1):
            regs = game.call("GetTradeAttr", E=field, writes={"wJumptableIndex": bytes([i])})
            assert regs["HL"] == entry + field, (i, field)


def test_get_trade_mon_names(game, trades):
    for i, (_, give, get) in enumerate(trades):
        regs = game.call("GetTradeMonNames", writes={"wJumptableIndex": bytes([i])},
                         reads=[("wStringBuffer2", 11), ("wMonOrItemNameBuffer", 11)])
        assert regs["wStringBuffer2"].split(b"\x50")[0] == name(game, get), i
        assert regs["wMonOrItemNameBuffer"].split(b"\x50")[0] == name(game, give), i


def test_do_npc_trade(game, trades):
    for i, (_, give, get) in enumerate(trades):
        regs = game.call("DoNPCTrade", limit=1200, reads=[
            ("wPlayerTrademonSpecies", 1), ("wOTTrademonSpecies", 1),
            ("wPartyCount", 1), ("wPartySpecies", 2), ("wPartyMon1Species", 1)],
            writes={"wJumptableIndex": bytes([i]), "wCurPartyMon": bytes([0]),
                    "wPartyCount": bytes([1]), "wPartySpecies": bytes([give, 0xFF]),
                    "wPartyMon1Species": bytes([give]), "wPartyMon1Level": bytes([20])})
        assert (regs["wPlayerTrademonSpecies"][0], regs["wOTTrademonSpecies"][0]) == (give, get), i
        assert regs["wPartyCount"][0] == 1
        assert regs["wPartySpecies"] == bytes([get, 0xFF]), i
        assert regs["wPartyMon1Species"][0] == get, i


def test_dex_trade_page(game, trades):
    """The area page prints the requested mon (16-bit GIVEMON) at hlcoord 8, 14."""
    for i, (_, give, get) in enumerate(trades):
        if any(g == get for _, _, g in trades[:i]):
            continue  # a repeat offer prints on a later page
        want = name(game, give)
        regs = game.call("Pokedex_DetailedArea_npctrades", limit=1200, reads=[
            ("wTilemap", 20 * 18), ("wCurSpecies", 1)],
            writes={"wCurSpecies": bytes([get]), "wTempSpecies": bytes([get]),
                    "wPokedexStatus": bytes([0])})
        row = regs["wTilemap"][20 * 14 + 8:20 * 14 + 8 + len(want)]
        assert row == want, i
        assert regs["wCurSpecies"][0] == get


def test_dex_check_npctrades(game, trades):
    offered = {get for _, _, get in trades}
    for species in sorted(offered) + [s for s in (1, 4, 150, 200, 253) if s not in offered]:
        regs = game.call("Dex_Check_npctrades", writes={"wCurSpecies": bytes([species])})
        assert regs["A"] == (0 if species in offered else 1), species
