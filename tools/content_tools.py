#!/usr/bin/env python3
"""Offline validation and safe editing helpers for game content."""

from __future__ import annotations

import argparse
import difflib
import re
import subprocess
import sys
import tempfile
from pathlib import Path


STATS = ("hp", "attack", "defense", "speed", "special_attack", "special_defense")
INCLUDE_RE = re.compile(r'^\s*INCLUDE\s+"(data/pokemon/base_stats/[^"\\]+\.asm)"\s*(?:;.*)?$', re.I)
IDENTITY_RE = re.compile(r"^\s*(?:db|base_species)\s+([A-Za-z_][A-Za-z0-9_]*)\s*;\s*(\d+)\s*$", re.I)
DB_RE = re.compile(r"^\s*db\s+(.+?)(?:\s*;.*)?$", re.I)
EVS_RE = re.compile(r"^\s*evs\s+(.+?)(?:\s*;.*)?$", re.I)


def pokemon_constants(root: Path) -> dict[str, int]:
    """Reuse the repository's consts.py parser for the species enum."""
    root = root.resolve()
    result = subprocess.run(
        [sys.executable, str(root / "tools/consts.py"), "constants/pokemon_constants.asm"],
        cwd=root, check=True, capture_output=True, text=True,
    )
    constants: dict[str, int] = {}
    for line in result.stdout.splitlines():
        match = re.fullmatch(r"([A-Za-z_][A-Za-z0-9_@#]*) == (\d+) == \$[0-9a-f]+", line)
        if match:
            constants[match.group(1)] = int(match.group(2))
    if not constants:
        raise ValueError("no Pokémon constants parsed from constants/pokemon_constants.asm")
    source = (root / "constants/pokemon_constants.asm").read_text(encoding="utf-8")
    species_section = source.split("DEF NUM_POKEMON", 1)[0]
    species = set(re.findall(r"^\s*const\s+([A-Za-z_][A-Za-z0-9_]*)", species_section, re.M))
    constants = {name: value for name, value in constants.items() if name in species}
    if not constants:
        raise ValueError("no species constants found before NUM_POKEMON")
    return constants


def _six_byte_values(text: str) -> list[int] | None:
    values = [part.strip() for part in text.split(",")]
    if len(values) != 6 or not all(re.fullmatch(r"\d+", value) for value in values):
        return None
    return [int(value) for value in values]


