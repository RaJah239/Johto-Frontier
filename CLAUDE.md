# Johto Frontier — Claude instructions

- For Pokédex migration, follow `POKEDEX_MIGRATION.md` and maintain `POKEDEX_MIGRATION_PROGRESS.md` for handoff to Codex.
- The supplied Pokémon list determines the **exact** roster and ordering (max 253). Keep custom game logic intact.
- Inspect before editing; make minimal, safe changes. Avoid unrelated rewrites.
- Use `jmp`, not `jp`; choose `jr` where valid. Optimize safe `farcall` + `ret` tail calls to `farjp`.
- Build and run available checks after each logical change. Distinguish compile success from emulator/runtime testing.
- Commit each validated species when feasible; if shared table changes must be atomic, make and document one validated batch commit. Do not commit broken work.
- Be concise. No AI attribution, links, or excessive explanation in code or commits.
- Log progress, test evidence, commit hashes, and blockers; never fabricate success or missing assets.
