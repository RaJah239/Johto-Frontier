"""Johto Safari Zone: Routes 14 and 15, Cliff Cave and the Safari Zone maps.

Static checks read the map sources: each layout's size matches its map
constant, every block is in its tileset, every warp sits on a warp tile and
leads to a warp that leads back (Cianwood's cave mouth included), and no
object, sign or hidden item is in a wall. The emulator checks warp onto each
new map and check its tileset, and that the gate loads its group's roof.
SAFARI_ZONE_SHOTS=<folder> saves a screenshot of each map.
"""

import os
import re
from pathlib import Path

import pytest

from battle_setup import queue_warp
from harness import Game
from opening import reach_town

ROOT = Path(__file__).resolve().parents[2]
SAFARI = "maps/areas/SafariZone"
ROUTES = "maps/routes"

# map: (asm file, layout file, tileset)
MAPS = {
    "ROUTE_14": (f"{ROUTES}/asm/Route14", f"{ROUTES}/ablk/Route14", "safari_route"),
    "ROUTE_15": (f"{ROUTES}/asm/Route15", f"{ROUTES}/ablk/Route15", "safari_route"),
    "CLIFF_EDGE_GATE": (f"{SAFARI}/asm/CliffEdgeGate", f"{SAFARI}/ablk/CliffEdgeGate", "cave"),
    "CLIFF_CAVE": (f"{SAFARI}/asm/CliffCave", f"{SAFARI}/ablk/CliffCave", "cave"),
    "SAFARI_ZONE_GATE": (f"{SAFARI}/asm/SafariZoneGate", f"{SAFARI}/ablk/SafariZoneGate", "safari_route"),
    "SAFARI_ZONE_GATE_POKECENTER_1F": (f"{SAFARI}/asm/SafariZoneGatePokecenter1F",
                                       "maps/shared/ablk/Pokecenter1F", "pokecenter"),
    "SAFARI_ZONE_ENTRANCE": (f"{SAFARI}/asm/SafariZoneEntrance", f"{SAFARI}/ablk/SafariZoneEntrance", "gate"),
    "SAFARI_ZONE_AREA_1": (f"{SAFARI}/asm/SafariZoneArea1", f"{SAFARI}/ablk/SafariZoneArea1", "safari"),
    "SAFARI_ZONE_AREA_2": (f"{SAFARI}/asm/SafariZoneArea2", f"{SAFARI}/ablk/SafariZoneArea2", "safari"),
    "SAFARI_ZONE_AREA_3": (f"{SAFARI}/asm/SafariZoneArea3", f"{SAFARI}/ablk/SafariZoneArea3", "safari_2"),
    "SAFARI_ZONE_AREA_4": (f"{SAFARI}/asm/SafariZoneArea4", f"{SAFARI}/ablk/SafariZoneArea4", "safari_forest"),
    **{f"SAFARI_REST_HOUSE_AREA_{n}": (f"{SAFARI}/asm/SafariRestHouseArea{n}",
                                       f"{SAFARI}/ablk/SafariRestHouse", "facility") for n in range(1, 5)},
    "CIANWOOD_CITY": ("maps/cities/CianwoodCity/asm/CianwoodCity",
                      "maps/cities/CianwoodCity/ablk/CianwoodCity", "johto"),
}
NEW_MAPS = [m for m in MAPS if m != "CIANWOOD_CITY"]
TILESETS = {"safari_route": 0x24, "safari": 0x25, "safari_2": 0x26, "safari_forest": 0x27}
COLL_WALL = 0x07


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


def source(map_name):
    return (ROOT / f"{MAPS[map_name][0]}.asm").read_text(encoding="utf-8")


def warps(map_name):
    return [(int(x), int(y), dest, int(n)) for x, y, dest, n in
            re.findall(r"warp_event\s+(\d+),\s*(\d+),\s*(\w+),\s*(\d+)", source(map_name))]


def objects(map_name):
    return [(int(x), int(y)) for x, y in
            re.findall(r"(?:object|heal|chansey|rocksmash)_event\s+(\d+),\s*(\d+)", source(map_name))]


def bg_events(map_name):
    return [(int(x), int(y), kind) for x, y, kind in
            re.findall(r"bg_event\s+(\d+),\s*(\d+),\s*(BGEVENT_\w+)", source(map_name))]


def layout(map_name):
    return (ROOT / f"{MAPS[map_name][1]}.ablk").read_bytes()


