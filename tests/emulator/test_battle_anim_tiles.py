"""Battle animation objects draw only tiles their script has loaded.

Walks every animation script from data/moves/animation_pointers.asm and keeps a
map of the sprite VRAM tiles each anim_Ngfx / anim_battlergfx_* load fills
(tiles a later, shorter load leaves behind stay valid).  At each anim_obj, the
object's gfx must be in the tile dict and every tile of its base frameset's
oamsets must hold real tile data: a loaded gfx tile inside its .2bpp file, or
the battler rows.  Frameset changes made by anim functions (+param, dynamic
VAR3 offsets) are not followed.

Regression: the battle anim gfx were compacted to the tiles animations draw,
and Taunt's frameset reached three tiles nothing loaded."""

import re
from collections import defaultdict
from pathlib import Path

import pytest

from harness import ROOT

BASE_TILE = 49
MAX_TILES = 128 - BASE_TILE


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


def strip(line):
    return line.split(";", 1)[0].strip()


def constants():
    values = {}
    value = 0
    for line in read("constants/battle_anim_constants.asm").splitlines():
        line = strip(line)
        if m := re.match(r"const_def(?:\s+(\d+))?$", line):
            value = int(m.group(1) or 0)
        elif m := re.match(r"const (\w+)$", line):
            values[m.group(1)] = value
            value += 1
        elif line == "const_skip":
            value += 1
        elif m := re.match(r"DEF (\w+) EQU (\w+)$", line):
            values[m.group(1)] = value if m.group(2) == "const_value" else values.get(m.group(2))
    return values


def table_rows(path, macro):
    return [[a.strip() for a in strip(l)[len(macro):].split(",")]
            for l in read(path).splitlines() if strip(l).startswith(macro + " ")]


def gfx_files():
    files, pending = {}, []
    for line in (read("gfx/battle_anims.asm") + read("gfx/battle_balls.asm")).splitlines():
        if m := re.match(r'^(\w+):+\s*(?:INCBIN "([^"]+)")?', line):
            pending.append(m.group(1))
            if m.group(2):
                for label in pending:
                    files[label] = m.group(2).replace(".lz", "")
                pending = []
    return files


def oam_data():
    """(BattleAnimOAMData, BattleAnimOAMData2): each oamset's tile offset and sprite tiles"""
    lines = read("data/battle_anims/oam.asm").splitlines()
    end = next(n for n, l in enumerate(lines) if "assert_table_length" in l)
    second = next(n for n, l in enumerate(lines) if l.startswith("BattleAnimOAMData2:"))
    rows = lambda part: [(int(r[0].replace("$", "0x"), 16), int(r[1]), r[2].strip().replace("BattleAnimOAMData.", "."))
                         for r in (l.split(";")[0].strip()[len("battleanimoam"):].split(",")
                                   for l in part if l.strip().startswith("battleanimoam"))]
    table, table2 = rows(lines[:end]), rows(lines[second:])
    flat, labels, n = [], {}, end + 1
    while n < len(lines):
        line = strip(lines[n])
        if m := re.match(r"^(\.\w+):", line):
            labels[m.group(1)] = len(flat)
        elif m := re.match(r"^for (\w+), (-?\d+), (-?\d+)", line):
            body = []
            n += 1
            while strip(lines[n]) != "endr":
                body.append(strip(lines[n]))
                n += 1
            for _ in range(int(m.group(2)), int(m.group(3))):
                flat += [b.split(",")[4].strip() for b in body]
        elif line.startswith("dbsprite"):
            flat.append(line.split(",")[4].strip())
        n += 1
    tile = lambda t: int(t.replace("$", "0x"), 16) if t.startswith("$") else int(t)
    return tuple([(off, [tile(t) for t in flat[labels[label]:labels[label] + length]])
                  for off, length, label in part] for part in (table, table2))


def framesets(c):
    text = read("data/battle_anims/framesets.asm")
    order = re.findall(r"^\s*dw (\.\w+)", text, re.M)
    bodies = {m.group(1): m.group(2) for m in re.finditer(r"^(\.\w+):\n(.*?)(?=^\.\w+:|\Z)", text, re.M | re.S)}
    return [[c[x] for x in re.findall(r"^\s*(?:oam)?frame (\w+)", bodies[label], re.M)] for label in order]


def scripts():
    roots = re.findall(r"^\s*dba (\w+)", read("data/moves/animation_pointers.asm"), re.M)
    instrs, labels, scope = [], {}, ""
    for line in read("data/moves/animations.asm").splitlines():
        line = strip(line)
        if m := re.match(r"^(\.?\w+):|^(\.\w+)$", line):
            name = m.group(1) or m.group(2)
            if not name.startswith("."):
                scope = name
            labels[scope + name if name.startswith(".") else name] = len(instrs)
            line = line[m.end():].strip()
        if line:
            op, _, args = line.partition(" ")
            args = [a.strip() for a in args.split(",")] if args else []
            args = [scope + a if a.startswith(".") else a for a in args]
            instrs.append((op, args, scope))
    return roots, instrs, labels


