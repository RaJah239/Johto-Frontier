"""Fish, tree/rock, Bug Contest and species-list tables with 16-bit species.

Calls the encounter pickers and Pokedex readers directly and checks each
result against the tables parsed from ROM."""

import pytest

from harness import SPECIES, Game

NUM_FISHGROUPS = 13
FISHGROUP_LENGTH = 7  # bite chance, 3 rod pointers
NUM_TIMEFISHGROUPS = 22
PICKED = [("wTempWildMonSpecies", 1), ("wCurPartyLevel", 1)]


def word(mem, bank, address):
    return mem[bank, address] | mem[bank, address + 1] << 8


def fish_rod(game, group, rod):
    """[(chance, species index or None, level or time group)] for one rod."""
    mem = game.gb.memory
    bank, base = game.symbol("FishGroups")
    p = word(mem, bank, base + group * FISHGROUP_LENGTH + 1 + rod * 2)
    entries = []
    while True:
        chance, species, level = mem[bank, p], word(mem, bank, p + 1), mem[bank, p + 3]
        entries.append((chance, species, level))
        p += 4
        if chance == 0xFF:
            return entries


def time_group(game, index):
    mem = game.gb.memory
    bank, p = game.symbol("TimeFishGroups")
    p += index * 6
    return (word(mem, bank, p), mem[bank, p + 2]), (word(mem, bank, p + 3), mem[bank, p + 5])


def tree_list(game, p):
    mem = game.gb.memory
    bank, _ = game.symbol("TreeMons")
    entries = []
    while mem[bank, p] != 0xFF:
        entries.append((mem[bank, p], word(mem, bank, p + 1), mem[bank, p + 3]))
        p += 4
    return entries, p + 1


NUM_TREEMON_SETS = 8


def tree_sets(game):
    """[(list address, entries)] for every tree set."""
    mem = game.gb.memory
    bank, table = game.symbol("TreeMons")
    sets = []
    for i in range(NUM_TREEMON_SETS):
        start = word(mem, bank, table + 2 * i)
        sets.append((start, tree_list(game, start)[0]))
    return sets


def tree_maps(game):
    """[(group, number, set)] for every TreeMonMaps entry."""
    mem = game.gb.memory
    bank, p = game.symbol("TreeMonMaps")
    out = []
    while mem[bank, p] != 0xFF:
        out.append((mem[bank, p], mem[bank, p + 1], mem[bank, p + 2]))
        p += 3
    return out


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


def test_time_fish_groups_hold_valid_species(game):
    for i in range(NUM_TIMEFISHGROUPS):
        for species, level in time_group(game, i):
            assert 1 <= species <= len(SPECIES) and 1 <= level <= 100


@pytest.mark.parametrize("nite", [False, True])
def test_fish_returns_a_table_entry(game, nite):
    state = {"wTimeOfDay": bytes([2 if nite else 1]), "wFishingSwarmFlag": b"\0"}  # NITE_F, DAY_F
    bites = 0
    for group in range(NUM_FISHGROUPS):
        for rod in range(3):
            allowed = set()
            for _, species, level in fish_rod(game, group, rod):
                if species == 0:
                    species, level = time_group(game, level)[nite]
                allowed.add((species, level))
            for _ in range(4):
                regs = game.call("Fish", writes=state, D=group + 1, E=rod)
                if regs["D"]:
                    bites += 1
                    assert (game.mon_index(regs["D"]), regs["E"]) in allowed, (group, rod)
    assert bites > 40


def test_dex_fish_rod_sums_match_table(game):
    mem = game.gb.memory
    bank, base = game.symbol("FishGroups")
    for name in ("MAGIKARP", "FEEBAS", "CORSOLA", "STARYU", "TENTACOOL", "MEWTWO"):
        species = SPECIES[name]
        for group in range(NUM_FISHGROUPS):
            for rod in range(3):
                day = nite = prev = 0
                for chance, sp, level in fish_rod(game, group, rod):
                    share = (chance - prev) & 0xFF
                    prev = chance
                    d = n = sp
                    if sp == 0:
                        (d, _), (n, _) = time_group(game, level)
                    day += share if d == species else 0
                    nite += share if n == species else 0
                state = {"wCurSpecies": [species], "wPokedexEvoStage2": b"\0\0"}
                regs = game.call("Check_this_rod", writes=state, reads=[("wPokedexEvoStage2", 2)],
                                 HL=base + group * FISHGROUP_LENGTH + 1 + rod * 2, B=0)
                assert tuple(regs["wPokedexEvoStage2"]) == (day & 0xFF, nite & 0xFF), (name, group, rod)