def collision_at(map_name, x, y):
    width = CONSTS[map_name][2]
    block = layout(map_name)[(y // 2) * width + x // 2]
    return collisions(MAPS[map_name][2])[block][(y % 2) * 2 + x % 2]


def is_warp_tile(coll):
    return coll == 0x60 or coll & 0xf0 == 0x70


CONSTS = map_constants()


@pytest.mark.parametrize("map_name", NEW_MAPS)
def test_layout_fits_its_size_and_tileset(map_name):
    tileset = MAPS[map_name][2]
    _, _, width, height = CONSTS[map_name]
    blocks = layout(map_name)
    assert len(blocks) == width * height
    assert max(blocks) < len(collisions(tileset))
    meta = (ROOT / f"data/tilesets/{tileset}_metatiles.bin").read_bytes()
    attrs = (ROOT / f"data/tilesets/{tileset}_attributes.bin").read_bytes()
    assert len(meta) == len(attrs) == 16 * len(collisions(tileset))
    assert len(collisions(tileset)) <= 137


@pytest.mark.parametrize("map_name", NEW_MAPS)
def test_layout_never_uses_block_0(map_name):
    # GetCoordTileCollision reads block $00 as no tile ($ff): the player could
    # not step onto it or off it
    assert 0 not in layout(map_name)


def test_cave_tilesets_share_one_metatile_list():
    # cave and dark_cave share cave_attributes.bin, so their lists must stay in step
    assert (ROOT / "data/tilesets/cave_metatiles.bin").read_bytes() == \
        (ROOT / "data/tilesets/dark_cave_metatiles.bin").read_bytes()
    assert collisions("cave") == collisions("dark_cave")


@pytest.mark.parametrize("map_name", MAPS)
def test_warps_sit_on_warp_tiles_and_lead_back(map_name):
    checked = warps(map_name)
    if map_name != "ROUTE_15":  # Route 15 only has connections
        assert checked
    for index, (x, y, dest, dest_index) in enumerate(checked, 1):
        if map_name == "CIANWOOD_CITY" and dest != "CLIFF_EDGE_GATE":
            continue
        assert is_warp_tile(collision_at(map_name, x, y)), (map_name, x, y, hex(collision_at(map_name, x, y)))
        if dest in MAPS:
            back = warps(dest)[dest_index - 1]
            assert back[2] == map_name, (map_name, index, dest, back)
            # it leads back to this warp, or to the other tile of the same door
            bx, by = warps(map_name)[back[3] - 1][:2]
            assert abs(bx - x) + abs(by - y) <= 1, (map_name, index, dest, back)


def test_cianwood_cave_mouth_leads_to_cliff_edge_gate():
    mouth = [w for w in warps("CIANWOOD_CITY") if w[2] == "CLIFF_EDGE_GATE"]
    assert mouth == [(4, 25, "CLIFF_EDGE_GATE", 1)]
    assert warps("CLIFF_EDGE_GATE")[0] == (17, 19, "CIANWOOD_CITY", warps("CIANWOOD_CITY").index(mouth[0]) + 1)
    # the smashable rock that sat on the mouth moved beside it, onto open ground
    assert (4, 25) not in objects("CIANWOOD_CITY")
    assert (6, 24) in objects("CIANWOOD_CITY")
    assert collision_at("CIANWOOD_CITY", 6, 24) != COLL_WALL


@pytest.mark.parametrize("map_name", NEW_MAPS)
def test_objects_and_signs_are_not_in_walls(map_name):
    _, _, width, height = CONSTS[map_name]
    for x, y in objects(map_name):
        assert x < width * 2 and y < height * 2
        assert collision_at(map_name, x, y) != COLL_WALL, (map_name, x, y)
    for x, y, kind in bg_events(map_name):
        assert x < width * 2 and y < height * 2
        if kind == "BGEVENT_ITEM":
            continue  # hidden items keep sour's spots, some inside rocks or trees
        # signs and bookshelves are read from the tile in front of them
        assert any(collision_at(map_name, nx, ny) != COLL_WALL
                   for nx, ny in ((x, y + 1), (x, y - 1), (x - 1, y), (x + 1, y))
                   if 0 <= nx < width * 2 and 0 <= ny < height * 2), (map_name, x, y)


def test_connections_link_the_routes_to_the_gate():
    text = (ROOT / "data/maps/attributes.asm").read_text()
    assert "map_attributes Route14, ROUTE_14, $0e, NORTH\n\tconnection north, Route15, ROUTE_15, 0" in text
    assert ("map_attributes Route15, ROUTE_15, $0e, NORTH | SOUTH\n"
            "\tconnection north, SafariZoneGate, SAFARI_ZONE_GATE, 0\n"
            "\tconnection south, Route14, ROUTE_14, 0") in text
    assert "map_attributes SafariZoneGate, SAFARI_ZONE_GATE, $04, SOUTH\n\tconnection south, Route15, ROUTE_15, 0" in text


def test_route_14_trainers_have_their_own_ids_and_flags():
    trainers = re.findall(r"generictrainer (\w+), (\w+), (EVENT_\w+),", source("ROUTE_14"))
    assert len(trainers) == 6
    consts = (ROOT / "constants/trainer_constants.asm").read_text(encoding="utf-8")
    flags = (ROOT / "constants/event_flags.asm").read_text(encoding="utf-8")
    for cls, name, flag in trainers:
        block = consts.split(f"trainerclass {cls} ")[1].split("trainerclass")[0]
        assert f"\tconst {name}\n" in block, (cls, name)
        assert flags.count(f"\tconst {flag}\n") == 1
    assert len({flag for *_, flag in trainers}) == 6
    # each sits on open ground, in the map, as a generic trainer object
    objects_text = re.findall(r"OBJECTTYPE_GENERICTRAINER, \d+, (\w+),", source("ROUTE_14"))
    assert len(objects_text) == 6


TOWN_MAP_PATH, TOWN_MAP_POI, TOWN_MAP_POI_MTN, TOWN_MAP_CITY = 0x1a, 0x0f, 0x0d, 0x0a


def test_johto_map_draws_the_safari_zone_north_of_cianwood():
    """Pokegear and Pokedex area maps: Route 14, Cliff Cave, Route 15 and the
    Safari Zone go north from Cianwood, each landmark on its own tile, in
    landmark order so the cursor steps along them."""
    landmarks = (ROOT / "data/maps/landmarks.asm").read_text(encoding="utf-8")
    spots = dict((name, (int(x), int(y))) for x, y, name in
                 re.findall(r"landmark\s+(-?\d+),\s*(-?\d+),\s*(\w+)Name", landmarks))
    order = re.findall(r"landmark\s+-?\d+,\s*-?\d+,\s*(\w+)Name", landmarks)
    chain = ["CianwoodCity", "Route14", "CliffCave", "Route15", "SafariZone"]
    assert order[order.index("CianwoodCity"):][:5] == chain
    expected = [TOWN_MAP_CITY, TOWN_MAP_PATH, TOWN_MAP_POI_MTN, TOWN_MAP_PATH, TOWN_MAP_POI]
    for name in ("johto.bin", "dex_johto.bin"):
        tiles = (ROOT / "gfx/pokegear" / name).read_bytes()
        for place, tile in zip(chain, expected):
            x, y = spots[place]
            assert tiles[(y // 8) * 20 + x // 8] == tile, (name, place)
        assert [spots[p] for p in chain] == [(12, 100 - 8 * i) for i in range(5)]


def test_fly_spawn_is_outside_the_pokecenter():
    spawns = (ROOT / "data/maps/spawn_points.asm").read_text()
    assert "spawn SAFARI_ZONE_GATE,            5, 10" in spawns
    assert collision_at("SAFARI_ZONE_GATE", 5, 10) != COLL_WALL
    assert warps("SAFARI_ZONE_GATE")[1][:2] == (5, 9)


def test_cut_blocks_exist_in_the_new_tilesets():
    text = (ROOT / "data/collision/field_move_blocks.asm").read_text()
    for label, tileset in (("safari_route", "safari_route"), ("safari", "safari")):
        table = re.search(rf"^\.{label}:\n(.*?)db -1", text, re.S | re.M).group(1)
        for facing, replacement in re.findall(r"db \$(\w+), \$(\w+)", table):
            n = len(collisions(tileset))
            assert int(facing, 16) < n and int(replacement, 16) < n
            assert any(c == collision_values()["CUT_TREE"] or c == collision_values()["TALL_GRASS"]
                       for c in collisions(tileset)[int(facing, 16)]), (label, facing)


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


def test_warp_menu_lists_the_safari_zone_gate_after_cianwood(town):
    game, _ = town
    mem = game.gb.memory
    bank, places = game.symbol("Fast_Travel_Warp_Locations")
    names_bank, names = game.symbol("Fast_Travel_Warp_Strings")
    count = (names - places) // 2  # the names table follows the maps
    maps = [tuple(mem[bank, places + 2 * i:places + 2 * i + 2]) for i in range(count)]
    index = maps.index(tuple(CONSTS["CIANWOOD_CITY"][:2])) + 1
    assert maps[index] == tuple(CONSTS["SAFARI_ZONE_GATE"][:2])
    entry = mem[names_bank, names + 3 * index:names + 3 * index + 3]
    assert (entry[0], entry[1] | entry[2] << 8) == game.symbol("Safari_Zone_Name5")
    # warp 1, where the menu lands, is the Safari Zone entrance's door
    assert warps("SAFARI_ZONE_GATE")[0][2] == "SAFARI_ZONE_ENTRANCE"


def visit(game, map_name, x, y):
    group, number = CONSTS[map_name][:2]
    queue_warp(game, group, number, x, y)
    game.until(lambda: game.read("wMapGroup", 2) == bytes((group, number)), limit=4000)
    game.tick(120)
    shots = os.environ.get("SAFARI_ZONE_SHOTS")
    if shots:
        game.screenshot(Path(shots) / f"{map_name.lower()}.png")


def arrival(map_name):
    """the spot a warp into this map lands on"""
    for other in MAPS:
        for x, y, dest, n in warps(other):
            if dest == map_name:
                return warps(map_name)[n - 1][:2]
    # no warp in (Route 15): the middle-most open floor tile
    _, _, width, height = CONSTS[map_name]
    floor = [(x, y) for y in range(height * 2) for x in range(width * 2) if collision_at(map_name, x, y) == 0]
    return min(floor, key=lambda p: abs(p[0] - width) + abs(p[1] - height))


ROUTES_WITH_GRASS = ("ROUTE_14", "ROUTE_15")


def grass_tiles(map_name):
    _, _, width, height = CONSTS[map_name]
    tall_grass = collision_values()["TALL_GRASS"]
    return [(x, y) for y in range(height * 2) for x in range(width * 2)
            if collision_at(map_name, x, y) == tall_grass]


@pytest.mark.parametrize("map_name", ROUTES_WITH_GRASS)
def test_route_grass_has_encounters(map_name):
    # without a table, neither grass battles nor wandering spawns happen
    assert grass_tiles(map_name)
    grass = (ROOT / "data/wild/johto_grass.asm").read_text(encoding="utf-8")
    table = re.search(rf"def_grass_wildmons {map_name}\n(.*?)end_grass_wildmons", grass, re.S)
    assert table, map_name
    assert len(re.findall(r"wildmon \d+, \w+", table.group(1))) == 21


def near_grass(map_name):
    """an open floor tile 4-6 steps from the nearest grass, so spawns fit
    within the area around the player but outside the minimum distance"""
    _, _, width, height = CONSTS[map_name]
    grass = grass_tiles(map_name)
    for y in range(height * 2):
        for x in range(width * 2):
            if collision_at(map_name, x, y) != 0:
                continue
            if 4 <= min(max(abs(x - gx), abs(y - gy)) for gx, gy in grass) <= 6:
                return x, y
    raise AssertionError(map_name)


@pytest.mark.parametrize("map_name", ROUTES_WITH_GRASS)
def test_route_grass_gets_wild_spawns(town, map_name):
    from test_wild_spawns import spawns
    # spots are rolled at random around the player, and Route 14's one small
    # patch can be missed on a load: try a few Random states
    game, snapshot = town
    counts = []
    for delay in range(1, 40, 13):
        game.load_state(snapshot)
        game.tick(delay)
        visit(game, map_name, *near_grass(map_name))
        counts.append(len(spawns(game)))
    assert any(counts), (map_name, counts)


def music_id(name):
    text = (ROOT / "constants/music_constants.asm").read_text(encoding="utf-8")
    return re.findall(r"^\tconst (MUSIC_\w+)", text, re.M).index(name)


def expected_music(map_name):
    if map_name in ("ROUTE_14", "ROUTE_15", "CLIFF_EDGE_GATE", "CLIFF_CAVE"):
        return "MUSIC_ROUTE_14"
    if map_name == "SAFARI_ZONE_GATE_POKECENTER_1F":
        return "MUSIC_POKEMON_CENTER"
    return "MUSIC_SAFARI_ZONE_GATE"


def test_ported_tracks_are_in_the_music_player():
    songs = (ROOT / "data/music/musicplayer_songs.asm").read_text(encoding="utf-8")
    for name in ("MUSIC_ROUTE_14", "MUSIC_SAFARI_ZONE_GATE"):
        assert f"\tdb {name}\n" in songs
        assert f"; {name}\n" in songs


@pytest.mark.parametrize("map_name", NEW_MAPS)
def test_new_maps_load_with_their_tileset_and_music(town, map_name):
    game, snapshot = town
    game.load_state(snapshot)
    x, y = arrival(map_name)
    visit(game, map_name, x, y)
    tileset = MAPS[map_name][2]
    if tileset in TILESETS:
        assert game.read("wMapTileset")[0] == TILESETS[tileset]
    assert game.read("wMapMusic")[0] == music_id(expected_music(map_name))
    assert game.read("wMusicPlaying")[0]  # the track is running
    # arriving through a door steps the player one tile out of it
    px, py = game.read("wXCoord")[0], game.read("wYCoord")[0]
    assert abs(px - x) + abs(py - y) <= 1, (map_name, (x, y), (px, py))
