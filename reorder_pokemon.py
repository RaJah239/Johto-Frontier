#!/usr/bin/env python3
"""Reorder the Pokémon species numbering (constants/pokemon_constants.asm).

*** Try --dry-run first. It lists every species whose number changes, every
*** file that would change and the bank usage, and writes nothing.

    python3 reorder_pokemon.py --init      write pokemon_order.txt (current order)
    (edit pokemon_order.txt: one species constant per line, top line is #1)
    python3 reorder_pokemon.py --dry-run   preview the reorder
    python3 reorder_pokemon.py             rewrite the files
    python3 reorder_pokemon_check.py       build both ROMs, run the species tests

Every species-indexed table entry moves with its species: base data, names,
cries, evos/attacks, egg moves, evolution moves, dex entries, pics, palettes,
pic animation pointers and frames, footprints, party icons, minis, icon
palettes and followers. NewPokedexOrder is rewritten in the new order, so the
Pokédex number is the constant. Graphics and data files are referred to by
label or path, so none are moved or renamed. It only reorders: the species in
pokemon_order.txt must be exactly the ones in the constants.

It refuses to run with uncommitted changes (other than this script and
pokemon_order.txt), so `git checkout -- .` always undoes a reorder. The bank
check reads johtofrontier.map, so build once before the first reorder.
"""

import argparse
import re
import subprocess
import sys
from pathlib import Path

# ---- Bank splits: edit these -------------------------------------------------
# Party icons fill ROM banks in species order ("Mon Icons 1"-"4").
# Name the first species of each bank after the first.
ICON_BANK_FIRSTS = ("WHIMSICOTT", "CHARMELEON", "EXEGGCUTE")
# Pic animation frames fill three ROM banks in species order (KantoFrames,
# JohtoFrames, then Frames3). Name the first species of the second bank
# (JOHTO_POKEMON) and of the third (FRAMES_3_POKEMON).
FRAMES_BANK_2_FIRST = "SLOWPOKE"
FRAMES_BANK_3_FIRST = "SNEASEL"
# ------------------------------------------------------------------------------

ROOT = Path(__file__).resolve().parent
ORDER_FILE = ROOT / "pokemon_order.txt"
CONSTANTS = "constants/pokemon_constants.asm"
ICONS = "gfx/icons.asm"
KANTO_FRAMES = "gfx/pokemon/kanto_frames.asm"
JOHTO_FRAMES = "gfx/pokemon/johto_frames.asm"
FRAMES_3 = "gfx/pokemon/frames_3.asm"
FRAME_MARKERS = ("JOHTO_POKEMON", "FRAMES_3_POKEMON")
ICON_BANK_CODE = "engine/gfx/mon_icons.asm"
ICON_POINTERS = "data/pokemon/icon_pointers.asm"
FRAME_POINTERS = "gfx/pokemon/frame_pointers.asm"
DEX_ORDER = "data/pokemon/dex_order_new.asm"
BASE_STATS = "data/pokemon/base_stats.asm"
MAP_FILE = "johtofrontier.map"
BANK_SIZE = 0x4000
UNCHECKED = {"pokemon_order.txt", "reorder_pokemon.py", "reorder_pokemon_check.py"}

