"""The Field Guide key item: wild Pokemon lists by method, their chances, its screen,
its speed."""

import pytest

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_pack_item_exit import KEY_ITEM_POCKET, STARTMENUITEM_PACK
from test_start_menu_daytime import move_to_entry

FIELD_GUIDE = 0x43
GUIDE_GRASS, GUIDE_SURF, GUIDE_FISH, GUIDE_TREE, GUIDE_ROCK = range(5)
NUM_METHODS = 5
CELLS = 15
NEW_BARK = (15, 4)
ELMS_LAB = (15, 5)
GRASS_LENGTH = 2 + 3 + 7 * 3 * 3
WATER_LENGTH = 2 + 1 + 3 * 3
SCREEN_WIDTH, SCREEN_HEIGHT = 20, 18
BG_MAP_WIDTH = 32
GRID_Y, CELL_W, CELL_H = 4, 4, 3
INFO_Y = 14  # the name and caught/total, the chance, the times
EMPTY_Y = 7
MORN_F, DAY_F, NITE_F, EVE_F = range(4)
MORN, DAY, NITE = 1 << MORN_F, 1 << DAY_F, 1 << NITE_F
ANY_TIME = MORN | DAY | NITE
GRID_LINES = (56, 80)  # LCDDexGrid's palettes for the second and third rows
DEX_GRID_LINES = (88, 112)  # the grid Pokedex's
IDLE_LINE = 200
STARTMENUITEM_POKEDEX = 0
PAL_GUIDE_CURSOR = 1
VRAM_BANK_1 = 0x08
LCDC_SPRITE_SIZE = 0x04
WATER_TILE = 1
MAP_BLOCKS = 1300  # wOverworldMapBlocks
DEX_FLAG_BYTES = 0x80


def rom(game, bank, address, length):
    return bytes(game.gb.memory[bank, address:address + length])


def word(data, offset):
    return data[offset] | data[offset + 1] << 8


def map_entry(game, table, length, group, number):
    bank, address = game.symbol(table)
    while True:
        entry = rom(game, bank, address, length)
        if entry[0] == 0xFF:
            return None
        if entry[:2] == bytes((group, number)):
            return entry
        address += length


def set_list(game, maps, sets, group, number):
    """The species of a map's Headbutt or Rock Smash set (chance, species, level)."""
    bank, address = game.symbol(maps)
    while True:
        entry = rom(game, bank, address, 3)
        if entry[0] == 0xFF:
            return []
        if entry[:2] == bytes((group, number)):
            break
        address += 3
    bank, table = game.symbol(sets)
    pointer = word(rom(game, bank, table + 2 * entry[2], 2), 0)
    found = []
    while (slot := rom(game, bank, pointer, 4))[0] != 0xFF:
        found.append(word(slot, 1))
        pointer += 4
    return found


def fish_list(game, group):
    if not group:
        return []
    bank, address = game.symbol("FishGroups")
    entry = rom(game, bank, address + 7 * (group - 1), 7)
    time_bank, times = game.symbol("TimeFishGroups")
    found = []
    for rod in range(3):
        pointer = word(entry, 1 + 2 * rod)
        while True:
            slot = rom(game, bank, pointer, 4)
            species = word(slot, 1)
            if species:
                found.append(species)
            else:
                pair = rom(game, time_bank, times + 6 * slot[3], 6)
                found += [word(pair, 0), word(pair, 3)]
            pointer += 4
            if slot[0] == 0xFF:
                break
    return found


def expected_lists(game, group, number, *, water, fish_group):
    lists = [[] for _ in range(NUM_METHODS)]

    def add(method, species):
        if species and species not in lists[method] and len(lists[method]) < CELLS:
            lists[method].append(species)

    grass = map_entry(game, "JohtoGrassWildMons", GRASS_LENGTH, group, number)
    for slot in range(21 if grass else 0):
        add(GUIDE_GRASS, word(grass, 5 + 3 * slot + 1))
    if water:
        surf = map_entry(game, "JohtoWaterWildMons", WATER_LENGTH, group, number)
        for slot in range(3 if surf else 0):
            add(GUIDE_SURF, word(surf, 3 + 3 * slot + 1))
        for species in fish_list(game, fish_group):
            add(GUIDE_FISH, species)
    for species in set_list(game, "TreeMonMaps", "TreeMons", group, number):
        add(GUIDE_TREE, species)
    for species in set_list(game, "RockMonMaps", "RockSmashMons", group, number):
        add(GUIDE_ROCK, species)
    return lists


