#!/usr/bin/env python3
"""Generate data/maps/cave_spawn_masks.asm: for each cave or dungeon map, the
tiles the player can reach, so wandering wild Pokemon are never placed on rock
tops and other floor the walls cut off (engine/overworld/cave_spawn_masks.asm).

    python3 tools/cave_spawn_masks.py [REPO] [--check]

Many cave blocks are plain floor both on the paths and on the rock outside them
(the dark cave tileset's $08, for one), so their collision can't tell the two
apart. This walks each CAVE or DUNGEON map from its warps and coord events, as
the player moves: walls, one-way walls (COLL_*_WALL), ledges (COLL_HOP_*), and
water as if surfing. Objects (boulders, rocks, trees) don't block it, and
changeblock layouts are not seen: the mask is of the map's own blocks. A map is
listed only if some tile a spawn could stand on (IsSpawnGround) is cut off.

Each mask has one bit per tile, row by row, (2 * width + 7) / 8 bytes a row;
bit 7 of a byte is its leftmost tile, and a set bit is a tile the player reaches.

--check exits with 1 if data/maps/cave_spawn_masks.asm is out of date.
"""
import glob
import os
import re
import sys
from collections import deque

OUT = "data/maps/cave_spawn_masks.asm"

SIDE_WALLS = {  # COLL_*_WALL: the sides blocked (as GetSideWallDirectionMask)
    0xb0: "R", 0xb1: "L", 0xb2: "D", 0xb3: "U",
    0xb4: "UR", 0xb5: "UL", 0xb6: "DR", 0xb7: "DL",
}
HOPS = {0xa0: "R", 0xa1: "L", 0xa2: "U", 0xa3: "D", 0xa4: "DR", 0xa5: "DL", 0xa6: "UR", 0xa7: "UL"}
ENTRANCES = ("COLL_DOOR", "COLL_DOOR_79", "COLL_STAIRCASE", "COLL_CAVE")  # CheckStandingOnEntrance
STEPS = {"D": (0, 1), "U": (0, -1), "L": (-1, 0), "R": (1, 0)}
ENTER = {"D": "D", "U": "U", "L": "R", "R": "L"}  # WillObjectBumpIntoTile
LEAVE = {"D": "U", "U": "D", "L": "L", "R": "R"}  # CanObjectLeaveTile


def read(repo, path):
    with open(os.path.join(repo, path), encoding="utf-8") as f:
        return f.read()


def snake(name):
    return re.sub(r"(?<=[a-z0-9])(?=[A-Z])", "_", name).upper()


class Data:
    def __init__(self, repo):
        self.repo = repo
        consts = read(repo, "constants/collision_constants.asm")
        self.coll = {m[1]: int(m[2], 16) for m in re.finditer(r"DEF (COLL_\w+)\s+EQU \$([0-9a-fA-F]+)", consts)}
        self.perms = re.findall(r"^\s*db\s+(\w+)", read(repo, "data/collision/collision_permissions.asm"), re.M)

        order = re.findall(r"^\s*tileset (\w+)", read(repo, "data/tilesets.asm"), re.M)
        files, labels = {}, []
        for line in read(repo, "gfx/tilesets.asm").splitlines():
            line = line.strip()
            if line.endswith("Coll::"):
                labels.append(line[:-len("Coll::")])
            m = re.match(r'INCLUDE "(data/tilesets/\w+_collision\.asm)"', line)
            if m:
                for label in labels:
                    files[label] = m[1]
                labels = []
        self.tileset_coll = {}
        for label in order:
            const = "TILESET_" + snake(label[len("Tileset"):])
            if label in files:
                self.tileset_coll[const] = files[label]

        self.dims = {m[1]: (int(m[2]), int(m[3])) for m in re.finditer(r"map_const (\w+),\s*(\d+),\s*(\d+)", read(repo, "constants/map_constants.asm"))}
        self.blocks, names = {}, []
        for line in read(repo, "data/maps/blocks.asm").splitlines():
            line = line.strip()
            if line.endswith("_Blocks:"):
                names.append(line[:-len("_Blocks:")])
            elif line.startswith("INCBIN"):
                for name in names:
                    self.blocks[name] = line.split('"')[1]
                names = []
        self.events = {}
        for path in glob.glob(os.path.join(repo, "maps", "**", "asm", "*.asm"), recursive=True):
            self.events[os.path.splitext(os.path.basename(path))[0]] = path
        self.maps = re.findall(r"^\s*map (\w+),\s*(TILESET_\w+),\s*(\w+)", read(repo, "data/maps/maps.asm"), re.M)

    def perm(self, c):
        return self.perms[c] if 0 <= c < len(self.perms) else "WALL_TILE"

    def collision(self, tileset):
        text = read(self.repo, self.tileset_coll[tileset])
        return [[self.coll["COLL_" + x] for x in m.groups()]
                for m in re.finditer(r"tilecoll\s+(\w+),\s*(\w+),\s*(\w+),\s*(\w+)", text)]

    def spawn_ground(self, c):
        # IsSpawnGround in a cave or dungeon
        if c in (self.coll["COLL_TALL_GRASS"], self.coll["COLL_LONG_GRASS"]):
            return True
        return 0 <= c < self.coll["COLL_WALL"] and self.perm(c) == "LAND_TILE"

    def walkable(self, c):
        return c >= 0 and (c in SIDE_WALLS or self.perm(c) in ("LAND_TILE", "WATER_TILE"))


