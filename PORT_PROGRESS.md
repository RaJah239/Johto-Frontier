
# Johto Frontier — Migration Progress

## Reference

Repository: C:\cygwin64\home\RaJah239\aaron
Branch: LevelScaling
Commit: 1086a11b566aa9d29adbf6be4c8853f6065652e8

## Target

Repository: Johto Frontier
Migration branch: codex/16bit-migration
Baseline commit: c543b0a3a8995047968e9d00cb8e1174d725341b
Last reviewed baseline: 611d769c9 (approved partial M3d-4b.2a implementation)
Last verified commit: b195be3da (stable Factory snapshots and frozen game owners)

## Current Status

Phase: M3d-4b.2a (implementation in progress)
Status: Complete owner adapters and isolated commit/load/COW repair paths implemented; final acceptance and completion checks in progress.
Last completed task: Full admission, scoped transactions, first-save/static reload, durable repair and interrupted-store proof
Build status: RGBDS 0.7.0 isolated target passes; normal release hash remains unchanged

Started clean at reviewed 024dbab3b. Production trainer/evolution/Factory
preflight fixes are included. Full-image recovery remains deferred, with
no allocating production translation calls or active save-format changes.
All 16 boxes, 320 visible slots and 348 physical records remain.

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

M3d-4b.1 partial checkpoint: clean and normal RGBDS 0.7.0 ROM/map/symbol
outputs match. ROMX grows 169 bytes; all 16,656 RAM addresses are unchanged.
All 463 migration cases pass together, including 60 new cases covering
actual Factory entry and late failure rollback. Two smoke, 58 regression
and four tool cases pass; the Gauntlet
EXP expected failure is unchanged. Content validation, all three 143-frame
Tower arrivals and five benchmark repeats at 27/8/8/199 pass. Static Factory
startup measured 86 stack bytes and 22 VBlank entries on LY 144. Full
migration results and the precise dynamic snapshot blocker are recorded
in the M3d-4b.1 analysis section. This is not dynamic integration acceptance.

### M3d-4a-R verification

M3d-4a-R working and isolated ROM, map and symbols match. ROMX grew
456 bytes. ROM0 usage and all 16,656 RAM addresses are unchanged.
397 migration cases passed together, followed by 46 focused passes
including six additions (403 distinct). Two smoke, 58 regression and
four tool cases passed with the existing Gauntlet EXP expected failure.
Content validation, three 143-frame Tower arrivals and all five benchmark
repeats at 27/8/8/199 passed. See PORT_ANALYSIS.md for the timing table.

### Earlier verification

M3d-4a working and isolated builds match. ROMX used/free is
1,573,578/507,190 (+182 bytes). ROM0 and all 16,656 RAM addresses are
unchanged. The migration run passed 352 tests. Five later probes passed
separately, covering 357 cases in total. All 32 new tests and six prior
mask probes passed together. Two smoke, 58 regression and four tool tests
passed with the existing Gauntlet EXP expected failure. Content validation,
three 143-frame Tower arrivals and five 27 / 8 / 8 / 199 benchmark repeats
passed. The complete timing tables and ROM digest are in PORT_ANALYSIS.md.

M3d-3 working and clean builds match for ROM, map and symbols. ROM0 is
16,341/43 used/free and ROMX is 1,573,396/507,372 (+1,123 bytes).
No RAM growth. Of 16,656 RAM symbols, only wBT_TrainerTextIndex moved,
from the fifth opponent's EXP byte at 3:$D200 to unused 3:$D2E2.
The intro overwrite was reproduced and the corrected intro and both
outcomes preserve all 401 bytes. The translation block stays at
3:$D300–$D622. ROM SHA-256 is
`c8f0aaa951c5ceac72ed7e8eb7697761f3eabb41ddd792428d6956eab2736689`.

All 325 migration tests passed, including 49 new cases. All 49 passed
again with strengthened assertions. Two smoke and four tool tests passed.
Regression results were 58 passes and the expected Gauntlet EXP failure.
Content validation and all three 143-frame Tower arrivals passed.
The archive lacked Git metadata for the benchmark report. The identical
checkout ROM passed five repeats at 27 / 8 / 8 / 199 frames.

For the approved M3d-2 baseline the results were as follows.

M3d-2 builds pass and isolated ROM/symbol/map outputs match exactly.
The full suite passed 273 migration cases, 58 regressions plus the
unchanged expected failure, 2 smoke tests and 4 tool tests. Three late
lifecycle probes also pass, completing all 66 new cases and 210 existing
migration cases. Content validation and all three 143-frame Tower arrivals
pass. Five benchmark repeats remain 27 / 8 / 8 / 199 frames.

The new codec uses 807 ROMX bytes, no new RAM. All 16,656 prior RAM symbols
retain their addresses. ROM0 remains 16,341/43 used/free. ROMX is now
1,572,273/508,495. All RAM bank totals below remain current. The staging
buffer is caller-owned, isolated from live palette owners until cutover.
The generic codec checks representation, checksum and index bounds.
Installed membership and live-owner adapters remain integration gates.
The new tests cover actual assembly, all metadata, high indexes, checksum
corruption, failure atomicity, interrupts and bank/register/stack canaries.
ROM SHA-256 is
8dc2045d8f8849b5de00a2aeb758b4720d52c3d6c6bf0d784298e8fe29529a8b.