# Tables with one entry per species: file, table label, regex for the line an
# entry starts with (or its number of lines), and how many entries come before
# species 1 (index 0).
TABLES = [
    (BASE_STATS, "BaseData", r'INCLUDE "data/pokemon/base_stats/', 0),
    ("data/pokemon/names.asm", "PokemonNames", r'db "', 0),
    ("data/pokemon/cries.asm", "PokemonCries", r"mon_cry\b", 0),
    ("data/pokemon/evos_attacks_pointers.asm", "EvosAttacksPointers", r"dba\b", 0),
    ("data/pokemon/egg_move_pointers.asm", "EggMovePointers", r"dw\b", 0),
    ("data/pokemon/evolution_moves.asm", "EvolutionMoves", r"dw\b", 0),
    ("data/pokemon/dex_entry_pointers.asm", "PokedexDataPointerTable", r"dba\b", 0),
    ("data/pokemon/pic_pointers.asm", "PokemonPicPointers", 2, 0),  # front, back
    ("data/pokemon/palettes.asm", "PokemonPalettes", 2, 2),  # normal, shiny; index 0 is 4 RGB lines
    ("data/pokemon/menu_icon_pals.asm", "MonMenuIconPals", r"icon_pals\b", 0),
    ("data/pokemon/icon_pointers.asm", "IconPointers", r"dw\b", 1),
    ("data/pokemon/mini_icon_pointers.asm", "MiniIconPointers", r"mini_gfx\b", 1),
    ("data/pokemon/mini_icon_pointers.asm", "MiniMaskPointers", r"mini_gfx\b", 1),
    ("data/pokemon/followers.asm", "FollowerGraphics", r"dba\b", 0),
    ("gfx/footprints.asm", "Footprints", r"INCBIN\b", 0),
    ("gfx/pokemon/anim_pointers.asm", "AnimationPointers", r"dw\b", 0),
    ("gfx/pokemon/idle_pointers.asm", "AnimationIdlePointers", r"dw\b", 0),
    ("gfx/pokemon/bitmask_pointers.asm", "BitmasksPointers", r"dw\b", 0),
    ("gfx/pokemon/frame_pointers.asm", "FramesPointers", r"dw\b", 0),
]

# label suffixes that name a species' entry, for the sanity check
SUFFIXES = ("", "icon", "frames", "evosattacks", "eggmoves", "frontpic", "backpic",
            "pokedexentry", "mini", "minimask", "animation", "animationidle", "bitmasks")
ICON_LINE = re.compile(r'(\w+)::\s*INCBIN "gfx/icons/')
FRAMES_LINE = re.compile(r"(\w+Frames):\s*INCLUDE")


class Abort(Exception):
    pass


def key(name):
    return re.sub(r"[^a-z0-9]", "", name.lower())


class Files:
    """Reads repo files once and keeps the rewritten text in memory."""

    def __init__(self):
        self.old, self.new = {}, {}

    def get(self, path):
        if path not in self.new:
            with open(ROOT / path, encoding="utf-8", newline="") as f:
                self.old[path] = self.new[path] = f.read()
        return self.new[path]

    def lines(self, path):
        return self.get(path).splitlines(keepends=True)

    def old_lines(self, path):
        self.get(path)
        return self.old[path].splitlines(keepends=True)

    def nl(self, path):
        return "\r\n" if "\r\n" in self.get(path) else "\n"

    def set(self, path, text):
        self.get(path)
        self.new[path] = text

    def changed(self):
        return [p for p in self.new if self.new[p] != self.old[p]]

    def write(self):
        for path in self.changed():
            with open(ROOT / path, "w", encoding="utf-8", newline="") as f:
                f.write(self.new[path])


# ---- constants ------------------------------------------------------------------

def constants_block(files):
    return constants_split(files.lines(CONSTANTS))


def constants_names(lines):
    return constants_split(lines)[3]


def constants_split(lines):
    start = next(i for i, l in enumerate(lines) if re.match(r"\s*const_def 1\b", l))
    end = next(i for i in range(start, len(lines)) if lines[i].startswith("DEF NUM_POKEMON"))
    names = []
    for line in lines[start + 1:end]:
        m = re.match(r"\s*const\s+(\w+)", line)
        if m:
            names.append(m[1])
        elif line.strip() and not line.strip().startswith(";") \
                and not any(line.startswith(f"DEF {m} ") for m in FRAME_MARKERS):
            raise Abort(f"{CONSTANTS}: unexpected line in the species list: {line.strip()}")
    return lines, start, end, names


def current_order(files):
    return constants_block(files)[3]


def rewrite_constants(files, order):
    lines, start, end, _ = constants_block(files)
    nl = files.nl(CONSTANTS)
    first, third = order.index(FRAMES_BANK_2_FIRST), order.index(FRAMES_BANK_3_FIRST)
    marks = {first: ("second", third - first, FRAME_MARKERS[0]),
             third: ("third", len(order) - third, FRAME_MARKERS[1])}
    out = lines[:start + 1]
    for i, name in enumerate(order):
        if i in marks:
            which, count, marker = marks[i]
            out += [nl, f"\t; {which} {count} pokemon{nl}", f"DEF {marker} EQU const_value{nl}"]
        out.append(f"\tconst {name.ljust(12)} ; {i + 1:x}{nl}")
    text = "".join(out + lines[end:])
    text = re.sub(r"(\t; first )\d+( pokemon)", rf"\g<1>{first}\g<2>", text, count=1)
    files.set(CONSTANTS, text)


