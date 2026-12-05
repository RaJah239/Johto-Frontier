# Development infrastructure roadmap

Work on one requested phase at a time. All tools must run locally in the existing WSL repository. Do not change gameplay to accommodate tests. Preserve personal saves. Do not begin the 16-bit migration as part of this project.

| Phase | Specification | Status |
|---|---|---|
| 1 | PHASE_1_EMULATOR.md | Complete |
| 2 | PHASE_2_TESTS.md | Complete; requested coverage backlog verified |
| 3 | PHASE_3_BENCHMARKS.md | Not started |
| 4 | PHASE_4_TOOLS.md | Not started |
| 5 | PHASE_5_LOCAL_AI.md | Not started (optional) |

## Handoff
Update this file at each verified milestone with status, commit hash, commands, actual test results, blockers and next concrete action. Keep only a concise current summary; Git holds history. Never claim a test ran if it did not. Stop at the requested phase boundary. If interrupted, the next agent should inspect Git status and resume the first unfinished milestone in the requested phase, without redoing verified work.

Current milestone: Phase 2 coverage backlog verified and closed in `a062b41ea` (Resilience/frostbite), `ddac1d2f7` (statistical encounter rate and Grand Gauntlet route), `86f258648` (Choice Scarf intended-order regression), `fa599ea85` (AI switch target), and `233672a5e` (Choice lock reset), building on the previously recorded battle, item, encounter, save, scaling, data-boundary, Battle Tower, and Grand Gauntlet entry/exit batches. No gameplay source changed; no Phase 3 work started.

Final verification: `PIP_NO_INDEX=1 make test` passed 2 tests in 20.60s. `PIP_NO_INDEX=1 make test-regression` passed 55 tests and reported 1 strict expected failure in 285.53s. Regression coverage includes actual battle effects and turn order, item interactions, AI decisions, save recovery, capture, party/PC/dex, encounter and EXP settings, trainer scaling, Battle Tower arrivals, the 50-room Grand Gauntlet map chain and entry/finish/give-up paths, and all valid species/move table entries and high-ID execution. No gameplay code changed. The documented Choice Scarf speed failure remains an expected failure pending gameplay work; the 150-trainer Gauntlet has not been run as one end-to-end endurance scenario.

Known gameplay findings to hand off separately: Choice Scarf's 50% speed boost is absent from battle turn order; a successful Master Ball throw leaves its stack quantity at 1; Snow Warning's species list is empty, so Abomasnow does not set snow on entry; successful Grand Gauntlet completion restores the bag but leaves Scaled EXP and Exp. Share enabled. The 150-trainer Gauntlet was not run end to end; its entry, finish/give-up paths, all 50 route links, and final exit are individually covered. Phase 2 is complete; Phase 3 remains not started.

Latest focused verification: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k resilience_blocks_frostbite_special_attack_drop` passed 1 test in 24.25s.
Full suite verification: `PIP_NO_INDEX=1 make test` passed 2 tests in 20.60s; `PIP_NO_INDEX=1 make test-regression` passed 55 tests and reported 1 strict expected failure in 285.53s.
Encounter-rate sampling: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k wild_encounter_rate_has_expected_statistical_frequency` passed 1 test in 20.53s.
Grand Gauntlet map-chain verification: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k grand_gauntlet_room_chain` passed 1 test in 1.42s; this is source/map validation, not an end-to-end 150-trainer run.
Choice Scarf order: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k choice_scarf_changes_move_order` reported 1 expected failure in 24.60s, confirming the known speed boost bug.
AI target planning: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k trainer_ai_switches_to_live_party_slot` passed 1 test in 23.92s.
Choice lock clearing on switch: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k switching_clears_choice_item_move_lock` passed 1 test in 25.18s.
`PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k repel_checks_lead` passed 2 tests in 30.59s.
AI speed-down scoring: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k speed_down_score` passed 1 test in 23.94s.
Grand Gauntlet entry, finish cleanup, and give-up paths: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k grand_gauntlet_entry` passed 1 test in 20.00s. Completion option restoration is a separate recorded gameplay finding.
Cleanse Tag rate: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k cleanse_tag_halves` passed 1 test in 20.07s.
AI switch request: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k requests_switch_after` passed 1 test in 23.84s.
AI, held-item, and encounter modifier focused checks: `PIP_NO_INDEX=1 .venv/bin/python -m pytest -q tests/emulator/test_battle.py -k "speed_down_score or requests_switch_after or cleanse_tag_halves or encounter_rate_movement"` passed 4 tests in 28.72s.