The following results are retained as the approved M3c baseline.

M3c verifies the working ROM and an isolated archive build; ROM, symbols
and map match exactly. Release ROM SHA-256:
9e7b386098e2bd51857268b0a4d91d9db6290ded310f5b5547eb3c8b3423eb16.

- make test: 2 smoke tests and the PyBoy compatibility probe pass.
- make test-regression: 58 pass, existing Gauntlet EXP xfail unchanged.
- make test-migration: 210 pass (123 existing plus 87 M3c cases).
- make test-tools: 4 pass; content/base-stat validation passes.
- All 3 normal Tower arrivals pass, each checking 143 frames.
- Existing six-record Tower/Factory, menu and canary coverage passes.
- Five benchmark repeats remain 27 / 8 / 8 / 199 frames, zero deltas.
- Frozen M3b order/search/grid/header/registration expectations pass.
  Menu latency ceilings are unchanged; registration remains within 18 frames.
- Explicit flag reset/set/check result/register contracts and same-low-byte
  remapping fixtures pass. No original assertion or expected failure is weakened.
- ROM0: 16,341 used / 43 free; ROMX: 1,571,466 used / 509,302 free.
- Net ROM growth from M3b is 1,589 bytes; ROM remains 2 MiB/MBC3.
- WRAM0: 4,069 used / 27 free; WRAMX: 28,628 used / 44 free.
- SRAM: 32,155 used / 613 free; HRAM: 127 used / 0 free.
- All original RAM symbols retain their addresses and all bank totals match M3b.
- Word list: 1,026 reused bytes at 3:$DBFC–$DFFD. Word state: 52 bytes
  inside the old dex buffer. Palette keys/editor word: 66 bytes inside
  the old 254-byte bank-5 lookup reservation. No new linked RAM is allocated.
- The 803-byte index state remains dormant and intact; no allocator or
  initialization is activated. No persistent storage format changes occur.
- No unresolved regression remains. The transient clean-build tool launch
  error and intermediate latency/contract issues are investigated in analysis.
- No manual hardware/emulator play session was performed; automated normal
  menu/capture routes and separately labelled private routine probes are used.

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
  M3d-1 proposes packed 12-bit PC records and stable global identities
  for both domains from the first new-format save.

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

M3c stores global word dex orders, selection and cell identities, word counts
and absolute cursors. Bounded global seen/caught access, word formatting,
search compaction and stable palette keys are integrated with the custom
interface. Static live/art boundaries and save fields remain unchanged.
Palette editor identity capture uses its existing bank-5 padding, with a
map-buffer canary. The final byte flag path preserves legacy register and
result contracts; menu queries use their global words independently of IDs.

M3d-1 specifies two versioned 6,222-byte save images with separate working
data, copy-on-write PC records and per-image checks and parity. Proposed
SRAM used/free by bank is 8,186/6, 8,092/100, 8,178/14 and 8,178/14.
Total 32,634/134, up 479 used. No linked WRAM growth. Reuse 119 bytes
in bank 1 and 188 in bank 5. PORT_ANALYSIS.md contains the field layout,
ownership rules, recovery protocol, test matrix and buildable checkpoints.

M3d-2 implements the dormant 58-byte staging API, packing/unpacking words
and egg state into the approved 47-byte PC format. Checksum/text validation
matches the legacy assembly and an independent frozen host vector. All
failure paths retain the input. Legacy capture/deposit, trade, contest
and egg-step padding probes pass. Full animated hatching was not replayed.

M3d-3 adds 14 explicit species root profiles and checked acquisition,
binding and independent pins. The tight bound is 61 scanned bytes plus
30 pins, eight recent and one pending identity. Both PC and Battle reach
100 in the adversarial tests. The raw diagnostic scan can exhaust all
slots. AI originals, both six-member facility buffers, borrowed values
and owner transitions are covered in PORT_ANALYSIS.md. The longest
sampled mask is 68,208 double-speed CPU cycles, including 57,528 through
collection and retry entry. Peak measured caller stack use is 52 bytes.

M3d-4a adds dormant TryAcquireSpeciesHandle and distinguishes deferral
from rejection. All 14 scoped profiles fit 100, with no spare slot at
peak. Tower replay used zero sweeps from empty and one from full. Both
sequential PC and dex workloads swept twice. Fixed the Factory stack
unwind, rejected partial facility teams before publication and corrected
the nest comparison. Injected generation failures cancelled without
starting battle, replacing the party or losing points.

M3d-4a-R allows interruptible species operations in hook-free VBlank0
with idle transfers and RETI LCD dispatch. Turbo B now reads bank 1.
All 14 profiles passed pin preflight and rollback. Fifteen suspended
owner transitions preserved bindings in fixtures. Script and Tower
probes serviced VBlank on LY 144. Sampled vector latency was bounded
by 80 cycles with no translation masking or missed BG copy. The Tower
round trip used 118 stack bytes and one sweep from full. Failure at
read eleven cancelled without changing party or history.

