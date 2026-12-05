# Development infrastructure roadmap

Work on one requested phase at a time. All tools must run locally in the existing WSL repository. Do not change gameplay to accommodate tests. Preserve personal saves. Do not begin the 16-bit migration as part of this project.

| Phase | Specification | Status |
|---|---|---|
| 1 | PHASE_1_EMULATOR.md | Complete |
| 2 | PHASE_2_TESTS.md | Not started |
| 3 | PHASE_3_BENCHMARKS.md | Not started |
| 4 | PHASE_4_TOOLS.md | Not started |
| 5 | PHASE_5_LOCAL_AI.md | Not started (optional) |

## Handoff
Update this file at each verified milestone with status, commit hash, commands, actual test results, blockers and next concrete action. Keep only a concise current summary; Git holds history. Never claim a test ran if it did not. Stop at the requested phase boundary. If interrupted, the next agent should inspect Git status and resume the first unfinished milestone in the requested phase, without redoing verified work.

Current milestone: Phase 1 complete; stopped at phase boundary.

Verified commits: probe `40ce1a263`, helpers `01cbb9a08`, opening gameplay `233e1f12a`, documentation and `make test` `df5375d72`. WSL Python 3.12.3, RGBDS 0.7.0. Baseline `make -j4 johtofrontier.gbc` passed, yielding a 2 MiB MBC3 ROM. `PIP_NO_INDEX=1 make test` passed twice: PyBoy compatibility probe passed; pytest reported 2 passed on each run, covering banked ROM/WRAM, state restore, screenshot, title, new game, all three starters and outdoor movement. The harness uses disposable in-memory ROM/save state and leaves personal saves untouched. WSL lacks `ensurepip`; the ignored virtual environment was created using pinned `virtualenv`. Blockers: none. Next action: await an explicit Phase 2 request; no Phase 2 work started.
