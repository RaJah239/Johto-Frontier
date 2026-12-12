"""Paired S2g component benchmarks against the accepted S2f-R checkpoint."""
import argparse
import json
from pathlib import Path
import random
import statistics
import sys
import tempfile
import zlib

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "tests/emulator"), str(ROOT / "tools")]
from benchmark_s2fr_revision import build_control, footprint
from harness import Game
from test_s2c_alloc_cow import (V2_STAGE, invoke_v2, make_test_mon, read_sram,
                              read_wram5, ref_pool_phys_addr, write_sram)
from test_s2e_domains_2pc import clear_all_sram

BASELINE = "4def3f24c"
BASELINE_SHA = "89490c8028e0201d0df20813b0e8b8a50bfd3e5dd0da60ed6fc7ab03a519baa4"


def measure(rom):
    rows = {}
    def record(label, cycles):
        rows.setdefault(label, []).append(cycles)

    for _ in range(3):
        with Game(rom) as g:
            g.gb.rtc_lock_experimental(True)
            for size in (0, 1, 16, 32, 45, 896, 910, 916, 1363, 5349, 5381, 8190, 8192):
                data = random.Random(0x526700 + size).randbytes(size)
                if data:
                    write_sram(g, 2, 0xA000, data)
                result = invoke_v2(g, "StorageCRC32", hl=0xA000, bc=size, sram_bank=2, double_speed=True)
                assert read_wram5(g, 0xD542, 4) == zlib.crc32(data).to_bytes(4, "little")
                record(f"CRC32_{size}", result[-1])

        with Game(rom) as g:
            g.gb.rtc_lock_experimental(True)
            clear_all_sram(g)
            def call(name, label=None, allow_error=False, **kwargs):
                result = invoke_v2(g, name, double_speed=True, limit=800, **kwargs)
                assert allow_error or not result[0], (name, result)
                if label:
                    record(label, result[-1])
                return result

            def put(slot, tag, label=None):
                return call("StorageV2_WriteBoxSlot", label, bc=((slot // 20 + 1) << 8) | (slot % 20 + 1),
                            hl=V2_STAGE, data=make_test_mon(tag))

            def working(name, data):
                bank, address = g.symbol(name)
                write_sram(g, bank, address, data)

            def cold(label):
                g.gb.memory[0xC000:0xD000] = bytes(0x1000)
                for bank in range(1, 8):
                    g.gb.memory[0xFF70] = bank
                    g.gb.memory[0xD000:0xE000] = bytes(0x1000)
                return call("StorageV2_ColdLoadSelect", label)

            call("StorageV2_InitBoxes")
            call("StorageV2_CommitD3", "D3_first_empty")
            call("StorageV2_CommitD1", hl=0xD600, data=bytes(16))
            call("StorageV2_CommitD1", "D1_options", hl=0xD600, data=bytes([0x12] * 16))
            call("StorageV2_CommitD1", "D1_RTC", hl=0xD600, data=bytes([0x12] * 9 + [0x21] * 7))
            call("StorageV2_CommitD2")
            working("sV2StorageTower", bytes([0x11] * 20))
            call("StorageV2_CommitD2", "D2_tower")
            working("sV2StorageFactoryControls", bytes([0x22] * 12))
            call("StorageV2_CommitD2", "D2_factory")
            call("StorageV2_MirrorCoreAtomic", "Mirror_0")
            call("StorageV2_CommitD3", "D3_0_unchanged")
            cold("Cold_0")
            filled = 0
            for occupancy in (160, 320, 360):
                for slot in range(filled, occupancy):
                    put(slot, 3000 + slot)
                call("StorageV2_CommitD3", f"D3_bulk_to_{occupancy}")
                call("StorageV2_MirrorCoreAtomic", f"Mirror_{occupancy}")
                call("StorageV2_CommitD3", f"D3_{occupancy}_unchanged")
                filled = occupancy
            call("StorageV2_SwapBoxSlots", bc=0x0101, de=0x1214)
            call("StorageV2_CommitD3", "D3_directory_only")
            for count in (1, 5, 10):
                call("StorageV2_MirrorCoreAtomic")
                for slot in range(count):
                    put(slot, 8000 + count * 100 + slot, "COW_committed" if count == 1 else None)
                call("StorageV2_CommitD3", f"D3_{count}_edits")
            call("StorageV2_MirrorCoreAtomic")
            # Original physical Pool-0 overflow ref 198 belongs to virtual slot 197.
            old = call("StorageV2_GetWorkingPointer", bc=197)[4]
            assert old == 198
            put(197, 9200, "COW_old_overflow")
            call("StorageV2_CommitD3", "D3_overflow_edit")
            call("StorageV2_MirrorCoreAtomic")
            put(20, 9300)
            working("sV2StorageTower", bytes([0x99] * 20))
            call("StorageV2_CommitTowerReward2PC", "Reward2PC_360")
            put(21, 9301)  # coordinated mirror must not commit this unrelated W edit
            call("StorageV2_CommitD2", "D2_post_reward_coordinated")
            call("StorageV2_AbortWorking")
            call("StorageV2_MirrorCoreAtomic")
            for slot in range(10):
                put(slot, 9400 + slot)
            refused = call("StorageV2_WriteBoxSlot", "Reserve_need_save", allow_error=True,
                           bc=0x010B, hl=V2_STAGE, data=make_test_mon(9500))
            assert refused[0] and refused[1] == 1
            save_cycles = call("StorageV2_CommitD3")[-1]
            retry_cycles = put(10, 9500)[-1]
            record("Reserve_save_and_retry", save_cycles + retry_cycles)
            call("StorageV2_AbortWorking")
            put(0, 9600)
            put(0, 9601, "COW_working")
            call("StorageV2_ReleaseBoxSlot", "Release_working", bc=0x0101)
            call("StorageV2_AbortWorking")
            cold("Cold_360")
            # Ref 197 remains committed across the preceding edits; repair Bank-1 overflow.
            rb, address = ref_pool_phys_addr(0, 197)
            original = read_sram(g, rb, address, 45)
            write_sram(g, rb, address, bytes([0xFF] * 45))
            cold("Cold_recover_one_360")
            assert read_sram(g, rb, address, 45) == original
            selected = read_wram5(g, 0xD55D, 1)[0]
            active_bank, active = g.symbol("sV2CoreImageB" if selected & 0x80 else "sV2CoreImageA")
            old = read_sram(g, active_bank, active + 32, 1)[0]
            write_sram(g, active_bank, active + 32, bytes([old ^ 1]))
            cold("Cold_corrupt_image_fallback_360")
        with Game(rom) as g:
            g.gb.rtc_lock_experimental(True)
            clear_all_sram(g)
            assert not invoke_v2(g, "StorageV2_InitBoxes", double_speed=True)[0]
            assert not invoke_v2(g, "StorageV2_CommitD3", double_speed=True)[0]
            for slot in range(360):
                result = invoke_v2(g, "StorageV2_WriteBoxSlot", double_speed=True,
                                   bc=((slot // 20 + 1) << 8) | (slot % 20 + 1),
                                   hl=V2_STAGE, data=make_test_mon(3000 + slot))
                assert not result[0]
            result = invoke_v2(g, "StorageV2_CommitD3", double_speed=True, limit=800)
            assert not result[0]
            record("D3_all_360_added", result[-1])
    assert all(len(values) == 3 for values in rows.values())
    return {label: {"min": min(values), "median": statistics.median(values), "max": max(values),
                    "frames": statistics.median(values) / 140448} for label, values in rows.items()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    candidate = ROOT / "tests/storage/storage_v2.gbc"
    with tempfile.TemporaryDirectory(prefix="jf-s2g-control-") as temporary:
        control = build_control(Path(temporary), BASELINE, BASELINE_SHA)
        report = {"baseline_commit": BASELINE, "repetitions": 3, "cycles_per_frame": 140448,
                  "rtc": "locked", "cpu": "CGB double speed", "scope": "isolated component routines; not live game UI",
                  "before_memory": footprint(control), "after_memory": footprint(candidate),
                  "before": measure(control), "after": measure(candidate)}
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(report, indent=2) + "\n")
    for label, after in report["after"].items():
        before = report["before"][label]
        print(f"{label:34s} {before['median']:>10,d} ({before['frames']:7.3f}f) -> "
              f"{after['median']:>10,d} ({after['frames']:7.3f}f)")
    print("Memory:", report["before_memory"], "->", report["after_memory"])


if __name__ == "__main__":
    main()
