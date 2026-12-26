"""What the trainer AI decides, in full, over many fixed cases: for a speed-up that must change nothing.

Each case records the AI's choice, its random state, its move scores and how its last simulated fight ended
(test_ai_shortcuts.think), over the 55 benchmark cases (tools/benchmark_ai.py) and 6 x 60 random turns
(test_ai_shortcuts.turns, seeds 20-25). Write them with --output, then check a new build with --compare:
every difference is printed. usage: python tools/ai_fingerprint.py [--output F | --compare F] [--jobs N]"""
import argparse
import json
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
sys.path.insert(0, str(ROOT / "tools"))
import benchmark_ai  # noqa: E402
import test_ai_shortcuts as S  # noqa: E402
from battle_lab import Lab, base_battle  # noqa: E402
from harness import ROM, Game  # noqa: E402

SEEDS = range(20, 26)


def random_turns(seed):
    real = S.random.Random
    S.random.Random = lambda _seed: real(seed)
    try:
        return list(S.turns())
    finally:
        S.random.Random = real


def cases():
    out = [(name, player, enemy, fields) for name, player, enemy, fields in benchmark_ai.cases()]
    for seed in SEEDS:
        out += [(f"random {seed} {n}", *turn) for n, turn in enumerate(random_turns(seed))]
    return out


def run(job):
    todo, state = job
    out = {}
    with Game(ROM) as game:
        lab = Lab(game, state)
        for name, player, enemy, fields in todo:
            lab.setup(player, enemy, **fields)
            choice, rolls, blocks = S.think(lab)
            out[name] = [list(choice), rolls.hex(), {k: v.hex() for k, v in blocks.items()}]
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--compare", type=Path)
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    todo = cases()
    state = base_battle(ROM.resolve())
    with ProcessPoolExecutor(args.jobs) as pool:
        parts = pool.map(run, [(todo[k::args.jobs], state) for k in range(args.jobs)])
    found = {}
    for part in parts:
        found.update(part)
    if args.output:
        args.output.write_text(json.dumps(found, indent=0, sort_keys=True))
    if args.compare:
        before = json.loads(args.compare.read_text())
        diffs = [name for name in before if before[name] != found.get(name)]
        for name in diffs:
            print(f"DIFF {name}: was {before[name]}, now {found.get(name)}")
        print(f"{len(found)} cases, {len(diffs)} differ")
    else:
        print(f"{len(found)} cases")


if __name__ == "__main__":
    main()
