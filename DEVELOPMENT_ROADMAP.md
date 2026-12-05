# Development infrastructure roadmap

Work on one requested phase at a time. Run locally under WSL, preserve personal
saves, and do not change gameplay to accommodate tests.

| Phase | Specification | Status |
|---|---|---|
| 1 | PHASE_1_EMULATOR.md | Complete |
| 2 | PHASE_2_TESTS.md | Reliability audit complete; coverage limits documented |
| 3 | PHASE_3_BENCHMARKS.md | Complete; reproducible baselines recorded |
| 4 | PHASE_4_TOOLS.md | Initial offline validator and base-stat editor complete |
| 5 | PHASE_5_LOCAL_AI.md | Not started (optional) |

## Phase 3 handoff

Implemented tools/benchmark.py and make benchmark. Existing helpers build one
town and one real Tower battle snapshot per process. Five restored-state
repetitions per scenario are deterministic. Normal input/call paths run with
interrupts enabled. Routine-return hooks validate stack depth; frame-counter
instrumentation was checked against three single-frame ticks. CPU cycles are
unavailable; host replay seconds are separate from emulated frame spans.

Actual baseline and an independent fresh-process verification are committed in
benchmarks/baseline.json and benchmarks/verification.json. Both used source
checkout a99d6e382, PyBoy 2.9.0, Python 3.12.3, and ROM SHA-256
190ba582a96c2bb933e08d0d6a68b01c4a2a87f05a47ca54817bdb06713ae542.
Each scenario returned the same frame count in all ten measurements:

| Scenario | Frames | Verification delta |
|---|---:|---:|
| Right input to first coordinate change | 27 | 0 |
| BattleTurn.loop to BattleMenu | 8 | 0 |
| AIChooseMove entry to return | 8 | 0 |
| DoPlayerTurn (Protect) entry to return | 199 | 0 |

Verified under WSL:
- `PIP_NO_INDEX=1 make benchmark BENCHMARK_ARGS="--repeats 5 --output benchmarks/baseline.json"`
- `PIP_NO_INDEX=1 make benchmark BENCHMARK_ARGS="--repeats 5 --compare benchmarks/baseline.json --output benchmarks/verification.json"`
- Both ROM compatibility probes passed; no ROM rebuild was needed.
- Raw fixture hashes include PyBoy host RTC timestamps and differ between
  processes; use the recorded scenario/seed/ROM for comparisons, not hash equality.
  The RTC is locked before boot; all measured frame deltas are zero.
- `git diff --check` passed.

TESTING.md documents commands, seeds, boundaries, coarse frame resolution,
whole-replay host timing, and scenario limitations. No performance thresholds
or game optimizations were introduced. Phase 3 is complete; stop here.
Phase 4 initial tools are recorded below.

## Phase 4 initial tools

Added `tools/content_tools.py` with a read-only base-stat/species validator
and a single-stat editor that previews a diff unless `--apply` is explicit.
The validator reuses `tools/consts.py`; both tools validate species IDs and
assembly byte/EV bounds. `TOOLS.md` documents use and fixture checks. The
fixture suite covers valid and invalid data, dry-run behavior, formatting
preservation and rejected ambiguous or out-of-range edits. No gameplay or
content data changed. Later Phase 4 tools remain out of scope until requested.

## Phase 2 audit history

The previous completion report overstated the evidence. The Choice Scarf
expected failure and Master Ball consumption report were invalid; both reports
are withdrawn. Abomasnow's disabled Snow Warning entry is intentional.

Current audit corrects post-initialization Speed overwrites, premature capture
and ability observations, stale Python hook hits after state restore, repeated
helper hooks, incomplete PC/AI party fixtures, cached-Speed writes, implicit
encounter inputs and an inaccurate EXP Share test name. See TESTING.md for
actual coverage and limits of routine probes, synthetic AI fixtures and source
validation. No gameplay code changed in the Phase 2 audit.

Choice Scarf's paired control demonstrates player/enemy Speed 100/120 without
an item and 150/120 with Scarf, with actual turn order reversed. Master Ball
checks wait until capture dialogs and battle exit finish, checking both stack
decrement and last-ball removal. Grounded checks a completed turn and spent PP.

Gauntlet settings are reproduced through accepted-team entry, actual floor-50
map loading, crystal execution, lobby callbacks and resumed PlayerEvents.
Completion retains forced settings (Scaled EXP 128, Share 64); give-up restores
them. A strict expected failure applies only to the final restoration defect.
The 150 battles are skipped. This is exit-path evidence, not a full run.

Verification under WSL (existing ROM; no rebuild or gameplay changes):
- `PIP_NO_INDEX=1 make test`: 2 passed in 21.48s.
- `PIP_NO_INDEX=1 make test-regression`: 58 passed, 1 strict expected failure
  (Gauntlet completion settings only) in 292.41s.
- `PIP_NO_INDEX=1 .venv/bin/python tools/test_tower_arrival.py johtofrontier.gbc`:
  all three arrivals passed, 143 frames each.
- `git diff --check`: clean.

Earlier 55-pass/Scarf-xfail results are superseded by this audit and must not
be cited as proof of the withdrawn bug reports. The corrected Scarf, capture,
Grounded, state restore, party and encounter fixtures passed in the full suite.
Phase 2 audit committed as a99d6e382.
