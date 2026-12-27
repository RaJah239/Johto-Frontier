"""The Field Guide key item: wild Pokemon lists by method, its screen, its speed."""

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
GRID_Y, CELL_W, CELL_H = 8, 4, 3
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
        assert timer.span("Guide_ShowMethod", "FieldGuide.loop") < 3  # one hides the minis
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


def test_minis_colours(guide_state):
    # caught: own colours; seen only: faded; never seen: a gray silhouette
    with Game() as game:
        game.load_state(guide_state)
        counts = game.call("Guide_BuildLists", reads=[("wGuideCounts", NUM_METHODS)])["wGuideCounts"]
        entries = game.read_raw("wGuideEntries", NUM_METHODS * CELLS * 2)
        species = [word(entries, 2 * (CELLS * GUIDE_FISH + i)) for i in range(counts[GUIDE_FISH])]
        assert len(species) >= 3
        seen = bytearray(DEX_FLAG_BYTES)
        caught = bytearray(DEX_FLAG_BYTES)
        # the first species caught, the second seen, the third never seen
        for s, array in ((species[0], seen), (species[0], caught), (species[1], seen)):
            array[(s - 1) >> 3] |= 1 << ((s - 1) & 7)
        game.write_raw("wPokedexSeen", bytes(seen))
        game.write_raw("wPokedexCaught", bytes(caught))

        game.hook("Guide_ShowMethod")
        game.press("select", 2, 0)
        game.until(lambda: "Guide_ShowMethod" in game.hits, limit=120, step=1)
        game.tick(10)
        while game.read("wGuideMethod")[0] != GUIDE_FISH:
            game.press("select", 2, 10)
        lcd = game.read_raw("wDexGridLCDPals", 4 * CELLS)
        caught_c, seen_c, unseen_c = lcd[0:4], lcd[4:8], lcd[8:12]
        assert len({caught_c, seen_c, unseen_c}) == 3
        assert unseen_c == (14 | 14 << 5 | 14 << 10).to_bytes(2, "little") * 2
        # the top row's palettes are the whole OBJ palettes 0-4, black outlined
        obpals = game.read_raw("wOBPals2", 8 * 5)
        assert obpals[2:6] == caught_c and obpals[8 + 2:8 + 6] == seen_c
        assert all(obpals[8 * i + 6:8 * i + 8] == b"\x00\x00" for i in range(5))
        # the silhouette: no pixel in colour 1, so colours 1 and 2 show as one
        tile = bytes(game.gb.memory[1, 0x8000 + 2 * 64:0x8000 + 3 * 64])
        assert any(tile)
        assert all(tile[i] & ~tile[i + 1] & 0xFF == 0 for i in range(0, 64, 2))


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
        assert set(tiles[11 * SCREEN_WIDTH:12 * SCREEN_WIDTH]) != {0x7F}  # "No wild #mon"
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
