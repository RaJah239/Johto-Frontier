"""Rebuild the pre-review fixture and measure the S2f-R revision with one harness.

Run with .venv/bin/python tools/benchmark_s2fr_revision.py under WSL.
Only synthetic, in-memory cartridge saves are used. No tracked source is replaced.
"""
import hashlib
import json
from pathlib import Path
import re
import statistics
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
from harness import Game
from test_s2b_layout_pools import _parse_syms
from test_s2c_alloc_cow import V2_STAGE, invoke_v2, make_test_mon
from test_s2e_domains_2pc import clear_all_sram

BASELINE = "75b6a23d1"
BASELINE_SHA = "1080a5484279883c0c06f909e61440802354482dbbb8242a76f28cf75309fe88"


def build_control(folder, revision=BASELINE, expected_sha=BASELINE_SHA):
    def historical(relative):
        return subprocess.check_output(["git", "show", f"{revision}:{relative}"], cwd=ROOT).decode()

    constants = folder / "storage_v2_constants.asm"
    constants.write_text(historical("constants/storage_v2_constants.asm"))
    driver = historical("tests/storage/driver_v2.asm")
    for name in ("packed_codec45", "storage_v2_pools", "storage_v2_alloc", "storage_v2_dir",
                 "storage_integrity", "storage_crc32_matrices", "storage_v2_pool_crc", "storage_v2_domains"):
        relative = f"engine/pc/{name}.asm"
        source = historical(relative).replace('"constants/storage_v2_constants.asm"', f'"{constants.as_posix()}"')
        path = folder / f"{name}.asm"
        path.write_text(source)
        driver = driver.replace(f'INCLUDE "{relative}"', f'INCLUDE "{path.as_posix()}"')
    (folder / "driver.asm").write_text(driver)
    rom = folder / "storage_v2.gbc"
    commands = [
        ["rgbasm", "-Q8", "-P", "includes.asm", "-Weverything", "-Wnumeric-string=2", "-Wtruncation=1",
         "-o", str(folder / "driver.o"), str(folder / "driver.asm")],
        ["rgblink", "-n", str(rom.with_suffix(".sym")), "-m", str(rom.with_suffix(".map")),
         "-l", "tests/storage/layout.link", "-o", str(rom), "tests/storage/ram_v2.o",
         str(folder / "driver.o"), "tests/storage/base_data.o"],
        ["rgbfix", "-Cjv", "-t", "JF_STORAGE_V2", "-m", "0x10", "-r", "3", "-p", "0", str(rom)],
    ]
    for command in commands:
        subprocess.run(command, cwd=ROOT, check=True)
    assert hashlib.sha256(rom.read_bytes()).hexdigest() == expected_sha
    return rom


def measure(rom):
    results = {}
    for _ in range(3):
        with Game(rom) as g:
            clear_all_sram(g)
            # Halt the cartridge RTC with all calendar/time registers zero.
            for register in range(0x08, 0x0D):
                g.gb.memory[0x4000] = register
                g.gb.memory[0xA000] = 0x40 if register == 0x0C else 0
            g.gb.memory[0x6000] = 0
            g.gb.memory[0x6000] = 1
            g.gb.memory[0x4000] = 1

            def call(name, label=None, **kwargs):
                result = invoke_v2(g, name, double_speed=True, limit=500, **kwargs)
                assert not result[0], (name, result)
                if label:
                    results.setdefault(label, []).append(result[-1])
                return result

            call("StorageV2_InitBoxes")
            call("StorageV2_CommitD3", "D3_empty_first")
            for slot in range(360):
                call("StorageV2_WriteBoxSlot", bc=((slot // 20 + 1) << 8) | (slot % 20 + 1),
                     hl=V2_STAGE, data=make_test_mon(3000 + slot))
            call("StorageV2_CommitD3", "D3_bulk_360_added")
            call("StorageV2_MirrorCoreAtomic", "Mirror_360")
            call("StorageV2_CommitD3", "D3_unchanged_360")
            call("StorageV2_SwapBoxSlots", bc=0x0101, de=0x1214)
            call("StorageV2_CommitD3", "D3_directory_only")
            for edits in (1, 5, 10):
                call("StorageV2_MirrorCoreAtomic")
                for slot in range(edits):
                    call("StorageV2_WriteBoxSlot", "COW_committed_360" if edits == 1 else None,
                         bc=0x0101 + slot, hl=V2_STAGE, data=make_test_mon(8000 + edits * 100 + slot))
                call("StorageV2_CommitD3", f"D3_{edits}_edited")
            call("StorageV2_MirrorCoreAtomic")
            call("StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(9500))
            call("StorageV2_WriteBoxSlot", "COW_working_360", bc=0x0101,
                 hl=V2_STAGE, data=make_test_mon(9501))
            call("StorageV2_ReleaseBoxSlot", "Release_working_360", bc=0x0101)
            call("StorageV2_ReleaseBoxSlot", "Release_committed_360", bc=0x0102)
    return {label: {"min": min(values), "median": statistics.median(values), "max": max(values),
                    "frames": statistics.median(values) / 140448} for label, values in results.items()}


def footprint(rom):
    symbols = _parse_syms(rom.with_suffix(".sym"))
    result = {name: symbols[f"StorageV2_{name}End"][1] - symbols[f"StorageV2_{name}Start"][1]
              for name in ("Pools", "Alloc", "Dir", "PoolCRC", "Domains")}
    # S3 adds serializer shims after DomainsEnd: count every linked section,
    # rather than treating that label as the end of the entire bank.
    map_text = rom.with_suffix(".map").read_text()
    selected, used = False, 0
    for line in map_text.splitlines():
        if line == "ROMX bank #117:":
            selected = True
            continue
        if selected and line and not line[0].isspace():
            break
        if selected:
            section = re.search(r"SECTION:.*\(\$([0-9a-f]+) bytes\)", line)
            if section:
                used += int(section[1], 16)
    assert selected
    result["ROMX_bank_117_used"] = used
    result["ROM0_used"] = int(re.search(r"ROM0: (\d+) bytes used", map_text)[1])
    result["ROMX_total_used"] = int(re.search(r"ROMX: (\d+) bytes used", map_text)[1])
    result["ROM_SHA256"] = hashlib.sha256(rom.read_bytes()).hexdigest()
    return result


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="jf-s2fr-control-") as temporary:
        control = build_control(Path(temporary))
        report = {"baseline": BASELINE, "repetitions": 3, "cycles_per_frame": 140448,
                  "before_memory": footprint(control),
                  "after_memory": footprint(ROOT / "tests/storage/storage_v2.gbc"),
                  "before": measure(control), "after": measure(ROOT / "tests/storage/storage_v2.gbc")}
        print(json.dumps(report, indent=2))