def layout(events, counts):
    tiledict, vram = [None] * 5, {}
    for kind, gfx in events:
        if kind == "gfx":
            tile = 0
            for slot, g in enumerate(gfx):
                if tile >= MAX_TILES:
                    break
                tiledict[slot] = (g, tile)
                for rel in range(counts[g]):
                    vram[tile + rel] = (g, rel)
                tile += counts[g]
        else:
            slot = next((k for k, e in enumerate(tiledict) if e is None), 5)
            start, length = (66, 13) if kind == "1row" else (53, 26)
            for k, entry in enumerate(gfx):
                if slot + k < 5:
                    tiledict[slot + k] = entry
            for tile in range(start, start + length):
                vram[tile] = ("battler", 0)
    return tiledict, vram


@pytest.fixture(scope="module")
def anim():
    c = constants()
    gfx_rows = table_rows("data/battle_anims/object_gfx.asm", "anim_obj_gfx")
    files = gfx_files()
    counts, file_tiles = {}, {}
    for g, (count, label) in enumerate(gfx_rows):
        counts[g] = int(count)
        if label in files:
            path = ROOT / files[label]
            if not path.exists():
                pytest.skip("build the ROM first")
            file_tiles[g] = path.stat().st_size // 16
    return dict(c=c, counts=counts, file_tiles=file_tiles, files=files,
                objects=table_rows("data/battle_anims/objects.asm", "battleanimobj"),
                framesets=framesets(c), oam=oam_data())


def test_gfx_counts_fit_files(anim):
    for g, count in anim["counts"].items():
        if g in anim["file_tiles"]:
            assert count <= anim["file_tiles"][g], g


def test_ball_tiles(anim):
    c, files = anim["c"], anim["files"]
    balls = int(re.search(r"DEF BATTLE_BALL_TILES EQU (\d+)", read("engine/battle_anims/helpers.asm")).group(1))
    assert anim["counts"][c["BATTLE_ANIM_GFX_POKE_BALL"]] == balls
    for label, path in files.items():
        if "/balls/" in path:
            assert (ROOT / path).stat().st_size // 16 == balls, path


def test_clamp_encore_flipped_framesets(anim):
    """BattleAnimFunc_Clamp_Encore switches to frameset + 1 for the flipped half.

    Regression: Clamp's frameset moved to the second oamset table without a
    flipped twin, so one claw drew Kinesis's spoon."""
    c = anim["c"]
    users = [o for o in anim["objects"] if o[3] == "BATTLE_ANIM_FUNC_CLAMP_ENCORE"]
    assert len(users) >= 2
    for obj in users:
        frameset = c[obj[2]]
        assert anim["framesets"][frameset + 1] == anim["framesets"][frameset], obj[2]


def test_objects_draw_loaded_tiles(anim):
    c, counts, file_tiles = anim["c"], anim["counts"], anim["file_tiles"]
    battler = {c["BATTLE_ANIM_GFX_PLAYERHEAD"], c["BATTLE_ANIM_GFX_ENEMYFEET"]}
    roots, instrs, labels = scripts()
    gfx = lambda name: c[name] if name in c else int(name.replace("$", "0x"), 16)
    errors, spawns = set(), 0
    seen = set()
    stack = [(labels[r], (), ()) for r in roots]
    while stack:
        i, events, calls = stack.pop()
        while i < len(instrs) and (i, events, calls) not in seen:
            seen.add((i, events, calls))
            op, args, scope = instrs[i]
            if re.match(r"anim_\dgfx$", op):
                events += (("gfx", tuple(gfx(a) for a in args)),)
            elif op in ("anim_battlergfx_1row", "anim_battlergfx_2row"):
                rows = op[-4:]
                pairs = ((c["BATTLE_ANIM_GFX_PLAYERHEAD"], 66), (c["BATTLE_ANIM_GFX_ENEMYFEET"], 73)) if rows == "1row" \
                    else ((c["BATTLE_ANIM_GFX_PLAYERHEAD"], 53), (c["BATTLE_ANIM_GFX_ENEMYFEET"], 67))
                events += ((rows, pairs),)
            elif op == "anim_obj":
                spawns += 1
                obj = anim["objects"][c[args[0]]]
                g = gfx(obj[5])
                tiledict, vram = layout(events, counts)
                base = next((e[1] for e in tiledict if e and e[0] == g), None)
                if base is None:
                    errors.add(f"{scope}: {args[0]} gfx not loaded")
                elif g not in battler:
                    frameset = c[obj[2]]
                    # (framesets using the second table, all ported ones, draw only their own gfx)
                    second = c["FIRST_OAMSET2_FRAMESET"] <= frameset < c["FIRST_DYNAMIC_FRAMESET"]
                    for oamset in anim["framesets"][frameset]:
                        off, tiles = anim["oam"][second][oamset]
                        for t in tiles:
                            hit = vram.get((base + off + t) & 0xff)
                            if hit is None or (hit[0] != "battler" and hit[1] >= file_tiles.get(hit[0], 0)) \
                                    or (second and hit[0] != g):
                                errors.add(f"{scope}: {args[0]} oamset {oamset} tile {(base + off + t) & 0xff}")
            if op == "anim_call":
                stack.append((labels[args[0]], events, calls + (i + 1,)))
                break
            if op == "anim_jump":
                i = labels[args[0]]
                continue
            if op in ("anim_loop", "anim_if_param_equal", "anim_if_param_and", "anim_if_var_equal"):
                stack.append((labels[args[-1]], events, calls))
            if op == "anim_ret":
                if not calls:
                    break
                i, calls = calls[-1], calls[:-1]
                continue
            i += 1
    assert spawns > 1000
    assert not errors, sorted(errors)
