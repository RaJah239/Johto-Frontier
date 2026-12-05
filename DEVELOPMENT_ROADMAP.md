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

Current milestone: Phase 2 adds Grand Gauntlet entry/give-up (`512e66146`), Stealth Rock switch damage (`37c80a521`), AI recovery scoring (`6a9466514`), Intimidate entry (`8c0438f6e`), Toxic Spikes/Sticky Web switch effects (`4848ff787`), Spikes switch-in damage (`5e8d0aee2`), all-ID species/move table lookups (`71535271b`), AI KO-over-setup coverage (`ed7da4df0`), trainer party scaling (`ab7474f10`), three seeded Battle Tower arrivals (verified on `e45eabdf2`), encounter suppression (`5fbb50f3c`), highest valid species/move boundary execution (`42b1319eb`), shiny escape prevention (`4b68135bb`), full-party capture to PC (`f6fe2dc3f`), corrupt-primary save recovery (`04dc52730`), Choice Scarf move lock (`47cba10b9`), Life Orb recoil (`eb52b7064`), Leftovers recovery (`bdf3b57d7`), Focus Sash survival (`3e3c21bd2`), and all four hazard placement flags (`5565f4f1e`, `ab5fb45f7`) to Spikes and EXP distribution; no Phase 3 work started.

Verified recent batches: full-party capture to PC `f6fe2dc3f`, corrupt-primary save recovery `04dc52730`, No Guard `d16b4c45a`, AI final attack `39dc7f15a`, Spikes `120236809`, Zero/Scaled EXP `22901685c`, EXP Share `c82ab1f77`, Stealth Rock placement `5565f4f1e`, Toxic Spikes/Sticky Web placement `ab5fb45f7`, Leftovers recovery `bdf3b57d7`, Life Orb recoil `eb52b7064`, Choice item locks and damage boosts, snow move weather duration, Focus Sash `3e3c21bd2`. Full verification: `PIP_NO_INDEX=1 make test` passed 2 tests in 21.18s; `PIP_NO_INDEX=1 make test-regression` passed 35 tests in 209.50s. Focused tests passed: Stealth Rock (1, 24.41s), Toxic Spikes/Sticky Web (2, 28.81s), Leftovers (1, 24.30s), Life Orb (1, 25.46s), Choice Scarf lock (1, 29.90s), corrupt-primary recovery (1, 24.55s), full-party PC capture (1, 29.71s), Focus Sash (1, 23.81s), Choice Band/Specs/Scarf lock (3, 34.26s), Choice Band/Specs damage boosts (2, 37.10s), Snow duration (1, 28.87s). Coverage now includes valid save/reload and backup recovery after checksum corruption, genuine encounter and damage, frostbite, Sand Stream and Snow move duration, No Guard, Focus Sash, PC capture, Leftovers recovery, Life Orb recoil, all three Choice-item locks, Choice Band/Specs boosts to matching damage, placement flags for all four entry hazards, Zero/Scaled EXP and EXP Share, Trick Room, Mystic Dance, Protect, party/Pokédex registration, and AI's KO-aware attack choice. No gameplay code changed.

Known gameplay findings: Choice Scarf did not apply its 50% speed increase at the following speed-effect hook; the Master Ball stack stayed at quantity 1 after a successful throw; Snow Warning's species list is empty, so Abomasnow does not set snow on entry. These were recorded without gameplay changes. Remaining Phase 2 backlog includes other ability/item cases, AI speed/switch, encounter rate/options, and full Grand Gauntlet progression; no Phase 3 work started. Next action: continue core-system coverage; do not start Phase 3.
