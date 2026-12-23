"""How long the trainer AI thinks per turn, in emulated CPU cycles.

Times AIChooseMove + AI_PlanSwitch (all the AI does before the player's menu opens)
over a fixed set of battles, each from a fresh field with a fixed RNG seed and
interrupts off. Cycles are converted to frames of waiting. The cases include the
worst ones: six healthy enemy mons with four usable moves each, in stall matchups
where the 1-on-1 simulation plays its longest fights.
"""
import argparse
import json
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import statistics
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
from battle_lab import Lab, Mon, base_battle  # noqa: E402
from harness import ROM, Game  # noqa: E402

BULKY = {"HP": 252, "Defense": 128, "SpclDef": 128}
FAST = {"Speed": 252, "SpclAtk": 252}
STRONG = {"Speed": 252, "Attack": 252}


def wall(species, *moves, item="LEFTOVERS", **more):
    return Mon(species, *moves, item=item, evs=BULKY, **more)


STALL = [
    wall("BLISSEY", "TOXIC", "SOFTBOILED", "SEISMIC_TOSS", "PROTECT"),
    wall("SKARMORY", "SPIKES", "TOXIC", "DRILL_PECK", "REST"),
    wall("MILOTIC", "RECOVER", "TOXIC", "SURF", "PROTECT"),
    wall("UMBREON", "TOXIC", "REST", "PURSUIT", "CONFUSE_RAY"),
    wall("SNORLAX", "CURSE", "REST", "BODY_SLAM", "SLEEP_TALK"),
    wall("CLEFABLE", "CALM_MIND", "SOFTBOILED", "MOONBLAST", "SUBSTITUTE"),
]
SETUP = [
    Mon("DRAGONITE", "DRAGON_DANCE", "OUTRAGE", "EARTHQUAKE", "EXTREMESPEED", item="LEFTOVERS", evs=STRONG),
    Mon("SCIZOR", "SWORDS_DANCE", "BULLET_PUNCH", "AGILITY", "BATON_PASS", item="LEFTOVERS", evs=STRONG),
    Mon("ESPEON", "CALM_MIND", "PSYCHIC_M", "SUBSTITUTE", "BATON_PASS", item="LEFTOVERS", evs=FAST),
    Mon("GYARADOS", "DRAGON_DANCE", "WATERFALL", "THUNDER_WAVE", "ROAR", item="LEFTOVERS", evs=STRONG),
    Mon("VOLCARONA", "QUIVER_DANCE", "FLAMETHROWER", "BUG_BUZZ", "WILL_O_WISP", item="LEFTOVERS", evs=FAST),
    Mon("CELEBI", "NASTY_PLOT", "GIGA_DRAIN", "LEECH_SEED", "RECOVER", item="LEFTOVERS", evs=BULKY),
]
OFFENSE = [
    Mon("GARCHOMP", "EARTHQUAKE", "OUTRAGE", "STONE_EDGE", "SWORDS_DANCE", item="CHOICE_SCARF", evs=STRONG),
    Mon("ALAKAZAM", "PSYCHIC_M", "SHADOW_BALL", "ENERGY_BALL", "THUNDERBOLT", item="LIFE_ORB", evs=FAST),
    Mon("STARMIE", "SURF", "ICE_BEAM", "THUNDERBOLT", "RAPID_SPIN", item="LIFE_ORB", evs=FAST),
    Mon("MACHAMP", "CLOSE_COMBAT", "KNOCK_OFF", "BULLET_PUNCH", "STONE_EDGE", item="FOCUS_SASH", evs=STRONG),
    Mon("ZAPDOS", "THUNDERBOLT", "VOLT_SWITCH", "HURRICANE", "ROOST", item="LEFTOVERS", evs=FAST),
    Mon("TYRANITAR", "CRUNCH", "STONE_EDGE", "EARTHQUAKE", "ICE_PUNCH", item="CHOICE_BAND", evs=STRONG),
]


def rotated(team, n):
    return team[n:] + team[:n]


def cases():
    """[(name, player team, enemy team, setup keywords)]"""
    out = []
    for kind, player, enemy in (("stall v stall", STALL, STALL), ("stall v setup", SETUP, STALL),
                                ("setup v stall", STALL, SETUP), ("setup v setup", SETUP, SETUP),
                                ("offense v offense", OFFENSE, OFFENSE), ("stall v offense", OFFENSE, STALL),
                                ("offense v stall", STALL, OFFENSE), ("setup v offense", OFFENSE, SETUP)):
        for n in range(6):
            out.append((f"{kind} {n + 1}", rotated(player, n), rotated(enemy, (n * 5 + 1) % 6), {"seen": 0b111111}))
    # a player that switches a lot, everything seen: the switch predictions run too
    for n in range(6):
        out.append((f"switchy stall {n + 1}", rotated(STALL, n), rotated(STALL, (n + 3) % 6),
                    {"seen": 0b111111, "wAIPlayerSwitchCount": 4, "wPlayerScreens": 0x61, "wEnemyScreens": 0x61}))
    out.append(("one v one", [OFFENSE[0]], [OFFENSE[1]], {}))
    return out


def measure(job):
    rom, state, chunk = job
    todo = cases()[chunk[0]::chunk[1]]
    results = []
    with Game(Path(rom)) as game:
        lab = Lab(game, state)
        lab.setup([STALL[0]], [STALL[1]])
        before = game.gb._cycles()
        game._tick(10)
        frame = (game.gb._cycles() - before) / 10
        for name, player, enemy, more in todo:
            lab.setup(player, enemy, **more)
            choice, cycles = lab.think()
            results.append((name, list(choice), cycles, cycles / frame))
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rom", type=Path, default=ROM)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--compare", type=Path)
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    rom = str(args.rom.resolve())
    state = base_battle(args.rom.resolve())
    with ProcessPoolExecutor(args.jobs) as pool:
        parts = pool.map(measure, [(rom, state, (n, args.jobs)) for n in range(args.jobs)])
        found = {name: (choice, cycles, frames) for part in parts for name, choice, cycles, frames in part}
    old = json.loads(args.compare.read_text())["cases"] if args.compare else {}
    for name, *_ in cases():
        choice, cycles, frames = found[name]
        delta = f" ({frames - old[name]['frames']:+.1f}, was {old[name]['choice']})" if name in old else ""
        print(f"{name:20} {frames:7.1f} frames {cycles:10} cycles  {choice}{delta}")
    frames = [found[name][2] for name, *_ in cases()]
    worst = max(found, key=lambda name: found[name][2])
    print(f"average {statistics.mean(frames):.1f} frames, worst {max(frames):.1f} frames ({worst})")
    if old:
        olds = [case["frames"] for case in old.values()]
        print(f"worst case {max(frames) - max(olds):+.1f} frames, average {statistics.mean(frames) - statistics.mean(olds):+.1f}")
    if args.output:
        report = {"unit": "cycles of AIChooseMove + AI_PlanSwitch, interrupts off; frames = cycles / one frame's",
                  "average_frames": round(statistics.mean(frames), 1), "worst_frames": round(max(frames), 1), "worst_case": worst,
                  "cases": {name: {"choice": c, "cycles": n, "frames": round(f, 1)} for name, (c, n, f) in found.items()}}
        args.output.write_text(json.dumps(report, indent=1) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
