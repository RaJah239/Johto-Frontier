"""How long the player waits after pressing A in the battle menu, in real frames.

The trainer AI thinks behind the open menu. This plays benchmark_ai.py's battles from
BattleTurn, interrupts on, and presses A some frames after the menu shows. Then it
plays them again with Fight pressed at once and a move picked some frames after the
move list shows. --rom times another build (its .sym file next to it).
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
from harness import ROM, Game  # noqa: E402
from test_battle_menu_thinking import HOOKS, Turn  # noqa: E402

DELAYS = (0, 30, 60, 120)
PICKS = (0, 15, 30, 60, 120)


def measure(job):
    rom, state, first, step = job
    results, picks = [], []
    with Game(Path(rom)) as game:
        lab = Lab(game, state)
        for name in HOOKS:
            try:
                game.hook(name)
            except ValueError:
                pass  # (an older build)
        for name, player, enemy, more in cases()[first::step]:
            for delay in PICKS:
                turn = Turn(lab, player, enemy, **more).open()
                opened = turn.frames
                turn.tap("a")
                while not turn.list_cursor():
                    turn.tick()
                shown = turn.frames
                turn.tick(delay)
                pressed = turn.frames
                game.gb.button_press("a")
                turn.until("MoveSelectionScreen.use_move")
                picks.append((name, delay, shown - opened, turn.frames - pressed, turn.frames - opened))
            for delay in DELAYS:
                turn = Turn(lab, player, enemy, **more).open()
                opened = turn.frames
                turn.tick(delay)
                pressed = turn.frames
                game.gb.button_press("a")
                turn.choice()
                results.append((name, delay, opened, turn.frames - pressed))
    return results, picks


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--rom", type=Path, default=ROM)
    args = parser.parse_args()
    rom = args.rom.resolve()
    state = base_battle(rom)
    with ProcessPoolExecutor(args.jobs) as pool:
        parts = list(pool.map(measure, [(str(rom), state, n, args.jobs) for n in range(args.jobs)]))
    found = sum((part[0] for part in parts), [])
    picks = sum((part[1] for part in parts), [])
    print(f"menu opens after {max(row[2] for row in found)} frames at most")
    for delay in DELAYS:
        waits = {name: wait for name, d, _, wait in found if d == delay}
        worst = max(waits, key=waits.get)
        print(f"A after {delay:3} frames: average wait {statistics.mean(waits.values()):5.1f}, "
              f"worst {waits[worst]:3} ({worst}), over 30 frames {sum(wait > 30 for wait in waits.values())} of {len(waits)}")
    lists = [row[2] for row in picks if row[1] == PICKS[0]]
    print(f"Fight at once: the move list shows after {statistics.mean(lists):.1f} frames on average, {max(lists)} at most")
    for delay in PICKS:
        rows = [row for row in picks if row[1] == delay]
        print(f"move {delay:3} frames after that: average wait {statistics.mean(row[3] for row in rows):5.1f}, worst {max(row[3] for row in rows):3}; "
              f"from the menu to the choice {statistics.mean(row[4] for row in rows):5.1f}, worst {max(row[4] for row in rows)}")


if __name__ == "__main__":
    main()
