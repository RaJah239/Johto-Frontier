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
    # ability names (popups) share some files
    return {label: f for label, f in labels.items() if not label.endswith("Text")}


def source_list(path, label):
    """Species names of the list `label` in `path` (the first list if the label is outside)."""
    lines = (ROOT / path).read_text(encoding="utf-8").splitlines()
    start = next((i + 1 for i, line in enumerate(lines) if re.match(rf"{label}::?\s*(;|$)", line)), 0)
    names = []
    for line in lines[start:]:
        code = line.split(";")[0].strip()
        if not code or code.endswith(":"):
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
    mem = game.gb.memory
    bank, addr = game.symbol(label)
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
