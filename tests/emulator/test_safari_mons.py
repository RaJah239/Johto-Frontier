"""The Safari Zone's own wild Pokemon (data/wild/safari_mons.asm, picked by
engine/events/safari_zone/wild.asm), apart from the Bug-Catching Contest's.

Each area has a list for the morning, the day (and evening) and the night,
and the areas with water one for surfing and one per rod; a list's chances add
up to 100. In a Safari Game, the wandering Pokemon (on land and water), Sweet
Scent and the rods pick from the area's lists, there are no random step
encounters, and the battle is a Safari battle.
"""

import re
from collections import Counter

import pytest

from harness import SPECIES, Game
from opening import reach_town
from test_field_guide import CELLS, CHANCE_ROUTINES, GUIDE_FISH, GUIDE_GRASS, GUIDE_SURF, built_lists
from test_safari_game import SAFARI_GAME_F, warp_to
from test_safari_zone_maps import CONSTS, ROOT, arrival

DATA = ROOT / "data/wild/safari_mons.asm"
MORN, DAY, NITE, EVE = 0, 1, 2, 3
AREAS = [f"SAFARI_ZONE_AREA_{n}" for n in range(1, 5)]
WATER_AREAS = [f"SAFARI_ZONE_AREA_{n}" for n in (1, 3, 4)]
KINDS = ("Morn", "Day", "Nite", "Surf", "OldRod", "GoodRod", "SuperRod")
OLD_ROD, GOOD_ROD, SUPER_ROD = 0, 1, 2
FISHGROUP_POND = 4


def safari_lists():
    """{(area, kind): [(chance, species, min, max), ...]} for each KINDS list
    an area has (0 for none)"""
    text = DATA.read_text(encoding="utf-8")
    areas = [[name.strip() for name in line.split(",")]
             for line in re.findall(r"\tsafari_area (.+)", text)]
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
    assert all(len(names) == len(KINDS) for _, *names in areas)
    return {(area, kind): lists[label[1:]] for area, *names in areas
            for kind, label in zip(KINDS, names) if label != "0"}


LISTS = safari_lists()


def test_every_area_has_a_list_for_each_time_of_day():
    assert sorted({area for area, _ in LISTS}) == AREAS
    for kind in KINDS[:3]:
        assert sorted(area for area, k in LISTS if k == kind) == AREAS


def test_areas_with_water_have_surf_and_rod_lists():
    for kind in KINDS[3:]:
        assert sorted(area for area, k in LISTS if k == kind) == WATER_AREAS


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


def allowed_levels(mons):
    allowed = {}
    for _, species, low, high in mons:
        allowed.setdefault(SPECIES[species], set()).update(range(low, high + 1))
    return allowed


@pytest.mark.parametrize("area", WATER_AREAS)
def test_surfing_picks_from_the_surf_list(game, area):
    warp_to(game, area, *arrival(area))
    allowed = allowed_levels(LISTS[(area, "Surf")])
    seen = set()
    for _ in range(60):
        assert game.call("ChooseWildEncounter_Safari", writes=in_grass(PLAYER_SURF))["carry"]
        species, level = game.read("wTempWildMonSpecies")[0], game.read("wCurPartyLevel")[0]
        assert level in allowed.get(species, ()), (species, level)
        seen.add(species)
    assert len(seen) > 1


def test_no_surf_encounter_in_the_desert(game):
    warp_to(game, "SAFARI_ZONE_AREA_2", *arrival("SAFARI_ZONE_AREA_2"))
    assert not game.call("ChooseWildEncounter_Safari", writes=in_grass(PLAYER_SURF))["carry"]
    assert not spawn_pick(game, SPRITEMOVEDATA_WILDSPAWN_SWIM, DAY)
    assert spawn_pick(game, SPRITEMOVEDATA_WILDSPAWN, DAY)


# wandering Pokemon in a game (engine/overworld/wild_spawns.asm)
SPRITEMOVEDATA_WILDSPAWN, SPRITEMOVEDATA_WILDSPAWN_SWIM = 0x25, 0x26
SPAWN_ON_LAND, SPAWN_ON_WATER = 1 << 0, 1 << 1


