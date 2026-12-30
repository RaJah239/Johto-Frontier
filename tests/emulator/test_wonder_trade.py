"""Wonder Trade (Pokecenter 2F): trade a party mon for a random non-legendary
species whose WonderTradeLevels range holds its level, from a random OT, in a
random ball, shiny at 1/256 (1/128 with the Shiny Charm). Eggs and mail
holders are refused; No changes nothing."""

import re
import subprocess
import sys

import pytest

from battle_setup import queue_warp
from harness import SPECIES, Game, ROOT
from opening import reach_town
from test_shiny import feed_battle_random, give_shiny_charm

CABLE_CLUB, POKECENTER_2F = 13, 1
SHINY_MASK = 0x80
UNOWN_FORM_MASK = 0x1F
CAUGHT_BALL_MASK = 0x1F
LANDMARK_GIFT = 0x7E
NAME_LENGTH = 11
PLAYER_NAME_LENGTH = 8
EGG = 0xFE
LEGENDS = ("ARTICUNO", "LUGIA", "HO_OH", "SUICUNE", "RAYQUAZA", "REGIGIGAS",
           "DARKRAI", "VOLCANION", "MELMETAL", "CELEBI", "MEW", "MEWTWO")
# CAUGHT_* numbers a Wonder Trade can use, each as likely: Poke, Great, Ultra,
# Level, Lure, Moon, Friend, Fast, Heavy, Love, Premier (never Master, Park,
# Shiny, Gauntlet or Safari)
BALLS = {1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 14}


def level_table():
    """species name -> (min, max), from the generated table"""
    text = (ROOT / "data/events/wonder_trade_levels.asm").read_text()
    return {name: (int(lo), int(hi)) for lo, hi, name in
            re.findall(r"db\s+(\d+),\s+(\d+) ; (\w+)", text)}


LEVELS = level_table()
BY_INDEX = {SPECIES[name]: rng for name, rng in LEVELS.items()}


def test_level_table_up_to_date():
    res = subprocess.run(
        [sys.executable, str(ROOT / "tools/wonder_trade_table.py"), str(ROOT), "--check"],
        capture_output=True, text=True)
    assert res.returncode == 0, res.stderr


