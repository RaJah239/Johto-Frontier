"""Cave spawn masks (tools/cave_spawn_masks.py, engine/overworld/cave_spawn_masks.asm):
wandering wild Pokémon in caves and dungeons are only placed on tiles the player
can reach, not on the rock tops the walls cut off (plain floor blocks, so their
collision alone can't tell)."""

import importlib.util
import re
import subprocess
import sys
from pathlib import Path

import pytest

from harness import Game
from opening import reach_town
from battle_setup import queue_warp

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("cave_spawn_masks", ROOT / "tools/cave_spawn_masks.py")
tool = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tool)
DATA = tool.Data(str(ROOT))

MASKED = "MountMortar1FInside"  # dark cave: floor block $08 on its paths and its rock tops
UNMASKED = "BurnedTower1F"  # every spawnable tile reachable: not listed
RING = "UnionCave1F"  # rock tops around the map, under a ladder with a one-way wall
MOUTH = "DarkCaveVioletEntrance"  # rock tops around the map, above a cave mouth


def map_ids():
    """{MAP_CONST: (group, number)}, as constants/map_constants.asm counts them."""
    ids, group, number = {}, 0, 0
    for line in (ROOT / "constants/map_constants.asm").read_text(encoding="utf-8").splitlines():
        if re.match(r"^\s*newgroup\b", line):
            group, number = group + 1, 0
        elif m := re.match(r"^\s*map_const (\w+),", line):
            number += 1
            ids[m.group(1)] = (group, number)
    return ids


IDS = map_ids()


def tileset(name):
    return next(ts for n, ts, _ in DATA.maps if n == name)


def reachable(name):
    w, h, seen, coll = tool.map_mask(DATA, name, tileset(name))
    return w, h, seen, coll


def warp_spot(name):
    events = Path(DATA.events[name]).read_text(encoding="utf-8")
    x, y = re.search(r"warp_event\s+(\d+),\s*(\d+)", events).groups()
    return int(x), int(y)


@pytest.fixture(scope="module")
def cave_state():
    with Game() as game:
        reach_town(game)
        group, number = IDS[tool.find_const(DATA, MASKED)]
        x, y = warp_spot(MASKED)
        queue_warp(game, group, number, x, y)
        game.tick(300)
        assert tuple(game.read("wMapGroup", 2)) == (group, number)
        return game.save_state()


def test_masks_are_up_to_date():
    result = subprocess.run([sys.executable, str(ROOT / "tools/cave_spawn_masks.py"), str(ROOT), "--check"],
                            capture_output=True, text=True)
    assert result.returncode == 0, result.stderr


def test_masks_list_only_caves_with_cut_off_floor():
    text = (ROOT / tool.OUT).read_text(encoding="utf-8")
    listed = re.findall(r"^\tdw \.(\w+)$", text, re.M)
    assert MASKED in listed
    assert UNMASKED not in listed
    envs = {n: env for n, _, env in DATA.maps}
    assert all(envs[n] in ("CAVE", "DUNGEON") for n in listed)


