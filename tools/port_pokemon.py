#!/usr/bin/env python3
"""Port a species from a sibling pokecrystal-based repo into Johto Frontier.

    python3 tools/port_pokemon.py SPEC.json [--dry-run]

SPEC is a JSON object (see the keys read in main()). The species is appended to
every species table, then placed after `anchor` with reorder_pokemon.py's
machinery, all in memory, so one run makes the whole change. Moves, TMs, items
and colours JA lacks are dropped and reported; level-up moves above level 50
are dropped. Graphics:
  * pics: timkun55 pngs are copied; JohtoLegends grayscale pics are coloured
    from normal.pal (or the pic's own palette).
  * follower: timkun55's follower and mask, else a pokewilds overworld.png
    (frames reversed into JA's order), else built from the party icon.
  * mini: timkun55's mini and mask, else the party icon and BlankMiniMask.
  * chattycrystal (cc): pics coloured from front.gbcpal; EVs and icon art come
    from the spec (`evs`, `icon`: a png path under the home folder). Missing
    icons, followers and minis are shrunk from the battle pics.

    python3 tools/port_pokemon.py --replace-pics CONST REPO [SRC]
replaces an existing species' pics, anims and shiny palette.
"""

import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tools"))
import png  # noqa: E402
import reorder_pokemon as R  # noqa: E402

HOME = ROOT.parent
REPOS = {"tk": HOME / "timkun55", "jl": HOME / "JohtoLegends", "tj": HOME / "TemporalJade",
         "cc": HOME / "chattycrystal"}
WILDS = HOME / "pokewilds/pokemon/pokemon"
MAX_LEVEL = 50

report = []


def note(msg):
    report.append(msg)


# ---- JA symbol sets ---------------------------------------------------------------

def consts(path):
    text = (ROOT / path).read_text(encoding="utf-8")
    return set(re.findall(r"^\s*const\s+(\w+)", text, re.M))


def ja_symbols():
    items = (ROOT / "constants/item_constants.asm").read_text(encoding="utf-8")
    return {
        "moves": consts("constants/move_constants.asm"),
        "items": consts("constants/item_constants.asm"),
        "tms": set(re.findall(r"^\s*add_(?:tm|hm|mt|tmnum)\s+(\w+)", items, re.M)),
        "types": consts("constants/type_constants.asm"),
        "cries": consts("constants/cry_constants.asm"),
        "pals": set(re.findall(r"const PAL_ICON_(\w+)", (ROOT / "constants/icon_constants.asm").read_text(encoding="utf-8"))),
    }


# ---- PNG helpers --------------------------------------------------------------------

def read_rgba(path):
    w, h, rows, _ = png.Reader(filename=str(path)).asRGBA8()
    px = []
    for row in rows:
        row = list(row)
        px.append([tuple(row[4 * x:4 * x + 4]) for x in range(w)])
    return w, h, px


def lum(c):
    return (c[0] * 299 + c[1] * 587 + c[2] * 114) // 1000


def write_gray8(path, rows):
    """rows of 0-3 shades (0 white) as an 8-bit grayscale png."""
    with open(path, "wb") as f:
        png.Writer(len(rows[0]), len(rows), greyscale=True, bitdepth=8).write(
            f, [[255 - 85 * v for v in row] for row in rows])


def write_gray1(path, rows):
    with open(path, "wb") as f:
        png.Writer(len(rows[0]), len(rows), greyscale=True, bitdepth=1).write(f, rows)


def write_indexed(path, rows, palette):
    with open(path, "wb") as f:
        png.Writer(len(rows[0]), len(rows), palette=palette, bitdepth=2).write(f, rows)


def shades_by_lum(px):
    """Map each pixel to a shade 0-3 (0 white, 3 black). Transparent -> None."""
    colors = sorted({c[:3] for row in px for c in row if c[3] >= 128}, key=lum, reverse=True)
    mids = [c for c in colors if 40 <= lum(c) < 230]
    mid_lums = sorted({lum(c) for c in mids})
    split = None
    if len(mid_lums) >= 2:
        # split the mid colours where the luminance gap is widest
        gaps = [(mid_lums[i + 1] - mid_lums[i], i) for i in range(len(mid_lums) - 1)]
        split = mid_lums[max(gaps)[1] + 1]

    def shade(c):
        if c[3] < 128:
            return None
        l = lum(c)
        if l >= 230:
            return 0
        if l < 40:
            return 3
        if split is None:
            return 1 if l >= 128 else 2
        return 1 if l >= split else 2
    return [[shade(c) for c in row] for row in px]


def rgb5(c):
    return tuple(round(v * 255 / 31) for v in c)


def read_pal(path):
    vals = re.findall(r"RGB\s+(\d+),\s*(\d+),\s*(\d+)", Path(path).read_text(encoding="utf-8"))
    return [tuple(int(v) for v in t) for t in vals]


