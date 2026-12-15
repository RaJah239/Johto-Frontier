# Johto Frontier — Development Rules

- use `/caveman` at the start of all new sessions
- Follow existing conventions. Use `jmp` instead of `jp`; optimise to `jr` where valid. Replace `farcall` + `ret` with `farjp` where safe.
- Prioritise correctness, speed and ROM/WRAM efficiency. Preserve unrelated behaviour and edits.
- Inspect relevant files only; avoid unnecessary refactoring and dependencies.
- Build and verify changes before committing. Consult TESTING.md when available and relevant.
- Run relevant tests; add regression tests for fixes and tests for new mechanics. Run the full suite after significant engine changes. Never weaken tests to pass. Report failures and untested behaviour.
- Make small verified Git commits with concise messages, no AI attribution or links. Do not push unless requested.
- Keep output concise. Ask only for consequential decisions or blockers.
- Read TESTING.md and TOOLS.md only when relevant.
- Do not read archived development plans unless requested.
- Run relevant tests before committing changes.