# ---- species-indexed tables --------------------------------------------------------

def split_table(lines, path, label, entry, skip):
    """(prefix lines, [entry lines] per species, suffix lines). Comments and blank
    lines go with the entry after them; other lines with the entry before."""
    head = re.compile(rf"\s*table_width\b.*,\s*{label}\s*(;.*)?$|{label}::?\s*$")
    size = entry if isinstance(entry, int) else None
    entry = re.compile(rf"\s*{entry}") if size is None else None
    code = 0
    try:
        start = next(i for i, l in enumerate(lines) if head.match(l))
        end = next(i for i in range(start, len(lines))
                   if re.match(r"\s*assert_table_length\b", lines[i]))
    except StopIteration:
        raise Abort(f"{path}: table {label} not found") from None
    prefix, chunks, pending = lines[:start + 1], [], []
    for line in lines[start + 1:end]:
        if not chunks and re.match(r"\s*table_width\b", line):
            prefix.append(line)
            continue
        stripped = line.strip()
        is_code = bool(stripped) and not stripped.startswith(";")
        if size is not None:
            starts = is_code and code % size == 0
            code += is_code
        else:
            starts = bool(entry.match(line))
        if starts:
            chunks.append(pending + [line])
            pending = []
        elif not chunks:
            prefix.append(line)
        elif not stripped or stripped.startswith(";"):
            pending.append(line)
        else:
            chunks[-1].append(line)
    for chunk in chunks[:skip]:
        prefix += chunk
    return prefix, chunks[skip:], pending + lines[end:]


def mentions(text, keys):
    """The species a table entry names by label, path or comment."""
    found = set()
    for token in re.findall(r"[A-Za-z][A-Za-z0-9_]*", text):
        if token.startswith(("CRY_", "PAL_")):
            continue
        k = key(token)
        if k.startswith("follower"):
            k = k[len("follower"):]
        for suffix in SUFFIXES:
            if k.endswith(suffix) and k[:len(k) - len(suffix)] in keys:
                found.add(keys[k[:len(k) - len(suffix)]])
    return found


def check_names(where, chunks, names, keys, problems):
    """An entry that names species must name its own, or the base of a form
    (URSALUNA_B's name is Ursaluna's)."""
    for name, chunk in zip(names, chunks):
        found = mentions("".join(chunk), keys)
        if found and not any(key(name).startswith(key(f)) for f in found):
            problems.append(f"{where}: entry for {name} names {', '.join(sorted(found))}")


def pointer_labels(lines, path, label, skip):
    """The label each species' entry points to, in table order."""
    chunks = split_table(lines, path, label, r"dw\b", skip)[1]
    return [re.search(r"\bdw (\w+)", "".join(chunk))[1] for chunk in chunks]


def permute(chunks, old, order):
    pos = {name: i for i, name in enumerate(old)}
    return [chunks[pos[name]] for name in order]


def flat(chunks):
    return [line for chunk in chunks for line in chunk]


def rewrite_tables(files, old, order, keys, problems):
    for path, label, entry, skip in TABLES:
        prefix, chunks, suffix = split_table(files.lines(path), path, label, entry, skip)
        if len(chunks) != len(old):
            raise Abort(f"{path}: {label} has {len(chunks)} entries, expected {len(old)}")
        check_names(f"{path} {label}", chunks, old, keys, problems)
        new = permute(chunks, old, order)
        files.set(path, "".join(prefix + flat(new) + suffix))
        if path == BASE_STATS:
            rewrite_base_species(files, new, order, problems)

    prefix, chunks, suffix = split_table(files.lines(DEX_ORDER), DEX_ORDER, "NewPokedexOrder", r"dw\b", 0)
    if len(chunks) != len(old):
        raise Abort(f"{DEX_ORDER}: has {len(chunks)} entries, expected {len(old)}")
    nl = files.nl(DEX_ORDER)
    files.set(DEX_ORDER, "".join(prefix + [f"\tdw {name}{nl}" for name in order] + suffix))


