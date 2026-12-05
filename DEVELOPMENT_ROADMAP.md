# Development infrastructure roadmap

Work on one requested phase at a time. All tools must run locally in the existing WSL repository. Do not change gameplay to accommodate tests. Preserve personal saves. Do not begin the 16-bit migration as part of this project.

| Phase | Specification | Status |
|---|---|---|
| 1 | PHASE_1_EMULATOR.md | Complete |
| 2 | PHASE_2_TESTS.md | In progress; remaining backlog pending |
| 3 | PHASE_3_BENCHMARKS.md | Not started |
| 4 | PHASE_4_TOOLS.md | Not started |
| 5 | PHASE_5_LOCAL_AI.md | Not started (optional) |

## Handoff
Update this file at each verified milestone with status, commit hash, commands, actual test results, blockers and next concrete action. Keep only a concise current summary; Git holds history. Never claim a test ran if it did not. Stop at the requested phase boundary. If interrupted, the next agent should inspect Git status and resume the first unfinished milestone in the requested phase, without redoing verified work.

Current milestone: Sand Stream, Trick Room, Mystic Dance, and Protect regressions complete (`3991b33f2`, `784a1760d`, `22dd3334c`, `8ff68f1e3`).

Verified commits: shared opening `3a1cc1f41`, save/reload `d7ee08944`, Route 1 battle `9907f3f01`, frostbite and Sand Stream `4d5de1063`, suite commands and documentation `ade53649b`, weather duration `3991b33f2`, Trick Room duration `784a1760d`, Mystic Dance `22dd3334c`, Protect `8ff68f1e3`. `PIP_NO_INDEX=1 make test-regression` passed after weather (probe; 4 tests, 58.32s), Trick Room (probe; 5 tests, 62.73s), Mystic Dance (probe; 6 tests, 67.35s), and Protect (probe; 7 tests, 72.31s); focused tests passed for Sand Stream (1 test, 25.09s), Trick Room (1 test, 24.78s), Mystic Dance (1 test, 24.74s), and Protect (1 test, 25.21s); zero failures. Coverage: quick-save/Continue primary reload from disposable RAM/RTC; real wild encounter and damage; frostbite Special Attack reduction and 1/16 max HP residual versus control; Tyranitar Sand Stream sets sand and preserves it across a turn while its timer decrements; Trick Room sets a five-turn counter; Mystic Dance raises Special Attack and Speed by one stage; Protect blocks a controlled attack once and fails when repeated consecutively. Route 1 can start with field rain. Other Phase 2 backlog remains. Blockers: none. Next action: continue custom battle mechanics and abilities, then items, core systems and AI backlog.
