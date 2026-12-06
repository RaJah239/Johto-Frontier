
# Johto Frontier — Migration Progress

## Reference

Repository: C:\cygwin64\home\RaJah239\aaron
Branch: LevelScaling
Commit: 1086a11b566aa9d29adbf6be4c8853f6065652e8

## Target

Repository: Johto Frontier
Migration branch: codex/16bit-migration
Baseline commit: c543b0a3a8995047968e9d00cb8e1174d725341b
Last verified commit: 8f3e51587 (verified M3b evolution/breeding family)

## Current Status

Phase: M3b
Status: In progress; scripts, trades and gifts converted, activation disabled
Last completed task: Word script operands, NPC trade source attributes and Odd Egg decoder
Build status: RGBDS 0.7.0 script/trade/gift-family build passed

M3b first family: 93 migration tests, 2 smoke tests, 58 regressions with
the unchanged expected failure, 4 tool tests and content validation pass.
Five benchmark repeats remain 27 / 8 / 8 / 199. Unown frame placement is
pinned to retain the original embedded pointer bytes and assertions.
M3b remains in progress; this is a buildable family checkpoint.
Trainer family: six new tests pass, covering 215 baseline records,
all optional-field flag combinations, random teams, scaling boundaries
and high-word rejection. The existing Falkner scaling regression passes.
Smoke verification is completed before the trainer-family commit.
Facility family: every pool record and decoded prefix compares against
M3a; invalid word rejection is atomic. Existing six-slot Factory exchange,
resume and nested-menu checks pass, as do all three Tower arrivals.
Evolution family: five tests pass, comparing all 253 evolution/learnset
entries and checking method skips, thresholds, pre-evolution matching
and inheritance through the actual breeding reader.
Script/trade/gift family: seven tests pass, covering command serialization,
alignment, optional names/items, actual trades, Odd Eggs and explicit
unavailable-word failure. Remaining encounters/metadata and final M3b
acceptance are still outstanding.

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

M3a verified the working build and an isolated clean archive build.
The release ROM SHA-256 is
f9ce2e1aaa43732b93c4d29a60ada24827762c04876ecd50f4e31389998bb278.

- make test passed both smoke tests and the PyBoy probe.
- make test-regression passed 58 tests with the existing Gauntlet EXP xfail.
- Base-stat validation and all 3 normal Tower arrivals passed.
- make test-migration passed 83 tests: original 38 plus 45 M3a tests.
- make test-tools passed 4 tests, retaining the original 3.
- M2a Tower/Factory/menu, six-record copy and canary coverage still passes.
- Five benchmark repeats remained 27 / 8 / 8 / 199 frames, zero deltas.
- All existing RAM symbol addresses and memory totals match M2b.
- Word readers use 2,486 ROM bytes; packed base records save 253 bytes.
- Net ROM growth is 2,233 bytes; ROMX has 514,428 bytes free.
- The M2 translation state remains exactly 803 bytes.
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
M3a adds nonallocating global-word readers for all identified species
data/art families, explicit form/egg handling and bank-safe indirection.
All 253 records/assets and all 26 Unown forms compare against frozen
approved M2b expectations. Packed ROM base records derive their live
identity in the existing adapter. Gameplay remains on the byte enum.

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

8f3e51587 — M3b word evolution targets and method-aware breeding/learnset skips
218438f95 — M3b word Tower/Factory source records and six-slot decoding
f300577c4 — M3b trainer words, structured skips and random pools
7c5f8bdfb — M3b land/water/fishing encounter words and consumers
f1fcaf63d — approved M3a species data and graphics readers
2c7fb8825 — approved dormant M2b index infrastructure
fe90182cc — approved M2a memory layout and isolation tests
4e844839f — M1 baseline and memory plan
c543b0a3a — M0 documentation and M1 baseline
59979fd7e — source snapshot built and tested in M0

## Next Task

Continue M3b after the script/trade/gift-family commit: remaining encounter
and location-metadata families. Add targeted fixtures and run final M3b
acceptance, then stop for review. Do not begin M3c or activate dynamic IDs.
Before later activation, complete byte-adapter conversion and the root/lifetime,
capacity, interrupt and storage gates recorded in PORT_ANALYSIS.md.
Investigate packed 12-bit storage at the subsequent storage-design
checkpoint; do not adopt byte-sized persistent dictionaries.