def rewrite_base_species(files, chunks, order, problems):
    """The `base_species NAME ; number` comment that tools/content_tools.py checks."""
    for number, (name, chunk) in enumerate(zip(order, chunks), 1):
        path = re.search(r'INCLUDE "([^"]+)"', "".join(chunk))[1]
        text, n = re.subn(rf"(base_species\s+{name}\s*;\s*)\d+", rf"\g<1>{number}", files.get(path))
        if n != 1:
            problems.append(f"{path}: no `base_species {name} ; number` line")
        files.set(path, text)


# ---- icon and frames banks ---------------------------------------------------------

def take(lines, i, pattern, stop):
    out = []
    while i < len(lines) and pattern.match(lines[i]) and not (stop and lines[i].startswith(stop)):
        out.append(lines[i])
        i += 1
    return out, i


def gap(lines, i, pattern, path):
    j = i
    while j < len(lines) and not pattern.match(lines[j]):
        if lines[j].strip() and not lines[j].startswith("SECTION"):
            raise Abort(f"{path}: unexpected line between icon sections: {lines[j].strip()}")
        j += 1
    return lines[i:j], j


def split_icons(lines):
    """(head, [icon lines per bank], [gaps between banks], tail from EggIcon)."""
    null = next(i for i, l in enumerate(lines) if l.startswith("NullIcon::"))
    banks, gaps, i = [], [], null + 1
    count = len(ICON_BANK_FIRSTS) + 1
    for bank in range(count):
        icons, i = take(lines, i, ICON_LINE, "EggIcon")
        banks.append(icons)
        if bank < count - 1:
            between, i = gap(lines, i, ICON_LINE, ICONS)
            if f'"Mon Icons {bank + 2}"' not in "".join(between):
                raise Abort(f'{ICONS}: expected SECTION "Mon Icons {bank + 2}"')
            gaps.append(between)
    if not lines[i].startswith("EggIcon::"):
        raise Abort(f"{ICONS}: expected EggIcon after the species icons")
    return lines[:null + 1], banks, gaps, lines[i:]


def split_frames(lines, path, stop):
    first = next(i for i, l in enumerate(lines) if FRAMES_LINE.match(l))
    entries, i = take(lines, first, FRAMES_LINE, stop)
    rest = lines[i:]
    if stop and not (rest and rest[0].startswith(stop)):
        raise Abort(f"{path}: expected {stop} after the species frames")
    if not stop and any(l.strip() for l in rest):
        raise Abort(f"{path}: unexpected line after the frames: {rest[0].strip()}")
    return lines[:first], entries, rest


def by_label(lines, pattern, labels, where):
    """The definition lines in the order of labels (each label once)."""
    found = {pattern.match(line)[1]: line for line in lines}
    if len(set(labels)) != len(labels) or set(found) != set(labels):
        extra = sorted(set(found) ^ set(labels)) or ["a label used twice"]
        raise Abort(f"{where}: definitions and pointers differ: {', '.join(extra[:10])}")
    return [found[label] for label in labels]


def icon_labels(lines):
    return pointer_labels(lines, ICON_POINTERS, "IconPointers", 1)


def frame_labels(lines):
    return pointer_labels(lines, FRAME_POINTERS, "FramesPointers", 0)


