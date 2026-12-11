
# Johto Frontier — Migration Progress

## Reference

Repository: C:\cygwin64\home\RaJah239\aaron
Branch: LevelScaling
Commit: 1086a11b566aa9d29adbf6be4c8853f6065652e8

## Target

Repository: Johto Frontier
Migration branch: codex/16bit-migration
Baseline commit: c543b0a3a8995047968e9d00cb8e1174d725341b
Last approved baseline: 4e10873b1 (M0–M9 formally approved and officially complete on December 11, 2026; local tag `16bit-migration-complete` at `4e10873b1`; M8e-3R2 at 565ec5b70; M8e-3R at 5906bda46; M8e-2e at 8356a2dd1; M8e-2d at 592c55e78; M8e-2c at c338844df; M8e-2b at 9d94cb754; M8e-2a at 2f7a4d495; M8e-1 at ba9a91261; M8d-3 at 6203838c4; M8c at e078f993d; M8b at 99cb4c32c; M8a at a4c0daa8a; M0–M7 at 2876c9e5e, Pokédex fixes at 95701b9d5)
Current checkpoint: Migration complete (M0–M9 formally accepted at 4e10873b1 on December 11, 2026; project closed)
Earlier reviewed baseline: 717b91c46 (M3d-4b.3 activation); earlier verified commit: 58c38d850 (kept as history)

## Current Status

