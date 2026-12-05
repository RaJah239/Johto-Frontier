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

Current milestone: battle mechanics, capture, party, and Pokédex registration covered (`3991b33f2`, `784a1760d`, `22dd3334c`, `8ff68f1e3`, `8fcf4670f`, `68b134a40`).

Verified commits: shared opening `3a1cc1f41`, save/reload `d7ee08944`, Route 1 battle `9907f3f01`, frostbite and Sand Stream `4d5de1063`, suite commands and documentation `ade53649b`, weather duration `3991b33f2`, Trick Room duration `784a1760d`, Mystic Dance `22dd3334c`, Protect `8ff68f1e3`, capture registration `8fcf4670f`, Pokédex registration `68b134a40`. `PIP_NO_INDEX=1 make test-regression` passed after weather (probe; 4 tests, 58.32s), Trick Room (probe; 5 tests, 62.73s), Mystic Dance (probe; 6 tests, 67.35s), Protect (probe; 7 tests, 72.31s), capture (probe; 8 tests, 77.68s), and Pokédex registration (probe; 8 tests, 77.35s); focused capture/Pokédex tests passed (1 test each, 25.48s and 25.68s); zero failures. Coverage: quick-save/Continue primary reload from disposable RAM/RTC; real wild encounter and damage; frostbite Special Attack reduction and 1/16 max HP residual versus control; Tyranitar Sand Stream sets sand and preserves it across a turn while its timer decrements; Trick Room sets a five-turn counter; Mystic Dance raises Special Attack and Speed by one stage; Protect blocks a controlled attack once and fails when repeated consecutively; Master Ball capture adds the wild species to the party and Pokédex. Route 1 can start with field rain. Other Phase 2 backlog remains. Observed gameplay issues (not modified): Choice Scarf's speed modifier was absent at the subsequent speed-effect hook even though the battle mon held it; the Master Ball stack quantity remained unchanged after a successful throw. Blockers: none. Next action: continue ability and AI coverage, then save recovery, party/PC and configuration backlog.