def rewrite_icons(files, order):
    """Icons go in IconPointers order (already rewritten), split into the banks."""
    head, banks, gaps, tail = split_icons(files.lines(ICONS))
    new = by_label(flat(banks), ICON_LINE, icon_labels(files.lines(ICON_POINTERS)), ICONS)
    cuts = [0] + [order.index(f) for f in ICON_BANK_FIRSTS] + [len(new)]
    out = list(head)
    for k in range(len(cuts) - 1):
        out += (gaps[k - 1] if k else []) + new[cuts[k]:cuts[k + 1]]
    files.set(ICONS, "".join(out + tail))

    text = files.get(ICON_BANK_CODE)
    for bank, first in enumerate(ICON_BANK_FIRSTS, 2):
        text, n = re.subn(
            rf"(sub LOW\()\w+(\)\s*\n\s*ld a, h\s*\n\s*sbc HIGH\()\w+"
            rf"(\) ; first species in \"Mon Icons {bank}\")",
            rf"\g<1>{first}\g<2>{first}\g<3>", text)
        if n != 1:
            raise Abort(f'{ICON_BANK_CODE}: GetIconBank check for "Mon Icons {bank}" not found')
    files.set(ICON_BANK_CODE, text)


def rewrite_frames(files, order):
    """Frames go in FramesPointers order (already rewritten), split into the banks."""
    khead, kanto, krest = split_frames(files.lines(KANTO_FRAMES), KANTO_FRAMES, None)
    jhead, johto, jrest = split_frames(files.lines(JOHTO_FRAMES), JOHTO_FRAMES, None)
    head3, third, tail3 = split_frames(files.lines(FRAMES_3), FRAMES_3, "EggFrames")
    new = by_label(kanto + johto + third, FRAMES_LINE, frame_labels(files.lines(FRAME_POINTERS)), "frames")
    a, b = order.index(FRAMES_BANK_2_FIRST), order.index(FRAMES_BANK_3_FIRST)
    count = lambda head, n: re.sub(r"; \d+ mons", f"; {n} mons", "".join(head), count=1)
    files.set(KANTO_FRAMES, count(khead, a) + "".join(new[:a] + krest))
    files.set(JOHTO_FRAMES, count(jhead, b - a) + "".join(new[a:b] + jrest))
    files.set(FRAMES_3, count(head3, len(new) - b) + "".join(new[b:] + tail3))


# ---- bank usage ---------------------------------------------------------------------

def map_sizes():
    """{label: size} for the top-level labels in johtofrontier.map, or None."""
    path = ROOT / MAP_FILE
    if not path.exists():
        return None
    sizes, labels, end = {}, [], 0

    def flush():
        labels.sort()
        for i, (addr, name) in enumerate(labels):
            after = next((a for a, _ in labels[i + 1:] if a > addr), end + 1)
            sizes[name] = after - addr
        labels.clear()

    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        m = re.match(r"\s*SECTION: \$([0-9a-fA-F]+)-\$([0-9a-fA-F]+) ", line)
        if m or re.match(r"\s*(SECTION|EMPTY|ROM|WRAM|SRAM|HRAM|VRAM|OAM|SUMMARY)", line):
            flush()
            end = int(m[2], 16) if m else 0
            continue
        m = re.match(r"\s*\$([0-9a-fA-F]+) = (\w+)\s*$", line)
        if m:
            labels.append((int(m[1], 16), m[2]))
    flush()
    return sizes


def bank_plan(files, order):
    """Per-species icon and frames sizes in the new order, or None without a map.
    Labels come from the files as they were before any rewrite."""
    sizes = map_sizes()
    if sizes is None:
        return None
    old = constants_names(files.old_lines(CONSTANTS))
    icon_label = dict(zip(old, icon_labels(files.old_lines(ICON_POINTERS))))
    frame_label = dict(zip(old, frame_labels(files.old_lines(FRAME_POINTERS))))
    wanted = [icon_label[n] for n in order] + [frame_label[n] for n in order] + ["EggIcon", "EggFrames"]
    missing = [label for label in wanted if label not in sizes]
    if missing:
        return f"{MAP_FILE} has no {missing[0]}: build first to check the banks"
    return ([sizes[icon_label[n]] for n in order], sizes["EggIcon"],
            [sizes[frame_label[n]] for n in order], sizes["EggFrames"], 2 * len(order))


def suggest_icons(icons, egg, banks):
    """(fullest bank, [first index of banks 2..]) splitting the icons evenly."""
    total = sum(icons) + egg
    cuts, run = [], 0
    for i, s in enumerate(icons):
        if run + s > total * (len(cuts) + 1) / banks and len(cuts) < banks - 1:
            cuts.append(i)
        run += s
    edges = [0] + cuts + [len(icons)]
    sizes = [sum(icons[edges[k]:edges[k + 1]]) for k in range(banks)]
    sizes[-1] += egg
    return max(sizes), cuts


