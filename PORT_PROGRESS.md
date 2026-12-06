
# Johto Frontier — Migration Progress

## Reference

Repository: C:\cygwin64\home\RaJah239\aaron
Branch: LevelScaling
Commit: 1086a11b566aa9d29adbf6be4c8853f6065652e8

## Target

Repository: Johto Frontier
Migration branch: codex/16bit-migration
Baseline commit: c543b0a3a8995047968e9d00cb8e1174d725341b
Last verified commit: 90dde06a6 (approved M3b)

## Current Status

Phase: M3c
Status: In progress; word dex/menu/palette integration, activation disabled
Last completed task: Verified word-list, cursor, bounded-flag and palette core checkpoint
Build status: Working/isolated clean builds and core full suite pass; final query integration pending

The branch began clean at approved M3b 90dde06a6. Source ordering and
rendered grid expectations are frozen from that approved ROM. The new
word list reuses bank 3 $DBFC–$DFFD; all existing RAM addresses and totals
are retained. The core checkpoint passes 200 migration tests, 58 regressions plus the
existing expected failure, both smoke tests, four tool tests and content
validation. Five benchmark repeats remain 27 / 8 / 8 / 199 frames.
The remaining M3c work is direct global-word queries at the menu flag
call sites, remapping fixtures and final acceptance. Do not activate dynamic IDs or begin M3d.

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

M3b verified the working build and an isolated clean archive build;
ROM, symbol and map files match exactly. Release ROM SHA-256:
188941fdbc19e8ea9d589b60ab1e1d6c9e2b9555a4522475b29d2592aefe578b.

- make test: both smoke tests and the PyBoy compatibility probe pass.
- make test-regression: 58 pass, existing Gauntlet EXP xfail unchanged.
- make test-migration: 123 pass (83 existing plus 40 M3b cases).
- make test-tools: all 4 pass; content/base-stat validation passes.
- All 3 normal Tower arrivals pass, each checking 143 frames.
- Existing Tower/Factory/menu, six-record copy and canary coverage passes.
- Five benchmark repeats remain 27 / 8 / 8 / 199 frames, zero deltas.
- ROM0: 16,330 used / 54 free; ROMX: 1,569,888 used / 510,880 free.
- Net ROM growth from M3a is 3,568 bytes. ROM remains 2 MiB/MBC3.
- WRAM0: 4,069 used / 27 free; WRAMX: 28,628 used / 44 free.
- SRAM: 32,155 used / 613 free; HRAM: 127 used / 0 free.
- Every existing RAM symbol retains its address; no new RAM is allocated.
- M2 translation state remains exactly 803 bytes, inactive and untouched.
- Original assertions and the expected failure remain; baseline PNG warnings
  are identical, with no assembler/linker warnings or unresolved regression.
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

M3b widens encounter/fishing, trainer/facility, evolution, script/trade/gift,
tree/rock/contest and location-metadata ROM species fields. Frozen M3a
fixtures preserve source ordering, probabilities, trainer flags/scaling,
evolution conditions, gifts, trades and all six facility slots. Move/item
fields and live/persistent record formats retain their existing widths.
Nonallocating static conversion rejects unavailable words explicitly.

## Unresolved Issues

Re-audit bank-3 ranges when adding users. Gate conservative union roots,
integrate remaining script/menu/temporary and persistent lifetimes, and
prove peak live distinct identities fit the runtime tables before conversion.
Translation APIs require mainline calls with rIE=0; no ISR may mask interrupts
and call them. Static M3 readers do not allocate. Establish safe call sites
and measure masking/stack costs.
Select a lossless packed codec supporting a roster above 255 before persistence activation.
Preserve 47-byte records and all existing storage capacity. Resolve link
compatibility before its activation. The canaries sample every frame,
with pre-write range checks for bulk copies/fills, not every CPU store.

## Recent Commits

2d54fb694 — M3b script operands, NPC trade fields and Odd Egg decoding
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

Complete direct global-word seen/caught menu queries and remapping fixtures,
then run final M3c acceptance, update results, commit and stop for review.
Do not begin M3d or activate dynamic IDs. Preserve storage formats and capacity.
Investigate packed 12-bit storage at the subsequent storage-design checkpoint;
do not adopt byte-sized persistent dictionaries.