def test_rom_masks_match_the_tool():
    with Game() as game:
        bank, address = game.symbol("CaveSpawnMasks")
        mem = game.gb.memory
        text = (ROOT / tool.OUT).read_text(encoding="utf-8")
        listed = re.findall(r"^\tmap_id (\w+)\n\tdw \.(\w+)$", text, re.M)
        for i, (const, name) in enumerate(listed):
            entry = address + 4 * i
            assert (mem[bank, entry], mem[bank, entry + 1]) == IDS[const], const
            pointer = mem[bank, entry + 2] | mem[bank, entry + 3] << 8
            w, h, seen, _ = reachable(name)
            stride = (2 * w + 7) // 8
            for y in range(2 * h):
                row = mem[bank, pointer + y * stride:pointer + (y + 1) * stride]
                for x in range(2 * w):
                    assert bool(row[x // 8] & 0x80 >> (x % 8)) == ((x, y) in seen), (name, x, y)
        assert mem[bank, address + 4 * len(listed)] == 0xFF


def test_check_reads_the_mask(cave_state):
    w, h, seen, coll = reachable(MASKED)
    floor = [(x, y) for y in range(2 * h) for x in range(2 * w) if DATA.spawn_ground(coll(x, y))]
    inside = [p for p in floor if p in seen][::37][:12]
    outside = [p for p in floor if p not in seen][::37][:12]
    assert inside and outside
    with Game() as game:
        game.load_state(cave_state)
        for x, y in inside + outside:
            out = game.call("CheckCaveSpawnMask", D=x + 4, E=y + 4)
            assert out["zero"] == ((x, y) in seen), (x, y)
            assert (out["D"], out["E"]) == (x + 4, y + 4)
            # the whole ground check: the tile's collision, then the mask
            out = game.call("IsSpawnGround", A=coll(x, y), D=x + 4, E=y + 4)
            assert out["zero"] == ((x, y) in seen), (x, y)


def test_unmasked_cave_accepts_its_floor():
    with Game() as game:
        reach_town(game)
        group, number = IDS[tool.find_const(DATA, UNMASKED)]
        queue_warp(game, group, number, *warp_spot(UNMASKED))
        game.tick(300)
        assert tuple(game.read("wMapGroup", 2)) == (group, number)
        for x, y in ((0, 0), (5, 18), (17, 30)):
            assert game.call("CheckCaveSpawnMask", D=x + 4, E=y + 4)["zero"]


def test_warp_neighbours_follow_the_walls():
    """The flood starts on a warp's own tile and steps off it by the side walls:
    Union Cave 1F's ladder at (3, 33) has a one-way wall below it (the player
    can't step down), so the rock-top ring around the map isn't reachable. It
    used to be seeded from the tile under the ladder, and spawns appeared on
    the rock outside the walls."""
    w, h, seen, coll = reachable(RING)
    assert coll(3, 34) == DATA.coll["COLL_UP_WALL"]
    assert (3, 33) in seen and (3, 34) not in seen
    for p in ((0, 0), (0, 17), (19, 10), (10, 35)):
        assert DATA.spawn_ground(coll(*p)) and p not in seen, p
    assert (17, 30) in seen
    with Game() as game:
        reach_town(game)
        group, number = IDS[tool.find_const(DATA, RING)]
        queue_warp(game, group, number, 3, 33)
        game.tick(300)
        assert tuple(game.read("wMapGroup", 2)) == (group, number)
        game.press("down", 20, 30)
        assert tuple(game.read("wYCoord", 2)) == (33, 3)  # (y, x): the wall below the ladder
        for x, y in ((0, 0), (0, 17)):
            assert not game.call("CheckCaveSpawnMask", D=x + 4, E=y + 4)["zero"], (x, y)
        assert game.call("CheckCaveSpawnMask", D=17 + 4, E=30 + 4)["zero"]


def test_entrances_are_left_downward():
    """The player comes in on a door or cave mouth and steps down, and stepping
    onto it again warps: Dark Cave's mouth at (17, 1) has rock floor above it,
    the ring around the map, which leads down beside the Route 31 side's
    entrance. Stepped off upward too, the ring and the rock below that
    entrance were reachable, and spawns appeared there."""
    w, h, seen, coll = reachable(MOUTH)
    assert coll(17, 1) == DATA.coll["COLL_CAVE"] and DATA.spawn_ground(coll(17, 0))
    assert (17, 2) in seen
    for p in ((17, 0), (0, 0), (0, 15), (3, 20), (10, 30)):
        assert DATA.spawn_ground(coll(*p)) and p not in seen, p
    assert (3, 14) in seen and (33, 33) in seen
    with Game() as game:
        reach_town(game)
        group, number = IDS[tool.find_const(DATA, MOUTH)]
        queue_warp(game, group, number, 17, 1)
        game.tick(300)
        assert tuple(game.read("wMapGroup", 2)) == (group, number)
        assert tuple(game.read("wYCoord", 2)) == (2, 17)  # (y, x): stepped down
        for x, y in ((3, 20), (0, 15)):
            assert not game.call("CheckCaveSpawnMask", D=x + 4, E=y + 4)["zero"], (x, y)
        assert game.call("CheckCaveSpawnMask", D=3 + 4, E=14 + 4)["zero"]
        game.press("up", 20, 30)
        assert tuple(game.read("wMapGroup", 2)) != (group, number)  # back through the mouth


def test_cave_spawn_spots_are_reachable(cave_state):
    _, _, seen, coll = reachable(MASKED)
    with Game() as game:
        game.load_state(cave_state)
        spots = []
        for _ in range(40):
            out = game.call("FindSpawnSpot", D=48, E=3)
            if not out["carry"]:
                spots.append((out["D"] - 4, out["E"] - 4))
        assert len(spots) >= 30, spots
        for x, y in spots:
            assert (x, y) in seen, (x, y)
            assert DATA.spawn_ground(coll(x, y)), (x, y)