def validate(root: Path) -> list[str]:
    root = root.resolve()
    constants = pokemon_constants(root)
    errors: list[str] = []
    listing = root / "data/pokemon/base_stats.asm"
    includes: list[tuple[str, int]] = []
    for line_no, line in enumerate(listing.read_text(encoding="utf-8").splitlines(), 1):
        if line.lstrip().startswith("INCLUDE"):
            match = INCLUDE_RE.match(line)
            if not match:
                errors.append(f"{listing.relative_to(root)}:{line_no}: unsupported base-stat INCLUDE")
            else:
                includes.append((match.group(1), line_no))

    seen_paths: set[str] = set()
    seen_ids: set[int] = set()
    seen_species: set[str] = set()
    for relative, include_line in includes:
        if relative in seen_paths:
            errors.append(f"{listing.relative_to(root)}:{include_line}: duplicate INCLUDE {relative}")
            continue
        seen_paths.add(relative)
        path = root / relative
        if not path.is_file():
            errors.append(f"{listing.relative_to(root)}:{include_line}: missing file {relative}")
            continue
        lines = path.read_text(encoding="utf-8").splitlines()
        declarations = [(i, IDENTITY_RE.match(line)) for i, line in enumerate(lines) if IDENTITY_RE.match(line)]
        if len(declarations) != 1:
            errors.append(f"{relative}: expected exactly one `db/base_species SPECIES ; id` declaration")
            continue
        identity_line, identity = declarations[0]
        assert identity is not None
        symbol, raw_id = identity.groups()
        species_id = int(raw_id)
        if symbol not in constants:
            errors.append(f"{relative}:{identity_line + 1}: unknown species constant {symbol}")
        elif constants[symbol] != species_id:
            errors.append(f"{relative}:{identity_line + 1}: {symbol} is ID {constants[symbol]}, file declares {species_id}")
        if species_id in seen_ids:
            errors.append(f"{relative}:{identity_line + 1}: duplicate species ID {species_id}")
        seen_ids.add(species_id)
        if symbol in seen_species:
            errors.append(f"{relative}:{identity_line + 1}: duplicate species {symbol}")
        seen_species.add(symbol)

        base_row = None
        ev_row = None
        for line in lines[identity_line + 1:]:
            if base_row is None:
                match = DB_RE.match(line)
                if match:
                    base_row = (line, _six_byte_values(match.group(1)))
                    continue
            if ev_row is None:
                match = EVS_RE.match(line)
                if match:
                    parts = [item.strip() for item in match.group(1).split(",")]
                    if len(parts) == 6 and all(re.fullmatch(r"\d+", item) for item in parts):
                        ev_row = [int(item) for item in parts]
                    else:
                        ev_row = []
        if base_row is None or base_row[1] is None:
            errors.append(f"{relative}: expected six decimal base stats after species declaration")
        elif any(value < 0 or value > 255 for value in base_row[1]):
            errors.append(f"{relative}: base stats must fit db bytes (0..255)")
        if ev_row is None:
            errors.append(f"{relative}: expected six EV values")
        elif len(ev_row) != 6 or any(value < 0 or value > 3 for value in ev_row):
            errors.append(f"{relative}: EV values must be six integers in 0..3")

    expected_ids = set(constants.values())
    missing = sorted(expected_ids - seen_ids)
    unexpected = sorted(seen_ids - expected_ids)
    if missing:
        errors.append(f"base-stat table is missing species IDs: {', '.join(map(str, missing[:20]))}" + (" …" if len(missing) > 20 else ""))
    if unexpected:
        errors.append(f"base-stat table has IDs absent from species constants: {', '.join(map(str, unexpected))}")
    return errors


DEX_CAPACITY = 512


def resolve_species(root: Path, token: str, extended: frozenset[int] = frozenset()) -> int:
    """Stable word for a species constant or decimal word.

    Words up to NUM_POKEMON are the production roster. A word above it is valid
    only when the build installs it (`extended`, a test or future roster), never
    just because it fits the 512-bit dex. Unavailable or malformed identities
    raise ValueError; nothing is rounded, truncated or substituted.
    """
    token = token.strip()
    constants = pokemon_constants(root)
    count = max(constants.values())
    if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", token):
        if token.upper() not in constants:
            raise ValueError(f"unknown species constant {token}")
        return constants[token.upper()]
    if not re.fullmatch(r"[0-9]+", token):
        raise ValueError(f"malformed species identity {token!r}")
    word = int(token)
    if not 1 <= word <= DEX_CAPACITY:
        raise ValueError(f"species word {word} is outside 1..{DEX_CAPACITY}")
    if word <= count or word in extended:
        return word
    raise ValueError(f"species word {word} is not installed in this build")


# --- moves --------------------------------------------------------------------
#
# A stable move word is 1..MOVE_WORD_MAX. 0 is "no move" and $ffff ends a list; neither
# is ever an identity, and nothing is rounded, truncated or substituted. Production
# installs 1..NUM_ATTACKS; a word above that is valid only when the build installs it.