def test_level_table_ranges():
    assert list(LEVELS) == sorted(LEVELS, key=SPECIES.get)  # one row per species, in order
    assert [SPECIES[n] for n in LEVELS] == list(range(1, len(LEVELS) + 1))
    for name in LEGENDS:
        assert LEVELS[name] == (0, 0), name
    # level evolutions bound both ends; non-evolving species take any level
    assert LEVELS["CYNDAQUIL"] == (1, 13)
    assert LEVELS["QUILAVA"] == (14, 35)
    assert LEVELS["TYPHLOSION"] == (36, 100)
    assert LEVELS["DITTO"] == (1, 100)
    # an item evolution never comes below its pre-evolution's own minimum
    assert LEVELS["EELEKTRIK"][0] <= LEVELS["EELEKTROSS"][0]
    for name, (lo, hi) in LEVELS.items():
        assert (lo, hi) == (0, 0) or 1 <= lo <= hi <= 100, name
    # every level has species to give
    for level in range(1, 101):
        assert sum(lo <= level <= hi for lo, hi in LEVELS.values() if lo) > 20, level


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def roll(game, values):
    feed_battle_random(game, values)
    regs = game.call("RollWonderTradeShininess", B=0x12, C=0x34, D=0x56, E=0x78, HL=0x9ABC)
    assert (regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == (0x12, 0x34, 0x56, 0x78, 0x9ABC)
    game.write("wLinkMode", b"\x00")
    return regs["A"]


@pytest.mark.parametrize("charm", [False, True], ids=["no-charm", "charm"])
def test_shiny_odds(town_state, charm):
    numerator = 0x100 << charm  # 1/256, 1/128
    with Game() as game:
        game.load_state(town_state)
        give_shiny_charm(game, (2 if charm else 0, 0, 0))
        below = numerator - 1
        assert roll(game, (below >> 8, below & 0xFF)) == SHINY_MASK
        assert roll(game, (numerator >> 8, numerator & 0xFF)) == 0
        assert roll(game, (0xFF, 0xFF)) == 0


def ot_names(game):
    bank, address = game.symbol("WonderTradeOTNames")
    data = bytes(game.gb.memory[bank, address:address + 64 * PLAYER_NAME_LENGTH])
    return [data[i:i + PLAYER_NAME_LENGTH] for i in range(0, len(data), PLAYER_NAME_LENGTH)]


def mon_field(game, field, length=1):
    return game.read_raw(f"wPartyMon1{field}", length)


def wonder_trade(game, level, seed):
    """Trade the lead, alone in the party, so it comes back to the lead's slot."""
    game.write_raw("wPartyCount", b"\x01")
    game.write_raw("wPartySpecies", bytes((game.read_raw("wPartySpecies")[0], 0xFF)))
    game.write("wPartyMon1Level", bytes((level,)))
    game.write_raw("hRandomState", seed.to_bytes(4, "little"))
    given = game.read_raw("wPartySpecies")[0]  # an ID
    game.call("DoWonderTrade", limit=60, raw_writes={
        "wCurPartyMon": b"\x00",
        "wCurPartySpecies": bytes((given,)),
    })
    return game.mon_index(given)


@pytest.mark.parametrize("level", [5, 40, 100])
def test_trade_gives_a_valid_mon(town_state, level):
    with Game() as game:
        game.load_state(town_state)
        names = ot_names(game)
        got = set()
        for seed in range(1, 25):
            game.load_state(town_state)
            given = wonder_trade(game, level, seed * 0x9E3779B1 & 0xFFFFFFFF)
            assert game.read("wPartyCount")[0] == 1
            species = game.read_species("wPartySpecies")
            got.add(species)
            assert species != given
            lo, hi = BY_INDEX[species]
            assert lo <= level <= hi, (species, level)
            assert game.read_species("wPartyMon1Species") == species
            assert mon_field(game, "Level")[0] == level
            # random OT: its name and ID, in the trade buffers too
            ot = game.read_raw("wPartyMonOTs", PLAYER_NAME_LENGTH)
            assert ot in names
            assert game.read_raw("wOTTrademonOTName", PLAYER_NAME_LENGTH) == ot
            assert mon_field(game, "ID", 2) == game.read_raw("wOTTrademonID", 2)
            girl = names.index(ot) >= 32
            assert bool(mon_field(game, "CaughtGender")[0] & 0x80) == girl
            assert mon_field(game, "CaughtLocation")[0] & 0x7F == LANDMARK_GIFT
            ball = mon_field(game, "CaughtBall")[0]
            assert ball & CAUGHT_BALL_MASK in BALLS
            assert game.read_raw("wOTTrademonCaughtBall")[0] == ball
            form = mon_field(game, "UnownForm")[0]
            assert game.read_raw("wOTTrademonUnownForm")[0] == form
            assert game.read_raw("wOTTrademonDVs", 2) == mon_field(game, "DVs", 2)
            assert game.read_species("wOTTrademonSpecies") == species
            # stats for the level, at full HP
            hp, max_hp = mon_field(game, "HP", 2), mon_field(game, "MaxHP", 2)
            assert hp == max_hp and int.from_bytes(max_hp, "big") > 0
        assert len(got) > 10  # random species


def test_trade_balls_are_equally_likely(town_state):
    """The ball is one RandomRange pick from the 11 balls: no Poke Ball bias."""
    with Game() as game:
        game.load_state(town_state)
        bank, address = game.symbol("WonderTradeBalls")
        assert set(game.gb.memory[bank, address:address + len(BALLS)]) == BALLS
        counts = dict.fromkeys(BALLS, 0)
        trades = 11 * 12
        for seed in range(1, trades + 1):
            wonder_trade(game, 30, seed * 0x9E3779B1 & 0xFFFFFFFF)
            counts[mon_field(game, "CaughtBall")[0] & CAUGHT_BALL_MASK] += 1
        assert sum(counts.values()) == trades
        # 12 each on average; the old 2/3 Poke Ball split gave it about 88
        assert all(counts.values()), counts
        assert max(counts.values()) <= 24, counts


def test_trade_skips_legends_and_the_given_species(town_state):
    with Game() as game:
        game.load_state(town_state)
        legends = {SPECIES[n] for n in LEGENDS}
        for seed in range(1, 41):
            game.load_state(town_state)
            given = wonder_trade(game, 70, seed * 0x2545F491 & 0xFFFFFFFF)
            species = game.read_species("wPartySpecies")
            assert species not in legends and species != given


def test_trade_shiny_uses_wonder_trade_odds(town_state):
    """TryAddMonToParty's usual roll is replaced: shiny exactly when the Wonder
    Trade roll says so, with the Unown letter kept."""
    for shiny in (True, False):
        with Game() as game:
            game.load_state(town_state)
            # the roll is the last BattleRandom use: hook it to steer it
            bank, address = game.symbol("RollWonderTradeShininess")
            forced = []

            def force(_):
                feed_battle_random(game, (0, 0) if shiny else (0xFF, 0xFF))
                forced.append(1)
            game.gb.hook_register(bank, address, force, None)
            wonder_trade(game, 30, 0x12345678)
            game.gb.hook_deregister(bank, address)
            game.write("wLinkMode", b"\x00")
            assert forced
            form = mon_field(game, "UnownForm")[0]
            assert bool(form & SHINY_MASK) == shiny
            assert form & UNOWN_FORM_MASK < 26


# The real NPC: Pokecenter 2F, at (0, 4), talked to from (1, 4).

@pytest.fixture(scope="module")
def desk_state():
    with Game() as game:
        reach_town(game)
        queue_warp(game, CABLE_CLUB, POKECENTER_2F, 1, 4)
        game.tick(200)
        assert game.read("wMapGroup", 2) == bytes((CABLE_CLUB, POKECENTER_2F))
        game.press("left", 2, 20)  # face the NPC
        return game.save_state()


def talk(game, answers):
    """Talk to the desk and answer its yes/no boxes in turn (A picks the first
    party mon), then finish the script."""
    game.hook("YesNoBox")
    for answer in answers:
        game.hits.discard("YesNoBox")
        game.until(lambda: "YesNoBox" in game.hits, limit=3000, button="a", step=8)
        game.tick(30)
        if answer == "no":
            game.press("down", 2, 20)
        game.press("a", 2, 20)
    game.until(lambda: not game.read("wScriptRunning")[0], limit=6000, button="a")
    game.tick(30)


def party(game):
    return (game.read("wPartyCount")[0], game.read_species("wPartySpecies"),
            game.read_raw("wPartyMon1Species", 48))


def test_desk_trades_the_chosen_mon(desk_state):
    with Game() as game:
        game.load_state(desk_state)
        game.hook("TradeAnimation")
        count = game.read("wPartyCount")[0]
        before = game.read_species("wPartySpecies", count)
        talk(game, ("yes", "yes"))
        assert "TradeAnimation" in game.hits
        assert game.read("wPartyCount")[0] == count
        after = game.read_species("wPartySpecies", count)
        # the lead left; the others moved up, and the new mon is last
        assert after[:-1] == before[1:]
        assert after[-1] != before[0]
        assert game.read_raw("wScriptVar")[0] == 1
        assert game.read("wMapGroup", 2) == bytes((CABLE_CLUB, POKECENTER_2F))


@pytest.mark.parametrize("answers", [("no",), ("yes", "no")], ids=["no", "confirm-no"])
def test_desk_no_changes_nothing(desk_state, answers):
    with Game() as game:
        game.load_state(desk_state)
        before = party(game)
        talk(game, answers)
        assert party(game) == before
        assert game.read_raw("wScriptVar")[0] == 0


def test_desk_refuses_an_egg(desk_state):
    with Game() as game:
        game.load_state(desk_state)
        game.write_raw("wPartySpecies", bytes((EGG, 0xFF)))
        before = party(game)
        game.hook("DoWonderTrade")
        talk(game, ("yes",))
        assert "DoWonderTrade" not in game.hits
        assert party(game) == before
        assert game.read_raw("wScriptVar")[0] == 0
