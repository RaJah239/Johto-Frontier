"""How long the player waits after pressing A in the battle menu, in real frames.

The trainer AI thinks behind the open menu. This plays benchmark_ai.py's battles from
BattleTurn, interrupts on, and presses A some frames after the menu shows.
"""
import argparse
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import statistics
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "tests/emulator")]
from battle_lab import Lab, base_battle  # noqa: E402
from benchmark_ai import cases  # noqa: E402
from harness import Game  # noqa: E402
from test_battle_menu_thinking import HOOKS, Turn  # noqa: E402

DELAYS = (0, 30, 60, 120)


def measure(job):
    state, first, step = job
    results = []
    with Game() as game:
        lab = Lab(game, state)
        for name in HOOKS:
            game.hook(name)
        for name, player, enemy, more in cases()[first::step]:
            for delay in DELAYS:
                turn = Turn(lab, player, enemy, **more).open()
                opened = turn.frames
                turn.tick(delay)
                pressed = turn.frames
                game.gb.button_press("a")
                turn.choice()
                results.append((name, delay, opened, turn.frames - pressed))
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    state = base_battle()
    with ProcessPoolExecutor(args.jobs) as pool:
        found = sum(pool.map(measure, [(state, n, args.jobs) for n in range(args.jobs)]), [])
    print(f"menu opens after {max(row[2] for row in found)} frames at most")
    for delay in DELAYS:
        waits = {name: wait for name, d, _, wait in found if d == delay}
        worst = max(waits, key=waits.get)
        print(f"A after {delay:3} frames: average wait {statistics.mean(waits.values()):5.1f}, "
              f"worst {waits[worst]:3} ({worst}), over 30 frames {sum(wait > 30 for wait in waits.values())} of {len(waits)}")


if __name__ == "__main__":
    main()
