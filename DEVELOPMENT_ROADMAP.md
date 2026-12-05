# Development infrastructure roadmap

Work on one requested phase at a time. Run locally under WSL, preserve personal
saves, and do not change gameplay to accommodate tests.

| Phase | Specification | Status |
|---|---|---|
| 1 | PHASE_1_EMULATOR.md | Complete |
| 2 | PHASE_2_TESTS.md | Reliability audit complete; coverage limits documented |
| 3 | PHASE_3_BENCHMARKS.md | Not started |
| 4 | PHASE_4_TOOLS.md | Not started |
| 5 | PHASE_5_LOCAL_AI.md | Not started (optional) |

## Handoff

The previous completion report overstated the evidence. The Choice Scarf
expected failure and Master Ball consumption report were invalid; both reports
are withdrawn. Abomasnow's disabled Snow Warning entry is intentional.

Current audit corrects post-initialization Speed overwrites, premature capture
and ability observations, stale Python hook hits after state restore, repeated
helper hooks, incomplete PC/AI party fixtures, cached-Speed writes, implicit
encounter inputs and an inaccurate EXP Share test name. See TESTING.md for
actual coverage and limits of routine probes, synthetic AI fixtures and source
validation. No gameplay code changed; Phase 3 remains not started.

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
Commit this audit as one correction batch. Phase 3 remains not started.
