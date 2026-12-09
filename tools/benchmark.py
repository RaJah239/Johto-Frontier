"""Reproducible, frame-resolution gameplay benchmarks; no timing thresholds."""
import argparse
import hashlib
import importlib.metadata
import json
from pathlib import Path
import platform
import statistics
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
from harness import Game, ROM, rom_is_dynamic
from opening import reach_town
from battle_setup import queue_warp


class RoutineTimer:
    """Observe real CALL/RET boundaries, checking the returned stack depth."""
    def __init__(self, game, name, end=None):
        self.game, self.name = game, name
        self.result = None
        self.return_hook = None
        self.end = end
        self.start = None
        game.gb.hook_register(*game.symbol(name), self.enter, None)
        if end:
            game.gb.hook_register(*game.symbol(end), self.leave, None)

    def enter(self, _):
        if self.return_hook is not None or self.result is not None:
            return
        gb = self.game.gb
        if self.end:
            if self.start is None:
                self.start = gb.frame_count
            return
        sp = gb.register_file.SP
        address = gb.memory[sp] | gb.memory[sp + 1] << 8
        # FarCall wrappers return into fixed ROM; ordinary calls use this bank.
        bank = 0 if address < 0x4000 else gb.memory[self.game.symbol("hROMBank")[1]]
        assert 0 < address < 0x8000, (self.name, address)
        self.start = gb.frame_count
        self.expected_sp = sp + 2
        self.return_hook = bank, address
        gb.hook_register(bank, address, self.leave, None)

    def leave(self, _):
        gb = self.game.gb
        if self.start is not None and self.result is None and (self.end or gb.register_file.SP == self.expected_sp):
            self.result = gb.frame_count - self.start

    def reset(self):
        if self.return_hook:
            self.game.gb.hook_deregister(*self.return_hook)
        self.return_hook = None
        self.result = None
        self.start = None

    def close(self):
        self.reset()
        self.game.gb.hook_deregister(*self.game.symbol(self.name))
        if self.end:
            self.game.gb.hook_deregister(*self.game.symbol(self.end))


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repeats", type=int, default=5)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--compare", type=Path)
    args = parser.parse_args()
    if args.repeats < 2:
        parser.error("--repeats must be at least 2")
    results = {}
    with Game() as game:
        game.gb.rtc_lock_experimental(True)
        reach_town(game)
        town = game.save_state()
        # A real Tower opponent initializes trainer class, team and AI normally.
        game.write("wBTChoiceOfLvlGroup", b"\x01")
        game.write("wPartyMon1Moves", b"\x97\x00\x00\x00")  # Protect
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        game.write("wPartyMon1Speed", (1000).to_bytes(2, "big"))
        bank, address = game.symbol("BattleTowerHallway_MapEvents")
        group, number = game.gb.memory[bank, address + 9:address + 11]
        game.hook("BattleMenu")
        queue_warp(game, group, number, 3, 7)
        game.until(lambda: "BattleMenu" in game.hits, limit=12000, button="a")
        assert game.read("wBattleMode") == b"\x02"
        assert game.read("wOTPartyCount")[0] > 0
        game.gb.hook_deregister(*game.symbol("BattleMenu"))
        game.gb.memory[game.symbol("hRandomAdd")[1]] = 23
        game.gb.memory[game.symbol("hRandomSub")[1]] = 83
        # Boot RNG phase gives each build different IDs, DVs and opponent stats; load the
        # same complete battle data so builds are compared under equivalent conditions.
        for label, data in json.loads((ROOT / "tests/emulator/fixtures/bench_battle.json").read_text()).items():
            game.write(label, bytes.fromhex(data))
        if rom_is_dynamic(ROM):
            # The fixture holds static IDs; the dynamic build keeps handles.
            from harness import live_species
            for label in ("wBattleMonSpecies", "wEnemyMonSpecies"):
                game.write(label, bytes((live_species(game, game.read(label)[0]),)))
            for label in ("wPartyCount", "wOTPartyCount"):
                base = game.symbol(label)[1]
                for offset in [1 + i for i in range(6)] + [8 + 48 * i for i in range(6)]:
                    cell = game.gb.memory[1, base + offset]
                    if cell not in (0, 0xff):
                        game.gb.memory[1, base + offset] = live_species(game, cell)
        if rom_is_dynamic(ROM):
            from harness import HAS_MOVES
            if HAS_MOVES:  # bind the fixture's static move IDs to live handles
                for label in ("wBattleMonMoves", "wEnemyMonMoves"):
                    game.write_raw(label, bytes(game._move_handle(m) for m in game.read_raw(label, 4)))
                for label in ("wPartyCount", "wOTPartyCount"):
                    base = game.symbol(label)[1]
                    for i in range(6):
                        at = base + 8 + 48 * i + 2
                        game.gb.memory[1, at:at + 4] = [game._move_handle(m) for m in game.gb.memory[1, at:at + 4]]
        battle = game.save_state()

        # The startup endpoint must be a hook rather than Game.hook's observer.
        def measure(name, state, routine=None, end=None):
            timer = RoutineTimer(game, routine, end) if routine else None
            samples, walls = [], []
            try:
                for _ in range(args.repeats):
                    if timer:
                        timer.reset()
                    game.load_state(state)
                    before = game.read("wXCoord", 1) + game.read("wYCoord", 1)
                    initial_frame = game.gb.frame_count
                    started = time.perf_counter()
                    if timer:
                        game.press("a", 2, 30)
                        game.press("a", 2, 30)
                    else:
                        game.gb.button_press("right")
                    try:
                        for _ in range(250 if timer else 6000):
                            done = (timer.result is not None if timer else
                                    game.read("wXCoord") + game.read("wYCoord") != before)
                            if done:
                                break
                            if timer:
                                game.press("a", 2, 22)
                            else:
                                game.tick(1)
                        else:
                            raise AssertionError(f"{name}: boundary not reached; start={timer.start if timer else None}, mode={game.read('wBattleMode').hex()}, moves={game.read('wBattleMonMoves', 4).hex()}, hp={game.read('wBattleMonHP', 2).hex()}")
                    finally:
                        if not timer:
                            game.gb.button_release("right")
                    samples.append(timer.result if timer else game.gb.frame_count - initial_frame)
                    walls.append(time.perf_counter() - started)
                assert len(set(samples)) == 1, (name, samples)
                results[name] = {"frames": samples, "median_frames": statistics.median(samples),
                                 "host_seconds": walls, "fixture_sha256": digest(state),
                                 "boundary": (routine + " entry to " + (end + " entry" if end else "stack-validated return")) if routine
                                 else "right input to first coordinate change (not animation completion)"}
            finally:
                if timer:
                    timer.close()

        measure("overworld_step_start", town)
        measure("battle_turn_startup", battle, "BattleTurn.loop", "BattleMenu")
        measure("trainer_ai_decision", battle, "AIChooseMove")
        measure("protect_execution", battle, "DoPlayerTurn")

    report = {"schema": 1, "rom_commit": subprocess.check_output(
        ["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
        "rom_sha256": digest(ROM.read_bytes()), "symbols_sha256": digest(ROM.with_suffix(".sym").read_bytes()),
        "pyboy": importlib.metadata.version("pyboy"), "python": platform.python_version(),
        "host": platform.platform(), "repeats": args.repeats,
        "battle_rng_seed": {"hRandomAdd": 23, "hRandomSub": 83},
        "rtc": "locked before boot via rtc_lock_experimental(True)",
        "scenario": "Tower level-group 1, first battle, starter lead with Protect and fixture Speed 1000",
        "units": "emulated frames (quantized to frame boundaries); host seconds separate",
        "cpu_cycles": "unavailable: no validated public cycle counter used",
        "results": results}
    previous = json.loads(args.compare.read_text()) if args.compare else None
    if previous:
        for key in ("schema", "pyboy", "scenario", "battle_rng_seed", "rtc"):
            if previous[key] != report[key]:
                raise ValueError(f"incompatible comparison: {key}")
        for name in results:
            if previous["results"][name]["boundary"] != results[name]["boundary"]:
                raise ValueError(f"incompatible boundary: {name}")
    for name, result in results.items():
        delta = ""
        if previous:
            delta = f" delta={result['median_frames'] - previous['results'][name]['median_frames']:+g} frames"
        print(f"{name}: {result['frames']} frames; host median={statistics.median(result['host_seconds']):.4f}s{delta}")
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