def built_lists(game, group, number):
    regs = game.call("Guide_BuildLists", writes={"wMapGroup": [group], "wMapNumber": [number]},
                     reads=[("wGuideCounts", NUM_METHODS), ("wGuideEntries", NUM_METHODS * CELLS * 2)])
    counts, entries = regs["wGuideCounts"], regs["wGuideEntries"]
    return [[word(entries, 2 * (CELLS * m + i)) for i in range(counts[m])]
            for m in range(NUM_METHODS)]


def wild_maps(game):
    maps = set()
    for table, length in (("JohtoGrassWildMons", GRASS_LENGTH), ("JohtoWaterWildMons", WATER_LENGTH)):
        bank, address = game.symbol(table)
        while (entry := rom(game, bank, address, 2))[0] != 0xFF:
            maps.add(tuple(entry))
            address += length
    for table in ("TreeMonMaps", "RockMonMaps"):
        bank, address = game.symbol(table)
        while (entry := rom(game, bank, address, 3))[0] != 0xFF:
            maps.add(tuple(entry[:2]))
            address += 3
    return sorted(maps)


def test_lists_match_the_wild_tables(town_state):
    # New Bark's blocks stay loaded: it has water, so every map's surfing and
    # fishing species count here
    with Game() as game:
        game.load_state(town_state)
        assert game.call("Guide_HasWater")["carry"]
        maps = wild_maps(game)
        assert len(maps) > 50
        for group, number in maps:
            fish = game.call("GetFishingGroup", writes={"wMapGroup": [group],
                                                         "wMapNumber": [number]})["A"]
            want = expected_lists(game, group, number, water=True, fish_group=fish)
            assert built_lists(game, group, number) == want, (group, number)


def test_no_water_no_surfing_or_fishing(town_state):
    with Game() as game:
        game.load_state(town_state)
        # the map made of one block without water
        coll_bank = game.read("wTilesetCollisionBank")[0]
        coll = word(game.read("wTilesetCollisionAddress", 2), 0)
        perm_bank, permissions = game.symbol("CollisionPermissionTable")

        def has_water(block):
            return any(rom(game, perm_bank, permissions + c, 1)[0] & 0xF == WATER_TILE
                       for c in rom(game, coll_bank, coll + 4 * block, 4))

        assert any(has_water(b) for b in range(256))
        land = next(b for b in range(256) if not has_water(b))
        game.write_raw("wOverworldMapBlocks", bytes([land] * MAP_BLOCKS))
        assert not game.call("Guide_HasWater")["carry"]
        lists = built_lists(game, *NEW_BARK)
        assert lists[GUIDE_SURF] == [] and lists[GUIDE_FISH] == []
        assert lists[GUIDE_TREE]  # Headbutt still counts


def test_elm_gives_it_with_the_pokedex(town_state):
    with Game() as game:
        game.load_state(town_state)
        count = game.read("wNumKeyItems")[0]
        assert FIELD_GUIDE in game.read("wKeyItems", count)


