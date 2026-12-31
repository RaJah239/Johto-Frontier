"""Overworld step benchmark: CPU cycles of UpdateOverworldMap per step.

UpdateOverworldMap runs once at the start of every step: it moves the map
anchor and queues the entering screen edge for VBlank. This walks a fixed
route in New Bark Town (all four directions, both metatile halves, the map
border) and times each call from entry to return. A VBlank landing inside
a call is counted with it, so the median and minimum are reported.
Deterministic, no thresholds. --rom times another build (its .sym beside it).
"""
import argparse
import json
from pathlib import Path
import statistics
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
from harness import Game, ROM
from opening import reach_town

# (button, frames held): 16 frames walk one step
ROUTE = [("down", 16 * 2), ("left", 16 * 4), ("up", 16 * 4),
         ("down", 16 * 4), ("right", 16 * 4), ("up", 16 * 2)]
DIRECTIONS = ("down", "up", "left", "right")


class StepTimer:
    def __init__(self, game):
        self.game = game
        self.samples = {d: [] for d in DIRECTIONS}
        self.start = self.ret = None
        game.gb.hook_register(*game.symbol("UpdateOverworldMap"), self.enter, None)

    def enter(self, _):
        gb = self.game.gb
        sp = gb.register_file.SP
        address = gb.memory[sp] | gb.memory[sp + 1] << 8
        bank = 0 if address < 0x4000 else gb.memory[self.game.symbol("hROMBank")[1]]
        if self.ret is None:  # one caller: hook its return address once
            self.ret = bank, address
            gb.hook_register(bank, address, self.leave, None)
        assert self.ret == (bank, address), (self.ret, bank, address)
        self.direction = DIRECTIONS[self.game.read("wPlayerStepDirection")[0] & 3]
        self.sp = sp + 2
        self.start = gb._cycles()

    def leave(self, _):
        gb = self.game.gb
        if self.start is None or gb.register_file.SP != self.sp:
            return
        self.samples[self.direction].append(gb._cycles() - self.start)
        self.start = None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rom", type=Path, default=ROM,
                        help="ROM to run (its .sym beside it); default: the repository build")
    parser.add_argument("--output", type=Path)
    parser.add_argument("--compare", type=Path, help="earlier --output to show deltas against")
    parser.add_argument("--repeats", type=int, default=2, help="times to walk the route")
    args = parser.parse_args()
    rom = args.rom.resolve()
    if not rom.with_suffix(".sym").is_file():
        parser.error(f"no symbol file beside {rom}")
    old = json.loads(args.compare.read_text())["cycles"] if args.compare else {}
    with Game(rom) as game:
        reach_town(game)
        game.tick(60)
        timer = StepTimer(game)
        for _ in range(args.repeats):
            for button, frames in ROUTE:
                game.press(button, frames, 24)
        # one frame's worth of CPU cycles, for scale
        game.tick(1)
        start = game.gb._cycles()
        game.tick(1)
        frame = game.gb._cycles() - start
    cycles = {}
    for direction, samples in timer.samples.items():
        assert samples, f"no {direction} steps"
        cycles[direction] = {"median": statistics.median(samples), "min": min(samples),
                             "steps": len(samples)}
    for direction, value in cycles.items():
        line = (f"{direction:>5}: median {value['median']:>7.0f} min {value['min']:>6}"
                f" ({value['median'] / frame:.3f} frames, {value['steps']} steps)")
        if direction in old:
            before = old[direction]["median"]
            line += f"  was {before:.0f} ({(value['median'] - before) / before:+.1%})"
        print(line)
    if args.output:
        args.output.write_text(json.dumps({"rom": str(rom), "frame_cycles": frame,
                                           "cycles": cycles}, indent=2) + "\n")


if __name__ == "__main__":
    main()