def suggest_frames(frames, egg, pointers):
    total = [0]
    for s in frames:
        total.append(total[-1] + s)
    n, best = len(frames), None
    for a in range(1, n):
        for b in range(a + 1, n):
            worst = max(pointers + total[a], total[b] - total[a], total[n] - total[b] + egg)
            if best is None or worst < best[0]:
                best = (worst, a, b)
    return best


def bank_report(files, order, icon_firsts, frames_firsts):
    """(report lines, True if a bank overflows). Firsts are species names."""
    plan = bank_plan(files, order)
    if plan is None:
        return [f"No {MAP_FILE}: build first to check the banks."], False
    if isinstance(plan, str):
        return [plan], False
    icons, egg_icon, frames, egg_frames, pointers = plan
    cuts = [0] + [order.index(f) for f in icon_firsts] + [len(order)]
    f, g = (order.index(n) for n in frames_firsts)
    rows = [(f'"Mon Icons {k + 1}"', cuts[k], cuts[k + 1], sum(icons[cuts[k]:cuts[k + 1]])
             + (egg_icon if k == len(cuts) - 2 else 0)) for k in range(len(cuts) - 1)]
    rows += [
        ('"Pic Animations 2" (KantoFrames)', 0, f, pointers + sum(frames[:f])),
        ('"Pic Animations 3" (JohtoFrames)', f, g, sum(frames[f:g])),
        ('"Pic Animations 5" (Frames3)', g, len(order), sum(frames[g:]) + egg_frames),
    ]
    out, over = ["Bank usage:"], False
    for section, lo, hi, size in rows:
        flag = "  OVERFLOW" if size > BANK_SIZE else ""
        over |= bool(flag)
        out.append(f"  {section}: {order[lo]}-{order[hi - 1]} ({hi - lo}), "
                   f"${size:04x} of ${BANK_SIZE:04x}{flag}")
    if over:
        worst, icuts = suggest_icons(icons, egg_icon, len(icon_firsts) + 1)
        fworst, f, g = suggest_frames(frames, egg_frames, pointers)
        out.append("Split points that fit (set them at the top of reorder_pokemon.py):")
        out.append(f'  ICON_BANK_FIRSTS = ({", ".join(chr(34) + order[i] + chr(34) for i in icuts)})'
                   f'   (fullest icon bank ${worst:04x})')
        out.append(f'  FRAMES_BANK_2_FIRST = "{order[f]}"')
        out.append(f'  FRAMES_BANK_3_FIRST = "{order[g]}"   (fullest frames bank ${fworst:04x})')
        if max(worst, fworst) > BANK_SIZE:
            out.append("  Even these overflow: the data no longer fits in those banks.")
    return out, over


def current_splits(files):
    """The species GetIconBank starts icon banks 2 and on at, and the first species
    after JOHTO_POKEMON and FRAMES_3_POKEMON."""
    code = files.get(ICON_BANK_CODE)
    icons = tuple(re.search(rf"sbc HIGH\((\w+)\) ; first species in \"Mon Icons {bank}\"", code)[1]
                  for bank in range(2, len(ICON_BANK_FIRSTS) + 2))
    frames = tuple(re.search(rf"DEF {m} EQU const_value\s*\n\s*const (\w+)", files.get(CONSTANTS))[1]
                   for m in FRAME_MARKERS)
    return icons, frames


# ---- main ------------------------------------------------------------------------------