def shown_matches_buffers(game):
    """The BG map shows wTilemap and wAttrmap (nothing left behind by a push)."""
    m = game.gb.memory
    base = m[game.symbol("hBGMapAddress")[1] + 1] << 8 | m[game.symbol("hBGMapAddress")[1]]
    tiles = game.read_raw("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
    attrs = game.read_raw("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT)
    for y in range(SCREEN_HEIGHT):
        row = slice(y * SCREEN_WIDTH, (y + 1) * SCREEN_WIDTH)
        shown = base + y * BG_MAP_WIDTH
        assert bytes(m[0, shown:shown + SCREEN_WIDTH]) == bytes(tiles[row]), y
        assert bytes(m[1, shown:shown + SCREEN_WIDTH]) == bytes(attrs[row]), y


def cursor_attrs(game, cell):
    attrs = game.read_raw("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT)
    row, col = divmod(cell, 5)
    y, x = GRID_Y + CELL_H * row, CELL_W * col
    return {attrs[(y + r) * SCREEN_WIDTH + x + c] for r in range(CELL_H) for c in range(CELL_W)}


def visible_minis(game):
    oam = game.read_raw("wShadowOAM", 4 * CELLS * 2)
    return [oam[i:i + 4] for i in range(0, len(oam), 4) if oam[i]]


class Timer:
    """Frames (with the line) from the first hit of `start` to the next of `end`;
    the hits also go to game.hits."""

    def __init__(self, game, names):
        self.game, self.events = game, []
        for name in names:
            game.gb.hook_register(*game.symbol(name), self._hit, name)

    def _hit(self, name):
        self.game.hits.add(name)
        gb = self.game.gb
        self.events.append((name, gb.frame_count * 154 + gb.memory[0xFF44]))

    def span(self, start, end):
        begin = next(t for n, t in self.events if n == start)
        stop = next(t for n, t in self.events if n == end and t > begin)
        self.events.clear()
        return (stop - begin) / 154


@pytest.fixture(scope="module")
def guide_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        # clear weather, as the timings below were measured: town_state's is
        # random, and rain's sprites can cost a Select a frame
        game.write("wGroupWeather", b"\x00")
        game.write("wFieldWeather", b"\x00")
        game.tick(30)
        for slot, item in enumerate((FIELD_GUIDE, 0, 0, 0), 1):
            game.write(f"wRegisteredItemSlot{slot}", bytes((item,)))
        return game.save_state()


def test_select_opens_it_snappily(guide_state):
    with Game() as game:
        game.load_state(guide_state)
        timer = Timer(game, ("FieldGuide", "FieldGuide.loop", "Guide_HandleDPad",
                             "Guide_ShowMethod"))
        game.press("select", 2, 0)
        game.until(lambda: "FieldGuide.loop" in game.hits, limit=120, step=1)
        # was ~27 frames in the Field Guide this came from
        assert timer.span("FieldGuide", "FieldGuide.loop") < 4
        game.tick(4)

        counts = game.read("wGuideCounts", NUM_METHODS)
        first = next(m for m in range(NUM_METHODS) if counts[m])
        assert game.read("wGuideMethod")[0] == first
        assert game.read("wGuideCursor")[0] == 0
        assert len(visible_minis(game)) == 2 * counts[first]
        assert all(sprite[3] & VRAM_BANK_1 for sprite in visible_minis(game))
        assert cursor_attrs(game, 0) == {PAL_GUIDE_CURSOR}
        assert game.gb.memory[0xFF40] & LCDC_SPRITE_SIZE
        target = game.symbol("LCDDexGrid")[1]
        lo, hi = game.symbol("hFunctionTargetLo")[1], game.symbol("hFunctionTargetHi")[1]
        assert game.gb.memory[lo] | game.gb.memory[hi] << 8 == target
        hook = game.symbol("hVBlankHookFunction")[1]
        assert game.gb.memory[hook + 1] | game.gb.memory[hook + 2] << 8 == \
            game.symbol("FieldGuide_VBlankHook")[1]
        shown_matches_buffers(game)

        # the cursor: right along the row (was ~1.2 frames)
        if counts[first] > 1:
            game.press("right", 2, 6)
            assert timer.span("Guide_HandleDPad", "FieldGuide.loop") < 2
            assert game.read("wGuideCursor")[0] == 1
            assert cursor_attrs(game, 0) == {0} and cursor_attrs(game, 1) == {PAL_GUIDE_CURSOR}
            shown_matches_buffers(game)

        # Select: the next method with species (was ~13 frames)
        game.press("select", 2, 6)
        assert timer.span("Guide_ShowMethod", "FieldGuide.loop") < 3.5  # one hides the minis
        second = next(m for m in range(first + 1, NUM_METHODS) if counts[m])
        assert game.read("wGuideMethod")[0] == second
        assert game.read("wGuideCursor")[0] == 0
        assert len(visible_minis(game)) == 2 * counts[second]
        assert cursor_attrs(game, 1) == {0} and cursor_attrs(game, 0) == {PAL_GUIDE_CURSOR}
        shown_matches_buffers(game)

        # left on the first species: back to the previous method
        game.press("left", 2, 6)
        assert game.read("wGuideMethod")[0] == first

        # B: back to the map as it was
        game.hook("Guide_Close")
        game.press("b", 2, 30)
        assert "Guide_Close" in game.hits
        assert not game.gb.memory[0xFF40] & LCDC_SPRITE_SIZE
        assert game.gb.memory[game.symbol("hVBlankHookFunction")[1]] == 0
        assert game.gb.memory[lo] | game.gb.memory[hi] << 8 == game.symbol("LCDGeneric")[1]
        assert game.read("wMapGroup", 2) == bytes(NEW_BARK)


def set_dex(game, seen=(), caught=()):
    for name, species in (("wPokedexSeen", set(seen) | set(caught)), ("wPokedexCaught", caught)):
        flags = bytearray(DEX_FLAG_BYTES)
        for s in species:
            flags[(s - 1) >> 3] |= 1 << ((s - 1) & 7)
        game.write_raw(name, bytes(flags))


def method_species(game, method):
    counts = game.call("Guide_BuildLists", reads=[("wGuideCounts", NUM_METHODS)])["wGuideCounts"]
    entries = game.read_raw("wGuideEntries", NUM_METHODS * CELLS * 2)
    return [word(entries, 2 * (CELLS * method + i)) for i in range(counts[method])]


def open_guide(game, method=None):
    game.hook("FieldGuide.loop")
    game.hits.discard("FieldGuide.loop")
    game.press("select", 2, 0)
    game.until(lambda: "FieldGuide.loop" in game.hits, limit=120, step=1)
    game.tick(2)
    while method is not None and game.read("wGuideMethod")[0] != method:
        game.press("select", 2, 6)


GRAY = (14 | 14 << 5 | 14 << 10).to_bytes(2, "little") * 2


def test_minis_colours_from_the_start(guide_state):
    # regression: an unseen mini's palette kept the outline colour palette 5
    # held before (the overworld's), so the top row's silhouettes showed
    # wrong until a tab change
    with Game() as game:
        game.load_state(guide_state)
        species = method_species(game, GUIDE_FISH)
        assert len(species) >= 3
        set_dex(game, seen=species[1:2], caught=species[:1])
        bank, pals = game.symbol("wOBPals1")
        game.gb.memory[bank, pals + 5 * 8:pals + 6 * 8] = [0x5A] * 8  # left by the map
        # open straight onto fishing, as the first method with species
        game.gb.hook_register(
            *game.symbol("Guide_InitScreen"),
            lambda _: game.write_raw("wGuideCounts", bytes((0, 0, len(species), 0, 0))), None)
        open_guide(game)
        assert game.read("wGuideMethod")[0] == GUIDE_FISH
        lcd = game.read_raw("wDexGridLCDPals", 4 * CELLS)
        first_c, seen_c, unseen_c = lcd[0:4], lcd[4:8], lcd[8:12]
        assert unseen_c == GRAY and GRAY not in (first_c, seen_c)
        # the top row's palettes are the whole OBJ palettes 0-4, black outlined
        obpals = game.read_raw("wOBPals2", 8 * 5)
        assert obpals[2:6] == first_c and obpals[8 + 2:8 + 6] == seen_c
        assert obpals[16 + 2:16 + 6] == unseen_c
        assert all(obpals[8 * i + 6:8 * i + 8] == b"\x00\x00" for i in range(len(species[:5])))
        # the silhouette: no pixel in colour 1, so colours 1 and 2 show as one
        tile = bytes(game.gb.memory[1, 0x8000 + 2 * 64:0x8000 + 3 * 64])
        assert any(tile)
        assert all(tile[i] & ~tile[i + 1] & 0xFF == 0 for i in range(0, 64, 2))


def test_seen_and_caught_look_the_same(guide_state):
    colours = []
    for first_caught in (False, True):
        with Game() as game:
            game.load_state(guide_state)
            species = method_species(game, GUIDE_FISH)
            if first_caught:
                set_dex(game, caught=species[:1])
            else:
                set_dex(game, seen=species[:1])
            open_guide(game, GUIDE_FISH)
            colours.append(game.read_raw("wDexGridLCDPals", 4))
    assert colours[0] == colours[1] != GRAY


def slot_chances(game, table, count):
    bank, address = game.symbol(table)
    cumulative = list(rom(game, bank, address, 2 * count)[::2])
    return [c - p for c, p in zip(cumulative, [0] + cumulative)]


def fish_rods(game, group):
    """Each rod's slots: (chance byte, day species, night species)."""
    bank, address = game.symbol("FishGroups")
    entry = rom(game, bank, address + 7 * (group - 1), 7)
    time_bank, times = game.symbol("TimeFishGroups")
    rods = []
    for rod in range(3):
        pointer, slots = word(entry, 1 + 2 * rod), []
        while True:
            slot = rom(game, bank, pointer, 4)
            species = word(slot, 1)
            if species:
                slots.append((slot[0], species, species))
            else:
                pair = rom(game, time_bank, times + 6 * slot[3], 6)
                slots.append((slot[0], word(pair, 0), word(pair, 3)))
            pointer += 4
            if slot[0] == 0xFF:
                break
        rods.append(slots)
    return rods


def expected_chances(game, method, group, number, species, time):
    """(chances by time or by rod, chance now, times met)"""
    if method == GUIDE_GRASS:
        entry = map_entry(game, "JohtoGrassWildMons", GRASS_LENGTH, group, number)
        probs = slot_chances(game, "GrassMonProbTable", 7)
        by_time = [sum(p for s, p in enumerate(probs) if word(entry, 5 + 3 * (7 * t + s) + 1) == species)
                   for t in range(3)]
        now = by_time[time] if time != EVE_F else \
            (by_time[DAY_F] * 154 + by_time[NITE_F] * 102 + 128) >> 8
        return by_time, now, sum(1 << t for t in range(3) if by_time[t])
    if method == GUIDE_SURF:
        entry = map_entry(game, "JohtoWaterWildMons", WATER_LENGTH, group, number)
        probs = slot_chances(game, "WaterMonProbTable", 3)
        return None, sum(p for s, p in enumerate(probs) if word(entry, 3 + 3 * s + 1) == species), ANY_TIME
    if method == GUIDE_FISH:
        fish = game.call("GetFishingGroup", writes={"wMapGroup": [group], "wMapNumber": [number]})["A"]
        by_rod, times = [], 0
        for slots in fish_rods(game, fish):
            total, previous = 0, -1
            for chance, day, night in slots:
                times |= (MORN | DAY if day == species else 0) | (NITE if night == species else 0)
                if (day if time < NITE_F else night) == species:
                    total += chance - previous
                previous = chance
            by_rod.append(100 if total >= 256 else (total * 100 + 128) >> 8)
        return by_rod, None, times
    maps, sets = {GUIDE_TREE: ("TreeMonMaps", "TreeMons"), GUIDE_ROCK: ("RockMonMaps", "RockSmashMons")}[method]
    bank, address = game.symbol(maps)
    while (entry := rom(game, bank, address, 3))[:2] != bytes((group, number)):
        address += 3
    bank, table = game.symbol(sets)
    pointer, now = word(rom(game, bank, table + 2 * entry[2], 2), 0), 0
    while (slot := rom(game, bank, pointer, 4))[0] != 0xFF:
        now += slot[0] if word(slot, 1) == species else 0
        pointer += 4
    return None, now, ANY_TIME


CHANCE_ROUTINES = ("Guide_GrassChances", "Guide_SurfChances", "Guide_FishChances",
                   "Guide_TreeChances", "Guide_RockChances")


@pytest.mark.parametrize("time", (MORN_F, NITE_F, EVE_F), ids=("morn", "nite", "eve"))
def test_chances_match_the_wild_tables(town_state, time):
    with Game() as game:
        game.load_state(town_state)
        checked = 0
        for group, number in wild_maps(game):
            lists = built_lists(game, group, number)
            for method, species_list in enumerate(lists):
                for species in species_list:
                    state = {"wMapGroup": [group], "wMapNumber": [number], "wTimeOfDay": [time],
                             "wGuideNow": [0], "wGuideTimes": [0]}
                    regs = game.call(CHANCE_ROUTINES[method], writes=state, raw_writes={
                        "wGuideSpecies": species.to_bytes(2, "little")},
                        reads=[("wGuideChance", 3), ("wGuideNow", 1), ("wGuideTimes", 1)])
                    chances, now, times = expected_chances(game, method, group, number, species, time)
                    where = (group, number, method, species)
                    assert regs["wGuideTimes"][0] == times, where
                    if method == GUIDE_FISH:
                        assert list(regs["wGuideChance"]) == chances, where
                    else:
                        assert regs["wGuideNow"][0] == now, where
                        assert 0 < now <= 100 or method == GUIDE_GRASS, where
                    if method == GUIDE_GRASS:
                        assert list(regs["wGuideChance"]) == chances, where
                    checked += 1
        assert checked > 300


INFO_W, INFO_TILES = 18, 54  # the info box: 3 rows of 18 tiles (VRAM bank 1, from $9000)
INFO_VRAM = 0x9000
DIGIT_0, SLASH, PERCENT, SPACE, TERMINATOR = 0xF6, 0xF3, 0xC9, 0x7F, 0x50
ROD_W = 48


def rom_string(game, name):
    bank, address = game.symbol(name)
    data = rom(game, bank, address, 16)
    return data[:data.index(TERMINATOR)]


def number(value):
    return bytes(DIGIT_0 + int(c) for c in str(value))


class VWF:
    """The VWF font from the ROM, drawn as PlaceVWFString does (colour 3, each
    glyph's 8 columns ORed in, the next one its width on)."""

    def __init__(self, game):
        bank, widths = game.symbol("VWFWidths")
        self.widths = rom(game, bank, widths, 0x100 - SPACE)
        bank, gfx = game.symbol("VWFCharacterGFX")
        self.gfx = rom(game, bank, gfx, 8 * (0x100 - SPACE))

    def length(self, text):
        return sum(self.widths[c - SPACE] for c in text)

    def draw(self, canvas, row, x, text):
        for c in text:
            for y, bits in enumerate(self.gfx[8 * (c - SPACE):8 * (c - SPACE + 1)]):
                for col in range(8):
                    if bits & 0x80 >> col:
                        tile = row * INFO_W + (x + col) // 8
                        bit = 0x80 >> (x + col) % 8
                        canvas[16 * tile + 2 * y] |= bit
                        canvas[16 * tile + 2 * y + 1] |= bit
            x += self.widths[c - SPACE]


def shown_info(game):
    return bytes(game.gb.memory[1, INFO_VRAM:INFO_VRAM + 16 * INFO_TILES])


def expected_fish_info(game, vwf, name, caught, total):
    """The info box of the selected fish: name and caught/total; each rod's chance;
    the times it bites."""
    canvas = bytearray(16 * INFO_TILES)
    vwf.draw(canvas, 0, 0, name)
    count = number(caught) + bytes((SLASH,)) + number(total)
    vwf.draw(canvas, 0, 8 * INFO_W - vwf.length(count), count)
    chances = game.read("wGuideChance", 3)
    for rod, label in enumerate(("OldText", "GoodText", "SuperText")):
        chance = number(chances[rod]) + bytes((PERCENT,)) if chances[rod] else dashes(game) * 2
        vwf.draw(canvas, 1, ROD_W * rod, rom_string(game, f"Guide_DrawInfo.{label}") + bytes((SPACE,)) + chance)
    times = game.read("wGuideTimes")[0]
    if times == ANY_TIME:
        when = rom_string(game, "Guide_DrawInfo.AnyTimeText")
    else:
        when = bytes((SPACE,)).join(rom_string(game, f"Guide_DrawInfo.{label}")
                                     for bit, label in ((MORN, "MornText"), (DAY, "DayText"), (NITE, "NiteText"))
                                     if times & bit)
    vwf.draw(canvas, 2, 0, when)
    return bytes(canvas)


def dashes(game):
    bank, address = game.symbol("Guide_PercentText.none")
    return rom(game, bank, address + 1, 1)  # ld a, "-"


def mon_name(game, species):
    bank, table = game.symbol("PokemonNames")
    entry = rom(game, bank, table + 10 * (species - 1), 10)
    return entry.split(bytes((TERMINATOR,)))[0]


def test_info_box_count_and_cry(guide_state):
    with Game() as game:
        game.load_state(guide_state)
        species = method_species(game, GUIDE_FISH)
        set_dex(game, seen=species[1:2], caught=species[:1])
        open_guide(game, GUIDE_FISH)
        vwf = VWF(game)
        # the box's rows: its own tiles, in VRAM bank 1
        tiles = game.read_raw("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
        attrs = game.read_raw("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT)
        for row in range(3):
            at = (INFO_Y + row) * SCREEN_WIDTH + 1
            assert list(tiles[at:at + INFO_W]) == list(range(INFO_W * row, INFO_W * (row + 1)))
            assert all(a & VRAM_BANK_1 for a in attrs[at:at + INFO_W])
        shown_matches_buffers(game)
        # the name, caught/total at the right, "Old 85%  Good 35%  Super --", the times
        first = shown_info(game)
        assert first == expected_fish_info(game, vwf, mon_name(game, species[0]), 1, len(species))

        # A: the cry of a seen species, by its index (the PokemonCries row)
        cries = []
        game.gb.hook_register(*game.symbol("PlayCry"),
                              lambda _: cries.append(game.gb.register_file.D << 8
                                                     | game.gb.register_file.E), None)
        game.press("a", 2, 10)
        assert cries == [species[0] - 1]
        game.press("right", 2, 6)
        assert shown_info(game) == expected_fish_info(game, vwf, mon_name(game, species[1]), 1, len(species))
        game.press("a", 2, 10)
        assert cries == [species[0] - 1, species[1] - 1]
        # never seen: "?????", and no cry
        game.press("right", 2, 6)
        assert shown_info(game) == expected_fish_info(
            game, vwf, rom_string(game, "Guide_DrawInfo.Unseen"), 1, len(species))
        game.press("a", 2, 10)
        assert len(cries) == 2


def lcd_lines(game, frames=3):
    """The lines LCDDexGrid sets a palette on in a frame, and the line it ends on."""
    writes = []
    game.gb.hook_register(*game.symbol("LCDDexGrid.store"),
                          lambda _: writes.append((game.gb.memory[0xFF44], game.gb.register_file.A)),
                          None)
    game.tick(frames)
    game.gb.hook_deregister(*game.symbol("LCDDexGrid.store"))
    frame = writes[-10:]
    return [line for line, _ in frame], frame[-1][1]


def in_rows(lines, firsts):
    # five palettes a row, each on its line or a few later (DEXGRID_LCD_SLACK)
    return all(first + i <= line <= first + i + 4
               for (first, i), line in zip([(y, i) for y in firsts for i in range(5)], lines))


def test_lcd_rows_stop_after_the_grid(guide_state):
    # LCDDexGrid stops at the end of the palettes, wherever the grid starts:
    # the Field Guide's is higher than the grid Pokedex's
    with Game() as game:
        game.load_state(guide_state)
        species = method_species(game, GUIDE_FISH)
        assert len(species) > 5
        open_guide(game, GUIDE_FISH)
        lines, last = lcd_lines(game)
        assert len(lines) == 10 and in_rows(lines, GRID_LINES), lines
        assert last == IDLE_LINE

    from test_dex_options import select_start_menu_item
    with Game() as game:
        game.load_state(guide_state)
        game.press("start", 2, 40)
        select_start_menu_item(game, STARTMENUITEM_POKEDEX)
        game.press("a", 2, 120)
        lines, last = lcd_lines(game)
        assert len(lines) == 10 and in_rows(lines, DEX_GRID_LINES), lines
        assert last == IDLE_LINE


# the info box's GDMA (interrupts off for its lines) starts where it delays
# neither the grid's palettes nor VBlank: before the second row's palettes
# (34 = 56 - 18 lines - 4 of slack), after the grid's, or in VBlank
SEND_LINES = ((0, 34), (90, 122), (144, 153))


def test_info_sent_between_palette_lines(guide_state):
    with Game() as game:
        game.load_state(guide_state)
        species = method_species(game, GUIDE_FISH)
        set_dex(game, seen=species)
        open_guide(game, GUIDE_FISH)
        lines = []
        game.gb.hook_register(*game.symbol("Guide_SendInfo.send"),
                              lambda _: lines.append(game.gb.memory[0xFF44]), None)
        for button in ("right", "right", "down", "left", "select", "right", "select"):
            game.press(button, 2, 6)
        assert len(lines) >= 6
        assert all(any(lo <= line <= hi for lo, hi in SEND_LINES) for line in lines), lines


def test_empty_map(guide_state):
    with Game() as game:
        game.load_state(guide_state)
        game.gb.hook_register(*game.symbol("Guide_InitScreen"),
                              lambda _: game.write_raw("wGuideCounts", bytes(NUM_METHODS)), None)
        game.hook("FieldGuide.loop")
        game.press("select", 2, 0)
        game.until(lambda: "FieldGuide.loop" in game.hits, limit=120, step=1)
        game.tick(4)
        assert game.read("wGuideMethod")[0] == 0
        assert not visible_minis(game)
        assert cursor_attrs(game, 0) == {0}
        tiles = game.read_raw("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
        assert set(tiles[EMPTY_Y * SCREEN_WIDTH:(EMPTY_Y + 1) * SCREEN_WIDTH]) != {0x7F}  # "No wild #mon"
        assert not any(shown_info(game))  # a blank info box
        shown_matches_buffers(game)
        for button in ("select", "right", "left", "down"):
            game.press(button, 2, 6)
            assert game.read("wGuideMethod")[0] == 0
        game.hook("Guide_Close")
        game.press("b", 2, 30)
        assert "Guide_Close" in game.hits


def test_indoor_map_has_no_lists(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert built_lists(game, *ELMS_LAB) == [[]] * NUM_METHODS


def test_use_from_the_pack(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wNumKeyItems", b"\x01")
        game.write("wKeyItems", bytes((FIELD_GUIDE, 0xFF)))
        game.write("wLastPocket", bytes((KEY_ITEM_POCKET,)))
        game.write("wKeyItemsPocketCursor", b"\x00")
        game.write("wKeyItemsPocketScrollPosition", b"\x00")
        game.press("start", 2, 60)
        move_to_entry(game, STARTMENUITEM_PACK)
        game.press("a", 2, 150)
        assert game.read("wCurPocket")[0] == KEY_ITEM_POCKET
        game.hook("FieldGuide.loop")
        for _ in range(3):  # the item, then its Use entry
            if "FieldGuide.loop" in game.hits:
                break
            game.press("a", 2, 60)
        assert "FieldGuide.loop" in game.hits
        game.hook("Pack_InitColors")
        game.press("b", 2, 90)
        assert "Pack_InitColors" in game.hits  # back in the Pack
        assert game.read("wCurPocket")[0] == KEY_ITEM_POCKET
        assert not game.gb.memory[0xFF40] & LCDC_SPRITE_SIZE
