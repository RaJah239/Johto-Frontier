#!/usr/bin/env python3
"""Generate constants/ability_constants.asm and data/abilities/species_abilities.asm
from data/abilities/**/*_mons.asm.

    python3 tools/ability_table.py [REPO] [--check]

Each species has at most 2 simultaneous abilities (ability1, ability2) and a
16-bit category bitmask (cat_lo, cat_hi) flagging which battle hooks the
species participates in. Abilities are numbered in contiguous groups matching
each dispatcher's handler order so dispatchers can jump-table directly on
ability1/ability2 in O(1) while preserving exact execution order.

--check exits with 1 if either generated file is out of date.
"""
import glob
import os
import re
import sys

CONST_OUT = "constants/ability_constants.asm"
DATA_OUT = "data/abilities/species_abilities.asm"
MAX_ABILITIES_PER_SPECIES = 4

# Ordered contiguous groups (must match each dispatcher's handler order).
BOOST_ATK_ABILITIES = [
    "guts",
    "rivalry",
    "sand_force",
    "technician",
    "sheer_force",
    "analytic",
    "solar_power",
    "iron_arm",
    "zen_focus",
    "rain_surge",
    "sharpness",
    "ballistics",
    "iron_fist",
    "strong_jaw",
]

BOOST_DEF_ABILITIES = [
    "multiscale",
    "thick_fat",
    "pillow_fort",
    "chrysalis_hide",
]

# Exact CheckBoostingAbilities order (interleaving atk and def preserves
# integer rounding when both attacker and defender have boosting/nerf abilities).
BOOST_ORDER = [
    "guts",
    "rivalry",
    "sand_force",
    "technician",
    "sheer_force",
    "analytic",
    "multiscale",
    "thick_fat",
    "solar_power",
    "iron_arm",
    "zen_focus",
    "rain_surge",
    "pillow_fort",
    "chrysalis_hide",
    "sharpness",
    "ballistics",
    "iron_fist",
    "strong_jaw",
]

EFF_DEF_ORDER = [
    "tinted_lens",
    "solid_rock",
    "fur_coat",
]

TYPE_IMMUNE_ORDER = [
    "flame_ward",
    "grounded",
    "immunity",
    "levitate",
    "waterproof",
]

ENTRY_ORDER = [
    "spin_guard",
    "drizzle",
    "drought",
    "sand_stream",
    "snow_warning",
    "natural_cure",
    "seedfall",
    "defense_mode",
    "scrappy",
    "intimidate",
    "menace",
    "stifling_aura",
    "clean_sweep",
    "light_barrier",
    "rock_snare",
    "caltropper",
    "venom_field",
    "silk_snare",
    "chrono_shift",
    "fortify",
    "imposter",
    "reflect_barrier",
    "infernal_howl",
    "battle_stance",
    "battle_drive",
    "fade_in",
    "download",
    "true_sight",
    "fog_of_war",
    "chaotic_boost",
    "sanctuary",
    "siegebreaker",
    "provocateur",
    "disarm",
    "allure",
]

TURN_END_ORDER = [
    "recovery",
    "speed_boost",
    "hydration",
    "ice_body",
    "rain_dish",
    "sand_body",
    "tenacity",
    "photosynthesis",
    "harvest",
]

KO_ORDER = [
    "moxie",
    "ignis",
    "flash_step",
    "life_drain",
    "renewal",
    "bloodlust",
]

TRAP_ORDER = [
    "arena_trap",
    "magnet_pull",
    "shadow_tag",
]

# Category bit indices (byte 0 = lo: bits 0..7, byte 1 = hi: bits 0..7)
CAT_LO_BITS = [
    "ABCAT_BOOST_ATK",
    "ABCAT_BOOST_DEF",
    "ABCAT_EFF_DEF_ATK",
    "ABCAT_EFF_DEF_DEF",
    "ABCAT_TYPE_IMMUNE",
    "ABCAT_UNAWARE",
    "ABCAT_HUGE_POWER",
    "ABCAT_MOLD_BREAKER",
]

CAT_HI_BITS = [
    "ABCAT_ULTIMATE",
    "ABCAT_TYPE_SYNC",
    "ABCAT_INFILTRATOR",
    "ABCAT_ENTRY",
    "ABCAT_TURN_END",
    "ABCAT_KO",
    "ABCAT_TRAP",
    "ABCAT_SHEER_FORCE",
]


