#!/usr/bin/env python3
"""Offline validation and safe editing helpers for game content."""

from __future__ import annotations

import argparse
import difflib
import re
import subprocess
import sys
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
    ident = subparsers.add_parser("species", help="resolve a species constant or stable word, rejecting unavailable or malformed identities")
    ident.add_argument("identity")
    ident.add_argument("--extended", default="", help="comma-separated installed words above the production roster")
    ident.add_argument("--root", type=Path, default=Path.cwd(), help="repository root (default: current directory)")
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
            if errors:
                print("\n".join(errors), file=sys.stderr)
                return 1
            print("Base-stat table valid.")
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
