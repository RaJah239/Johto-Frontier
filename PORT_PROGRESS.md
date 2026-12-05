
# Johto Frontier — Migration Progress

## Reference

Repository: C:\cygwin64\home\RaJah239\aaron
Branch: LevelScaling
Commit: 1086a11b566aa9d29adbf6be4c8853f6065652e8

## Target

Repository: Johto Frontier
Migration branch: codex/16bit-migration
Baseline commit: c543b0a3a8995047968e9d00cb8e1174d725341b
Last verified commit: c543b0a3a (engine and artifacts match tested M0 snapshot)

## Current Status

Phase: M1
Status: Baseline and memory plan complete, awaiting user review
Last completed task: M1 baseline, exact bank ledger and M2 acceptance plan
Build status: Clean WSL release build passed on the M0 snapshot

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

Reused checks from the isolated git archive of 59979fd7e. M1 verified
that only PORT documentation differs at c543b0a3a and that retained
ROM, symbols and map match the working artifacts byte for byte.
No tests were rerun in M1. WSL RGBDS 0.7.0, Python 3.12.3, PyBoy 2.9.0.

- Clean make -j4 passed with RGBDS 0.7.0.
- make test passed the PyBoy probe and both smoke tests.
- make test-regression recorded 58 passes and one expected failure on the floor-50 Gauntlet EXP settings path.
- Five benchmark repeats matched 27 / 8 / 8 / 199 frames.
- make test-tools passed all three tests. Base-stat validation passed.
- All three Battle Tower arrivals passed. Manual gameplay was not tested.

## Architectural Decisions

M1 proposals for review in PORT_ANALYSIS.md

- Shared infrastructure, then species and validation, then moves and validation.
- Stable global words, separate live byte IDs and unchanged byte items.
- Activate each domain only with its roots, save recovery and readers ready.
- Reserve 803 bytes in bank 3 at $D300–$D622 for dormant M2 core state.
- Bank the collector bitmap and restore the source bank around marking.
- No new SRAM is needed for dormant M2. Full-map save copies do not fit.
- Consider versioned ROM storage dictionaries for the current fixed roster.
  This preserves capacity but needs another codec for a larger roster.

## Completed Work

M0 documented source commits, memory limits, custom conflicts, atomic
changes and tests. M1 created the migration branch, verified baseline
equivalence, recorded every bank and quantified the memory plan.
No engine, content, memory layout or reference changes.

## Unresolved Issues

Prove bank-3 placement with computed-write audits and canaries in M2a.
Select and test the persistent codec before M3 activation. Dictionary
storage is limited by token count. Packed $0FFF storage limits index
range. Preserve 47-byte records and all existing storage capacity.
Count peak live roots before activation. Resolve move GC initialization,
full-table behavior, Tower copy extents and link compatibility before the relevant activation.

## Recent Commits

c543b0a3a — M0 documentation and M1 baseline
59979fd7e — source snapshot built and tested in M0

## Next Task

Stop for M1 review. After approval, inspect status and recent commits,
then begin M2a from the recorded M1 plan. Reserve dormant bank-3 core
state with boundary assertions and a canary probe. Audit all Tower
computed accesses and six-mon copy extents. Keep gameplay IDs and saves
unchanged. Meet the M2a build, tests, watchpoints and zero-frame-delta
acceptance criteria in PORT_ANALYSIS.md before committing.