def pic_shades(path, palette8=None):
    """Shades 0-3 of a pic. Gray pics map by level; coloured ones by nearest palette colour."""
    r = png.Reader(filename=str(path))
    w, h, rows, info = r.read()
    rows = [list(x) for x in rows]
    if not info["greyscale"]:
        _, _, px = read_rgba(path)
        flat_px = [(255, 255, 255) if c[3] < 128 else c[:3] for row in px for c in row]
        colors = sorted(set(flat_px), key=lum, reverse=True)
        if palette8:
            def near(c):
                c = (255, 255, 255) if c[3] < 128 else c[:3]
                return min(range(4), key=lambda i: sum((a - b) ** 2 for a, b in zip(c, palette8[i])))
            return [[near(c) for c in row] for row in px], None
        if len(colors) <= 4:
            rank = {c: i for i, c in enumerate(colors)}
            if len(colors) < 4:
                note(f"{path.name}: only {len(colors)} colours")
            return [[rank[(255, 255, 255) if c[3] < 128 else c[:3]] for c in row] for row in px], colors
        sys.exit(f"{path}: {len(colors)} colours")
    if info["greyscale"] and info["planes"] == 1:
        depth = info["bitdepth"]
        top = (1 << depth) - 1
        vals = sorted({v for row in rows for v in row}, reverse=True)
        if depth == 2:
            return [[3 - v for v in row] for row in rows], None
        if len(vals) <= 4:
            # JohtoLegends 8-bit grays such as 118/121: rank them
            rank = {v: i for i, v in enumerate(vals)}
            if len(vals) < 4:
                rank = {v: (0 if v == top else 3 if v == 0 else (1 if v > top // 2 else 2)) for v in vals}
            return [[rank[v] for v in row] for row in rows], None
    _, _, px = read_rgba(path)
    if palette8:
        def near(c):
            if c[3] < 128:
                return 0
            return min(range(4), key=lambda i: sum((a - b) ** 2 for a, b in zip(c[:3], palette8[i])))
        return [[near(c) for c in row] for row in px], None
    return [[0 if s is None else s for s in row] for row in shades_by_lum(px)], None


# ---- source parsing -----------------------------------------------------------------

def src_text(repo, pattern):
    return "".join(p.read_text(encoding="utf-8", errors="replace") for p in sorted(repo.glob(pattern)))


def block(text, label, end):
    m = re.search(rf"^{label}::?\s*\n(.*?{end})", text, re.S | re.M)
    return m[1] if m else None


def parse_base(path):
    t = path.read_text(encoding="utf-8")
    dbs = re.findall(r"^\s*db\s+([^;\n]+?)\s*(?:;([^\n]*))?$", t, re.M)
    out = {}
    stats = [x for x in dbs if re.fullmatch(r"\d+(\s*,\s*\d+){5}", x[0])]
    out["stats"] = [int(v) for v in stats[0][0].split(",")]
    m = re.search(r"^\s*evs\s+([\d,\s]+)", t, re.M)
    out["evs"] = [int(v) for v in m[1].split(",")] if m else None
    for val, comment in dbs:
        c = comment.strip()
        if c.startswith("type"):
            out["types"] = [v.strip() for v in val.split(",")]
        elif c.startswith("catch rate"):
            out["catch"] = int(val)
        elif c.startswith("base exp"):
            out["exp"] = int(val)
        elif c.startswith("items"):
            out["items"] = [v.strip() for v in val.split(",")]
        elif c.startswith("gender"):
            out["gender"] = val.strip()
        elif c.startswith("step cycles"):
            out["steps"] = int(val)
        elif c.startswith("growth"):
            out["growth"] = val.strip()
    out["eggs"] = [v.strip() for v in re.search(r"^\s*dn\s+([^;\n]+)", t, re.M)[1].split(",")]
    m = re.search(r"^\s*tmhm\s*([^\n;]*)", t, re.M)
    out["tmhm"] = [v.strip() for v in m[1].split(",") if v.strip()] if m else []
    return out


def parse_evos(text):
    evos, moves, evo_move = [], [], None
    part = 0
    for line in text.splitlines():
        s = line.split(";")[0].strip()
        if not s:
            continue
        if s == "db 0":
            part += 1
            continue
        m = re.match(r"(\w+)\s+(.*)", s)
        args = [a.strip() for a in m[2].split(",")]
        if part == 0:
            evos.append(args)
        elif args[0] == "LEARN_EVO_MOVE":
            evo_move = args[1]
        else:
            moves.append((int(args[0]), args[1]))
    return evos, moves, evo_move


def parse_egg(text):
    return [m for m in re.findall(r"dw\s+(\w+)", text or "") if m != "-1"]


def parse_dex(path, metric):
    t = path.read_text(encoding="utf-8")
    kind = re.search(r'db\s+"([^"]*)"\s*;\s*species', t)[1].rstrip("@").upper()
    h, w = (int(v, 10) for v in re.search(r"dw\s+(\d+),\s*(\d+)", t).groups())
    if metric:  # cm, hg -> ft*100+in, lb*10
        inches = round(h / 2.54)
        h = inches // 12 * 100 + inches % 12
        w = round(w * 2.20462)
    lines = re.findall(r'^\s*(?:db|next|page|para|line|cont|feed)\s+"([^"]*)"', t.split("height")[1], re.M)
    return kind, h, w, [l.rstrip("@") for l in lines]


def camel(name):
    return "".join(p.capitalize() for p in name.lower().split("_"))


# ---- table edits --------------------------------------------------------------------

def append_entry(files, path, label, entry, skip, new_lines):
    lines = files.lines(path)
    prefix, chunks, suffix = R.split_table(lines, path, label, entry, skip)
    files.set(path, "".join(prefix + R.flat(chunks) + new_lines + suffix))


def append_text(files, path, text):
    cur = files.get(path)
    if not cur.endswith("\n"):
        cur += "\n"
    files.set(path, cur + text)


def new_file(files, path, text):
    files.old[path] = ""
    files.new[path] = text


def insert_before_line(files, path, startswith, text):
    lines = files.lines(path)
    i = next(i for i, l in enumerate(lines) if l.startswith(startswith))
    files.set(path, "".join(lines[:i] + [text] + lines[i:]))


# ---- main --------------------------------------------------------------------------

def main():
    spec = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    dry = "--dry-run" in sys.argv
    const = spec["const"]                      # JA constant, e.g. GEODUDE_A
    repo_key = spec["repo"]                    # tk | jl | tj
    repo = REPOS[repo_key]
    src = spec.get("src", const.lower())       # source file stem
    slabel = spec.get("src_label", camel(src))  # source label stem
    low = const.lower()
    label = camel(const)
    anchor = spec["anchor"]
    sym = ja_symbols()
    files = R.Files()

    old = R.current_order(files)
    if const in old:
        sys.exit(f"{const} already exists")
    if anchor not in old:
        sys.exit(f"anchor {anchor} is not a species")

    # -- source data
    base = parse_base(repo / f"data/pokemon/base_stats/{src}.asm")
    evo_text = block(src_text(repo, "data/pokemon/evos_attacks*.asm"), spec.get("src_evos_label", slabel + "EvosAttacks"), "no more level-up moves")
    if evo_text is None:
        sys.exit("no evos/attacks block in source")
    evos, moves, evo_move = parse_evos(evo_text)
    egg_moves = parse_egg(block(src_text(repo, "data/pokemon/egg_moves*.asm"), slabel + "EggMoves", r"-1"))
    kind, height, weight, dex_lines = parse_dex(repo / f"data/pokemon/dex_entries/{src}.asm", repo_key == "tk")
    cries = (repo / "data/pokemon/cries.asm").read_text(encoding="utf-8")
    m = re.search(rf"^\s*mon_cry\s+(\w+),\s*([^,]+),\s*([^;\n]+?)\s*;\s*{src.upper()}\s*$", cries, re.M)
    cry = spec.get("cry") or [m[1], m[2].strip(), m[3].strip()]
    if repo_key == "cc":  # no icon palettes there: pick by hue (null in the spec's icon_pals)
        sdir_ = repo / "gfx/pokemon" / src
        auto = [icon_pal(read_gbcpal(sdir_ / "front.gbcpal")), icon_pal([rgb5(c) for c in read_pal(sdir_ / "shiny.pal")])]
        icon_pals = [p or a for p, a in zip(spec.get("icon_pals") or [None, None], auto)]
    elif spec.get("icon_pals"):
        icon_pals = spec["icon_pals"]
    else:
        pals_file = "menu_icon_pals.asm" if repo_key == "tk" else "menu_icons_pals.asm"
        m = re.search(rf"^\s*icon_pals\s+(\w+),\s*(\w+)\s*;\s*{src.upper()}\s*$",
                      (repo / f"data/pokemon/{pals_file}").read_text(encoding="utf-8"), re.M)
        icon_pals = [m[1], m[2]]
    name = spec.get("name") or (const if repo_key == "cc" else base_name(repo, repo_key, src, slabel))

    # -- overrides and filtering
    base.update(spec.get("base", {}))
    if spec.get("evs"):
        base["evs"] = spec["evs"]
    if base["evs"] is None:
        sys.exit("no EVs in the source: give `evs` in the spec")
    if "family" in spec:
        fam = parse_base(ROOT / f"data/pokemon/base_stats/{spec['family'].lower()}.asm")
        for k in ("gender", "growth"):
            if fam[k] != base[k]:
                note(f"{k}: {base[k]} -> {fam[k]} (follows {spec['family']})")
                base[k] = fam[k]
    alias = {"PSYCHIC": "PSYCHIC_TYPE"} | spec.get("alias", {})

    def keep(kind_, value, where):
        value = alias.get(value, value)
        if value in sym[kind_]:
            return value
        note(f"dropped {where}: {value}")
        return None

    types = [keep("types", t, "type") for t in base["types"]]
    if None in types:
        sys.exit(f"type missing: {base['types']}")
    items = [it if it == "NO_ITEM" else (keep("items", it, "item") or "NO_ITEM") for it in base["items"]]
    tmhm = [t for t in (keep("tms", t, "tm") for t in base["tmhm"]) if t]
    if "evos" in spec:
        evos = spec["evos"]
        note(f"evolutions set: {evos}")
    learn = []
    for lv, mv in moves:
        if lv > MAX_LEVEL:
            note(f"dropped move above {MAX_LEVEL}: {lv} {mv}")
            continue
        k = keep("moves", mv, "move")
        if k:
            learn.append((lv, k))
    eggs = [e for e in (keep("moves", e, "egg move") for e in egg_moves) if e]
    if evo_move:
        evo_move = keep("moves", evo_move, "evolution move")
    if cry[0] not in sym["cries"]:
        port_cry(files, repo, cry[0])
    pal_alias = {"TEAL": "BLUE", "ORANGE": "RED", "BLACK": "GRAY", "WHITE": "GRAY"}
    for i, p in enumerate(icon_pals):
        if p not in sym["pals"]:
            if p not in pal_alias:
                sys.exit(f"icon pal {p} missing")
            note(f"icon pal {p} -> {pal_alias[p]}")
            icon_pals[i] = pal_alias[p]

    # -- graphics
    gdir = ROOT / "gfx/pokemon" / low
    sdir = repo / "gfx/pokemon" / src
    if not dry:
        front, back = copy_pics(sdir, gdir, spec)
        if repo_key == "cc":
            icon_art = make_cc_icon(spec.get("icon"), front, low)
            foot = make_footprint(repo, src, low, spec.get("footprint_src"))
            wilds = spec.get("wilds", src)
            follower = make_follower(repo_key, repo, src, low, wilds if (WILDS / wilds / "overworld.png").exists() else None, (front, back))
            mini = make_shrunk_mini(front, low) if icon_art else "icon"
        else:
            make_icon(repo, src, low)
            foot = make_footprint(repo, src, low, spec.get("footprint_src"))
            follower = make_follower(repo_key, repo, src, low, spec.get("wilds"))
            mini = make_mini(repo_key, repo, src, low)
    else:
        foot = follower = mini = "dry"

    # -- data files
    bst = sum(base["stats"])
    s = base["stats"]
    tm_line = ", ".join(tmhm)
    new_file(files, f"data/pokemon/base_stats/{low}.asm", (
        f"\tbase_species {const} ; 0\n\n"
        f"\tdb {s[0]:3d}, {s[1]:3d}, {s[2]:3d}, {s[3]:3d}, {s[4]:3d}, {s[5]:3d} ; {bst} BST\n"
        f"\tevs {', '.join(str(v) for v in base['evs'])}\n"
        f"\t;   hp  atk  def  spd  sat  sdf\n\n"
        f"\tdb {types[0]}, {types[1]} ; type\n"
        f"\tdb {base['catch']} ; catch rate\n"
        f"\tdb {base['exp']} ; base exp\n"
        f"\tdb {items[0]}, {items[1]} ; items\n"
        f"\tdb {base['gender']} ; gender ratio\n"
        f"\tdb {base['steps']} ; step cycles to hatch\n"
        f"\tINCBIN \"gfx/pokemon/{low}/front.dimensions\"\n"
        f"\tdb {base['growth']} ; growth rate\n"
        f"\tdn {base['eggs'][0]}, {base['eggs'][1]} ; egg groups\n\n"
        f"\t; tm/hm learnset\n"
        f"\ttmhm {tm_line}\n"
        f"\t; end\n"))
    dex = f'\tdb "{kind}@" ; species name\n\tdw {height}, {weight} ; height, weight\n'
    for i, l in enumerate(dex_lines):
        end = "@" if i == len(dex_lines) - 1 else ""
        dex += f'\t{"db  " if i == 0 else "feed"} "{l}{end}"\n'
    new_file(files, f"data/pokemon/dex_entries/{low}.asm", dex)

    evo_block = f"\n{label}EvosAttacks:\n"
    for e in evos:
        evo_block += f"\tevo {', '.join(e)}\n"
    evo_block += "\tdb 0 ; no more evolutions\n"
    for lv, mv in learn:
        evo_block += f"\tlearnset {lv}, {mv}\n"
    evo_block += "\tdb 0 ; no more level-up moves\n"
    append_text(files, "data/pokemon/evos_attacks.asm", evo_block)
    if eggs:
        append_text(files, "data/pokemon/egg_moves.asm",
                    f"\n{label}EggMoves:\n" + "".join(f"\tdw {e}\n" for e in eggs) + "\tdw -1 ; end\n")
    append_text(files, "data/pokemon/dex_entries.asm",
                f'{label}PokedexEntry::'.ljust(26) + f'INCLUDE "data/pokemon/dex_entries/{low}.asm"\n')
    append_text(files, "gfx/pics.asm",
                f'\nSECTION "Pics {label}", ROMX\n'
                f'{label}Frontpic:'.ljust(22) + f'INCBIN "gfx/pokemon/{low}/front.animated.2bpp.lz"\n'
                + f'{label}Backpic:'.ljust(22) + f'INCBIN "gfx/pokemon/{low}/back.2bpp.lz"\n\n')
    for path, suffix, f in (("gfx/pokemon/anims.asm", "Animation", "anim"),
                            ("gfx/pokemon/idles.asm", "AnimationIdle", "anim_idle"),
                            ("gfx/pokemon/bitmasks.asm", "Bitmasks", "bitmask")):
        pad = 21 if suffix == "Animation" else 25 if suffix == "AnimationIdle" else 20
        append_text(files, path, f"{label}{suffix}:".ljust(pad) + f'INCLUDE "gfx/pokemon/{low}/{f}.asm"\n')
    append_text(files, "gfx/followers.asm",
                f'\nSECTION "Follower {low}", ROMX\nFollower_{low}:: INCBIN "gfx/followers/{low}_masked.2bpp.lz"\n\n')
    if mini == "own":
        append_text(files, "gfx/minis_icons.asm",
                    f'{label}Mini::'.ljust(18) + f'INCBIN "gfx/minis/{low}.2bpp"\n'
                    + f'{label}MiniMask::'.ljust(18) + f'INCBIN "gfx/minis/{low}_mask.2bpp"\n')

    # alphabetical dex order
    path = "data/pokemon/dex_order_alpha.asm"
    lines = files.lines(path)
    idx = [i for i, l in enumerate(lines) if re.match(r"\s*dw \w+", l)]
    at = next((i for i in idx if re.match(r"\s*dw (\w+)", lines[i])[1] > const), idx[-1] + 1)
    files.set(path, "".join(lines[:at] + [f"\tdw {const}\n"] + lines[at:]))

    # species tables: append at the end
    nl = "\n"
    cry_line = f"\tmon_cry {cry[0]},".ljust(18) + f" {cry[1]:>5}, {cry[2]:>5} ; {const}{nl}"
    entries = {
        "BaseData": [f'INCLUDE "data/pokemon/base_stats/{low}.asm"{nl}'],
        "PokemonNames": [f'\tdb "{name.ljust(10, "@")}"{nl}'],
        "PokemonCries": [cry_line],
        "EvosAttacksPointers": [f"\tdba {label}EvosAttacks{nl}"],
        "EggMovePointers": [f"\tdw {label + 'EggMoves' if eggs else 'NoEggMoves'}{nl}"],
        "EvolutionMoves": [f"   dw {(evo_move or 'NO_MOVE').ljust(12)} ; {const}{nl}"],
        "PokedexDataPointerTable": [f"\tdba {label}PokedexEntry{nl}"],
        "PokemonPicPointers": [f"\tdba {label}Frontpic{nl}", f"\tdba {label}Backpic{nl}"],
        "PokemonPalettes": [f'INCBIN "gfx/pokemon/{low}/front.gbcpal", middle_colors{nl}',
                            f'INCLUDE "gfx/pokemon/{low}/shiny.pal"{nl}'],
        "MonMenuIconPals": [f"\ticon_pals {(icon_pals[0] + ',').ljust(7)} {icon_pals[1].ljust(6)} ; {const}{nl}"],
        "IconPointers": [f"\tdw {label}Icon{nl}"],
        "MiniIconPointers": [f"\tmini_gfx {label}{'Mini' if mini == 'own' else 'Icon'}{nl}"],
        "MiniMaskPointers": [f"\tmini_gfx {label + 'MiniMask' if mini == 'own' else 'BlankMiniMask'}{nl}"],
        "FollowerGraphics": [f"\tdba Follower_{low}{nl}"],
        "Footprints": [f' INCBIN "gfx/footprints/{foot}.1bpp" ; {const}{nl}'],
        "AnimationPointers": [f"\tdw {label}Animation{nl}"],
        "AnimationIdlePointers": [f"\tdw {label}AnimationIdle{nl}"],
        "BitmasksPointers": [f"\tdw {label}Bitmasks{nl}"],
        "FramesPointers": [f"\tdw {label}Frames{nl}"],
    }
    for path, tlabel, entry, skip in R.TABLES:
        append_entry(files, path, tlabel, entry, skip, entries[tlabel])
    append_entry(files, R.DEX_ORDER, "NewPokedexOrder", r"dw\b", 0, [f"\tdw {const}{nl}"])
    lines, start, end, _ = R.constants_block(files)
    files.set(R.CONSTANTS, "".join(lines[:end] + [f"\tconst {const}{nl}"] + lines[end:]))
    insert_before_line(files, R.ICONS, "EggIcon::", f"{label}Icon::".ljust(17) + f'INCBIN "gfx/icons/{low}.2bpp"{nl}')
    insert_before_line(files, R.FRAMES_3, "EggFrames:", f"{label}Frames:".ljust(18) + f'INCLUDE "gfx/pokemon/{low}/frames.asm"{nl}')

    # move it after the anchor
    appended = old + [const]
    order = list(old)
    order.insert(order.index(anchor) + 1, const)
    keys = {R.key(n): n for n in appended}
    problems = []
    R.rewrite_constants(files, order)
    R.rewrite_tables(files, appended, order, keys, problems)
    R.rewrite_icons(files, order)
    R.rewrite_frames(files, order)
    if problems:
        sys.exit("table entries do not match their species:\n  " + "\n  ".join(problems))

    # pokemon_order.txt and the ported-evolutions test
    otext = files.get("pokemon_order.txt")
    header = "".join(l for l in otext.splitlines(keepends=True) if l.startswith("#"))
    files.set("pokemon_order.txt", header + "".join(f"{n}\n" for n in order))
    tpath = "tests/emulator/test_16bit_evos_pointers.py"
    pairs = [(const, e[-1]) for e in evos] + [(p, const) for p in spec.get("pre", [])]
    if pairs:
        t = files.get(tpath)
        t = re.sub(r"(PORTED_EVOLUTIONS = \[.*?)(\n\])",
                   lambda m: m[1] + "".join(f'\n    ("{a}", "{b}"),' for a, b in pairs) + m[2], t, count=1, flags=re.S)
        files.set(tpath, t)

    print(f"{const}: #{order.index(const) + 1}, after {anchor}; name {name}, cry {cry}, pals {icon_pals}")
    print(f"  follower: {follower}, mini: {mini}, footprint: {foot}, evo move: {evo_move}")
    for r in report:
        print("  " + r)
    if dry:
        print("dry run:", ", ".join(sorted(files.changed())[:8]), "...")
        return
    files.write()
    print(f"  {len(files.changed())} files written")


def base_name(repo, repo_key, src, slabel):
    t = (repo / "data/pokemon/names.asm").read_text(encoding="utf-8")
    if repo_key == "tk":
        names = re.findall(r'dname "([^"]+)"', t)
        consts_ = re.findall(r"^\s*const (\w+)", (repo / "constants/pokemon_constants.asm").read_text(encoding="utf-8"), re.M)
        return names[consts_.index(src.upper())]
    names = re.findall(r'^\s*db "([^"]+)"', t.split("PokemonNames::")[1], re.M)
    consts_ = re.findall(r"^\s*const (\w+)", (repo / "constants/pokemon_constants.asm").read_text(encoding="utf-8").split("const_def 1")[1], re.M)
    return names[consts_.index(src.upper())].rstrip("@")


# ---- cries --------------------------------------------------------------------------

LEGACY_PITCHES = ["__", "C_", "C#", "D_", "D#", "E_", "F_", "F#", "G_", "G#", "A_", "A#", "B_"]


def legacy_note(a, b):
    """The byte of a legacy `sound`/`noise` pitch (a name or number) and length."""
    pitch = LEGACY_PITCHES.index(a) if a in LEGACY_PITCHES else int(a.replace("$", "0x"), 0)
    return pitch << 4 | (int(b, 0) - 1)


def convert_cry_line(line, rename):
    """One line of a legacy pokecrystal cry as JA's audio macros (same bytes)."""
    m = re.match(r"(\s*)(\w+)\s*(.*?)\s*(;.*)?$", line)
    if not m or line.lstrip().startswith(";") or not line.strip():
        return line
    ind, cmd, args, _ = m.groups()
    a = [x.strip() for x in args.split(",")] if args else []
    a = [rename.get(x, x) for x in a]
    if cmd in ("sound", "noise"):
        env = int(a[2].replace("$", "0x"), 0)
        new = "square_note" if cmd == "sound" else "noise_note"
        return f"{ind}{new} {legacy_note(a[0], a[1])}, {env >> 4}, {env & 15}, {a[3]}"
    if cmd == "dutycycle":
        return f"{ind}duty_cycle {int(a[0].replace('$', '0x'), 0)}"
    if cmd == "sound_duty" and len(a) == 4:
        return f"{ind}duty_cycle_pattern {a[3]}, {a[2]}, {a[1]}, {a[0]}"
    if cmd == "loopchannel":
        return f"{ind}sound_loop {a[0]}, {a[1]}"
    if cmd == "callchannel":
        return f"{ind}sound_call {a[0]}"
    if cmd == "endchannel":
        return f"{ind}sound_ret"
    sys.exit(f"cry: unknown command {line.strip()}")


def port_cry(files, repo, cry_const):
    """Copy a cry from a legacy-macro repo: constant, pointer and data."""
    text = src_text(repo, "audio/cries*.asm")
    lines = text.splitlines()
    tops = {m: i for i, l in enumerate(lines) if (m := (re.match(r"^(\w+):", l) or [None, None])[1])}

    def body(label):
        i = tops[label] + 1
        out = []
        while i < len(lines) and not re.match(r"^\w+:", lines[i]):
            out.append(lines[i])
            i += 1
        while out and not out[-1].strip():
            out.pop()
        return out

    consts_ = re.findall(r"^\s*const (CRY_\w+)", (repo / "constants/cry_constants.asm").read_text(encoding="utf-8"), re.M)
    ptrs = re.findall(r"^\s*dba (\w+)", (repo / "audio/cry_pointers.asm").read_text(encoding="utf-8"), re.M)
    head = ptrs[consts_.index(cry_const)]
    ja_text = "".join(p.read_text(encoding="utf-8") for p in (ROOT / "audio").glob("cries*.asm"))
    # legacy macros (musicheader, callchannel) are converted; JA-style ones are copied
    modern = any("channel_count" in l for l in body(head))
    refs = (r"(?:channel\s+\d+,|sound_call|sound_jump|sound_loop\s+\d+,)\s*(\w+)" if modern else
            r"(?:musicheader\s+\d+,\s*\d+,|callchannel|loopchannel\s+\d+,)\s*(\w+)")
    order, todo = [], [head]
    while todo:
        lab = todo.pop(0)
        if lab in order:
            continue
        order.append(lab)
        for l in body(lab):
            todo += re.findall(refs, l)
    # every label gets the cry's own prefix so it cannot clash with JA's
    def own(lab):
        if lab.lower().startswith(head.lower()):
            return head + lab[len(head):]
        return f"{head}_{lab.removeprefix('Cry_')}"
    rename = {lab: own(lab) for lab in order}
    for lab in rename.values():
        if re.search(rf"^{lab}:", ja_text, re.M):
            sys.exit(f"{lab} already in audio/cries.asm")
    out = [f"\n{head}:"]
    hdr = [l for l in body(head) if l.strip()]
    if modern:
        relabel = lambda l: re.sub(r"\b\w+\b", lambda m: rename.get(m[0], m[0]), l).rstrip()
        out += [relabel(l) for l in hdr]
        for lab in order[1:]:
            out.append(f"\n{rename[lab]}:")
            out += [relabel(l) for l in body(lab)]
    else:
        out.append(f"\tchannel_count {re.search(r'musicheader\s+(\d+)', hdr[0])[1]}")
        for l in hdr:
            n, ch, lab = re.search(r"musicheader\s+(\d+),\s*(\d+),\s*(\w+)", l).groups()
            out.append(f"\tchannel {ch}, {rename[lab]}")
        for lab in order[1:]:
            out.append(f"\n{rename[lab]}:")
            out += [convert_cry_line(l, rename) for l in body(lab)]
    # "Cries" is full: ported cries get their own section (the pointers are dba)
    ported = "audio/cries_ported.asm"
    if not (ROOT / ported).exists() and ported not in files.new:
        new_file(files, ported, "; Cries ported from other repos (see tools/port_pokemon.py)\n")
        append_text(files, "audio.asm", f'\n\nSECTION "Ported Cries", ROMX\n\nINCLUDE "{ported}"\n')
    append_text(files, ported, "\n".join(out) + "\n")
    path = "constants/cry_constants.asm"
    files.set(path, files.get(path).replace("DEF NUM_CRIES EQU", f"\tconst {cry_const}\nDEF NUM_CRIES EQU", 1))
    path = "audio/cry_pointers.asm"
    files.set(path, re.sub(r"(\n)(\s*assert_table_length NUM_CRIES)", rf"\1\tdba {head}\n\2", files.get(path), count=1))
    note(f"cry {cry_const} ported from {repo.name} ({len(order)} blocks)")


# ---- graphics builders --------------------------------------------------------------

def gray_shades(path):
    _, _, px = read_rgba(path)
    return [[0 if s is None else s for s in row] for row in shades_by_lum(px)]


def make_icon(repo, src, low):
    write_gray8(ROOT / f"gfx/icons/{low}.png", gray_shades(repo / f"gfx/icons/{src}.png"))


def make_footprint(repo, src, low, alt):
    tries = [(r, n) for n in [src] + ([alt] if alt else []) for r in [repo] + [r for r in REPOS.values() if r != repo]]
    for r, name in tries:
        p = r / f"gfx/footprints/{name}.png"
        if p.exists():
            rows = gray_shades(p)
            write_gray8(ROOT / f"gfx/footprints/{low}.png", [[0 if v < 2 else 3 for v in row] for row in rows])
            if name != src or r != repo:
                note(f"footprint from {r.name} {name}")
            return low
    note("footprint: blank")
    return "blank"


def mask_from(rows, opaque=None):
    """Mask rows (1 transparent, 0 opaque). Without an alpha map, white pixels
    reached from the border are transparent."""
    h, w = len(rows), len(rows[0])
    if opaque is not None:
        return [[0 if opaque[y][x] else 1 for x in range(w)] for y in range(h)]
    out = [[0] * w for _ in range(h)]
    for top in range(0, h, 16):
        seen = set()
        stack = [(x, y) for y in range(top, top + 16) for x in range(w)
                 if (x in (0, w - 1) or y in (top, top + 15)) and rows[y][x] == 0]
        while stack:
            x, y = stack.pop()
            if (x, y) in seen or not (0 <= x < w and top <= y < top + 16) or rows[y][x] != 0:
                continue
            seen.add((x, y))
            stack += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
        for x, y in seen:
            out[y][x] = 1
    return out


def read_gbcpal(path):
    """The 4 colours of a .gbcpal (little-endian RGB555) as 8-bit RGB."""
    data = Path(path).read_bytes()
    words = [data[i] | data[i + 1] << 8 for i in range(0, len(data), 2)]
    return [rgb5((w & 31, w >> 5 & 31, w >> 10 & 31)) for w in words]


def icon_pal(colors):
    """The PAL_ICON_* name nearest a pic's middle colours."""
    import colorsys
    mids = colors[1:3] if len(colors) == 4 else colors[:2]
    hsv = [colorsys.rgb_to_hsv(*(v / 255 for v in c)) for c in mids]
    h, s, v = hsv[0]
    if s < 0.2 and hsv[1][1] >= 0.3:
        h, s, v = hsv[1]
    if s < 0.2:
        return "GRAY"
    deg = h * 360
    if deg < 15 or deg >= 340:
        return "RED"
    if deg < 35:
        return "BROWN" if v < 0.75 else "RED"
    if deg < 70:
        return "YELLOW"
    if deg < 165:
        return "GREEN"
    if deg < 255:
        return "BLUE"
    if deg < 300:
        return "PURPLE"
    return "PINK"


def copy_pics(sdir, gdir, spec):
    """Copy a species' pics, anims and shiny palette. Returns the shades of the
    first front frame and of the back pic."""
    gdir.mkdir(exist_ok=True)
    for f in ("anim.asm", "anim_idle.asm", "shiny.pal"):
        shutil.copyfile(sdir / f, gdir / f)
    if (sdir / "normal.pal").exists():
        palette = [(255, 255, 255)] + [rgb5(c) for c in read_pal(sdir / "normal.pal")] + [(0, 0, 0)]
        front, _ = pic_shades(sdir / "front.png")
    elif (sdir / "front.gbcpal").exists() and not (sdir / "front.gbcpal").stat().st_size < 8:
        palette = [(255, 255, 255)] + read_gbcpal(sdir / "front.gbcpal")[1:3] + [(0, 0, 0)]
        front, _ = pic_shades(sdir / "front.png", palette)
    else:
        front, own = pic_shades(sdir / "front.png")
        if not (own and len(own) == 4):
            sys.exit("no colours for the pic")
        palette = [(255, 255, 255)] + [tuple(c) for c in own[1:3]] + [(0, 0, 0)]
    if spec.get("reverse_pal"):  # timkun55's `tools/gbcpal --reverse`
        palette[1], palette[2] = palette[2], palette[1]
        front = [[{1: 2, 2: 1}.get(v, v) for v in row] for row in front]
    write_indexed(gdir / "front.png", front, palette)
    back, _ = pic_shades(sdir / "back.png", palette)
    write_indexed(gdir / "back.png", back, palette)
    return front[:len(front[0])], back[:len(back[0])]


# ---- shrinking battle pics into 16x16 frames ----------------------------------------

def foreground(shades):
    """True where a pic is not white background reached from its border."""
    h, w = len(shades), len(shades[0])
    bg = [[False] * w for _ in range(h)]
    stack = [(x, y) for y in range(h) for x in range(w) if x in (0, w - 1) or y in (0, h - 1)]
    while stack:
        x, y = stack.pop()
        if not (0 <= x < w and 0 <= y < h) or bg[y][x] or shades[y][x] != 0:
            continue
        bg[y][x] = True
        stack += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    return [[not b for b in row] for row in bg]


def shrink(shades, max_w, max_h):
    """Area-sample a pic's foreground into at most max_w x max_h (None transparent)."""
    fg = foreground(shades)
    ys = [y for y, row in enumerate(fg) if any(row)]
    xs = [x for x in range(len(fg[0])) if any(row[x] for row in fg)]
    x0, y0, bw, bh = xs[0], ys[0], xs[-1] - xs[0] + 1, ys[-1] - ys[0] + 1
    s = max(bw / max_w, bh / max_h, 1.0)
    tw, th = min(max_w, max(1, round(bw / s))), min(max_h, max(1, round(bh / s)))
    out = []
    for j in range(th):
        ya, yb = y0 + int(j * bh / th), y0 + max(int(j * bh / th) + 1, int((j + 1) * bh / th))
        row = []
        for i in range(tw):
            xa, xb = x0 + int(i * bw / tw), x0 + max(int(i * bw / tw) + 1, int((i + 1) * bw / tw))
            cells = [shades[y][x] for y in range(ya, yb) for x in range(xa, xb) if fg[y][x]]
            if len(cells) < 0.45 * (yb - ya) * (xb - xa):
                row.append(None)
                continue
            mean = sum(cells) / len(cells)
            row.append(1 if mean < 1.6 else 2 if mean < 2.5 else 3)
        out.append(row)
    return out


def frame16(small, drop=0):
    """A shrunk pic centred at the bottom of a 16x16 frame with a black outline.
    Returns (shades with 0 for transparent, mask with 1 for transparent)."""
    grid = [[None] * 16 for _ in range(16)]
    th, tw = len(small), len(small[0])
    ox, oy = (16 - tw) // 2, 15 - th + drop - 1
    for j in range(th):
        for i in range(tw):
            grid[oy + j][ox + i] = small[j][i]
    lined = [row[:] for row in grid]
    for y in range(16):
        for x in range(16):
            if grid[y][x] is None and any(0 <= x + dx < 16 and 0 <= y + dy < 16 and grid[y + dy][x + dx] is not None
                                          for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                lined[y][x] = 3
    return ([[0 if v is None else v for v in row] for row in lined],
            [[1 if v is None else 0 for v in row] for row in lined])


def shrunk_frames(pic):
    """Two 16x16 frames of a pic, the second a pixel lower."""
    small = shrink(pic, 14, 13)
    return [frame16(small), frame16(small, 1)]


def make_cc_icon(icon_src, front, low):
    """Icon art from another repo if given, else shrunk from the front pic.
    True if the art came from a file."""
    if icon_src:
        p = HOME / icon_src
        w, h, _ = read_rgba(p)
        if (w, h) != (16, 32):
            sys.exit(f"{p}: icon is {w}x{h}")
        write_gray8(ROOT / f"gfx/icons/{low}.png", gray_shades(p))
        note(f"icon from {icon_src}")
        return True
    frames = shrunk_frames(front)
    write_gray8(ROOT / f"gfx/icons/{low}.png", [r for f in frames for r in f[0]])
    note("icon shrunk from the front pic")
    return False


def make_shrunk_mini(front, low):
    frames = shrunk_frames(front)
    write_gray8(ROOT / f"gfx/minis/{low}.png", [r for f in frames for r in f[0]])
    write_gray1(ROOT / f"gfx/minis/{low}_mask.png", [r for f in frames for r in f[1]])
    note("mini shrunk from the front pic")
    return "own"


def replace_pics(const, repo_key, src):
    low = const.lower()
    gdir = ROOT / "gfx/pokemon" / low
    if not gdir.exists():
        sys.exit(f"{const} has no pics to replace")
    copy_pics(REPOS[repo_key] / "gfx/pokemon" / src, gdir, {})
    for f in ("front.2bpp", "front.dimensions", "front.animated.2bpp", "front.animated.2bpp.lz",
              "front.animated.tilemap", "back.2bpp", "back.2bpp.lz", "front.gbcpal",
              "bitmask.asm", "frames.asm"):
        (gdir / f).unlink(missing_ok=True)
    print(f"{const}: pics, anims and shiny palette from {REPOS[repo_key].name} {src}")


def make_follower(repo_key, repo, src, low, wilds, pics=None):
    dst = ROOT / f"gfx/followers/{low}.png"
    dmask = ROOT / f"gfx/followers/{low}_mask.png"
    if repo_key == "tk" and (repo / f"gfx/followers/{src}.png").exists():
        write_gray8(dst, gray_shades(repo / f"gfx/followers/{src}.png"))
        _, _, mpx = read_rgba(repo / f"gfx/followers/{src}_mask.png")
        write_gray1(dmask, [[1 if lum(c) >= 128 else 0 for c in row] for row in mpx])
        return "timkun55"
    for name in [wilds] if wilds else []:
        p = WILDS / name / "overworld.png"
        if p.exists():
            w, h, px = read_rgba(p)
            shades = shades_by_lum(px)
            frames = [[row[f * 16:(f + 1) * 16] for row in shades] for f in range(w // 16)]
            frames.reverse()  # pokewilds: side walk, side, up walk, up, down walk, down
            rows = [row for fr in frames for row in fr]
            write_gray8(dst, [[0 if v is None else v for v in row] for row in rows])
            write_gray1(dmask, [[1 if v is None else 0 for v in row] for row in rows])
            return f"pokewilds {name}"
    if pics:
        # JA order: down, down walk, up, up walk, side, side walk
        front, back = pics
        frames = shrunk_frames(front) + shrunk_frames(back) + shrunk_frames(front)
        write_gray8(dst, [r for f in frames for r in f[0]])
        write_gray1(dmask, [r for f in frames for r in f[1]])
        note("follower shrunk from the battle pics")
        return "pics"
    icon = gray_shades(ROOT / f"gfx/icons/{low}.png")
    rows = icon * 3
    write_gray8(dst, rows)
    write_gray1(dmask, mask_from(rows))
    note("follower built from the party icon")
    return "icon"


def make_mini(repo_key, repo, src, low):
    p = repo / f"gfx/minis/{src}.png"
    if repo_key == "tk" and p.exists():
        shutil.copyfile(p, ROOT / f"gfx/minis/{low}.png")
        shutil.copyfile(repo / f"gfx/minis/{src}_mask.png", ROOT / f"gfx/minis/{low}_mask.png")
        return "own"
    return "icon"


if __name__ == "__main__":
    try:
        if sys.argv[1] == "--replace-pics":
            replace_pics(sys.argv[2], sys.argv[3], sys.argv[4] if len(sys.argv) > 4 else sys.argv[2].lower())
        else:
            main()
    except R.Abort as e:
        sys.exit(f"error: {e}")