MOVE_WORD_LIMIT = 0x1000
MOVE_WORD_MAX = MOVE_WORD_LIMIT - 1
MOVE_TERMINATOR = 0xFFFF
MOVE_PP_MAX = 40
CONST_NAME = r"[A-Za-z_][A-Za-z0-9_]*"
MOVE_ROW_RE = re.compile(r"^\s*move\s+(.+?)\s*(?:;.*)?$")
LEARN_RE = re.compile(r"^\s*learn\s+(.+?)\s*(?:;.*)?$")
DW_RE = re.compile(r"^\s*dw\s+(.+?)\s*(?:;.*)?$")
# The Move Reminder and Egg Master show a source of at most this many entries whole and
# refuse a longer one (engine/events/move_relearner.asm, MOVE_LIST_MAX).
MOVE_LIST_MAX = 250
LABEL_RE = re.compile(r"^(" + CONST_NAME + r")::?\s*(?:;.*)?$")
ADD_MOVE_RE = re.compile(r"^\s*add_(?:tm|hm|mt)\s+(" + CONST_NAME + r")\s*(?:;.*)?$")
TUTORMOVE_RE = re.compile(r"^\s*tutormove\s+(.+?)\s*(?:;.*)?$")
BT_MON_RE = re.compile(r"^\s*bt_mon\s+(.+?)\s*(?:;.*)?$")
TRAINER_MON_RE = re.compile(r"^\s*trainer_mon\s+(.+?)\s*(?:;.*)?$")


def move_constants(root: Path) -> dict[str, int]:
    """Move identity constants (NO_MOVE = 0 .. NUM_ATTACKS), via the repository's consts.py.

    The animation ids after DEF NUM_ATTACKS use const_next with a symbol, which consts.py
    does not evaluate, so only the identity section is parsed.
    """
    root = root.resolve()
    source = (root / "constants/move_constants.asm").read_text(encoding="utf-8")
    if "DEF NUM_ATTACKS" not in source:
        raise ValueError("constants/move_constants.asm has no DEF NUM_ATTACKS")
    section = source.split("DEF NUM_ATTACKS", 1)[0]
    with tempfile.TemporaryDirectory() as scratch:
        part = Path(scratch) / "move_identities.asm"
        part.write_text(section, encoding="utf-8")
        result = subprocess.run([sys.executable, str(root / "tools/consts.py"), str(part)],
                                check=True, capture_output=True, text=True)
    constants: dict[str, int] = {}
    for line in result.stdout.splitlines():
        match = re.fullmatch(r"([A-Za-z_][A-Za-z0-9_@#]*) == (\d+) == \$[0-9a-f]+", line)
        if match:
            constants[match.group(1)] = int(match.group(2))
    if not constants:
        raise ValueError("no move constants parsed from constants/move_constants.asm")
    return constants


def check_move_operand(token: str, constants: dict[str, int], installed: frozenset[int] | set[int],
                       allow_none: bool = False) -> tuple[int | None, str | None]:
    """(word, None) for a valid operand, else (None, reason). Operands are constants, decimals or $hex words."""
    token = token.strip()
    if re.fullmatch(CONST_NAME, token):
        if token not in constants:
            return None, f"unknown move constant {token}"
        word = constants[token]
    elif re.fullmatch(r"-?[0-9]+", token):
        word = int(token)
        if word == -1:
            return None, "-1 ($ffff) is the list terminator, not a move"
        if word < 0:
            return None, f"negative move word {token}"
    elif re.fullmatch(r"\$[0-9a-fA-F]{1,4}", token):
        word = int(token[1:], 16)
    else:
        return None, f"malformed move operand {token!r}"
    if word == 0:
        return (0, None) if allow_none else (None, "0 is no move here")
    if word == MOVE_TERMINATOR:
        return None, "$ffff is the list terminator, not a move"
    if word > MOVE_WORD_MAX:
        return None, f"move word {word} is above {MOVE_WORD_MAX}"
    if word not in installed:
        return None, f"move word {word} is not installed"
    return word, None


FIXTURE_IF_RE = re.compile(r"^\s*IF\s+(!?)\s*DEF\(\s*SPECIES_FIXTURES\s*\)", re.I)
COND_RE = re.compile(r"^\s*(IF|ELIF|ELSE|ENDC)\b", re.I)