def spawn_pick(game, movement, time):
    """ChooseWildSpawnMon_Safari for a spawn with movement: (species, level),
    or None"""
    result = game.call("ChooseWildSpawnMon_Safari", A=movement, writes={"wTimeOfDay": bytes((time,))})
    if not result["zero"]:
        return None
    return game.read("wTempWildMonSpecies")[0], game.read("wCurPartyLevel")[0]


@pytest.mark.parametrize("area", AREAS)
def test_spawns_pick_from_the_area_lists(game, area):
    warp_to(game, area, *arrival(area))
    picks = [("Surf", SPRITEMOVEDATA_WILDSPAWN_SWIM, DAY)] if area in WATER_AREAS else []
    picks += [(name, SPRITEMOVEDATA_WILDSPAWN, time)
              for time, name in ((MORN, "Morn"), (DAY, "Day"), (EVE, "Day"), (NITE, "Nite"))]
    for name, movement, time in picks:
        allowed = allowed_levels(LISTS[(area, name)])  # each list's own levels: no +0 to +3
        for _ in range(30):
            pick = spawn_pick(game, movement, time)
            assert pick and pick[1] in allowed.get(pick[0], ()), (name, pick)


@pytest.mark.parametrize("area, ground", [
    ("SAFARI_ZONE_AREA_1", SPAWN_ON_LAND | SPAWN_ON_WATER),
    ("SAFARI_ZONE_AREA_2", SPAWN_ON_LAND),
    ("SAFARI_ZONE_AREA_3", SPAWN_ON_LAND | SPAWN_ON_WATER),
    ("SAFARI_ZONE_AREA_4", SPAWN_ON_LAND | SPAWN_ON_WATER),
    ("SAFARI_ZONE_ENTRANCE", 0),
])
def test_spawn_ground_follows_the_area_lists(game, area, ground):
    warp_to(game, area, *(arrival(area) if area in AREAS else (3, 3)))
    assert game.call("SafariSpawnGround")["A"] == ground


def fish(game, rod, tries, safari=True):
    flags = game.read("wStatusFlags2")[0] & ~SAFARI_GAME_F & 0xFF
    picks = []
    for _ in range(tries):
        result = game.call("Fish", D=FISHGROUP_POND, E=rod,
                           writes={"wStatusFlags2": bytes((flags | (SAFARI_GAME_F if safari else 0),))})
        if result["D"]:
            picks.append((game.read("wTempWildMonSpecies")[0], result["E"]))
    return picks


@pytest.mark.parametrize("area", WATER_AREAS)
@pytest.mark.parametrize("rod, kind", [(OLD_ROD, "OldRod"), (GOOD_ROD, "GoodRod"), (SUPER_ROD, "SuperRod")])
def test_each_rod_fishes_from_its_own_list(game, area, rod, kind):
    warp_to(game, area, *arrival(area))
    allowed = allowed_levels(LISTS[(area, kind)])
    picks = fish(game, rod, 80)
    assert 10 < len(picks) < 80  # the fish group's bite chance still applies
    for species, level in picks:
        assert level in allowed.get(species, ()), (kind, species, level)


def test_fishing_outside_a_game_uses_the_fish_groups(game):
    warp_to(game, "SAFARI_ZONE_AREA_4", *arrival("SAFARI_ZONE_AREA_4"))
    picks = fish(game, OLD_ROD, 80, safari=False)
    assert picks and {level for _, level in picks} == {10}  # the Pond's Old Rod level


MOD_NOMAD_SIGIL = 4


def test_nomad_sigil_stops_safari_spawns(game):
    warp_to(game, "SAFARI_ZONE_AREA_1", *arrival("SAFARI_ZONE_AREA_1"))
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | SAFARI_GAME_F,)))
    assert not game.call("CheckWildSpawnsAllowed")["carry"]
    owned = bytearray(4)
    owned[MOD_NOMAD_SIGIL // 8] |= 1 << (MOD_NOMAD_SIGIL % 8)
    game.write("wModsOwned", bytes(owned))
    game.write("wModSlots", bytes((MOD_NOMAD_SIGIL + 1, 0, 0, 0)))
    assert game.call("CheckWildSpawnsAllowed")["carry"]


def random_encounter_scripts(game, tries):
    scripts = []
    for _ in range(tries):
        if game.call("RandomEncounter", writes=in_grass())["carry"]:
            scripts.append((game.read("wScriptBank")[0], int.from_bytes(game.read("wScriptPos", 2), "little")))
    return scripts


def test_no_random_encounter_in_a_game(game):
    warp_to(game, "SAFARI_ZONE_AREA_1", 18, 24)
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | SAFARI_GAME_F,)))
    assert random_encounter_scripts(game, 120) == []  # its Pokemon only wander


