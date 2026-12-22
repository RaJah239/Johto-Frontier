"""Wild grass/water tables with 16-bit species (wildmon: level, dw species).

Checks the table layout and the readers that no battle test reaches: the nest
search (FindNest) and the Pokedex area slot scan (FarFindCurSpeciesInSlots)."""

import re

import pytest

from harness import Game, ROOT

NUM_GRASSMON, NUM_WATERMON, WILDMON_SIZE = 7, 3, 3
GRASS_LENGTH = 2 + 3 + NUM_GRASSMON * WILDMON_SIZE * 3
WATER_LENGTH = 2 + 1 + NUM_WATERMON * WILDMON_SIZE


def species_ids():
    """The release ROM's species (the debug placeholders left out)."""
    ids, value = {}, 0
    text = (ROOT / "constants/pokemon_constants.asm").read_text(encoding="utf-8")
    text = re.sub(r"^if DEF\(_DEBUG\)\n(?:.*\n)*?endc\n", "", text, flags=re.M)
    for line in text.splitlines():
        if line.strip().startswith("DEF NUM_POKEMON"):
            break
        if line.strip().startswith("const_def"):
            value = 1
        m = re.match(r"\s*const\s+(\w+)", line)
        if m:
            ids[m.group(1)] = value
            value += 1
    return ids


SPECIES = species_ids()


def read_tables(game, label, grass):
    """[(group, number, first species address, [(level, species index)])]"""
    bank, address = game.symbol(label)
    mem = game.gb.memory
    head, count, length = (5, NUM_GRASSMON * 3, GRASS_LENGTH) if grass else (3, NUM_WATERMON, WATER_LENGTH)
    maps = []
    while mem[bank, address] != 0xFF:
        slots = []
        for i in range(count):
            p = address + head + i * WILDMON_SIZE
            slots.append((mem[bank, p], mem[bank, p + 1] | mem[bank, p + 2] << 8))
        maps.append((mem[bank, address], mem[bank, address + 1], address + head + 1, slots))
        address += length
    return bank, maps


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


def test_tables_hold_valid_species(game):
    for label, grass in (("JohtoGrassWildMons", True), ("JohtoWaterWildMons", False),
                         ("SwarmGrassWildMons", True), ("SwarmWaterWildMons", False)):
        _, maps = read_tables(game, label, grass)
        assert maps, label
        for _, _, _, slots in maps:
            for level, species in slots:
                assert 1 <= level <= 100
                assert 1 <= species <= len(SPECIES), (label, species)
    _, grass = read_tables(game, "JohtoGrassWildMons", True)
    assert any(s == SPECIES["PIKACHU"] for s in (sp for *_, slots in grass[:1] for _, sp in slots))


@pytest.mark.parametrize("name", ["PIKACHU", "HOOTHOOT", "BUNEARY", "MEWTWO"])
def test_find_nest_lists_every_map_with_the_species(game, name):
    species = SPECIES[name]
    expected = []
    for label, grass in (("JohtoGrassWildMons", True), ("JohtoWaterWildMons", False)):
        _, maps = read_tables(game, label, grass)
        for group, number, _, slots in maps:
            if any(sp == species for _, sp in slots):
                landmark = game.call("GetWorldMapLocation", B=group, C=number)["A"]
                if landmark not in expected:
                    expected.append(landmark)
    game.call("FindNest", writes={"wNamedObjectIndex": bytes([game.mon_id(species)])})
    nests = []
    for byte in game.read("wTilemap", 360):
        if byte == 0:
            break
        nests.append(byte)
    assert sorted(nests) == sorted(expected)
    assert (name == "MEWTWO") == (not nests)


@pytest.mark.parametrize("name", ["PIKACHU", "JOLTIK", "MEWTWO"])
def test_area_slot_scan_matches_table(game, name):
    species = SPECIES[name]
    bank, maps = read_tables(game, "JohtoGrassWildMons", True)
    for _, _, first, slots in maps[:12]:
        found = game.call("FarFindCurSpeciesInSlots", writes={"wCurSpecies": bytes([species])}, A=bank, HL=first, C=len(slots))["A"]
        assert found == (0 if any(sp == species for _, sp in slots) else 1)


def test_species_helpers(game):
    bank, maps = read_tables(game, "JohtoGrassWildMons", True)
    first, slots = maps[0][2], maps[0][3]
    assert game.mon_index(game.call("GetFarSpeciesID", A=bank, HL=first)["A"]) == slots[0][1]
    regs = game.call("FarIsCurSpeciesAtHL", A=bank, HL=first)
    assert regs["HL"] == first