def test_tree_sets_are_valid_and_distinct(game):
    sets = tree_sets(game)
    assert len({start for start, _ in sets}) == NUM_TREEMON_SETS
    pools = set()
    for start, entries in sets:
        assert sum(c for c, _, _ in entries) == 100, hex(start)
        for _, species, level in entries:
            assert 1 <= species <= len(SPECIES) and 1 <= level <= 100
        pools.add(frozenset(sp for _, sp, _ in entries))
    assert len(pools) == NUM_TREEMON_SETS


def test_tree_maps_use_valid_sets(game):
    maps = tree_maps(game)
    assert len({(g, n) for g, n, _ in maps}) == len(maps)
    assert {s for _, _, s in maps} == set(range(NUM_TREEMON_SETS))


def test_select_tree_mon_returns_a_table_entry(game):
    for start, entries in tree_sets(game):
        allowed = {(sp, lvl) for _, sp, lvl in entries}
        for _ in range(6):
            regs = game.call("SelectTreeMon", reads=PICKED, HL=start)
            got = regs["wTempWildMonSpecies"][0], regs["wCurPartyLevel"][0]
            assert regs["carry"] and got in allowed


@pytest.mark.parametrize("index", [0, -1])
def test_tree_encounter_on_mapped_map(game, index):
    """Every tree in a mapped area uses the flat chance and picks from its set."""
    group, number, tree_set = tree_maps(game)[index]
    start, entries = tree_sets(game)[tree_set]
    allowed = {(sp, lvl) for _, sp, lvl in entries}
    state = {"wMapGroup": [group], "wMapNumber": [number]}
    hits = 0
    for _ in range(60):
        regs = game.call("TreeMonEncounter", writes=state, reads=PICKED + [("wScriptVar", 1)])
        got = regs["wTempWildMonSpecies"][0], regs["wCurPartyLevel"][0]
        if regs["wScriptVar"][0]:
            hits += 1
            assert got in allowed
        else:
            assert got == (0, 0)
    assert 25 <= hits <= 55  # TREEMON_ENCOUNTER_CHANCE is 70%


def test_tree_encounter_off_map_never_battles(game):
    mapped = {(g, n) for g, n, _ in tree_maps(game)}
    group, number = next((g, n) for g in range(1, 30) for n in range(1, 30) if (g, n) not in mapped)
    for _ in range(10):
        regs = game.call("TreeMonEncounter", writes={"wMapGroup": [group], "wMapNumber": [number]},
                         reads=[("wScriptVar", 1)])
        assert regs["wScriptVar"][0] == 0


def test_tree_chance_sums_match_table(game):
    bank, _ = game.symbol("TreeMons")
    for start, entries in tree_sets(game):
        for species in {sp for _, sp, _ in entries} | {SPECIES["MEWTWO"]}:
            regs = game.call("FarSumCurSpeciesChances", writes={"wCurSpecies": [species]}, A=bank, HL=start)
            assert regs["B"] == sum(c for c, sp, _ in entries if sp == species)
            assert regs["HL"] == tree_list(game, start)[1]


@pytest.mark.parametrize("name", ["HOOTHOOT", "SCYTHER", "URSALUNA", "SHUCKLE", "MEWTWO"])
def test_dex_check_trees(game, name):
    species = SPECIES[name]
    present = any(sp == species for _, entries in tree_sets(game) for _, sp, _ in entries)
    found = game.call("Dex_Check_Trees", writes={"wCurSpecies": [species]})["A"] == 0
    assert found == present, name


NUM_ROCKSMASH_SETS = 6


def rock_sets(game):
    """[(list address, entries)] for every Rock Smash set."""
    mem = game.gb.memory
    bank, table = game.symbol("RockSmashMons")
    sets = []
    for i in range(NUM_ROCKSMASH_SETS):
        start = word(mem, bank, table + 2 * i)
        sets.append((start, tree_list(game, start)[0]))
    return sets


def rock_maps(game):
    """[(group, number, set)] for every RockMonMaps entry."""
    mem = game.gb.memory
    bank, p = game.symbol("RockMonMaps")
    out = []
    while mem[bank, p] != 0xFF:
        out.append((mem[bank, p], mem[bank, p + 1], mem[bank, p + 2]))
        p += 3
    return out


def test_rock_sets_are_valid_and_distinct(game):
    sets = rock_sets(game)
    assert len({start for start, _ in sets}) == NUM_ROCKSMASH_SETS
    pools = set()
    for start, entries in sets:
        assert sum(c for c, _, _ in entries) == 100, hex(start)
        for _, species, level in entries:
            assert 1 <= species <= len(SPECIES) and 1 <= level <= 100
        pools.add(frozenset(sp for _, sp, _ in entries))
    assert len(pools) == NUM_ROCKSMASH_SETS


