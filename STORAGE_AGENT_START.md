# Fresh coding session — initial prompt

You are continuing Johto Frontier after the accepted 16-bit migration, on a new storage project. Read AGENTS.md, CLAUDE.md if present, TESTING.md, PORT_16BIT.md, PORT_PROGRESS.md, PORT_ANALYSIS.md and any additional applicable migration instructions, STORAGE_PROJECT.md, STORAGE_PROGRESS.md and STORAGE_ANALYSIS.md. The new target is exactly 18 PC boxes of 20 Pokémon each (360 visible slots), with saving as close as safely possible to pre-migration speed.

Verify the baseline tag 16bit-migration-complete and closure commit 3cf16473f. Verify the accepted ROM hash in STORAGE_PROJECT.md. Preserve the existing branch and tag; create a separate local research branch from the verified closure checkpoint after confirming a clean tree. Retain dynamic build flags and all comparison configurations.

Execute **S0 only**. This is feasibility and profiling, not implementation. Inspect the actual repo; provide exact per-bank SRAM maps, record layout, all capacity/index/UI assumptions, worst-case byte budgets for 360 visible slots and safe slack, and reproducible current versus original latency breakdowns. Use the existing test/profiling harness where possible. Do not change game assembly or data, save schema, build flags, storage guarantees or personal saves. Temporary analysis tools and isolated reference builds are allowed; commit only validated research tooling and project documentation.

Update STORAGE_PROGRESS.md and STORAGE_ANALYSIS.md. Report concrete evidence, blockers, candidate directions for S1, commands, hashes and clean working tree. Stop for supervisor review before S1. Do not implement a design simply because capacity or speed targets appear possible.
