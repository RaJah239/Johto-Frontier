"""The AI's thinking-time budget (docs/engine_audit.md step 6.1): no turn of tools/benchmark_ai.py's cases may take
longer than BUDGET frames, nor the average more than AVERAGE. Raise them only on purpose, with the benchmark's
results in docs/battle_audit.md (Thinking time); the goal is 30 frames."""

import sys
from concurrent.futures import ProcessPoolExecutor

import pytest

from harness import ROM

sys.path.insert(0, str(ROM.resolve().parent / "tools"))
import benchmark_ai  # noqa: E402
from battle_lab import base_battle  # noqa: E402

BUDGET = 96.0  # frames, the worst turn (94.3 on 2026-12-30)
AVERAGE = 42.5  # frames (42.0 on 2026-12-30, after the 4-byte farcall: +1.0)
JOBS = 4


@pytest.fixture(scope="module")
def frames():
    rom = ROM.resolve()
    state = base_battle(rom)
    with ProcessPoolExecutor(JOBS) as pool:
        parts = pool.map(benchmark_ai.measure, [(str(rom), state, (n, JOBS)) for n in range(JOBS)])
        return {name: f for part in parts for name, _choice, _cycles, f in part}


def test_every_case_ran(frames):
    assert sorted(frames) == sorted(name for name, *_ in benchmark_ai.cases())


def test_no_turn_over_budget(frames):
    over = {name: round(f, 1) for name, f in frames.items() if f > BUDGET}
    assert not over, over


def test_average_within_budget(frames):
    average = sum(frames.values()) / len(frames)
    assert average <= AVERAGE, round(average, 1)