def map_mask(data, name, tileset):
    """(width, height, reachable tile set, collision function)"""
    w, h = find_dims(data, name)
    table = data.collision(tileset)
    blk = open(os.path.join(data.repo, data.blocks[name]), "rb").read()
    assert len(blk) >= w * h, f"{name}: blocks smaller than {w}x{h}"

    def coll(x, y):
        if not (0 <= x < 2 * w and 0 <= y < 2 * h):
            return -1
        block = blk[(y // 2) * w + x // 2]
        if block == 0 or block >= len(table):  # GetCoordTileCollision: no block
            return -1
        return table[block][(x & 1) + 2 * (y & 1)]

    with open(data.events[name], encoding="utf-8") as f:
        events = f.read()
    seeds = [(int(x), int(y)) for x, y in re.findall(r"(?:warp_event|coord_event)\s+(\d+),\s*(\d+)", events)]
    # The player starts on a warp or coord event's tile and steps off it as
    # anywhere else: by the side walls and ledges (a ladder with a one-way wall
    # below it doesn't lead onto the rock under it). A seed tile that isn't
    # walkable itself (a cave mouth) is stepped off but not marked.
    # A door, staircase or cave mouth is left only downward: the player comes
    # in on it and steps down (CheckStandingOnEntrance), and stepping onto it
    # again warps (above a cave mouth there may be rock floor).
    entrances = {data.coll[c] for c in ENTRANCES}
    seen, queue = set(), deque(dict.fromkeys(seeds))
    seen.update(p for p in queue if data.walkable(coll(*p)) and coll(*p) not in entrances)
    while queue:
        x, y = queue.popleft()
        here = coll(x, y)
        for d, (dx, dy) in STEPS.items():
            if LEAVE[d] in SIDE_WALLS.get(here, ""):
                continue
            if here in entrances and d != "D":
                continue
            p = (x + dx, y + dy)
            there = coll(*p)
            if there in HOPS:
                if d in HOPS[there]:
                    p = (x + 2 * dx, y + 2 * dy)
                    if p not in seen and data.walkable(coll(*p)):
                        seen.add(p)
                        queue.append(p)
                continue
            if p in seen or not data.walkable(there) or ENTER[d] in SIDE_WALLS.get(there, ""):
                continue
            seen.add(p)
            queue.append(p)
    return w, h, seen, coll


def find_dims(data, name):
    key = name.upper()
    for const, dims in data.dims.items():
        if const.replace("_", "") == key:
            return dims
    raise KeyError(f"no map_const for {name}")


def build(repo):
    data = Data(repo)
    lines = [
        "; Generated by tools/cave_spawn_masks.py: do not edit.",
        "; Cave and dungeon maps with floor the player can't reach: one bit per tile,",
        "; set where the player can go (CheckCaveSpawnMask). Unlisted maps have none.",
        "",
        "CaveSpawnMasks:",
    ]
    masks = []
    for name, tileset, env in data.maps:
        if env not in ("CAVE", "DUNGEON"):
            continue
        w, h, seen, coll = map_mask(data, name, tileset)
        assert 2 * w + 7 < 0x100, f"{name}: too wide for CheckCaveSpawnMask"
        cut_off = sum(1 for y in range(2 * h) for x in range(2 * w)
                      if (x, y) not in seen and data.spawn_ground(coll(x, y)))
        if not cut_off:
            continue
        lines.append(f"\tmap_id {find_const(data, name)}")
        lines.append(f"\tdw .{name}")
        rows = []
        for y in range(2 * h):
            row = []
            for x0 in range(0, 2 * w, 8):
                byte = 0
                for i in range(8):
                    if (x0 + i, y) in seen:
                        byte |= 0x80 >> i
                row.append(f"%{byte:08b}")
            rows.append("\tdb " + ", ".join(row))
        masks.append((name, cut_off, rows))
    lines.append("\tdb -1 ; end")
    for name, cut_off, rows in masks:
        lines.append("")
        lines.append(f".{name}: ; {cut_off} tiles cut off")
        lines.extend(rows)
    lines.append("")
    return "\n".join(lines)


def find_const(data, name):
    key = name.upper()
    for const in data.dims:
        if const.replace("_", "") == key:
            return const
    raise KeyError(f"no map_const for {name}")


def main():
    args = sys.argv[1:]
    check = "--check" in args
    pos = [a for a in args if not a.startswith("-")]
    repo = pos[0] if pos else "."

    content = build(repo)
    out_path = os.path.join(repo, OUT)
    if check:
        if not os.path.exists(out_path) or read(repo, OUT) != content:
            sys.stderr.write(f"{OUT} is out of date; run tools/cave_spawn_masks.py\n")
            sys.exit(1)
        return
    with open(out_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(content)


if __name__ == "__main__":
    main()
