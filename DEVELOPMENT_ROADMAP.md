# Development infrastructure roadmap

Work on one requested phase at a time. All tools must run locally in the existing WSL repository. Do not change gameplay to accommodate tests. Preserve personal saves. Do not begin the 16-bit migration as part of this project.

| Phase | Specification | Status |
|---|---|---|
| 1 | PHASE_1_EMULATOR.md | Complete |
| 2 | PHASE_2_TESTS.md | Initial batch complete; remaining backlog pending |
| 3 | PHASE_3_BENCHMARKS.md | Not started |
| 4 | PHASE_4_TOOLS.md | Not started |
| 5 | PHASE_5_LOCAL_AI.md | Not started (optional) |

## Handoff
Update this file at each verified milestone with status, commit hash, commands, actual test results, blockers and next concrete action. Keep only a concise current summary; Git holds history. Never claim a test ran if it did not. Stop at the requested phase boundary. If interrupted, the next agent should inspect Git status and resume the first unfinished milestone in the requested phase, without redoing verified work.

Current milestone: Phase 2 initial regression batch complete; stopped as requested.

Verified commits: shared opening `3a1cc1f41`, save/reload `d7ee08944`, Route 1 battle `9907f3f01`, frostbite and Sand Stream `4d5de1063`, suite commands and documentation `ade53649b`. `make -j4 johtofrontier.gbc` passed (up to date). Final WSL offline runs: `PIP_NO_INDEX=1 make test` passed (probe; 2 tests), `PIP_NO_INDEX=1 make test-regression` passed (probe; 4 tests); zero failures. Coverage: quick-save/Continue primary reload from disposable RAM/RTC; real wild encounter and damage; frostbite Special Attack reduction and 1/16 max HP residual versus control; Tyranitar Sand Stream sets 255-turn sandstorm. Route 1 can start with field rain. Gaps are listed in TESTING.md; remaining Phase 2 backlog is untested. Blockers: none. Next action: await a request for another small Phase 2 batch.
