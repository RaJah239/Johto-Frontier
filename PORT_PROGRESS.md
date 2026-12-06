
# Johto Frontier — Migration Progress

## Reference

Repository: C:\cygwin64\home\RaJah239\aaron
Branch: LevelScaling
Commit: 1086a11b566aa9d29adbf6be4c8853f6065652e8

## Target

Repository: Johto Frontier
Migration branch: codex/16bit-migration
Baseline commit: c543b0a3a8995047968e9d00cb8e1174d725341b
Last verified commit: fe90182cc (approved M2a parent of the M2b changes recorded here)

## Current Status

Phase: M2b
Status: M2b complete, awaiting user review; dynamic conversion remains disabled
Last completed task: Dormant translation APIs, root walkers and targeted tests
Build status: Clean WSL RGBDS 0.7.0 M2b build matches working ROM, symbols and map

## Preparatory Work

- [x] Automated PyBoy testing
- [x] Regression testing
- [x] Performance benchmarks
- [x] Offline content tools
- [ ] Local AI agent (postponed)

## Migration Checklist

- [x] M0 — Reference analysis
- [x] M1 — Baseline verification
- [x] M2 — Dormant index infrastructure (M2a/M2b; activation gates remain)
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

M2b verified the working build and an isolated clean archive build.
The release ROM SHA-256 is
6d54fa2feb33f5ae25eb31b62b73b66b5aa7b4f0068c616d9d29ae476d07a61b.

- make test passed both smoke tests and the PyBoy probe.
- make test-regression passed 58 tests with the existing Gauntlet EXP xfail.
- Base-stat validation and all 3 normal Tower arrivals passed.
- make test-migration passed 38 tests: original 15 M2a plus 23 M2b tests.
- make test-tools passed 3 tests.
- M2a Tower/Factory/menu, six-record copy and canary coverage still passes.
- Five benchmark repeats remained 27 / 8 / 8 / 199 frames, zero deltas.
- All 55,206 M2a symbols keep their addresses.
- Only ROMX bank $75 grows: 2,685 bytes; 13,443 bytes remain free there.
- All other banks match the M1 ledger. State remains exactly 803 bytes.
- Forced full-table collection uses 42 stack bytes in the tested API path.
- No manual hardware/emulator play session was performed. Coverage includes
  automated normal script/menu routes and separately labelled routine probes.

## Architectural Decisions

M2a/M2b decisions and follow-up gates in PORT_ANALYSIS.md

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
are unchanged. M2b implements dormant lookup/allocation, caches, rings,
locks, explicit reset, independent bitmap initialization, bank-safe root
walking, bounded exhaustion and reentrancy/interrupt-source rejection.
No production call site activates the infrastructure.

## Unresolved Issues

Re-audit bank-3 ranges when adding users. Gate conservative union roots,
integrate remaining script/menu/temporary and persistent lifetimes, and
prove peak live distinct identities fit the runtime tables before conversion.
Public APIs require mainline calls with rIE=0; no ISR may mask interrupts
and call them. Establish safe call sites and measure masking/stack costs.
Select a lossless packed codec supporting a roster above 255 before persistence activation.
Preserve 47-byte records and all existing storage capacity. Resolve link
compatibility before its activation. The canaries sample every frame,
with pre-write range checks for bulk copies/fills, not every CPU store.

## Recent Commits

fe90182cc — approved M2a memory layout and isolation tests
4e844839f — M1 baseline and memory plan
c543b0a3a — M0 documentation and M1 baseline
59979fd7e — source snapshot built and tested in M0

## Next Task

Stop for M2b review. The commit containing this update is the verified M2b unit.
Do not begin M3 or activate dynamic IDs without the next checkpoint's
authorization. Before later activation, complete the root/lifetime,
capacity, interrupt and storage gates recorded in PORT_ANALYSIS.md.
Investigate packed 12-bit storage at the subsequent storage-design
checkpoint; do not adopt byte-sized persistent dictionaries.