Phase: Closed — M0 through M9 formally accepted on December 11, 2026 (tag `16bit-migration-complete` at `4e10873b1`)
Status: The Johto Frontier 16-bit species and move migration is officially complete (all milestones M0–M9 formally approved by supervisor and project owner on December 11, 2026 at `4e10873b1`; accepted production ROM SHA-256 `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377`). Owner manual playtesting confirmed follower palettes, lead swaps, building transitions, Pokédex level-up/egg/TM/HM/Tutor/evolution pages, move list scrolling, battle move accuracy, PC deposits/withdrawals/saving, and Battle Tower responsiveness. M9 fixed remaining live-handle ability/AI checks and extended-species cold-load validation across all 4 persistent owners (`9fda7497b`, `7b764d8ca`), resolved `test_m8c2.py` `movedev` discrepancy and stale pre-M8e test hooks (`ec104fb56`, `7b764d8ca`), resolved `build/baseline/johtofrontier.sym` via `make baseline` (`e2c61bd37`), verified all seven RGBDS 0.7.0 builds with zero warnings, reconciled the full migration-wide regression matrix with zero unresolved failures and 1 pre-existing documented Grand Gauntlet EXP xfail, and confirmed zero performance or memory regression. Production runs `-D DYNAMIC_SPECIES -D DYNAMIC_MOVES`; roster 253 species and 253 moves, engine capacity 512 species words and 4095 move words; items remain 8-bit; 320 visible PC slots / 348 physical records / 2 MiB ROM / 32 KiB SRAM preserved.
Last completed task: Formal M9 supervisor acceptance and migration closure (December 11, 2026; tag `16bit-migration-complete` at `4e10873b1`; accepted production ROM `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377`)
Current production benchmark (M9 final): 27 / 9 / 9 / 191 frames; Move Reminder 32f (250 source / 248 offered); empty/partial/full SaveOptions 14f/14f/15f, unchanged manual save 23f/24f/24f (player 26f/26f/27f), blank-SRAM first save 34f/57f/81f, live Tower/Factory opponent save 20f/21f (144f Factory entry & quick-save/quit totals), full 1-mon edit 69f (partial 1-pool 46f), cold load 22f/49f/76f; Pokédex learnsets 1f–3f lvl-up, 4f MT, 6f TM, 6f–9f egg
Build status: Production ROM SHA-256 `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (483,815 bytes ROM free / +62B ROMX freed vs M8e-3R2 `565ec5b70`, 212 bytes ROM0 free / 169 bytes contiguous at `$3f57-$3fff`, WRAM0 26B, WRAMX 8/2/0/0/18/0/0B, HRAM 0B, SRAM 6/100/14/14 = 134B)
PC expansion: postponed until after M9; all 320 PC slots are preserved

The shipped ROM keeps the live species byte as a handle (1..100) or EGG; the
stable word comes from the index table and is what saves, the PC, the dex,
palettes and the Tower store. The synthetic words 254..260 exist only in
johtofrontier_fixtures.gbc (make fixtures). johtofrontier_static.gbc
(make static) is the former static-ID build, kept as a behaviour baseline.
Move conversion: M5a-M5d-3 complete; dynamic moves are active in production and debug builds (`make staticmoves` keeps the pre-activation baseline).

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
- [x] M3 — Pokémon conversion (approved)
- [x] M4 — Pokémon validation (approved)
- [x] M5 — Move conversion (approved)
- [x] M6 — Move validation (approved)
- [x] M7 — Integration audit (approved at 2876c9e5e)
- [x] M8 — Performance and memory (formally approved at 565ec5b70 with owner playtesting confirmed: M8a at a4c0daa8a; M8b at 99cb4c32c; M8c at e078f993d; M8d-3 at 6203838c4; M8e-1 at ba9a91261; M8e-2 at 8356a2dd1; M8e-3R at 5906bda46; M8e-3R2 at 565ec5b70)
  - [x] M8e-1 — Detailed player-facing latency investigation and profiling (approved at ba9a91261)
  - [x] M8e-2 — Targeted storage and facility latency optimisation (M8e-2a at 2f7a4d495; M8e-2b at 9d94cb754; M8e-2c at c338844df; M8e-2d at 592c55e78; M8e-2e approved at 8356a2dd1)
  - [x] M8e-3 — Consolidated latency verification and owner playtesting (approved at 565ec5b70)
- [x] M9 — Final acceptance (formally approved at `4e10873b1` on December 11, 2026; tag `16bit-migration-complete`; migration complete)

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

Factory rentals/offers, the saved player party and Tower history now persist
as stable words in the production image storage (M3d-4b.2b); the old
SaveTeam/LoadTeam handle-reuse blocker is resolved for the static gate.
Known limitations kept from M3d-4b.2b: one Factory reset after a failed scoped
commit was seen once in an isolated routine probe and could not be reproduced
in the real flow with injected capture/commit failures (test_m3d4b2.py); no
reverted adversarial test exists in history, stash or docs, and related
tests pass. Neither claim is a proof of absence.

M3d-4b.1 cannot be completed inside the current gates: see Next Task and the
M3d-4b.1 resumption assessment in PORT_ANALYSIS.md.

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

58c38d850 — complete owners, transactions, durable repair and interruption proof
b195be3da — frozen game owners and complete stable Factory snapshots
1533590f2 — PC CRC/parity, unique erasure proof and protected COW edits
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

M5d-2 is awaiting review. Next: M5d-3 (production activation, integrated verification). Do not start M5d-3 before review. Earlier: M4 is approved. Remaining species work is the M7 audit of static immediate
species loads and the M8 optimisation of the dynamic path (about 430 handle
resolutions per battle turn). The notes below describe the earlier option B
work and are historical where they say the release stays static.

Option B checkpoint (commits 1f84a39f0 .. 4e48fe596), 22 dynamic tests:
- Live species cell = runtime handle (1..100) or fixed EGG; the stable word
  is resolved without allocation by SpeciesLiveWord (engine/index/species_live.asm).
- Converted adapters (all word-resolved, unavailable identity falls back to a
  benign egg/empty record): base data, names, cries, front/back pics,
  palettes (+override lookup), icon palettes, overworld icons, minis, masks,
  pic animation/idle/frames/bitmask, footprints, followers, dex entries,
  evolution/attack lists, egg moves. Readers added under IF DEF(DYNAMIC_SPECIES)
  in engine/index/species.asm.
- Macros (macros/code.asm), no-ops/plain `cp` in the release: cp_species,
  live_to_static, static_to_live OWNER (acquire with one collect-and-retry
  for that owner), read_species_live OWNER, jr_dyn.
- 78 species compares use cp_species; chains use live_to_static once.
- Dex flags take live handles and use the stable word (PokedexFlagAction).
- Producers converted: script species (GetScriptSpecies), wild encounters,
  tree/rock mons, fishing, bug contest, NPC trade, loadpikachudata, radio,
  trainer parties, evolution targets, odd egg, intro/starter producers.
- DynStaticToLive lazily runs InitIndexTables when the tables are not READY
  and retries once after a collection (word kept on the stack).
- Species lists (abilities, IsInAbilityList/NG, CurMonInList), BaseData
  pointers (base_data_field_ptr) and dex flags resolve stable words.
- Tests inject species via harness live_species(); real new game, starters
  and a wild battle run on the dynamic ROM and pass.
- Release re-verified at 4e48fe596: sha unchanged, storage 297, gifts 7,
  battle spot checks, benchmark 27 / 8 / 8 / 199.

Persistence checkpoint (72af74d85 .. HEAD), dynamic build only:
- Save: STORAGE_MODE_LIVE (1) resolves handles to full stable words
  (StorageCaptureGame, Hall induction, link-trade group). Words above 255 are
  stored as words; a handle is never persisted or truncated. Dex flags keep
  the static 32-byte sets.
- Load (StorageLoadGame, StorageLoadPartyOnly, StorageLoadHallTeam): the whole
  image is admitted first, then every owned ordinary identity is acquired and
  pinned (owner Field or Hall) before any live byte changes; a failure unpins
  everything and leaves the live game untouched. The load requires zero held
  pins on entry (DynPinsFree) and refuses otherwise; a clear releases only the
  pins it took. Handles are published, then the pins released.
- PC records: StorageProdWriteRecord stores the resolved word (tag follows the
  word); StorageProdReadRecord binds the word to a PC-owner handle before the
  buffer is touched.
- Pokedex_SetSelectedIndex publishes cursor word and live cell together; dex
  pages read ROM words as dex-owner handles (call_far_species_live). Battle
  Tower compact mons bind a Facility handle. Producers added: search_owned,
  unown stamps, Shuckle, move details, fly icon.
- Dynamic fixture: base-data run for words 254..260 (records 1..7) so
  installed identities above 255 exist; other tables reject them.
- Tests: save/reload with permuted handles and words 256/257/260, box
  deposit/withdraw with a fresh table, forced collection in a real wild
  battle, load refusal under a held pin, dex selection (31 dynamic tests).
  reach_town retries with a title skew because build layout shifts boot timing.
- Dynamic benchmark (same fixture mapped to handles): 27 / 15 / 15 / 190 frames
  against the release 27 / 8 / 8 / 199. Startup and AI decision cost +7 frames
  from the word adapters; protect execution differs and was not attributed.

Verified at this checkpoint (release sha 29cbe483... unchanged): storage 297,
migration 463 (test_release_call_inventory now counts the dex-page macro as
GetFarSpeciesID), smoke/harness 2, save_reload 1, tools 4, battle 57 passed
and 1 failure, test_choice_items_boost_matching_damage[special], which depends
on the host clock (time-of-day wild table) and fails the same way with the
previous opening.py; benchmark 27 / 8 / 8 / 199; dynamic 31.

Integration checkpoint (fbcc49091 .. HEAD), dynamic build only, release sha
29cbe483... unchanged:
- Factory: the working team stores stable words (list = high bytes, record =
  low byte) and LoadTeam/LoadOffers reacquire handles (owner Field); an
  unobtainable handle fails closed to an empty party. The saved image format
  already carries words up to $200.
- Tower: team uniqueness and the remembered opponents (sBTMonPrev*) compare and
  store static IDs, never handles. Gauntlet has no species producer beyond the
  converted trainer parties and the stable-word party stash.
- Mail: SRAM mail holds the word (Species = low, SpeciesHigh = high); readers
  acquire a Mail-owner handle (DynMailStoreWord / DynMailLoadSpecies).
- Link: Gen2 link exchange converts the wire party to static IDs before the
  send and the received party to Link-owner handles (DynLinkWireConvert); a
  word above the static IDs abandons the link (see the acceptance checkpoint).
- Palette editor: superseded below; keys are stable words.
- Dex grid: cell and cursor species are Dex handles acquired from the word
  (DexGrid_StaticIDFromWord); icons resolve through DynGetMiniGfx.
- Day Care: egg entry, hatching in the overworld and the pre-evolution search
  run through handles. DayCare_InitBreeding loaded EGG_LEVEL into the species
  register, so every egg was species 1 in the release too; fixed below.
- Fixtures: words 254..260 now have names (HIGHMON254..260), cries and every
  art, icon, palette and data table entry (records 1..7), so a real battle turn
  with a lead of 256 or 260, hatching and PC/save/reload work above 255.
- Forced collection (table full before each acquisition) passes for Factory
  load, link receive, mail, dex grid cells and Tower generation.
- Choice item tests pass on the dynamic ROM as well. The host-clock-dependent
  fixture was fixed earlier (fixed enemy HP).
- Performance: SpeciesLiveWord reads the frozen table directly instead of
  farcalling the index API. Dynamic 27 / 11 / 11 / 191 against release
  27 / 8 / 8 / 199 (was 27 / 15 / 15 / 190). Startup/AI overhead: about 430
  handle resolutions per battle turn, mostly DynLiveToStatic in ability-list
  checks. Gameplay was confirmed equivalent (same words, moves, HP). Further
  optimisation is deferred to M8. The protect_execution difference is resolved
  below (input-phase quantization, not behaviour).

Verified: dynamic 60, battle 58 (release, 1 unchanged xfail), m3d4a/smoke/harness
34, Choice item tests on the dynamic ROM 7, benchmark release 27 / 8 / 8 / 199.
The release ROM is byte-identical to the build that passed storage 297 and
migration 463.

Superseded by the acceptance checkpoint below (dex flags, palette keys, link
message, Day Care). The static immediate species loads remain the M7 audit.

Clean RGBDS 0.7.0 build verified byte-identical to the incremental build
(ROM SHA-256 29cbe4833149a0ee013c696cb3b4a6770f067f38341dafc5a3191d49140b6102); gfx warnings only.
Test counts reconcile with 09240299e: m3c 87->86 (two legacy palette
main/backup cases became one production save/reload case) and m3d2 66->65
(legacy ChecksumBufferMon comparison removed with the routine; the host
oracle and frozen vectors remain); plus 2 new m3d4b2 cases = 463 migration.
Production full-PC (320 identical records, single speed) for later M8:
first save 300, overwrite 494, load 272 frames (empty PC: 74 / 103 / 75).

Acceptance follow-up (all verified on the final build):
- Factory failed scoped commit: capture and commit failures injected into the
  real Factory entry flow (test_m3d4b2.py) recover the committed image, keep
  the Menu flow running and never reset. The single earlier reset was seen
  only in an isolated routine probe (execution context destroyed) and could
  not be reproduced in any real flow.
- Adversarial test: no reverted test exists in history, stash or docs; the
  adversarial M3d-3 owner test and all timing-sensitive tests pass. Nothing
  unresolved was found.
- Battle startup 8 vs 9: not a regression. Build-specific boot RNG gave
  different player IDs/DVs and opponent stats. The benchmark now loads one
  fixed battle fixture (tests/emulator/fixtures/bench_battle.json); both HEAD
  and the cutover read 27 / 8 / 8 / 199 over five repeats.
- Latency: CRC32 byte loop moved to registers (about 30% fewer cycles, same
  results). Scoped commit 125 -> 101 frames, full overwrite 127 -> 103,
  first save 89 -> 74, load 75 (small test save, single speed).
  Remaining cost is four CRC passes plus byte copies; integrity checks kept.

Verified: storage 297; smoke/harness 2; save_reload 1; battle 57 + 1
unchanged xfail; m2a 15, m2b 23, m3a 45, m3b 40, m3c 86, m3d2 65, m3d3 49,
m3d4a 32, m3d4ar 46, m3d4b1 60, m3d4b2 2; tools and content pass; Tower
arrival 143 frames; benchmark 27 / 8 / 8 / 199.

M3d-4b.1 acceptance checkpoint (release ROM changed, approved; SHA-256
a5111e89cae4d2311ffea8d8470f3e2d97372714b3ffa92f06936f758c7dc402):
- Day Care: DayCare_InitBreeding keeps the mother's pre-evolved species through
  .GotEggSpecies (it was overwritten by EGG_LEVEL, so every egg was species 1).
  test_daycare.py breeds (Ditto in either slot), checks egg species, fields,
  hatching in the overworld and GiveEgg on both ROMs, and words 254..260 in the
  dynamic ROM; a full table with the parents rooted still yields the egg.
- Dex flags: seen and caught are 512-bit sets, 64 bytes each (DEX_FLAG_CAPACITY).
  wPokedexCaught absorbs the old caught+seen WRAM; wPokedexSeen sits at
  wSelectedFollower + 1, the image's seen position, so the 2,934-byte game
  block copies both verbatim and the storage capture/load special cases for
  the old 32-byte set are gone (images were already 64+64, so saves are
  unchanged). Release stays limited to IDs below 253 by the static checks. The
  dynamic flag action resolves the stable word (1..512); counts saturate at 255
  in the dynamic build (one-byte script variables). Mapped images are admitted
  per word, not by the static catalog.
- Palette overrides: the editor derives its key from the live species through
  the word adapter (static ID in the release), shows the word (two-byte print),
  acquires a Palette handle per screen and removes an entry by moving the last
  entry and key into its place (removal no longer relies on a zero species
  byte, which is a legal low byte for words 256 and 512). wDebugColorCurMonHigh
  holds bit 8 of word-1; the picker slot is the low byte.
- Link: a party that cannot be sent (no static wire form, or no handle on
  receipt) stops before any exchange and shows a dedicated message in the
  dynamic build instead of the generic timeout. Identities are never truncated.
- Mail, Factory: word range checked up to 512 on save; load acquires a handle
  and fails closed when the word is not installed or no handle can be given.
- Pressure and rollback: Day Care breeding with a full table, link receive and
  mail load without a handle (no mutation, no pins left) join the earlier
  forced-collection, foreign-pin and Factory fail-closed tests.
- Protect: the dynamic benchmark is 191 for input phases 0-6 and 199 for 7-23 of
  the 24-frame A period; the release is 199 for every phase. The event sequence
  (37 events, strings included), HP and Protect counter are identical, so the
  difference is one text-wait quantum from a one-frame shift (WaitSFX 119 vs
  120), not behaviour. tools/protect_equivalence.py and
  test_protect_equivalence.py (both ROMs) keep it checked. No optimisation.
- Verified on clean builds: release and dynamic; storage 297; migration 463
  (four m3c cases updated for the 512-bit capacity); battle 58 (one expected
  xfail); dynamic 77 + day care 22 + dex flags 21 + Protect 1; smoke, harness,
  save reload and probe; tools (content, tower arrival, save compat, border
  music, pokepic palette); benchmark release 27 / 8 / 8 / 199, dynamic
  27 / 11 / 11 / 191.
- Still open: mail and Factory words above the installed catalog (261..512)
  cannot be loaded because no data exists for them; the link wire cannot carry
  words above the static IDs; the 8-bit script variables saturate. Global
  dynamic activation stays disabled; move conversion is not started.

## M3d-4b.3 activation

Production is now the dynamic build. Gates passed before activation:
- Static producers and consumers: Dex flag actions, wild pokepic, Pager,
  Pokegear and radio, follower, sprite mons, Unown mode, Bad Egg, Bill's PC,
  search party, the link exchange and the Grand Gauntlet Party Keeper and
  give-up Feebas (static IDs were stored where handles are read) now convert
  explicitly between static IDs, stable words and live handles.
- Tower history and uniqueness use stable words (six contiguous words in
  SRAM); candidates are held as a word in wBTCandidateWord and acquired as a
  Facility-owned handle when a record is expanded.
- Link: the wire carries static IDs only. A party that cannot be represented
  is refused with a dedicated message before any exchange; supported
  exchanges are unchanged. This limit stays until the wire format changes.
- Script variables: wScriptVar keeps 8-bit static IDs; script species operands
  go through GetScriptSpecies. Counts of dex bits saturate at 255 (CountSetBits)
  because the sets hold up to 512 bits. Unrelated script variables stay 8-bit.
- Dex sets: 64 bytes each (wPokedexSeen up to wEndPokedexSeen, wPokedexCaught
  ending exactly at wUnownDex); saves reject set bits for words that are not
  installed, so words above 253 appear only in the fixtures build.
- Build warnings: removed the remaining "jmp can be jr" cases.

Tests: conftest.py skips the dormant-era tests listed in
tests/emulator/static_baseline.txt (they feed static bytes to handle routines
or guard the old dormant reservation) on handle builds; they pass on the
static ROM. Handle-aware helpers: species_word, read_identity, live_species.
test_m3d4b3.py covers layout, Tower words and the Gauntlet fix.

Verified on the production ROM: migration 463 (61 baseline cases skipped) +
m3d4b3 5, battle and save reload 60, dynamic/day care/dex flags/Protect/smoke/
storage 418, tools, probe; fixtures ROM dynamic/day care/dex flags/gate 125;
static ROM migration, battle and save reload 522. Benchmark 27 / 11 / 11 / 191.
Known: the Protect dynamic phase difference (191 vs 199) is unchanged.


## M3d-5 — Integrated persistence and gameplay verification

Result: complete on the production ROM (handles, roster 253, 512 dex bits,
all 320 PC slots, memory limits unchanged).

Tests:
- Of the 61 static-only tests, 49 were ported to handles (stable words via
  live_species/species_word/read_identity). 12 remain on the static baseline
  (tests/emulator/static_baseline.txt): dormant-index canary, raw static
  bytes passed to handle routines, and static-wire layouts. conftest.py skips
  them on handle builds; JF_RUN_BASELINE=1 forces them.
- tests/emulator/test_m3d5.py (16 cases, in make test-migration): Factory
  exchange with valid and unavailable offers, dex number on entry and party
  summary, Party Keeper with a full handle table, power cuts at eight points
  of a real save, old and new saves loading.
- Existing suites already cover new game, continue, capture, evolution,
  breeding, hatching, PC, save/reload, Tower, Factory, Gauntlet, suspended
  owners, forced collection, pin exhaustion and rollback on production.

Regressions found and fixed:
1. Factory exchange copied the offer low byte as a species; it now acquires a
   handle (SPECIES_OWNER_FIELD) and rejects the offer if none is available.
2. Pokedex entry number was read from the handle; now from SpeciesLiveWord.
3. Party summary number had the same fault and a one-byte display; now a
   3-digit 16-bit PrintDexCountDE.
4. DexIndexFlagAction lost HL across FlagAction.

Dex counts: CountDexFlags is 16-bit and exact through 512 for displays.
Script variables (.CountCaughtMons/.CountSeenMons) and Critical Capture clamp
at 255 so unrelated 8-bit variables stay 8-bit. CountSetBits is the plain
8-bit loop again (badge-sized arrays only).

Link: the wire carries static IDs only; parties with unrepresentable species
are still refused safely.

Verification (production): 544 migration/battle/save_reload/harness cases and
426 daycare/dex/dynamic/smoke/protect/storage cases pass; fixtures ROM 149
(dynamic, daycare, dex_flags, m3d4b3, m3d5); static ROM 543; four tool cases
and probe pass. Benchmark 27/11/11/191 frames. Clean builds of production,
fixtures, static and debug have no warnings.

Remaining limits: evolution and trainer/wild readers handle static IDs up to
253 only (M7); link wire static-only; words 261..512 have no data; handle
path optimisation is M8.

## M4 — Extended species validation

Result: complete. The 253-species limits in the evolution, trainer and wild
readers are gone; installed words up to 512 keep their own identity through
readers, ability and AI lists, assets and persistence. Production roster
(253), the 512-bit dex, all 320 PC slots, memory limits and mechanics are
unchanged. Moves and items stay 8-bit. M5 not started.

Readers (all take the full ROM word and acquire a handle, or fail closed):
- New banked helpers in engine/index/species_live.asm: GetFarSpeciesLive
  (acquire), GetFarSpeciesInstalled (non-allocating check), CpFarSpeciesWordLive
  (full-word compare), IsLiveInListWord / IsExtendedWordInList.
- Wild scan and encounter selection, trainer parties and preflight, level
  evolution targets, TryToEvolve, pre-evolution search (scans words up to
  SPECIES_WORD_SCAN_MAX: 253 production, 512 fixtures), fishing, tree, contest,
  Odd Egg and script species (GetScriptSpecies).
Lists: about 65 ability, AI and battle sites use is_live_in_list. Static IDs
scan the byte list as before; an extended word matches only its own entry in
ExtendedSpeciesLists (data/pokemon/extended_lists.asm, empty in production).
Identity compares (LUGIA, SMEARGLE, ROTOM and similar) stay strict, so an
extended word is never mistaken for a static species.

Fixtures ROM (make fixtures, never production): words 254..260, 331 and 512
(331 evolves from static 8 at level 50, 512 from 331 at level 10); 261..330 and
332..511 stay unavailable.

Content tool: tools/content_tools.py species accepts roster constants and
words, and extended words only when named installed; it rejects unavailable
(not installed), out-of-range and malformed identities.

Tests: tests/emulator/test_m4.py (in make test-migration) covers list identity,
real grass encounters, capture, trainer party members, trainer-mode AI,
level evolution and the pre-evolution chain, Tower history full-word store and
compare, Factory exchange, forced collection and fail-closed acquisition.
Existing save/reload, PC, asset, breeding, hatching, battle and Factory tests
now also run words 331 and 512. Test edits for the intentional reader changes:
evolution call counts (Installed + Live instead of two GetFarSpeciesID) and the
script deferral probe (acquisition refused through the guard); static ROM
keeps the original expectations. No assertion was dropped. The raw save-image
byte search runs only for words below 300 (packed layout; reload is checked for
all).

Verification: production 593 (544 plus new) migration/battle/save/harness and
444 daycare/dex/dynamic/smoke/protect/storage cases; fixtures 217; static ROM
592; tools 9; probe passes. Benchmark 27/11/11/191 frames. Clean builds of
production, fixtures, static and debug, no warnings.

Remaining limits: link wire stays static-ID only (incompatible exchanges are
refused safely); words 261..330 and 332..511 have no data; static immediate
species loads outside readers are the M7 audit; handle-path speed is M8.
Ready for M5 after review.

## M5a — Move word readers and capacity assessment

Result: complete. Dynamic moves are NOT enabled; production moves and items
stay static 8-bit IDs. No allocator, save format or RAM layout was added.

Implemented (engine/index/move_words.asm, bank $75, call via newfarcall):
GetMoveWordInstalled, GetMoveWordData, GetMoveWordField, GetMoveWordName,
GetMoveWordDescription, GetStaticMoveID and GetMoveWordFromStaticID. They take
a stable word (0 none, $ffff terminator, 1..4095), never allocate, never
truncate to a byte and never substitute another move. Failure is carry with
A = 0 (none), 1 (not installed or malformed) or 2 (terminator); nothing is
written. BC, DE, HL, banks and the stack are preserved except documented
outputs. Production installs words 1..253. The fixtures ROM alone installs
254, 255, 256, 257, 511, 512 and 4095 (FixtureMove* tables); holes, 4096 and
$ffff are rejected. The animation byte and the Moves record layout are
untouched; the animation namespace is M5c.
Existing consumers (GetMoveData with its zero-based offset, the 201 direct
Moves/MoveNames/MoveDescriptions users in battle, AI, menus and TM/item code)
are unchanged and still static. GetMoveData is verified equal to the word
reader for the tested IDs. Converting those consumers belongs to M5b/M5d
because it must be done together with handle activation; doing it now would
only add cost to the battle path (benchmark unchanged).

Capacity (independent inventory of the current source): 50 MoveIndexRoots
descriptors cover 172 identity slots (168 distinct; four are listed twice).
By owner: party 24, opponent party 24, Tower originals 24, Tower generation
temp 24, Day Care parents 8, egg 4, box/temp/buffer mons 8, contest 4, Odd Egg
4, active battle mons 8, wild 4, used moves 4, move list buffer 4, AI saved
structs 8, scalar move fields 20. Not identities: wAIPredictMoves (mask),
wCurMoveNum and wSwappingMove (positions), wEnemyAIMoveScores, wMSimMoveType,
PP and effect IDs; the 7-byte wSwitchIn*Move copies are identified by their
rooted first byte. Outside the roots: wLinkPlayerPartyMon1..6 (24 slots; the
wire stays static, convert at the boundary in M5d) and the Move Reminder
list (must hold stable words, acquire on selection).
Bound = 172 roots + 18 locks + 16 recent + 1 pending = 207 of 230 handles (23
spare). Counting a link battle instead gives 183. Binding a 64-entry relearn
list on top of all stale roots would give 271, so that rule is required.
Proven now (test_m5a.py, test_m2b.py): root layout and counts, the 207 bound,
all 172 slots plus 18 locks plus a full recent ring still allow a pending
acquisition and 100 recycled ones with every root and lock intact, exhaustion
at 230 fails bounded, nested collection is rejected by the shared guard.
Outstanding until M5d gameplay tests: stale-root clearing between battles,
suspended-owner pins, Factory and Tower generation with real handles, link
boundary conversion, TM/tutor/relearner lists. No capacity blocker found.

Verification: production 627 (migration, battle, save/reload, harness), 444
other production, fixtures 251, static 626, content tools 9, probe pass.
Benchmark five repeats 27 / 11 / 11 / 191, identical to the approved baseline.
Clean builds of production, fixtures, static and debug, no warnings.
Memory: ROM size 2 MiB; ROMX bank $75 free 9,051 -> 8,834 (-217 bytes) in
production (fixtures -620, static -217); ROM0, WRAM, HRAM and SRAM free space
unchanged; all 5,878 RAM symbols keep their addresses; 32 KiB SRAM and all 320
PC slots untouched; save format unchanged. Eleven other banks change only by
relocated bank-$75 pointers.

Limits: consumers not converted (M5b/M5d), no handles active, link wire static,
animation namespace M5c. Next: M5b after review.

## M5b — Move source records and producers

Result: complete and approved (closure checks done in M5c). Dynamic moves are NOT enabled: live moves,
items, the Moves table, battle and AI stay static 8-bit IDs. ROM move records
are now stable words (0 absent, $ffff terminator, 1..4095); each reader
validates the full word at the static live boundary (high byte 0 and low byte
at most NUM_ATTACKS) and refuses anything else. A word is never truncated,
substituted or published as a live byte. Production installs words 1..253, so
production behaviour is unchanged; fixture-only extended words (255, 256, 257,
512, 4095) exercise every parser.

Converted families (one commit each, base e2c61bd37):
- Level-up learnsets (88aff8ef0): `learn level, MOVE` is a level byte plus a
  word, three bytes per entry, level 0 ends the list. LearnLevelMoves and
  FillMoves skip extended entries without losing later ones or the replacement
  order; breeding level-up inheritance, CheckLvlUpMoves and
  OW_CheckLvlUpMoves read three-byte entries. The M4 pre-evolution readers
  were checked and need no change (they walk evolution entries, not moves).
- Move Reminder (ee66ff2e1 restores the original capacity): GetRemindableMoves
  keeps the original byte list (no 16-entry cap; the original had none, only
  the wd002 member size), reads the three-byte learnset entries and skips
  non-static words. Ordering, scrolling, cancel, teaching, replacement, PP and
  PP Ups run through the unchanged menu code. No handle is allocated and no WRAM
  is added, so the 207 of 230 handle bound is unchanged.
- Egg moves (ef6e9fdaf): lists are words ending in $ffff; GetEggMove (breeding)
  and the egg tutor's GetRemindableEggMoves skip extended words and parse the
  entries after them.
- TM/HM/tutor table (0971bc659): TMHMMoves is words ($ffff end);
  CanLearnTMHMMove, GetTMHMMove and the breeding TM inheritance read words.
  A live byte above NUM_ATTACKS is refused; GetTMHMMove returns 0 (absent) for
  an extended word.
- Trainer explicit moves (696885779, 6d31ae371): the item stays a byte, the four
  moves are words. SkipTrainerMon, the random-party length calculation and the
  loader use 2 * NUM_MOVES. PreflightTrainerSpecies now also validates every
  move word, so a party with a non-static word is refused whole, before any
  insertion; the loader keeps a defensive empty-slot fallback and gives later
  slots their PP.
- Battle Tower and Factory compact records (dad307688): 11 bytes (species word,
  item byte, four move words). The expander validates all four words before it
  acquires a species handle or writes the temp mon, so a refusal is atomic and
  leaves the handle table untouched. The Factory reuses the same pools and its
  full records stay byte-based. All six members, generation and the final
  Mewtwo override were tested.
- Evolution move table (ded074152) and Dratini gift movesets (59bc42ba3).
- Pokedex moves pages (9a37f21ef): the level-up and egg pages used two-byte and
  one-byte strides. They now read three-byte and word entries; a non-static
  word leaves its row blank but still counts in the page, so paging is
  unchanged. Compared screen by screen with the baseline for eight species
  (all reachable pages). The TM and tutor pages go through GetTMHMMove.
- Key guards (e8fd90329): CheckLvlUpMoves, OW_CheckLvlUpMoves and inheritance
  refuse a live key above NUM_ATTACKS.

Remaining unconverted consumers (tracked for M5d, before activation): the
201 direct Moves/MoveNames/MoveDescriptions users, battle and AI move bytes,
PutativeTMHMMove and the other byte roots, the Learn/LearnMove and Move Deleter
paths, field-move menu values (MonMenuOptions), tutor script values
(setval MTnn_MOVE into wScriptVar), the metronome exception list, the bad egg
template, the egg tutor's static species pointer lookup, Tower and Factory live
structs, and the link wire. None is touched here. TMHMMoves entries are
asserted static at build time and AskTeachTMHM refuses a zero result before
offering or teaching, so no refused word can reach teaching, PP or state.

Deferred gameplay tests (need M5d handles): on-screen Reminder, tutor and egg
tutor navigation with extended moves, real-handle ownership of Reminder and
Tower lists, link boundary conversion, Factory generation with real handles.

Verification against e2c61bd37 (baseline ROMs rebuilt in /tmp/base): baseline
learnsets, TM table and evolution moves compared entry by entry; trainer and
Tower records compared byte for byte after widening. New tests (test_m5b.py,
20 cases; 13 run on production and static, 17 on fixtures, plus three
production-only Pokedex page tests) cover FillMoves,
Reminder order, dedupe and bound, egg moves, TM/HM compatibility, inheritance,
level-up checks, trainer words and refusal, Tower refusal, evolution moves,
Dratini and the Pokedex pages. Existing trainer, facility and preflight tests were updated for word
moves without weakening them. Clean builds of production, fixtures, static and
debug have no warnings. Suites on the final production build: production 656
(migration, battle, save/reload, harness: 564 passed, 90 skipped, 1 expected
failure, the Gauntlet EXP setting), other production 444. Fixtures (268 cases)
and static (652) ran in full before the last commit (the Pokedex pages);
afterwards test_m5b, trainer and facility tests were re-run on both. Content
tools 9, probe pass. Five benchmark repeats give 27 / 11 / 11 / 191, identical
to the baseline.
Caveats: the unavailable-species tests in test_m3b_trainers and
test_m3b_facilities (word 257 must be unavailable) are production and static
only and fail on the fixtures ROM, as at the baseline; they are not in the
fixtures suite. test_m3b_gifts macro test shells out to rgbasm and reports a
failure only when the runner lacks rgbasm on PATH (it passes with it; not a race).

Memory (before the Reminder restore; it adds no WRAM and the two Remind labels are gone): ROM stays 2 MiB. ROMX free space production 492,929 -> 490,280
(-2,649 bytes), fixtures 491,913 -> 489,235 (-2,678), static 496,330 ->
493,681 (-2,649). ROM0, WRAM, HRAM and SRAM free space are unchanged. The 5,878
RAM symbols keep their addresses; two labels (wRemindWordCount, wRemindWords)
were added inside the wd002 union. 32 KiB SRAM, all 320 PC slots and the save
format are unchanged.

Next: M5c (done below). Do not activate dynamic moves.

## M5c — Move animation namespace

Result: complete, awaiting review. Dynamic moves are NOT enabled. Commit 14ef1fa5c
(base ee66ff2e1). Special animation ids (26, ANIM_BATTLE_MISS first) moved from
$ff.. to $f000.. (ANIM_SPECIAL_BASE), disjoint from move words 1..$0fff and from
the $ffff terminator; build-time assert. ClearBattleAnims resolves wFXAnimID via
ResolveBattleAnimIndex: static move words and special ids dispatch, anything
else plays BattleAnim_Dummy, never truncated. BattleAnimRunScript keeps moves
and ANIM_BATTLE_MISS on the full scene path and other specials on the direct
path. BattleDodgeAnimation writes the full word. wFXAnimID stays a word; no
scripts, art, engine or object ids changed. Extended fixture moves (254, 255,
256, 257, 511, 512, 4095) resolve to the dummy script until M5d gives them
animations.

M5b closure: Reminder capacity restored, TM refusal guarded, macro test passes
with rgbasm on PATH, fixture test_dex_flags 29/29, M5b marked approved.

Verification: tests/emulator/test_m5c.py (9 cases; 8 run on production and static,
fixture-only one adds the extended words) compares the script for all 253
production moves and 26 specials against the ee66ff2e1 baseline
(fixtures/m5c_anim_baseline.json), tests resolver output for static, extended,
same-low-byte, 4096, special-out-of-range and $ffff words, namespace
disjointness, and ClearBattleAnims' selected script. test_m5b needs /tmp/base
(a build of e2c61bd37). Suites: migration 606 (515 passed, 91 skipped), battle and
save/reload 68 (66 passed, 1 skipped, 1 expected Gauntlet failure), fixtures
m5b+m5c 30 (27 passed), static 30, fixture dex flags 29, content tools 9,
debug probe pass. Clean builds of all four ROMs without warnings. Benchmarks
27 / 11 / 11 / 191 x5, identical. Memory: ROM bank 50 +3 free, bank 126 -36,
bank 127 -2 (total -41 bytes); WRAM, SRAM, HRAM symbols, save format and 320 PC
slots unchanged.

Deferred (M5d): animation art and mapping for extended moves, gameplay tests of
extended moves through real handles, conversion of move writers into wFXAnimID
that still store the static byte (move selection, BATTLE_VARS_MOVE_ANIM users,
move-dex animate, residual-move announcer), and the remaining M5b consumer list.

Next: M5d after review. Do not start it.


## M5d-1 — Handle-aware move engine and consumers

Scope: development build only (make movedev: -D DYNAMIC_SPECIES -D SPECIES_FIXTURES
-D DYNAMIC_MOVES). Production stays static 8-bit moves; its ROM changes only by 4
bytes (wFXAnimID high byte cleared before move selection). WRAM, HRAM, SRAM
symbols, save format and the 320 PC slots are unchanged.

API (engine/index/move_live.asm bank $75, runtime_moves.asm, macros/code.asm).
Live move byte = handle 1..230, 0 = none. Nonallocating: MoveLiveWord (A live ->
BC word, carry on 0/unbound/unavailable), DynCpMove/cp_move (A live vs static
constant), cp_move_b/c/d, DynLiveEqWord/DynLiveEqValue, DynLiveMoveToStatic,
DynGetMoveField/DynGetMoveData/GetMoveName/PrintMoveDescription (live) and the
Static variants (static ids, for TM/tutor/dex/menu values, no allocation in
redraws), DynSetFXAnimMove (live -> wFXAnimID word), DynGetStaticMoveData.
Allocating (producers only): MainlineAcquireMove / word_to_live_move (HL word ->
A handle, carry on failure), DynStaticMoveToLive / static_move_to_live,
acquire_putative_move. Release macro expansions are identical to the original code.

Converted: all move readers and 73 identity compares; AI register-argument
helpers; list membership (Stall, Encore, Useful, AIHasMoveInArray); record copies
(MSim_LoadMove, new MSim_LoadStaticMove for Pursuit); core3 trapping animation;
FillMoves, level-up and evolution moves, trainer parties, Battle Tower, Dratini
gift (all handles acquired before any write), Metronome, forced Struggle and
Teleport, TM/HM/tutor teaching, Reminder and Egg Master selection (acquire only
on selection), egg inheritance, field-move checks, forget menu (shows static
identities). Animation byte (MOVE_ANIM) values are static identities and compare
with plain cp. TM/HM table assertions allow installed words in the dynamic build.
CanLearnTMHMMove takes a static id by contract.

Verification: test_m5d1.py (adapters, permuted handles, same-low-byte words,
fixtures 254..4095, FillMoves, Reminder list bound 54 bytes without a cap and
no table writes, Dratini all-or-nothing, egg inheritance equal to production),
test_m5d1_anim.py (actual playback: per-animation distinct OAM snapshots for
physical, special, status, miss, Protect, Mystic Dance, Spikes, send-out/recall,
animation disabled, extended words, compared with production),
test_m5d1_battle.py (Mystic Dance, Protect, forced Struggle). JF_MOVE_TRANSLATE=1
runs test_battle.py unchanged on movedev through a handle-translating harness:
57 of 58 pass, one is skipped as handle-incompatible. Baseline: make baseline
(tools/build_baseline.sh builds e2c61bd37 into build/baseline; test_m5b reads it).
Suites: production 665 (only test_no_release_dispatch failed before its allowlist
fix, passes), static 665, fixtures 198 (dynamic, daycare, dex, m3d4b3, m3d5, m5b,
m5c), other production 445, movedev 41, content tools 9, probe pass. Benchmark five
repeats 27 / 11 / 11 / 191. The full set on movedev adds 14 failures that read raw
move bytes (m5a/m5b unit tests) or exercise Tower/Factory and nested collection
with move ownership; they belong to M5d-2.

Not converted (deferred): handle persistence and ownership roots for Struggle,
Teleport, Metronome, Reminder and facility moves (M5d-2); the forget menu and
Reminder cannot list extended words (static list); Battle Tower and trainer
records still refuse extended words; storage_* NUM_ATTACKS checks; bad egg
template; link boundary. Ownership assumptions carried forward: provisional
207 of 230 bound and 18 locks; capacity is not proven until M5d-2.
Memory: production ROMX bank 127 free 2117 -> 2113; development build uses about
510 bytes more than the fixtures build.

## M5d-2 — Move ownership, collection and persistent integration

Scope: development build only (make movedev). Production moves stay static 8-bit
IDs. Production ROM differs from M5d-1 only by two removed unused root
descriptors (10 bytes of bank 75 data, free 8834 -> 8844); WRAM, HRAM, SRAM
symbols and sizes are identical in production and movedev; movedev ROM free
space is 845 bytes lower. Save format and the 320 PC slots are unchanged.

Ownership. MoveIndexRoots has 48 descriptors / 170 slots: party, OT party,
battle/enemy mons, boxes in use, Tower/Factory temps, saved/last/curr moves and
the Dratini, evolution and Reminder staging buffers. The MoveStruct roots were
removed (the struct is rebuilt from the live move) and the duplicate
wEncodedBufferMonMoves root (a union alias) was dropped. Bound limit assumed: 170
root slots plus 35 hidden references = 205 of 230 handles, so at least 25 are free
after one collection. Producers that acquire several handles first call
DynReserveMoves (count the nonzero words, at most one collection, carry if short)
and then DynAcquireMoveWord, which cannot collect, so a failure leaves nothing
half built. Both mask IE for the table call, so storage and link code run in any
interrupt state; mainline producers use the gated Mainline* variants (tests pass
ie=1). Measured peak: 24 handles reserved in one call (a full Factory team); the
largest single PC or save restore needs 4. These are derived from the inventory and
the tests, not from an instrumented run of a long play session.

Persistent adapters (handles are never stored): PC records, box and party
save, Day Care, Hall of Fame and Tower/Factory snapshots store the stable word via
MoveLiveWord and rebind on read after validating installed membership, so a bad
word fails before the first write. The Factory team and offers in SRAM now hold
one-byte static IDs (a move without one is cleared rather than leaking a handle);
loading reserves, then binds, and fails closed. The Bad Egg template acquires its
own Tackle. Tower decode refuses non-static words before any write.

Link boundary: the wire keeps the static one-byte move. DynLinkMoves converts at
the boundary (handle to static on send, static to a new handle on receive) and
rejects words above NUM_ATTACKS; handles are never transmitted.

The 14 movedev failures left by M5d-1 were classified. Two were real M5d-1 bugs
(DynLiveEqWord read the callee's bank, so FillMoves dropped 512; the egg-move list
compared static bytes); both are fixed (live_eq_word macro, DynLiveEqValue in
GetEggMove). The rest were fixtures that wrote raw bytes or ran mainline
producers with IE masked, or installed fixture words 254..257 that the tests
treated as unavailable (the tests now pass ie=1, translate moves, and use the
uninstalled word 511). The M5d-1 allowlist change is the Factory/Tower root
inventory above. The skipped battle identity test and Protect handle equivalence
now run (tools/protect_equivalence.py), and the animation palette and nested-bank
tests are deterministic.

Verification (all at the final commit unless noted):
- Clean builds of production, fixtures, static, debug and movedev, no warnings.
- Production: harness, smoke, save_reload, battle: 60 passed, 1 xfail (the
  Gauntlet EXP expected failure), 0 failed.
- Movedev, JF_MOVE_TRANSLATE=1: m3b*, m3c, m3d4*, m3d5, m4, smoke, storage_images
  635 passed, 8 skipped, 0 failed; m5a/m5b/m5c, protect equivalence,
  save_reload 63 passed, 3 skipped, 0 failed; battle/daycare/dex/dynamic/m2a/m2b/
  m3a/m3d2/m3d3/harness 162 passed, 1 xfail, 1 skipped, 0 failed, with 239 of
  those 403 not rerun at the final commit (an earlier full pass preceded the
  Factory change, which no production-reachable code touches).
- Movedev without translation: m5d1, m5d1_anim, m5d1_battle, m5d2 45 passed.
- Not rerun at the final commit: fixtures, static and debug suites, and the
  production m2a..m5c migration set; the production ROM is the M5d-1 build except
  for the 10 bytes of root data.
- Forced collection in a real path: PC read with a full table of unrooted
  handles. Allocation failure: PC read with an unusable table (Bad Egg, no partial
  moveset) and link rejects. Handle reuse: permuted handles and words
  254/255/256/257/511/512/4095 across PC, game save/reload, Factory SRAM.
- Benchmarks, five deterministic repeats: production 27 / 11 / 11 / 191 (equal to
  the baseline); movedev 27 / 13 / 13 / 198 (handle cost, reported separately).

Outstanding for M5d-3 and M8:
- Extended TM/HM/tutor/Reminder/forget identities (those lists are static), Egg
  Master (engine/events/egg_master.asm static cp), Move Deleter.
- Not tested: game-load forced collection (covered only in the PC path),
  stale-root clearing, suspended owners, pin exhaustion; a long-play peak
  measurement of bound handles.
- M8 latency work, to compare with the original pre-migration ROM: restoring
  near-instant saving, Battle Tower battle startup, Factory generation and
  exchange, ordinary battle startup and save/load with empty, partial and full PCs.
- Facilities and the Tower still refuse extended move words in their records.

## M5d-2a — Trainer and facility move identities

Movedev only; the production ROM is byte-identical to b420e0285. WRAM, HRAM, SRAM
and the save format are unchanged; movedev ROM free space is lower by the new
Factory code (checked against the map).

- Producers: trainer parties already took installed words. The Battle Tower
  decoder (load_trainer.asm) now admits any installed word through
  GetMoveWordInstalled instead of NUM_ATTACKS; Factory generation uses it. A
  refused word still fails before the first write.
- Factory persistence reuses the existing packed member form (storage_factory.asm):
  the stored move keeps its low byte in the move slot and the high nibble goes to
  the spare bytes 18/19 of the 48-byte record, so words through 4095 survive
  rental, offer, exchange, save and reload with no new bytes. Records with zero
  nibbles are the old static form, so older saves load unchanged.
  BattleFactory_MovesToStored (save) and BattleFactory_BindMemberMoves (load,
  offer copy) replace the one-byte conversion of M5d-2.
- Load order: every stored word is checked installed first
  (BattleFactory_CheckStoredMoves) before the live party is touched; carry is
  returned and propagated from LoadBattleParty, RunExchange and CommitExchange.
  Binding then reserves handles per member (at most four, one collection) and binds
  in place.
- Lock question: the 18 explicit lock entries are not what protects a team. Built
  members live in MoveIndexRoots slots (wPartyMon, wOTPartyMon, wBT_OTMon and
  temp), so a collection keeps them; members not yet bound hold raw stored bytes
  that are only conservatively marked. Reservation is per member, so the largest
  reserve is 4, not 24, and the bound limit of 205 of 230 is unchanged.
- Tests (tests/emulator/test_m5d2a.py, 16 pass): six members with words 254, 255,
  256, 257, 511, 512, 4095 and scattered handles; PP and PP Ups; order; the stored
  image after save equals the seed; save, reload and re-load on a real cartridge;
  a collection forced between member 1 and 2 of a Factory load (member 1 bound,
  member 2 raw, both survive); a six-mon Tower team and a six-mon trainer party
  built through forced collection; one-word decode and exchange copy; uninstalled
  word 258/1000/3000 leaves party, table, offers and team unchanged.
- Blocker: none. A load that exhausts handles after the preflight (not reachable
  within the 205 bound) still fails closed with an empty party, as before.
- Not done (later): tutors, Reminder, forget, Move Deleter, TM/HM, Egg Master.

## M5d-2b — Extended move teaching and menus

Movedev only (all code under IF DEF(DYNAMIC_MOVES)); production ROM unchanged
(sha256 8381055e...). No new WRAM, HRAM or SRAM, same save format.

- TM/HM: CanLearnTMHMLive/GetTMHMWord read the TM's stable word; pack rows, details
  and descriptions show the word's name, power, accuracy, PP and text. A handle is
  acquired only after the player confirms, so declining or failing keeps everything.
- Tutors: MoveTutorWord takes a word; script tutors still pass static bytes.
- Reminder/Egg Master: lists hold 1-based learnset/egg ordinals (cap 52, wd002), the
  word is read from ROM on demand; order, dedupe and scrolling are unchanged.
- Replace/forget menu, Deleter and the move-details renderer use word readers; PP
  and PP Ups are untouched. Acquisition failure leaves moves, items and money alone.
- Tests: tests/emulator/test_m5d2b.py (51). Regressions: m5d1, m5d1_battle, m5d2,
  m5d2a subsets pass; test_m5d1 Reminder test now resolves ordinals.
- Limitation: icons for extended moves fall back to static ID 0.
- Found: the move-details A-button test used `bit MASK` (pre-existing production bug);
  fixed dev-only, recommend a separate production fix.
- Carry to M5d-2c: Factory post-validation binding-failure rollback.

## M5d-2c — Move ownership and rollback

Movedev only; production ROM unchanged (sha256 8381055e...). No WRAM, HRAM, SRAM
or save-format change. Movedev ROM +47 bytes (BattleFactory_ReserveStoredMoves).

- Factory rollback: a team load (LoadTeam, LoadOffers, LoadBattleParty) now checks
  every stored word is installed and reserves a handle for every stored word of the
  whole team (at most 24, one collection) before the first write. The per-member
  binding afterwards cannot fail, so a refusal leaves the party, table, rentals,
  offers and SRAM exactly as they were. Previously a late binding failure emptied
  the party. The single-offer copy already failed before publishing.
- Handle bound, reconciled: MoveIndexRoots is 48 descriptors / 170 slots, but only
  166 distinct addresses (two union aliases appear twice). A collection also marks
  the 18 locks and 16 recent entries (34 bytes at the end of the table page; the
  entry cache is not scanned). So at most 166 + 34 = 200 handles survive a
  collection, leaving 30 free. The earlier "+1 pending" is not additional: a result
  not yet rooted is freed by the next collection by contract, so it is the handle
  being requested, not a retained one. Old figure 170 + 35 = 205 (25 free) was a safe
  over-count; the proven margin is 30. A 24-word reserve fits with 6 to spare, 31
  fails. Peak measured: 200 reachable + 24 distinct new words = 224 bound handles
  (test), and a team of repeated words binds fewer, since a word has one handle.
- Tests (test_m5d2c.py, 12): root count/aliases; collection keeps exactly roots,
  locks and recents; stale roots and unrooted handles freed and reused with the new
  word; lock position 18 rejected; Factory load at the peak; reserve refusal keeps
  party, table, SRAM and a retry succeeds (LoadOffers, LoadTeam, offer copy); game
  load with a full table collects and restores moves; battle turns with witnesses in
  every single-move root (Magic Bounce, Disable, switch-in saved moves, MSim saved
  structs) survive a real in-turn collection (forced Struggle, Metronome, and
  Struggle after Transform). Choice lock and Encore use the encore substatus and
  wLastPlayerMove, both rooted. The m5d2a collection test now expects one collection
  before the party is touched.
- M5d-1 allowlist: since M5d-1 the only inventory change is dropping the
  wPlayerMoveStruct and wEnemyMoveStruct roots (172 to 170 slots). Byte 0 is the data
  record's static animation id (written by GetMoveData or zeroed), never a handle;
  a test checks it. The test_m5a bound assertion now counts 205 and was not weakened
  (it is superseded by the 200/30 figures above).
- Animation palette and nested-bank tests (test_m5d1_anim.py, 14) pass when run
  alone. Overlapping pytest runs stalled or flaked them (timing), so run them
  serially.
- Not proven: completeness of the root inventory for handles held only in a register
  or stack across an allocating call (callers must root results before the next
  call); species acquisition failure in the Factory load still empties the party
  (separate table, 100 handles, not reachable within its bound); moves have no pins
  (only locks), so pin exhaustion is species-only and covered by M3d tests.

## M5d-2d — Ownership closure and final verification

Movedev only; production ROM unchanged (sha256 8381055e...). No WRAM, HRAM, SRAM or
save-format change. Movedev ROM is full size (2 MiB); Factory species acquisition
added a small routine to BattleFactory_LoadParty.

- Safety correction: in the move-handle build, Factory team loading now acquires species
  handles for the stored team (after the whole-team move reservation) before the party is
  touched. If any member lacks a handle the original species list is restored and the
  load returns with carry set, so the party, rentals, offers and committed storage are
  unchanged. Failure before restoration (uninstalled word) and during it (any member)
  are both tested for LoadTeam, LoadOffers and LoadBattleParty. The species phase uses
  only the species table, so it cannot collect moves or disturb the reservation.
- Reservation protection: tests show no collection and an unchanged move table between
  reserving and binding, and an exact-fit 206-handle reservation succeeds.
- Register and stack references: inspection found no handle held across an allocating call
  without a root or lock; no code change needed.
- Capacity: 166 distinct root addresses + 18 locks + 16 recents = 200 retained, 30 free;
  a 24-word reserve fits with 6 spare; peak 224 bound with 24 distinct new words.
  Lock exhaustion: 18 locks held, the 19th is refused safely.
- Dev-only test expectations updated (test_m5b, test_dynamic) for intended M5d-2b and
  M5d-2d behaviour; no assertion weakened.
- Results (serial, resumable, ROM/test dependencies unchanged within a run):
  production 915 passed / 1 xfailed / 195 skipped / 1 failed / 0 not run (1112); the one
  failure is the rgbasm PATH artefact and passes with rgbds on PATH. Fixtures 167 / 0 / 1 /
  0 / 0 (168). Static 567 / 1 / 99 / 0 / 0 (667). Movedev 128 / 0 / 0 / 0 / 0 (128).
  Movedev with move translation 1086 passed / 1 xfailed / 26 skipped / 0 failed / 0 not
  run (1114; the one test_dynamic failure was fixed and its Factory tests re-run: 5 pass).
  Tools tests 9 pass. The Gauntlet EXP xfail is preserved.
- Animation file (14): 12 pass in one process; 4095-SHADOW_BALL and the palette test fail
  only after earlier animation tests in the same process, and both pass when run alone
  (2 passed). The same order-dependent failure reproduces on the 6a53700e4 ROM, so it
  predates M5d-2c and 2d; cause not found (likely emulator state carried between tests).
  Not counted as a pass for the full run.
- Benchmarks, five identical repeats each: production 27/11/11/191 and movedev
  27/13/13/198 frames. Measured on the d4885710f ROMs; 2d changes only the Factory load
  path, which these scenarios do not execute.
- Remaining: production Factory species failure still empties the party (static build,
  unchanged; fix separately); animation order dependence above.

## M5d-3 — Dynamic moves active in production

- Builds: the normal and debug builds assemble with DYNAMIC_MOVES. `make staticmoves`
  builds the former production (dynamic species, static move bytes); its sha256 is
  8381055e..., identical to the approved pre-activation ROM. Fixtures and movedev keep the
  synthetic extended words (254..260 species and moves, words up to 4095); production has
  the 253-move roster only and refuses every other word. Changing a build's flags does not
  rebuild its objects: delete the build's .o files (or `make clean`) after such a change.
- Factory: the whole-team move reservation, species acquisition before the first write and
  full rollback are active in production (test_m5d2c runs there with roster words).
- Saves: test_m5d3 writes a save with the pre-activation ROM (party moves above 100, PP and
  PP Ups) and loads it in production: move identities, PP and PP Ups are unchanged.
  Storage record round trips and the existing storage-image suite pass.
- Animation tests: not gameplay. The wild encounter followed the wall clock; at some times
  the enemy was Normal-type and Shadow Ball had no effect, so no animation played. The tests
  now lock the RTC, set the enemy type, and compare with the static-move baseline; the
  palette test allows idle holds over 100 frames to differ by up to 3 frames (one-frame
  skew between builds) and keeps every distinct palette state, its order and every short
  run exact. Harness: move translation is per game and on by default for the product build
  (RAW_MOVES modules opt out); fixture-only expectations use HAS_FIXTURES.
- Results (passed / xfailed / skipped / failed / not run): production 916 / 1 / 195 / 0 / 0
  of 1112; production handle suites (m5d*, m5d3) 67 / 0 / 65 / 0 / 0 of 132 (the skips are
  extended-word cases that run on movedev); movedev handle suites 128 / 0 / 4 / 0 / 0 of 132
  (the 4 skips are production-only); movedev with move translation 1087 / 1 / 26 / 0 / 0 of
  1114; fixtures 167 / 0 / 1 / 0 / 0 and static 567 / 1 / 99 / 0 / 0 of 667 (ROMs byte-identical
  to the earlier runs); tools tests 9; probe passes on production and debug. Animation: 14 of
  14 on movedev (two serial processes, including the previously failing order), 11 pass and
  3 fixture-only skip on production. The Gauntlet EXP xfail is preserved.
- Benchmarks (five identical repeats; overworld step, battle turn start, trainer AI, Protect):
  production 27/13/13/199; static-move baseline 27/11/11/191; movedev 27/13/13/198.
- Memory: ROM free space 490440 -> 488229 bytes (-2211); ROM0 +7 bytes; WRAM, HRAM, SRAM
  section sizes unchanged; 2 MiB ROM, 32 KiB SRAM, 230 handles, 8-bit items unchanged.
- Limitations: the four edited migration files (m3a, m3d3, m3b_evolutions, m3b_facilities)
  were not re-run on the static ROM; their edits do not change what runs on it. Production
  Factory species failure in the static-ID build still empties the party (unchanged). The
  animation tests run in two serial processes because a single run exceeds the tool's time
  limit. The 4095 word is exercised on movedev only, since production installs no word
  above 253.

## Save failure after the debug radio gift

Symptom: "Couldn't save! Nothing changed." after taking the Pokemon from the player's room.
Reproduced through the real route on the debug ROM (new game, first save before any Pokemon
succeeds, face the radio at (3,2)/(3,1), press A, Start > Save): `StorageProdSaveFull` ->
`StorageSaveBody` -> capture refuses, `StorageAbortTransaction` restores the committed pair.
Root cause: `PlayersHouseRadioScript` (`_DEBUG` only) followed `givepoke MAGIKARP, 49` with four
`loadmem wPartyMon1Moves+n, <static ID>`. Live move bytes are handles in the move-handle builds,
so the party held raw static IDs (`fd cb 78 3d`) that were unbound handles, and PP stayed the
old moves' values (0 for the new set). The save correctly rejects an unresolvable move handle.
Fix: `DebugSetFirstMonMoves` (same file) acquires each static move with `static_move_to_live`,
storing it into the rooted party slot before the next acquisition, then sets PP from the move
records. Validation, save format, parity, recovery and the 320 PC slots are untouched.
Other gifts: this was the only `loadmem` of a move or species byte in maps/ and engine/; every
`givepoke`, `giveegg` and the debug battle objects go through the handle producers. The repo has
no production bookshelf gift: bookshelves in this tree are text-only. The production ROM was
checked separately with the real route (starter save, save after capture) and did not fail,
and its code is unchanged.
Test: tests/emulator/test_debug_gift_save.py (first save before any Pokemon, radio gift, save,
repeated save, cold reload; species word, moves, PP and level compared). Verified: that test on the
debug ROM; test_save_reload and test_m3d4b2 on production (3 passed); storage images 297 passed.
M6a work (icons, test_m6a.py, validator move checks) is kept in a git stash, not committed.

## M6a - Extended move data, icons, validator and build flags

- Icons: move icon, type icon and contact icon routines take the stable word (HL) and look it
  up without allocating, so words above the roster (254, 255, 256, 257, 511, 512, 4095) no
  longer fall back to static ID 0. Callers in mon_menu, move_details_menu, core3 and move_info
  pass the word. Roster icons and rendering are unchanged.
- Tests: tests/emulator/test_m6a.py (23, movedev build): full-word readers, membership,
  names, descriptions, attributes, animation dispatch, same-low-byte separation, rejects of
  holes, 0, $ffff and values above 4095, icons for extended words. The four static migration
  files had passed (113) before this work and were not rerun.
- Capture saves (production, real route): tests/emulator/test_capture_save.py saves at the
  start, catches four wild Pokemon on Route 1 with thrown balls, saves after each (the fourth
  goes to the PC with a full party), saves again, cold reloads through Continue and compares
  party species words, moves, PP and the box. Passes; the production starter and capture saves
  never failed. The only reproduced save failure remains the debug radio fix above.
- Validator (tools/content_tools.py): checks move constants, ROM records, names, descriptions,
  animations, learnsets, egg moves, evolution moves, item TM/HM moves, tower and trainer
  moves. Operands may be constants, decimals or $hex; 0, $ffff/-1, values above 4095, holes
  and malformed text are rejected. Lines inside IF DEF(SPECIES_FIXTURES) are skipped in the
  production run and checked against the installed extended words when --extended-moves is
  given, so fixture-only words no longer fail production validation while a bad word outside
  those blocks fails in both modes. Description counting stops at assert_table_length (the
  rest only pads the table). 7 new tests in tools/test_content_tools.py (16 pass).
- Build flags (was scheduled for M7): each build has a stamp in .build-flags/ holding its
  assembler flags (the shared flags, DEBUG=1 and its -D options). A stamp is rewritten only if
  the text changes, and the build's objects depend on it. Verified: a no-op make rebuilds 0
  objects, DEBUG=1 rebuilds the static build's 18 objects and returning rebuilds them again;
  the six builds (product, debug, fixtures, static, movedev, staticmoves) rebuilt together from
  the stamps with correct symbols (DebugSetFirstMonMoves only in debug, DynStaticMoveToLive only
  in the move-handle builds). `make clean` also removes .build-flags. This supersedes the
  "delete the .o files" note in M5d-3.
- Verified: test_m6a 23 (movedev), test_m5d2b 11 (production) and 51 (movedev), test_m3a 45
  (static), test_capture_save, test_debug_gift_save, validator CLI in both modes.
- Not changed: save format, integrity, recovery, 320 PC slots, 2 MiB ROM, 32 KiB SRAM, roster
  order, 512 species indexes, 4095 move indexes, 100 species and 230 move handles, 8-bit items.
- Deferred: menu capacity (M6b), tutor script operands (M7), performance (M8).

## M6b - Menu capacity and extended move gameplay (done, awaiting review)

- Move Reminder / Egg Master capacity: the 52-entry byte list is replaced by a streamed
  list. wd002 holds the offered count, the source kind and a 32-byte bitmap of the offered
  source entries; the scrolling menu has a new SCROLLINGMENU_ITEMS_RANK format whose item N
  is N, and the word of item N is read from ROM when shown or chosen. Capacity is 250
  source entries (250 offered moves); a longer source is refused whole, never cut, and the
  validator rejects one. No WRAM added (34 of the existing 54 wd002 bytes), no save change.

- Egg inheritance fix: under DYNAMIC_MOVES the level-up and TM branches of the inheritance
  scan in engine/pokemon/breeding.asm compared low bytes only, so an extended word could
  not be inherited. Level-up now matches any word (any listed move is inherited) and the TM
  branch asks CanLearnTMHMLive about the full word. The static path is unchanged.
- Gameplay coverage (tests/emulator/test_m6b.py, movedev fixtures 254, 255, 256, 257, 511,
  512, 4095): battle execution for player and enemy, same-low-byte pairs in one battle,
  trainer AI PP choice, AI skipping a disabled move, a disabled move refused for the player
  while its neighbour works, Rare Candy learn and forget, Elixer and Max Elixer PP restore,
  egg inheritance separation, a TM word with a known same-low-byte move, and handle reuse
  after forced collection through the Reminder.
- Measured: no WRAM change; movedev ROMX +78 bytes for the streamed list.
- Remaining notes: the Reminder list build is O(n squared) (about 270 frames at 250 entries,
  left for M8); fixtures use only EFFECT_NORMAL_HIT, so custom effects are not covered by
  extended words; enemy PP decrement is not asserted; the AI simulation can pick a disabled
  move when matchups favour it (seen with fixtures, not checked on the static baseline);
  tutor script operands stay with M7; m5b and m5d1 baseline tests need `make baseline`.
- Next task: M6b-R (below), then stop for review before M6c.

## M6b-R - Corrective checkpoint on M6b (done, awaiting review)

1. AI and the disabled move. Not a migration regression, and not a bug reachable in play.
   The M6b test wrote an inconsistent state: wEnemyDisabledMove set but wEnemyDisableCount
   with a zero slot nibble. The AI marks a disabled slot in two places, wEnemyDisabledMove
   (engine/battle/ai/move.asm, which scores it 80) and the slot nibble of wEnemyDisableCount
   (EnemyMoveSlotUnusable in immune_moves.asm, which scores it $ff after every layer). The
   Disable move always sets both. With only the first set, the static build and the
   production build pick the disabled move in exactly the same five pairs of real moves
   (EMBER, WATER_GUN, SURF, FLAMETHROWER or TACKLE disabled beside THUNDERBOLT), and the
   fixtures did the same for words 255 and 511. With a consistent state (count 0x15 or 0x25)
   no build ever picks it: 4 real pairs on static and production, 4 extended pairs on both
   slots and classes 1 and 5 on movedev. Both the old and the new AI code are unchanged by
   the migration. Pre-existing note, not fixed: the two markers are independent, so a state
   that sets only one (nothing in the game does) lets the later scoring layers undo the
   first marker's score of 80.
2. Enemy PP. The enemy pays for the slot in wCurEnemyMoveNum from wEnemyMonPP and then from
   the wild copy (wWildMonPP) or the trainer party copy. Tested for same-low-byte pairs
   (256/512, 255/511, 4095/257) and for effect words beside TACKLE, in both slots: only the
   used slot drops, in both copies. The trainer-party copy cannot be asserted in the harness,
   which fakes a trainer by setting wBattleMode over a wild battle: the enemy's PP is not
   paid there on the static build either (checked), so only the wild copy is asserted.
3. Effect fixtures (movedev only, never in production): words $09de, $0ade, $0bde, $0cde and
   $0dde, all sharing the low byte $de with TACKLE, with the records of SING (sleep, 100%
   accuracy), SWORDS_DANCE (attack +2), RECOVER (heal), QUICK_ATTACK (priority 40) and
   DRAGON_DANCE (Johto Frontier effect), named FIXSLEEP, FIXATKUP, FIXHEAL, FIXPRIORITY and
   FIXDANCE. The earlier seven fixtures are untouched. Production ROM is byte identical
   (md5 b8c7dbac...). Verified for the player and for the enemy: the move struct's effect,
   sleep on the target, attack +2, attack and speed +1, half HP restored, own PP paid. Priority
   is verified by turn order for both sides against a normal-hit extended word with similar
   power. A battle with TACKLE, FIXATKUP and FIXDANCE in one move list runs each word's own
   effect. AI: for each effect the choices (6 situations, classes 1 and 5, both slots)
   equal those of the real move on the static, production and movedev builds. Equal scores
   are broken by the random seed, so those cases are only required to be a fixed slot.
4. Breeding fix on the builds without extended words: test_egg_inherits_every_tm_and_hm_the_
   species_can_learn_from_a_parent passes on static, staticmoves and production; the level-up
   inheritance, TM/HM compatibility and Reminder and Egg Master tests of M5b and M5d1 pass on
   production and staticmoves, and test_daycare passes on production and static.
5. Reminder construction benchmark (frames from the call to the return of
   GetRemindableMoves, no extended words; the same with six extended words on movedev):
   25 offered moves 4 frames, 50: 13, 100: 45, 150: 98, 250: 264 (production 262 for 249
   offered). It grows with the square of the list. Outstanding for M8 (not optimised now).
- Tests: tests/emulator/test_m6br.py (35 tests); regressions run: movedev test_m5a, m5c,
  m5d1, m5d2a, m5d2b, m6a and m5b (with JF_MOVE_TRANSLATE=1, as m5b expects); storage suites
  were not repeated.
- Note for tests: test_m5b needs JF_MOVE_TRANSLATE=1 on the movedev build.
- Remaining: tutor script operands (M7); Reminder list build speed (M8); the trainer-party
  copy of enemy PP needs a real trainer battle (M6c).
- Next task: stop for review, then M6c.

## M6c - Persistence and integrated acceptance (done, awaiting review)

No engine change was needed. All findings below are test results; the only code touched is test code.

1. Real trainer battle PP (task 3). tests/emulator/test_m6c.py queues the script a trainer's sight
   line runs (loadtrainer, startbattle, reloadmapafterbattle) through the map re-entry queue, so
   the engine starts a real battle (wBattleMode 2) against Whitney's Skarmory; no simulated
   trainer mode. Static, staticmoves, fixtures and production all pay only the used slot, in
   wEnemyMonPP and in the trainer party copy (wOTPartyMon1PP), identically. On movedev two
   extended move sets (256, 512, 255, 511 and 4095, 257, 511, 255) pay the used slot in both
   copies and keep their words. Static and dynamic behaviour is the same, so nothing was changed.
2. 320-slot PC (task 4). On movedev the PC holds empty, partial (every third slot, both ends) and
   completely filled (16 boxes of 20) contents of 12 species words (256, 512, 254, 331, 1, 100,
   257, 25, 151, 255, 260, 7) and six move sets (extended, 4095, same-low-byte pairs, ordinary).
   Every record is written with StoreBufferMonInBox through one reused handle, so handle reuse is
   exercised for each slot; trainer IDs run past 255. After the writes all slots are read with
   GetStorageBoxMon (word, four move words, ID, level), then StorageProdSaveFull runs twice
   (Start menu's save), then a new Game on the exported cartridge enters through Continue and every
   slot is read again. All three scenarios are identical before the save, after the repeat save
   and after the cold reload; no slot is a Bad Egg, none missing, none truncated.
3. Integrated character (task 1). One test: a Day Care with a Ditto and a species-512 mother, a
   party member of word 331 with moves 256, 512, 255, 511 on reused handles, deposit into box 3
   and withdrawal through SwapStorageBoxSlots (identity equal both ways, box slot empty again),
   a bred egg (word 8, basic form of the 512 line) taken into the party, two saves and a cold
   reload through Continue: party words, moves, IDs, experience, levels and the Day Care words
   are unchanged. Evolution (8, 331, 512) and level-up learning are not repeated here; they run
   in test_m3d4b1, test_m3b_evolutions, test_m5b and test_m6b on the same builds, listed below.
4. Persistence under stress (task 2) uses the existing infrastructure only: test_storage_images
   (297), test_m3d5 power cuts and rollback (16), test_m3d4b2 and b3 (2 and 5), and the M5d-2c
   forced-collection and handle-pressure suite (production 29 passed 1 skipped, movedev 30).
   No gap found, so no new storage tests were added.
5. Test gating fix (test code only). test_m6br.py selected the extended-word fixtures with
   HAS_FIXTURES alone, so on the fixtures build (dynamic species, static moves) the AI
   comparison asked for words that build does not have and failed 4 of 35. It now uses
   EXT = HAS_FIXTURES and HAS_MOVES; the fixtures build passes 7 and skips 28 like static and
   staticmoves. Not a migration regression.

Results (all runs complete; each pytest file run to its end, long files split by test id):
- test_m6b.py: movedev 55 passed; production, static, staticmoves and fixtures 55 skipped
  (the file needs the extended words, one production test passes: 1 passed, 54 skipped).
- test_m6br.py: movedev 33 passed, 2 skipped; production, staticmoves, static and fixtures
  7 passed, 28 skipped.
- test_m6c.py: movedev 7 passed (run without JF_MOVE_TRANSLATE; translation hides the handles
  the trainer test reads); production, static, staticmoves and fixtures 1 passed, 6 skipped.
- Production: test_storage_images 297; m3d5 16; m3d4b2 2; m3d4b3 5; m5d1 11 and 5 skipped; m5d1_anim
  11 and 3 skipped; m5d1_battle 3; m5d2 6 and 6 skipped; m5d2a 3 and 13 skipped; m5d2b 11 and 40
  skipped; m5d2c 29 and 1 skipped; m5d3 4; m2a 14 and 1 skipped; m2b 23; m3a 45; m3b wild 11,
  trainers 6, facilities 14, evolutions 5, gifts 7, remaining 8; m3c 86; m3d2 65; m3d3 45 and 4
  skipped; m3d4a 30 and 2 skipped; m3d4ar 41 and 5 skipped; m3d4b1 59 and 1 skipped; m4 49
  skipped; m5a 10 and 24 skipped; m5b 17 and 4 skipped; m5c 8 and 1 skipped; test_battle 57
  passed, 1 xfailed; harness, smoke, save_reload, capture_save, debug_gift_save 1 each; daycare
  15 and 10 skipped; probe OK; tools/test_content_tools.py 9 tests OK.
- Movedev (JF_MOVE_TRANSLATE=1 for the static-written suites): m5a 34; m5b 18 and 3 skipped; m5c 9;
  daycare 27; m3d4b1 59 and 1 skipped; m3b_evolutions 5; m3d4b2 2; m3d4b3 5; m3d2 65; m3c 86;
  m3d4ar 41 and 5 skipped; m3d4a 30 and 2 skipped; m3d3 45 and 4 skipped; save_reload, capture_save and
  smoke 1 each. Without translation, as the Makefile runs them: m5d1 16, m5d1_battle 3, m5d2 12,
  m5d1_anim 14 (run in three chunks by test id), m5d2a 16, m5d2b 51, m5d2c 30, m5d3 4 skipped.
- Other builds: static smoke, save_reload 1 each, daycare 13 and 12 skipped, m3d4b1 60, m5c 8 and
  1 skipped; staticmoves smoke, save_reload 1 each, daycare 15 and 10 skipped, m3d4b1 59 and
  1 skipped, m5c 8 and 1 skipped, m5b 17 and 4 skipped; fixtures smoke, save_reload 1 each, daycare
  27, m3d4b1 59 and 1 skipped, m5c 9.
- No failures remain. Two transient failures were environment, not code: test_m5b needs rgbasm
  on PATH, and the suites above need JF_MOVE_TRANSLATE only where noted.

Memory and capacity (clean builds of all six variants reproduce the same maps; production md5
b8c7dbac...): ROM 2 MiB, header bytes ROM size $06 and RAM size $03 (32 KiB SRAM) on every
build. ROM bytes free: production 455369, static 461003, staticmoves 457635, fixtures 456369,
movedev 454106, debug 453810. Free RAM is the same on every variant: ROM0 68 (static 43,
staticmoves and fixtures 75, debug 60), WRAM0 26, WRAMX1 8, WRAMX2 2, WRAMX5 34, WRAMX3, 4, 6 and
7 and HRAM 0, SRAM0 6, SRAM1 100, SRAM2 14, SRAM3 14 bytes. Capacities held and exercised:
512 species indexes and 4095 move indexes (boundary words 511, 512, 4095), the 100-entry
species and 230-entry move handle tables (200 and 460 bytes at $d302 and $d402), 320 PC slots
(tested full above), 8-bit items.
Performance (frames: overworld step, battle turn start, trainer AI decision, Protect execution;
tools/benchmark.py, 3 repeats, identical across repeats): production 27 / 13 / 13 / 199;
movedev 27 / 13 / 13 / 198; staticmoves 27 / 11 / 11 / 191. Unchanged from M6b-R; not optimised.
The Reminder build times of M6b-R are unchanged because no engine code changed.

- Remaining: tutor script operands and the integration audit (M7); Reminder, saving, battle AI and
  facility performance (M8). Pre-existing: AI disabled-move markers (see M6b-R).
- Next task: stop for review, then M7.

## M7 - Integration audit (done, awaiting review)

Commits after 7c2c219d5: 91fc77f83, 51464b3d5, c78f86b10, 2b72fa6d5, 4be246d65, 29db94c2f, fa5d8a4a2,
75162c114, 52e38c24f, b68b64214, b541e1480.

1. Tutor script operands. New script command `tutormove <word>` (macros/scripts/events.asm,
   Script_tutormove in engine/overworld/scripting.asm) carries a 16-bit stable move word. The macro
   asserts 1..MOVE_WORD_MAX on DYNAMIC_MOVES builds and 1..NUM_ATTACKS on static-move builds. It enters
   MoveTutorWord on handle builds and MoveTutor (now exported) with wScriptVar on static builds, so
   compatibility, payment, cancellation and replacement are the old code. The Blackthorn (3),
   Goldenrod (3) and Ecruteak (1) tutors use it instead of `setval` + `special MoveTutor`. The specials
   MoveTutor and MoveTutor2 stay (save compatibility; Battle Plaza still enters through MoveTutor2).
2. Identity defects found, each shown failing before the fix:
   - Battle Plaza tutor menu showed a static move ID to GetMoveName (a live-handle reader): wrong
     names for unlocked rows. Now GetStaticMoveName.
   - LearnEvolutionMove indexed EvolutionMoves (one row per static species) with the live species
     handle. Now live_to_static first. The table is all NO_MOVE today, so latent.
   - Static-move build (DYNAMIC_SPECIES only): GetRemindableEggMoves indexed EggMovePointers with the
     live species handle. Now converted; test_m5b's static-move egg test now writes handles.
   - AI compared live move bytes with static move constants without cp_move (seven sites: STRUGGLE
     in core2, SLEEP_TALK in drain_moves, PURSUIT in sim_moves, PROTECT/KINGS_SHIELD/DIG/FLY in
     ai_smart, SUBSTITUTE/PROTECT in ai_smart_switch). On handle builds these never matched. Now
     cp_move. One `jr` in ai_smart_switch went out of reach and is a `jmp` on DYNAMIC_MOVES builds.
     The Pursuit site has no direct unit test (its preconditions need a full switch simulation);
     it is the same cp_move form as the tested sites.
3. Audited and left unchanged (legitimate static references): `cp EGG`, `cp UNOWN` inside species
   readers, IsAPokemon, master-ball and legendary AI lists (live_to_static), Pokedex pages (static
   IDs), move-struct MOVE_ANIM compares, MetronomeExcepts, NonContactMoves, Battle Plaza unlock
   tables, _FindPartyMonThatSpecies, CheckOwnMonAnywhere, the wild Unown check, CheckPartyMove,
   CheckMonKnowsMove, AI_HasUsableMove (all use cp_move_b/cp_move_d with a static argument), and the
   Battle Tower/Factory/Hall/Grand Gauntlet snapshots, gifts, Pokedex and scripted-battle code, which
   existing suites cover (m3b facilities/gifts/trainers, m5d2a, m6b, m6br, m3d4b1). No new gap was
   found there, so no extra tests were added for them.
4. Build flags. The six per-build flag sets are now defined once (`flags_*` variables) and used by
   both the target-specific RGBASMFLAGS lines and the flag stamps. Stamp files are byte-identical to
   before, a no-op `make` rebuilds nothing, and DEBUG=1 versus normal rebuilds the object each time
   the flags change.
5. Validator. `tools/content_tools.py validate` now checks every `tutormove` operand under maps/
   (constants, decimals, $hex, and the MTnn_MOVE aliases from add_mt) against the installed words.
   Existing coverage (learnsets, evolution moves, egg lists with $ffff terminators and 250-entry
   limits, TM/HM/tutor items, Battle Tower and trainer moves, table lengths, 0..4095 bounds) was
   reviewed and has no 8-bit truncation. tools/test_content_tools.py: 18 tests OK.
6. Limitation (by design). The Battle Plaza tutor list stays a byte list of static move IDs
   (`db MOVE, cost`); an extended word there would be a loud assembler error, not a silent
   truncation. Extended tutors use `tutormove`.
7. Test infrastructure. tests/emulator/test_m7.py (18 tests: 12 on production, 18 on movedev) covers
   tutormove with extended and static words, cancel, incompatible and uninstalled words, a known word,
   the real Blackthorn, Ecruteak scripts (coins charged only on teaching), the Plaza menu names, the
   evolution table and the AI cases. Builds without move handles run the same tests with raw bytes.

Results: test_m7 production 12 passed 6 skipped, movedev 18, static 6 and 12 skipped, fixtures and
staticmoves 7 and 11 skipped. Regression re-runs on the touched areas: production m6br 7 and 28
skipped, m5d1_battle 3, m6b 1 and 54 skipped, m5d2b 11 and 40 skipped, m6c 1 and 6 skipped, test_battle
57 passed 1 xfailed; movedev m6br 33 and 2 skipped, m6b 55, m5d2b 51 (translated); staticmoves m5b 17
and 4 skipped, m6br 7 and 28 skipped; static m5b 14 and 7 skipped; fixtures m3d4b1 59 and 1 skipped,
daycare 27. The M6c storage suites were not repeated (no storage code changed).

Memory: production ROM free 488143 -> 488083 bytes (-60, same free_space.awk on 7c2c219d5 and now);
all RAM free figures unchanged; benchmark 27 / 13 / 13 / 199 frames (unchanged). ROM remains 2 MiB;
512 species indexes, 4095 move indexes, 100 species and 230 move handles, 8-bit items and 320 PC
slots are retained.

Pre-existing issues (not migration regressions): none found beyond the defects above, which the
migration introduced or exposed. The Move Reminder list quadratic cost from M6b-R stays for M8.

## M8a-1 - Baseline and PC checksum optimisation (done, awaiting review)

Checkpoint commits: `35e1823b9` (benchmark script) and `fa84e7a80` (checksum optimisation and oracle
tests) on `codex/16bit-migration` over `95701b9d5` (`[bugfix] pokedex fixes`). M0-M7 remain approved
at `2876c9e5e`.

1. Pokédex bugfix verification (`95701b9d5`): rebuilt `johtofrontier.gbc` cleanly and ran
   `tests/emulator/test_m3c.py` and `tests/emulator/test_dex_flags.py` — 114 passed, 1 skipped.
2. Reproducible save/load benchmark (`tools/benchmark_storage.py`): measures empty (0), partial
   (160, evenly split across both pools) and full (320) PCs on the production ROM at CGB double
   speed (`rKEY1 = $80`, 140,448 T-cycles/frame). Distinguishes internal routine latency
   (`StorageProdSaveFull`, `StorageProdSaveOptions`, `StorageProdPreview`, `StorageProdLoad`) from
   player-facing live overworld latency (`SaveGameData` / `SavedTheGame` via Start -> Save with
   interrupts active, and `TryLoadSaveData` / `TryLoadSaveFile` via Continue).
3. `PackedPC_Checksum` optimisation (`engine/pc/packed_codec.asm`): replaced the per-byte weight
   loop / 6-bit shift-add multiply with a mathematically equivalent reverse running sum iterating
   bytes 46..30 (masked `$7f`), adding the running sum `BC` once for skipped weight 31, then bytes
   29..0 (unmasked), with `HL = T` (seed 127), `BC = R` (max 9,809), `DE = ptr`. Exact mod-65536
   equivalence, read-only contract, `HL` preservation, 4-byte stack use (down from 6), no `di`/`ei`,
   and no WRAM/HRAM/SRAM additions.
   - Single-record micro-benchmark (16 varied records, double speed): **18,460 -> 2,764 T-cycles**
     (691 M-cycles, **6.68× faster**, -85.0%).
4. Production save/load timings (frames at CGB double speed; `cycles` in parentheses for full PC):
   - Empty PC (0 slots): first save `68 -> 68`, unchanged `102 -> 102`, post-PC-edit `103 -> 103`,
     scoped commit (`StorageProdSaveOptions`) `95 -> 95`, player `SaveGameData` `116 -> 115`
     (`SavedTheGame` incl. text/SFX `174 -> 174`), cold load preview `36 -> 35`, full load `82 -> 82`.
   - Partial PC (160 slots): first save `167 -> 131` (-36f), unchanged `300 -> 228` (-72f),
     post-PC-edit `300 -> 228` (-72f), scoped commit `292 -> 220` (-72f), player `SaveGameData`
     `335 -> 255` (-80f; `SavedTheGame` `394 -> 314`), cold load preview `142 -> 103` (-39f),
     full load `197 -> 156` (-41f).
   - Full PC (320 slots):
     - First save (`StorageProdSaveFull`): **267 -> 195f** (37.55M -> 27.50M cyc, -72f / -27.0%)
     - Unchanged save (`StorageProdSaveFull`): **498 -> 355f** (70.03M -> 49.94M cyc, -143f / -28.7%)
     - Post-PC-edit save (`StorageProdSaveFull`): **498 -> 355f** (70.04M -> 49.95M cyc, -143f / -28.7%)
     - Scoped commit (`StorageProdSaveOptions`): **490 -> 347f** (68.86M -> 48.77M cyc, -143f / -29.2%)
     - Player-facing `SaveGameData` (VBlank/audio active): **557 -> 397f** (-160f / -28.7%);
       `SavedTheGame` (incl. ~58f text/SFX): **615 -> 455f** (-160f / -26.0%)
     - Cold load preview (`TryLoadSaveData` / `StorageProdPreview`): **249 -> 171f** (-78f / -31.3%)
     - Cold load full (`TryLoadSaveFile` / `StorageProdLoad`): **312 -> 230f** (-82f / -26.3%)
5. Checksum equivalence & storage verification:
   - Added `test_checksum_running_sum_oracle_boundaries_and_weights` in `tests/emulator/test_m3d2.py`
     testing `PackedPC_Checksum` directly against the independent host oracle across all 47 byte
     positions/weights (1..30, 32..48, skipped 31) with `{0x01, 0x7f, 0x80, 0xff}` impulses, bit-7
     text masking, all-0x00/0x7f/0x80/0xff, 16-bit wraparound boundaries and 64 random records.
   - Passed: `test_m3d2.py` (66), `test_save_reload.py` (1), `test_capture_save.py` (1),
     `test_m3d5.py` (16, including 8 power-cut recovery points) = **84 passed**;
     `test_storage_images.py` (rebuilt `tests/storage/storage.gbc`, zero warnings) = **297 passed**.
6. Memory and limits: production ROM free space `488,076 -> 488,056` bytes (-20 bytes ROMX); ROM0
   (68), WRAM0 (26), WRAMX1 (8), WRAMX2 (2), WRAMX5 (34), WRAMX3/4/6/7 (0), HRAM (0), SRAM0..3
   (6/100/14/14) all unchanged. All capacities, 2 MiB MBC3 ROM, 32 KiB SRAM, 320 PC slots and
   recovery guarantees are preserved.
7. Remaining measured bottlenecks (full-PC unchanged save, 355f / 49.94M cycles):
   - `StorageScanPool` (8 calls = 4 full PC scans × 2 pools): **250f (35.23M cyc, 70.5%)** — of
     which `PackedPC_Checksum` is now only 7.1% (3.54M cyc); the rest is redundant full-PC scans,
     per-record `StorageCRC32Update`, `PackedPC_Decode` and `StorageCheckStagedPCIdentities`.
   - Envelope `StorageCRC32` (6 calls on 6,222-byte images): **51f (7.14M cyc, 14.3%)**.
   - Image copies / comparisons / capture overhead: **~54f (7.57M cyc, 15.2%)**.
- Next task: stop for review before M8a-2 (structural storage optimisation).

## M8a-2 - Structural storage performance optimisation (done, awaiting review)

Checkpoint commits on `codex/16bit-migration` (over M8a-1 `24fbd8f2e`):
- `cc60fba71` — Chunked 64-byte WRAM5-buffered cross-bank image copies/compares (`StorageCopySelectedToDraft`, `StorageMirrorVerifiedImage`, `StorageCompareImages`) and 48-byte working-span transfers (`StorageTransferWorkingSpans`), preserving all `.write`/`.invalidate`/`.commit` contracts and keeping `$1f = 0` throughout copies.
- `03d630c4c` — Eliminated provably redundant PC scans and source envelope CRC32 passes:
  1. `StorageSelectCommittedImage`: compare A vs B first (`StorageCompareImages`); identical mirrors need only 1 envelope CRC32 and 1 PC scan; differing images check envelopes first and order payload checks newest-first (keeping full dual checks on equal-gen mismatch or ambiguous wrap).
  2. `StorageGeneratePoolMetadata`: transaction-local token `STORAGE_TX_PC_VALID` (`$d553`, `$f0 | draft_bank`, cleared at every non-transaction entry and after seal) proves the peer was just validated and copied into this draft; per-pool comparison of the 22-byte reference bitmap, 4-byte CRC and 47-byte parity skips rescanning unchanged immutable COW pools while rescanning any modified or tampered pool.
  3. `StorageSealDraft`: replaced trailing `StorageCheckDraft` with `StorageCheckUncommittedEnvelope`, preserving full draft SRAM readback verification (CRC16 + body CRC32) while dropping the redundant owner and PC re-scan of bytes unchanged since lines 381–383.
  4. `StorageMirrorAdmittedImage`: internal mirror entry used by `StorageCommitDraft` and `StorageRestoreSelectedCommitted` skips re-checking the just-verified source envelope while preserving full destination `StorageCheckUncommittedEnvelope` before `$a5` commit.
- `88f44e3fc` — Validation-only `PackedPC_ValidateStaged` for `StorageScanPool` (verifies exact checksum, 17 checksum bits, `$e0` format mask and 1..512 species bounds and extracts only the 5 identity words without 21 field-unpack macros or 17-char text decode) + inline `1..NUM_POKEMON` / `0..NUM_ATTACKS` fast paths in `StorageMemberCheck` and `StorageCheckMoveWord` (deferring extended/out-of-range words to `SpeciesCheckMembership` / `GetMoveWordInstalled`).
- `c951beb52` — 6 adversarial tests in `tests/emulator/test_storage_images.py` covering identical corrupt mirrors, generation-ordered fallback, equal-generation mismatch vs single-valid, single-pool edit reuse, corrupt new record rejection and tampered draft CRC/parity rescan.

Scan and envelope CRC32 pass counts (full-PC unchanged save):
- `StorageScanPool`: **8 -> 2 calls** (4 full PC scans -> 1). Post-PC-edit save: 8 -> 3 calls (partial single-pool edit) or 4 calls (full-PC edit spanning both pools). First save: 4 -> 2 calls. Boot+load: 8 -> 4 calls.
- Envelope `StorageCRC32`: **6 -> 4 calls** (unchanged/modified save); first save **4 -> 3 calls**.

Production save/load timings (`tools/benchmark_storage.py`, CGB double speed `rKEY1 = $80`, 140,448 T-cyc/frame; varied fixture of 12 production species, 6 movesets, unique trainer IDs and levels 2..99; M8a-1 -> M8a-2):
- Empty PC (0 slots): first save `68 -> 54f`, unchanged `102 -> 65f` (-36.3%), post-PC-edit `103 -> 66f`, scoped commit `95 -> 58f` (-38.9%), player `SaveGameData` `115 -> 73f` (`SavedTheGame` incl. ~59f text/SFX `174 -> 132f`), cold load preview `35 -> 18f` (-48.6%), cold load `82 -> 48f` (-41.5%).
- Partial PC (160 slots): first save `131 -> 78f`, unchanged `228 -> 90f` (-60.5%), post-PC-edit `228 -> 112f` (-50.9%), scoped commit `220 -> 82f` (-62.7%), player `SaveGameData` `255 -> 100f` (`SavedTheGame` `314 -> 159f`), cold load preview `103 -> 43f` (-58.3%), cold load `156 -> 75f` (-51.9%).
- Full PC (320 slots):
  - First save (`StorageProdSaveFull`): **195 -> 102f** (27.50M -> 14.38M cyc, -47.7%)
  - Unchanged save (`StorageProdSaveFull`): **355 -> 114f** (49.94M -> 16.09M cyc, -67.9%; -77.1% vs pre-M8a-1 498f)
  - Post-PC-edit save (`StorageProdSaveFull`): **355 -> 159f** (49.95M -> 22.44M cyc, -55.2%)
  - Scoped commit (`StorageProdSaveOptions`): **347 -> 107f** (48.77M -> 15.05M cyc, -69.2%)
  - Player `SaveGameData` (VBlank/audio active): **397 -> 128f** (-67.8%); `SavedTheGame` (incl. ~58f text/SFX): **455 -> 186f** (-59.1%)
  - Cold load preview (`TryLoadSaveData` / `StorageProdPreview`): **171 -> 67f** (-60.8%)
  - Cold load (`TryLoadSaveFile` / `StorageProdLoad`): **230 -> 103f** (-55.2%)

Verification:
- `test_storage_images.py` (rebuilt `tests/storage/storage.gbc`, zero warnings): **303 passed** (297 existing + 6 new M8a-2 adversarial tests).
- Production suites: `test_m3d5.py` (16), `test_save_reload.py` (1), `test_capture_save.py` (1), `test_m3d4b2.py` (2) = **20 passed**.
- Memory: production ROM free space `488,056 -> 487,263` bytes (-793 bytes ROMX); ROM0 (68), WRAM0 (26), WRAMX (`8/2/0/0/34/0/0`), HRAM (0), SRAM (`6/100/14/14`) all unchanged.

Remaining bottlenecks & architectural trade-off (full-PC unchanged save: 114f / 16.09M cycles):
- 1 mandatory full-PC scan (`StorageScanPool` × 2 pools): `46f` (`6.36M` cyc, 39.6%).
- 4 mandatory envelope `StorageCRC32` passes (source A/B, draft seal, draft readback, mirror readback): `34f` (`4.76M` cyc, 29.6%).
- Chunked copies/compares, working/game capture and owner validation: `~34f` (`4.96M` cyc, 30.8%).
- Reaching <30f empty / <60f full-PC would require either trusting SRAM across saves without re-scanning, skipping draft/mirror readback verification before `$a5`, or replacing CRC32 with a faster format-breaking checksum — all outside M8a-2 constraints.
- Next task: stop for review before M8a-3 (consolidated verification) or M8b.

## M8a-3 - Final save/load verification and acceptance (done, awaiting review)

No storage code changes were needed after the structural audit; all M8a implementation commits
(`35e1823b9`, `fa84e7a80`, `cc60fba71`, `03d630c4c`, `88f44e3fc`, `c951beb52`) stand unchanged.

1. Structural correctness audit (`cc60fba71`, `03d630c4c`, `88f44e3fc`, `c951beb52`):
   - `STORAGE_TX_PC_VALID` (`$d553`): set to `$f0 | draft_bank` only at the end of `StorageBeginTransaction`
     after full source validation + copy; cleared to `0` on every non-transaction entry
     (`StorageSelectCommittedImage`, `StorageInitializeAuthorizedDraft`, `StorageRecoverCommitted`,
     `StorageRestoreSelectedCommitted`), consumed immediately by `StorageGeneratePoolMetadata`, and cleared
     in `StorageCommitDraft` regardless of seal success/failure. COW immutability is enforced by
     `STORAGE_ALLOCATION_STATUS = 0` throughout transactions (blocking `StorageReserveCOWEntry`) and
     synchronous execution inside `StorageBracket`; thus matching per-pool 22-byte bitmap + CRC + parity
     proves unchanged underlying records.
   - Mirror selection & recovery: identical-mirror fast path (`97*64 + 14 = 6,222` bytes) is exact;
     differing images check envelopes first, try strictly newer payload first with older fallback, and
     preserve dual payload checks on equal-generation mismatch and ambiguous wraparound; `StorageChooseAdmittedImages`
     is intact for `StorageRepairAndRecover`.
   - Draft & mirror verification: `StorageSealDraft` validates owners + PC pools before header writes and
     retains full SRAM readback `StorageCheckUncommittedEnvelope` before `$a5` commit; `StorageMirrorAdmittedImage`
     is called only after immediate source admission and retains full destination `StorageCheckUncommittedEnvelope`
     before mirror `$a5` commit.
   - `PackedPC_ValidateStaged` & inline membership: exact acceptance/rejection equivalence with `PackedPC_Decode`
     (checksum, 17 bits, `$e0` format mask, `1..512` species bounds, 5 identity words); inline `1..NUM_POKEMON`
     and `0..NUM_ATTACKS` fast paths defer `0`, extended (`254..512` / `254..4095`), holes and out-of-range
     words to `SpeciesCheckMembership` / `GetMoveWordInstalled`.
   - Chunked copies & comparisons: `31 + 1 + 96*64 + 46 = 6,222` bytes (`$1f` skipped, invalidated first);
     48-byte working transfers use `STORAGE_STAGE + 16..63` with exact partial final chunks and `sbc 0` borrow;
     no `di`/`ei`, banks restored cleanly.
2. Consolidated targeted verification (reusing M8a-2 `test_storage_images.py` 303 passed, `test_m3d2.py` 66
   passed, `test_m3d5.py` 16 passed, `test_save_reload.py` 1 passed, `test_capture_save.py` 1 passed,
   `test_m3d4b2.py` 2 passed on unchanged code):
   - Clean `make -j4 movedev` build (RGBDS 0.7.0, zero warnings).
   - `movedev` ROM: `test_m6c.py` (7, incl. full 320-slot PC with extended species up to 512 and moves up
     to 4095) + `test_m5d2c.py` (30) = **37 passed**.
   - Production ROM: `test_smoke.py` (1) + `test_m3d4b3.py` (5) + `test_m5d2c.py` (29 passed, 1 skipped) +
     `test_battle.py` (57 passed, 1 expected Gauntlet EXP xfail) = **92 passed, 1 skipped, 1 xfailed**.
3. Final performance & reproducibility verification:
   - Repeat `tools/benchmark_storage.py` run reproduced M8a-2 **cycle-for-cycle identically** across all
     empty/partial/full scenarios (CGB double speed `rKEY1 = $80`):
     - Empty (0): first `54f`, unchanged `65f`, post-edit `66f`, scoped `58f`, player `SaveGameData` `73f`
       (`SavedTheGame` `132f`), preview `18f`, cold load `48f`.
     - Partial (160): first `78f`, unchanged `90f`, post-edit `112f`, scoped `82f`, player `SaveGameData`
       `100f` (`SavedTheGame` `159f`), preview `43f`, cold load `75f`.
     - Full (320): first `102f`, unchanged `114f` (`16,085,360` cyc, down from `498f` / `70.03M` cyc pre-M8a,
       **-77.1%**), post-edit `159f`, scoped `107f`, player `SaveGameData` `128f` (`SavedTheGame` `186f` incl.
       ~58f text/SFX), preview `67f`, cold load `103f`.
   - Gameplay benchmark (`tools/benchmark.py --repeats 3 --compare benchmarks/baseline.json`):
     `27 / 13 / 13 / 198` frames across all 3 repeats (zero regression).
4. Memory & limits: unchanged from M8a-2 — production ROM free `487,263 / 2,097,152` bytes (23.23%; `-813`
   bytes ROMX total across M8a-1+M8a-2); ROM0 (68), WRAM0 (26), WRAMX (`8/2/0/0/34/0/0`), HRAM (0),
   SRAM (`6/100/14/14`) all unchanged.
5. Further optimisation assessment: within the current architecture/format/recovery/RAM constraints, only
   modest inner-loop gains remain (e.g. unrolling `StorageCRC32Update` by 2×–4× to shave ~10–15f across the
   4 mandatory CRC32 passes + pool CRC32, or fusing copy+XOR in `StorageScanPool` for ~5f). Larger cuts
   (<60f full / <30f empty) would require relaxing per-save SRAM revalidation, skipping draft/mirror readback
   before `$a5`, or changing the CRC32 format. No unresolved concerns remain.
- Next task: stop for review of M8a acceptance before M8b.

## M8b-1 - Facility performance baseline and profiling (done, awaiting review)

Baseline commit: `a4c0daa8a` on `codex/16bit-migration` (M8a approved; production ROM unchanged,
SHA-256 `7539523dea30db145abd8441bab3be264d370eac094a50b4590afa97db20a6a1`, free space 487,263 bytes;
ROM0/WRAM/HRAM/SRAM unchanged). Environment: WSL1 Ubuntu, RGBDS 0.7.0, Python 3.12.3, PyBoy 2.9.0,
CGB double speed (`rKEY1 = $80`, 140,448 T-cyc/frame).

1. Benchmark tool (`tools/benchmark_facilities.py --repeats 3`): fixed RTC, fixed RNG (`hRandomAdd=17`,
   `hRandomSub=83`), level group 1, 3 identical repeats per scenario across empty (0) and full (320) PCs.
   Separates live player-facing routes (interrupts active) from isolated routine probes (`rIE = 1`).
2. Measured results (all 3 repeats identical):
   - **Player-facing Battle Tower arrival -> `BattleMenu` (interrupts active):**
     - Empty PC: **936f** (`131.38M` cyc) — `LoadOpponentTrainerAndPokemon` 6f (`0.82M`),
       `CopyBTTrainer_FromBT_OT_TowBT_OTTemp` / `StorageProdSaveTowerFactory` **67f** (`9.39M`),
       remaining ~863f is walk/warp/intro/battle-transition presentation.
     - Full PC: **984f** (`138.12M` cyc) — `LoadOpponentTrainerAndPokemon` 6f (`0.82M`),
       `CopyBTTrainer_FromBT_OT_TowBT_OTTemp` / `StorageProdSaveTowerFactory` **122f** (`17.19M`,
       95% of facility-specific engine time).
   - **Player-facing Battle Factory entry -> `BattleFactory_Menu` (interrupts active):**
     - Empty PC: **192f** (`26.89M` cyc) — `2× BattleTower_GenerateRandomPlayerParty` 12f (`1.71M`),
       `BattleFactory_SaveOffers` 0f (`0.06M`), `BattleFactory_SaveTeam` / `StorageProdSaveTowerFactory`
       **68f** (`9.43M`), `BattleFactory_LoadTeam` 1f (`0.19M`), walk/fade presentation ~111f.
     - Full PC: **240f** (`33.63M` cyc) — `BattleFactory_SaveTeam` / `StorageProdSaveTowerFactory`
       **123f** (`17.21M`, 89% of all engine processing).
   - **Isolated routine probes (double speed, empty / full PC):**
     - Non-storage routines (PC-independent, 0 GC): `LoadOpponentTrainerAndPokemon` **5f** (`0.73M` cyc;
       30 sp res, 6 sp acq, 24 mv res), `BattleTower_GenerateRandomPlayerParty` **5f** (`0.80M` cyc;
       27 sp res, 6 sp acq, 48 mv res), `BattleFactory_LoadTeam` **1f** (`0.17M` cyc; 6 sp acq, 24 mv acq),
       `BattleFactory_LoadBattleParty` **2f** (`0.39M` cyc), `BattleFactory_CopyOpponentParty` **1f**
       (`0.25M` cyc), `BattleFactory_SaveOffers` **0f** (`0.06M` cyc), `StorageProdLoadPokemonData`
       **3f** (`0.43M` cyc), `GGDungeonBag_Enter` / `Exit` **0f** (`0.04M` / `0.03M` cyc).
     - Storage-backed routines (empty / full PC): `CopyBTTrainer_FromBT_OT_TowBT_OTTemp` **58f / 107f**,
       `ResetBattleTowerTrainersSRAM` **58f / 107f**, `BattleFactory_SaveTeam` **59f / 108f**,
       `BattleTowerAction_1D` (`StorageProdSaveTowerReward`) **59f / 108f**.
3. Main finding & ranked bottlenecks:
   - M8a already reduced each facility scoped commit from 347f to 107f (full PC). All non-storage
     facility generation, handle acquisition, party restore and Gauntlet bag routines are already 0–6f
     with 0 GC in normal runs.
   - **#1 Bottleneck:** Redundant back-to-back storage commits in facility scripts (`BattleTowerBattleRoom.asm`):
     (a) `Script_FailedBattleTowerChallenge` calls `BATTLETOWERACTION_CHALLENGECANCELED`
     (`StorageProdSaveTowerFactory`, 67f/122f) immediately before `TryQuickSave` (`StorageProdSaveFull`,
     73f/128f), even though `StorageProdSaveFull` already captures `sBattleTowerChallengeState = 0`
     (saves 67f empty / 122f full PC).
     (b) `Script_DontBattleNextOpponent` (quick-save & quit) calls `BATTLETOWERACTION_SAVEOPTIONS`
     (`StorageProdSaveOptions`, 67f/122f) immediately before `BATTLETOWERACTION_SAVE_AND_QUIT`
     (`StorageProdSaveTowerFactory`, 67f/122f); combining or folding options into the quit commit saves
     67f empty / 122f full PC.
   - **#2 Bottleneck (architectural/minor):** Individual remaining `StorageProdSaveTowerFactory` calls
     (122f full PC per round/exchange) are bounded by the M8a storage commit cost (1 mandatory PC scan +
     4 envelope CRC32 passes), not facility logic.
   - **#3 Minor:** `BattleTower_GenerateRandomPlayerParty` / `LoadOpponentTrainerAndPokemon` (5–6f each)
     are already negligible; no handle-cache or rewrite is warranted.
4. Verification: `tools/test_tower_arrival.py johtofrontier.gbc` (3 arrivals, 143f each),
   `test_m3d4b2.py` (2) and `test_m3b_facilities.py` (14) = **16 passed**; gameplay benchmark
   `27 / 13 / 13 / 198` unchanged from M8a-3 on identical ROM bytes.
5. Proposed M8b-2 / M8b-3 scope:
   - **M8b-2 (small, low-risk):** Eliminate the two redundant back-to-back scoped commits in
     `BattleTowerBattleRoom.asm` (defeat cancel + `TryQuickSave`, and quick-save options + quit),
     preserving crash/reset atomicity and all recovery guarantees; add targeted tests.
   - **M8b-3:** Final M8b facility verification and acceptance (or close M8b directly if M8b-2 is
     deemed sufficient, then proceed to M8c battle/AI optimisation).
- Next task: stop for review before M8b-2.

## M8b-2 - Eliminate redundant facility storage transactions (done, awaiting review)

Commits on `codex/16bit-migration` (over M8b-1 `6fd9fb401`):
- `74dde2138` — Stage Battle Tower defeat cancellation in working SRAM (`StageBattleTowerChallengeCanceled`
  in `BattleTowerBattleRoom.asm`) so the immediate `TryQuickSave` (`StorageProdSaveFull`) commits
  `sBattleTowerChallengeState = 0`, reset points and `BATTLE_TOWER_1F` position atomically in one
  transaction, with `iffalse` fallback to `BATTLETOWERACTION_CHALLENGECANCELED` if `TryQuickSave` is
  refused. All other `BATTLETOWERACTION_CHALLENGECANCELED` callers (`BattleTower1F.asm:34`,
  `BattleTowerBattleRoom.asm:118`, `:130`) are unchanged.
- `dd310c3d1` — Add `StorageCaptureTowerFactoryOptionsGroup` (`storage_scoped.asm`) and
  `StorageProdSaveTowerFactoryOptions` (`storage_production.asm`) to atomically commit Tower/Factory
  working state (`sBTChoiceOfLevelGroup`, `sBattleTowerChallengeState = BATTLETOWER_SAVED_AND_LEFT`,
  Factory team/offers/controls, clock/PRNG) and options (`wOptions`, `wOptions5`) in one transaction in
  `Script_DontBattleNextOpponent`. Propagates commit success/failure via `wScriptVar` (`iffalse
  Script_ContinueAndBattleNextOpponent`) so a precommit failure rolls back and never calls `Reset`.
  Independent `BATTLETOWERACTION_SAVEOPTIONS` (`BattleTower_SaveOptions`) remains intact.

Measured before/after benchmarks (`tools/benchmark_facilities.py --repeats 3`, CGB double speed
`rKEY1 = $80`, interrupts active, 3 identical repeats, 59.7275 Hz = 16.743 ms/frame):
- `Script_FailedBattleTowerChallenge` (defeat):
  - Empty PC: total **336 -> 264f** (-72f / -1.21s); storage **140f (`19.75M` cyc, 2 commits) -> 74f
    (`10.38M` cyc, 1 commit)** (-66f / -1.11s, -47.4% cycles).
  - Full PC (320): total **432 -> 312f** (-120f / -2.01s); storage **251f (`35.28M` cyc, 2 commits) ->
    129f (`18.13M` cyc, 1 commit)** (-122f / -2.04s, -48.6% cycles).
- `Script_DontBattleNextOpponent` (quick-save & quit):
  - Empty PC: total **264 -> 192f** (-72f / -1.21s); storage **135f (`19.01M` cyc, 2 commits) -> 68f
    (`9.56M` cyc, 1 commit)** (-67f / -1.12s, -49.7% cycles).
  - Full PC (320): total **384 -> 264f** (-120f / -2.01s); storage **248f (`34.89M` cyc, 2 commits) ->
    125f (`17.50M` cyc, 1 commit)** (-123f / -2.06s, -49.8% cycles).
- Existing Tower arrival (`936/984f`), Factory entry (`192/240f`) and gameplay benchmark
  (`27 / 13 / 13 / 198` across 3 repeats) are completely unchanged.

Verification:
- `tests/emulator/test_m8b2.py`: **7 passed** (empty/full PC defeat 1-commit + cold reload, refusal
  fallback to `BATTLETOWERACTION_CHALLENGECANCELED`, pre-`$a5` power-cut recovery to `IN_PROGRESS`,
  empty/full PC atomic quick-save-quit + cold reload, precommit failure abort without `Reset` + rollback).
- `tests/emulator/test_storage_images.py` (rebuilt `tests/storage/storage.gbc`, zero warnings): **303 passed**.
- `test_smoke.py` (1) + `test_m3d4b2.py` (2) + `test_m3b_facilities.py` (14) = **17 passed**.
- Memory: production ROM free `487,263 -> 487,192` bytes (-71 bytes ROMX); ROM0 (68), WRAM0 (26),
  WRAMX (`8/2/0/0/34/0/0`), HRAM (0), SRAM (`6/100/14/14`) all unchanged.
- No proposed optimisation was rejected; interactive Factory exchange and worst-case GC remain for M8b-3.
- Next task: stop for review before M8b-3.

## M8b-3 - Final facility correctness and performance verification (done, awaiting review)

Commits on `codex/16bit-migration` (over provisionally accepted M8b-2 `dee5ecc14`):
- `935225e3b` — Propagate `SaveGameData` failure carry through `SavedTheGame` (`scf; ret` on error, `and a; ret` on success) and `ForceGameSave` (`push af / call ResumeGameLogic / pop af`). Previously both cleared carry, causing `TryQuickSave` to return `TRUE` even after a storage commit failure and skip the defeat fallback `BATTLETOWERACTION_CHALLENGECANCELED`.
- `e64b7df06` — Call `ResumeGameLogic` before `PrintText` on `CouldntSaveTheGameText` in `SavedTheGame`. Previously `wGameLogicPaused == TRUE` disabled `UpdateJoypad` (`home/joypad.asm:49-51`) while `_CouldntSaveTheGameText` waited on `prompt`, causing a permanent softlock on any save failure.
- `6aacddba1` — Add 5 M8b-3 verification tests to `tests/emulator/test_m8b2.py` (now 13 tests total):
  1. Defeat pre-`$a5` power cut + cold boot + `BattleTower1F` re-entry (`BattleTower1FCheckStateScene` -> `BattleTower_LeftWithoutSaving` -> `BATTLETOWERACTION_CHALLENGECANCELED`, `BattleTower_GiveReward` calls = 0, state -> 0, scene -> `NOOP`).
  2. Actual `TryQuickSave` storage failure (injected at `StorageSealDraft.write_guard`): Case A (full save fails -> `TryQuickSave` returns `FALSE` -> fallback `StorageProdSaveTowerFactory` commits state = 0); Case B (both fail -> 2 aborts -> working & persistent SRAM cleanly roll back to state = 2).
  3. Quick-save & quit precommit failure continuation through `Script_ContinueAndBattleNextOpponent` -> next battle (`BattleMenu`), confirming options/challenge state rollback, preserved `sBTTrainers[0]`, party preservation, and `Reset` not called.
  4. Interactive Battle Factory rental exchange menu end-to-end (empty & full PC): real 1-mon swap + exit (`270f` / `37.85M` cyc empty; `342f` / `47.94M` cyc full; `BattleFactory_SaveTeam` x2 = `138f` empty / `250f` full; `StorageProdLoadPokemonData` = `3f`), cold reload and full 6-mon stable species/move/item/PP/original-party preservation verified.
  5. Representative worst-case forced GC under 100%-full species (100/100) and move (230/230) handle tables:
     - `LoadOpponentTrainerAndPokemon`: `6f` (`864,464` cyc), `sp_gc=1`, `mv_gc=1`.
     - `BattleTower_GenerateRandomPlayerParty`: `6f` (`938,360` cyc), `sp_gc=1`, `mv_gc=1`.
     - `BattleFactory_LoadTeam`: `3f` (`504,668` cyc), `sp_gc=1`, `mv_gc=1`.
     - `StorageProdLoadPokemonData`: `4f` (`602,908` cyc), `sp_gc=1`, `mv_gc=1`.

Consolidated verification on `e64b7df06` (zero build warnings, RGBDS 0.7.0):
- `tools/benchmark_facilities.py --repeats 3`: exact match across all 3 repeats (`264/312f` defeat total, `74/129f` defeat storage, `192/264f` quit total, `68/125f` quit storage, `936/984f` Tower arrival, `192/240f` Factory entry).
- `tools/benchmark_storage.py`: exact M8a match (`114f` full unchanged, `128f` player `SaveGameData`, `103f` full cold load, `65f` empty unchanged, `107f` full scoped commit).
- `tools/benchmark.py --repeats 3 --compare benchmarks/baseline.json`: `27 / 13 / 13 / 198` across all 3 repeats.
- `tests/emulator/test_m8b2.py`: **13 passed**.
- `tools/test_tower_arrival.py johtofrontier.gbc`: **3/3 arrivals passed** (143f each).
- Production `test_smoke.py` (1) + `test_m3d4b2.py` (2) + `test_m3b_facilities.py` (14) = **17 passed**.
- Production `test_battle.py` + `test_save_reload.py`: **58 passed, 1 xfailed** (known Gauntlet EXP xfail preserved).
- `movedev` (`JF_ROM=johtofrontier_movedev.gbc`) `test_m3b_facilities.py` + `test_m8b2.py` (12): **19 passed, 7 skipped** (static-ROM-only fixtures).
- Storage image suite (`tests/emulator/test_storage_images.py`): **303 passed** reused from M8b-2 (storage kernel and `tests/storage/storage.gbc` unchanged since `dd310c3d1`).
- Memory: ROM free `487,182` bytes (-10 bytes ROMX vs M8b-2 from the two `save.asm` fixes); ROM0 (68), WRAM0 (26), WRAMX (`8/2/0/0/34/0/0`), HRAM (0), SRAM (`6/100/14/14`) all unchanged (+0 linked RAM). Production ROM SHA-256: `96c845406d623a251a8a9c621be4e812617693caf943b506b878454bf5511cdd`.
- Next task: stop for M8b final review before M8c.

## M8c-1 - Battle engine, handle resolution and AI profiling (done, awaiting review)

Profiling only over approved M8b `99cb4c32c` (production ROM byte-identical:
`96c845406d623a251a8a9c621be4e812617693caf943b506b878454bf5511cdd`, `487,182` bytes ROM free, zero RAM
changes). Residual M8b items recorded for M9: (1) player-facing conclusion after both defeat-save and
fallback cancellation fail, and (2) representative bounded exhaustion and heavily occupied valid
live-owner configurations.

Tooling: `tools/profile_battle.py` (CGB double speed, active interrupts, locked RTC, fixed RNG
`hRandomAdd=23, hRandomSub=83`, 3 reproducible repeats, directly measured `gb._cycles()` and frames;
clean vs instrumented runs verified identical).

Key findings:
1. **100% overlap:** `battle_turn_startup` (`BattleTurn.loop -> BattleMenu`, `1,880,600` cyc / `13f`)
   completely contains `trainer_ai_decision` (`AIChooseMove`, `1,861,940` cyc / `13f`, 99.0% of startup).
   The `+5f` regression in both benchmarks is the same single `+736,376`-cycle (`+724,984` in `AIChooseMove`)
   overhead.
2. **Feature-flag split** (same `bench_battle.json` fixture across 4 builds):
   - `johtofrontier_static.gbc` (static species + moves): **8f** (`1,144,224` cyc; matches pre-migration 8f).
   - `johtofrontier_staticmoves.gbc` (`DYNAMIC_SPECIES` only): **11f** (`1,622,140` cyc, **`+477,916` cyc = 64.9%**).
   - `johtofrontier.gbc` (`DYNAMIC_SPECIES` + `DYNAMIC_MOVES`): **13f** (`1,880,600` cyc, **`+258,460` cyc = 35.1%**, total **`+736,376` cyc**).
   - `johtofrontier_movedev.gbc`: **13f** (`1,885,640` cyc).
3. **Ranked bottlenecks (baseline production turn):**
   - **#1 `is_live_in_list` / `IsInAbilityList` / `SpeciesLiveWord`** (~`476K` cyc = ~65% of regression):
     `IsLiveInListWord` called **322x** (`180x` via `IsInAbilityList`, `142x` direct) and `SpeciesLiveWord`
     called **344x** (`174,984` cyc, avg `508` cyc) for **only 2 unique handles** (`handle 11`: 223x,
     `handle 2`: 121x), paying ~350 cyc `newfarcall` bank-switch overhead on every ordinary species check.
   - **#2 `DynGetMoveData` (48x, `98,516` cyc, `2,052`/call) + `DynGetMoveField` (52x, `91,416` cyc, `1,758`/call)
     + `DynCpMove` (63x, `39,012` cyc, `619`/call)** = `228,944` cyc (88.6% of move delta): `MoveLiveWord`
     called **163x** (`63,612` cyc, `390`/call) for **only 6 unique move handles**, bouncing across 4 ROM bank
     switches and `AddNTimes(7)` per lookup.
   - **#3 AI hot-path redundancy (`AI_SimMoveChoice` `973K` cyc, `AIDamageCalc` `397K` cyc):** repeated
     move-data/field fetches and ability-list checks on unchanged active battlers.
4. **Occupancy scaling:** Strictly **O(1)** (`1,880,600` cyc, `SpeciesLiveWord` `508` cyc/call,
   `MoveLiveWord` `390` cyc/call, **0 acquisitions, 0 GCs** across 15%, 50%, 95%, and 100% table occupancy).
5. **Representative scenarios (static -> production):** ordinary 4-move `8 -> 13f` (`+736K`), KO prediction
   `13 -> 23f` (`+1,310K`, `669` species / `228` move lookups), setup/recovery `7 -> 12f` (`+647K`),
   switching/pivoting `6 -> 10f` (`+571K`), weather/hazards/status `9 -> 15f` (`+829K`); `movedev` extended
   species `256` + 4 extended moves `24f` (`3,352K`, `368` `IsExtendedWordInList` calls).
6. **Proposed M8c sequence:**
   - **M8c-2:** Handle resolution & lookup fast paths (ROM0 ordinary-species/move fast resolver avoiding
     `newfarcall` to bank `$75`, direct `Moves` lookup replacing 4-bank bounce + `AddNTimes(7)`). Projected
     savings: `~3.0–3.8f` on baseline (`13f -> 9–10f`), `~5–6f` on KO prediction.
   - **M8c-3:** Targeted battle/AI hot-path reuse (avoiding redundant move-data/ability re-fetches inside
     `AI_SimMoveChoice` / `AIDamageCalc` without changing any AI logic). Projected additional savings:
     `~0.7–1.2f` (`9–10f -> 8–9f`).
   - **M8c-4:** Final M8c battle correctness, equivalence, and performance verification.
- Next task: stop for review before M8c-2.

## M8c-2 - Species and move handle resolution optimisation (done, awaiting review)

Commits on `codex/16bit-migration` (over approved M8c-1 `b9937d123`):
- `e59d3ef8d` — Add `IsLiveInListROM0` in `home/extra_functions.asm` and shrink `is_live_in_list` macro
  from 17 bytes (`newfarcall IsLiveInListWord`) to 3 bytes (`call IsLiveInListROM0`); split
  `GetFarSpeciesIDLive` into `SECTION "Far Species Bridge Live", ROM0` in `home/species_index.asm` so
  `GetFarSpeciesID` (10 bytes) packs into the unused `$00f5-$00fe` gap; tighten 3 `jr_dyn` -> `jr` in
  `boosting_abilities.asm` and `knock_out_abilities.asm`.
  - Independent savings: `battle_turn_startup` `13f -> 11f` (`1,880,600 -> 1,564,140` cyc, **`-316,460` cyc**,
    `-2f`); `staticmoves` `11f -> 9f` (`1,622,140 -> 1,304,380` cyc); `SpeciesLiveWord` calls `344 -> 21`
    (`-323` `newfarcall` bank switches eliminated); `protect_execution` `198 -> 191f` (`-7f`); `+849` bytes
    net ROM freed.
- `39b5b1060` — Add ordinary-move shift-sub fast paths (`index * 8 - index` replacing `AddNTimes(7)` and
  skipping `GetMoveWordData`/`GetMoveWordField`/`_ResolveMoveWord`) in `DynGetMoveData` and `DynGetMoveField`
  (`engine/index/move_live.asm`), plus adjacent `wIndexActiveTables`/`wIndexCollectionGuard` and direct
  index addressing in `MoveLiveWord` and `SpeciesLiveWord` (`engine/index/species_live.asm`).
  - Independent savings: `battle_turn_startup` `11f -> 10f` (`1,564,140 -> 1,476,956` cyc, **`-87,184` cyc**,
    `-1f`); `DynGetMoveData` `2,054 -> 1,309` cyc/call (-36.3%); `DynGetMoveField` `1,757 -> 1,014` cyc/call
    (-42.3%); `movedev` `13f -> 10f` (`1,885,640 -> 1,476,956` cyc).
  - Rejected candidate: relocating `DynGetMoveData`/`DynGetMoveField` into `BANK(Moves)` (`$10`) — bank `$10`
    has `$0000` free bytes.
- `847b1291c` — Add `tests/emulator/test_m8c2.py` (4 exhaustive tests: all 253 ordinary moves `1..253`
  verified byte-for-byte against ROM `Moves` + bad offsets/handles + register/bank/rIE preservation;
  `IsLiveInListROM0` ordinary/extended/low-byte-alias/invalid/Egg/table-not-ready/guard checks; `movedev`
  extended moves `254/256/4095/$0dde` & `GroundedPokemon` `256/257/331`; scenario determinism).

Cumulative M8c-2 benchmarks (`tools/profile_battle.py`, 3 identical repeats, CGB double speed, directly
measured cycles):
- Gameplay (`benchmark.py --repeats 3`): **`27 / 10 / 10 / 191`** (was `27 / 13 / 13 / 198`; `-3f` startup/AI,
  `-7f` Protect).
- All 6 scenarios (M8c-1 -> M8c-2):
  - `1_ordinary_4move`: `13f -> 10f` (`1,880,600 -> 1,476,956` cyc, `-403,644` cyc / `-3f`, 54.8% of gap).
  - `2_ko_prediction`: `23f -> 18f` (`3,238,540 -> 2,523,004` cyc, `-715,536` cyc / `-5f`, 54.6% of gap).
  - `3_setup_recovery`: `12f -> 9f` (`1,675,732 -> 1,305,300` cyc, `-370,432` cyc / `-3f`, 57.3% of gap).
  - `4_switching_pivoting`: `10f -> 8f` (`1,490,808 -> 1,170,092` cyc, `-320,716` cyc / `-2f`, 56.2% of gap).
  - `5_weather_hazards_status`: `15f -> 12f` (`2,110,228 -> 1,654,196` cyc, `-456,032` cyc / `-3f`, 55.0% of gap).
  - `6_movedev_extended`: `24f -> 21f` (`3,352,304 -> 2,994,792` cyc, `-357,512` cyc / `-3f`).
- Occupancy scaling: strictly O(1) (`1,476,956` cyc, 0 GCs, 0 acquisitions across 15%/50%/95%/100%).

Verification:
- Clean RGBDS 0.7.0 builds (zero warnings) for `production`, `movedev`, `static`, `staticmoves`.
- `tests/emulator/test_m8c2.py`: **4 passed**; `test_smoke.py` + `test_m5d1_battle.py`: **4 passed**;
  `movedev` `test_m6c.py`: **7 passed**; `test_battle.py`: **57 passed, 1 xfailed** (known Gauntlet EXP xfail).
- Memory: ROM free `487,953` bytes (`+771` bytes freed net vs M8c-1); ROM0 `46` bytes free (`$002e`);
  WRAM0 (`26`), WRAMX (`8/2/0/0/34/0/0`), HRAM (`0`), SRAM (`6/100/14/14`) all unchanged (`+0` linked RAM).
  Production ROM SHA-256: `588ee91c1dcfe2fc4618e8b4e9b23bf9be3d58af54deeeec2d1782740c4a9bb2`.
- Residual M8b items retained for M9: post-double-failure defeat UI conclusion; bounded exhaustion and
  heavily occupied valid live-owner configurations.
- Remaining gap vs `static`: `+332,732` cyc (`+2f`: `+160,156` species / `+172,576` moves). Recommended M8c-3:
  targeted caller-level reuse inside `AI_SimMoveChoice` / `AIDamageCalc` to approach 8–9f.
- Next task: stop for review before M8c-3.

## M8c-3 - Targeted AI hot-path optimisation (done, awaiting review)

Closed outstanding M8c-2 verification items before implementing M8c-3:
- Bit-exact M8c-1 (`b9937d123`) vs M8c-2 (`983084d26`) comparison across all 6 scenarios + Protect
  `DoPlayerTurn`: 7/7 exact match on `wEnemyAIMoveScores`, `wCurEnemyMove` word, `wEnemySwitchMonIndex`,
  `wCurDamage`, HP, PP, species words, `wPlayerProtectCount`, and RNG (`115, 207`). Protect dropped
  `198 -> 191f` purely from VBlank/24-frame button-press phase alignment on text dismissal after faster
  turn startup, with identical animations, delays, and RNG.
- Audited `$00f5-$00fe` (`GetFarSpeciesID`): cleanly bracketed between `_Divide` (`ret` at `$00f4`) and
  cartridge header (`$0100`), zero RST/vector conflict or fall-through. Audited all 57 ROMX `is_live_in_list`
  callers: 100% consume only the carry flag.
- Built `johtofrontier_fixtures.gbc` (`make fixtures`) and verified all 3 `test_m4.py` Grounded
  extended-enemy cases (`256=True, 257=False, 331=False`) pass (`3 passed`).

M8c-3 commits on `codex/16bit-migration` (over `983084d26`, zero ROM0 and zero linked RAM added):
- `e50554539` — Resolve move handle once via `DynLiveMoveToStatic` in `GetMovePriority`
  (`engine/battle/core.asm`), replacing 6 sequential `cp_move` (`newfarcall DynCpMove`) calls with plain
  `cp` (extended/absent moves take `.regular_priority`); guard `cp_move FALSE_SWIPE` in
  `BattleCommand_Stab.SkipStab` and `BattleCheckTypeMatchup` (`engine/battle/effect_commands.asm`) behind
  `cp NORMAL` on the already-loaded move type.
  - Independent savings: `1_ordinary_4move` `1,476,956 -> 1,404,052` cyc (`-72,904` cyc, `MoveLiveWord`
    `163 -> 109`); `2_ko_prediction` `18f -> 17f` (`-126,640` cyc); `5_weather_hazards_status` `12f -> 11f`
    (`-83,372` cyc); `6_movedev_extended` `21f -> 20f` (`-107,076` cyc).
- `59cd4e8bd` — Check `UnawareUserStatLevel == BASE_STAT_LEVEL` before `IsTargetUnaware` in
  `UnawareAttackStat` (`engine/battle/effect_commands.asm`); skip `IsAttackerUnaware`/`IsTargetUnaware`
  when `c`/`b == BASE_STAT_LEVEL` in `_BattleCommand_CheckHit.UnawareStages`
  (`engine/battle/effect_commands_far.asm`); skip `CheckIgnoreGhostImmunity` (`AttackerHasScrappy`) via
  `GetTypeChart.got_ghost` when move type is neither `NORMAL` nor `FIGHTING` (`TypeMatchupsForesight`
  only contains `NORMAL`/`FIGHTING -> GHOST`).
  - Independent savings: `1_ordinary_4move` `10f -> 9f` (`1,404,052 -> 1,325,520` cyc, `-78,532` cyc,
    `IsInAbilityList` `180 -> 143`); `2_ko_prediction` `17f -> 16f` (`-128,548` cyc); `3_setup_recovery`
    `9f -> 8f`; `4_switching_pivoting` `8f -> 7f`; `6_movedev_extended` `20f -> 19f` (`-162,304` cyc).
- Rejected candidates: caching `AIGetEnemyMove` via `MOVE_ANIM` (unsafe for extended moves/mutations);
  caching `MSim_FindHeal` across `MSim_SetupSides` (requires new WRAM or risks stale heal after
  Taunt/Encore/candidate swap).

Cumulative M8c-1 -> M8c-2 -> M8c-3 benchmarks (`tools/profile_battle.py`, 3 identical repeats, CGB double
speed, directly measured cycles):
- Gameplay (`benchmark.py --repeats 3`): **`27 / 9 / 9 / 191`** (`+0 / +1 / +1 / -8` vs original `27/8/8/199`).
- `1_ordinary_4move`: `13f (1,880,600) -> 10f (1,476,956) -> 9f (1,325,520)` (`-555,080` cyc / `-4f`, 75.4% of gap).
- `2_ko_prediction`: `23f (3,238,540) -> 18f (2,523,004) -> 16f (2,267,816)` (`-970,724` cyc / `-7f`, 74.1% of gap).
- `3_setup_recovery`: `12f (1,675,732) -> 9f (1,305,300) -> 8f (1,182,680)` (`-493,052` cyc / `-4f`, 76.2% of gap).
- `4_switching_pivoting`: `10f (1,490,808) -> 8f (1,170,092) -> 7f (1,065,108)` (`-425,700` cyc / `-3f`, 74.5% of gap).
- `5_weather_hazards_status`: `15f (2,110,228) -> 12f (1,654,196) -> 11f (1,514,508)` (`-595,720` cyc / `-4f`, 71.9% of gap).
- `6_movedev_extended`: `24f (3,352,304) -> 21f (2,994,792) -> 19f (2,725,412)` (`-626,892` cyc / `-5f`).

Verification:
- Bit-exact M8c-2 vs M8c-3 comparison across all 6 scenarios + Protect: **7/7 exact match**.
- Clean RGBDS 0.7.0 builds (zero warnings) for `production`, `movedev`, `static`, `staticmoves`, `fixtures`.
- `test_smoke` + `test_m5d1_battle`: **4 passed**; `movedev` `test_m6c`: **7 passed**; `test_battle`:
  **57 passed, 1 xfailed** (known Gauntlet EXP xfail preserved).
- Memory: ROM free `487,942` bytes (`-11` bytes ROMX vs M8c-2, `+760` bytes vs M8c-1); ROM0 `46` bytes free
  unchanged; all linked WRAM/HRAM/SRAM unchanged (`+0` bytes). Production ROM SHA-256:
  `9a0e7409fc75e55b693a81f248130bc608f47e227161b377b720c1eafa3f5872`.
- Residual M8b items retained for M9: post-double-failure defeat UI conclusion; bounded exhaustion and
  heavily occupied valid live-owner configurations.
- Next task: stop for review before M8c-4 (final battle correctness and performance acceptance).

## M8c-4 - Final battle correctness and performance acceptance (done, awaiting review)

Final M8c acceptance verification over approved M8c-3 `344127533` (zero production engine changes;
production ROM byte-identical: `9a0e7409fc75e55b693a81f248130bc608f47e227161b377b720c1eafa3f5872`,
`487,942` bytes ROM free, `46` bytes ROM0 free, zero linked RAM growth):

1. **Final structural & short-circuit audit (`b9937d123..344127533`):**
   - `GetMovePriority`: single `DynLiveMoveToStatic` preserves handle in `B`, `C/D/HL`, extended/absent
     fallback to `.regular_priority`, and all priority modifiers.
   - `False Swipe`: `data/moves/moves.asm:80` is `NORMAL, PHYSICAL`; no battle mechanic mutates
     `FALSE_SWIPE` to `FIGHTING` (only `damage_preview.asm:57` writes `MOVE_TYPE`), and any non-`NORMAL`
     effective type cannot trigger `NORMAL -> GHOST` immunity anyway.
   - `Unaware`: neutral-stage short-circuits in `UnawareAttackStat` and `_BattleCommand_CheckHit.UnawareStages`
     are pure and preserve non-neutral stages, attacker/defender orientation, Mold Breaker, and suppression.
   - `Ghost immunity bypass`: `data/types/type_matchups.asm` has only one `-2` (`TypeMatchupsForesight`)
     section containing `NORMAL -> GHOST` and `FIGHTING -> GHOST`; non-`NORMAL`/non-`FIGHTING` moves skip
     `CheckIgnoreGhostImmunity` identically across Normal, Inverse, and Typeless charts.
2. **Interrupt-pressure & short-circuit tests (`tests/emulator/test_m8c2.py`, now 6 passed):**
   - Added `test_m8c4_interrupt_pressure_species_and_move_resolvers`: exercised `IsLiveInListROM0`,
     `DynGetMoveData`, and `DynGetMoveField` with pending VBlank (`rIF |= $01`) across `rIE` masks
     `$01/$05/$0F`; confirmed exact results, `rIE`/`rSVBK`/`hROMBank` restoration, and immediate VBlank
     service (max masked window: 32 M-cycles = 128 T-cycles / ~15.3 us in `IsLiveInListROM0`, 39 M-cycles =
     156 T-cycles / ~18.6 us in `MoveLiveWord` at CGB double speed).
   - Added `test_m8c4_short_circuit_edge_cases`: verified `GetMovePriority` (`QUICK_ATTACK` = 2, `TACKLE` = 1),
     `UnawareAttackStat` (`IsTargetUnaware` 0 calls at neutral stage 7 vs 1 call at boosted stage 9), and
     `BattleCheckTypeMatchup` (`FALSE_SWIPE` bypasses Ghost immunity vs `TACKLE` = 0).
3. **Consolidated correctness & equivalence:**
   - `test_m8c2.py` (**6 passed**), `test_protect_equivalence.py` (**1 passed**), `test_smoke` +
     `test_m5d1_battle` (**4 passed**), `movedev` `test_m6c` (**7 passed**), `fixtures` `test_m4` Grounded
     cases (**3 passed**), `test_battle.py` (**57 passed, 1 xfailed** — known Gauntlet EXP xfail preserved).
   - M8c-1 -> M8c-2 and M8c-2 -> M8c-3 bit-exact AI & Protect equivalence (7/7 scenarios) remains valid on
     identical ROM bytes.
4. **Consolidated performance (3 repeats, CGB double speed, directly measured cycles):**
   - Gameplay: **`27 / 9 / 9 / 191`** (`+0 / +1 / +1 / -8` vs original `27 / 8 / 8 / 199`).
   - Six scenarios: ordinary `9f` (`1,325,520`), KO prediction `16f` (`2,267,816`), setup/recovery `8f`
     (`1,182,680`), switching `7f` (`1,065,108`), weather/hazards `11f` (`1,514,508`), `movedev` extended
     `19f` (`2,725,412`).
   - Occupancy scaling: strictly O(1) (`1,325,520` cyc, 0 acquisitions, 0 GCs across 15%/50%/95%/100%).
5. **M8a & M8b non-regression spot checks:**
   - M8a storage (`benchmark_storage.py`): `114f` full-PC unchanged, `128f` player `SaveGameData`, `103f`
     cold load, `65f` empty unchanged, `107f` full-PC scoped commit (zero regression).
   - M8b facilities (`benchmark_facilities.py --repeats 3`): Tower arrival `984f` full PC (`LoadOpponent*`
     improved `6f -> 5f`), Factory entry `240f` (`GenerateRandomPlayerParty` x2 `12f -> 11f`), defeat `312f`
     (`129f` storage), quit `264f` (`125f` storage), `StorageProdLoadPokemonData` `3f`; `test_tower_arrival.py`
     **3/3 arrivals passed**.
- Residual M8b items retained for M9: post-double-failure defeat UI conclusion; bounded exhaustion and
  heavily occupied valid live-owner configurations.
- Next task: stop for M8c final closure review before M8d (Move Reminder, memory optimisation and
  consolidated benchmarks).

## M8d-1 - Move Reminder profiling and memory audit (done, awaiting review)

Profiling and structural audit only over approved M8c `e078f993d` (production ROM byte-identical:
`9a0e7409fc75e55b693a81f248130bc608f47e227161b377b720c1eafa3f5872`, `487,942` bytes ROM free, `46`
fragmented bytes ROM0 free, zero RAM changes). Tooling: `tools/profile_move_reminder.py` (3 identical
repeats, CGB double speed, active interrupts, locked RTC, directly measured `gb._cycles()` and frames).

1. **Move Reminder profiling (`engine/events/move_relearner.asm`):**
   - Production learnsets: max **13** entries (`TyphlosionEvosAttacks`).
   - `GetRemindableMoves` (`MoveList_Build`) scaling:
     - 0 eligible (15 gated): `0f` (`20,960` cyc).
     - 10 moves: `0f` (`120,856` cyc).
     - 16 moves (above current production max): **`1f`** (`241,528` cyc); `movedev` 16 extended: **`1f`** (`247,412` cyc).
     - 40 source entries (dupes + known + gated, 15 offered): `3f` (`454,476` cyc).
     - 40 offered: `7f` (`1,106,680` cyc; `MoveList_EarlierSame` = `834,080` cyc / 75.4%).
     - 60 offered: `17f` (`2,480,616` cyc).
     - 250 offered (`MOVE_LIST_MAX`): **`245f`** (~4.1s, `34,454,956` cyc; `MoveList_EarlierSame` =
       `32,784,224` cyc = **95.2%**, doing `31,039` `MoveList_ReadEntry` = `93,116` `GetFarByte` bank switches!).
   - Interactive operations (16 moves, 60 moves, `movedev` 16 extended): initial menu draw & cursor-down
     redraw (`MoveList_OrdinalWord` 15x = `90K–109K` cyc = `<1f`), `MoveList_AcquireAndName` (`12,920` cyc,
     `0.09f`, 1 acquisition, 0 GCs). For all current production learnsets (`<= 13` moves), Move Reminder is
     already instantaneous (`<= 1f`).
2. **ROM0 / ROMX memory audit (`johtofrontier.map`):**
   - ROM0 has `46` fragmented bytes free (largest contiguous block: **3 bytes** at `$3ffd-$3fff`; rest are
     1–7 byte RST/vector gaps).
   - ROMX: 127 banks total; 22 completely full (`0B` free), 49 tight (`<256B` free), **30 banks with >= 8 KiB
     contiguous free** (up to `16,027B` in bank 121).
   - Confirmed low-risk single-caller cold ROM0 relocation candidates (zero interrupt context):
     - `HandleStoneQueue` (`home/stone_queue.asm`, 1 caller `cmd_queue.asm:37`): **~137–141B** ROM0 recovered.
     - `GetTMHMName` (`home/names.asm:167`, 1 caller `home/names.asm:160`): **~86B** ROM0 recovered.
     - `ComputePathToWalkToPlayer` (`home/movement.asm:50`, 1 caller `player_object.asm:569`): **~76–80B** ROM0 recovered.
     - Additional candidates: `TextCommand_DAY` (`~82B` via 4B `farjp` stub), `FillMapConnections` (`~174B`,
       verify bank assumption first). Moving just the top 3 expands contiguous ROM0 from **3B to ~310B**.
3. **WRAM, HRAM & SRAM audit:**
   - Free space: WRAM0 `26B` (`$cfe6-$cfff`), WRAMX `8/2/0/0/34/0/0B` (bank 5 has `18B` at `$d9ee-$d9ff` and
     `9B` at `$dff7-$dfff`), HRAM `0B`, SRAM `6/100/14/14B` (`134B` aggregate; informational only, untouched).
   - Confirmed safe WRAM recovery: **3 bytes** of explicit unused scratch in `ram/wram.asm` (`:541` 2B, `:574` 1B,
     marked unused switch-in picker scratch); no large unused buffers or obsolete migration allocations exist
     (M3c already reused the legacy Tower tail). HRAM has no confirmed unused bytes.
4. **Static benchmark reference clarification:**
   - M8c-1 frozen static reference (`b9937d123`, pre-M8c-3 shared short-circuits): `8f` (`1,144,224` cyc).
   - Current M8c-3/M8c-4 static build (`e078f993d`, SHA-256 `6cb5a062f2815e255e5ab5ed6b2e9507c5deb895647e1a54b8bd4288a28277cf`,
     no `DYNAMIC_SPECIES`/`DYNAMIC_MOVES`): `8f` (`1,091,960` cyc, `-52,264` cyc from shared M8c-3 short-circuits).
5. **Recommended minimal M8d-2 scope:**
   - Relocate the 3 zero-risk single-caller cold ROM0 routines (`HandleStoneQueue`, `GetTMHMName`,
     `ComputePathToWalkToPlayer`) to free ROMX banks to recover **~307B contiguous ROM0** for future development.
   - Leave WRAM/HRAM/SRAM unchanged (only 3B confirmed unused WRAM — negligible).
   - Move Reminder: either leave unchanged (already `<= 1f` for all current `<= 13`-move production learnsets)
     OR optionally add a small in-bank scan helper for `MoveList_EarlierSame` to eliminate the `245f` worst-case
     250-move stall (~10× faster, zero RAM/ROM0).
- Residual M8b items retained for M9: post-double-failure defeat UI conclusion; bounded exhaustion and
  heavily occupied valid live-owner configurations.
- Next task: stop for review before M8d-2.

### M8d-2 — ROM0 recovery and Move Reminder optimisation (done, awaiting review)

- Starting commit: `3560c59fc` (approved M8d-1).
- Implementation commits:
  - `5672d2c2c` — Relocate `GetTMHMName` (`home/names.asm` → `engine/items/tmhm_name.asm`, `ROMX` bank 9) via `newfarcall` (+86B contiguous ROM0; +572 cyc / 0.004f on cold menu call).
  - `73f7082b4` — Relocate `ComputePathToWalkToPlayer` (`home/movement.asm` → `engine/overworld/compute_path.asm`, `ROMX` bank 13) via `farjp` from `TrainerWalkToPlayer.GetPathToPlayer` (+80B contiguous ROM0; +624 cyc / 0.004f on cold scripted NPC call).
  - `47bb6652f` — Optimise `MoveList_EarlierSame` (`engine/events/move_relearner.asm`) with in-bank full-16-bit duplicate-scan helpers `EvosAttacks_EarlierSame` (`data/pokemon/evos_attacks.asm`) and `EggMoves_EarlierSame` (`data/pokemon/egg_moves.asm`), placed before pointer/data tables so ROM-patching fixtures cannot overwrite code.
  - `cb34571c8` — Add `tests/emulator/test_m8d2.py` (relocation, caller `farjp`, and 16-bit alias/terminator verification).
- Rejected candidate: `HandleStoneQueue` (`home/stone_queue.asm`, 141B) was NOT relocated because line 5 calls `SwitchToMapScriptsBank` to remap ROMX to the map's script bank before reading warp/stone-table data directly; relocating it to ROMX would unmap itself under PC. `TextCommand_DAY` and `FillMapConnections` were left untouched per scope.
- ROM & RAM impact:
  - Production ROM SHA-256: `5dc566f96c6bc2f497b042c33ae9db383a204f805495ed55dffd491de88f1976`.
  - Total ROM free: `487,879` bytes (`-63` bytes net vs `487,942`).
  - ROM0 free: `212` bytes (`+166` bytes vs `46`), largest contiguous block: **`169` bytes** (`$3f57-$3fff`, up from `3` bytes).
  - WRAM0 (`26B`), WRAMX (`8/2/0/0/34/0/0B`), HRAM (`0B`), SRAM (`6/100/14/14B`): **+0 bytes changed**.
- Move Reminder before/after (`tools/profile_move_reminder.py --repeats 3`, CGB double speed, active interrupts):
  - `0_no_eligible`: `20,960 → 20,960` cyc (`0f → 0f`)
  - `1_small_10_moves`: `120,856 → 82,992` cyc (`-31.3%`, `0f → 0f`)
  - `2_typical_16_moves`: `241,528 → 134,544` cyc (`-44.3%`, `1f → 0f`)
  - `6_movedev_16_extended`: `247,412 → 140,188` cyc (`-43.3%`, `1f → 0f`)
  - `4_dupes_known_gated`: `454,476 → 254,412` cyc (`-44.0%`, `3f → 1f`)
  - `3_large_40_moves`: `1,106,680 → 371,856` cyc (`-66.4%`, `7f → 2f`)
  - `large_60_moves` (interactive): `2,480,616 → 634,652` cyc (`-74.4%`, `17f → 4f`)
  - `5_max_250_moves` (248 offered): `34,454,956 → 4,573,764` cyc (`-86.7%`, **`245f → 32f`**, `7.53×` faster; `EarlierSame` `32.78M → 2.90M` cyc, `GetFarByte` `93,116 → 752` calls).
- Verification:
  - All 5 RGBDS 0.7.0 ROMs built cleanly with zero warnings (`production`, `movedev`, `fixtures`, `static`, `staticmoves`).
  - `test_m6b.py` (55/55 passed on `movedev`), `test_m6br.py` (33 passed, 2 skipped on `movedev`), `test_m8d2.py` + `test_smoke.py` (4/4 production, 3/3 static).
  - Gameplay benchmarks: **`27 / 9 / 9 / 191`** (3/3 identical repeats).
  - Storage & facility spot checks unchanged: full-PC unchanged save `114f`, player save `128f`, cold load `103f`, scoped commit `107f`, empty-PC save `65f`, Tower arrival `984f`, Factory entry `240f`, defeat `312f`, quick-save/quit `264f`.
- Residual M8b items retained for M9: post-double-failure defeat UI conclusion; bounded exhaustion and heavily occupied valid live-owner configurations.
- Next task: stop for review before M8d-3.

### M8d-3 — Consolidated M8 performance and memory acceptance (done, awaiting review)

- Starting commit: `e9a2b2c90` (approved M8d-2). No production code changed; production ROM remains byte-identical (`5dc566f96c6bc2f497b042c33ae9db383a204f805495ed55dffd491de88f1976`).
- Test expansion commit: `9a897c2b2` — expanded `tests/emulator/test_m8d2.py` with live Start → Pack TM01/TM50 screen rendering and multi-direction `TrainerWalkToPlayer` + `.GetPathToPlayer` verification.
- Structural audit & gap closures (A–D):
  - **A (`ComputePathToWalkToPlayer`):** Earlier ad-hoc probe failed only on symbol lookup (`GetPathToPlayer` vs local `TrainerWalkToPlayer.GetPathToPlayer`), not a production defect; now verified across 4 directions/distances via `TrainerWalkToPlayer.GetPathToPlayer` and full `TrainerWalkToPlayer`.
  - **B (`GetTMHMName`):** Verified live in Start → Pack (`GetTMHMName` hook fires, `"TM01"` and `"TM50"` render in `wTilemap`, `hROMBank` restored) on both production and static ROMs.
  - **C (Move Reminder helper placement):** `EvosAttacks_EarlierSame` (`$4b92`, bank 16) and `EggMoves_EarlierSame` (`$61bd`, bank 8) sit strictly ahead of pointer/data tables; all final Move Reminder timings freshly reproduced cycle-for-cycle on `e9a2b2c90` (`5_max_250_moves`: `4,573,764` cyc / `32f` / `248` offered).
  - **D (Learnset bank boundaries):** RGBLINK pins each section within a single 16 KiB ROMX bank; `EvosAttacks_EarlierSame`/`EggMoves_EarlierSame` are doubly bounded by `E = ordinal - 1` (already read in-bank by `MoveList_ReadEntry`) and `db 0`/`dw -1` terminators (`learn` macro asserts `1 <= level <= 100`, `1 <= move <= MOVE_WORD_MAX`).
  - `HandleStoneQueue` (`$3616`) remains untouched in ROM0; `TextCommand_DAY` and `FillMapConnections` remain documented future candidates only.
- Consolidated M8 performance summary (CGB double speed, active interrupts, 3 repeats):
  - **Gameplay:** `27 / 9 / 9 / 191` (vs original `27 / 8 / 8 / 199`; Protect `-8f` from earlier battle-turn input phase).
  - **Battle scenarios:** Ordinary `9f / 1,325,520` (frozen M8c-1 static `1,144,224`; current optimised static `1,091,960`), KO `16f / 2,267,816`, Setup `8f / 1,182,680`, Switch `7f / 1,065,108`, Weather `11f / 1,514,508`, Extended `movedev` `19f / 2,725,376`; strictly $O(1)$ across 15%–100% handle-table occupancy.
  - **Storage (M8a):** Empty-PC unchanged `65f`, full-PC unchanged `114f` (down from `~500f` pre-M8a), player-facing full-PC save `128f`, full-PC cold load `103f`, full-PC scoped commit `107f`.
  - **Facilities (M8b):** Tower arrival `984f`, Factory entry `240f`, defeat `312f` (storage `129f`), quick-save/quit `264f` (storage `125f`).
  - **Move Reminder (M8d):** 16 moves `0f` (`134,544` cyc), 60 moves `4f` (`634,652` cyc), 250 moves `32f` (`4,573,764` cyc, `7.53×` faster than `245f`).
- Consolidated memory & builds: All 5 RGBDS 0.7.0 builds pass cleanly; total ROM free `487,879` B, ROM0 free `212` B (`169` B contiguous `$3f57–$3fff`, up from `3` B), linked WRAM0 `26B` / WRAMX `8/2/0/0/34/0/0B` / HRAM `0B` / SRAM `6/100/14/14B` (`+0` B growth).
- Verification: Fresh runs on `5dc566f9...`: `test_m8d2.py` (4/4 prod, 4/4 static), `test_m8c2.py` + `test_m8b2.py` (19/19), `profile_move_reminder.py`, `profile_battle.py` (builds + 6 scenarios + occupancy). Reused on identical `5dc566f9...` binary: `test_m6b.py` (55/55 `movedev`), `test_m6br.py` (33 passed, 2 skipped `movedev`), `test_smoke.py`, `benchmark.py`, `benchmark_storage.py`, `benchmark_facilities.py`. Known Gauntlet EXP xfail unchanged.
- Residual M8b items retained for M9: post-double-failure defeat UI conclusion; bounded exhaustion and heavily occupied valid live-owner configurations.
- **Revised Performance Acceptance Requirements (M8e added before M9):**
  - Owner playtesting found noticeable player-facing lag remains during manual saving (even with an empty PC), quick saves, starting Battle Tower/Factory opponents, and transitioning into facility battles compared to the near-instantaneous original pre-migration ROM.
  - M8d-3 completion verifies M8a–M8d correctness, Move Reminder, battle (`27 / 9 / 9 / 191`), and ROM0 recovery (`169B` contiguous), but **does NOT imply final acceptance of remaining storage and facility latency**.
  - Added checkpoints: **M8e-1** (detailed player-facing latency profiling & pre-migration comparison), **M8e-2** (targeted storage & facility latency optimisation), **M8e-3** (consolidated latency verification & owner playtesting), followed by **M9** (final migration acceptance).
  - Aspirational M8e targets (without weakening integrity, recovery, parity, rollback, stable-word, capacity, or memory guarantees; no save-format or memory changes without explicit supervisor and project-owner approval):
    - Empty-PC manual save processing: ideally `5–10` frames.
    - Empty-PC quick save processing: ideally `5–10` frames.
    - Facility-specific scoped saves: ideally `5–10` frames.
    - Minimise noticeable pauses before facility opponents and minimise dependence of scoped-save latency on PC occupancy when stored Pokémon are unmodified.
- Next task: stop for review of M8d-3 before beginning M8e-1.

### M8e-1 — Player-facing storage and facility latency audit (done, awaiting review)

- Starting commit: `6203838c4` (provisionally approved M8d-3). Zero production code changes; production ROM remains byte-identical (`5dc566f96c6bc2f497b042c33ae9db383a204f805495ed55dffd491de88f1976`, `487,879` B ROM free, `212` B ROM0 free / `169` B contiguous, `+0` linked RAM).
- Profiling tool added: `tools/profile_storage_latency.py` (CGB double speed `rKEY1` bit 7 = 1, active interrupts, locked RTC, 3 deterministic repeats, non-double-counted call-stack inclusive/exclusive cycle profiler).
- Original pre-migration ROM (`c543b0a3a`, rebuilt in isolated `/tmp/jf_orig`, SHA-256 `190ba582a96c2bb933e08d0d6a68b01c4a2a87f05a47ca54817bdb06713ae542`) vs migrated production ROM (`5dc566f9...`):
  - `SaveGameData` (empty PC): **`4f`** (`699,036` cyc) vs **`65f`** (`9,219,768` cyc, `13.2×` slower; full PC `114f` / `23.0×` slower).
  - `SaveOptions` (empty PC): **`0f`** (`788` cyc) vs **`58f`** (`8,182,616` cyc; full PC `107f`).
  - `CopyBTTrainer_FromBT_OT_TowBT_OTTemp` (fires on **every** Tower/Factory opponent start right before battle transition): **`<1f`** vs **`58f`** (live `67f` empty / `122f` full).
  - `ResetBattleTowerTrainersSRAM`, `BattleFactory_SaveTeam`, `BattleTowerAction_SetByteToQuickSaveChallenge`: all **`<1f`** original vs **`58f–68f`** empty / **`107f–125f`** full migrated.
- Storage transaction breakdown (`empty_scoped_tower` `58f` / `8.29M` cyc; `full_320_scoped_tower` `107f` / `15.17M` cyc; `empty_unchanged_full` `65f` / `9.27M` cyc):
  - Actual data capture is tiny: `StorageCaptureOptions` `3,884` cyc (`0.03f`), `StorageCaptureTowerFactoryGroup` `85,772` cyc (`0.61f`), `StorageSaveBody` `1,038,220` cyc (`7.4f`, byte-by-byte `rSVBK` switching).
  - Empty-PC fixed overhead (`58f`): 4× full-image `StorageCRC32` (`4.76M` cyc = **`33.9f`**), 3× 6,222B cross-bank SRAM copy/compare (`1.66M` cyc = **`11.8f`**), 6× `StorageCheckReferences` (`1.02M` cyc = **`7.2f`**), 2× `StorageCheckOwnerPayload` (`524K` cyc = **`3.7f`**).
  - Full-PC penalty (`+49f` on unchanged & scoped saves): `StorageSelectCommittedImage` unconditionally re-runs `StorageScanPool` × 2 over all 320 PC slots (`6.36M` cyc = **`+45.3f`**) plus `StorageCheckReferences` full delta (`+613K` cyc = **`+4.4f`**).
- Feasibility & architectural findings:
  - **Existing architecture without ping-pong/incremental CRC (Opts A1–A5: session-verified source + dedupe `StorageCheckReferences` + remove redundant draft readback CRC32 + unrolled copy):** achieves **`~21–24f`** scoped and **`~28–32f`** manual/quick saves (PC-independent, zero format change), but **cannot reach `5–10f`** due to 2 remaining full-image CRC32 passes (`~15f`) + 2 full copies (`~5.6f`).
  - **Ping-pong A/B commit (Option B1, deferring eager mirror; zero format change) + Incremental GF(2) CRC32 (Option B2a, exact IEEE 802.3 CRC32; zero format change) + Session-verified source + Chunked `StorageSaveBody`:** projected **`~4–6f`** facility/options scoped saves and **`~7–10f`** manual/quick saves (both empty and full PC, 100% PC-independent, 100% cold-boot validation/parity/rollback preserved; requires explicit supervisor & owner approval for ping-pong standby redundancy trade-off and session-verified source trust boundary).
- Next task: stop for supervisor and owner approval of M8e-2 scope/architecture before implementation.

### M8e-2a — Existing storage-kernel optimisations and M8e-2b/2c designs (done, awaiting review)

- Starting commit: `ba9a91261` (approved M8e-1). Eager mirroring and full zero-trust source validation retained throughout M8e-2a.
- Implementation commits:
  - `01cf644d2` — **A2:** Replace redundant 6,190B body CRC32 readback in `StorageSealDraft` with `StorageCheckUncommittedHeader` (verifies all 32 header bytes: marker=0, prefix, schema, CRC16, guard, and `$10..$13 == STORAGE_CRC`; saves `-8.5f` / `-1.19M` cyc on all saves).
  - `8fd41c1eb` — **A3:** Rewrite `StorageCheckReferences` with sequential `[hli]` + rolling bank-bit `rrc b` (5×–10× faster, identical validation) and add `StorageBuildMirroredAllocationMap` to reuse the just-validated `STORAGE_BITMAP` after `StorageMirrorAdmittedImage` (saves `-6.6f` to `-7.0f` on saves, `-4f` to `-5f` on cold load).
  - `2013025f1` — **A4:** Switch `rSVBK = 1` once outside `StorageCaptureGame`'s 2,934B WRAM1→SRAM copy (preserving `.write_game` fault-injection label) and 4×-unroll `StorageCompareImages` 64B read/compare loops (saves `-4f` on full saves, `-1f` on scoped saves).
- **A1 (Session-verified source) deferred:** Skipping mid-session source/PC-pool scans cannot detect silent SRAM payload/PC corruption with an unchanged header without explicitly approving an in-session trust boundary (cold boot still fully verified). Reported for explicit supervisor/owner decision before M8e-2b/2c.
- Performance before → after M8e-2a (CGB double speed, active interrupts):
  - Empty-PC unchanged save: `65f → 46f` (`-19f`; player `73f → 52f`)
  - Empty-PC scoped commit: `58f → 42f` (`-16f`)
  - Full-PC unchanged save: `114f → 95f` (`-19f`; player `128f → 106f`)
  - Full-PC 1-mon edit: `159f → 140f` (`-19f`)
  - Full-PC scoped commit: `107f → 90f` (`-17f`)
  - Cold load (empty / partial / full): `48f → 42f` / `75f → 70f` / `103f → 98f`
  - Live Tower/Factory opponent save (`CopyBTTrainer`): `67f → 49f` empty, `122f → 104f` full
  - Live Tower defeat save: `74f → 53f` empty (`264f → 240f` total), `129f → 108f` full (`312f → 288f` total)
  - Live Tower quick-save/quit: `68f → 49f` empty, `125f → 105f` full (`264f → 240f` total)
- Memory & builds: Production ROM SHA-256 `18d41aef5261e4d040f396a46dd03110512348a1699dfd7a6101e18428818b3e`; all 5 RGBDS 0.7.0 configs build cleanly with zero warnings; total ROM free `487,765` B (`-114B` ROMX), ROM0 free `212` B (`169` B contiguous, `+0B` ROM0), `+0B` linked WRAM/HRAM/SRAM.
- Verification: `test_storage_images.py` + `test_m8b2.py` + `test_smoke.py` (**317/317 passed**), `benchmark.py --repeats 3` (**`27 / 9 / 9 / 191`**), `benchmark_storage.py`, `benchmark_facilities.py --repeats 3`. Move Reminder (`32f` at 250 moves) and battle code untouched (reused M8d-3 evidence). Known Gauntlet EXP xfail and 2 M8b items retained for M9.
- M8e-2b (incremental GF(2) CRC32) and M8e-2c (ping-pong A/B + 2-generation PC reference safety) designs documented in `PORT_ANALYSIS.md`.
- Next task: stop for review of M8e-2a and M8e-2b/2c designs before beginning M8e-2b.

### M8e-2b — Session-verified storage and incremental GF(2) CRC32 (done, awaiting review)

- Starting commit: `2f7a4d495` (approved M8e-2a). Eager mirroring retained throughout M8e-2b.
- Implementation commits:
  - `5e9432a48` — **M8e-2b-1 (A1):** Added 12-byte WRAM5 session state (`wStorageSessionMagic/Bank/Gen/CRC/Flags`, cleared by `ClearWRAM` on boot/reset and explicitly invalidated on preview/load/new-game/abort/repair/commit entry; recorded only after full load or mirrored commit). Warm saves verify Image A's full envelope (`StorageCheckEnvelope`) + gen/CRC match, skipping `StorageCompareImages`, `StorageCheckOwnerPayload` #1, and `StorageScanPool` × 2 while preserving original Pool CRC32/parity (never legitimising PC-record corruption).
  - `af08674c1` — **M8e-2b-2 (Incremental GF(2) CRC32):** Added `wStorageDraftCRC` (4B in WRAM5, total `+16B` WRAM5 = exact allowance), 1,664B precomputed GF(2) shift matrices (`engine/pc/storage_crc32_matrices.asm` in `SECTION "Storage CRC32 Shift", ROMX`), `StorageCRC32ShiftZeros`, and `StorageCRC32DraftSpanXor`, wired into `StorageProdSaveOptions`, `StorageProdSaveTowerFactory`, and `StorageProdSaveTowerFactoryOptions` (falling back to full `StorageCRC32` if any PC pool changes).
  - Tightened `StorageBeginIncrementalTransaction` to retain Image A `StorageCheckEnvelope` (ensuring silent Image A payload corruption is caught before overwriting Image B) and added `tests/emulator/test_m8e2b.py`.
- Performance progression (M8e-2a → A1 alone → A1 + Incremental CRC32, CGB double speed, active interrupts):
  - Empty-PC unchanged save: `46f → 40f → 40f` (player `52f → 45f`)
  - Full-PC (320) unchanged save: `95f → 43f → 43f` (`-52f`; player `106f → 48f`, `-58f`)
  - Full-PC (320) 1-mon edit: `140f → 88f → 88f` (`-52f`)
  - Empty-PC `SaveOptions`: `42f → 35f → 28f` (`-14f`)
  - Full-PC `SaveOptions`: `90f → 38f → 31f` (`-59f`)
  - Live Tower/Factory opponent save (`CopyBTTrainer`): `49f → 36f` empty / `104f → 39f` full (`-65f` full!)
  - Live Factory entry (`BattleFactory_SaveTeam`): `49f → 36f` empty / `104f → 40f` full (`_total_to_factory_menu` `240f → 168f`!)
  - Live Tower defeat save: `53f → 46f` empty / `108f → 49f` full (`_total_defeat_route` `288f → 240f`!)
  - Live Tower quick-save & quit: `49f → 37f` empty / `105f → 41f` full (`_total_quicksave_quit` `240f → 168f`!)
  - Remaining PC occupancy dependence: **`+3f`** (down from `+48f`).
- Memory & builds: Production ROM SHA-256 `1b7e2ebde908c621c2c2252b734f7e6b6a84e634b6f39b3c4967a36c18795837`; all 6 RGBDS 0.7.0 builds (`production`, `movedev`, `fixtures`, `static`, `staticmoves`, `tests/storage/storage.gbc`) build cleanly with zero warnings; total ROM free `485,467` B (`-2,298B` ROMX), ROM0 free `212` B (`169` B contiguous, `+0B`), WRAM5 `+16B` (`18B` remaining free), `+0B` WRAM0/HRAM/SRAM.
- Verification: `test_m8e2b.py` (2/2: assembly CRC32 oracle bit-for-bit vs `zlib.crc32` + `StorageCRC32`; A1 lifecycle + Image A & PC-record corruption non-legitimisation + COW parity repair), `test_storage_images.py` (301/301 incl. `test_exclusive_layout_and_unchanged_live_ram`), `test_m8b2.py` + `test_smoke.py` (14/14), `benchmark.py --repeats 3` (`27 / 9 / 9 / 191`). Move Reminder (`32f`) and battle code untouched. Known Gauntlet EXP xfail and 2 M8b items retained for M9.
- Next task: stop for supervisor review of M8e-2b and refined M8e-2c ping-pong design before beginning M8e-2c.

### M8e-2c — Ping-pong A/B save architecture (done, awaiting review)

- Starting commit: `9d94cb754` (provisionally approved M8e-2b).
- Implementation commits:
  - `4b27c21cb` — **M8e-2b Gap 2A fix:** Added `StorageVerifyWorkingSpans`, `StorageVerifyOptionsSpans`, and `StorageVerifyTowerFactorySpans` to independently verify all written incremental capture bytes against their live/working sources before updating `wStorageDraftCRC`.
  - `6c500e93c` — Added `StorageCheckCommittedHeader` newest-first generation ordering in `StorageSelectCommittedImage.differ` and alternating A/B (`bank 0` or `1`) session verification (`StorageSessionRecordBank`, `StorageSelectSessionFast`).
  - `a7b8490e2` — Implemented alternating A/B ping-pong commits, `StorageCountTotalFreeSlots`, 4-root union allocation (`StorageBuildAdmittedAllocationMap(3)`), bounded post-commit auto-mirror (`free <= MIN_MONDB_SLACK + 4 = 14`), ping-pong cold load (`StorageRestorePingPongCommitted`), and updated `StorageLoadRestoredStatic` & `StorageCommittedBank` to use the active alternating bank.
  - Aligned production `StorageCommitDraft` to ping-pong (keeping standalone `STORAGE_FIXED_SECTION` eager-mirrored for isolated mirror tests) and added `tests/emulator/test_m8e2c.py`.
- Measured M8e-2c performance (CGB double speed, active interrupts, 3 repeats; M8e-1 → M8e-2b → M8e-2c):
  - Empty-PC `SaveOptions`: `58f → 28f →` **`17f`** (`2.46M` cyc, `3.4×` faster than M8e-1)
  - Full-PC `SaveOptions`: `107f → 31f →` **`22f`** (`3.14M` cyc, `4.9×` faster than M8e-1)
  - Empty-PC unchanged save: `65f → 40f →` **`29f`** (`4.12M` cyc; player `73f → 45f →` **`32f`**)
  - Full-PC unchanged save: `114f → 43f →` **`34f`** (`4.79M` cyc; player `128f → 48f →` **`38f`**)
  - Full-PC 1-mon edit: `159f → 88f →` **`79f`** (`11.14M` cyc)
  - Cold load (empty / partial / full): `48f/75f/103f → 42f/70f/98f →` **`24f / 52f / 80f`** (`-23f` to `-24f`!)
  - Live Tower/Factory opponent save (`CopyBTTrainer` / `BattleFactory_SaveTeam`): `67f/122f → 36f/39f →` **`24f` empty / `29f–30f` full** (`4.2×` faster full PC!)
  - Live Tower defeat save: `74f/129f → 46f/49f →` **`33f` (`216f` tot) / `39f` (`216f` tot)**
  - Live Tower quick-save & quit: `68f/125f → 37f/41f →` **`26f` (`144f` tot) / `31f` (`168f` tot)**
- Remaining bottlenecks (Section 12): In empty `SaveOptions` (`17f`), `~8.5f` is Image A/B source `StorageCheckEnvelope` (full 6,190B CRC32), `~3.7f` is `StorageCopySelectedToDraft` (6,222B copy), and `~4.8f` is `StorageCheckOwnerPayload` + `StorageBuildAdmittedAllocationMap(3)` + capture/header. Reaching `4–6f` scoped / `7–10f` manual would require either skipping full source CRC32 on warm sessions (needs explicit owner approval of the trust-boundary trade-off) or a faster CRC32 / smaller image copy.
- Memory & builds: Production ROM SHA-256 `185bce93f0c0823e0eb8d7810f552d4d4cc2f22b258d3a64e7c481afcde333c6`; all 6 RGBDS 0.7.0 builds clean with zero warnings; total ROM free `484,996` B (`-471B` ROMX vs M8e-2b), ROM0 free `212` B (`169` B contiguous, `+0B`), `+0B` linked RAM beyond M8e-2b's 16B WRAM5.
- Verification: **323/323 passed** (`test_m8e2c.py` 4/4, `test_m8e2b.py` 2/2, `test_m8b2.py` 13/13, `test_smoke.py` 1/1, `test_storage_images.py` 303/303), `benchmark.py --repeats 3` (`27 / 9 / 9 / 191`), `benchmark_storage.py`, `benchmark_facilities.py --repeats 3`. Known Gauntlet EXP xfail and 2 M8b items retained for M9.
- Next task: stop for supervisor review of M8e-2c before beginning M8e-2d.

### M8e-2d — Integrated production storage verification and M8e-2e design (done, awaiting review)

- Starting commit: `c338844df` (provisionally approved M8e-2c). No performance optimisations implemented during M8e-2d.
- **Correctness defects discovered and fixed (`d54124b30`):**
  1. **Pre-commit allocation pressure under ping-pong (`StorageReclaimPingPongSlack`):** With 320 stored Pokémon (28 spare), 13 edits + commit left `free = 15 > 14` (unmirrored ping-pong), reducing subsequent unsaved COW edit capacity from 18 to 5. Added `StorageReclaimPingPongSlack` (called on `StorageCOWPutRecord` `A=1` in `StorageProdWriteRecord` and in `StorageProdRebuildMap` when unmirrored & `free < 28`), which mirrors the **already-committed** newest image `G` onto `G-1` (never committing unsaved working state `W`), rebuilds `STORAGE_ALLOCATION = G ∪ W`, and restores the exact 18-edit pre-ping-pong ceiling with zero hidden saves.
  2. **Valid peer header + corrupt PC directory on cold load (`StorageProdLoad.selected`):** If `StorageRestorePingPongCommitted` fails `StorageBuildAdmittedAllocationMap(3)` due to a corrupt peer PC directory, it now falls back to `.restore_mirror` (`StorageRestoreSelectedCommitted`) instead of aborting load of a healthy `G`.
  3. **Valid peer header + corrupt PC directory on commit (`StorageCommitDraft`):** If `StorageBuildAdmittedAllocationMap(3)` fails after `$a5` publication, it now jumps to `.mirror_now` (repairing the corrupt peer with healthy `G+1`) instead of `.degraded_pop`.
  4. **Stale session metadata on fallback (`StorageSelectSessionFast.fallback`):** Now calls `StorageSessionInvalidate` before falling back to `StorageSelectCommittedImage`.
- **Production verification suite (`b30220834`, `tests/emulator/test_m8e2d.py` — 6/6 passed on actual production & movedev ROMs with genuine cold boots from 32 KiB SRAM):**
  - Production interruption matrix in BOTH `A→B` and `B→A` directions across manual, options, Tower/Factory, combined options/facility, PC-edit, and auto-mirror saves at all 13 boundaries (draft invalidation, mid-copy, capture, independent write verify, incremental/full CRC32, header writes, pre-`$a5`, post-`$a5`, allocation rebuild, session record, auto-mirror prepare & publish).
  - Exact 4-root allocation pressure sequence (320→13→commit→18 unsaved edits + cold-boot proof of zero hidden save), exact 15/14/13 auto-mirror boundaries, valid-peer-header + corrupt-body/directory handling, previous-generation recoverability matrix (incl. wraparound `$ffffffff→0` and equal-gen divergence), movedev extended-word shared/unique parity repair, session lifecycle, independent write verification across all 3 incremental scoped captures, and cross-pool unchanged-record corruption non-legitimisation.
- **Verification totals (explicitly separating production/movedev from standalone `STORAGE_FIXED_SECTION`):**
  - Production/movedev: **63/63 passed** (`test_m8e2d.py` 6/6, `test_m8e2c.py` 4/4, `test_m8e2b.py` 2/2, `test_m8b2.py` 13/13, `test_smoke.py` 1/1, `test_m6c.py` 7/7 movedev, `test_m5d2c.py` 30/30 movedev).
  - Standalone eager-mirror kernel (`tests/storage/storage.gbc`): **303/303 passed** (`test_storage_images.py`).
  - Performance regressions: **zero regression** (`benchmark.py --repeats 3` = `27 / 9 / 9 / 191`; `benchmark_storage.py` = `29f/34f` manual, `17f/22f` `SaveOptions`, `24f/52f/80f` cold load, `79f` 1-mon edit; `benchmark_facilities.py --repeats 3` = `24f/29f–30f` Tower/Factory opponent save, `33f/39f` Tower defeat, `26f/31f` Tower quick-save/quit; Move Reminder `32f` untouched).
- **Memory & builds:** Production ROM SHA-256 `569ba5c4a29e8bcf205f4e8f6ad649b0263fbcc2a58fa06a1efe432ce7168e0d`; all 6 RGBDS 0.7.0 builds clean with zero warnings; total ROM free `484,853` B (`-143B` ROMX vs M8e-2c), ROM0 free `212` B (`169` B contiguous, `+0B`), `+0B` linked RAM.
- **M8e-2e performance design:** Documented in `PORT_ANALYSIS.md` with measured inclusive/exclusive cycle breakdowns for Candidates A–F and recommended implementation order.
- Next task: stop for supervisor review of M8e-2d and M8e-2e design before beginning M8e-2e.

### M8e-2e — Targeted storage performance optimisation (done, awaiting review)

- Starting commit: `592c55e78` (approved M8e-2d). Implemented Candidates D, A, B, E independently in exact approved order without weakening source `StorageCheckEnvelope`, owner validation, CRC/parity, or session trust boundaries (Candidate C rejected; Candidate F covered by Candidate A; zero HRAM borrowing; zero `di`).
- **Implementation commits:**
  - `84b29bc30` — **Candidate D:** Added `StorageCompareDirectories` (exact 528B byte-for-byte comparison) and `StorageBuildCommitAllocationMap`, reusing `STORAGE_BITMAP` (freshly validated by `StorageGeneratePoolMetadata` in the same `StorageCommitDraft`) and falling back to full `StorageCheckReferences` + merge whenever any byte differs. Full-PC `SaveOptions` `22f → 18f` (`-557K` cyc), full-PC unchanged manual `34f → 30f` (`-557K` cyc, player `38f → 33f`), full-PC 1-mon edit `79f → 77f`, PC-occupancy delta `+5f → +1f`.
  - `4ec9eea7c` — **Candidate A:** Register-only 16× unrolled `StorageCRC32Update` (`c0=B, c1=C`, `155.9` cyc/byte vs `192`, zero `di`, zero HRAM, `<= 2` stack words). `StorageCRC32` × 2 `2.38M → 1.93M` cyc (`-450K` cyc / `-3.2f`); `SaveOptions` `17f/18f → 15f/16f`; manual `29f/30f → 26f/26f`; full 1-mon edit `77f → 72f` (`-721K` cyc); cold load `24f/52f/80f → 22f/49f/76f`.
  - `f580714b2` — **Candidate B:** 8× unrolled `StorageCopySelectedToDraft` 64B chunks (`-196,608` cyc = `-1.40f` on every save; `SaveOptions` `15f/16f → 14f/15f`, manual `26f/26f → 24f/25f`, full 1-mon edit `72f → 70f`).
  - `99a637303` — **Candidate E:** 8× unrolled `StorageCaptureGame` (2,934B WRAM1→SRAM) and `StorageTransferWorkingSpans` 48B chunks (`-134,956` cyc = `-0.96f` on manual saves, `-66,800` cyc on cold load; manual `24f/25f → 23f/24f`, player `27f/28f → 26f/27f`, full 1-mon edit `70f → 69f`).
  - `a197c3a54` & `4337a481b` — Added `tests/emulator/test_m8e2e.py` (exhaustive CRC32 assembly oracle + active VBlank interrupts, equal-occupancy differing refs, unsaved `W` protection, `.write64` A→B/B→A cold-boot interruptions) and updated `StoreTrace` & `test_m8e2d.py` hooks for the unrolled sites.
- **Consolidated M8e-2e performance (M8e-2d → M8e-2e, CGB double speed, active interrupts, 3 repeats):**
  - Empty / Partial / Full `SaveOptions`: `17f / 19f / 22f →` **`14f / 14f / 15f`** (`2.04M / 2.10M / 2.16M` cyc)
  - Empty / Partial / Full unchanged manual save: `29f / 31f / 34f →` **`23f / 24f / 24f`** (player `32f / 35f / 38f →` **`26f / 26f / 27f`**)
  - Full-PC 1-mon edit: `79f →` **`69f`** (`9.79M` cyc; partial 1-pool edit `54f →` **`46f`**)
  - Cold load (empty / partial / full): `24f / 52f / 80f →` **`22f / 49f / 76f`**
  - Live Tower/Factory opponent save (`CopyBTTrainer` / `BattleFactory_SaveTeam`): `24f / 29f–30f →` **`20f / 21f`** (isolated `17f / 18f`; `_total_to_factory_menu` full PC `168f → 144f`, identical to empty PC!)
  - Live Tower defeat save: `33f / 39f →` **`27f / 28f`** (`216f` total)
  - Live Tower quick-save & quit: `26f / 31f →` **`21f / 22f`** (`_total_quicksave_quit` full PC `168f → 144f`, identical to empty PC!)
  - Gameplay: **`27 / 9 / 9 / 191`** (`[27,27,27] / [9,9,9] / [9,9,9] / [191,191,191]`); Move Reminder `32f` untouched.
- **Verification totals:** **66/66 production/movedev passed** (`test_m8e2e.py` 3/3, `test_m8e2d.py` 6/6, `test_m8e2c.py` 4/4, `test_m8e2b.py` 2/2, `test_m8b2.py` 13/13, `test_smoke.py` 1/1, `test_m6c.py` 7/7 movedev, `test_m5d2c.py` 30/30 movedev) + **303/303 standalone eager-mirror kernel passed** (`test_storage_images.py`). All 6 RGBDS 0.7.0 builds clean with 0 warnings. Known Gauntlet EXP xfail and 2 M8b items retained for M9.
- **Memory & builds:** Production ROM SHA-256 `3798b5daba223648ea1d6f4bce50e09a2afadc75bc5bc04a03a0fc631bf72c26`; total ROM free `483,778` B (`-1,075B` ROMX vs M8e-2d), ROM0 free `212` B (`169` B contiguous, `+0B`), `+0B` linked WRAM0/WRAMX/HRAM/SRAM.
- Next task: stop for supervisor review of M8e-2e before beginning M8e-3.

### M8e-3 — Consolidated performance verification and owner playtesting preparation (automated verification complete; owner playtesting pending)

- Starting commit: `8356a2dd1` (approved M8e-2e). Production ROM unchanged (`3798b5daba223648ea1d6f4bce50e09a2afadc75bc5bc04a03a0fc631bf72c26`), all 6 RGBDS 0.7.0 builds clean with 0 warnings.
- **M8e-2e verification completeness closure (`04f04903e`):** Added `test_m8e3_gap_closures` in `tests/emulator/test_m8e2e.py` verifying stale `STORAGE_BITMAP` garbage overwrite, corrupted working directory rejection during `StorageProdSaveOptions` (leaving allocation disabled), and mid-mirror interruption of `StorageReclaimPingPongSlack` recovering intact `G` on genuine cold boot.
- **Consolidated M8 benchmarks (CGB double speed, active interrupts, 3 repeats):**
  - Gameplay: **`27 / 9 / 9 / 191`** (`[27,27,27] / [9,9,9] / [9,9,9] / [191,191,191]`).
  - Move Reminder: **`32f`** (`4,573,764` cyc at 250 source moves, `248` offered; typical 16 moves `0f` / `134,544` cyc).
  - Storage (empty / partial / full 320 PC): `SaveOptions` **`14f / 14f / 15f`**; unchanged manual **`23f / 24f / 24f`** (player **`26f / 26f / 27f`**); first save blank SRAM **`34f / 57f / 81f`**; 1-mon edit 1-pool **`46f`** / 2-pool **`69f`**; cold load **`22f / 49f / 76f`**; heavy 14-edit auto-mirror save **`84f`** (`11f` mirror); pre-allocation slack reclamation **`14f`** (`StorageProdWriteRecord` `19f`).
  - Live facilities (empty / full 320 PC): Tower/Factory opponent save **`20f / 21f`** (isolated `17f / 18f`; `_total_to_factory_menu` `144f / 144f`), Tower defeat **`27f / 28f`** (`216f` total), Tower quick-save & quit **`21f / 22f`** (`144f / 144f` total).
- **Consolidated regression counts (production ROM `3798b5daba223648ea1d6f4bce50e09a2afadc75bc5bc04a03a0fc631bf72c26`):**
  - Production/movedev storage & recovery: **67/67 passed** (`test_m8e2e.py` 4/4, `test_m8e2d.py` 6/6, `test_m8e2c.py` 4/4, `test_m8e2b.py` 2/2, `test_m8b2.py` 13/13, `test_smoke.py` 1/1, `test_m6c.py` 7/7 movedev, `test_m5d2c.py` 30/30 movedev).
  - Standalone eager-mirror storage kernel (`tests/storage/storage.gbc`): **303/303 passed** (`test_storage_images.py`).
  - Battle, Move Reminder, and save/reload (`test_battle.py`, `test_m8d2.py`, `test_m6br.py`, `test_save_reload.py`): **68 passed, 1 expected failure (Grand Gauntlet EXP), 28 skipped (movedev-only), 1 environment error** (`test_m6br.py::test_egg_inherits_every_tm_and_hm_the_species_can_learn_from_a_parent` requires absent `build/baseline/johtofrontier.sym`, not a ROM defect).
- **Final memory availability:** Total ROM free `483,778` B; ROM0 free `212` B (`169` B contiguous at `$3f57-$3fff`); WRAM0 `26` B; WRAMX `8/2/0/0/18/0/0` B; HRAM `0` B; SRAM `6/100/14/14` (`134` B).
- **Retained for M9:** Grand Gauntlet EXP xfail, 2 outstanding M8b interactive verification items (Factory full interactive exchange menu & Tower defeat reload cold-boot script edge), and full migration-wide acceptance gate.
- Next task: await supervisor review and project-owner playtesting feedback on `johtofrontier.gbc` (`3798b5daba223648ea1d6f4bce50e09a2afadc75bc5bc04a03a0fc631bf72c26`). Do not begin M9 until approved.

### M8e-3R — Owner-reported PC save/duplication and battle accuracy corrective milestone (done, awaiting review and renewed owner playtesting)

- Starting checkpoint: `94c41613b` (`johtofrontier.gbc` SHA-256 `3798b5daba223648ea1d6f4bce50e09a2afadc75bc5bc04a03a0fc631bf72c26`). Final M8 acceptance suspended until supervisor review and renewed owner playtesting confirm all fixes.
- **Root causes identified & fixed (none caused by M8e-2e Candidates A/B/D/E or ping-pong):**
  1. **PC withdraw missing `$ff` party terminator (`76fa62fcb`, earliest affected: `7e7f9100b` M3d-4b.2b):** `SetStorageBoxPointer` (`engine/pc/bills_pc.asm`) incremented `wPartyCount` and wrote the withdrawn Pokémon into `wPartySpecies[c-1]` without writing `$ff` to `wPartySpecies[c]`. After any cold load (`StorageLoadGame` zeroes `wPartySpecies[count+1..5]`) or first-time party growth, `StorageCaptureGame.check_end` rejected saves (`StorageReferenceFailure`). Fixed by writing `-1` to `wPartySpecies[wPartyCount]` on append, plus checking carry after `ReleaseBoxSlot` in `SwapStorageBoxSlots` so a refused release never duplicates into the party.
  2. **Live save abort overwriting working PC directory (`76fa62fcb`, `883fd0c35`, earliest affected: `7e7f9100b` M3d-4b.2b):** `StorageAbortTransaction` called `StorageRecoverCommitted` → `StorageTransferWorking(restore=1)`, overwriting `sNewBox1..16` (Span 0) with the last committed PC directory while leaving `wPartyMons` untouched—causing withdrawn Pokémon to reappear in the PC as duplicates (and deposited Pokémon to vanish). Fixed `StorageRecoverCommitted` to mirror `G`, restore only non-PC working spans (Spans 1–8: Mail/Factory/Tower/Link/Crystal/RTC) while preserving Span 0 (`sStorageDirectory`), and rebuild `STORAGE_ALLOCATION = A ∪ B ∪ W`; cold-boot repair (`StorageRepairAndRecover.healthy`) still restores all 9 spans via `StorageRestoreSelectedCommitted`.
  3. **Battle move accuracy always displaying `1%` (`29fb51699`, earliest affected: `d74e3bd67`/`a7c1f5c76`/`9aa8eb9d0` M5d-3 activation):** `UpdateMoveData` set `wCurSpecies = live_move_handle`, then called `GetMoveName` → `DynGetMoveName` → `GetMoveWordName`, which overwrote `wCurSpecies` with the static move ID. `_MoveInfoBox` (`engine/battle/core3.asm`) and `ShowBattleMoveInfo` (`engine/battle/move_info.asm`) then passed that static ID to `move_field_1` (`DynGetMoveField`), which returned `A = 0` on unbound handles; `ConvertPercentages(0)` rounded `0.5` up to `1%` (and `PerfectAccuracyEffects` failed). Fixed `DynGetMoveName` (`engine/index/move_live.asm`) to restore `wCurSpecies = [wNamedObjectIndex]` (matching static `GetMoveName`), and updated `_MoveInfoBox` to read `[wCurPlayerMove]`.
  4. **Sure-hit ability live handle checks (`29fb51699`):** `SpeciesHasSureHitAbility`, `AI_EnemyMoveAccuracy` (`engine/battle/effect_commands_far.asm`), and `surefire_ability` (`macros/scripts/events.asm`) called `IsInByteArray` on live species handles and compared raw move bytes. Converted to `is_live_in_list` and `live_move_to_static`/`cp_move` so all 10 sure-hit abilities (e.g., Aerodactyl Stonebound/Stonefall, Dream Gaze Hypnosis) work in both display and `_BattleCommand_CheckHit`.
- **New regression suites (`d7fd126fc`):**
  - `tests/emulator/test_m8e3r_pc_conservation.py` (**5/5 passed**): end-to-end real Bill's PC UI deposit/cold-boot/withdraw/save conservation; failed-save preservation (no duplication on withdraw-abort, no loss on deposit-abort, retry succeeds, cold boot recovers last committed gen, refused `ReleaseBoxSlot` blocked); repeated deposits/withdrawals, same-box/cross-box moves, occupied-slot swaps, alternating A/B ping-pong saves, scoped `SaveOptions` after PC edits; full 320-slot conservation + auto-mirror + pre-alloc slack reclamation; `movedev` extended species & moves (> 255).
  - `tests/emulator/test_m8e3r_accuracy.py` (**4/4 passed**): `MoveInfoBox` 100/90/80/70/50% accuracy, Swift `---`, Rain Thunder/Hurricane `100%`, sleeping target `---`, No Guard `---`, Aerodactyl Stonebound/Stonefall `---`, Noctowl Hypnosis `70%` parity with static ROM; deterministic `_BattleCommand_CheckHit` with controlled `BattleRandom`, accuracy/evasion stages, No Guard, and Aerodactyl Stonebound; `movedev` extended moves (> 255).
- **Regression & performance verification (final ROM `8c06c5efa16e734906fedf55ed1bea7d69f14ad8d47f76f2866e11b814737e70`):**
  - All 6 RGBDS 0.7.0 builds clean with 0 warnings (`production`, `movedev`, `fixtures`, `static`, `staticmoves`, `tests/storage/storage.gbc`).
  - Regression counts: **77/77** production/movedev storage, facility, conservation, accuracy, smoke, and save-reload tests (`test_m8e3r_pc_conservation.py` 5/5, `test_m8e3r_accuracy.py` 4/4, `test_m8e2e.py` 4/4, `test_m8e2d.py` 6/6, `test_m8e2c.py` 4/4, `test_m8e2b.py` 2/2, `test_m8b2.py` 13/13, `test_smoke.py` 1/1, `test_save_reload.py` 1/1, `movedev` `test_m6c.py` 7/7 + `test_m5d2c.py` 30/30); **303/303** standalone storage kernel (`test_storage_images.py`); **57 passed, 1 xfailed** (`test_battle.py`, known Grand Gauntlet EXP xfail preserved). Baseline breeding-test prerequisite (`build/baseline/johtofrontier.sym`) remains documented for M9.
  - Performance (zero regression vs M8e-3): gameplay `27 / 9 / 9 / 191` (3 repeats); Move Reminder `32f` (untouched); `SaveOptions` `14f / 14f / 15f`; unchanged manual `23f / 24f / 24f` (player `26f / 26f / 27f`); full 1-mon edit `69f`; cold load `22f / 49f / 76f`; live Tower/Factory opponent save `20f / 21f` (`144f / 144f` Factory entry & quit totals).
  - Memory: ROM free `483,645` B (`-133B` ROMX vs M8e-3), ROM0 free `212` B (`169` B contiguous, `+0B`), WRAM/HRAM/SRAM `+0B`.
- Next task: stop for supervisor review and renewed owner playtesting on `johtofrontier.gbc` (`8c06c5efa16e734906fedf55ed1bea7d69f14ad8d47f76f2866e11b814737e70`). Do not mark M8 accepted or begin M9 without explicit approval.

### M8e-3R2 — Owner-reported follower palette, Pokédex learnset, and recovery verification milestone (done, awaiting review and renewed owner playtesting)

- Starting checkpoint: `5906bda46` (`johtofrontier.gbc` SHA-256 `8c06c5efa16e734906fedf55ed1bea7d69f14ad8d47f76f2866e11b814737e70`). M8e-3R provisionally approved; final M8 acceptance remains suspended pending supervisor review and renewed owner playtesting. M9 not started.
- **Root causes identified & fixed:**
  1. **Follower Pokémon appearing as a black shade (`92735c4b9`, earliest affected: `75bfe7d350`, active in production since M3d-4b.3 `717b91c46`):** In `LoadPartyFollower` (`engine/overworld/party_follower.asm`), `CheckShininess` left `B = HIGH(wPartyMonDVs)` (`$d2`/`$d3`). On static builds, `ld b, 0; ld c, a; add hl, bc` zeroed `B`, but on `DYNAMIC_SPECIES`, `DynGetIconPalByte` preserved `BC`, leaving `B = $d2/$d3` before `ld hl, MonMenuIconPalToNPCPalTable; add hl, bc`. That indexed garbage ROM (`palIndex=$0d` instead of `$06` `PAL_NPC_RED`), rendering the follower sprite as a dark/black shade. Fixed by adding `ld b, 0` before the table index.
  2. **Blank Pokédex learnset pages & broken Evolution page (`ab1654cfc`, earliest affected: `8f3e51587` M3b, `717b91c46` M3d-4b.3, `9a37f21ef` M5b):**
     - `Pokedex_Calc_LvlMovesPtr` (`engine/pokedex/pokedex_moves_page.asm`) indexed `EvosAttacksPointers` directly with a live species handle and used `.SkipEvoBytes`, which stopped at the `$00` high byte of 16-bit evolution target words (`EVOLVE_LEVEL` / `EVOLVE_ITEM` / `EVOLVE_TRADE` / `EVOLVE_HAPPINESS` / `EVOLVE_STAT`), causing every evolving species' level-up learnset to read as empty. Migrated to `DynGetEvosAttacks` + `newfarcall SkipSpeciesEvolutions`.
     - `Pokedex_Calc_EggMovesPtr` indexed `EggMovePointers` directly with a live species handle. Migrated to `DynGetEggMoves`.
     - `Pokedex_Print_NextLvlMoves` and `Pokedex_Print_Egg_moves` read 1-byte move IDs and called `GetMoveName` (which failed on 16-bit move words and extended moves > 255). Updated to read 16-bit move words, resolve names via `newfarcall GetMoveWordName` (zero move-handle allocations), and restore `wCurSpecies = [wTempSpecies]` on exit.
     - Related-interface audit found 5 remaining direct `EvosAttacksPointers` live-handle lookups in `engine/pokedex/pokedex_evolution_page.asm` (causing evolving species like Quilava to display `"Does Not Evolve"`). Migrated all 5 to `DynGetEvosAttacks`. All other `DynGetIconPalByte` and `EvosAttacksPointers` callers (`mon_icons.asm`, `overworld.asm`, `core2.asm`, `effect_commands.asm`, `item_effects.asm`, `party_menu.asm`, `mon_submenu.asm`) were audited and confirmed clean.
  3. **Cross-owner recovery consistency on live save abort (`72b22ca92`):** `StorageRecoverCommitted` (`engine/pc/storage_transactions.asm`) restored working spans 1–8 while preserving Span 0 (`sStorageDirectory`), which rolled back Span 1 (`sStorageMail`, Party Mail & Mailbox) out of sync with live `wPartyMons` (which holds `MAIL` items). Updated `StorageRecoverCommitted` to start at `StorageWorkingSpans + 14` (`ld b, 7`), preserving both Span 0 (`sStorageDirectory`) and Span 1 (`sStorageMail`) while still rolling back Spans 2–8 (Factory, Tower, Link, Crystal, RTC).
  4. **Noctowl Hypnosis (`DreamGazePokemon`) investigation:** Audited `git show c543b0a3a:data/abilities/accuracy_abilities/hypnotic_aura_mons.asm` and `git log -S NOCTOWL -- data/abilities/`. `DreamGazePokemon` was already empty (`; db DROWZEE`, `; db HYPNO`, `db -1`) at pre-migration baseline `c543b0a3a`, and `NOCTOWL` was commented out before migration (commit `ae62518d03`). Confirmed deliberate pre-migration design; left untouched.
- **New regression suites (`e6c8ca16a`):**
  - `tests/emulator/test_m8e3r2_follower_palette.py` (**3/3 passed**): 5 species × normal & shiny exact OBP/sprite-attribute parity vs `johtofrontier_static.gbc`; lead swap, deposit/withdraw lead, building transition, visibility toggle, post-battle, cold boot; `movedev` extended species 256/260/331 × normal & shiny.
  - `tests/emulator/test_m8e3r2_pokedex_learnsets.py` (**3/3 passed**): 16 species/category/page cases (Quilava, Typhlosion, Feraligatr, Pikachu, Mew; level-up, egg, TM/HM, Move Tutor; page 0 & 1 scrolling; empty-list `None`) exact tilemap parity vs `johtofrontier_static.gbc`; end-to-end Start→Pokédex UI navigation to Moves & Evolution pages after PC deposit + cold boot, category switching, post-battle; `movedev` extended species 256 + mixed standard/extended moves (`Thunderbolt`/`FIXMOVE256`/`FIXMOVE4095`) with 0 move-handle allocations.
  - `tests/emulator/test_m8e3r2_recovery.py` (**3/3 passed**): deposit-only cold-boot real Bill's PC UI sequence; `A ∪ B ∪ W` PC allocation safety across repeated failed saves + swaps/moves/withdraw/deposit before retry; cross-owner Mail preservation + Tower rollback on live save abort.
- **Regression & performance verification (final ROM `470f1297708502e7c9c83cecd940ea2906d63cb7bc96bf43c95341087d36d0ee`):**
  - All 6 RGBDS 0.7.0 builds clean with 0 warnings (`production`, `movedev`, `fixtures`, `static`, `staticmoves`, `tests/storage/storage.gbc`).
  - Regression counts: **560 passed, 1 skipped, 1 xfailed, 0 failed** (`test_m8e3r2_*` 9/9, `test_m8e3r_pc_conservation.py` + `test_m8e3r_accuracy.py` + `test_m8e2e.py` + `test_m8e2d.py` 19/19, `test_m8e2c.py` + `test_m8e2b.py` + `test_m8b2.py` + `test_smoke.py` + `test_save_reload.py` + `test_dex_flags.py` + `test_m3c.py` 135 passed / 1 skipped, `test_battle.py` 57 passed / 1 xfailed Grand Gauntlet EXP, `movedev` `test_m6c.py` + `test_m5d2c.py` 37/37, standalone `test_storage_images.py` 303/303). Baseline breeding-test prerequisite (`build/baseline/johtofrontier.sym`) remains documented for M9.
  - Performance (zero regression vs M8e-3R): gameplay `27 / 9 / 9 / 191` (3 repeats); Move Reminder `32f` (250 moves); `SaveOptions` `14f / 14f / 15f`; unchanged manual `23f / 24f / 24f` (player `26f / 26f / 27f`); full 1-mon edit `69f`; cold load `22f / 49f / 76f`; live Tower/Factory opponent save `20f / 21f` (`144f / 144f` Factory entry & quit totals); Pokédex learnsets `1f–3f` level-up (`1f–3f` static), `4f` Move Tutor (`4f` static), `6f` Mew TMs (`5f` static), `6f–9f` egg moves (`3f` static).
  - Memory: ROM free `483,753` B (`+108B` ROMX freed vs M8e-3R), ROM0 free `212` B (`169` B contiguous, `+0B`), WRAM/HRAM/SRAM `+0B`.
- Next task: stop for supervisor review and renewed owner playtesting on `johtofrontier.gbc` (`470f1297708502e7c9c83cecd940ea2906d63cb7bc96bf43c95341087d36d0ee`). Do not mark M8 accepted or begin M9 without explicit approval.

### M9 — Final migration acceptance (formally approved on December 11, 2026 — migration complete)

- **Formal M8 approval & owner playtesting:** M0–M8 (including M8e-3R and M8e-3R2 at `565ec5b70`, SHA-256 `470f1297708502e7c9c83cecd940ea2906d63cb7bc96bf43c95341087d36d0ee`) formally approved by supervisor and project owner. Owner manual playtesting confirmed follower Pokémon palettes, lead swaps, building transitions, Pokédex level-up/egg/TM/HM/Tutor/evolution pages, move list scrolling, battle move accuracy, PC deposits/withdrawals/saving, and Battle Tower functionality/responsiveness.
- **Corrective implementation commits (`9fda7497b`, `ec104fb56`):**
  1. `9fda7497b` — Fixed six genuine remaining live-handle / extended-species defects uncovered during the Section 10 integration audit and Section 7 `movedev` cold-boot test (zero RAM/ROM0/save-format changes; `+35B` ROMX freed; `static` and `storage.gbc` byte-identical):
     - `engine/abilities/send_out_popup.asm` (`SendOutAbilityPopup`): `call IsInByteArray` → `is_live_in_list` (Gale Wings / Prankster popups).
     - `engine/abilities/turn_end_abilities.asm` (`TurnEndAbilities.Check` `.raw`): `call IsInByteArray` → `is_live_in_list` (Tenacity, Solar Power HP loss, Recovery, Speed Boost, Harvest).
     - `engine/battle/ai/scoring.asm` (`DoesPokemonHaveUberImmunity`): `call IsInByteArray` → `is_live_in_list`.
     - `engine/battle/effect_commands_far.asm` (`PriorityAbilityPopup`): `live_move_to_static` once + `cp IRON_HEAD`/`cp ZEN_HEADBUTT` and `is_live_in_list` for both Preempt species lists.
     - `engine/battle/ai/layers/ai_smart.asm` (`AI_Smart_KingsShield`): `live_move_to_static` once + `cp PROTECT`/`cp KINGS_SHIELD`.
     - `engine/pc/storage_static_load.asm` (`StorageCheckStaticPayload`): under `DYNAMIC_SPECIES`, validate palette override keys (`$ba3`), Battle Tower history (`$1699`), Mail species (`.mail`), and Battle Factory snapshots (`.snapshot`) via `StorageMemberCheck` instead of static `< EGG` / `high == 0` checks so saves with extended species (> 253) load cleanly on cold boot.
  2. `ec104fb56` — Added `tests/emulator/test_m9_integration_fixes.py` (4/4), `tests/emulator/test_m9_facilities.py` (3/3), and updated two stale pre-M8e test expectations (`test_m3d4b2.py` hook `StorageProdSaveTowerFactory.body + 16`; `test_m5b.py` Pokédex comparison against `johtofrontier_static.gbc` with live species handles).
- **Final RGBDS 0.7.0 clean builds (zero warnings across all 7 configurations):**
  - Production `johtofrontier.gbc`: `7984f01d07979a74139febec6ad42d7707042c9cd9ef4de0c051845e58ca6786` (`sym`: `0aee6acd...`)
  - Debug `johtofrontier_debug.gbc`: `f88491e8d5eac3ca8a13293812a873322bb1b01447e10fa68d994cf090676614` (`sym`: `5a8fc94e...`)
  - `movedev` `johtofrontier_movedev.gbc`: `68d0f05f78d68b00ab177a90c49d553420cdaf6c6513b2e3d7eac1b2d102c8d9` (`sym`: `712eab74...`)
  - `fixtures` `johtofrontier_fixtures.gbc`: `59cd36f0f78513474afd5e197cfa8a76aeb7dd8c650eb97f532de65c501d8427` (`sym`: `73950c10...`)
  - `static` `johtofrontier_static.gbc`: `275ab8e3033d0756dd2a3e5886cb1d69ce16fc77dee7692cde6e2d26cb294248` (`sym`: `e21c794a...`)
  - `staticmoves` `johtofrontier_staticmoves.gbc`: `88084d5f1ccfa9f5c23b653270e9d3280d3a3f7df7450730abf8f4b633eff648` (`sym`: `82c2e486...`)
  - Standalone storage kernel `tests/storage/storage.gbc`: `9214a89e8ca07bd7930c9e0a00dda80430513400880b9b7f99ac061b0a7e2246` (`sym`: `d9fc26e5...`)
- **Baseline breeding test resolution:** Reconstructed historical M5b static-move baseline `e2c61bd37` in git-ignored `build/baseline/` via `make baseline` (`tools/build_baseline.sh`; `johtofrontier.gbc` `64c6d32c...`, `johtofrontier.sym` `40510824...`). `test_m6br.py::test_egg_inherits_every_tm_and_hm_the_species_can_learn_from_a_parent` passed cleanly on production and `staticmoves`.
- **Grand Gauntlet EXP xfail investigation:** Confirmed pre-existing before migration (`maps/areas/BattlePlaza/asm/BattlePlazaGrandGauntletBattleRoom50.asm` is byte-identical to pre-migration baseline `c543b0a3a`; `FinishGrandGauntlet` omits `ApplyExpMode`/`ApplyExpShare` restoration unlike `GrandGauntletGiveUpPenalty`). Unrelated to migration and does not affect other facilities or ordinary EXP; retained as a documented pre-existing expected failure.
- **Full final regression matrix (on `7984f01d...`):**
  - Production smoke & harness (`test_harness.py`, `test_smoke.py`): **2 passed, 0 failed**.
  - Production regression (`test_save_reload.py`, `test_battle.py`): **58 passed, 1 xfailed (Grand Gauntlet EXP), 0 failed**.
  - Production migration (`test_m2a`..`test_m5c`, 22 files): **518 passed, 91 skipped (static/fixtures-only), 0 failed**.
  - Production moves (`test_m5d3`, `test_m5d1*`, `test_m5d2*`, 8 files): **78 passed, 68 skipped (movedev-only), 0 failed**.
  - Production M6/M7/extra (10 files incl. `test_m6br.py` breeding test, `test_capture_save.py`, `test_daycare.py`, `test_dex_flags.py`, `test_dynamic.py`, `test_protect_equivalence.py`): **66 passed, 219 skipped (movedev/fixtures-only), 0 failed**.
  - Production M8 all (12 files incl. M8b–M8e-3R2): **57 passed, 0 failed**.
  - M9 new acceptance (`test_m9_integration_fixes.py` 4/4, `test_m9_facilities.py` 3/3 incl. `movedev` extended interactive Factory exchange + cold boot): **7 passed, 0 failed**.
  - Debug build (`test_debug_gift_save.py` on `johtofrontier_debug.gbc`): **1 passed, 0 failed**.
  - Standalone eager-mirror storage kernel (`test_storage_images.py` on `tests/storage/storage.gbc`): **303 passed, 0 failed**.
  - `movedev` moves (`test_m5d1*`, `test_m5d2*`): **142 passed, 0 failed**.
  - `movedev` M6/M7/M8 (`test_m6a`..`test_m7`, `test_m8b2`, `test_m8c2`): **154 passed, 2 skipped (non-fixture comparison)**; 1 production-only `test_m8c2.py:157` assertion expects move `257` uninstalled (passes `6/6` on production; `257` is legitimately installed on `movedev`).
  - `fixtures` species (`test_dynamic`, `test_daycare`, `test_dex_flags`, `test_m3d4b3`, `test_m3d5`, `test_m4`, `test_m5a`): **250 passed, 1 skipped (release roster rule), 0 failed**.
  - `static` baseline (13 files): **430 passed, 0 failed**.
  - `staticmoves` baseline (5 files): **34 passed, 33 skipped (fixtures/movedev-only), 0 failed**.
  - Offline content tools & validators: **15/15 passed** (`test_content_tools.py` 9/9, `test_tower_arrival.py` 3/3 at 143f, `test_border_music.py`, `test_pokepic_palette.py`, `test_save_compat.py`).
- **Final performance & memory (on `7984f01d...`, CGB double speed, 3 repeats):**
  - Gameplay `27 / 9 / 9 / 191`; Move Reminder `32f` (250 moves); `SaveOptions` `14f/14f/15f`; unchanged manual `23f/24f/24f` (player `26f/26f/27f`); blank-SRAM first save `34f/57f/81f`; 1-mon edit `46f` (1-pool) / `69f` (2-pool); cold load `22f/49f/76f`; live Tower/Factory opponent save `20f/21f` (`144f` Factory entry & quit totals, `216f` Tower defeat total).
  - Memory: ROM free `483,788` B (`+35B` ROMX freed vs M8e-3R2), ROM0 `212` B (`169` B contiguous `$3f57-$3fff`), WRAM0 `26` B, WRAMX `8/2/0/0/18/0/0` B, HRAM `0` B, SRAM `6/100/14/14` (`134` B). Cartridge header: 2 MiB (`0x06`), MBC3+RTC+Battery (`0x10`), CGB-only (`0xC0`), 32 KiB SRAM (`0x03`), valid header & global checksums.
- **Post-migration projects (separate future work, documented only — not started):**
  1. PC expansion feasibility from 320 to 340 visible slots (32 KiB SRAM / 348 physical record pool constraint).
  2. Advanced save-system performance research (isolated branch).
  3. Pokédex expansion from 253 towards 331 Pokémon (within 2 MiB ROM).
  4. Widening relevant legacy Pokédex and script counters before they become limiting.
  5. New moves, abilities and gameplay content.
  6. Correction of the pre-existing Grand Gauntlet Floor-50 EXP issue.
- **M9 provisional-review follow-up (`7b764d8ca`, final ROM `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377`):**
  - Resolved `test_m8c2.py:157` `movedev` discrepancy: tests uninstalled hole `0x0120` (288) on both builds, keeps `0x0101` (257) as uninstalled on production, and verifies `0x0101` succeeds as an installed fixture move on `movedev` (**6/6 passed** on production and **6/6 passed** on `movedev`, **0 failures**).
  - Verified stale-test corrections: `test_m3d4b2.py` (`StorageProdSaveTowerFactory.body + 16`) passed **2/2** on production and **2/2** on `static`; `test_m5b.py` (comparing dynamic Pokédex move paths against independent static `johtofrontier_static.gbc` paths) passed **17/17 (4 skipped)** on production and **17/17 (4 skipped)** on `staticmoves`.
  - Audited and verified all 4 extended-species cold-load persistent owners (Battle Factory snapshots, Mail species, Palette override keys, Battle Tower history): caught and reproduced a leftover static `< EGG` / `high == 0` preflight loop in `StorageLoadPalettes` (`engine/pc/storage_other_owners.asm:206-220`), guarded it with `IF !DEF(DYNAMIC_SPECIES)` (`StorageCheckPalettes` already validates every word via `StorageMemberCheck`; `+27B` ROMX freed to `483,815` B, `+0B` RAM/ROM0, `static` and `storage.gbc` byte-identical), and verified `test_m9_extended_species_cold_load_mail_palettes_and_tower_history` + `test_m9_facilities.py` (**4/4 passed**).
  - Re-verified on final ROM `6c3a3665...` (all 7 RGBDS 0.7.0 builds clean, 0 warnings): `test_m9_*` + `test_m3d4b2` + `test_smoke` + `test_harness` + `test_save_reload` + `test_debug_gift_save` (**14/14**), `test_m8c2.py` (**6/6 prod, 6/6 movedev**), `test_m3c.py` + M8 storage/palette/recovery suites (**133/133**), and consolidated benchmarks (`27 / 9 / 9 / 191`, `14f/15f` `SaveOptions`, `23f/24f` manual, `26f/27f` player, `69f` 1-mon edit, `22f/49f/76f` cold load, `20f/21f` live Tower/Factory opponent save).
  - Final 7-build SHA-256 hashes at `7b764d8ca`:
    - `johtofrontier.gbc`: `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (`sym`: `aa4ea620...`)
    - `johtofrontier_debug.gbc`: `cad10e2e05d971f38f8229c6680888cc425574b47efd505e74c57cd61499c199` (`sym`: `f597c81f...`)
    - `johtofrontier_movedev.gbc`: `7b70b78a42bb9c6c166e24a65bce1f12dc05efa2605daacefd0c36f801f3b50c` (`sym`: `f6564b37...`)
    - `johtofrontier_fixtures.gbc`: `761e740dbf9700b462e8b6c50caeeacc14e217fb96c9bdee331ba673f052e757` (`sym`: `aea42c65...`)
    - `johtofrontier_static.gbc`: `275ab8e3033d0756dd2a3e5886cb1d69ce16fc77dee7692cde6e2d26cb294248` (`sym`: `e21c794a...`)
    - `johtofrontier_staticmoves.gbc`: `628ff5d214906fb4d2c025ee01e0eb5510d09aadd650fef7fe7e0a074bec7dc9` (`sym`: `0d7aca41...`)
    - `tests/storage/storage.gbc`: `9214a89e8ca07bd7930c9e0a00dda80430513400880b9b7f99ac061b0a7e2246` (`sym`: `d9fc26e5...`)
- **Final Acceptance & Closure:** M9 formally approved by supervisor at `4e10873b1` on **December 11, 2026** (local tag `16bit-migration-complete` at `4e10873b1`; accepted production ROM SHA-256 `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377`). All milestones M0 through M9 are officially accepted and the 16-bit migration project is closed.
- Next task: none — migration closed (await explicit owner authorisation before merging, pushing, or starting any separate post-migration project).
