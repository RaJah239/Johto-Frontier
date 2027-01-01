"""Ability species lists (data/abilities, Spikes immunity) are dw lists of 16-bit
species indexes, searched by IsInAbilityList / IsInSpeciesList / IsInFarSpeciesList."""

import re
from pathlib import Path

import pytest

from harness import SPECIES, Game, NUM_POKEMON

ROOT = Path(__file__).resolve().parents[2]
EGG = 0xFFFE  # its reserved index
FILES = sorted(p.relative_to(ROOT).as_posix() for p in (ROOT / "data/abilities").rglob("*.asm"))
FILES.append("data/residual_damage/spike_immune_mons.asm")
BYTE_SEARCHES = ("IsInByteArray", "IsInArray", "IsInFarByteList")
AFLAG_MARKER, AFLAG_PAGES = 0xF8, 5  # constants/battle_constants.asm


def list_labels():
    """{label: file} for the labels of each list file: in it, or right before its INCLUDE."""
    labels, files = {}, set(FILES)
    sources = [p for d in ("engine", "home", "data") for p in (ROOT / d).rglob("*.asm")]
    sources += [ROOT / "home.asm", ROOT / "main.asm"]
    for path in sources:
        rel = path.relative_to(ROOT).as_posix()
        pending = []
        for line in path.read_text(encoding="utf-8").splitlines():
            code = line.split(";")[0].strip()
            m = re.match(r"^(\w+)::?$", code)
            if m:
                if rel in files:
                    labels[m.group(1)] = rel
                else:
                    pending.append(m.group(1))
                continue
            m = re.match(r'^INCLUDE\s+"([^"]+)"', code)
            if m and m.group(1) in files:
                labels.update((label, m.group(1)) for label in pending)
            if code:
                pending = []
    # ability names (popups) and move lists (CombatantMoves: test_16bit_move_checks.py) share some files
    return {label: f for label, f in labels.items() if not label.endswith(("Text", "Moves"))}