def test_random_encounter_outside_a_game_is_an_ordinary_wild_battle(game):
    warp_to(game, "SAFARI_ZONE_AREA_1", 18, 24)
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] & ~SAFARI_GAME_F & 0xFF,)))
    assert set(random_encounter_scripts(game, 120)) <= {game.symbol("WildBattleScript")}


def test_sweet_scent_in_a_game_picks_a_safari_mon(game):
    warp_to(game, "SAFARI_ZONE_AREA_4", *arrival("SAFARI_ZONE_AREA_4"))
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | SAFARI_GAME_F,)))
    game.call("SweetScentEncounter", writes=in_grass(wTimeOfDay=bytes((NITE,))))
    assert game.read("wScriptVar")[0] == 1
    species = game.read("wTempWildMonSpecies")[0]
    assert species in {SPECIES[s] for _, s, *_ in LISTS[("SAFARI_ZONE_AREA_4", "Nite")]}


def test_sweet_scent_while_surfing_picks_from_the_surf_list(game):
    warp_to(game, "SAFARI_ZONE_AREA_3", *arrival("SAFARI_ZONE_AREA_3"))
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | SAFARI_GAME_F,)))
    game.call("SweetScentEncounter", writes=in_grass(PLAYER_SURF))
    assert game.read("wScriptVar")[0] == 1
    species = game.read("wTempWildMonSpecies")[0]
    assert species in {SPECIES[s] for _, s, *_ in LISTS[("SAFARI_ZONE_AREA_3", "Surf")]}


GUIDE_KINDS = {GUIDE_GRASS: ("Morn", "Day", "Nite"), GUIDE_SURF: ("Surf",),
               GUIDE_FISH: ("OldRod", "GoodRod", "SuperRod")}
ANY_TIME = 1 << MORN | 1 << DAY | 1 << NITE


def guide_species(area, method):
    found = []
    for kind in GUIDE_KINDS[method]:
        for _, species, *_ in LISTS.get((area, kind), []):
            if SPECIES[species] not in found:
                found.append(SPECIES[species])
    return found


@pytest.mark.parametrize("area", AREAS)
def test_each_area_fits_the_field_guide(area):
    for method in GUIDE_KINDS:
        assert len(guide_species(area, method)) <= CELLS, method


@pytest.mark.parametrize("area", AREAS)
def test_field_guide_lists_every_safari_mon(game, area):
    group, number = CONSTS[area][:2]
    lists = built_lists(game, group, number)
    for method in GUIDE_KINDS:
        assert lists[method] == guide_species(area, method), method


def chance(area, kind, species):
    return sum(c for c, s, *_ in LISTS.get((area, kind), []) if SPECIES[s] == species)


@pytest.mark.parametrize("time", (MORN, NITE, EVE), ids=("morn", "nite", "eve"))
@pytest.mark.parametrize("area", AREAS)
def test_field_guide_chances_are_the_safari_lists(game, area, time):
    group, number = CONSTS[area][:2]
    for method, kinds in GUIDE_KINDS.items():
        for species in guide_species(area, method):
            regs = game.call(CHANCE_ROUTINES[method], writes={
                "wMapGroup": [group], "wMapNumber": [number], "wTimeOfDay": [time],
                "wGuideNow": [0], "wGuideTimes": [0]},
                raw_writes={"wGuideSpecies": species.to_bytes(2, "little")},
                reads=[("wGuideChance", 3), ("wGuideNow", 1), ("wGuideTimes", 1)])
            chances = [chance(area, kind, species) for kind in kinds]
            where = (method, species)
            if method == GUIDE_SURF:
                assert regs["wGuideNow"][0] == chances[0] and regs["wGuideTimes"][0] == ANY_TIME, where
                continue
            assert list(regs["wGuideChance"]) == chances, where
            if method == GUIDE_FISH:
                assert regs["wGuideTimes"][0] == ANY_TIME, where
                continue
            times = sum(1 << t for t, c in enumerate(chances) if c)
            assert regs["wGuideTimes"][0] == times, where
            assert regs["wGuideNow"][0] == chances[DAY if time == EVE else time], where