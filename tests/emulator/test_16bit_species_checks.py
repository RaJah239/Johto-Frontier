"""Battle, AI and item code that checks for a specific species compares 16-bit
indexes: IsInSpeciesList over dw lists, IsAegislash, and the lists themselves."""

import re
from pathlib import Path

import pytest

from harness import SPECIES, Game, NUM_POKEMON

ROOT = Path(__file__).resolve().parents[2]
EGG = 0xFFFE  # reserved indexes: EGG, the list end
ALL = [*range(0, NUM_POKEMON + 1), EGG, 0xFFFF]

LISTS = [
    ("AI_Smart_HealLegendaries", "engine/battle/ai/layers/ai_smart.asm"),
    ("UnscaledExpMons", "engine/battle/core.asm"),
    ("VigorousSplashMons", "engine/battle/move_effects/splash.asm"),
    ("PokeBallEffect.MasterBallFailMons", "engine/items/item_effects.asm"),
    ("StayInPokemon_AI", "engine/battle/ai/switching.asm"),
]


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def source_list(label, path):
    """Species names in the dw list `label` of `path`, up to dw -1 (its lines may be in an INCLUDE)."""
    lines = (ROOT / path).read_text(encoding="utf-8").splitlines()
    name = label.split(".")[-1]
    start = next(i for i, line in enumerate(lines) if re.match(rf"\.?{name}::?\s*$", line))
    lines, names = lines[start + 1:], []
    include = re.match(r'INCLUDE "(.+)"', lines[0])
    if include:
        lines = (ROOT / include.group(1)).read_text(encoding="utf-8").splitlines()
    for line in lines:
        if line.lstrip().startswith(";") or (include and not line.strip()):
            continue
        m = re.match(r"\s*dw\s+(-?\w+)", line)
        assert m, f"{label}: not a dw list: {line!r}"
        if m.group(1) == "-1":
            return names
        names.append(m.group(1))
    raise AssertionError(f"{label}: no dw -1")


def rom_list(game, label):
    mem = game.gb.memory
    bank, addr = game.symbol(label)
    words = []
    while True:
        value = mem[bank, addr] | mem[bank, addr + 1] << 8
        if value == 0xFFFF:
            return words
        words.append(value)
        addr += 2


@pytest.mark.parametrize("label,path", LISTS, ids=[label for label, _ in LISTS])
def test_species_list(game, label, path):
    ids = SPECIES
    names = source_list(label, path)
    assert names, label
    expected = {ids[name] for name in names}
    assert rom_list(game, label) == [ids[name] for name in names]
    bank, addr = game.symbol(label)
    for species in ALL:
        regs = game.call("IsInSpeciesList", A=game.mon_id(species), B=0x12, C=0x34, D=0x56, E=0x78,
                         HL=addr, rom_bank=bank)
        assert regs["carry"] == (species in expected), (label, species)
        assert (regs["A"], regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == \
            (game.mon_id(species), 0x12, 0x34, 0x56, 0x78, addr), (label, species)


def test_is_aegislash(game):
    aegislash = SPECIES["AEGISLASH"]
    for species in ALL:
        regs = game.call("IsAegislash", A=game.mon_id(species), B=0x12, C=0x34, D=0x56, E=0x78)
        assert regs["zero"] == (species == aegislash), species
        assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56, 0x78)


@pytest.mark.parametrize("routine,name", [("IsUnown", "UNOWN"), ("IsDitto", "DITTO")])
def test_is_species(game, routine, name):
    """Drop-in for cp SPECIES: z by index, every register but f kept."""
    target = SPECIES[name]
    for species in ALL:
        regs = game.call(routine, A=game.mon_id(species), B=0x12, C=0x34, D=0x56, E=0x78, HL=0x9ABC)
        assert regs["zero"] == (species == target), species
        assert (regs["A"], regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == \
            (game.mon_id(species), 0x12, 0x34, 0x56, 0x78, 0x9ABC), species


def test_no_byte_species_compares_in_battle_code():
    """No cp/db/lb of a species constant is left in battle, AI or item code."""
    names = "|".join(sorted(SPECIES, key=len, reverse=True))
    pattern = re.compile(rf"^\s*(?:\.?\w+:+\s*)?(cp|db|lb)\s[^;]*\b({names})\b")
    left = []
    for folder in ("engine/battle", "engine/abilities", "engine/items"):
        for path in sorted((ROOT / folder).rglob("*.asm")):
            for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                if pattern.match(line):
                    left.append(f"{path.relative_to(ROOT).as_posix()}:{n}: {line.strip()}")
    assert not left, "\n".join(left)
