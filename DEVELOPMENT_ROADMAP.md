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

Current milestone: Phase 2 regression coverage includes Spikes placement (`120236809`); no Phase 3 work started.

Verified recent batches: Sand Stream duration `3991b33f2`, Trick Room `784a1760d`, Mystic Dance `22dd3334c`, Protect `8ff68f1e3`, capture/party `8fcf4670f`, Pokédex `68b134a40`, No Guard `d16b4c45a`, AI final attack `39dc7f15a`, Spikes `120236809`. `PIP_NO_INDEX=1 make test-regression` passed after the latest batch: probe passed, 11 tests passed in 91.40s. Focused Spikes test passed (1 test, 24.31s). Coverage now includes save/reload, genuine encounter and damage, frostbite, Sand Stream, No Guard, Spikes placement, Trick Room, Mystic Dance, Protect, capture/party/Pokédex registration, and AI's KO-aware attack choice. No gameplay code changed.

Blockers: item behavior is inconsistent with intended behavior and cannot be made green by changing test expectations: Choice Scarf did not apply its 50% speed increase at the following speed-effect hook; the Master Ball stack stayed at quantity 1 after a successful throw. Both are recorded as gameplay findings and need separate triage. Remaining Phase 2 backlog includes other hazards and ability/item cases, AI speed/switch/recovery/choice/setup, corrupt-save recovery, PC storage, trainer scaling, EXP/encounter options, Shiny Escape, facilities/Grand Gauntlet, and species/move boundary validation. Next action: continue independent AI and core-system coverage, then return to item findings; do not start Phase 3.
