"""Measure S3 draft byte-stream primitives; excludes identity serialization/UI."""
import argparse
import json
from pathlib import Path
import random
import statistics
import sys
import zlib

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "tests/emulator"), str(ROOT / "tools")]
from benchmark_s2fr_revision import footprint
from harness import Game
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import invoke_v2, read_sram, read_wram5, write_wram5
from test_s2e_domains_2pc import clear_all_sram
from test_s3_core_overlay import prepare
from test_s3_game_owner import ROM as GAME_ROM, call as owner_call
from test_s3_tf_overlay import unsealed as prepare_tf
from test_s3_factory_owner import setup as setup_factory, expected_snapshot
from test_s3_options_owner import seed as seed_options, live as live_options, NEW as OPTIONS_NEW
from test_storage_images import game_owner_fixture, install_storage_catalog


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    rows = {}
    d1_cycles = {"D1_fresh_intended_checksum": [], "D1_steady_intended_checksum": []}
    for _ in range(3):
        with Game(V2_ROM) as g:
            g.gb.rtc_lock_experimental(True)
            clear_all_sram(g)
            write_wram5(g, 0xD600, bytes(range(16)))
            for name in d1_cycles:
                result = invoke_v2(g, "StorageV2_CommitD1", hl=0xD600, double_speed=True)
                assert not result[0]
                d1_cycles[name].append(result[-1])
            raw = read_sram(g, *g.symbol("sV2OptImageB"), 32)
            assert raw[16:] == bytes(range(16))
            assert int.from_bytes(raw[10:14], "little") == zlib.crc32(raw[:10] + raw[16:])
    for name, values in d1_cycles.items():
        rows[name] = {"min": min(values), "median": statistics.median(values), "max": max(values),
                      "frames": statistics.median(values) / 140448}
    for force in (0, 1):
        values = []
        for _ in range(3):
            with Game(GAME_ROM) as g:
                g.gb.rtc_lock_experimental(True)
                clear_all_sram(g)
                assert not owner_call(g, "StorageV2_InitBoxes")[0]
                assert not owner_call(g, "StorageV2_CommitD3")[0]
                seed_options(g)
                live_options(g)
                result = owner_call(g, "StorageV2_SaveOptions", a=force)
                assert not result[0]
                raw = read_sram(g, *g.symbol("sV2OptImageB"), 32)
                assert raw[16:23] == bytes([OPTIONS_NEW[0] & ~16]) + OPTIONS_NEW[1:]
                assert int.from_bytes(raw[10:14], "little") == zlib.crc32(raw[:10] + raw[16:])
                values.append(result[-1])
        rows[f"D1_owner_options_force_clock_{force}"] = {
            "min": min(values), "median": statistics.median(values), "max": max(values),
            "frames": statistics.median(values) / 140448}
    for bank, length, offset in ((1, 2934, 32), (2, 261, 3342)):
        values = []
        for _ in range(3):
            with Game(V2_ROM) as g:
                g.gb.rtc_lock_experimental(True)
                target_bank, base, expected = prepare(g)
                data = random.Random(0x530000 + length).randbytes(length)
                g.gb.memory[0xFF70] = bank
                g.gb.memory[0xD000:0xD000 + length] = data
                g.gb.memory[0xFF70] = 5
                result = invoke_v2(g, f"StorageV2_CaptureCoreWRAM{bank}",
                                   hl=0xD000, bc=length, de=offset, double_speed=True)
                assert not result[0]
                expected[offset - 32:offset - 32 + length] = data
                assert read_sram(g, target_bank, base + 32, 5349) == expected
                crc = int.from_bytes(read_wram5(g, g.symbol("wStorageDraftCRC")[1], 4), "little")
                assert crc ^ 0xFFFFFFFF == zlib.crc32(expected)
                values.append(result[-1])
        rows[f"WRAM{bank}_{length}_byte_overlay"] = {
            "min": min(values), "median": statistics.median(values), "max": max(values),
            "frames": statistics.median(values) / 140448}
    owner_cycles = []
    for _ in range(3):
        with Game(GAME_ROM) as g:
            g.gb.rtc_lock_experimental(True)
            bank, base, _ = prepare(g)
            install_storage_catalog(g)
            game_owner_fixture(g)
            result = owner_call(g, "StorageCaptureGame", a=0, bc=0)
            assert not result[0]
            body = read_sram(g, bank, base + 32, 5349)
            crc = int.from_bytes(read_wram5(g, g.symbol("wStorageDraftCRC")[1], 4), "little")
            assert crc ^ 0xFFFFFFFF == zlib.crc32(body)
            owner_cycles.append(result[-1])
    rows["Game_owner_static_six_with_canonicalisation"] = {
        "min": min(owner_cycles), "median": statistics.median(owner_cycles), "max": max(owner_cycles),
        "frames": statistics.median(owner_cycles) / 140448}
    tf_cycles = []
    for _ in range(3):
        with Game(V2_ROM) as g:
            g.gb.rtc_lock_experimental(True)
            bank, base = prepare_tf(g)
            data = random.Random(0x53_D200).randbytes(856)
            g.gb.memory[0xFF70] = 1
            g.gb.memory[0xD000:0xD000 + len(data)] = data
            g.gb.memory[0xFF70] = 5
            result = invoke_v2(g, "StorageV2_CaptureTFWRAM1", hl=0xD000, bc=856, de=20, double_speed=True)
            assert not result[0]
            raw = read_sram(g, bank, base, 916)
            assert raw[20:876] == data
            crc = int.from_bytes(read_wram5(g, g.symbol("wStorageDraftCRC")[1], 4), "little")
            assert crc ^ 0xFFFFFFFF == zlib.crc32(raw[:14] + raw[20:])
            tf_cycles.append(result[-1])
    rows["WRAM1_856_byte_TF_overlay"] = {
        "min": min(tf_cycles), "median": statistics.median(tf_cycles), "max": max(tf_cycles),
        "frames": statistics.median(tf_cycles) / 140448}
    factory_cycles = []
    for _ in range(3):
        with Game(GAME_ROM) as g:
            g.gb.rtc_lock_experimental(True)
            live, words = setup_factory(g)
            _, capture = g.symbol("StorageV2_TestFactoryCapture")
            result = owner_call(g, "StorageV2_CommitD2Captured", hl=capture)
            assert not result[0]
            raw = read_sram(g, *g.symbol("sV2TFImageB"), 916)
            assert raw[20:448] == expected_snapshot(live, words)
            assert int.from_bytes(raw[14:18], "little") == zlib.crc32(raw[:14] + raw[20:])
            factory_cycles.append(result[-1])
    rows["D2_commit_with_one_static_canonical_snapshot"] = {
        "min": min(factory_cycles), "median": statistics.median(factory_cycles), "max": max(factory_cycles),
        "frames": statistics.median(factory_cycles) / 140448}
    report = {"scope": "Byte-stream and owner components only; no full-game UI/manual save timing",
                      "repetitions": 3, "cycles_per_frame": 140448,
                      "cpu": "CGB double speed", "rtc": "locked",
                      "memory": footprint(V2_ROM), "game_owner_fixture_memory": footprint(GAME_ROM),
                      "components": rows}
    output = json.dumps(report, indent=2) + "\n"
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(output)
    print(output)


if __name__ == "__main__":
    main()