def ability_flags():
    """{flag name: its marker word}, in the order constants/battle_constants.asm makes them."""
    text = (ROOT / "constants/battle_constants.asm").read_text(encoding="utf-8")
    names = re.findall(r"^\s*ability_flag\s+(\w+)\s*$", text, re.M)
    return {n: (AFLAG_MARKER + i // 7) << 8 | 1 << (i % 7) for i, n in enumerate(names)}


AFLAGS = ability_flags()


def source_marker(path, label):
    """The AFLAG_* name the list `label` starts with, or None."""
    lines = (ROOT / path).read_text(encoding="utf-8").splitlines()
    start = next((i + 1 for i, line in enumerate(lines) if re.match(rf"{label}::?\s*(;|$)", line)), 0)
    for line in lines[start:]:
        code = line.split(";")[0].strip()
        if code and not code.endswith(":"):
            m = re.match(r"dw\s+AFLAG_(\w+)$", code)
            return m and m.group(1)


def source_list(path, label):
    """Species names of the list `label` in `path` (the first list if the label is outside),
    without its AFLAG_* marker."""
    lines = (ROOT / path).read_text(encoding="utf-8").splitlines()
    start = next((i + 1 for i, line in enumerate(lines) if re.match(rf"{label}::?\s*(;|$)", line)), 0)
    names = []
    for line in lines[start:]:
        code = line.split(";")[0].strip()
        if not code or code.endswith(":") or re.match(r"dw\s+AFLAG_\w+$", code):
            continue
        m = re.match(r"dw\s+(-1|\w+)$", code)
        assert m, f"{path}: {label}: not a dw species list: {line!r}"
        if m.group(1) == "-1":
            return names
        names.append(m.group(1))
    raise AssertionError(f"{path}: {label}: no dw -1")


LABELS = list_labels()


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def rom_words(game, label):
    """The list's words, without a leading AFLAG_* marker."""
    mem = game.gb.memory
    bank, addr = game.symbol(label)
    if AFLAG_MARKER <= mem[bank, addr + 1] < AFLAG_MARKER + AFLAG_PAGES:
        addr += 2
    words = []
    while (value := mem[bank, addr] | mem[bank, addr + 1] << 8) != 0xFFFF:
        words.append(value)
        addr += 2
        assert len(words) < 300, label
    return words


def test_every_list_file_has_a_label():
    assert set(LABELS.values()) >= {f for f in FILES if re.search(r"^\s*dw\s", (ROOT / f).read_text(encoding="utf-8"), re.M)}
    assert len(LABELS) > 150


def test_no_byte_species_entries_left():
    left = [f"{f}: {line.strip()}" for f in FILES
            for line in (ROOT / f).read_text(encoding="utf-8").splitlines()
            if re.match(r"^\s*db\s+(-1|[A-Z][A-Z0-9_]*)\s*(;.*)?$", line)]
    assert not left, "\n".join(left)


@pytest.mark.parametrize("label", sorted(LABELS))
def test_list_in_rom(game, label):
    ids = SPECIES
    assert rom_words(game, label) == [ids[n] for n in source_list(LABELS[label], label)]


def test_ability_flag_markers(game):
    """Each AFLAG_* marks one list, AbilityFlagLists names that list with that flag, and
    the ROM marker word is the flag's (engine/battle/ai/ability_flags.asm)."""
    marked = {}
    for label, path in LABELS.items():
        if (flag := source_marker(path, label)):
            marked.setdefault(flag, set()).add(path)
    assert set(marked) == set(AFLAGS), set(marked) ^ set(AFLAGS)
    assert all(len(paths) == 1 for paths in marked.values()), marked
    registry = re.findall(r"^\s*ability_flag_list\s+(\w+),\s*(\w+)\s*$",
                          (ROOT / "engine/battle/ai/ability_flags.asm").read_text(encoding="utf-8"), re.M)
    assert sorted(f for _, f in registry) == sorted(AFLAGS)
    mem = game.gb.memory
    for label, flag in registry:
        assert source_marker(LABELS[label], label) == flag, label
        bank, addr = game.symbol(label)
        assert mem[bank, addr] | mem[bank, addr + 1] << 8 == AFLAGS[flag], label


def test_ability_flag_cache(game):
    """With the AI's cache on, every marked list answers as a plain search does, both
    the first time (the species' flags are worked out) and from the cache, and
    IsInSpeciesList still keeps every register."""
    ids = SPECIES
    registry = re.findall(r"^\s*ability_flag_list\s+(\w+),",
                          (ROOT / "engine/battle/ai/ability_flags.asm").read_text(encoding="utf-8"), re.M)
    listed = {label: {ids[n] for n in source_list(LABELS[label], label)} for label in registry}
    probes = sorted(set().union(*listed.values()) | {1, 2, 0x100, NUM_POKEMON, EGG})
    clear = {"wAbilityFlags": b"\0" * (AFLAG_PAGES * 0x100), "wAbilityCacheOn": b"\1"}
    for rnd in ("miss", "hit"):
        for i, species in enumerate(probes):
            for label in registry:
                bank, addr = game.symbol(label)
                writes = clear if (rnd == "miss" and label == registry[0] and i == 0) else {"wAbilityCacheOn": b"\1"}
                id_ = game.mon_id(species)
                regs = game.call("IsInSpeciesList", A=id_, B=0x12, C=0x34, D=0x56, E=0x78, HL=addr,
                                 rom_bank=bank, writes=writes, wram_bank=1 + 5 * (i % 2))
                assert regs["carry"] == (species in listed[label]), (rnd, label, species)
                assert (regs["A"], regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == \
                    (id_, 0x12, 0x34, 0x56, 0x78, addr), (rnd, label)
        if rnd == "miss":  # every probe's bits, on every page
            wram, pages = game.symbol("wAbilityFlags")
            for species in probes:
                id_ = game.mon_id(species)
                for n, label in enumerate(registry):
                    byte = game.gb.memory[wram, pages + (n // 7) * 0x100 + id_]
                    assert byte & 1, species
                    assert bool(byte & 2 << (n % 7)) == (species in listed[label]), (label, species)


def test_is_in_ability_list(game):
    """Listed species (and their neighbours, 0, EGG, $ff) for every list."""
    ids = SPECIES
    for label in sorted(LABELS):
        listed = {ids[n] for n in source_list(LABELS[label], label)}
        bank, addr = game.symbol(label)
        probes = sorted(listed | {s + d for s in listed for d in (-1, 1)} | {0, 1, EGG, 0xFFFF})
        for species in probes:
            if not 0 <= species <= NUM_POKEMON and species < 0xFF00:
                continue
            regs = game.call("IsInAbilityList", A=game.mon_id(species), HL=addr, rom_bank=bank,
                             writes={"wNeutralizingGas": b"\0"})
            assert regs["carry"] == (species in listed), (label, species)


def test_is_in_far_species_list(game):
    ids = SPECIES
    for label in ("SpikesImmunePokemon", "IntimidatePokemon", "SwiftSwimPokemon_AI"):
        listed = {ids[n] for n in source_list(LABELS[label], label)}
        bank, addr = game.symbol(label)
        for species in [*range(0, NUM_POKEMON + 1), EGG, 0xFFFF]:
            id_ = game.mon_id(species)
            regs = game.call("IsInFarSpeciesList", A=id_, B=0x12, C=0x34, D=bank, E=0x78,
                             HL=addr, rom_bank=1 if bank != 1 else 2)
            assert regs["carry"] == (species in listed), (label, species)
            assert (regs["A"], regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == \
                (id_, 0x12, 0x34, bank, 0x78, addr)


def test_no_byte_search_of_species_lists():
    """No IsInByteArray / IsInArray / IsInFarByteList right after loading a species list."""
    label_re = re.compile(r"^\s*ld hl, (\w+)")
    search_re = re.compile(r"^\s*(?:call|jmp|jr)\s+(?:n?[cz],\s*)?(" + "|".join(BYTE_SEARCHES) + r")\b")
    left = []
    for path in [p for d in ("engine", "home") for p in (ROOT / d).rglob("*.asm")]:
        lines = path.read_text(encoding="utf-8").splitlines()
        for i, line in enumerate(lines):
            m = label_re.match(line)
            if not m or m.group(1) not in LABELS:
                continue
            for nxt in lines[i + 1:i + 8]:
                if search_re.match(nxt):
                    left.append(f"{path.relative_to(ROOT).as_posix()}:{i + 1}: {m.group(1)}")
                    break
                if re.match(r"^\s*(\.?\w+:|ret\b|jmp\b|jr \w+\s*$)", nxt):
                    break
    assert not left, "\n".join(left)
