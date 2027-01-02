"""Ability species lists (data/abilities, Spikes immunity) are dw lists of 16-bit
species indexes, searched by IsInAbilityList / IsInSpeciesList / IsInFarSpeciesList."""

import re
from pathlib import Path

import pytest

from harness import SPECIES, Game, NUM_POKEMON

ROOT = Path(__file__).resolve().parents[2]
EGG = 0xFFFE  # its reserved index
FILES = sorted(p.relative_to(ROOT).as_posix() for p in (ROOT / "data/abilities").rglob("*_mons.asm")
               if p.name != "ultimate_mons.asm")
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
    # ability names (popups) and move lists (CombatantMoves: test_16bit_move_checks.py) share some files
    return {label: f for label, f in labels.items() if not label.endswith(("Text", "Moves"))}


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
    """The list's words."""
    mem = game.gb.memory
    bank, addr = game.symbol(label)
    words = []
    while (value := mem[bank, addr] | mem[bank, addr + 1] << 8) != 0xFFFF:
        words.append(value)
        addr += 2
        assert len(words) < 300, label
    return words


def test_every_list_file_has_a_label():
    # ultimate_mons.asm is consumed via SpeciesAbilities (tools/ability_table.py)
    excluded = {"data/abilities/ability_interactions/ultimate_mons.asm"}
    expected = {f for f in FILES if f not in excluded
                and re.search(r"^\s*dw\s", (ROOT / f).read_text(encoding="utf-8"), re.M)}
    assert set(LABELS.values()) >= expected
    assert len(LABELS) > 150


def test_ability_table_up_to_date():
    """Generated constants/ability_constants.asm and data/abilities/species_abilities.asm
    match data/abilities/**/*_mons.asm."""
    import subprocess, sys
    res = subprocess.run([sys.executable, str(ROOT / "tools/ability_table.py"), str(ROOT), "--check"],
                         capture_output=True, text=True)
    assert res.returncode == 0, res.stderr


def test_species_abilities_rom_and_lookup(game):
    """SpeciesAbilities in ROM, SpeciesHasAbility, SpeciesHasActiveAbility, and
    GetPlayerAbilityCache/GetEnemyAbilityCache agree with data/abilities/**/*_mons.asm."""
    import sys
    sys.path.insert(0, str(ROOT / "tools"))
    import ability_table as at

    species_list = at.load_species(str(ROOT))
    ability_files = at.discover_ability_files(str(ROOT))
    const_text = (ROOT / at.CONST_OUT).read_text(encoding="utf-8")
    ab_ids = {m.group(1).lower(): int(m.group(2))
              for m in re.finditer(r"^\s*const\s+ABILITY_(\w+)\s*;\s*(\d+)", const_text, re.M)}
    expected = {i: [] for i in range(NUM_POKEMON + 1)}
    for name, rel in ability_files.items():
        for sp in at.parse_species_list(str(ROOT), rel):
            expected[SPECIES[sp]].append(name)
    for idx in expected:
        expected[idx].sort(key=lambda n: ab_ids[n])

    mem = game.gb.memory
    bank, base = game.symbol("SpeciesAbilities")
    for idx in range(NUM_POKEMON + 1):
        off = base + idx * 4
        ab1, ab2, cat_lo, cat_hi = (mem[bank, off + j] for j in range(4))
        names = expected[idx]
        exp_ab1 = ab_ids[names[0]] if len(names) >= 1 else 0
        exp_ab2 = ab_ids[names[1]] if len(names) >= 2 else 0
        exp_lo = exp_hi = 0
        for n in names:
            n_lo, n_hi = at.category_masks(n)
            exp_lo |= n_lo
            exp_hi |= n_hi
        assert (ab1, ab2, cat_lo, cat_hi) == (exp_ab1, exp_ab2, exp_lo, exp_hi), idx

    # Test SpeciesHasAbility / SpeciesHasActiveAbility and active-mon caches
    probes = [1, SPECIES["TYRANITAR"], SPECIES["METAGROSS"], SPECIES["ESPEON"], NUM_POKEMON, 0, EGG]
    for sp in probes:
        id_ = game.mon_id(sp) if sp not in (0, EGG) else (0 if sp == 0 else game.mon_id(EGG))
        names = expected.get(sp, [])
        for ab_name in ("sand_stream", "iron_fist", "resilience", "magic_bounce", "ultimate"):
            ab = ab_ids[ab_name]
            regs = game.call("SpeciesHasAbility", A=id_, B=0x12, C=0x34, D=0x56, E=ab, HL=0x9ABC)
            assert regs["carry"] == (ab_name in names), (sp, ab_name)
            assert (regs["A"], regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == \
                (id_, 0x12, 0x34, 0x56, ab, 0x9ABC)

    # Test GetPlayerAbilityCache miss -> hit -> species switch -> InvalidateAbilityCaches
    tyr_id = game.mon_id(SPECIES["TYRANITAR"])
    meta_id = game.mon_id(SPECIES["METAGROSS"])
    cache_bank, cache_addr = game.symbol("wPlayerAbilityCache")
    regs = game.call("GetPlayerAbilityCache",
                     raw_writes={"wPlayerAbilityCache": b"\0" * 5, "wBattleMonSpecies": bytes([tyr_id])},
                     reads=[("wPlayerAbilityCache", 5)])
    assert regs["HL"] == cache_addr + 1
    assert regs["wPlayerAbilityCache"][0] == tyr_id
    assert regs["wPlayerAbilityCache"][1] == ab_ids["sand_stream"]
    assert regs["wPlayerAbilityCache"][2] == ab_ids["no_guard"]

    # Switching wBattleMonSpecies refreshes automatically
    regs2 = game.call("GetPlayerAbilityCache",
                      raw_writes={"wPlayerAbilityCache": regs["wPlayerAbilityCache"],
                                  "wBattleMonSpecies": bytes([meta_id])},
                      reads=[("wPlayerAbilityCache", 5)])
    assert regs2["wPlayerAbilityCache"][0] == meta_id
    assert regs2["wPlayerAbilityCache"][1] == ab_ids["iron_fist"]
    assert regs2["wPlayerAbilityCache"][2] == ab_ids["resilience"]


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
