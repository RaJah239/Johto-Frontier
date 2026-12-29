"""Tileset graphics load benchmark: LoadTilesetGFX for every tileset.

CPU cycles of LoadTilesetGFX (interrupts and the LCD off, as map setup runs
it), shown in frames. PyBoy runs GDMA in no time, so its hardware time (32
T-cycles per 16-byte block) is added from the tiles copied. Deterministic,
no thresholds. --rom times another build (its .sym beside it).
"""
import argparse
import json
from pathlib import Path
import statistics
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
from harness import Game, ROM
from tileset_lab import GDMA_BLOCKS_PER_FRAME, TilesetLab, reach_overworld, tilesets


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rom", type=Path, default=ROM,
                        help="ROM to run (its .sym beside it); default: the repository build")
    parser.add_argument("--output", type=Path)
    parser.add_argument("--compare", type=Path, help="earlier --output to show deltas against")
    parser.add_argument("--repeats", type=int, default=2,
                        help="loads of each tileset, which must all take the same time")
    args = parser.parse_args()
    if args.repeats < 1:
        parser.error("--repeats must be at least 1")
    rom = args.rom.resolve()
    if not rom.with_suffix(".sym").is_file():
        parser.error(f"no symbol file beside {rom}")
    old = json.loads(args.compare.read_text())["frames"] if args.compare else {}
    frames = {}
    with Game(rom) as game:
        reach_overworld(game)
        lab = TilesetLab(game)
        frame = lab.frame_cycles()
        for name, value in tilesets():
            runs = {lab.load(value)[:2] for _ in range(args.repeats)}
            assert len(runs) == 1, f"{name}: loads took different times: {runs}"
            (cycles, gdma_tiles), = runs
            frames[name] = round(cycles / frame + gdma_tiles / GDMA_BLOCKS_PER_FRAME, 4)
            line = f"{name:32} {frames[name]:7.3f} frames"
            if name in old:
                line += f"  (was {old[name]:.3f}, {frames[name] - old[name]:+.3f})"
            print(line)
    values = list(frames.values())
    summary = {"median": statistics.median(values), "max": max(values), "total": sum(values)}
    print(" ".join(f"{key} {value:.3f}" for key, value in summary.items()))
    if args.output:
        args.output.write_text(json.dumps({"rom": str(rom), "frame_cycles": frame,
                                           "frames": frames, "summary": summary}, indent=1) + "\n")


if __name__ == "__main__":
    main()