def read_order(old):
    if not ORDER_FILE.exists():
        raise Abort(f"no {ORDER_FILE.name}: run with --init to write the current order")
    order = []
    for n, line in enumerate(ORDER_FILE.read_text(encoding="utf-8").splitlines(), 1):
        name = line.split("#", 1)[0].strip()
        if name:
            if not re.fullmatch(r"\w+", name):
                raise Abort(f"{ORDER_FILE.name}:{n}: not a species constant: {name}")
            order.append(name)
    errors = []
    seen = set()
    for name in order:
        if name in seen:
            errors.append(f"{name} is listed twice")
        seen.add(name)
    errors += [f"{name} is not a species" for name in order if name not in old]
    errors += [f"{name} is missing" for name in old if name not in seen]
    if errors:
        raise Abort(f"{ORDER_FILE.name}: " + "; ".join(errors))
    for setting, name in tuple(("ICON_BANK_FIRSTS", n) for n in ICON_BANK_FIRSTS) + (
                          ("FRAMES_BANK_2_FIRST", FRAMES_BANK_2_FIRST),
                          ("FRAMES_BANK_3_FIRST", FRAMES_BANK_3_FIRST)):
        if name not in seen:
            raise Abort(f"{setting} = {name!r} is not a species")
    idx = [order.index(n) for n in ICON_BANK_FIRSTS]
    if not 0 < idx[0] or idx != sorted(set(idx)):
        raise Abort("ICON_BANK_FIRSTS must come after species #1, in species order")
    if not 0 < order.index(FRAMES_BANK_2_FIRST) < order.index(FRAMES_BANK_3_FIRST):
        raise Abort("FRAMES_BANK_2_FIRST must come after species #1 and before FRAMES_BANK_3_FIRST")
    return order


def write_init(old):
    header = ("# Species order: one constant per line, the top line is #1.\n"
              "# Move lines to renumber, then run: python3 reorder_pokemon.py --dry-run\n"
              "# Text after # is ignored.\n")
    ORDER_FILE.write_text(header + "".join(f"{name}\n" for name in old), encoding="utf-8", newline="\n")
    print(f"Wrote {ORDER_FILE.name} with the current {len(old)} species.")


def check_clean():
    try:
        status = subprocess.run(["git", "status", "--porcelain", "--untracked-files=no"],
                                cwd=ROOT, text=True, capture_output=True, check=True).stdout
    except (OSError, subprocess.CalledProcessError) as e:
        raise Abort(f"cannot run git status ({e})") from None
    dirty = [l[3:] for l in status.splitlines() if l[3:].strip('"') not in UNCHECKED]
    if dirty:
        raise Abort("uncommitted changes; commit or stash them first:\n  " + "\n  ".join(dirty))


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--dry-run", action="store_true", help="show what would change, write nothing")
    parser.add_argument("--init", action="store_true", help="write pokemon_order.txt from the constants")
    args = parser.parse_args()

    files = Files()
    old = current_order(files)
    if args.init:
        if ORDER_FILE.exists():
            raise Abort(f"{ORDER_FILE.name} already exists; delete it first to rewrite it")
        write_init(old)
        return 0
    order = read_order(old)
    if not args.dry_run:
        check_clean()

    keys = {key(name): name for name in old}
    problems = []
    rewrite_constants(files, order)
    rewrite_tables(files, old, order, keys, problems)
    rewrite_icons(files, order)
    rewrite_frames(files, order)
    if problems:
        raise Abort("table entries do not match their species:\n  " + "\n  ".join(problems[:30]))

    moved = [(old.index(name) + 1, i + 1, name) for i, name in enumerate(order) if old[i] != name]
    print(f"{len(moved)} of {len(order)} species change number.")
    for was, now, name in moved[:40]:
        print(f"  {name}: {was} -> {now}")
    if len(moved) > 40:
        print(f"  ... and {len(moved) - 40} more")
    changed = files.changed()
    print(f"{len(changed)} files would change:" if args.dry_run else f"{len(changed)} files changed:")
    for path in sorted(changed):
        print(f"  {path}")
    report, over = bank_report(files, order, ICON_BANK_FIRSTS,
                               (FRAMES_BANK_2_FIRST, FRAMES_BANK_3_FIRST))
    print("\n".join(report))

    if args.dry_run:
        print("Dry run: nothing written.")
        return 1 if over else 0
    if over:
        raise Abort("a bank overflows; nothing written. Change the splits above and rerun.")
    files.write()
    print("Done. Next: python3 reorder_pokemon_check.py (undo: git checkout -- .)")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Abort as e:
        sys.exit(f"error: {e}")
