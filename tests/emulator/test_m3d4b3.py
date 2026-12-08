"""M3d-4b.3 activation gates: the production build runs on runtime handles.

Layout and identity checks that must hold on the shipped ROM. Dormant-era
tests that fed static bytes to handle routines live in static_baseline.txt."""
import pytest

from harness import (Game, HAS_FIXTURES, IS_DYNAMIC, ROM, PRODUCTION,
                     rom_has_fixtures, rom_is_dynamic, species_word)
from opening import reach_town
from test_battle import call_rom_routine


def read_symbols(rom=ROM):
    out = {}
    for line in rom.with_suffix(".sym").read_text().splitlines():
        if line and not line.startswith(";"):
            addr, name = line.split()
            bank, a = addr.split(":")
            out[name] = (int(bank, 16), int(a, 16))
    return out


def test_production_rom_is_dynamic_and_fixture_free():
    assert rom_is_dynamic(PRODUCTION)
    assert not rom_has_fixtures(PRODUCTION)
    s = read_symbols(PRODUCTION)
    assert "SpeciesLiveWord" in s and "FixtureNames" not in s


def test_dex_flag_wram_layout_and_adjacent_ownership():
    s = read_symbols()
    assert s["wEndPokedexSeen"][1] - s["wPokedexSeen"][1] == 64
    assert s["wEndPokedexCaught"][1] - s["wPokedexCaught"][1] == 64
    # the caught set ends exactly where the Unown dex starts
    assert s["wUnownDex"] == s["wEndPokedexCaught"]
    assert s["wPokedexSeen"][0] == s["wPokedexCaught"][0] == 1


def test_tower_history_is_six_contiguous_words():
    s = read_symbols()
    names = ["sBTMonPrevTrainer1", "sBTMonPrevTrainer2", "sBTMonPrevTrainer3",
             "sBTMonPrevPrevTrainer1", "sBTMonPrevPrevTrainer2",
             "sBTMonPrevPrevTrainer3"]
    first = s[names[0]]
    for i, name in enumerate(names):
        assert s[name] == (first[0], first[1] + 2 * i), name


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def keeper_list(game):
    bank, addr = game.symbol("PartyKeeperSpeciesList")
    out = []
    while game.gb.memory[bank, addr] != 0xFF:
        out.append(game.gb.memory[bank, addr])
        addr += 1
    return out


def test_gauntlet_party_keeper_deals_six_distinct_valid_species(town_state):
    with Game() as game:
        game.load_state(town_state)
        pool = set(keeper_list(game))
        for _ in range(3):  # three rerolls with different RNG state
            a = game.symbol("hRandomAdd")[1]
            game.gb.memory[a] = game.gb.memory[a] + 37 & 255
            call_rom_routine(game, "RerollPartyKeeperTeam")
            count = game.read("wPartyCount")[0]
            assert count == 6
            live = game.read("wPartySpecies", 6)
            words = [species_word(game, b) for b in live]
            assert len(set(words)) == 6, words
            assert set(words) <= pool, (words, pool)
            assert game.read("wPartySpecies", 7)[6] == 0xFF
            for i, word in enumerate(words):
                # the mon structure agrees with the species list
                base = game.symbol("wPartyMon1Species")[1] + i * 48
                assert game.gb.memory[1, base] == live[i]


def test_gauntlet_give_up_feebas_is_a_resolved_handle(town_state):
    with Game() as game:
        game.load_state(town_state)
        call_rom_routine(game, "GrandGauntletGiveUpPenalty")
        assert game.read("wPartyCount") == b"\x01"
        assert species_word(game, game.read("wPartyMon1Species")[0]) == 0x51
        assert game.read("wPartySpecies")[0] == game.read("wPartyMon1Species")[0]
