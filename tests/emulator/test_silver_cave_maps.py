"""Silver Cave: the ported floors, the two mountainsides and the snowy summit.

Static checks read the map sources: each layout's size matches its map
constant, every block is in its tileset, every warp sits on a warp tile and
leads to a warp that leads back, and no object or hidden item is in a wall.
The emulator checks warp onto each new map and check its tileset, the forced
snow and the snow palette on Upper Mountainside (and neither below it).
SILVER_CAVE_SHOTS=<folder> saves a screenshot of each map.
"""

import os
import re
from pathlib import Path

import pytest

from battle_setup import queue_warp
from harness import Game
from opening import reach_town

ROOT = Path(__file__).resolve().parents[2]
AREA = ROOT / "maps/areas/SilverCave"

# map: (layout name, tileset)
MAPS = {
    "SILVER_CAVE_ROOM_1": ("SilverCaveRoom1", "dark_cave"),
    "SILVER_CAVE_ROOM_2": ("SilverCaveRoom2", "cave"),
    "SILVER_CAVE_ROOM_3": ("SilverCaveRoom3", "cave"),
    "SILVER_CAVE_ITEM_ROOMS": ("SilverCaveItemRooms", "cave"),
    "SILVER_CAVE_LOWER_MOUNTAINSIDE": ("SilverCaveLowerMountainSide", "mountainside"),
    "SILVER_CAVE_UPPER_MOUNTAINSIDE": ("SilverCaveUpperMountainSide", "mountainside"),
}
TILESET_MOUNTAINSIDE = 0x23
WEATHER_SNOW = 4


def map_constants():
    """map name -> (group, number, width, height)"""
    out, group, number = {}, 0, 0
    for line in (ROOT / "constants/map_constants.asm").read_text().splitlines():
        if re.match(r"\s*newgroup\b", line):
            group += 1
            number = 0
        m = re.match(r"\s*map_const (\w+),\s*(\d+),\s*(\d+)", line)
        if m:
            number += 1
            out[m.group(1)] = (group, number, int(m.group(2)), int(m.group(3)))
    return out


def collision_values():
    text = (ROOT / "constants/collision_constants.asm").read_text()
    return {name: int(value, 16) for name, value in re.findall(r"DEF COLL_(\w+)\s+EQU \$(\w+)", text)}


def collisions(tileset):
    values = collision_values()
    text = (ROOT / f"data/tilesets/{tileset}_collision.asm").read_text()
    return [[values[n.strip()] for n in m.split(",")] for m in re.findall(r"tilecoll ([^;\n]+)", text)]


def events(name):
    text = (AREA / f"asm/{name}.asm").read_text()
    warps = [(int(x), int(y), dest, int(n)) for x, y, dest, n in
             re.findall(r"warp_event\s+(\d+),\s*(\d+),\s*(\w+),\s*(\d+)", text)]
    things = [(int(x), int(y)) for x, y in
              re.findall(r"(?:object|chanseyheal|porygonpc)_event\s+(\d+),\s*(\d+)", text)]
    return warps, things


def hidden_items(name):
    text = (AREA / f"asm/{name}.asm").read_text()
    return [(int(x), int(y)) for x, y in re.findall(r"bg_event\s+(\d+),\s*(\d+),\s*BGEVENT_ITEM", text)]


