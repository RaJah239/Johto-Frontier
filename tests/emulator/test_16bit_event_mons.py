"""Pokedex area lists of casino, event and gift mons with 16-bit species (dw, end dw -1).

Parses CasinoMons, EventWildMons and GiftMons from ROM and calls Dex_Check_casino,
Dex_Check_eventmons and the casino and event pages against them."""

import pytest

from harness import NUM_POKEMON, Game

PROBES = (1, 4, 25, 150, 200, NUM_POKEMON)


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def species_list(game, label, size, skip=0):
    mem = game.gb.memory
    bank, a = game.symbol(label)
    a += skip
    out = []
    while (s := mem[bank, a] | mem[bank, a + 1] << 8) != 0xFFFF:
        assert 1 <= s <= NUM_POKEMON, (label, s)
        out.append(s)
        a += size
    assert out, label
    return out


def probes(listed):
    return sorted(set(listed)) + [s for s in PROBES if s not in listed]


def test_dex_check_casino(game):
    listed = species_list(game, "CasinoMons", 4, skip=2)
    for species in probes(listed):
        regs = game.call("Dex_Check_casino", writes={"wCurSpecies": bytes([species])})
        assert regs["A"] == (0 if species in listed else 1), species


@pytest.mark.parametrize("label", ["EventWildMons", "GiftMons"])
def test_dex_check_eventmons(game, label):
    listed = species_list(game, label, 8)
    _, table = game.symbol(label)
    for species in probes(listed):
        regs = game.call("Dex_Check_eventmons", HL=table, writes={"wCurSpecies": bytes([species])})
        assert regs["A"] == (0 if species in listed else 1), (label, species)


def test_casino_page_prints_coins(game):
    """Print_casinomon reads the coins word after the 16-bit species."""
    mem = game.gb.memory
    bank, a = game.symbol("CasinoMons")
    for i, species in enumerate(species_list(game, "CasinoMons", 4, skip=2)):
        e = a + 2 + 4 * i
        coins = mem[bank, e + 2] | mem[bank, e + 3] << 8
        regs = game.call("Pokedex_DetailedArea_casino", limit=1200, reads=[("wTilemap", 20 * 18)],
                         writes={"wCurSpecies": bytes([species]), "wPokedexStatus": bytes([0])})
        row = regs["wTilemap"][20 * 11 + 2:20 * 11 + 7]
        digits = bytes(c for c in row if c != 0x7F)  # "0"-"9" are $F6-$FF
        assert int("".join(str(c - 0xF6) for c in digits)) == coins, species


@pytest.mark.parametrize("label,page", [("EventWildMons", "Pokedex_DetailedArea_eventwildmons"),
                                        ("GiftMons", "Pokedex_DetailedArea_giftmons")])
def test_event_page_prints_hint(game, label, page):
    """The page reads the flag, map and hint pointer after the 16-bit species."""
    mem = game.gb.memory
    bank, a = game.symbol(label)
    seen = set()
    for i, species in enumerate(species_list(game, label, 8)):
        if species in seen:
            continue
        seen.add(species)
        e = a + 8 * i
        hint = mem[bank, e + 6] | mem[bank, e + 7] << 8
        want = bytes(mem[bank, hint + j] for j in range(4))
        regs = game.call(page, limit=1200, reads=[("wTilemap", 20 * 18)],
                         writes={"wCurSpecies": bytes([species]), "wPokedexStatus": bytes([0])})
        assert regs["wTilemap"][20 * 11 + 2:20 * 11 + 6] == want, (label, species)