## Unresolved Issues

M3d-4b.1 stops at the Factory suspended-party persistence boundary.
Actual SaveTeam/LoadTeam copy live byte identities without a stable word
or matching map. A disposable raw-table diagnostic saved handle 1 for
257, collected it after clearing live roots/recent retention, rebound
1 to 258 and restored the wrong identity through the production loader.
Initial-team staging now uses the existing 428-byte OT-party buffer,
but this does not solve long-lived rental/offer and original-player
snapshots. See the M3d-4b.1 analysis record. No dynamic caller activation,
save-format change or additional linked RAM is included.

The legacy masked calls still exceed display deadlines. Check the new
mode before changing ROM banks. Preload before PC/Dex LCD hooks or link
activity. A suspended Battle can consume all 30 pins. Prove backing
storage and handoff before any nested borrow. The tests use host copies
for overwritten union bytes. Team/trade preflight, cursor rollback,
static consumers and persistent identities still block live activation.

Activation is blocked outside the proven owner and pin contract. Require
each future caller to preserve hidden references before allocation and
check failure before publication. No collection in redraw, audio, link
or interrupt paths. Measure full call chains at cutover.
No ISR may use either API. M5 needs an independent move bound
and timing proof. Recheck bank-3 ownership when adding users.
Prove padding, AltSpecies, first/latest Hall ownership, palette clear
bounds and all partial writers before switching formats. Validate reset
recovery, stack, save latency and link compatibility. Both images rely
on shared immutable PC records. One erasure per pool is recoverable by
design, arbitrary common damage is not. The canaries sample every frame,
with pre-write range checks for bulk copies/fills, not every CPU store.

## Recent Commits

3df5652d5 — stable Factory member codec and bounded PC references (75 tests)
742dd08c3 — isolated mirror ordering and modular generations
e9d614e09 — exclusive SRAM layout, codec reuse and envelope integrity
7dd07e547 — trainer preflight, retained evolution target and Factory entry staging
024dbab3b — reviewed M3d-4a-R measurements and ownership gates
06bf22fcd — interruptible species translation and ownership probes
a005727e5 — reviewed M3d-4a timing and ownership gates
2731fab1b — deferred collection, facility failure handling and timing probes
fe960fc14 — reviewed M3d-3 proof and gates
3ee601409 — scoped species collection, Tower ownership fix and runtime probes
f4195a5e7 — approved M3d-2 dormant packed PC codec
6f91637ab — approved packed PC and two-image persistent storage design
efa40cd8d — approved M3c integration and final verification
1d3eefebe — verified M3c word-list/cursor/flag/palette core checkpoint
90dde06a6 — approved M3b data-family conversion and final acceptance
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

Implement M3d-4b.2a only. The reviewed sequence is isolated persistent
storage/recovery proof, M3d-4b.2b atomic production cutover with static IDs,
completion of M3d-4b.1, then M3d-4b.3 activation. Do not redesign M3d-1.
The storage-test target now proves the exact isolated SRAM map, codec reuse,
CRC32/CRC16, envelope integrity, generation ordering and mirror copying
(275 tests), including pool CRC/parity, read-only erasure proof, protected
COW allocation/record publication, the approved Factory member encoding and
bounded per-image pointer validation. Implemented commits e9d614e09 and
742dd08c3 and 3df5652d5; this remains intermediate implementation, not M3d-4b.2a review.
The installed-identity gate reuses the production base-data membership
predicate. Complete Factory snapshots capture all six stable words, exact
party stats and names, validate menu controls and support checked static
publication. Reset/recycled-table tests preserve the original global words.
1533590f2 contains the verified PC pool/COW increment. SRAM remains
32,634 used / 134 free with no linked RAM growth; release ROM is unchanged.
Envelope integrity alone never authorizes load or commit. Full-image
admission now checks every owner, directory metadata, graph, records, CRCs
and parity. New generations commit last, mirror exact bytes, and disable
allocation on degraded redundancy. Selection rejects ambiguous generations,
unequal ties and committed future versions/schemas without overwriting them.
Game owners include all
55 high-byte slots, hidden contest parties/eggs, partially owned Day Care,
pending eggs, roamers, optional scalars and full-word dex flags. Capture
does not mutate live owners; static load preflights before publication.
Palettes, 6+10 mail, six Tower history words, first/latest Hall, options,
PRNG, paired Gauntlet stash, link/Crystal/RTC and all working sections now
have stable adapters. Static publication preflights all owners before load.
Scoped options, Pokemon/mail/time, Tower/Factory and link groups preserve
unrelated serialized state. Unique erasures publish fresh PC records and
a new committed directory; two erasures fail read-only. Capacity, repeated
edits, working moves/swaps/releases and real production handle recycling pass.
Every executed store was replayed for normal/first save, scoped saves,
capacity save and repair, with fresh reset cuts across their phases.
Next finish the remaining fault injections, interrupt/stack/canary/latency
measurements, full acceptance sweep and required normal verification suite.
No architectural blocker has been established. Completion checks remain due.
Keep release SRAM, gameplay IDs and moves static; no production cutover.
