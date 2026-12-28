"""The Safari Zone's own wild Pokemon (data/wild/safari_mons.asm, picked by
engine/events/safari_zone/wild.asm), apart from the Bug-Catching Contest's.

Each area has a list for the morning, the day (and evening) and the night; a
list's chances add up to 100. In a Safari Game, walking in grass and Sweet
Scent pick from the area's list, and the battle is a Safari battle.
"""

import re
from collections import Counter

import pytest

from harness import SPECIES, Game
from opening import reach_town
from test_safari_game import SAFARI_GAME_F, warp_to
from test_safari_zone_maps import ROOT, arrival

DATA = ROOT / "data/wild/safari_mons.asm"
MORN, DAY, NITE, EVE = 0, 1, 2, 3
AREAS = [f"SAFARI_ZONE_AREA_{n}" for n in range(1, 5)]


def safari_lists():
    """{(area, 'Morn'|'Day'|'Nite'): [(chance, species, min, max), ...]}"""
    text = DATA.read_text(encoding="utf-8")
    areas = re.findall(r"\tsafari_area (\w+), \.(\w+), \.(\w+), \.(\w+)", text)
    lists, current, labels = {}, [], []
    for line in text.splitlines():
        label = re.match(r"\.(\w+):", line)
        if label:
            labels.append(label.group(1))
            continue
        mon = re.match(r"\tsafari_mon\s+(\d+),\s*(\w+),\s*(\d+),\s*(\d+)", line)
        if mon:
            current.append((int(mon[1]), mon[2], int(mon[3]), int(mon[4])))
        elif line.strip() == "end_safari_mons":
            for name in labels:
                lists[name] = current
            current, labels = [], []
    return {(area, time): lists[label] for area, *names in areas
            for time, label in zip(("Morn", "Day", "Nite"), names)}


LISTS = safari_lists()


def test_every_area_has_a_list_for_each_time_of_day():
    assert sorted({area for area, _ in LISTS}) == AREAS
    assert len(LISTS) == 3 * len(AREAS)


@pytest.mark.parametrize("key", sorted(LISTS), ids=lambda k: f"{k[0][-1]}-{k[1]}")
def test_list_chances_add_up_to_100_with_real_species(key):
    mons = LISTS[key]
    assert sum(chance for chance, *_ in mons) == 100
    for chance, species, low, high in mons:
        assert chance > 0 and species in SPECIES and 2 <= low <= high <= 100


def test_safari_mons_are_not_the_bug_contest_data():
    text = (ROOT / "engine/events/safari_zone/wild.asm").read_text(encoding="utf-8")
    assert "Contest" not in re.sub(r";.*", "", text)


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


@pytest.fixture
def game(town):
    game, snapshot = town
    game.load_state(snapshot)
    return game


def choose(game, time, tries):
    picks = []
    for _ in range(tries):
        # the clock sets wTimeOfDay every frame: set it just before the call
        result = game.call("ChooseWildEncounter_Safari", writes={"wTimeOfDay": bytes((time,))})
        assert result["carry"]
        picks.append((game.read("wTempWildMonSpecies")[0], game.read("wCurPartyLevel")[0]))
    return picks


@pytest.mark.parametrize("area", AREAS)
def test_choose_picks_from_the_area_list_for_the_time_of_day(game, area):
    warp_to(game, area, *arrival(area))
    for time, name in ((MORN, "Morn"), (DAY, "Day"), (EVE, "Day"), (NITE, "Nite")):
        mons = LISTS[(area, name)]
        allowed = {}
        for _, species, low, high in mons:
            allowed.setdefault(SPECIES[species], set()).update(range(low, high + 1))
        picks = choose(game, time, 60)
        for species, level in picks:
            assert species in allowed, (name, species)
            assert level in allowed[species], (name, species, level)
        # the most common entries (20%) do come up
        common = {SPECIES[s] for c, s, *_ in mons if c >= 20}
        assert common & set(Counter(s for s, _ in picks))


def test_choose_has_nothing_outside_the_areas(game):
    warp_to(game, "SAFARI_ZONE_ENTRANCE", 3, 3)
    assert not game.call("ChooseWildEncounter_Safari")["carry"]


PLAYER_NORMAL, PLAYER_SURF = 0, 4
COLL_TALL_GRASS = 0x18


def in_grass(state=PLAYER_NORMAL, **more):
    """writes for a call: standing in tall grass (the overworld resets these
    every frame, so they go in just before the call)"""
    return {"wPlayerState": bytes((state,)), "wPlayerTileCollision": bytes((COLL_TALL_GRASS,)),
            "wWildEncounterCooldown": b"\x00", "wRepelEffect": b"\x00", **more}


def encounters(game, name, tries, state=PLAYER_NORMAL):
    return sum(bool(game.call(name, writes=in_grass(state))["carry"]) for _ in range(tries))


def test_no_safari_encounter_while_surfing(game):
    warp_to(game, "SAFARI_ZONE_AREA_1", 18, 24)
    assert encounters(game, "TryWildEncounter_Safari", 60, PLAYER_SURF) == 0
    assert encounters(game, "TryWildEncounter_Safari", 60) > 0


def random_encounter_scripts(game, tries):
    scripts = []
    for _ in range(tries):
        if game.call("RandomEncounter", writes=in_grass())["carry"]:
            scripts.append((game.read("wScriptBank")[0], int.from_bytes(game.read("wScriptPos", 2), "little")))
    return scripts


def test_random_encounter_in_a_game_runs_the_safari_battle_script(game):
    warp_to(game, "SAFARI_ZONE_AREA_1", 18, 24)
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | SAFARI_GAME_F,)))
    scripts = random_encounter_scripts(game, 120)
    assert scripts and set(scripts) == {game.symbol("SafariZoneBattleScript")}
    species = game.read("wTempWildMonSpecies")[0]
    times = {"Morn", "Day", "Nite"}
    assert any(SPECIES[s] == species for t in times for _, s, *_ in LISTS[("SAFARI_ZONE_AREA_1", t)])


def test_random_encounter_outside_a_game_is_an_ordinary_wild_battle(game):
    warp_to(game, "SAFARI_ZONE_AREA_1", 18, 24)
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] & ~SAFARI_GAME_F & 0xFF,)))
    assert game.symbol("SafariZoneBattleScript") not in random_encounter_scripts(game, 120)


def test_sweet_scent_in_a_game_picks_a_safari_mon(game):
    warp_to(game, "SAFARI_ZONE_AREA_4", *arrival("SAFARI_ZONE_AREA_4"))
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | SAFARI_GAME_F,)))
    game.call("SweetScentEncounter", writes=in_grass(wTimeOfDay=bytes((NITE,))))
    assert game.read("wScriptVar")[0] == 1
    species = game.read("wTempWildMonSpecies")[0]
    assert species in {SPECIES[s] for _, s, *_ in LISTS[("SAFARI_ZONE_AREA_4", "Nite")]}
