
# Johto Frontier — Migration Progress

## Reference

Repository: C:\cygwin64\home\RaJah239\aaron
Branch: LevelScaling
Commit: 1086a11b566aa9d29adbf6be4c8853f6065652e8

## Target

Repository: Johto Frontier
Migration branch: Pending
Baseline commit: Pending
Last verified commit: 59979fd7e (M0 source snapshot on 000-Johto-Frontier)

## Current Status

Phase: M0
Status: Analysis complete, awaiting user review
Last completed task: Reference comparison and migration checkpoint plan
Build status: Clean WSL release build passed on the M0 snapshot

## Preparatory Work

- [x] Automated PyBoy testing
- [x] Regression testing
- [x] Performance benchmarks
- [x] Offline content tools
- [ ] Local AI agent (postponed)

## Migration Checklist

- [x] M0 — Reference analysis
- [ ] M1 — Baseline verification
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

Formal migration baseline pending M1. M0 release map free space in bytes

- ROM0 74, ROMX 519,346
- WRAM0 27, WRAMX 44, HRAM 0
- SRAM 613 across four banks

## Latest Verification

Isolated git archive of 59979fd7e using WSL and the existing venv.

- Clean make -j4 passed with RGBDS 0.7.0.
- make test passed the PyBoy probe and both smoke tests.
- make test-regression recorded 58 passes and one expected failure on the floor-50 Gauntlet EXP settings path.
- Five benchmark repeats matched 27 / 8 / 8 / 199 frames.
- make test-tools passed all three tests. Base-stat validation passed.
- All three Battle Tower arrivals passed. Manual gameplay was not tested.

## Architectural Decisions

Proposed for review in PORT_ANALYSIS.md

- Shared infrastructure, then species and validation, then moves and validation.
- Stable global words, separate live byte IDs and unchanged byte items.
- Activate each domain only with its roots, save recovery and readers ready.

## Completed Work

M0 documented source commits, memory limits, custom conflicts, atomic
changes and tests. No engine, content or reference changes.

## Unresolved Issues

Prove RAM placement, lossless 47-byte PC encoding, save budgets and peak
live counts. Resolve move GC initialization, full-table behavior, Tower
copy extents and link compatibility before the relevant activation.

## Recent Commits

59979fd7e — 16bit files prep (source examined for M0)

## Next Task

Stop for M0 review. After approval, start M1 by inspecting status and
recent commits, creating the dedicated migration branch and recording
its baseline commit. Reproduce the build, suite, expected failure,
benchmarks and bank map per PORT_ANALYSIS.md. Stop for M1 review.
