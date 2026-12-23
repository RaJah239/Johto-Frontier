#!/usr/bin/env python3
"""Validate the base data, build both ROMs and run the species tests, after
reorder_pokemon.py.

    python3 reorder_pokemon_check.py

Run it from WSL in the repo root (it uses make and .venv/bin/python). After
the build it prints the icon and frames bank usage. If a bank overflows it
also prints split points that fit: set them at the top of reorder_pokemon.py,
undo with `git checkout -- .` and run reorder_pokemon.py again.
"""

import subprocess
import sys

import reorder_pokemon as rp

ROMS = ["johtofrontier.gbc", "johtofrontier_debug.gbc"]
TESTS = """test_16bit_dex_entries test_16bit_dex_order test_16bit_dex_positions test_16bit_dex_flags
test_16bit_icons test_footprints test_16bit_placeholders test_16bit_wild test_16bit_tables
test_16bit_base_data test_16bit_cries test_16bit_names test_16bit_pics_palettes test_16bit_pic_anims
test_16bit_evos_pointers test_16bit_learnsets test_16bit_tmhm test_16bit_species_checks
test_16bit_script_species test_16bit_event_mons test_debug_menu""".split()


def banks():
    files = rp.Files()
    icons, frames = rp.current_splits(files)
    report, over = rp.bank_report(files, rp.current_order(files), icons, frames)  # suggests on overflow
    print("\n".join(report), flush=True)
    return over


def main():
    validate = subprocess.run([sys.executable, "tools/content_tools.py", "validate"], cwd=rp.ROOT)
    if validate.returncode:
        return 1
    print("Building", " and ".join(ROMS), "...", flush=True)
    build = subprocess.run(["make", "-j8", *ROMS], cwd=rp.ROOT, text=True, capture_output=True)
    if build.returncode:
        out = (build.stdout + build.stderr).splitlines()
        errors = [line for line in out if "error" in line.lower()] or out[-30:]
        print("Build failed:\n" + "\n".join(errors[-30:]))
        banks()
        return 1
    if banks():
        return 1
    print(f"Running {len(TESTS)} species test files ...", flush=True)
    test = subprocess.run([".venv/bin/python", "-m", "pytest", "-q", "-p", "no:cacheprovider", "-n", "4",
                           *(f"tests/emulator/{t}.py" for t in TESTS)], cwd=rp.ROOT)
    return test.returncode


if __name__ == "__main__":
    try:
        sys.exit(main())
    except rp.Abort as e:
        sys.exit(f"error: {e}")