def _code_lines(path: Path, fixtures: bool = True):
    """(line number, text) pairs. With fixtures=False the lines assembled only into the
    fixtures builds (IF DEF(SPECIES_FIXTURES) ... ENDC) are skipped: production never sees them."""
    stack: list[bool | None] = []  # per open IF: whether the current branch is assembled; None = not a fixtures IF
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        cond = COND_RE.match(line)
        if cond:
            word = cond.group(1).upper()
            if word == "IF":
                fixture = FIXTURE_IF_RE.match(line)
                stack.append(None if not fixture else (fixtures != bool(fixture.group(1))))
            elif word == "ELSE" and stack and stack[-1] is not None:
                stack[-1] = not stack[-1]
            elif word == "ENDC" and stack:
                stack.pop()
        if any(branch is False for branch in stack):
            continue
        yield number, line


def resolve_move(root: Path, token: str, extended: frozenset[int] = frozenset()) -> int:
    """Stable word for a move constant or decimal word; unavailable or malformed raises ValueError."""
    constants = move_constants(root)
    installed = set(range(1, max(constants.values()) + 1)) | set(extended)
    word, reason = check_move_operand(token, constants, installed)
    if word is None:
        raise ValueError(reason)
    return word


def validate_moves(root: Path, extended: frozenset[int] = frozenset()) -> list[str]:
    """Check the move constants, the installed ROM records and every word operand in the data."""
    root = root.resolve()
    errors: list[str] = []
    rel = lambda path: path.relative_to(root)
    # Production checks skip the fixtures-only blocks; the fixtures run (extended words) checks them.
    code_lines = lambda path: _code_lines(path, fixtures=bool(extended))
    try:
        constants = move_constants(root)
    except (OSError, subprocess.CalledProcessError, ValueError) as exc:
        return [f"move constants: {exc}"]
    source = (root / "constants/move_constants.asm").read_text(encoding="utf-8")

    # constants: NO_MOVE = 0, then 1..N contiguous and unique, inside the word space
    if constants.get("NO_MOVE") != 0:
        errors.append("constants/move_constants.asm: NO_MOVE must be 0")
    ids = sorted(value for name, value in constants.items() if name != "NO_MOVE")
    count = len(ids)
    if ids != list(range(1, count + 1)):
        errors.append("constants/move_constants.asm: move identities must be unique and contiguous from 1")
    if count > MOVE_WORD_MAX:
        errors.append(f"constants/move_constants.asm: {count} moves exceed the word space 1..{MOVE_WORD_MAX}")
    limit = re.search(r"DEF\s+MOVE_WORD_LIMIT\s+EQU\s+\$([0-9a-fA-F]+)", source)
    if limit and int(limit.group(1), 16) != MOVE_WORD_LIMIT:
        errors.append(f"constants/move_constants.asm: MOVE_WORD_LIMIT is ${limit.group(1)}, expected $1000")
    base = re.search(r"DEF\s+ANIM_SPECIAL_BASE\s+EQU\s+\$([0-9a-fA-F]+)", source)
    if base:
        specials = len(re.findall(r"^\s*const\s+ANIM_", source.split("ANIM_SPECIAL_BASE", 1)[1], re.M))
        first = int(base.group(1), 16)
        if first < MOVE_WORD_LIMIT or first + specials >= MOVE_TERMINATOR:
            errors.append("constants/move_constants.asm: special animation ids must sit above the move words and below $ffff")
    installed = set(range(1, count + 1)) | set(extended)
    for word in sorted(extended):
        if not 1 <= word <= MOVE_WORD_MAX:
            errors.append(f"extended move word {word} is outside 1..{MOVE_WORD_MAX}")
    if any(not 1 <= w <= MOVE_WORD_MAX for w in extended):
        installed = {w for w in installed if 1 <= w <= MOVE_WORD_MAX}

    # installed records: one move row, name, description and animation per identity
    records = root / "data/moves/moves.asm"
    rows = 0
    for number, line in code_lines(records):
        match = MOVE_ROW_RE.match(line)
        if not match or line.lstrip().startswith("MACRO"):
            continue
        rows += 1
        args = [a.strip() for a in match.group(1).split(",")]
        where = f"{rel(records)}:{number}"
        if len(args) != 8:
            errors.append(f"{where}: a move record has 8 operands, found {len(args)}")
            continue
        anim, effect, power, mtype, category, accuracy, pp, chance = args
        if anim not in constants or anim == "NO_MOVE":
            errors.append(f"{where}: unknown animation move {anim}")
        for label, value, high in (("power", power, 255), ("accuracy", accuracy, 100), ("PP", pp, MOVE_PP_MAX),
                                   ("effect chance", chance, 100)):
            if not re.fullmatch(r"[0-9]+", value) or int(value) > high:
                errors.append(f"{where}: {label} {value!r} must be an integer in 0..{high}")
        if category not in ("PHYSICAL", "SPECIAL", "STATUS"):
            errors.append(f"{where}: unknown move category {category}")
    if rows != count:
        errors.append(f"{rel(records)}: {rows} move records for {count} move constants")

    for path, pattern, label in (("data/moves/names.asm", re.compile(r'^\s*li\s+"'), "names"),
                                 ("data/moves/descriptions.asm", re.compile(r"^\s*dw\s+" + CONST_NAME), "descriptions"),
                                 ("data/moves/animation_pointers.asm", re.compile(r"^\s*dba\s+BattleAnim_" + CONST_NAME), "animations")):
        listing = root / path
        if not listing.is_file():
            errors.append(f"{path}: missing")
            continue
        found = 0
        for _, line in code_lines(listing):
            if label == "descriptions" and line.lstrip().startswith("assert_table_length"):
                break  # entries after it only pad the table to its fixed size
            found += bool(pattern.match(line))
        want = count
        if label == "animations":
            want = count + 1 + len(re.findall(r"^\s*const\s+ANIM_", source.split("ANIM_SPECIAL_BASE", 1)[1], re.M)) if base else None
        if want is not None and found != want:
            errors.append(f"{path}: {found} {label} for {want} expected")

    # word operands
    def operand(path: Path, number: int, token: str, allow_none: bool = False) -> int | None:
        word, reason = check_move_operand(token, constants, installed, allow_none)
        if reason:
            errors.append(f"{rel(path)}:{number}: {reason}")
        return word

    learnsets = root / "data/pokemon/evos_attacks.asm"
    if learnsets.is_file():
        learn_label, learn_count = "?", 0
        for number, line in code_lines(learnsets):
            label_match = LABEL_RE.match(line)
            if label_match:
                learn_label, learn_count = label_match.group(1), 0
            match = LEARN_RE.match(line)
            if match and not line.lstrip().startswith("MACRO"):
                args = [a.strip() for a in match.group(1).split(",")]
                if len(args) != 2:
                    errors.append(f"{rel(learnsets)}:{number}: learn takes a level and a move word")
                    continue
                if not re.fullmatch(r"[0-9]+", args[0]) or not 1 <= int(args[0]) <= 100:
                    errors.append(f"{rel(learnsets)}:{number}: learn level {args[0]!r} must be 1..100 (level 0 ends the list)")
                operand(learnsets, number, args[1])
                learn_count += 1
                if learn_count == MOVE_LIST_MAX + 1:
                    errors.append(f"{rel(learnsets)}:{number}: {learn_label} has more than {MOVE_LIST_MAX} learnset entries (the Move Reminder limit)")

    evolution_moves = root / "data/pokemon/evolution_moves.asm"
    if evolution_moves.is_file():
        for number, line in code_lines(evolution_moves):
            match = DW_RE.match(line)
            if match:
                operand(evolution_moves, number, match.group(1), allow_none=True)

    egg = root / "data/pokemon/egg_moves.asm"
    if egg.is_file():
        pending: tuple[int, str] | None = None  # a list with entries and no terminator yet
        closed = False
        entries = 0
        for number, line in code_lines(egg):
            if LABEL_RE.match(line):
                if pending is not None:
                    errors.append(f"{rel(egg)}:{pending[0]}: egg move list {pending[1]} has no $ffff terminator")
                pending, closed, entries = None, False, 0
                label = LABEL_RE.match(line).group(1)
                continue
            match = DW_RE.match(line)
            if not match:
                continue
            token = match.group(1).strip()
            if token in ("-1", "$ffff", "$FFFF"):
                if closed:
                    errors.append(f"{rel(egg)}:{number}: second terminator in one egg move list")
                closed, pending = True, None
                continue
            if closed:
                errors.append(f"{rel(egg)}:{number}: egg move after the list terminator")
            operand(egg, number, token)
            entries += 1
            if entries == MOVE_LIST_MAX + 1:
                errors.append(f"{rel(egg)}:{number}: egg move list {label if 'label' in locals() else '?'} has more than {MOVE_LIST_MAX} entries (the Egg Master limit)")
            if not closed:
                pending = (number, label if "label" in locals() else "?")
        if pending is not None:
            errors.append(f"{rel(egg)}:{pending[0]}: egg move list {pending[1]} has no $ffff terminator")

    items = root / "constants/item_constants.asm"
    tutor_aliases: dict[str, int] = {}  # MTnn_MOVE, the aliases add_mt defines, in tutor order
    if items.is_file():
        for number, line in code_lines(items):
            match = ADD_MOVE_RE.match(line)
            if match:
                word = operand(items, number, match.group(1))
                if line.lstrip().startswith("add_mt") and word:
                    tutor_aliases[f"MT{len(tutor_aliases) + 1:02d}_MOVE"] = word

    tower = root / "data/battle_tower/parties.asm"
    if tower.is_file():
        for number, line in code_lines(tower):
            match = BT_MON_RE.match(line)
            if match:
                args = [a.strip() for a in match.group(1).split(",")]
                if len(args) != 6:
                    errors.append(f"{rel(tower)}:{number}: bt_mon takes species, item and four moves")
                    continue
                for token in args[2:]:
                    operand(tower, number, token)

    parties = root / "data/trainers/parties.asm"
    if parties.is_file():
        for number, line in code_lines(parties):
            match = TRAINER_MON_RE.match(line)
            if match and not line.lstrip().startswith("MACRO"):
                args = [a.strip() for a in match.group(1).split(",")]
                if len(args) in (6, 7):  # level, species, [item,] four moves
                    for token in args[len(args) - 4:]:
                        operand(parties, number, token, allow_none=True)

    # tutormove takes a move word operand in any map script
    for script in sorted((root / "maps").rglob("*.asm")):
        for number, line in code_lines(script):
            match = TUTORMOVE_RE.match(line)
            if match and not line.lstrip().startswith("MACRO"):
                word, reason = check_move_operand(match.group(1), {**constants, **tutor_aliases}, installed)
                if reason:
                    errors.append(f"{rel(script)}:{number}: {reason}")
    return errors


