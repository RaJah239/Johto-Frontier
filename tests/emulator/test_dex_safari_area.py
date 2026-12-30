"""Pokedex area page: the Safari Zone category (SafariZoneMons).

Parses SafariZoneMons from ROM, then checks DexSafariRow, Dex_Check_safari and
every page of Pokedex_DetailedArea_safari for each species in it."""

import re

import pytest

from harness import ROOT, SPECIES, Game

DEXENTRY = {name: n for n, name in enumerate(re.findall(
    r"^\s*const (DEXENTRY_\w+)", (ROOT / "engine/pokedex/pokedex_2.asm").read_text(), re.M))}

LIST_END = 0xFF
NUM_LISTS = 7  # SAFARI_LIST_*: morning, day, night, surf, Old, Good, Super Rod
LAND, SURF, RODS = range(3)  # DEX_SAFARI_ROW_*
MORN_ICON, DAY_ICON, NITE_ICON = 0x65, 0x6B, 0x6C
CHAR_O, CHAR_G, CHAR_S = 0x8E, 0x86, 0x92
SPACE = 0x7F
ENTRY_TYPE = 0x30  # any wPokedexEntryType: the page only steps it on


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def word(mem, bank, a):
    return mem[bank, a] | mem[bank, a + 1] << 8


def safari_areas(game):
    """[(group, number, [list of {species: chance}] * NUM_LISTS)]"""
    mem = game.gb.memory
    bank, a = game.symbol("SafariZoneMons")
    areas = []
    while mem[bank, a] != LIST_END:
        lists = []
        for n in range(NUM_LISTS):
            p = word(mem, bank, a + 2 + 2 * n)
            chances, total = {}, 0
            while p and total < 100:
                chance, species = mem[bank, p], word(mem, bank, p + 1)
                chances[species] = chances.get(species, 0) + chance
                total += chance
                p += 5
            assert not p or total == 100
            lists.append(chances)
        areas.append((mem[bank, a], mem[bank, a + 1], lists))
        a += 2 + 2 * NUM_LISTS
    assert areas
    return areas


def rows(game, species):
    """The species' rows: (row, kind, group, number, (b, e, d))."""
    out = []
    for i, (group, number, lists) in enumerate(safari_areas(game)):
        c = [chances.get(species, 0) for chances in lists]
        for kind, chances in ((LAND, c[0:3]), (SURF, (0, c[3], 0)), (RODS, c[4:7])):
            out.append((3 * i + kind, kind, group, number, tuple(chances)))
    return [r for r in out if any(r[4])]


def all_species(game):
    return sorted({s for *_, lists in safari_areas(game) for chances in lists for s in chances})


def map_name(game, group, number):
    mem = game.gb.memory
    bank, table = game.symbol("MapGroupNum_Names")
    groups = word(mem, bank, table + 2 * (group - 1))
    p = word(mem, bank, groups + 2 * (number - 1))
    name = []
    while mem[bank, p] != 0x50:  # "@"
        name.append(mem[bank, p])
        p += 1
    return bytes(name)


def number(tiles):
    digits = bytes(t for t in tiles if t != SPACE)
    assert digits and all(0xF6 <= t <= 0xFF for t in digits), tiles
    return int("".join(str(t - 0xF6) for t in digits))