def test_rock_maps_cover_every_rock_map(game):
    maps = rock_maps(game)
    assert len({(g, n) for g, n, _ in maps}) == len(maps)
    assert {s for _, _, s in maps} == set(range(NUM_ROCKSMASH_SETS))
    assert len(maps) == 6  # every map with a smashable rock


@pytest.mark.parametrize("index", range(NUM_ROCKSMASH_SETS))
def test_rock_encounter_on_mapped_map(game, index):
    """Every rock in a mapped area uses the flat chance and picks from its set."""
    group, number, rock_set = rock_maps(game)[index]
    _, entries = rock_sets(game)[rock_set]
    allowed = {(sp, lvl) for _, sp, lvl in entries}
    state = {"wMapGroup": [group], "wMapNumber": [number]}
    hits = 0
    for _ in range(60):
        regs = game.call("RockMonEncounter", writes=state, reads=PICKED)
        species, level = regs["wTempWildMonSpecies"][0], regs["wCurPartyLevel"][0]
        if species:
            hits += 1
            assert regs["carry"] and (species, level) in allowed
        else:
            assert level == 0 and not regs["carry"]
    assert 25 <= hits <= 55  # ROCKSMASH_ENCOUNTER_CHANCE is 70%


def test_rock_encounter_off_map_never_battles(game):
    mapped = {(g, n) for g, n, _ in rock_maps(game)}
    group, number = next((g, n) for g in range(1, 30) for n in range(1, 30) if (g, n) not in mapped)
    for _ in range(10):
        regs = game.call("RockMonEncounter", writes={"wMapGroup": [group], "wMapNumber": [number]},
                         reads=PICKED)
        assert regs["wTempWildMonSpecies"][0] == 0 and not regs["carry"]


@pytest.mark.parametrize("name", ["DRILBUR", "PUPITAR", "AERODACTYL", "HOOTHOOT", "MEWTWO"])
def test_dex_check_rocksmash(game, name):
    species = SPECIES[name]
    present = any(sp == species for _, entries in rock_sets(game) for _, sp, _ in entries)
    found = game.call("Dex_Check_rocksmash", writes={"wCurSpecies": [species]})["A"] == 0
    assert found == present, name


def contest_mons(game):
    mem = game.gb.memory
    bank, p = game.symbol("ContestMons")
    entries = []
    while mem[bank, p] != 0xFF:
        entries.append((mem[bank, p], word(mem, bank, p + 1), mem[bank, p + 3], mem[bank, p + 4]))
        p += 5
    return entries


def test_bug_contest_encounter_is_a_table_entry(game):
    entries = contest_mons(game)
    assert sum(c for c, *_ in entries) == 100
    for _ in range(20):
        regs = game.call("ChooseWildEncounter_BugContest", reads=PICKED)
        species, level = regs["wTempWildMonSpecies"][0], regs["wCurPartyLevel"][0]
        assert any(sp == species and lo <= level <= hi for _, sp, lo, hi in entries)


def test_dex_bug_contest_check(game):
    present = {sp for _, sp, *_ in contest_mons(game)}
    for name in ("LARVESTA", "SCYTHER", "KLEAVOR", "PIKACHU", "MEWTWO"):
        found = game.call("Dex_Check_bugcontest", writes={"wCurSpecies": [SPECIES[name]]})["A"] == 0
        assert found == (SPECIES[name] in present), name


def species_list(game, label):
    mem = game.gb.memory
    bank, p = game.symbol(label)
    out = []
    while (sp := word(mem, bank, p)) != 0xFFFF:
        out.append(sp)
        p += 2
    return bank, game.symbol(label)[1], out


@pytest.mark.parametrize("label", ["SometimesFleeMons", "AsleepTreeMonsMorn", "AsleepTreeMonsDay", "AsleepTreeMonsNite"])
def test_is_species_in_list(game, label):
    bank, address, members = species_list(game, label)
    assert members
    for name in ("CLEFAIRY", "EEVEE", "HERACROSS", "PIKACHU", "MEWTWO", "FEEBAS"):
        species = SPECIES[name]
        regs = game.call("IsSpeciesInList", rom_bank=bank, A=game.mon_id(species), HL=address, B=0x12, C=0x34, D=0x56, E=0x78)
        assert regs["carry"] == (species in members), (label, name)
        assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56, 0x78)