def edit_stat(path: Path, species: str, stat: str, value: int, apply: bool, root: Path) -> int:
    if stat not in STATS:
        raise ValueError(f"unknown stat {stat!r}; choose one of {', '.join(STATS)}")
    if not 0 <= value <= 255:
        raise ValueError("base stats must fit an assembly db byte (0..255)")
    with path.open(encoding="utf-8", newline="") as source:
        text = source.read()
    lines = text.splitlines(keepends=True)
    declarations = [i for i, line in enumerate(lines) if (m := IDENTITY_RE.match(line.rstrip("\r\n"))) and m.group(1).upper() == species.upper()]
    if len(declarations) != 1:
        raise ValueError(f"expected exactly one declaration for {species}, found {len(declarations)}")
    index = declarations[0]
    constants = pokemon_constants(root)
    identity = IDENTITY_RE.match(lines[index].rstrip("\r\n"))
    assert identity is not None
    symbol, raw_id = identity.groups()
    if symbol not in constants:
        raise ValueError(f"{symbol} is not a species constant")
    if constants[symbol] != int(raw_id):
        raise ValueError(f"{symbol} is ID {constants[symbol]}, file declares {raw_id}")
    row_index = None
    parsed = None
    for i in range(index + 1, len(lines)):
        match = DB_RE.match(lines[i].rstrip("\r\n"))
        if match:
            parsed = _six_byte_values(match.group(1))
            row_index = i
            break
    if row_index is None or parsed is None:
        raise ValueError(f"could not identify an unambiguous six-value base-stat row for {species}")
    slot = STATS.index(stat)
    original = lines[row_index]
    match = DB_RE.match(original.rstrip("\r\n"))
    assert match is not None
    body = match.group(1)
    parts = body.split(",")
    parts[slot] = re.sub(r"\d+", str(value), parts[slot], count=1)
    updated = original.replace(body, ",".join(parts), 1)
    changed = lines.copy()
    changed[row_index] = updated
    diff = "".join(difflib.unified_diff(lines, changed, fromfile=str(path), tofile=str(path)))
    if diff:
        print(diff, end="")
    else:
        print("No change.")
    if apply and diff:
        path.write_text("".join(changed), encoding="utf-8", newline="")
        print("Applied.")
    elif not apply and diff:
        print("Dry run; pass --apply to write this change.")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)
    check = subparsers.add_parser("validate", help="validate the base-stat table and species references")
    check.add_argument("--root", type=Path, default=Path.cwd(), help="repository root (default: current directory)")
    check.add_argument("--extended-moves", default="", help="comma-separated installed move words above the roster (fixtures)")
    ident = subparsers.add_parser("species", help="resolve a species constant or stable word, rejecting unavailable or malformed identities")
    ident.add_argument("identity")
    ident.add_argument("--extended", default="", help="comma-separated installed words above the production roster")
    ident.add_argument("--root", type=Path, default=Path.cwd(), help="repository root (default: current directory)")
    mover = subparsers.add_parser("move", help="resolve a move constant or stable word, rejecting unavailable, terminator or malformed identities")
    mover.add_argument("identity")
    mover.add_argument("--extended", default="", help="comma-separated installed words above the production roster")
    mover.add_argument("--root", type=Path, default=Path.cwd(), help="repository root (default: current directory)")
    edit = subparsers.add_parser("stat", help="edit one base stat; dry-run unless --apply is specified")
    edit.add_argument("file", type=Path)
    edit.add_argument("species")
    edit.add_argument("stat", choices=STATS)
    edit.add_argument("value", type=int)
    edit.add_argument("--root", type=Path, default=Path.cwd(), help="repository root for species constants")
    edit.add_argument("--apply", action="store_true", help="write the proposed edit")
    args = parser.parse_args(argv)
    try:
        if args.command == "validate":
            errors = validate(args.root)
            moves = (args.root / "constants/move_constants.asm").is_file()
            if moves:
                extended = frozenset(int(w) for w in args.extended_moves.split(",") if w.strip())
                errors += validate_moves(args.root, extended)
            if errors:
                print("\n".join(errors), file=sys.stderr)
                return 1
            print("Base-stat table valid." + (" Move constants, records and operands valid." if moves else ""))
            return 0
        if args.command == "move":
            installed = frozenset(int(w) for w in args.extended.split(",") if w.strip())
            print(resolve_move(args.root, args.identity, installed))
            return 0
        if args.command == "species":
            installed = frozenset(int(w) for w in args.extended.split(",") if w.strip())
            print(resolve_species(args.root, args.identity, installed))
            return 0
        return edit_stat(args.file, args.species, args.stat, args.value, args.apply, args.root)
    except (OSError, subprocess.CalledProcessError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