def read_text(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def load_species(repo):
    names = []
    for line in read_text(os.path.join(repo, "constants/pokemon_constants.asm")).splitlines():
        s = line.split(";")[0].strip()
        if s.startswith("DEF NUM_POKEMON"):
            break
        m = re.match(r"const\s+(\w+)", s)
        if m:
            names.append(m.group(1))
    return names


def discover_ability_files(repo):
    """Return {ability_name: relative_path} for every data/abilities/**/*_mons.asm."""
    pattern = os.path.join(repo, "data", "abilities", "**", "*_mons.asm")
    found = {}
    for full in sorted(glob.glob(pattern, recursive=True)):
        rel = os.path.relpath(full, repo).replace("\\", "/")
        base = os.path.basename(full)
        assert base.endswith("_mons.asm"), rel
        name = base[: -len("_mons.asm")]
        assert name not in found, f"Duplicate ability file for {name}: {found[name]} and {rel}"
        found[name] = rel
    return found


def parse_species_list(repo, rel_path):
    """Parse species names from the first dw species list in rel_path (stopping at dw -1)."""
    mons = []
    for line in read_text(os.path.join(repo, rel_path)).splitlines():
        code = line.split(";")[0].strip()
        if not code or code.endswith(":"):
            continue
        m = re.match(r"^dw\s+(.+)$", code)
        if not m:
            continue
        for tok in m.group(1).split(","):
            tok = tok.strip()
            if not tok or tok.startswith("AFLAG_"):
                continue
            if tok == "-1":
                return mons
            mons.append(tok)
    raise AssertionError(f"{rel_path}: no dw -1 terminator")


def category_masks(name):
    """Return (cat_lo, cat_hi) for ability `name`."""
    lo = 0
    hi = 0
    if name in BOOST_ATK_ABILITIES:
        lo |= 1 << CAT_LO_BITS.index("ABCAT_BOOST_ATK")
    if name in BOOST_DEF_ABILITIES:
        lo |= 1 << CAT_LO_BITS.index("ABCAT_BOOST_DEF")
    if name == "tinted_lens":
        lo |= 1 << CAT_LO_BITS.index("ABCAT_EFF_DEF_ATK")
    if name in ("solid_rock", "fur_coat"):
        lo |= 1 << CAT_LO_BITS.index("ABCAT_EFF_DEF_DEF")
    if name in TYPE_IMMUNE_ORDER:
        lo |= 1 << CAT_LO_BITS.index("ABCAT_TYPE_IMMUNE")
    if name == "unaware":
        lo |= 1 << CAT_LO_BITS.index("ABCAT_UNAWARE")
    if name == "huge_power":
        lo |= 1 << CAT_LO_BITS.index("ABCAT_HUGE_POWER")
    if name == "mold_breaker":
        lo |= 1 << CAT_LO_BITS.index("ABCAT_MOLD_BREAKER")

    if name == "ultimate":
        hi |= 1 << CAT_HI_BITS.index("ABCAT_ULTIMATE")
    if name == "type_sync":
        hi |= 1 << CAT_HI_BITS.index("ABCAT_TYPE_SYNC")
    if name == "infiltrator":
        hi |= 1 << CAT_HI_BITS.index("ABCAT_INFILTRATOR")
    if name in ENTRY_ORDER:
        hi |= 1 << CAT_HI_BITS.index("ABCAT_ENTRY")
    if name in TURN_END_ORDER or name == "solar_power":
        hi |= 1 << CAT_HI_BITS.index("ABCAT_TURN_END")
    if name in KO_ORDER:
        hi |= 1 << CAT_HI_BITS.index("ABCAT_KO")
    if name in TRAP_ORDER:
        hi |= 1 << CAT_HI_BITS.index("ABCAT_TRAP")
    if name == "sheer_force":
        hi |= 1 << CAT_HI_BITS.index("ABCAT_SHEER_FORCE")
    return lo, hi


def build_outputs(repo):
    species_list = load_species(repo)
    species_set = set(species_list)
    ability_files = discover_ability_files(repo)

    ordered = (
        BOOST_ORDER
        + EFF_DEF_ORDER
        + TYPE_IMMUNE_ORDER
        + ENTRY_ORDER
        + TURN_END_ORDER
        + KO_ORDER
        + TRAP_ORDER
    )
    assert len(ordered) == len(set(ordered)), "Duplicate ability in ordered groups"
    for name in ordered:
        assert name in ability_files, f"Ordered ability missing file: {name}"

    remaining = sorted(name for name in ability_files if name not in set(ordered))
    all_abilities = ordered + remaining
    assert len(all_abilities) <= 255, f"Too many abilities for 1-byte ID: {len(all_abilities)}"

    ability_id = {name: i + 1 for i, name in enumerate(all_abilities)}
    species_abilities = {sp: [] for sp in species_list}

    for name in all_abilities:
        rel = ability_files[name]
        for sp in parse_species_list(repo, rel):
            assert sp in species_set, f"{rel}: unknown species {sp}"
            if name not in species_abilities[sp]:
                species_abilities[sp].append(name)

    # Validate max abilities per species and sort by canonical ability_id
    for sp, abs_list in species_abilities.items():
        if len(abs_list) > MAX_ABILITIES_PER_SPECIES:
            raise AssertionError(
                f"Species {sp} has {len(abs_list)} abilities (max {MAX_ABILITIES_PER_SPECIES}): {abs_list}"
            )
        abs_list.sort(key=lambda n: ability_id[n])

    # Generate constants/ability_constants.asm
    c_lines = [
        "; Generated by tools/ability_table.py from data/abilities/**/*_mons.asm.",
        "; Do not edit by hand.",
        "",
        "\tconst_def",
        "\tconst ABILITY_NONE ; 0",
    ]
    groups = [
        ("BOOST", BOOST_ORDER),
        ("EFF_DEF", EFF_DEF_ORDER),
        ("TYPE_IMMUNE", TYPE_IMMUNE_ORDER),
        ("ENTRY", ENTRY_ORDER),
        ("TURN_END", TURN_END_ORDER),
        ("KO", KO_ORDER),
        ("TRAP", TRAP_ORDER),
        ("OTHER", remaining),
    ]
    for gname, gitems in groups:
        c_lines.append("")
        c_lines.append(f"; {gname} ({len(gitems)})")
        if gname != "OTHER":
            c_lines.append(f"DEF ABILITY_{gname}_FIRST EQU const_value")
        for name in gitems:
            c_lines.append(f"\tconst ABILITY_{name.upper()} ; {ability_id[name]}")
        if gname != "OTHER":
            c_lines.append(f"DEF NUM_{gname}_ABILITIES EQU const_value - ABILITY_{gname}_FIRST")

    c_lines += [
        "",
        "DEF NUM_ABILITIES EQU const_value - 1",
        "",
        "; SpeciesAbilities entry layout (8 bytes per species, indexed by 16-bit species index):",
        ";   cat_lo, cat_hi first so hot-path cache checks need 0-1 inc hl.",
        "DEF SPECIES_ABILITY_CAT_LO EQU 0",
        "DEF SPECIES_ABILITY_CAT_HI EQU 1",
        "DEF SPECIES_ABILITY_1      EQU 2",
        "DEF SPECIES_ABILITY_2      EQU 3",
        "DEF SPECIES_ABILITY_3      EQU 4",
        "DEF SPECIES_ABILITY_4      EQU 5",
        "DEF SPECIES_ABILITY_SIZE   EQU 8",
        "DEF MAX_SPECIES_ABILITIES  EQU 4",
        "",
        "; Category mask byte 0 (CAT_LO)",
    ]
    for i, bname in enumerate(CAT_LO_BITS):
        c_lines.append(f"DEF {bname}_F EQU {i}")
        c_lines.append(f"DEF {bname}   EQU 1 << {i}")

    c_lines += ["", "; Category mask byte 1 (CAT_HI)"]
    for i, bname in enumerate(CAT_HI_BITS):
        c_lines.append(f"DEF {bname}_F EQU {i}")
        c_lines.append(f"DEF {bname}   EQU 1 << {i}")
    c_lines.append("")
    const_text = "\n".join(c_lines)

    # Generate data/abilities/species_abilities.asm
    d_lines = [
        "; Generated by tools/ability_table.py from data/abilities/**/*_mons.asm.",
        "; Do not edit by hand.",
        ";",
        "; 8 bytes per species (indexed by 16-bit species index, 0..NUM_POKEMON):",
        ";   db cat_lo, cat_hi, ability1, ability2, ability3, ability4, 0, 0",
        "",
        "SpeciesAbilities::",
        "\tdb $00, $00, ABILITY_NONE, ABILITY_NONE, ABILITY_NONE, ABILITY_NONE, 0, 0 ; 0 (invalid)",
    ]
    for idx, sp in enumerate(species_list, start=1):
        abs_list = species_abilities[sp]
        slots = [
            f"ABILITY_{abs_list[k].upper()}" if len(abs_list) > k else "ABILITY_NONE"
            for k in range(MAX_ABILITIES_PER_SPECIES)
        ]
        lo = hi = 0
        for n in abs_list:
            n_lo, n_hi = category_masks(n)
            lo |= n_lo
            hi |= n_hi
        d_lines.append(f"\tdb ${lo:02x}, ${hi:02x}, {', '.join(slots)}, 0, 0 ; {idx} {sp}")
    d_lines.append("")
    data_text = "\n".join(d_lines)

    return const_text, data_text


def main():
    args = sys.argv[1:]
    check = "--check" in args
    args = [a for a in args if a != "--check"]
    repo = args[0] if args else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

    const_text, data_text = build_outputs(repo)
    targets = [
        (os.path.join(repo, CONST_OUT), const_text),
        (os.path.join(repo, DATA_OUT), data_text),
    ]
    if check:
        stale = []
        for path, expected in targets:
            if not os.path.exists(path) or read_text(path) != expected:
                stale.append(path)
        if stale:
            print("Out-of-date generated ability files:", ", ".join(stale), file=sys.stderr)
            sys.exit(1)
        return

    for path, content in targets:
        if os.path.exists(path) and read_text(path) == content:
            continue
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(content)


if __name__ == "__main__":
    main()
