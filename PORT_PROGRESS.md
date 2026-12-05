
# Johto Frontier — Migration Progress

## Reference

Repository: C:\cygwin64\home\RaJah239\aaron
Branch: LevelScaling
Commit: 1086a11b566aa9d29adbf6be4c8853f6065652e8

## Target

Repository: Johto Frontier
Migration branch: codex/16bit-migration
Baseline commit: c543b0a3a8995047968e9d00cb8e1174d725341b
Last verified commit: 4e844839f (parent of the verified M2a changes recorded here)

## Current Status

Phase: M2a
Status: M2a complete, awaiting user review
Last completed task: Dormant bank-3 layout, computed-access audit and canary validation
Build status: Clean WSL RGBDS 0.7.0 M2a build passed, ROM identical to baseline

## Preparatory Work

- [x] Automated PyBoy testing
- [x] Regression testing
- [x] Performance benchmarks
- [x] Offline content tools
- [ ] Local AI agent (postponed)

## Migration Checklist

- [x] M0 — Reference analysis
- [x] M1 — Baseline verification
- [ ] M2 — Index infrastructure
- [ ] M3 — Pokémon conversion
- [ ] M4 — Pokémon validation
- [ ] M5 — Move conversion
- [ ] M6 — Move validation
- [ ] M7 — Integration audit
- [ ] M8 — Performance and memory
- [ ] M9 — Final acceptance

## Reported Baseline

Regression tests: 58 passing, 1 expected failure
Expected failure: Gauntlet EXP settings

Movement startup: 27 frames
Battle turn startup: 8 frames
AI decision: 8 frames
Protect execution: 199 frames

M1 verified the source/artifact equivalence and reused M0 checks.
Exact used/free figures by bank and SHA-256 hashes are in the M1 section
of PORT_ANALYSIS.md. Baseline free space in bytes

- ROM0 74, ROMX 519,346
- WRAM0 27, WRAMX 44, HRAM 0
- SRAM 613 across four banks

## Latest Verification

M2a verified the working build and an isolated clean archive build.
The release ROM SHA-256 remains
190ba582a96c2bb933e08d0d6a68b01c4a2a87f05a47ca54817bdb06713ae542.

- make test passed both smoke tests and the PyBoy probe.
- make test-regression passed 58 tests with the existing Gauntlet EXP xfail.
- make test-migration passed 15 new targeted tests.
- make test-tools passed 3 tests. Base-stat validation passed.
- All 3 normal Tower arrivals and their canary-observed repetitions passed.
- Five benchmark repeats remained 27 / 8 / 8 / 199 frames, zero deltas.
- All 55,184 retained baseline symbols keep their addresses.
- Every bank's used/free allocation remains equal to the M1 ledger.
- 803 bytes of previously allocated legacy bank-3 reservation are now named.
- No manual hardware/emulator play session was performed. Coverage includes
  automated normal script/menu routes and separately labelled routine probes.

## Architectural Decisions

M2a decisions and follow-up gates in PORT_ANALYSIS.md

- Shared infrastructure, then species and validation, then moves and validation.
- Stable global words, separate live byte IDs and unchanged byte items.
- Activate each domain only with its roots, save recovery and readers ready.
- Reserved 803 bytes in bank 3 at $D300–$D622 for dormant M2 core state.
- Bank the collector bitmap and restore the source bank around marking.
- No new SRAM is needed for dormant M2. Full-map save copies do not fit.
- The final migration must support more than 255 species and moves.
  Byte-sized persistent dictionaries are rejected as the final solution.
  Investigate packed 12-bit storage in the later storage-design checkpoint.

## Completed Work

M0 documented source commits, memory limits, custom conflicts, atomic
changes and tests. M1 created the migration branch, verified baseline
equivalence, recorded every bank and quantified the memory plan.
M2a names the dormant memory layout and adds assertions and emulator
tests. ROM bytes, gameplay IDs, saves, all live addresses and PC capacity
are unchanged. M2b has not begun.

## Unresolved Issues

Re-audit the bank-3 ranges when adding new users. Count peak live roots
before conversion. Implement and test collection initialization, bounded
full-table behavior and bank restoration in M2b. Select a lossless packed
codec supporting a roster above 255 before persistence activation.
Preserve 47-byte records and all existing storage capacity. Resolve link
compatibility before its activation. The canaries sample every frame,
with pre-write range checks for bulk copies/fills, not every CPU store.

## Recent Commits

4e844839f — M1 baseline and memory plan
c543b0a3a — M0 documentation and M1 baseline
59979fd7e — source snapshot built and tested in M0

## Next Task

Stop for M2a review. After approval, inspect status and recent commits,
then begin M2b with the reserved layouts. Implement dormant converters,
explicit initialization, bank-safe bitmap marking, independent GC reset,
locks and bounded exhaustion. Run M2b known-answer, high-index, root,
reuse and bank/register tests in PORT_ANALYSIS.md. Keep dynamic gameplay
activation disabled and leave the persistent codec for later design.
