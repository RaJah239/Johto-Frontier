# Johto Frontier — Development Rules

- use `/caveman` at the start of all new sessions
- Follow existing conventions. Use `jmp` instead of `jp`; optimise to `jr` where valid. Replace `farcall` + `ret` with `farjp` where safe.
- Prioritise correctness, speed and ROM/WRAM efficiency. Preserve unrelated behaviour and edits.
- Inspect relevant files only; avoid unnecessary refactoring and dependencies.
- Build and verify changes before committing. Consult TESTING.md when available and relevant.
- Add regression tests for fixes and tests for new mechanics. Before committing, run only the new/changed tests and the test files covering the touched code. Never weaken tests to pass. Report failures and untested behaviour.
- After battle engine changes (damage calc, turn order, move execution, switching, held items, abilities), run `make test-battle` (~21 min), not the full suite.
- Test run times here are measured: whenever a run's time differs noticeably from the one noted (or none is noted), update it in this file and TESTING.md.
- Run the full suite (~42 min) only for other broad changes: RAM/save layout shifts that move addresses, home bank or toolchain changes, or refactors touching many files. Ask first if unsure; otherwise skip it and say it was not run.
- Make small verified Git commits with concise messages, no AI attribution or links. Do not push unless requested.
- Keep output concise. Ask only for consequential decisions or blockers.
- Read TESTING.md and TOOLS.md only when relevant.
- Do not read archived development plans unless requested.