def test_dex_safari_row(game):
    """Each row's kind, map and chances; carry past the last row."""
    num_rows = 3 * len(safari_areas(game))
    for species in all_species(game) + [SPECIES["MEWTWO"]]:
        want = {r[0]: r for r in rows(game, species)}
        for row in range(num_rows + 1):
            regs = game.call("DexSafariRow", A=row, writes={"wCurSpecies": [species]})
            if row == num_rows:
                assert regs["carry"], species
                continue
            assert not regs["carry"], (species, row)
            area = safari_areas(game)[row // 3]
            assert regs["C"] == row % 3
            assert regs["HL"] == area[0] | area[1] << 8
            got = (regs["B"], regs["E"], regs["D"])
            expected = want[row][4] if row in want else (0, 0, 0)
            assert got == expected, (species, row)
            assert regs["zero"] == (row not in want), (species, row)


def test_dex_check_safari(game):
    listed = all_species(game)
    for species in listed + [SPECIES["MEWTWO"], SPECIES["BULBASAUR"]]:
        regs = game.call("Dex_Check_safari", writes={"wCurSpecies": [species]})
        assert regs["A"] == (0 if species in listed else 1), species


def test_first_list_finds_safari(game):
    """A species found only in the Safari Zone opens on its Safari category."""
    for name in ("KROKOROK", "CLAUNCHER", "EELEKTRIK"):  # in no other data/wild or data/events list
        regs = game.call("Dex_FindFirstList", limit=1200, writes={"wCurSpecies": [SPECIES[name]]})
        assert regs["A"] == DEXENTRY["DEXENTRY_AREA_SAFARI"], name


def test_safari_page_skips_unlisted(game):
    species = SPECIES["MEWTWO"]
    assert not rows(game, species)
    regs = game.call("Pokedex_DetailedArea_safari", limit=1200,
                     writes={"wCurSpecies": [species], "wPokedexStatus": bytes([0]),
                             "wPokedexEntryType": bytes([ENTRY_TYPE])},
                     reads=[("wPokedexEntryType", 1)])
    assert regs["A"] == 0xFF
    assert regs["wPokedexEntryType"][0] == ENTRY_TYPE + 1


def test_safari_pages(game):
    """Every page of every listed species: three rows a page, then the next category."""
    blank = bytes([SPACE] * 20 * 18)
    for species in all_species(game):
        want = rows(game, species)
        status, page = 0, 0
        for first in range(0, len(want), 3):
            regs = game.call("Pokedex_DetailedArea_safari", limit=1200,
                             writes={"wCurSpecies": [species], "wPokedexStatus": bytes([status]),
                                     "wPokedexEntryType": bytes([ENTRY_TYPE]),
                                     "wPokedexEntryPageNum": bytes([page]), "wTilemap": blank},
                             reads=[("wTilemap", 20 * 18), ("wPokedexStatus", 1),
                                    ("wPokedexEntryType", 1), ("wPokedexEntryPageNum", 1)])
            assert regs["A"] == 0, species
            tiles = regs["wTilemap"]
            shown = want[first:first + 3]
            for line, (_, kind, group, num, (b, e, d)) in zip(range(0, 6, 2), shown):
                top = tiles[20 * (9 + line):20 * (10 + line)]
                name = map_name(game, group, num)
                assert top[2:2 + len(name)] == name, (species, line)
                low = tiles[20 * (10 + line):20 * (11 + line)]
                if kind == SURF:
                    assert low[2] == CHAR_S, species
                    assert number(low[9:12]) == e, species
                else:
                    icons = (MORN_ICON, DAY_ICON, NITE_ICON) if kind == LAND else (CHAR_O, CHAR_G, CHAR_S)
                    assert (low[2], low[8], low[14]) == icons, (species, kind)
                    assert (number(low[3:6]), number(low[9:12]), number(low[15:18])) == (b, e, d), species
            for line in range(2 * len(shown), 6):  # nothing past the rows shown
                assert tiles[20 * (9 + line) + 1:20 * (10 + line)] == bytes([SPACE] * 19), (species, line)
            if first + 3 < len(want):
                assert regs["wPokedexEntryType"][0] == ENTRY_TYPE, species
                assert regs["wPokedexStatus"][0] == want[first + 3][0], species
                assert regs["wPokedexEntryPageNum"][0] == page + 1, species
                status, page = regs["wPokedexStatus"][0], page + 1
            else:
                assert regs["wPokedexEntryType"][0] == ENTRY_TYPE + 1, species
                assert regs["wPokedexStatus"][0] == 0 and regs["wPokedexEntryPageNum"][0] == 0, species
