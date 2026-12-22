"""Bill's PC box-switch benchmark: all 16 boxes empty vs all 320 slots full.

Frame-resolution, no pass/fail thresholds (see TESTING.md, "Phase 3").
Measures one Right press on the box name, from ManageBoxes.pressed_right
to the next ManageBoxes.loop entry (box redrawn), for each of the 16 switches
of a full lap.
"""
import argparse
import json
from pathlib import Path
import platform
import statistics
import subprocess
import sys
import time
import importlib.metadata

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
sys.path.insert(0, str(ROOT / "tools"))
from harness import Game, ROM
from opening import reach_town
from pc_setup import fill_pc, open_bills_pc, NUM_BOXES, MONS_PER_BOX
from benchmark import RoutineTimer, digest


def box_icons(game):
    return sum(1 for b in game.read("wBillsPC_BoxList", MONS_PER_BOX) if b)


def lap(game, expected_icons):
    """One full 16-box lap via Right on the box name. Returns (frames, walls)."""
    open_bills_pc(game)
    game.press("up", 2, 20)
    assert game.read("wBillsPC_CursorPos")[0] < 0x10, "cursor not on box name"
    assert game.read("wCurBox")[0] == 0 and box_icons(game) == expected_icons
    timer = RoutineTimer(game, "ManageBoxes.pressed_right", "ManageBoxes.loop")
    frames, walls = [], []
    try:
        for step in range(NUM_BOXES):
            timer.reset()
            started = time.perf_counter()
            game.gb.button_press("right")
            for _ in range(200):
                if timer.result is not None:
                    break
                game.tick(1)
            else:
                raise AssertionError("box switch not completed")
            game.gb.button_release("right")
            walls.append(time.perf_counter() - started)
            frames.append(timer.result)
            game.tick(12)  # let input repeat state settle
            assert game.read("wCurBox")[0] == (step + 1) % NUM_BOXES
            assert box_icons(game) == expected_icons, (step, box_icons(game))
    finally:
        timer.close()
    return frames, walls


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repeats", type=int, default=3)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--rom", type=Path, default=ROM,
                        help="ROM to run (its .sym beside it); default: the repository build")
    args = parser.parse_args()
    if args.repeats < 2:
        parser.error("--repeats must be at least 2")
    rom = args.rom.resolve()
    if not rom.with_suffix(".sym").is_file():
        parser.error(f"no symbol file beside {rom}")
    results = {}
    with Game(rom) as game:
        game.gb.rtc_lock_experimental(True)
        reach_town(game)
        empty = game.save_state()
        fill_pc(game)
        full = game.save_state()
        for name, state, icons in (("pc_all_boxes_empty", empty, 0),
                                   ("pc_all_boxes_full", full, MONS_PER_BOX)):
            runs, host = [], []
            for _ in range(args.repeats):
                game.load_state(state)
                frames, walls = lap(game, icons)
                runs.append(frames)
                host.append(walls)
            assert all(r == runs[0] for r in runs), (name, runs)
            per_switch = runs[0]
            results[name] = {
                "frames_per_switch": per_switch,
                "median_frames": statistics.median(per_switch),
                "mean_frames": statistics.mean(per_switch),
                "max_frames": max(per_switch),
                "lap_frames": sum(per_switch),
                "host_seconds_per_lap": [sum(w) for w in host],
                "fixture_sha256": digest(state),
                "boundary": "ManageBoxes.pressed_right entry to next ManageBoxes.loop entry"}
    report = {"schema": 1,
              # this checkout's HEAD: it names the ROM only for the default build
              "rom_commit": subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
              "rom": str(rom), "rom_sha256": digest(rom.read_bytes()),
              "symbols_sha256": digest(rom.with_suffix(".sym").read_bytes()),
              "pyboy": importlib.metadata.version("pyboy"), "python": platform.python_version(),
              "host": platform.platform(), "repeats": args.repeats,
              "rtc": "locked before boot via rtc_lock_experimental(True)",
              "scenario": "Bill's PC opened from the pocket-PC script, cursor on box name, 16 Right presses (one lap)",
              "units": "emulated frames (quantized); host seconds separate",
              "results": results}
    for name, r in results.items():
        print(f"{name}: median={r['median_frames']} mean={r['mean_frames']:.2f} "
              f"max={r['max_frames']} lap={r['lap_frames']} frames; "
              f"per switch={r['frames_per_switch']}; "
              f"host/lap median={statistics.median(r['host_seconds_per_lap']):.3f}s")
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
