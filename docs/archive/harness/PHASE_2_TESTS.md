# Phase 2 — Regression tests

Prerequisite: Phase 1 accepted. Read TESTING.md. Inspect actual mechanics and agree expected behaviour from source and documented design; flag ambiguities rather than encoding guesses. Use small batches, starting with a representative battle test and reusable battle setup helpers. Prefer genuine gameplay execution; use memory setup only for fixtures, not to manufacture passing results. Test normal and edge cases, deterministic RNG where feasible, and statistical mechanics with justified bounds. Recreate fixtures from current builds; avoid relying on stale save states or fixed addresses.

Priority backlog (verify features exist):
- Save/reload, encounters, capture, party/PC, Pokédex.
- Dual abilities, frostbite, weather, hazards, Mystic Dance, Protect, Choice items, Trick Room.
- AI KO checks, speed, switching, recovery, choice lock and setup decisions.
- Trainer scaling, EXP options, encounter options, Shiny Escape, facilities and Grand Gauntlet.
- Species/move reference validation and boundary tests useful for future 16-bit migration.

First batch: save/reload, one real battle, frostbite and one weather or hazard ability. Then stop and report coverage; expand only on request. Separate fast smoke tests from longer suites. Document actual coverage, commands and known gaps. Commit each verified batch. Do not claim comprehensive coverage or 2000 Elo from regression tests.