def collision_at(name, tileset, width, x, y):
    blocks = (AREA / f"ablk/{name}.ablk").read_bytes()
    block = blocks[(y // 2) * width + x // 2]
    return collisions(tileset)[block][(y % 2) * 2 + x % 2]


CONSTS = map_constants()


@pytest.mark.parametrize("map_name", MAPS)
def test_layout_fits_its_size_and_tileset(map_name):
    name, tileset = MAPS[map_name]
    _, _, width, height = CONSTS[map_name]
    blocks = (AREA / f"ablk/{name}.ablk").read_bytes()
    assert len(blocks) == width * height
    assert max(blocks) < len(collisions(tileset))
    meta = (ROOT / f"data/tilesets/{tileset}_metatiles.bin").read_bytes()
    attr_name = "cave" if tileset == "dark_cave" else tileset
    attrs = (ROOT / f"data/tilesets/{attr_name}_attributes.bin").read_bytes()
    assert len(meta) == len(attrs) == 16 * len(collisions(tileset))


def test_cave_tilesets_share_one_metatile_list():
    # cave and dark_cave share cave_attributes.bin, so their lists must stay in step
    assert (ROOT / "data/tilesets/cave_metatiles.bin").read_bytes() == \
        (ROOT / "data/tilesets/dark_cave_metatiles.bin").read_bytes()
    assert collisions("cave") == collisions("dark_cave")


@pytest.mark.parametrize("map_name", MAPS)
def test_warps_sit_on_warp_tiles_and_lead_back(map_name):
    name, tileset = MAPS[map_name]
    width = CONSTS[map_name][2]
    warps, _ = events(name)
    assert warps
    for index, (x, y, dest, dest_index) in enumerate(warps, 1):
        coll = collision_at(name, tileset, width, x, y)
        assert coll == 0x60 or coll & 0xf0 == 0x70, (map_name, x, y, hex(coll))
        if dest in MAPS:
            back = events(MAPS[dest][0])[0][dest_index - 1]
            assert (back[2], back[3]) == (map_name, index), (map_name, index, dest)


@pytest.mark.parametrize("map_name", MAPS)
def test_objects_are_not_in_walls(map_name):
    name, tileset = MAPS[map_name]
    _, _, width, height = CONSTS[map_name]
    for x, y in events(name)[1]:
        assert x < width * 2 and y < height * 2
        assert collision_at(name, tileset, width, x, y) != 0x07, (map_name, x, y)


def test_hidden_items_kept_their_spots():
    # Moved down with the taller layouts. Two sit inside rocks, as in the
    # original layouts; the other is on the floor.
    expected = {
        "SILVER_CAVE_ROOM_1": {(16, 33): 0x07, (17, 22): 0x00},
        "SILVER_CAVE_ROOM_2": {(14, 37): 0x07},
    }
    for map_name, spots in expected.items():
        name, tileset = MAPS[map_name]
        width = CONSTS[map_name][2]
        assert set(hidden_items(name)) == set(spots)
        for (x, y), coll in spots.items():
            assert collision_at(name, tileset, width, x, y) == coll, (map_name, x, y)


def test_mountainsides_have_no_objects():
    for map_name in ("SILVER_CAVE_LOWER_MOUNTAINSIDE", "SILVER_CAVE_UPPER_MOUNTAINSIDE"):
        assert events(MAPS[map_name][0])[1] == []


def test_mountainside_grass_has_encounters():
    grass = (ROOT / "data/wild/johto_grass.asm").read_text()
    tall_grass = collision_values()["TALL_GRASS"]
    for map_name in ("SILVER_CAVE_LOWER_MOUNTAINSIDE", "SILVER_CAVE_UPPER_MOUNTAINSIDE"):
        name, tileset = MAPS[map_name]
        blocks = (AREA / f"ablk/{name}.ablk").read_bytes()
        assert any(tall_grass in collisions(tileset)[b] for b in blocks)
        table = re.search(rf"def_grass_wildmons {map_name}\n(.*?)end_grass_wildmons", grass, re.S)
        assert table, map_name
        assert len(re.findall(r"wildmon \d+, \w+", table.group(1))) == 21


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


def visit(game, map_name, x, y):
    group, number = CONSTS[map_name][:2]
    queue_warp(game, group, number, x, y)
    game.until(lambda: game.read("wMapGroup", 2) == bytes((group, number)), limit=4000)
    game.tick(120)
    shots = os.environ.get("SILVER_CAVE_SHOTS")
    if shots:
        game.screenshot(Path(shots) / f"{map_name.lower()}.png")


@pytest.mark.parametrize("map_name,x,y", [
    ("SILVER_CAVE_ROOM_1", 9, 4),
    ("SILVER_CAVE_ROOM_2", 15, 2),
    ("SILVER_CAVE_ROOM_3", 9, 32),
    ("SILVER_CAVE_ITEM_ROOMS", 9, 30),
    ("SILVER_CAVE_LOWER_MOUNTAINSIDE", 5, 6),
])
def test_ported_maps_load_without_forced_snow(town, map_name, x, y):
    game, snapshot = town
    game.load_state(snapshot)
    game.hook("LoadMountainSideSnowPalette")
    game.hits.clear()
    visit(game, map_name, x, y)
    assert "LoadMountainSideSnowPalette" not in game.hits
    assert game.read("wFieldWeather")[0] != WEATHER_SNOW
    if map_name == "SILVER_CAVE_LOWER_MOUNTAINSIDE":
        assert game.read("wMapTileset")[0] == TILESET_MOUNTAINSIDE


def test_upper_mountainside_is_always_snowy(town):
    game, snapshot = town
    for _ in range(3):
        game.load_state(snapshot)
        game.hook("LoadMountainSideSnowPalette")
        game.hits.clear()
        visit(game, "SILVER_CAVE_UPPER_MOUNTAINSIDE", 9, 18)
        assert game.read("wMapTileset")[0] == TILESET_MOUNTAINSIDE
        assert game.read("wFieldWeather")[0] == WEATHER_SNOW
        assert "LoadMountainSideSnowPalette" in game.hits
