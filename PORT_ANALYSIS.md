# Johto Frontier — Phase M0 analysis

**Current status (M8b-2 complete).** M0-M7 are approved at `2876c9e5e` (with Pokédex fixes at `95701b9d5`), M8a is approved at `a4c0daa8a`, M8b-1 is approved at `6fd9fb401`, and M8b-2 (redundant facility transaction elimination) is complete (awaiting review; M8b-3 not started). Production uses dynamic species handles (installed words through 512) and dynamic move handles (installed words through 4095); items stay static 8-bit IDs. Current production gameplay benchmarks are 27 / 13 / 13 / 198 frames; defeat storage dropped 251 -> 129f full PC (140 -> 74f empty) and quick-save-quit storage dropped 248 -> 125f full PC (135 -> 68f empty). PC expansion is postponed until after M9. Statements below that say species or move conversion is pending are superseded history, not current blockers. The sections that follow are the original M0 text and later dated records; their test counts are not rewritten.

**Recommendation for review** — Keep Johto Frontier as the base. Introduce shared lookup infrastructure, activate species first, validate it, then activate moves. Keep items byte-sized. The first design gate is a memory plan that preserves storage capacity, save recovery and live IDs. No engine changes are part of M0.

## Source anchors

- Target `000-Johto-Frontier` at `59979fd7ed785f898c224b9e4316fb2ea49be341`. WSL `rgbasm v0.7.0` matches the target minimum. Retain it and check macro syntax, bank calls and section placement against it.
- Read-only reference `C:\cygwin64\home\RaJah239\aaron`, branch `LevelScaling`, HEAD `1086a11b566aa9d29adbf6be4c8853f6065652e8`. Its minimum is RGBDS 0.9.0. Five pre-existing script mode differences were left alone. The tip includes later items, new storage, doubles and save changes.
- Reference history below gives specific revisions to inspect with `git -C ../aaron show <hash>`. Use the earlier diffs for intent and compare current readers before adapting them.

| Area | Reference commits |
|---|---|
| Generic machinery | `89ef80d48` WRAM, `39e953116` operations, `d41a39d05` home calls, `4182403f5` indirection, `c8f63bbdd` table adoption |
| Species | `9cd8a11f6` layout, `6140abe4e` conversions, `86c8d83aa` data, `11bdce768` pictures, `a009e45a9` names/palettes, `50f939ee2` cries/dex, `eeb87ed95` egg, `0131caa86` base identity |
| Species consumers | `352a199cd` trainers, `4238b3541` scripts, `7ea53a5ee` wild, `761319eb3` dex, `27472cf7b` Tower, `5bc7ae985` save, `4689fd9f6` old boxes, `c28d0102d` Hall of Fame, `a87fa115f` link |
| Moves | `cb34a07b5` layout, `4b05f19af` functions, `69774ce66` text, `e92c62af7` learning, `fe9f2ffb5` attributes, `4a1d0d3b2` animations, `526ad6de0` trainers, `8e21797f9` comparisons |
| Persistence and divergence | `dc20db5f8` forced collection, `878b6483a` move save, `0e802355b` old boxes, `f4c5b2f41` move link, `f54acb152` items, `008aae811` Newbox, `99345b183` old box root removal, `fe03dd60a` PC items, `4a554935d` doubles |

**Independence.** The species-only stage precedes `cb34a07b5`. Both conversions exist at `f4c5b2f41`, the direct parent of the item conversion. The two tables have separate namespaces, roots and lifetimes. Either domain can use words while the other still uses bytes if every mixed record has an explicit schema. Species first follows the proven ordering. Neither conversion requires a third table. Omit item wrappers, locks, GC, SRAM copies and item-high fields. Keep held items, wild drops, evolution stones, bags, rewards and TM item numbers as bytes. Convert the move *returned* by a TM lookup and the species *tested* by an item. Keep TM compatibility bits keyed by TM position.

## Representation and lifetime

- Constants, ROM identities, dex positions and durable external identities use stable words. Preserve existing order. Both enums currently run from 1 through 253 (MEWTWO and ZEN_HEADBUTT). Runtime party, battle and menu fields can retain one-byte handles. Compare two live handles only within one table and generation. Resolve once to a word for constant comparisons, ordering, range checks, ROM indexing and persistent keys. Avoid allocation in hot comparison loops.
- In `home/16bit.asm`, `GetPokemonIndexFromID` and `GetMoveIndexFromID` take A and return HL. The inverse functions take HL and return A, potentially collecting. Follow the code and signatures over the reversed macro header comments. Preserve BC/DE, ROM bank and rSVBK. Save banked inputs before switching. Adapt the target's call conventions. Keep allocation out of interrupts and nested collection.
- `macros/indirection.asm` and `home/indirection.asm` encode stride and zero/one origin, then runs of up to 255 records with bank and pointer. `LoadIndirectPointer` takes BC and A:HL, returns A:HL with Z for null. Use double indirection for pointer lists. Check bounds, nulls, bank ends, word arithmetic and the origin of each table. A longer index alone cannot make a near pointer cross banks.
- Zero maps to zero. In the reference, species bytes $FD–$FF map directly to $FFFD–$FFFF (EGG = -3), move $FF to $FFFF. Unallocated slots and the gap below reserved IDs read as zero. The store path does not validate roster membership. Validate words before allocation. Treat list terminators, empty slots and eggs according to field context. **Target EGG is $FE** by enumeration despite the stale comment. Prefer preserving $FE ↔ $FFFE and $FF ↔ $FFFF with an explicit target threshold and egg constant. Global $00FD remains Mewtwo, $00FE and $00FF can be ordinary future indexes. Never dispatch on a word's low byte.
- `constants/16_bit_translation_constants.asm`, `macros/wram_16bit.asm` and `engine/16/macros.asm` use a word per slot, used count, ring cursor, optional power-of-two cache, explicit locks and recent allocations. Validate cache hits against both bytes, scan on miss, reuse or allocate, then collect and retry on exhaustion. Locks protect long-lived values across calls. Recent allocations only buy a few further allocations. Release locks on cancel, map exit, failure and normal completion.
- `engine/16/table_functions.asm` marks roots in a bitmap then sweeps unused slots without renumbering survivors. **Two hazards** — at this tip `MoveTableGarbageCollection` lacks the bitmap initialization that clears marks and seeds locks/recent IDs. The move lock routine also lacks a matching public home wrapper. Give each collector independent initialization and usable protection. The allocator's `.no_room` retries forever if all slots are live. Prove the live bound including one pending result, provide bounded failure and test it. Never substitute a different ID.

### Root inventory for activation

For each field in `ram/wram.asm`, `macros/ram.asm` and `ram/sram.asm`, classify it as a stable word, traced handle, explicitly pinned temporary, or unrelated byte. Record its bank, union owner and lifetime. Trace both sides of copies until ownership transfers. Registers, the CPU stack and script scratch survive calls only with explicit protection or a retained word.

| Lifetime | Values to cover beyond the reference scan |
|---|---|
| Party and world | Both party lists and structs, Day Care parents, actual egg species and moves, roamers, contest winners and swapped party, odd egg, wild, buffer/temp/contest mons, evolution old/new, naming, base species, script variable and callbacks, link staging. Distinguish egg marker from underlying species. |
| Display and menus | Follower species, overworld pictures, icon/animation temps, dex selection and 15 grid cells, PC preview, selected TM, tutor/relearner lists, named object aliases, move info and cached badge display. Use words for long lists or recompute on demand. Keep palette keys stable across reuse. |
| Combat | Both active mons and move arrays, wild/used moves, current, last, counter, trapping, disabled, Choice and Encore state where IDs occur, move struct identity, transformed/copied moves, `wBattleLastEnemyMove`, `wMagicBounceSavedMove`. Preserve slot numbers, effect codes, counts and masks separately. |
| AI and facilities | `wMSimMoveWinsVs`, `wAILastWinsVs`, bank 5 `wMSimSavedStruct` and `wMSimSavedPlayerMon`, switch-in saved move structs, temporary trainer parties, bank 3 Tower teams, Factory team/offers and exchanges. Trace hidden originals during simulation or prohibit allocating calls throughout a proven critical section. Seen-party bitsets are slots. |
| Persistence | Serialize stable words for PC records, Hall of Fame, palette overrides, independent rental snapshots and link payloads. Any saved handles must travel with the exact corresponding map. Avoid tracing arbitrary inactive union bytes or pinning the entire PC. |

## Memory gate

Target release map, bytes. Recheck per-bank holes and placement in M1. Reference map figures are indicative only.

| Region | Used | Free | Consequence |
|---|---:|---:|---|
| ROM0 | 16,310 | 74 | Bank most code and reclaim space for minimal entry points. |
| ROMX | 1,561,422 | 519,346 | 127 banks. Reference `16-bit ID stuff` occupies $C01 including later features. Budget widened records separately by count and split far tables at bank boundaries. |
| WRAM0 / HRAM | 4,069 / 127 | 27 / 0 | Reference $20 bitmap aligned to $20 already exceeds free WRAM0. Find dedicated space or prove safe relocation. |
| WRAMX | 28,628 | 44 | Banks 1–7 free 8, 2, 0, 0, 34, 0, 0. No spare page. |
| SRAM | 32,155 | 613 | Banks 0–3 free 544, 41, 14, 14. Bank 0 holes are split. MBC3, 2 MiB ROM, 32 KiB SRAM. |

- Reference species has 100 slots, 30 locks, 8 recent and 16 cache bytes. Moves have 230, 18, 16 and 16 respectively. With two header bytes each the totals are 256 and 512 bytes. Preserve page alignment and low-byte loop assumptions. Combined need is 768 banked bytes plus 32 fixed bytes before helpers, dex or buffers. These are starting sizes, not proven live bounds.
- Reference placement at bank 2 $D200 conflicts with target attributes. Investigate bank 3 $D300–$D5FF first. This aligned range lies within legacy trainer reservations with no direct label references found outside declarations. Verify computed offsets, bulk fills and bank clears with watchpoints before reuse. Measure worst nested window stack depth before reclaiming space. Bank 6 decompression can span $1000. Bank 5 AI, grid and palettes have fixed addresses. Never overlay persistent maps with scratch, animations or menus. Check bank changes under LCD activity. Budget `wPokedexOrder` ($100 today) separately or stream ordered words. Seen/caught cost twice ceil(N/8), 64 bytes today and 66 at 257, repeated in both saves. Reference reserves 640 species and enforces a 999 display limit.
- Copying both tables twice needs 1,536 SRAM bytes, **923 over** total slack before checksums or other growth. Even entries alone twice cost 1,320. Prefer serializing only durable identities and reconstructing handles before use, or save bounded slot/word mappings per copy with integrity and capacity checks. Quantify the actual worst case first. Keep primary and backup independently recoverable, including partial saves. Do not rely on reference map banks 4/5 with the target header.
- Target PokeDB uses 174 × 47 bytes per bank, 16 × 20 visible slots and minimum slack 10. One extra byte per record already exceeds each bank by 160. Naively adding five high bytes costs 1,740 bytes across both banks. In `engine/pc/bills_pc.asm` audit repurposing redundant AltSpecies with a separate egg bit and lossless packing of move highs. Preserve caught ball, Unown form, six EVs in the legacy StatExp area, DVs, PP Ups, Pokérus, OT/nickname encoding and checksum. The reference has only 160 entries per bank and 15 boxes. It packs PP Ups into move high bytes ($3FFF maximum), uses species format bits and an EXP egg bit, and has different EV/ability/item fields. Any packed limit must be enforced on input and at assembly time. No silent masking.
- Also budget up to 180 extra Hall of Fame species bytes (30 × 6), 32 extra palette key bytes per save copy, and rental records. Preserve both Gauntlet stashes and backup metadata. Require a bank-by-bank ledger and round-trip proof before activation. If no lossless layout fits, stop for review before reducing capacity or changing hardware.

### Target-specific layout checks

- In `macros/ram.asm:box_struct` two padding bytes sit between caught ball and Unown form. Together with AltSpecies they offer 24 candidate bits per encoded record. For example, five high nibbles plus an egg flag need 21 bits. This would support ordinary indexes through $0FFF only. Evaluate as a bounded codec with explicit rejection above its limit, never as general 16-bit storage. Prove the padding is disposable, AltSpecies is reconstructible, and checksums include the packed fields. Keep full words through conversion and use a different codec if larger valid indexes are required.
- `constants/battle_tower_constants.asm` and `macros/ram.asm:battle_tower_struct` disagree in extent. Three named mons give $E0 bytes, while `BATTLE_TOWER_STRUCT_LENGTH` copies six ($191 bytes). From $D100 this reaches $D290 inclusive, past `w3_d202`. Preserve the six original opponents for `BattleFactory_CopyOpponentParty` and cover all six during GC. Check the corresponding WRAM0 union at `wBT_OTTemp` before interpreting any aliases. Test slots 4–6 and canaries around the real copy span.
- `data/battle_tower/parties.asm:bt_mon` changes from 6 to 7 to 11 ROM bytes with items fixed at one. In `load_trainer.asm` the pool offset explicitly multiplies by six. `ExpandBattleTowerCompactMonToTemp` copies that many bytes straight into a party struct and clears the remainder. Update the multiplier, pool counts, fallback, decode and clear length together. The decoded prefix stays six bytes. Replace `CheckBTMonMovesForErrors` range checks on handles with resolved-word validation.

## Buildable checkpoints and required tests

These are proposed commit boundaries. Each row depends on earlier rows. Keep the old byte path functional while preparing word readers. A temporary identity adapter may range-check and translate the **current** roster only. Reject unsupported words before conversion. Never allow mixed meanings in a live field. Change a record's writer, readers, skippers, strides, terminators, assertions and fixtures together. Where adapters cannot isolate consumers, combine the changes into the domain activation commit.

Before each implementation commit run `make`, `make test`, `make test-regression`, the row's tests and a diff/map review. Run `make test-tools` and `.venv/bin/python tools/content_tools.py validate` on format/tool changes. At boundaries and after relevant engine changes run the complete suite and `make benchmark BENCHMARK_ARGS="--repeats 5 --compare benchmarks/baseline.json"`. Preserve the existing Gauntlet EXP expected failure and investigate any change in outcome. Stop for review at each phase.

| Phase and risk | Buildable scope and reference adaptation | Additional evidence required |
|---|---|---|
| M1 · low | Create dedicated branch after review. Record exact commit, clean WSL build, matching ROM/symbol hashes, versions, bank map and benchmark environment. | Reproduce reported counts and timings, inspect expected failure, run `tools/test_tower_arrival.py johtofrontier.gbc` with the venv. Record deviations. |
| M2a · critical | Reclaim measured space in `layout.link` and RAM sections independently. Add assertions, indirection and test-only probes before use. | Check packed bank ends, nested menus, decompression, Tower, LCD grid, audio, canaries, null pointers and runs crossing 255. |
| M2b · critical | Add dormant species and move converters, explicit root walkers, locks and new-game reset. Keep forced GC scoped to initialized tables. No gameplay IDs change. | PyBoy round trips, cache collisions, ring wrap, lock/unlock, invalid handles, alternating collectors with dirty bitmap, stale cache, full-live failure, freed-slot reuse and register/bank restoration. Force collection with each sole root live and after release. |
| M3a · high | Prepare species readers in `home/pokemon.asm:GetBaseData`, `home/names.asm`, `data/pokemon` and graphics. Replace redundant ROM dex byte with derived runtime identity. Adapt reference indirection to target names, icons, minis, pictures, cries, palettes, footprints, forms, animations and follower art. | Compare all 253 records and asset pointers against baseline. Check eggs, Unown, shiny overrides, follower stow/restore, ability lookup and species-specific held item effects. |
| M3b · critical | Convert one ROM family at a time. Pair wild/fishing tables with `engine/overworld/wildmons.asm` and fishing readers, map macros with script commands, trainer data with `engine/battle/read_trainer_party.asm` and Tower loaders. In `data/pokemon/evos_attacks.asm` widen only evolution targets and update all skip logic. Keep level/move pairs byte-sized here. | Check time/area encounters, fishing, gifts, trades, eggs, callbacks, evolution methods, breeding, trainer scaling thresholds, random and copied parties, nickname/DV/EV/item flags and shuffle. Replace raw $FF scans in random trainer selection before any payload can contain $FF. Test the next record. |
| M3c · high | Prepare global dex ordering and flag access in `engine/pokedex/pokedex_grid.asm` and related menus. Widen counts, cursors, searches, number formatting and list termination. Update `engine/events/mon_palette_editor.asm` keys. | Compare seen/caught, search, sorting, last page, grid redraw, species selection, palette edit and reload after handle reuse. |
| M3d · critical | Activate dynamic species only with complete comparisons, roots, PC codec, new game, main/backup save, Hall of Fame, rentals and link conversion. Use `engine/menus/save.asm`, `engine/pc/bills_pc.asm`, `engine/events/battle_tower/factory.asm` and `engine/link`. Version new saves, reject incompatible data, restore maps before dereferencing, checksum matching copies. | Cold boot, save twice, corrupt primary and recover backup, interrupt writes, full-party capture, every box boundary, move/swap/release, hatch, Day Care, Hall of Fame and Factory exchange/resume. Test peers with different handle assignments and safe incompatible-peer handling. |
| M4 · critical | Isolated test build with temporary valid species records and all dependent assets. Keep release order and roster unchanged. | Exercise $00FD, $00FE, $00FF, $0100, $0101 and a same-low-byte pair through encounter, capture, dex, evolution, battle, graphics, PC and cold reload. Separately test zero, reserved words, holes and first out-of-range. Force GC between steps. |
| M5a · high | Prepare text, descriptions and attributes. Target `engine/battle/effect_commands.asm:GetMoveData` takes a zero-based offset. Reference `home/moves.asm` takes a live ID, synthesizes byte zero, copies MOVE_LENGTH − 1 ROM bytes and adjusts attribute offsets. Change all direct `Moves` users and callers together. | Compare every move's name, description, PP, power, accuracy, type/category, effect and chance. Verify first/last entries, AI scoring and `engine/battle/move_info.asm:ShowBattleMoveInfo` including enemy info, badges and contact icons. |
| M5b · critical | Widen learnset moves, egg lists, TM/HM results, tutor and reminder lists, trainer moves and Tower sets by family. Update evolution skips again, `engine/events/move_relearner.asm:GetRemindableMoves`, field moves, PP restoration and restrictions. Preserve byte items and slots. | Level up, inherit, relearn, deduplicate, cancel, overwrite, forget, teach TM/HM, use field move, validate trainer PP, depleted PP and Struggle. Include a low $FF payload and next-list alignment. |
| M5c · critical | Separate move identity from animation dispatch before activation. Target `data/moves/moves.asm` embeds an animation byte and `constants/move_constants.asm` starts specials at $FF. Map resolved move words to animation pointers and reserve disjoint special codes (reference uses negatives). Keep `wFXAnimID` word, custom bank/parent handling, effect opcodes and animation object IDs distinct. | Check move and special animations on/off, miss, send-out, nested bank return, custom palettes, Protect, Mystic Dance, snow, hazards, damage and secondary effects. |
| M5d · critical | Activate move handles together with remaining comparisons/lists, GC, PC move codec, both saves, rentals and link. Audit `engine/battle/ai/{matchup,sim_moves,switch_in,switch_prediction}.asm`, `engine/abilities` and move effects. Keep simulation struct lengths asserted. | Force collection during copy/restore, Magic Bounce, Choice, Disable, Encore, Transform, U-turn/Volt Switch and AI prediction. Compare selected slot, switch, damage, restored state, PP and PP Ups after PC/save/link round trips. |
| M6 · critical | Temporary complete move fixtures using the M4 boundary set, including $00FF versus special animation and $FFFF. | Repeat learning, restrictions, execution, effects, AI, enemy display, reuse and cold reload. Reject invalid and packed-limit overflow separately. Verify unchanged release roster. |
| M7 · high | Audit both domains together. Search byte comparisons, `db`, immediate loads, low-byte arithmetic, decrement/index patterns, fixed lengths, raw copies, RNG ranges and sentinels. Classify each hit. | Cross high species and moves in scaled teams, normal/inverse/Trick Room and random Tower modes, Factory offers, Gauntlet entry/exit and bag restoration, follower, palette, items, abilities and link. Run facility script and manual routes beyond pytest coverage. |
| M8 · high | Compare each bank and repeat identical benchmark scenarios. Measure conversion hits, misses, worst GC and menu/AI latency separately. | Compare frame distributions and worst cases, inspect bank restores and stack and buffer boundaries. Recheck parity after any optimization. |
| M9 · high | Remove temporary content, clean release build, review roster order, save format and remaining limits. | Repeat complete suite, benchmark, temporary boundary build separately, manual playthrough checks and release diff. Record evidence and outstanding limitations. |

## Test harness and tooling

- Reuse `tests/emulator` symbol access, `Game`, state restore and `call_rom_routine`. Extend helpers to pass/inspect word registers or use a test-only trampoline. Seed by global index through the allocator, root immediately and resolve back for assertions. Rebuild states for each ROM. Keep independent expected data so a symmetric conversion bug cannot pass.
- In `test_battle.py`, `test_species_and_move_tables_resolve_all_valid_ids` assumes 1..253 are resident, checks `wBaseDexNo` and passes move minus one. `test_highest_species_and_move_ids_load_and_execute` writes $FD directly. Replace these assumptions at activation, retain exhaustive coverage, and audit raw writes in smoke, save, battle, facility and benchmark fixtures. Compare gameplay outcomes under different allocation orders.
- `tools/content_tools.py` parses constants before `DEF NUM_POKEMON` and requires `db SYMBOL ; number` before six stats. Update validator, stat editor and `tools/test_content_tools.py` together when removing the byte. Retain order, missing/duplicate and stat-range checks. Add independent move and mixed-record validation, including wrong widths, truncated words and terminator collisions. The current validator covers base stats only.

## Review decision

Proceed to M1 only after review. M2 must establish a feasible RAM layout, a lossless storage budget, bounded collection and a tested root inventory before enabling dynamic IDs. The exact packing, peak live counts and link compatibility policy remain open. No mapper change, capacity reduction or permanent content expansion is assumed.

## M1 baseline and memory plan

M1 completed on 2026-12-05. This section supersedes the M0 request to reproduce tests in M1 and refines the provisional memory placement. No memory layout has been implemented.

### Git and verification

- Dedicated branch created from clean HEAD as `codex/16bit-migration`.
- Baseline commit is `c543b0a3a8995047968e9d00cb8e1174d725341b`.
- The M0 tested commit `59979fd7ed785f898c224b9e4316fb2ea49be341` remains available. Its diff to the baseline contains only the three PORT documents. The preparatory commit now appearing as `162df4205` does not indicate an engine change. No engine, data, tools or tests differ from the tested snapshot.
- The working ROM, symbols and map match the retained clean M0 build in `/tmp/tmp.Rm98OGlk63` byte for byte. Reused the completed clean build, PyBoy probe, 2 smoke passes, 58 regression passes and 1 expected failure, 3 content-tool passes, valid base-stat table and 3 Tower arrivals. No suite was rerun in M1. The expected failure is the floor-50 crystal/lobby path leaving forced Gauntlet EXP settings enabled. Manual gameplay remains untested.
- WSL RGBDS 0.7.0, Python 3.12.3, PyBoy 2.9.0 and Linux 4.4.0-19041-Microsoft / glibc 2.39. Rechecked versions and hashes in M1.
- SHA-256 ROM `190ba582a96c2bb933e08d0d6a68b01c4a2a87f05a47ca54817bdb06713ae542`.
- SHA-256 symbols `b55b2bd063a982cfa48bdfb2d6d5320cb71e6c35246806f2fccd00be2a7a38b2`.
- SHA-256 release map `0d6881245a9d41493414e43c39af39fa518c063352a9ba2a59c4c3015b6c77d1`.

Reused performance results, five identical frame measurements per scenario. Movement startup 27, battle turn startup 8, AI decision 8 and Protect execution 199. All deltas to `benchmarks/baseline.json` were zero. M0 host medians were 0.0317, 0.4059, 0.4444 and 0.3061 seconds respectively. RTC was locked, battle RNG was 23/83, using the Tower level-group-1 starter/Protect fixture with Speed 1000. Frames are the acceptance comparison. Host timings are contextual. The JSON's older source label is not the migration baseline commit, although its ROM and symbol hashes match.

### Exact release bank ledger

All numbers below are decimal bytes except hexadecimal ROM bank labels. Taken from the verified release map, counting section allocations and unions as the linker does. Allocated padding counts as used. Empty ROM banks $76 and $7A each contain 0 used and 16,384 free bytes and have no map section listing. Totals are ROM0 16,310 / 74, ROMX 1,561,422 / 519,346, WRAM0 4,069 / 27, WRAMX 28,628 / 44, SRAM 32,155 / 613 and HRAM 127 / 0, written as used / free. ROM remains 128 × 16 KiB, SRAM 4 × 8 KiB, mapper $10 MBC3 with timer, RAM and battery.
| Bank | Used | Free | Bank | Used | Free | Bank | Used | Free |
|---|---:|---:|---|---:|---:|---|---:|---:|
| ROM0 $00 | 16310 | 74 | ROMX $01 | 16374 | 10 | ROMX $02 | 16381 | 3 |
| ROMX $03 | 16376 | 8 | ROMX $04 | 16383 | 1 | ROMX $05 | 16376 | 8 |
| ROMX $06 | 16383 | 1 | ROMX $07 | 16383 | 1 | ROMX $08 | 16368 | 16 |
| ROMX $09 | 16381 | 3 | ROMX $0A | 16383 | 1 | ROMX $0B | 16382 | 2 |
| ROMX $0C | 16370 | 14 | ROMX $0D | 16378 | 6 | ROMX $0E | 16384 | 0 |
| ROMX $0F | 16366 | 18 | ROMX $10 | 16372 | 12 | ROMX $11 | 16380 | 4 |
| ROMX $12 | 16384 | 0 | ROMX $13 | 16364 | 20 | ROMX $14 | 16339 | 45 |
| ROMX $15 | 16384 | 0 | ROMX $16 | 16378 | 6 | ROMX $17 | 16352 | 32 |
| ROMX $18 | 16383 | 1 | ROMX $19 | 16384 | 0 | ROMX $1A | 16383 | 1 |
| ROMX $1B | 16383 | 1 | ROMX $1C | 16361 | 23 | ROMX $1D | 16376 | 8 |
| ROMX $1E | 16325 | 59 | ROMX $1F | 16378 | 6 | ROMX $20 | 16367 | 17 |
| ROMX $21 | 16382 | 2 | ROMX $22 | 16362 | 22 | ROMX $23 | 16380 | 4 |
| ROMX $24 | 16365 | 19 | ROMX $25 | 16381 | 3 | ROMX $26 | 16370 | 14 |
| ROMX $27 | 16384 | 0 | ROMX $28 | 16379 | 5 | ROMX $29 | 16306 | 78 |
| ROMX $2A | 16384 | 0 | ROMX $2B | 16362 | 22 | ROMX $2C | 16324 | 60 |
| ROMX $2D | 16384 | 0 | ROMX $2E | 16335 | 49 | ROMX $2F | 16384 | 0 |
| ROMX $30 | 16384 | 0 | ROMX $31 | 16384 | 0 | ROMX $32 | 16384 | 0 |
| ROMX $33 | 16384 | 0 | ROMX $34 | 16384 | 0 | ROMX $35 | 16297 | 87 |
| ROMX $36 | 16384 | 0 | ROMX $37 | 16381 | 3 | ROMX $38 | 16341 | 43 |
| ROMX $39 | 16384 | 0 | ROMX $3A | 16336 | 48 | ROMX $3B | 16383 | 1 |
| ROMX $3C | 16382 | 2 | ROMX $3D | 16315 | 69 | ROMX $3E | 16306 | 78 |
| ROMX $3F | 16298 | 86 | ROMX $40 | 16350 | 34 | ROMX $41 | 10013 | 6371 |
| ROMX $42 | 8601 | 7783 | ROMX $43 | 3020 | 13364 | ROMX $44 | 412 | 15972 |
| ROMX $45 | 5517 | 10867 | ROMX $46 | 133 | 16251 | ROMX $47 | 3330 | 13054 |
| ROMX $48 | 14818 | 1566 | ROMX $49 | 14590 | 1794 | ROMX $4A | 15105 | 1279 |
| ROMX $4B | 15188 | 1196 | ROMX $4C | 16005 | 379 | ROMX $4D | 13041 | 3343 |
| ROMX $4E | 15613 | 771 | ROMX $4F | 15918 | 466 | ROMX $50 | 15204 | 1180 |
| ROMX $51 | 16294 | 90 | ROMX $52 | 15460 | 924 | ROMX $53 | 14190 | 2194 |
| ROMX $54 | 14914 | 1470 | ROMX $55 | 16212 | 172 | ROMX $56 | 15031 | 1353 |
| ROMX $57 | 16243 | 141 | ROMX $58 | 16130 | 254 | ROMX $59 | 11277 | 5107 |
| ROMX $5A | 15891 | 493 | ROMX $5B | 11063 | 5321 | ROMX $5C | 1857 | 14527 |
| ROMX $5D | 1685 | 14699 | ROMX $5E | 9150 | 7234 | ROMX $5F | 1922 | 14462 |
| ROMX $60 | 11228 | 5156 | ROMX $61 | 4237 | 12147 | ROMX $62 | 4310 | 12074 |
| ROMX $63 | 8870 | 7514 | ROMX $64 | 3545 | 12839 | ROMX $65 | 6843 | 9541 |
| ROMX $66 | 8362 | 8022 | ROMX $67 | 6127 | 10257 | ROMX $68 | 5203 | 11181 |
| ROMX $69 | 8137 | 8247 | ROMX $6A | 4202 | 12182 | ROMX $6B | 2365 | 14019 |
| ROMX $6C | 2262 | 14122 | ROMX $6D | 1261 | 15123 | ROMX $6E | 6668 | 9716 |
| ROMX $6F | 3924 | 12460 | ROMX $70 | 5448 | 10936 | ROMX $71 | 4273 | 12111 |
| ROMX $72 | 11575 | 4809 | ROMX $73 | 6775 | 9609 | ROMX $74 | 5750 | 10634 |
| ROMX $75 | 256 | 16128 | ROMX $77 | 5172 | 11212 | ROMX $78 | 1160 | 15224 |
| ROMX $79 | 357 | 16027 | ROMX $7B | 7673 | 8711 | ROMX $7C | 2667 | 13717 |
| ROMX $7D | 5263 | 11121 | ROMX $7E | 11966 | 4418 | ROMX $7F | 14196 | 2188 |

| Region / bank | Used | Free |
|---|---:|---:|
| SRAM 0 | 7648 | 544 |
| SRAM 1 | 8151 | 41 |
| SRAM 2 | 8178 | 14 |
| SRAM 3 | 8178 | 14 |
| WRAM0 0 | 4069 | 27 |
| WRAMX 1 | 4088 | 8 |
| WRAMX 2 | 4094 | 2 |
| WRAMX 3 | 4096 | 0 |
| WRAMX 4 | 4096 | 0 |
| WRAMX 5 | 4062 | 34 |
| WRAMX 6 | 4096 | 0 |
| WRAMX 7 | 4096 | 0 |
| HRAM 0 | 127 | 0 |

### Infrastructure budget and accommodation

| Component | Bytes | Proposed location or action |
|---|---:|---|
| Species table, 100 slots | 256 | Bank 3 $D300–$D3FF |
| Move table, 230 slots | 512 | Bank 3 $D400–$D5FF |
| Shared collector bitmap | 32 | Bank 3 $D600–$D61F |
| Loop counter, active-table mask, collection guard | 3 | Bank 3 $D620–$D622 |
| Banked infrastructure total | 803 | Reclassify part of Tower reservations, with assertions and canaries |
| Permanent SRAM for dormant M2 | 0 | Tables initialized explicitly, gameplay still uses existing IDs |
| HRAM additions | 0 | Preserve full HRAM |
| ROMX initial planning envelope | 4096 | Existing bank $75 after its $100-byte End section |
| ROM0 | 0 target, 74 maximum existing slack | Prefer existing farcall convention and banked entry points |

The table sizes follow the reference formula. Species payload is 2 header + 200 entries + 30 locks + 8 recent + 16 cache = 256. Moves are 2 + 460 + 18 + 16 + 16 = 512. These configurations need no additional internal padding. Preserve the page layout and account for padding if capacities change. The 803-byte allocation is the exact proposed core budget, not a measured implementation size or a bound for later menus, dex and persistence. The three control bytes are an explicit target design allowance. Call depth and preserved registers consume stack space too and must be measured in M2.

The reference has $C01 bytes of banked code including items and later features. A $1000 ROMX envelope leaves room for the two tables' code and adaptations, with 12,032 bytes still free in bank $75 if that envelope is fully used. This is a reservation estimate until assembled. The reference six existing species/move home wrappers span $3D5F–$3DB9, 90 bytes, and indirection spans $3D0F–$3D5E, 80 bytes. Simply adding these already exceeds ROM0 slack by 96 bytes, before missing move lock helpers. Keep entry points in ROMX through existing bank-call machinery and test the register/result contract. If that cannot work for a caller, identify a concrete Home routine that can be moved and retest its complete call graph before approving that relocation. No ROM0 relocation is yet selected or required for the first checkpoint.

The bitmap moves out of the reference's fixed WRAM0 location. A marking callback must save the current WRAM bank, select bank 3, update its bitmap and restore the source bank before the next root read. Table operations, sweep and bitmap reset can run with bank 3 selected. Keep the loop counter accessible under the same contract. This trades bank-switch cost for preserving WRAM0 and avoids relocating the follower, audio or AI. Collection must be non-reentrant, must not allocate from interrupts, and must restore rSVBK on every exit.

Bank 3 $D300–$D622 is allocated today inside the legacy Tower reservations. Direct searches found only declarations for the overlapping old trainer labels. The active six-record $191-byte copy beginning at $D100 ends at $D290, leaving $6F before the candidate block. The compact loader builds six records even though the macro names only three. Preserve the full six-record span and all its GC roots. Do not change BATTLE_TOWER_STRUCT_LENGTH merely to match the shorter macro. The known $D800 menu state and $D090 field remain outside the block. Absence of label references is static evidence only. Computed writes, clearing routines and alias ranges require M2 watchpoints and exact-span assertions. Extend that audit to new-game clearing and Factory exchange before the tables become live.

No need to borrow bank 6 decompression, bank 7 window stack, bank 4 metatiles or bank 5 grid/AI/palette storage. Keep the existing fixed addresses, feature state and storage capacities. This is a concrete candidate allocation whose runtime safety still needs proof.

### SRAM and persistent indexes

Copying the reference's full maps twice would need 1,536 bytes plus integrity/version fields. Against 613 bytes free that is a shortfall of at least 923 bytes. Allocated padding offers another 473 candidate bytes without deleting features, subject to auditing bulk writes and checksums.

- SRAM bank 0 has 126 bytes from the anonymous 78 + $30 reservation.
- Primary and backup each retain 48 bytes between Options5 end ($ACD8 / $BED8) and checksum ($AD08 / $BF08).
- Box metadata has 255 bytes after sWritingBackup.

Even if all 473 bytes were reclaimed, free space would be 1,086 bytes, still 450 short of full-map copies before checksums. Therefore raw reference save maps are unsuitable. M2's dormant infrastructure does not depend on a permanent map. Choose a durable representation before M3 activation and restore handles before reading saved runtime fields.

A capacity-preserving option for the current fixed roster is a versioned ROM dictionary of stable storage tokens to full global words. Each domain currently has 253 entries, so ordinary identities fit in one byte, with empty/egg/terminator semantics handled by field context. The two dictionaries cost 506 bytes each, 1,012 ROM bytes total, and need no extra per-PC-record SRAM. Store tokens in persistent species/move fields, resolve tokens to words and then allocate runtime handles on load. Explicitly reject unknown tokens and mismatched save versions. Update primary/backup data, Day Care, roamers, Hall of Fame, palette keys, prior-Tower-species history and both Factory snapshots coherently. Each copy is self-contained against immutable ROM dictionaries and never relies on a later-mutated live map.

This dictionary option supports full 16-bit global values, including high-index temporary fixtures, without truncation. It limits the number of distinct ordinary durable identities per domain to the token range. It preserves all 16 boxes, 320 visible slots, 348 physical records, existing fields and all current content. It is a proposal for the fixed-roster migration, not approval to constrain future roster expansion. Before adopting it, confirm the future content requirement during M3 design. A roster exceeding the token range needs another codec.

The alternative M0 packed-PC proposal allows ordinary species and moves through $0FFF in a 47-byte record using two padding bytes and reconstructed AltSpecies/egg state. That is 21 required extra bits in 24 candidate bits. It does not represent all 16-bit values, nor the reference's $3FFF move maximum. Full high bytes for five identities instead add 1,740 bytes across 348 records and cannot fit directly. Do not present either packed or dictionary storage as an unrestricted larger-roster solution. Lossless round trips, field preservation and explicit limits are mandatory.

No SRAM reorganisation is needed for the first M2 checkpoint. Reclaiming save padding, expanding Hall of Fame entries or palette keys, or persisting maps remains deferred until a codec is selected. With byte storage tokens those fields retain their widths, so the previously estimated +180 Hall of Fame and +64 palette bytes are avoided. In-memory values remain typed separately from storage tokens.

### First buildable M2 checkpoint and acceptance

M2a will reserve the proposed bank-3 block by splitting the existing Tower reservation, define the two aligned table layouts and collector workspace, add boundary assertions, and add a test-only write/read probe with canaries. Keep the game on the existing IDs. This commit changes no persistent format and adds no allocation path to gameplay. Do not add unrelated memory optimisations. The earlier M0 suggestion to reclaim Home space is optional follow-up work only if necessary.

Accept M2a only when all of the following have evidence recorded in PORT_PROGRESS.md.

1. RGBDS 0.7.0 clean release build fits 2 MiB, header remains $10 / RAM code 3, all original assets and 16 boxes / 174 records per PC bank remain. Inspect all banks and symbols, not just aggregate free space. The two tables have the stated sizes and page boundaries, bitmap does not cross its required boundary, active six-mon Tower range ends below $D300, and no overlapping active allocation exists.
2. Static callers and bulk ranges plus PyBoy watchpoints show new game, Tower arrivals, all six opponents, Factory start/exchange/resume, nested menus, saves, decompression and grid redraw do not overwrite the reserved block. Seed distinct canaries after global initialization and check them through these routes. A blanket RAM reset before explicit table initialization is expected. No reset after initialization may destroy a live table. Manual paths beyond existing automation need new targeted tests.
3. The probe restores ROM bank, WRAM bank, registers promised by its ABI and stack pointer. No writes escape the block. Measure maximum extra stack depth, including interrupt entry. Do not infer safety from an unchanged frame benchmark alone.
4. Run make test, make test-regression, tool tests, content validation, Tower arrivals and five-repeat benchmarks. Preserve 58 passes and the named expected failure unless a documented intentional fixture change explains a count change. Require zero frame delta for this dormant reservation checkpoint and investigate any gameplay, graphics or save difference. Host-time differences alone are not failures.
5. Review the diff and map, record exact resulting usage, commit only the coherent checkpoint, and leave activation disabled.

M2b then implements the dormant converters under the 803-byte budget, explicit initialization and banked bitmap contract. Accept only with independent known-answer round trips, high-word collisions, cache/ring wrap, locks, bitmap reset per domain, freed-slot reuse, sole-root coverage, bounded full-table failure and bank/register preservation. A successful M2a does not authorize live conversion without these tests. Reassess capacities against a counted root inventory before activation.

M1 has established an implementable core placement and a buildable first checkpoint. Runtime safety of that placement and the final persistent codec remain explicit later-phase gates. No engine or memory optimisation has been implemented in M1.

## M2a implementation and audit

The approved $D300–$D622 reservation is implemented in ram/wram.asm.
It names both table layouts, bitmap and three control bytes inside the old
Tower reservation. No allocator, converter, initialization call or save
format change is installed. The release ROM remains byte-identical to M1.

The complete six-mon copy from $D100 for $191 bytes ends at $D291
exclusive and is asserted. The original three named mons, trainer data,
text index, $D202 alias, $D662 reservation and all later live symbols keep
their addresses. Obsolete unused structure aliases overlapping the new
block are removed. Table sizes, bank, page starts, bitmap boundary and
exclusive end $D623 are checked by link assertions.

Targeted source audit covered the following accesses.

- home/init.asm ClearWRAM fills every switchable bank during boot. Its only
  caller is startup, before any future live-table initialization.
  ClearsScratch writes SRAM $A000–$A01F, not bank-3 WRAM.
- load_trainer.asm zeroes BATTLE_TOWER_STRUCT_LENGTH bytes, builds six
  NICKNAMED_MON_STRUCT_LENGTH records through a computed cursor and writes
  trainer data. All stay within $D100–$D290. Its species uniqueness loop
  walks by the same record stride.
- battle_tower.asm copies the full $191 bytes to the WRAM0 union and reads
  $D090. Factory_CopyOpponentParty iterates all six source records,
  including slots 4–6, through bank-safe WRAM0 staging.
- Factory_SaveParty/LoadParty use FarCopyWRAM with the party bank and SRAM
  templates. Offer-copy and simultaneous exchange operate on those
  templates and WRAM0 staging. They never target the dormant block.
- room_menu.asm uses $D800. ClearWindowData initializes bank-7 window
  state. DecompressMetatiles uses banks 4 and 2, while graphics scratch
  uses bank 6. Grid and palette buffers remain in bank 5.
- Searches for old overlapping labels outside declarations and literal
  $D300–$D6xx accesses found no active consumers. Computed ranges were
  checked separately above. Preserve this audit when adding future users.

make test-migration runs tests/emulator/test_m2a.py. The private CPU probe
writes and reads the entire 803-byte allocation with external sentinels.
It verifies registers, WRAM/ROM bank and SP restoration. A synthetic ISR
measures 22 bytes below stack top, comprising a two-byte return address,
ten bytes of probe pushes, two-byte interrupt entry and eight ISR pushes.
This measures the test probe's stack requirement. Actual future converter
and production VBlank call depth still require measurement in M2b.

The Guard observer checks all 803 patterned canary bytes after every
emulated frame, and hooks CopyBytes/ByteFill entry to reject overlapping
bank-3 destination ranges before bulk writes, including same-value writes.
A deliberate bad fill verifies detection. These are software range
watchpoints and frame-level canaries, not a CPU bus watchpoint on every
instruction. Transient direct stores restored within one frame are covered
by source/range audit rather than claimed as exhaustively observed.
The Tower arrival utility accepts an optional observer so the existing
three real arrival/battle routes also run under this guard.

Fixtures distinguish routine-level tests from normal game-loop coverage.
The grid probe enables VBlank because rendering waits for it. Factory
generation, six-record copying, successful exchange and template reload
are routine probes. Factory start and nested summary run through a real
queued callasm. Save/reload coverage follows opening, quick-save, Continue
and damaged-primary backup recovery. Boot clearing is tested separately
and allowed only before live infrastructure.

### Persistent storage direction

The user rejected the M1 byte-sized persistent dictionary as the final
storage solution. The completed migration must support more than 255
ordinary species and moves. M1's dictionary paragraphs are historical
alternatives only and are superseded by this decision. Investigate the
packed 12-bit, 47-byte codec at the later storage-design checkpoint,
including limits, all metadata, checksum protection, backup recovery and
capacity-preserving round trips. M2a keeps the existing save format.


### M2a verification outcome

Clean RGBDS 0.7.0 build passed from an isolated archive with the patch
applied. Its ROM matches the working ROM and M1 SHA-256. All 55,184
retained baseline symbols have identical addresses. Only 487 unused
overlay aliases under the four replaced legacy struct prefixes disappear.
All bank allocation totals equal the M1 ledger, including WRAMX bank 3
at 4,096 allocated / 0 free. The 803 bytes are reclassified allocation,
not additional physical usage. PC remains 16 boxes with 174 records per
bank, the header remains mapper $10, size code 6 and RAM code 3.

make test passed 2 tests, test-regression passed 58 with the same Gauntlet
EXP expected failure, test-migration passed 15, test-tools passed 3 and
base-stat validation passed. Three Tower arrivals passed normally and
again under canaries. Five benchmark repeats all matched 27 / 8 / 8 / 199
frames. No production failure or benchmark regression was found. Initial
test fixture failures were corrected, including a probe branch offset,
HRAM access mode, grid interrupt setup and harness interface usage.
M2b and dynamic conversion remain disabled. Stop for M2a review.

## M2b — Dormant translation infrastructure

Implemented after approval of M2a at `fe90182cc`, on
`codex/16bit-migration`, starting with a clean worktree. M0/M1 memory
and reference findings were reused. This section supersedes the earlier
M2b planning text; gameplay conversion and M3 have not started.

### Implementation and call contract

`engine/index/table_macros.asm` adapts the reference
`engine/16/macros.asm` at `1086a11b566aa9d29adbf6be4c8853f6065652e8`:
word slots, low/high-byte cache verification, unrolled lookup, recent
allocation ring, explicit locks and bitmap mark/sweep. Each collector
clears all 32 bitmap bytes and seeds its own locks/recent entries before
walking roots. The allocator performs at most one collection, recounts
occupied slots and fails explicitly if all slots remain live. Survivors
retain their handles; a freed slot can be reused. Stale cache entries
are validated against the slot's complete word before use.

`engine/index/tables.asm` supplies public wrappers for both namespaces,
including the missing reference move-lock interface. Invalid positions,
gap handles and unallocated handles fail with carry set and A=HL=0.
Successful calls clear carry. Zero is a successful empty value. Pokémon
$FE/$FF map to $FFFE/$FFFF; move $FF maps to $FFFF. Other nonzero words,
including $00FE, $00FF and indexes above 255, are ordinary infrastructure
values. Roster membership validation remains the eventual caller's duty.

Call using existing `newfarcall`, not ordinary `farcall` (which destroys
A/HL inputs). Get*IndexFromID takes A and returns HL; Get*IDFromIndex
takes HL and returns A. Lock*ID takes A and lock position L, with A=0
unlocking; GetLocked*ID takes L and returns A. BC, DE, rSVBK, rIE and
stack balance are preserved, and `newfarcall` restores the caller's ROM
bank. AF/HL are otherwise clobbered except documented outputs. Failure
must be checked before storing or interpreting any returned handle.

All entry points require mainline execution with rIE=0 throughout the
call. They reject rIE!=0 before any WRAM mutation and never change IME
or rIE. The CPU cannot read IME or identify arbitrary interrupt context;
an ISR must never mask rIE and invoke these APIs. A shared guard rejects
reentrant public calls, including collection and reset. Actual nested
calls during marking and an actual enabled interrupt attempting an
allocation are tested. This contract avoids modifying production ISRs
or adding dormant gameplay timing cost. Activation must establish safe
call sites and measure the effect of interrupt masking; it is not yet
approved for general gameplay use.

`InitIndexTables` explicitly clears both maps, bitmap and helper bytes,
sets readiness to $A3 and releases the guard on return. Other APIs reject
an uninitialized block. No boot, new-game, save/load or gameplay hook
calls it. Explicit reset discards all prior handle identities, so future
callers must rebuild roots/maps in the proper lifecycle order.

### Root walker and remaining activation gates

Each five-byte descriptor records WRAM bank, address, count and stride;
$FF ends the list. Marking switches to bank 3 and restores the source
bank before reading its next root. No fixed-WRAM bitmap or new scratch
is used. The current lists have 47 Pokémon descriptors (91 byte visits)
and 50 move descriptors (172 byte visits), including party and opponent
records, both six-record Tower buffers, Day Care/eggs, roamers, contest,
battle and move state, AI simulation snapshots, dex grid, follower,
animation, link and shared naming temporaries. Tests make every described
position the sole live root, then release it and collect again.

These are conservative dormant lists, not a claim of activation-ready
root completeness. Union aliases, unused party slots and shared named
object bytes can pin unrelated handles. Before activation:

- Classify and gate every union by owner/lifetime and count actual live
  records. Prove peak live distinct identities plus a pending allocation
  fit 100 Pokémon / 230 move slots, including conservative retention.
- Integrate or explicitly pin script variables/callback scratch,
  registers/stack temporaries, menu/tutor/relearner lists, PC previews,
  facility transfer intermediates and all newly converted readers.
  Audit copy ownership and AI hidden originals across allocating calls.
- Serialize persistent identities for PC, both saves, Hall of Fame,
  palette keys, Factory SRAM rentals/snapshots and link payloads. There
  is deliberately no SRAM root scan or persisted translation map here.
- Integrate reset/restore ordering, recoverable allocation-failure paths,
  source-bank-safe inputs and interrupt masking at every public call site.
  Measure production stack/timing with actual callers before activation.

The final storage design must support a roster exceeding 255 Pokémon and
moves without reducing capacity. The rejected byte-sized persistent
dictionary is not adopted. Packed 12-bit storage remains a subsequent
design checkpoint; existing 47-byte records and save formats are unchanged.

### Actual allocation and invariants

The complete state remains bank 3 $D300–$D622, exactly 803 bytes: Pokémon
table 256, move table 512, bitmap 32, reserved loop byte 1 (unused by this
walker), readiness byte 1 and guard byte 1. The complete six-Pokémon Tower
copy still ends at $D291 exclusive. All existing addresses and M2a layout
assertions remain; new assertions protect page-local cache/lock layouts.

ROMX bank $75 gains 2,685 bytes at $4100–$4B7C, including wrappers and
root descriptors. Its used/free totals change from 256/16,128 to
2,941/13,443. Every other bank's allocation equals the M1/M2a ledger:

| Region | Used bytes | Free bytes |
|---|---:|---:|
| ROM0 | 16,310 | 74 |
| ROMX, 127 banks | 1,564,107 | 516,661 |
| WRAM0 | 4,069 | 27 |
| WRAMX, 7 banks | 28,628 | 44 |
| SRAM, 4 banks | 32,155 | 613 |
| HRAM | 127 | 0 |

No physical RAM growth, extra SRAM, memory optimization, mapper change
or ROM expansion occurs. Header remains $10/$06/$03 (2 MiB MBC3,
32 KiB SRAM). All 55,206 M2a symbols retain their addresses. Relative to
M2a, changed ROM bytes lie only in the new section, global checksum and
generated Stadium checksum data ($1FFDFE/F, $1FFFD4, $1FFFFF).

Forced full-table collection reaches 42 stack bytes below the test
caller's SP, including `newfarcall` and the collector path. Watermark and
hook tests verify this bound and unchanged memory below it, all other
switchable WRAM banks and both adjacent bank-3 regions. This is the
measured dormant API path, not a future whole-game stack-depth guarantee.

### M2b verification outcome

Working and isolated clean archive builds pass with RGBDS 0.7.0 and no
assembler warnings. ROM, symbols and map match byte for byte. Final ROM
SHA-256 is `6d54fa2feb33f5ae25eb31b62b73b66b5aa7b4f0068c616d9d29ae476d07a61b`;
symbol SHA-256 is `efa8a994bbb7eb0d06c80371e2ea987782a6ddd9b5a7e85549aa51c598220a78`.
The source-call-site audit finds no production references to the new APIs.

- `make test`: PyBoy compatibility probe and 2 tests pass.
- `make test-regression`: 58 pass, unchanged Gauntlet EXP expected failure.
- `make test-migration`: 38 pass (15 unchanged M2a assertions/systems tests
  plus 23 M2b parameterized tests). Includes high-word known answers,
  reserved/invalid/unallocated handles, high-byte and cache collisions,
  stale entries, ring wrap, locks/unlocks, independently dirty bitmaps,
  every sole root, live-table exhaustion, freed-slot reuse, seeded model,
  actual nested/interrupt rejection, banks/registers/stack and canaries.
- `make test-tools`: 3 pass. `tools/content_tools.py validate`: passes.
- `tools/test_tower_arrival.py johtofrontier.gbc`: all 3 arrivals pass;
  M2a's canary-observed repetitions also pass in the migration suite.
- `make benchmark`, five repeats: movement 27, turn startup 8, AI 8,
  Protect 199 frames in every repeat, zero deltas from baseline.

Initial targeted harness failures were investigated: a pre-boot snapshot
still intercepted the RST trampoline, so probes now use the existing town
snapshot; PyBoy rejects a banked slice with exclusive endpoint $E000, so
the boundary test reads through $DFFE and reads $DFFF separately. The
full original assertions were retained. No game regression or benchmark
regression remains. No manual play/hardware session is claimed.

The converter, wrapper, root walker and verification changes form one
atomic buildable M2b commit; splitting those interfaces would leave an
untested or incomplete API. Gameplay IDs, features, storage capacity,
save format, items, roster, mapper and ROM size remain unchanged.
Stop after M2b for review; do not begin M3 or activate dynamic conversion.

## M3a — Species data and graphics readers

Implemented on the clean migration branch after approval of `2c7fb8825`.
M3a prepares word-based ROM access while the live species namespace is
still the existing byte enum. No translation allocations or activation
hooks were added. Existing hot-path byte adapters remain until M3d can
resolve dynamic handles with complete roots and persistence support.

### Interfaces and representation

`engine/index/species.asm` adapts the reference indirection run format:
stride/origin word, runs of count/bank/address, zero terminator. Counts
are bounded to 255 per run; subtracting runs uses the complete BC index.
The banked descriptor reader executes alongside its descriptors in bank
$75, so it never switches its own executing code out of ROM. Unlike the
reference home reader, its descriptor HL must belong to that bank. Asset
reads use existing Home far-byte/word routines, which restore ROM banking.
Assembly assertions prevent runs crossing $8000, including offset rows.

The public `GetSpecies*Pointer` APIs take a stable global word in BC and
return A:HL, carry clear, or A=HL=0/carry set on failure. DE is preserved;
BC/AF/HL are clobbered. Use `newfarcall` for cross-bank calls. Form-aware
readers take E=1..26 for Unown; all other ordinary species ignore E.
Every comparison uses the complete species word. These readers perform
no allocation, WRAM writes, interrupt masking or translation-table access.
They are mainline ROM readers using the existing far-read scratch
contract; they are not approved as new ISR entry points. M2b's masked
interrupt requirement still applies to translation APIs, not these
nonallocating readers. No production ISR was modified.

Interfaces cover packed base data, fixed-width names, cries, normal/shiny
ROM palettes, footprints, front/back pictures, icons, minis and masks,
normal/idle animations, frames, bitmasks and follower art. Existing far
tables are reused. Explicit far rows are added for icons and frames to
replace byte-threshold bank inference in the word interface. Unown has
separate form runs. Zero, holes, unsupported reserved words and out-of-
range indexes fail explicitly. $FFFE denotes Egg only in supported
families; $00FE remains an ordinary out-of-roster index, not an Egg alias.
Egg has no base data, cry, footprint, back picture or follower art here.
The existing Nown missing front/back-art sentinel remains in the data;
the word API reports failure rather than returning an executable $FFFF
pointer. Its other assets remain available.

The public pointer is a ROM source, not a new rendering/copying API.
Palette overrides remain in the established live-ID lookup path; the
word palette interface returns the underlying normal/shiny ROM pair.
Future activation must translate override keys and every byte adapter,
including forms, renderers and ability/held-item comparisons, together.
No claim is made that an expanded species can already play or render
through the current byte-ID game loop.

### Packed base records and preservation

Each ROM base record loses its redundant species byte: 30 bytes become
29. `base_species` retains a compile-time declaration and asserts table
position against the unchanged enum, without emitting a byte. WRAM's
30-byte structure and every address remain unchanged. `GetBaseData`
copies the 29-byte payload at wCurBaseData+1 and derives wBaseDexNo from
the live caller identity. Egg's existing size-only behavior is preserved.
The word base-data pointer refers to the payload starting with HP; its
consumer must supply its own runtime identity, never truncate BC.

All direct BaseData readers were converted atomically: gender and the
four AI type readers use the packed stride and field offset minus one.
The content validator/editor accepts compile-time identities and keeps
its existing legacy-fixture assertions. A new tool test validates and
edits packed declarations and still rejects mismatched identities.

All 253 base payloads, names, cries and both palettes, including custom
stats, types, items and TM compatibility, compare exactly with the approved
M2b ROM. All ten asset families compare all 253 species and all 26 Unown
forms by returned symbol/bank and baseline payload hash. Existing art
source changes only export symbols required by the word tables; no image,
animation or sound content is changed. Ability lists, effects and
species-specific held-item behavior retain their existing byte-ID paths.
The established regression suite still covers custom ability behavior.

`tools/m3a_baseline.py` freezes expectations from an explicitly supplied
approved M2b ROM/map/symbol directory, guarded by its SHA-256. It uses
legacy table origins, the icon bank split at $80 and frame split at $98.
Payload hash ranges stop at the next symbol or containing section end,
excluding free padding. The committed JSON fixture can be regenerated
independently; it is never derived from the converted readers. High-index
fixtures patch disposable emulator ROMs only, with runs crossing 255,
distinct valid assets at 256/257, null runs and a record ending exactly
at $8000. The permanent roster remains 253 species.

### Allocation and verification

The new section occupies 2,486 bytes in bank $75 at $4B7D–$5532. Packing
base records saves 253 ROM bytes, for net growth of 2,233. ROM0 remains
16,310 used / 74 free; ROMX is 1,566,340 used / 514,428 free. All WRAM,
SRAM and HRAM totals and all existing RAM symbol addresses match M2b.
The dormant translation allocation remains exactly 803 bytes. Mapper,
ROM size, SRAM size and RGBDS 0.7.0 are unchanged.

Working and clean archive builds pass without assembler warnings and
produce identical ROM, map and symbols. Release ROM SHA-256:
`f9ce2e1aaa43732b93c4d29a60ada24827762c04876ecd50f4e31389998bb278`.
Symbol SHA-256:
`5b7a157f8aed00bd844a84cc2e5acf8efe10a4fb4e31607466f836b071259f26`.

Smoke tests pass (2), regressions pass (58 plus the unchanged Gauntlet EXP
expected failure), content tools pass (4), base-stat validation passes and
all three Tower arrivals pass. The final `make test-migration` run passes
83 tests: the original 38 M2a/M2b tests and 45 M3a tests. Original
M2a/M2b assertions are preserved.
M3a adds baseline comparisons, invalid/reserved and high-word collision
tests, cross-bank/run boundaries, register/bank/stack restoration, dormant
state preservation, derived identity and Egg checks. Additional probes
verify normal/shiny override selection and canary-observed follower
recall/release through queued game scripts without changing party records.
Benchmarks retain 27 / 8 / 8 / 199 frames over five repeats.

Targeted fixture failures were investigated and corrected: the base ROM
stride is 30, asset spans must exclude section padding, single-byte PyBoy
slices need explicit handling, and legacy WRAM base/shininess routines
require their caller's correct source bank. No production regression
remains. No manual hardware session is claimed. Stop for M3a review;
M3b encounter/trainer/evolution conversion and live activation remain
separate checkpoints.

## M3b — Family checkpoints (complete; awaiting review)

Started from approved M3a `f1fcaf63d` with a clean migration branch.
The first coherent family converts grass/surf/swarm records to level
byte + global species word, preserving every map header, rate, slot,
level and species. Fishing rod entries are chance byte + species word +
level/index byte; time rows contain two word-species/byte-level entries.
Probability thresholds and time-group selection are unchanged. The live
byte-ID boundary validates complete words without allocating: zero is
empty, 1..253 retain their existing IDs, $FFFE is Egg, and unsupported
words fail with carry/A=0 instead of truncating or substituting an ID.
Dynamic IDs remain disabled; high words are parseable but are not yet
admitted into live byte gameplay fields.

Updated consumers include encounter selection, map strides and probability
offsets, nest scans, radio, active-swarm reporting, current-area searches,
detailed grass/surf percentages and fishing day/night listings. The Home
slot scanner tests the high byte and advances three bytes; it cannot match
$0101 to species 1 or treat payload $FF as an entry terminator. Fishing
uses zero only at the complete-word field, never as an unvalidated low byte.

ROM0's 74 spare bytes were fragmented into gaps of at most 15 bytes.
The nonallocating static bridge is banked in $75; its 10-byte far-word
wrapper occupies $00F5–$00FE and its 8-byte cursor wrapper $3FF6–$3FFD.
Together with the slot scanner, ROM0 grows 23 bytes (51 remain free).
Grass growth exhausted the bank-$0A packing that also held Trainer
Backpics. That independent section now floats within the existing ROM;
all consumers use BANK(ChrisBackpic)/BANK(DudeBackpic), so no pointer
assumes its former bank. No mapper, ROM capacity, RAM or storage changes
are involved. The first-family map has ROMX 1,568,666 used / 512,102 free;
all RAM totals and existing RAM addresses remain unchanged.

Frozen M3a fixtures compare every converted land/water map slot and all
rod/time rows. Targeted tests check high-byte rejection, empty/reserved
values, probability boundaries, full-word area matching and real rod
decoding. Initial scanner-fixture failure was a wrong byte patched in the
fixture; the expected low/high word was corrected. Build, smoke (2),
regressions (58 plus unchanged Gauntlet EXP xfail), targeted tests (10)
and five-repeat benchmarks (27/8/8/199) pass. The complete migration suite
passes 93 tests and content tools pass 4; base-stat validation passes.
The first suite exposed changed embedded near-pointer bytes after Unown's
animation section floated to a different address. Its approved placement
is now explicit at bank $31:$7AFD; the original asset assertions pass
unchanged. No gameplay regression or benchmark regression remains.

Trainer, facility, evolution/breeding, gift/trade/script and remaining
encounter families still require conversion and final M3b acceptance.
This family commit is not completion of M3b and does not authorize M3c.

### Trainer family

Trainer and scaled-team declarations now emit level byte + species word;
nickname, DVs, EVs, item and moves retain their original representations.
Frozen approved-M3a records compare 215 trainer entries across 50 distinct
group/team regions; aliases continue to share their existing data.
`SkipTrainerMon` handles all 32 ordinary optional-field combinations;
`SkipTrainerEntry` recognizes names, type headers and level-boundary end
markers. Names and copy-party selection use this structured skip instead
of scanning arbitrary payload for $FF. Random pools are selected through
explicit far pointers, and individual candidates are skipped by schema
before consuming their $FE delimiters. Embedded $FE/$FF in a species word,
DVs, EVs, items or moves cannot terminate either scan early.

Species decoding checks the full word before inserting a live mon.
Unsupported high words return carry before insertion, including proper
unwinding of the saved random-pool cursor. Normal completion clears carry
explicitly. No allocation, table initialization or persistent changes
are introduced. Shuffling retains its existing complete-record routine.

The battle-transition level reader also used an obsolete two-byte group
pointer and raw terminator scan. It now honors the existing three-byte
far group table and the same structured skipper. Bracket thresholds and
level rules are unchanged, including MAX_LEVEL=50 and last-bracket
fallback. Tests cover every Falkner bracket boundary and levels above
the cap, random one/six-member teams and explicit unavailable-word failure.
Initial test-fixture failures were PyBoy's exclusive $8000 endpoint and
an incorrect expectation that level 100 would bypass the existing cap;
both were corrected without changing existing assertions.

Six targeted tests and the existing Falkner scaling regression pass.
Final M3b-wide regression/benchmark acceptance remains required after all
families. The old trainer-preview fragment after the unconditional returns
in ValidateTempWildMonSpecies is unreachable and has no external callers;
its raw scans are historical dead code, not an active trainer reader.

### Tower/Factory family

`bt_mon` emits word species + byte item + four byte moves, seven ROM
bytes. Pool divisibility/count assertions and selection's multiplier now
use seven; the decoded prefix is explicitly six bytes. Decode validates
the complete species before writing, then writes the existing byte ID and
copies the remaining five fields. Clear length uses the decoded prefix,
not the wider ROM stride. Empty, Egg and unsupported identities fail
atomically. Pool selection propagates failure and the top-level party
generators unwind their bank/stack/SRAM context without substituting an ID.

No live party record, template, six-slot loop, 401-byte Tower copy region,
SRAM record or previous-team history changes format. Current static IDs
remain the history keys until the later storage/activation gate. Both
normal Tower opponents and Factory player/offers use the same decoder.
Frozen M3a data checks every pool field and every decoded prefix. New
sentinel tests prove invalid words cannot partially overwrite scratch.
Success flags are cleared explicitly before returning from generation,
independently of Champ-selection branches and the caller's saved flags.
Three facility probes plus the existing six-slot Factory exchange/resume
and queued Factory/nested-menu tests pass; all three real Tower arrivals
pass. The six-slot success probe computes slots 4–6 from the actual stride,
because the legacy struct only names slots 1–3. Final M3b-wide verification
remains required after the other families.

### Evolution/breeding family

Only evolution targets widen: method/requirements stay bytes, target is
a word, method zero ends evolutions, and level/move pairs remain bytes.
The `evolution` macro emits that schema. Frozen M3a expectations compare
all 253 entries and every following learnset byte. Methods are skipped
at record boundaries, including the extra stat-comparison parameter;
zero parameters and target high bytes cannot masquerade as terminators.

The nonallocating banked skipper serves level-up learning, initial move
filling, breeding inheritance, the relearner and both field-move readers.
Evolution checks/readback and pre-evolution matching validate whole words.
Unavailable targets fail without inserting an incorrect species or
starting an invalid evolution. The detailed evolution page advances over
both target bytes. Party-item compatibility walks ROM records directly,
eliminating its fixed-size scratch copy of variable evolution records.
Eviolite's first-method check needs no format change. The legacy Moon Ball
next-record check advances four bytes now, preserving its existing field
selection rather than introducing an unrelated capture-effect change.

Five targeted tests pass: all records/skips, zero/high-word payloads,
level threshold/target, pre-evolution high-byte non-aliasing, and actual
breeding level-up inheritance. The inheritance probe forces an empty
egg-move list in private emulator ROM, then observes the common skipper
and unchanged parent moves. No move IDs, learnsets, evolution conditions,
live mon records, Day Care persistence or permanent roster changes occur.

### Scripts, trades and gifts

Species operands in checkpoke/checkpokelevel, givepoke/giveegg, getmonname,
pokepic, loadwildmon and cry are words. Other operands retain their existing
widths, including item, level, flags, string-buffer number and optional
name pointers. Command IDs are unchanged. `GetScriptSpecies` consumes both
bytes and performs nonallocating static conversion, preserving HL/BC/DE.
An unavailable word clears the result and script stack and stops the script
explicitly; it cannot continue by interpreting the remaining operand as
an opcode. Zero retains each command's existing empty/script-variable
semantics. The `species_word` macro normalizes symbolic EGG to $FFFE while
literal $00FE remains an ordinary word, ready for the later enum split.

NPC trade ROM sources grow from 32 to 34 bytes for their two species words.
GetTradeAttr uses the new stride while preserving BC, and species access
uses whole-word validation. All nickname, DV, item, ID, OT, gender and ball
fields retain their byte-for-byte source data and their computed offsets.
Requested/offered identities are checked before committing a trade flag.
Dependent location-page readers use the new field offsets and word reads.

Odd Egg ROM records grow from 48 to 49 bytes. Only the source identity
widens: `DecodeOddEgg` validates it before writing the unchanged 48-byte
live party record. Probability words, ordering, DVs, stats, moves and PP
are preserved. Persistent 47-byte save records and all storage formats
remain unchanged. No runtime translation maps or allocation are activated.

Seven targeted tests pass: assembler-level command bytes (including high
indexes and Egg), parser bank/register/stack integrity and failure, record
alignment, all four trade records/attributes, all fourteen Odd Egg records,
optional gift names/items and Egg insertion, and actual trade replacement
with unchanged offer fields. Fixtures were corrected to use the actual
48-byte party stride and the town fixture's existing three-member party;
these were test assumptions, not engine regressions. Macro fixture commands
also need RGBDS indentation. Original tests/assertions remain unchanged.


### Remaining encounters and location metadata

Tree/rock rows now contain chance byte, species word and level byte;
contest rows contain chance byte, species word and two level-limit bytes.
The fallback contest row uses the same five-byte schema. Tree rare-set
selection skips complete four-byte records before reading the one-byte
chance-boundary terminator. No species or level payload is searched for
$FF. Native area summation retains one ROM bank switch, preserves DE,
checks both species bytes and advances the complete record. Contest
selection rejects unavailable/empty/Egg identities before the repel path.

Contest NPC score rows widen species only (word species + word score);
class/ID headers and the live scoreboard retain their format. Judging's
multiplier is four. Casino records are four bytes and event/gift location
records eight bytes. Both now end with the full reserved word $FFFF.
Their readers check the whole terminator and advance by named record
lengths; $00FF payload cannot terminate a list. Coin words, event flags,
map IDs, hint text and hint pointers retain their meanings. Trade-page
iteration uses NPCTRADE_GETMON instead of the old literal offset. These
are dependent source readers, not the deferred M3c dex identity/flag work.

The final current-bank cursor reader is the inline `read_species` macro,
which replaces the earlier eight-byte ROM0 cursor bridge. It has identical
word consumption and AF/BC/DE semantics, avoids the extra call/return, and
keeps scarce ROM0 gaps available. The 10-byte GetFarSpeciesID bridge remains
at $00F5–$00FE; GetStaticSpeciesID remains in bank $75. The final ROM0 total
below supersedes the first-family interim figures.

Eight remaining-family cases compare all original tree/rock/contest rows,
all contestant score records and location fields/text. They cover all 100
contest probability rolls, tree selection/rare skipping, high-word
rejection, full-word low-$FF metadata scans and judging score/ordering.
The fishing tests additionally exercise daytime, night and evening
word rows. New emulator modules reuse the existing town snapshot helpers
with independent disposable Game instances; assertions are preserved.
No existing migration/regression assertion was removed or relaxed.

### Final M3b acceptance

The migration branch remains `codex/16bit-migration`, starting clean from
approved M3a `f1fcaf63d`. Verified family commits are `7c5f8bdfb`
(encounters/fishing), `f300577c4` (trainers), `218438f95` (facilities),
`8f3e51587` (evolution/breeding) and `2d54fb694` (scripts/trades/gifts).
The final commit completes the remaining encounter/metadata family and
records the final acceptance below; earlier outstanding-family statements
in this section describe their individual checkpoints.

- Working build and isolated clean archive build pass under RGBDS 0.7.0.
  ROM, symbol and map artifacts compare byte-for-byte. The twelve distinct
  existing PNG warning lines match the M3a clean build; no assembler/linker
  warning was introduced.
- `make test`: 2 smoke tests and the PyBoy compatibility probe pass.
- `make test-regression`: 58 pass and the existing Gauntlet EXP expected
  failure remains unchanged.
- `make test-migration`: 123 pass, comprising the original 83 M2/M3a cases
  and 40 M3b cases. Source expectations are frozen from approved M3a,
  independently of the new word writers. Existing M3a asset assertions
  remain unchanged, including the pinned Unown animation pointer bytes.
- `make test-tools`: 4 pass. `tools/content_tools.py validate` reports a
  valid base-stat table. `tools/test_tower_arrival.py` passes all three
  normal arrivals, checking 143 frames each.
- `make benchmark`: five repeats each remain movement 27, battle startup 8,
  AI decision 8 and Protect 199 frames; every baseline delta is zero.
- Six live facility records, the full 401-byte Tower copy, existing menu
  routes, canaries and bank/register/stack restoration checks pass.
  Targeted probes also exercise invalid/high-word failure paths and
  record alignment. No unresolved test or benchmark regression remains.

Final linked memory, used/free bytes:

| Region | Used | Free | Change from M3a used |
| --- | ---: | ---: | ---: |
| ROM0 | 16,330 | 54 | +20 |
| ROMX | 1,569,888 | 510,880 | +3,548 |
| WRAM0 | 4,069 | 27 | 0 |
| WRAMX | 28,628 | 44 | 0 |
| SRAM | 32,155 | 613 | 0 |
| HRAM | 127 | 0 | 0 |

Net ROM growth is 3,568 bytes relative to approved M3a. Every preexisting
RAM symbol address is retained, not only symbols with w/s/h prefixes.
There is no new WRAM/SRAM/HRAM allocation; the dormant 803-byte state at
bank 3 $D300–$D622 is unchanged. ROM remains 2 MiB, header mapper/ROM/RAM
bytes $10/$06/$03 (MBC3, 32 KiB SRAM). No storage capacity is reduced.

Artifact SHA-256:

| Artifact | SHA-256 |
| --- | --- |
| ROM | `188941fdbc19e8ea9d589b60ab1e1d6c9e2b9555a4522475b29d2592aefe578b` |
| Symbols | `7643db7656738ef0e971f317c3779705425fc608c09ecbf7bb142fc88eb27001` |
| Map | `9fa44ff58e6ec7e77c678a45f11101119d077c51a62a1e0f14cb325e184c92de` |

Live gameplay continues to use the existing 253-species byte enumeration.
Static input validation accepts existing identities and the explicit Egg
sentinel where permitted; high-index fixtures prove word parsing and
bounded rejection without aliases, not playable roster expansion. No
runtime table initialization, allocation or dynamic activation call was
added. No ISR allocation path, move/item widening, persistent format,
mapper, ROM capacity or toolchain change is introduced. Full six-Pokémon
Tower/Factory structures, 48-byte live party records and 47-byte persistent
records retain their existing layout and behavior.

Before activation, finish global dex/flag/menu work (M3c), remaining live
byte adapters and hardcoded comparisons, root/union ownership and lifetime
integration, peak-live-capacity proof, safe interrupt call sites and link
compatibility. The translation APIs retain the M2 mainline/interrupt
contract; these static source readers do not allocate. Persistent species
and move storage must support a roster above 255; investigate packed
12-bit storage at its later design checkpoint. No byte dictionary is
adopted as the final storage design here. No manual hardware session is
claimed. M3b is complete and stops for review; M3c has not begun.


## M3c — Pokédex, menu and palette integration

Started clean from approved M3b `90dde06a6` on `codex/16bit-migration`.
M3b acceptance results are reused as the comparison baseline. This checkpoint
changes the identity representation of the coupled dex list, cursor, search,
flags and palette consumers together; splitting a word-list writer from its
readers/skippers would leave an unbuildable or misaligned intermediate state.
Dynamic translation remains dormant throughout.

### Word lists, navigation and flags

Both New/Johto and alphabetical ROM order tables contain stable words, with
unchanged species ordering. Natural order generates words directly. Counts
and absolute positions, search counts, scroll offsets and their backups are
words. The seven/four-row listing cursor and five-column grid row/column
coordinates remain screen-local bytes with explicit capacity assertions.
The counted list holds 512 word entries plus a zero word sentinel; readers
validate both the count and capacity and reject zero/$FFFE/$FFFF as species.
A low byte $FF alone is never a terminator. Search compacts complete words;
current-area insertion deduplicates whole indexes while retaining grass-
then-surf encounter order. Type search uses the global base-data reader,
not a temporary live ID or allocation.

The selected global identity and fifteen grid cell identities are words.
Existing byte art/menu fields remain static adapters while activation is
disabled: unavailable words yield zero/failure and cannot alias a low ID.
The word identity survives selection and number display independently.
Number formatting handles 0..999 and emits explicit ??? above the existing
three-digit interface limit. Grid byte-range numbers retain a specialized
fast path. New-entry screens use a word formatting boundary without changing
their interface, tile layout or graphics.

`DexIndexFlagAction` accepts a one-based global word, explicit word bit limit
and array pointer; it bounds checks before touching memory and rejects empty
and reserved values. `CountDexFlags` counts meaningful bits into a word and
ignores padding. Global seen/caught query wrappers restore BC/DE/HL, ROM/WRAM banks and
stack without allocation or interrupt masking. Legacy setters/checkers and
Egg rollback are static adapters until M3d. Grid counts, trainer-card and
continue-menu counts and Oak rating buffers/thresholds use words. Oak's last
rating now has a full-word maximum, with unchanged current-roster thresholds,
text and sounds.

### Memory ownership and palette keys

No linked RAM allocation grows and no existing RAM symbol moves. The final
layout reuses:

| Owner | Bytes | Existing reservation |
| --- | ---: | --- |
| Word order list, 512 entries + zero sentinel | 1,026 | bank 3 $DBFC–$DFFD, unused legacy Tower tail |
| Word cursor/count/selection/cell state | 52 | original 256-byte wPokedexOrder scratch |
| Palette word keys, 32 entries | 64 | original 254-byte wMonPalOverrideSlots reservation |
| Palette editor stable selection | 2 | unused padding after the 64 word-key bytes in the original bank-5 lookup reservation |
| Oak word count buffers | 4 | existing Miscellaneous WRAM 1 union arm |

The Tower RAM section uses explicit union arms to retain its original full
4 KiB size and all legacy addresses. Assertions put the new list beyond the
full six-Pokémon copy, the dormant 803-byte state and the old $D800 menu
map; its final two legacy bytes remain outside the list. Targeted searches
find no live consumers of the old tail labels or literal tail addresses.
Bulk-write hooks and canaries must verify normal Tower, Factory, save,
decompression and window routes at acceptance. A new game can clear this
scratch before menu ownership; no active list is relied on across gameplay.
Each list API switches to bank 3 for its bounded operation, then restores
the caller bank and result flags, including early returns.

The initial map-union list candidate was rejected during the return-path
audit: CloseSubmenu redraws from existing map blocks. The final dex list and
state do not overwrite those blocks, preserving temporary map edits exactly.
The LCD/VBlank grid handlers continue to consume their existing fixed
palette/OAM buffers; no ISR allocates, searches a translation table or uses
the new list workspace. New-entry registration does not initialize the full
dex list or disturb its bank-3 reservation.

Palette runtime lookup compares stable word keys in a bounded 32-entry
sidecar, independent of runtime handle assignment. Its temporary editor
selection uses two padding bytes in the same bank-5 reservation, so entry
allocation does not touch map blocks; a full 1,300-byte map canary verifies
this boundary. Editor entry captures a
stable selection once; variant loading and commit use that word rather than
rereading a possibly reassigned live ID. ROM defaults use the M3a global
palette reader. Rebuild/compaction reconstruct keys from the current static
serialized identifiers; primary and backup serializers retain exactly their
original 322-byte format and all 32 overrides. The existing M3a palette test
now initializes count/entries through RebuildSlots instead of writing the
removed dense byte lookup; every original assertion is retained.

### Initial buildable checkpoint

The word-list/cursor/flag API/palette core builds and passes 200 migration
cases, 58 regressions plus the unchanged Gauntlet EXP expected failure,
2 smoke tests, 4 tool tests, content validation and five-repeat gameplay
benchmarks (27/8/8/199). Its isolated clean build matches ROM/symbol/map
artifacts. A one-frame first-grid-page regression was investigated and
removed with the original fast byte-range number formatter and a local
static-ID boundary; all nine grid render/latency comparisons now pass.

The remaining M3c task is to feed the selected/cell global words directly
into menu seen/caught queries. Some core call sites still use static-byte
flag adapters at this initial checkpoint. Convert them and add explicit
handle-remapping fixtures before declaring M3c complete; general gameplay
adapters and dynamic activation remain M3d gates.

### Storage and activation gates

Release seen/caught arrays remain 32 bytes each for 253 ordinary species,
and all saves, previous-entry bytes, party/PC/Day Care records and palette
entry formats remain unchanged. High-index tests use private emulator ROM
runs and separate flag buffers with explicit bounds, never release roster
or save expansion. A 257-species flag layout would need two extra WRAM bytes
and four extra SRAM bytes across primary/backup; 512 species would need 64
extra WRAM and 128 extra SRAM bytes. Serialized word palette keys would
add 32 bytes per copy (64 total) if stored without a packed codec. None of
these persistence allocations are implemented here.

Before M3d activation, choose and prove capacity-preserving packed storage
supporting more than 255 species and moves; investigate the requested
12-bit approach at that design checkpoint. Grow/map global flags with the
chosen roster, version/checksum both save copies and palette keys, and
resolve previous-entry persistence, link compatibility, all live byte
adapters/comparisons and root/union ownership. Global word lists/keys are
not GC roots; the existing live icon/selection handle caches still require
owner/lifetime gating before collection is enabled. Legacy script count
results and critical-capture count thresholds remain byte consumers bounded
by the unchanged roster; their activation audit must preserve custom effects.
The 512-entry workspace and existing 999 display limit are explicit UI bounds,
not a promise of unlimited roster storage. No M3d work or activation is begun.

### Final query and compatibility integration

After verified core commit `1d3eefebe`, selected-entry, grid-cell and grid
cursor seen/caught queries now pass their stored global word directly.
They no longer index flags using a cached byte ID. Six private remapping
cases distinguish 1 from 257 with different flag bits, vary the cached byte
ID without changing identity, and reject an unavailable live/art boundary.
No dynamic ID allocation or live roster activation is used by these probes.

The final contract audit retains the original SmallFarFlagAction semantics
for static public callers: HL/B/E are preserved, D is zero, and A/C return
the checked bit or the updated whole byte for writes. Three new contract
cases cover reset/set/check, byte boundaries and the last valid species;
invalid byte indexes fail explicitly before writing. The byte path directly
calls the existing routine while word menu queries use the new bounded
helpers. This also removes an observed two-frame registration slowdown
from an intermediate compatibility wrapper; the original 18-frame bound
and all visual assertions are retained. A cold six-byte rejection routine sits at ROM0 $0021–$0026; Home
ends at $3FFF and the remaining ROM0 gaps are fragmented. No general flag
routine behavior or item representation changes.

### Linked memory and clean-build ledger

The working and isolated archive builds produce identical final ROM,
symbol and map artifacts under RGBDS 0.7.0. Mapper/header bytes remain
$10/$06/$03: 2 MiB MBC3 with 32 KiB SRAM. Every one of the 16,636 original
symbol entries at RAM addresses $A000 and above is retained. Net ROM
increase from M3b is 1,589 bytes (ROM0 +11, ROMX +1,578).

| Region | Used bytes | Free bytes |
| --- | ---: | ---: |
| ROM0 | 16,341 | 43 |
| ROMX | 1,587,850 | 474,346 |
| WRAM0 | 4,069 | 27 |
| WRAMX | 28,628 | 44 |
| SRAM | 32,155 | 613 |
| HRAM | 127 | 0 |

Changed ROM bank totals, used/free in bytes; all other bank totals retain
the approved M3b ledger. Floating sections repack within the same ROM.

| Region / bank (hex) | M3b used/free | M3c used/free |
| --- | ---: | ---: |
| ROM0 $00 | 16,330 / 54 | 16,341 / 43 |
| ROMX $03 | 16,377 / 7 | 16,384 / 0 |
| ROMX $09 | 16,383 / 1 | 16,384 / 0 |
| ROMX $10 | 16,366 / 18 | 16,365 / 19 |
| ROMX $1E | 16,336 / 48 | 16,366 / 18 |
| ROMX $20 | 16,367 / 17 | 16,327 / 57 |
| ROMX $21 | 16,382 / 2 | 16,377 / 7 |
| ROMX $25 | 16,302 / 82 | 16,366 / 18 |
| ROMX $26 | 16,383 / 1 | 16,352 / 32 |
| ROMX $2A | 16,384 / 0 | 16,337 / 47 |
| ROMX $2C | 16,383 / 1 | 16,299 / 85 |
| ROMX $2D | 16,298 / 86 | 16,384 / 0 |
| ROMX $2F | 16,327 / 57 | 16,343 / 41 |
| ROMX $30 | 16,382 / 2 | 16,380 / 4 |
| ROMX $32 | 16,307 / 77 | 16,384 / 0 |
| ROMX $34 | 16,383 / 1 | 16,384 / 0 |
| ROMX $37 | 16,384 / 0 | 16,296 / 88 |
| ROMX $38 | 16,384 / 0 | 16,327 / 57 |
| ROMX $39 | 16,369 / 15 | 16,383 / 1 |
| ROMX $3B | 16,330 / 54 | 16,384 / 0 |
| ROMX $3C | 16,382 / 2 | 16,295 / 89 |
| ROMX $3D | 16,373 / 11 | 16,384 / 0 |
| ROMX $3E | 16,384 / 0 | 16,383 / 1 |
| ROMX $3F | 16,382 / 2 | 16,312 / 72 |
| ROMX $41 | 13,087 / 3,297 | 14,692 / 1,692 |
| ROMX $75 | 5,473 / 10,911 | 5,598 / 10,786 |

All RAM bank totals are unchanged:

| Region / bank (hex) | Used bytes | Free bytes |
| --- | ---: | ---: |
| SRAM $00 | 7,648 | 544 |
| SRAM $01 | 8,151 | 41 |
| SRAM $02 | 8,178 | 14 |
| SRAM $03 | 8,178 | 14 |
| WRAM0 $00 | 4,069 | 27 |
| WRAMX $01 | 4,088 | 8 |
| WRAMX $02 | 4,094 | 2 |
| WRAMX $03 | 4,096 | 0 |
| WRAMX $04 | 4,096 | 0 |
| WRAMX $05 | 4,062 | 34 |
| WRAMX $06 | 4,096 | 0 |
| WRAMX $07 | 4,096 | 0 |
| HRAM $00 | 127 | 0 |

Artifact SHA-256:

| Artifact | SHA-256 |
| --- | --- |
| ROM | `9e7b386098e2bd51857268b0a4d91d9db6290ded310f5b5547eb3c8b3423eb16` |
| Symbols | `faf78a16e29154f56e4db76ac19b6012089ca8d8917ef31137f0f73a3cc493b9` |
| Map | `32b69f3499efd2d837acd458feae5e423b26fd9cf19bb4f496929e2167095118` |

The existing PNG warnings match the prior clean build after removing
interleaved parallel-build command output; there are no assembler/linker
warnings. An isolated parallel build encountered an EINVAL launch error
for pokemon_animation_graphics. The generated ELF tool ran normally
unchanged; a serial retry regenerated the remaining assets successfully.
The final assembly/link artifacts were rebuilt and match the working
build exactly. No tool source change was needed.

No ROM or RAM capacity, mapper, toolchain, save field or permanent roster
change is introduced. No active map-block data, window stack space, PC
capacity, six-mon Tower region or M2 state is borrowed by the dex list.

### Verification record

M3c final acceptance passes on the final ROM above:

- `make test`: 2 smoke tests and the PyBoy compatibility probe pass.
- `make test-regression`: 58 pass; the existing Gauntlet EXP expected failure
  is unchanged. No new expected failure is introduced.
- `make test-migration`: 210 pass, comprising the original 123 cases and
  87 M3c cases. Original assertions remain; only the M3a palette fixture's
  obsolete dense-lookup setup changes to use the rebuilt word-key store.
- `make test-tools`: 4 pass. `tools/content_tools.py validate` reports a
  valid base-stat table. All 3 `tools/test_tower_arrival.py` normal arrivals
  pass, checking 143 frames each.
- `make benchmark`: five repeats per scenario remain movement 27, battle
  startup 8, AI decision 8 and Protect 199 frames; every baseline delta is zero.
- All 253 species/data/assets remain covered by the existing M3a assertions.
  Frozen approved-M3b fixtures compare both complete ROM orders, type-search
  results, nine grid buffer/OAM renders, the entry header and registration.
  Word number formatting, empty/partial lists, last pages, all D-pad moves
  through the 512-entry boundary, whole-word deduplication, high-index valid
  base-data fixtures, independent flags/counts and palette key collisions pass.
- Menu order/grid latency does not exceed M3b: old/new order has a 1-frame
  ceiling, alphabetical 3, tested grid entries 12–13, header 7 and registration
  18. The one-frame grid and intermediate two-frame registration regressions
  were resolved without relaxing these assertions.
- Reset/set/check ABI cases preserve legacy A/C results, HL/B/E and D=0.
  Word queries preserve registers/banks/stack and remain independent of a
  reassigned cached byte ID. Unsupported live boundaries remain unavailable.
  Primary/backup palette round trips retain all existing entry bytes/widths.
- Layout assertions, canaries and bulk hooks protect both the new tail and
  the complete original six-mon Tower copy/M2 reservation. Palette allocation
  preserves all 1,300 map-block bytes; the normal pause/grid/entry/search/exit
  route preserves an explicit map edit.

Private UI probes use an entry interrupt precondition and a DI return trap:
plain frame-boundary polling can repeatedly sample an audio ISR after a
routine has returned. This fixture issue was diagnosed independently on
M3b; neither the original assertions nor game interrupt control is weakened.
High-index ROM/flag patches remain in disposable emulator instances and are
absent from release data. No manual hardware session is claimed.

No unresolved build, test or benchmark regression remains. The final query,
compatibility and memory results complete core checkpoint `1d3eefebe`.
M3c is complete and stops for review. M3d, live dynamic IDs, persistence
conversion, roster expansion and move/item conversion have not begun.

## M3d-1 — Persistent identity and recovery design

Design for approved M3c `efa40cd8d`. This supersedes the M1 dictionary option.
No format, code, roster or active allocation changes in this checkpoint.
All proposed addresses below are inclusive, all offsets hexadecimal unless
labelled decimal. Sizes are bytes. Existing evidence comes from the M3c
symbols/map and targeted reads of the writers as well as their consumers.

### Decision and bounds

Use a versioned pair of complete save images with separate working data,
copy-on-write PC records and one parity record per PC bank **in each image**.
Keep the 2 MiB MBC3 cartridge, 32 KiB SRAM, 16 × 20 visible slots, both
174-record pools and the 47-byte stride. Stable indexes go on disk from the
first new-format save, including moves. No saved handle tables or byte
dictionaries. M5 changes the live move adapter without changing this layout.

- Global APIs use unsigned words. Store ordinary species 1–512 ($0200)
  and moves 1–4095 ($0FFF), subject to actual ROM membership and non-null
  data. The bit codec can express 4095 in either field. The dex workspace
  and flags cap species at 512. These are storage limits, not a claim that
  ROM, battle animations, scripts or link protocols already support them.
  Both release enums still end at 253. Make the build fail for out-of-range
  constants, incompatible tables or strides. A future change to existing
  index meanings requires a new identity schema or explicit migration.
- Zero is absence only where defined (empty move, inactive optional field,
  unused record). A referenced PC mon always has a real underlying species.
  Runtime species $FE and $FF mean egg and end ($FFFE and $FFFF globally).
  Move $FF means $FFFF where a terminator is legal. None is an ordinary
  packed identity. Test $00FD, $00FE, $00FF, $0100, $0101, $01FF and $0200
  as full words. Separate the egg constant from the growing species enum
  and the $FF animation namespace from move constants before expansion.
  Reject $1000 and larger before packing, invalid holes, stale handles,
  missing mappings and illegal markers. Never mask to make a value fit.
- Resolve each owned live byte once under its current table. While dormant,
  use validated static adapters and reject unavailable words at the live
  boundary. No allocation to scan boxes, validate saves or compare keys.
  Decode only after validation, then acquire and root each live result before
  the next allocation. No ISR, nested GC or allocation with rIE enabled.
  Keep interrupts available during bulk I/O and CRC work. Preserve registers,
  stack, ROM, rSVBK and SRAM selection/enable state across banked calls.
  A failed conversion must leave the original owner intact or abort an
  unpublished load. No fallback to a low byte, different mon or move.

### PC codec and field evidence

`macros/ram.asm` (box_struct, savemon_struct), the constants in
`constants/pokemon_data_constants.asm` and the linked wEncodedBufferMon
agree. Use this wire layout (offsets **decimal**, relative to record start).

| Bytes | Stored value |
|---|---|
| 0, 1, 2–5 | Species low, unchanged item, move lows in slot order |
| 6–7, 8–10 | Original trainer ID and full EXP, existing byte order |
| 11–16, 17 | HP/Atk/Def/Speed/SpAtk/SpDef EVs and caught ball |
| 18, 19 | Move high nibbles for 1/2 and 3/4 respectively, earlier slot in bits 0–3 |
| 20, 21–22 | Unown form and both DV bytes |
| 23 | Four PP Up pairs, slot 1 in bits 0–1 through slot 4 in bits 6–7 |
| 24, 25, 26–27, 28 | Happiness/hatch counter, Pokérus, caught time/level and gender/location, level |
| 29 | Species bits 8–11 in bits 0–3, egg in bit 4, bits 5–7 must be zero |
| 30–39, 40–46 | Ten nickname and seven OT characters with implicit terminators and checksum bits |

The ten-byte legacy StatExp span is fully accounted for. The two padding
bytes are explicitly named between ball and form. Both initialization paths
in `engine/pokemon/move_mon.asm` clear through form minus one. Battle and AI
copies skip this span or copy the struct, and the targeted offset/alias
audit found no separate semantic consumer of bytes 18–19. Use them **only
in encoded records**, restore zero in live buffers and prove this with
poisoned padding and computed-write probes before switching writers.

`CopyBetweenPartyAndTemp` in `engine/pc/bills_pc.asm` copies the list byte
to AltSpecies. Capture and contest-to-box writers set it from the current
species. Egg creation in move_mon writes the hatch species to the struct
and EGG to the list. Thus 20 high bits plus one egg bit fit in 24 bits
for valid records. Encode only if the list agrees with the real species
or is a legal egg. Reject any other divergence, including corruption
placeholders. Rebuild the normal list byte from the resolved struct handle,
or $FE for an egg. Never infer egg state from name, HP, EXP, level or form.

Preserve the existing PC semantics in EncodeBufferMon, DecodeBufferMon and
SetTempPartyMonData. PC withdrawal recomputes stats, restores PP from the
resolved moves and PP Ups, clears status, restores full HP except zero for
eggs. Party and rental snapshots retain current PP, HP, status and stats.
Do not run the PC healing path on them. Stage the packed bytes before
overlapping shifts and extract the high fields before reverse copies.
Retain the existing reversible character set (space, @ and START escapes
$46/$47/$48), implicit terminators and ChecksumBufferMon weighting including
seed 127 and the skipped multiplier at the name boundary. Cover bytes
0–29 and the 17 low-seven-bit characters. The first 16 character high bits
carry the checksum MSB first and the last must be zero. Verify on scratch
before any lookup, never write the checker's normalized result to source
SRAM. Reject unencodable character collisions instead of silently losing
text. Keep the Bad Egg display/error path separate from valid save data.
The extra image CRCs below cover even checksum-preserving substitutions.

### Save image and persistent owners

A and B have identical $184E-byte layouts. New integer fields are little
endian. Preserve the byte order of existing opaque data. Relative offsets
are the same in both banks. The body CRC covers every payload byte.

| Offset | Size | Contents |
|---|---:|---|
| 0000–001F | 32 | Version, generation, integrity and commit header |
| 0020–0026 | 7 | Options with existing normalization |
| 0027–0B9C | 2,934 | Player 2,084 + map 49 + Pokémon 801, transformed as below |
| 0B9D–0BA0 | 4 | PRNG snapshot |
| 0BA1–0D02 | 354 | Palette count/check and 32 × (word key, flags, four normal and four shiny bytes) |
| 0D03–0D14, 0D15–0D16 | 18 + 2 | Bag cursors and Options5 including their checks |
| 0D17–0E1B | 261 | Full Grand Gauntlet bag stash including validity byte |
| 0E1C–102B | 528 | 16 × (20 entry numbers, 3 bank-bit bytes, 9 name bytes, theme) |
| 102C–132C | 769 | Six party mail, mailbox count and ten mailbox records, 48 bytes per message |
| 132D–1690 | 868 | Factory team 428, offers 428, check and 11 menu/control bytes |
| 1691–16A4 | 20 | Eight Tower state/trainer/reward bytes and six word history keys |
| 16A5–1780 | 220 | Latest and first Hall of Fame teams, 110 each |
| 1781–17E0 | 96 | Link totals and five trainer records |
| 17E1–17E9, 17EA–17EF | 9 + 6 | Crystal data with both GS flags, RTC status and five fake-clock bytes |
| 17F0–184D | 94 | Two 47-byte XOR parity records, SRAM bank 2 then 3 |

**Game block.** Keep the existing boundaries from wPlayerData to
wPokemonDataEnd. Replace the 119 anonymous bytes following wSelectedFollower
with 64 seen bytes and 55 high bytes. Use both old 32-byte dex arrays as
one 64-byte caught array. For N species each set needs ceil(N/8), so two
sets cost 64 at 253, 66 at 257 and 128 at 512. Reserve 128 now, +64 live
and +128 over two saves inside existing reservations. Use bit (index − 1)
LSB first. Require unused bits zero for the installed roster. Convert every
clear, count, copy, preview, egg flag undo and partial load that assumes
adjacency, 32 bytes or an eight-bit count. Keep the M3c word count path,
check script consumers and preserve critical-capture thresholds.

The 55 high bytes are in this fixed order, zero-based decimal slots.
The old identity fields hold **global lows** on disk. Store a complete
high byte per field and check the width and membership on read.

- 0–29 cover the six party structs, 30–34 and 35–39 the two Day Care
  parents, 40–44 wEggMon and 45–49 wContestMon. Each group of five is
  species then four moves. Preserve all other party/box bytes, OT and
  nickname arrays, item backups, breeding state, steps and hatch data.
  Retain generated eggs even before pickup. Use actual ownership flags
  and valid pending states, including partially populated Day Care.
- 50–52 are the three roamer species, preserving their level, map, HP
  and DVs. 53 is wBugContestSecondPartySpecies and 54 wPokepicWildSpecies
  with its existing roll, shiny state and DVs. Preserve contextual zero,
  egg or end as full words where legal. Clear unused identity slots,
  never resolve stale handles from an inactive record.
- Encode the six party list bytes as tags (0 unused, 1 normal, 2 egg,
  $FF end), retaining the seventh end position. Validate against count,
  underlying species, list end and context. `ContestDropOffMons` in
  `engine/events/bug_contest/contest_2.asm` masks slots 2–6 with count 1
  and a temporary end. Use the saved second byte and remaining list to
  recover the real length bounded by six, including an egg in slot 2
  or a one-member party. Preserve and root every hidden member until
  ContestReturnMons. Never clear the tail based on visible count alone.
- wSelectedFollower and wPlayerMonSelection are slots. Sprites, trade
  flags, Unown letters, last dex mode, object state, item IDs and TM/HM
  inventory counts retain their own domains. wPokedexEvoStage2/3 are UI
  coordinates/counters. Bug contest ranking scratch is outside the save.
  M3c's wPrevDexEntry is at 0:$C2D7 outside both game and options copies.
  Preserve its session lifetime with a stable word, no new save field.
  Rebuild derived caches on reload. No enemy, AI, menu or link scratch
  becomes a durable handle.

**Other owners.** Serialize palette keys from the M3c word array. Reject
duplicates, zero active keys, illegal flags and counts above 32. Compact,
delete and rebuild by whole key, including keys with low byte zero. Preserve
the nine payload bytes. Mail has a species even after leaving its owner.
Keep the 47-byte message layout plus a trailing species high byte per SRAM
message. Update write, draw, transfer, delete, swap, clear and mailbox
strides in mail.asm, mail_2.asm, party and PC paths. Keep live/wire mail
buffers separate with explicit conversion. Link records contain trainers,
not species. A negotiated link codec and rejection of unrepresentable peers
before trade remain gates. Never send runtime handles or silently widen
the existing serial buffers. The Gauntlet stash in gg_dungeon_bag.asm is
a bag, TM/HM quantities and pocket cursors, not another party. Both the
current dungeon inventory and the original stash must come from one image.

Factory uses `1 + 7 + 6 × (48 + 11 + 11) = 428` per snapshot. Keep all
six original OTs, nicknames and full party stats in each. Apply the PC
move-nibble rule to offsets 18/19 of each struct, with the corresponding
list byte carrying species high nibble and egg bit like PC byte 29. Enforce
six normal rentals when active, no egg, explicit empty snapshot when
inactive, seventh byte $FF for a full team. Keep the existing check,
phase, cursor, counts, slot pairs, offer kind, message and move slot
(the latter is a position). Decode individual offers too. Validate unique
species for a committed team and legal selections at each exchange phase.
The live player party must never be overwritten on disk by a rental.
`LoadPokemonData` after battles, menu exchange or link operations needs
a selected-image decoder including the associated high bytes and flags.
Tower history in load_trainer.asm intentionally remembers 3 + 3 species.
Compare and shift whole words without changing that rule or either six-mon
battle buffer. Preserve challenge interruption, reward and anti-reset logic.

**Space recovered from actual Hall of Fame behavior.** ram/sram.asm
reserves 30 × 104 = 3,120. AddHallOfFameEntry in engine/menus/save.asm
explicitly keeps the first and latest only, clearing the later slots.
GetHallOfFameParty skips eggs. Retain both teams per image, latest first,
first in slot 1 after the second induction. Store win count, six 18-byte
records (word species, ID, form, DVs, level, ten nickname bytes) and
member count in the former end byte. Zero unused entries and use count,
never scan a low byte. Decode back to the existing 104-byte display
buffer, restoring its terminator. Bound LoadHOFTeam to two and report
later requests absent. Stage induction with the Champion save instead of
calling the writer after SaveGameData. Copy unchanged history from the
selected image for other commits. This replaces 3,120 with 440 bytes
across both images, saving 2,680. It depends on retaining the current
two-team policy. Thirty independently populated teams per copy would
add 6,160 and cannot fit this plan. No legacy save import is assumed.

### Exact bank plan

Proposed SRAM placement. The working sections are disposable between
boots. No working bytes participate in validation of either image.

| Bank | Allocation | Used / free | Change from M3c |
|---|---|---:|---:|
| 0 | A000–A5FF graphics scratch, A600–BE4D B, BE4E–BFF9 working Factory team | 8,186 / 6 | +538 |
| 1 | A000–B84D A, B84E–BA5D working PC directory, BA5E–BD5E working mail | | |
| 1 continued | BD5F–BF0A working offers, BF0B–BF16 Factory controls, BF17–BF2A Tower, BF2B–BF8A link, BF8B–BF93 Crystal, BF94–BF99 RTC, BF9A–BF9B stack diagnostic | 8,092 / 100 | −59 |
| 2 | A000–BFF1 PC records 1–174 in first pool | 8,178 / 14 | 0 |
| 3 | A000–BFF1 PC records 1–174 in second pool | 8,178 / 14 | 0 |
| Total | 2 × 6,222 images + 3,834 other bank 0/1 bytes + 16,356 PC | 32,634 / 134 | +479 |

Explicitly change layout.link, section assertions and all bank selectors
together at cutover. Scratch stays put, including grid and GDMA alignment.
Check decompression extents. BattleFactory_SaveParty, BattleFactory_LoadParty,
BattleFactory_ReadByte and BattleFactory_WriteByte currently assume
BANK(sBattleFactoryTeam) for offers and controls.
Use explicit bank/address pairs for these, direct menu writes, RTC and all
A/B access. Do not treat the working directory and either saved directory
as adjacent. Remove the old sWritingBackup phase byte, old validation
markers, additive game checksums and padding arithmetic as one format change.

| WRAM bank | M3c and proposed used / free | Ownership in the proposal |
|---|---:|---|
| 0 | 4,069 / 27 | No new fixed globals. Reuse existing Hall display buffers in their own context. |
| 1 | 4,088 / 8 | DB85–DBC4 seen, DBC5–DBFB high bytes, DE99–DED8 caught. Existing buffer at D002 remains a union. |
| 2 | 4,094 / 2 | D1D2–D1FD existing two 22-byte PC allocation bitmaps, DDB8–DEBC existing Gauntlet stash. |
| 3 | 4,096 / 0 | Preserve D100–D290 six-mon copy, D300–D622 translation core and DBFC–DFFD dex list. |
| 4 | 4,096 / 0 | No change |
| 5 | 4,062 / 34 | D4A5–D560, 188 bytes inside the old palette lookup reservation, detailed below |
| 6 | 4,096 / 0 | No borrowing decompression memory |
| 7 | 4,096 / 0 | No borrowing window stack |
| WRAMX | 28,628 / 44 | Zero linked growth. HRAM also unchanged at 127 / 0. |

Bank 1 high bytes are serialization space, never an authoritative map
paired with mutable handles. Generate them from the same frozen owners,
consume before publishing a load and clear after use. Preserve the
selected follower at DB84 and Celebi event at DBFC. Check ResetWRAM,
start-menu packing, all fills and save ranges. Pin the bank-5 reservation
to **254 bytes**, independent of NUM_POKEMON. Keep D463–D4A2 keys and
D4A3–D4A4 editor identity. Narrow both MonPalOverrides_Clear and
RebuildSlots (currently NUM_POKEMON + 1 bytes) before assigning the tail.

- D4A5–D4A6 holds the session dex word. D4A7–D4E6 is a 64-byte staging
  buffer for one 47/48-byte record plus identity words or chunked I/O.
- D4E7–D515 is one 47-byte parity accumulator, reused per pool. D516–D541
  is a separate 44-byte duplicate/reference bitmap, one bit per physical
  record rounded up separately in each bank.
- D542–D560 reserves 31 bytes for generation (4), running and expected
  CRCs (8), two bank/address cursors (6), lengths/counters (4), two
  bank/entry pairs (4) and control/status (5). Stream the header, validate
  pools serially and reread where needed. No whole-image WRAM copy.
  These are proposed budgets, not measured call-stack headroom. Save and
  PC scratch must be non-reentrant. Use registers to bridge WRAM banks,
  never dereference a switched-out pointer. Prove nesting, stack high-water
  and canaries before use. No ROM expansion is budgeted. M3c has only
  43 fragmented ROM0 bytes, so bank the new code and measure placement.

### Transaction, integrity and recovery

Today VerifyChecksum covers only sGameData through sGameDataEnd. The
storage and mail backups, palette, PRNG, extras and rentals are outside
that sum. TryLoadSaveData trusts check bytes early, SaveAfterLinkTrade
writes both copies separately, and TryLoadSaveFile can write back before
all associated state is restored. A shared phase byte cannot establish
which external data belonged to a valid generation.

**Header contract** (offsets hexadecimal). 00–03 ASCII JF16, 04–05 format
1, 06–07 image size $184E, 08–0B unsigned generation, 0C–0F immutable
identity schema ID (initially 1), 10–13 CRC32 of 0020–184D, 14–17 and
18–1B CRC32 of the referenced records for pools 2 and 3 respectively,
1C–1D CRC16 of 00–1B, 1E guard $5A, 1F commit $A5 (invalid $00).
Use CRC-32/ISO-HDLC (reflected $EDB88320, initial and final XOR $FFFFFFFF)
and CRC-16/CCITT-FALSE ($1021, initial $FFFF, no reflection or final XOR).
Check vectors for ASCII 123456789 are $CBF43926 and $29B1. The directory
is protected by the body CRC. For each pool visit referenced entries in
ascending physical order, feeding the one-byte entry number then all 47
encoded bytes to its CRC, XORing just the records column-wise into initially
zero parity. Empty pools have zero CRC32 and zero parity. Unreferenced
records are excluded so unsaved writes cannot invalidate a good image.

**PC ownership.** Entry 0 is empty with a canonical clear bank bit.
Entries 1–174 select pool 2 or 3 via the directory bit. Reject out-of-range
entries, nonzero unused bits, duplicate physical pointers within an image,
invalid themes/names and bad records before pointer arithmetic. Sharing
between images is intentional. Replace FlushStorageSystem's contiguous
32-box walk with separate bounded scans of A, B and working directories.
Use the union of valid references plus reservations for allocation, and
the independent bitmap for per-image uniqueness. No PC record is a GC root.

Preflight all required entries before edits. Write and read-verify new
records before switching working pointers, releasing old ones only when
unreferenced. A failed edit must preserve the prior record, party, mail
and pointers. Replace the clear-first path in UpdateStorageBoxMonFromTemp
and occupied-entry spin in AddStorageMon. Repeated edits may reuse an
exclusively working record after complete staging and reversible validation.
Retain the existing space prompt/cancel semantics and MIN_MONDB_SLACK 10.
After mirroring, 348 − 320 = 28 spare even at full capacity. Different
dirty records can consume these before a save. Force a normal save at
the existing thresholds or refuse the edit cleanly. Never overwrite a
committed record for space. New game initialization must protect the old
save until authorized overwrite, including its PC references. No sanitizing
a committed directory in place.

**Save protocol.** Assume ordered SRAM writes with power loss possible
between any two stores, including mid-field. A corrupt marker alone can
never certify a body. Keep one validated immutable source throughout.

1. Pause mutation and stage a consistent clock, PRNG, owners and working
   data. Preflight identities, tags, directory, records and bounds. For a
   partial save stream unchanged fields from the selected valid image and
   explicitly overlay only the requested consistency group. Never persist
   unrelated unsaved play, rental WRAM or a mixed party/mail generation.
2. Pick the invalid/older slot, B first for identical valid mirrors and
   A for an empty cartridge. Invalidate its commit byte and read back
   before writing anything else there. Stream payload, parity and header
   with generation + 1 modulo 2^32, then guard. Re-read and validate all
   bytes, references and checks while still invalid. Write $A5 **last**
   and verify. On pre-commit failure leave the other source untouched.
3. Once committed, the new generation wins. Invalidate the other slot,
   mirror the exact verified bytes with the same generation and commit it
   last. Do not resample live state. If interrupted here the new copy
   stands alone. Do not reclaim old PC references until their owner is
   invalidated. After a mirror failure report degraded redundancy, retry
   repair before allowing more PC writes and never report a failed save
   as successful. No destructive first-save erase pass.
4. At boot validate both independently including schema, header, body,
   bounds, graph, per-record checksums, CRCs and parity **before** trusting
   options, difficulty, ID or preview. Choose a sole valid image or the
   newer generation using unsigned distance in 1..$7FFFFFFF. Require
   equal generations to match exactly. Half-range ambiguity or unequal
   same-generation images require explicit recovery, never a merge.
   Reject unknown versions without auto-overwrite. If neither is usable,
   distinguish blank, interrupted first save and corruption where possible.
   Show the error and require explicit overwrite for unrecognized data.
5. Restore disposable working sections from the winner and rebuild allocation
   state. Repair the other image from validated serialized bytes only.
   A reset while restoring working data simply repeats selection. After
   semantic preflight, initialize translation state only at a future
   activation gate, decode into owned live fields, restore banked extras
   and rebuild caches before letting gameplay run. Failure to allocate is
   a recoverable load error, never grounds to rewrite a good save. A partial
   in-session reload must retain the live tables and other owners.

**Shared-media limit.** Each image can be validated and loaded without
the other image, working state or any translation map. Two physically
disjoint sets of 320 × 47 would cost 30,080 bytes for mons alone. The
two images therefore share immutable PC data. With a valid image body,
one known bad record per pool can be reconstructed by XORing the other
referenced records with that image's parity. Verify the reconstructed
checksum, full bank CRC, identities and parity before accepting it. If
the checksum does not locate the fault, try each possible single erasure
at most once, accepting only a unique fully verified solution. Prefer a
healthy mirror. Stage repaired bytes in free entries and commit a corrected
directory before reclaiming damaged entries. If no safe space exists,
keep recovery read-only and report it. No speculative in-place repair.
Two damaged shared records in one pool, loss of a PC bank or correlated
corruption can defeat both copies. Fail closed and preserve evidence.
Checksums detect accidental damage, not malicious changes. Physical
duplication against arbitrary common-mode loss is infeasible on this mapper.

**All writers must join the transaction.** Replace CheckSave, both
preview/check paths, CompareLoadedAndSavedPlayerID, normal, quick, forced,
new-game, overwrite and backup repair paths together. Include these cases.

- Link trade commits Pokémon data, the corresponding high fields, both
  flag sets, associated mail and staged time together. Preserve other
  saved player/map data. Test both endpoints and interruption around the
  trade acknowledgement. Local atomicity alone cannot make two separate
  cartridges atomic.
- Route Tower SaveOptions, challenge/quit/reward changes and durable
  Factory team/offer transitions through scoped commits at the original
  persistence boundaries. Keep tentative menu selections in working SRAM.
  Atomically publish the completed exchange, offer kind and challenge
  state before exposing success. Never save a half swap, reroll an offer
  on recovery or restore a claimed reward twice. Preserve actual timing
  of anti-reset writes. Include link battle totals and independently
  written Crystal/RTC state where they currently become durable.
- Save the fake clock from staged hRTC bytes in the same image, preserve
  reset/status semantics and reconcile the independent hardware RTC on
  load. Hardware clock writes cannot be rolled back. Test RTC off/on and
  day rollover. Preserve the Gauntlet validity marker and active bag as
  a pair. No bulk reset, graphics scratch or direct SRAM writer may
  mutate an image outside the protocol.


### Buildable checkpoints and acceptance gates

Each step must independently assemble and link with RGBDS 0.7.0. Keep
release readers and writers paired. Use disposable ROMs and SRAM for
future indexes and power cuts. Preserve all existing assertions including
the Gauntlet EXP xfail. Run make, test, test-regression and test-migration
at each step, test-tools and content validation for layouts/fixtures,
and the full suite, Tower arrivals and benchmark at each boundary.
Compare against M3c's 27 / 8 / 8 / 199 frames. Also measure cold boot,
full-box save/restore, worst-case parity recovery, forced save, menu and
exchange latency, skipped interrupts, bank restoration and peak stack.
Investigate regressions before committing.

1. **M3d-2 — Prove codecs in isolation.** Freeze byte fixtures and build
   an independent host oracle, constant/offset assertions and banked,
   dormant record helpers. No release SRAM writer change. Compare all
   253 current identities, mixed high/low slots, same-low-byte pairs,
   255/256/257/511/512 and 4095/4096, absent moves, zero, eggs and reserved
   values. Exercise each PP Up combination, all EVs, DVs, balls, forms,
   Pokérus, caught metadata, maximum text, special escapes and checksum
   padding. Require canonical encode/decode/encode equality, corrupted
   bit rejection, bank/stack and overlap canaries. Verify live PC healing
   separately from exact party/Factory PP and HP. Reject malformed
   AltSpecies and probe padding writers in capture, contest, hatch,
   trade and deposit paths. Stop if a legitimate third state is found.
2. **M3d-3 — Prove full images and recovery off the release path.**
   Build alternate test-only sections/targets for the proposed map,
   keeping legacy and new layouts mutually exclusive. Verify both maps
   and every boundary. Implement the serializer, selected-image loader,
   copy-on-write allocator, CRCs, parity and commit/repair in that target.
   Replay all byte cuts in a host model, then reset PyBoy at actual
   writes across each phase, PC edit, partial save, mirror and recovery.
   Cold boot with either bank independently invalid, both invalid, stale
   work bytes, bad schema, generation wrap/ties, torn markers, bad CRCs,
   valid-checksum wrong records, duplicate/dangling pointers, free-slot
   garbage, single and multiple erasures. Assert only a complete old or
   new generation is visible. Check all 320 slots, 174/174 physical
   boundaries, full-party capture, move/swap/release, repeat edits,
   exhaustion, refusal, forced save and interrupted new-game overwrite.
3. **M3d-4 — Atomic storage cutover with static IDs.** Switch layout,
   flags, palette clear lengths, every writer, preview, loader, PC,
   mailbox, Hall, Tower, Factory, Gauntlet, clock and link save adapter
   together only after the alternate target passes. No mixed-format
   intermediate ROM. Validate new game, two saves, complete primary
   and backup recovery and reload after working-state destruction.
   Exercise six members including hidden contest eggs, both parents,
   ready/unready egg, hatch, contest catch, roamers, flags 1/257/512,
   all 32 palettes, 6 + 10 messages, Hall wins 1/2/3 and cap, all six
   rentals/offers, reorder, invalid and double exchange, resume, reward,
   anti-reset, stash/unstash and trade. Check no party, PP, progress,
   inventory or unrelated partial-save drift. Keep dynamic IDs disabled.
4. **M3d-5 — Live species readiness and separate activation gate.**
   Prove every byte comparison, union owner, script, menu, transient,
   partial restore and link boundary first. The ten game structs alone
   need at most ten species and forty moves before scalar fields. This
   is not a whole-game live bound. Demonstrate peak distinct live roots
   plus pending allocations fit 100/230, including locked/recent slots,
   sim originals and both six-mon buffers. Force GC and exhaustion at
   each acquisition, reset tables between save and load, permute handles,
   test two peers with distinct maps and reject incompatible exchanges
   safely. Prove timing and interrupt discipline. Only after approval
   and all gates pass may species activation be considered. Keep moves
   static until M5 and use the identical save codec then. If a gate
   fails, retain the buildable static checkpoint and report the blocker.

### M3d-1 verification and limitations

Reused the approved build and tests. The local symbol SHA-256 matched
the M3c ledger. A read-only arithmetic check verified 13 linked spans,
the 6,222-byte image sum, per-bank capacities and the proposed offsets.
An in-memory field model checked 4,096 bit patterns in each of five
positions with either egg bit (40,960 cases, including raw patterns
which semantic validation must reject). A synthetic full directory split
174/146 recovered all 320 individually identified single erasures by XOR.
A two-image model started with identical generation $FFFFFFFF copies and
wrote generation 0. It found a complete expected old/new image at each
of 12,446 store prefixes (invalidate, 6,190 body bytes, 31 header bytes,
commit, repeated for the mirror). This tested marker ordering, body CRC32
and byte equality, not production code, boot selection or hardware faults.

The unproven gates are computed padding and buffer ownership, exact banked
code and stack fit, timing of repeated CRC scans and partial commits,
power-cut behavior on the actual writer, runtime root pressure and link
compatibility. In particular, confirm first/latest Hall behavior and all
facility durability points before repurposing SRAM. No engine build,
new emulator run, live activation or format change was made for this
documentation-only checkpoint. Stop for M3d-1 review.

## M3d-2 — Dormant packed PC codec

Implemented from approved design commit 6f91637ab. PackedPC_Encode and
PackedPC_Decode in engine/pc/packed_codec.asm are banked, allocation-free
record helpers. There are no production callers or SRAM writes. The current
save layout, runtime records, roster, mapper and cartridge size are retained.
No image serializer, CRC, parity, commit/recovery writer or M3d-3 target
is introduced. Those components belong to the next approved checkpoint.

### Staging contract and validation

HL points to 58 caller-owned bytes in one WRAM window, separate from the
active stack and other owners. The first 47 have the existing savemon
metadata offsets with raw name characters. Bytes 47–56 hold five explicit
little-endian words, species first and then four moves. Byte 57 is an egg
boolean. Input byte 29 is an explicit staging list tag, the species low byte
for a normal mon or $FE for an egg. It is checked against the word and egg
flag, never resolved as a handle. Thus ordinary global $00FE and an egg are
distinguished even when their tag bytes match. A future live adapter must
resolve the source list and struct under the same owned translation table,
checking full identities before constructing this staging tag.

Encoding validates the complete input before changing it. Species must be
1–512, moves 0–4095, egg 0/1 and the tag consistent. It rejects reserved
words, overflow and raw characters outside the reversible legacy alphabet.
It packs the five high nibbles, egg bit and PP Up metadata exactly as
specified in M3d-1. The caller supplies the already packed PP Up byte at
offset 23. Current PP is deliberately absent from the PC wire record.
All other metadata bytes and all 17 decoded character bytes round-trip.
Identity lows are regenerated from the explicit words, so they cannot
silently replace a word. Unallocated/empty directory entries have no record.
A zero underlying species is rejected, including an all-zero record.

Decoding verifies the weighted checksum and its seventeenth zero padding
bit without changing the source. It then rejects nonzero reserved bits in
byte 29 and an invalid species, before producing words, egg and raw text.
It clears the two live padding bytes and reconstructs the staging list tag.
The source must be a staging copy, never the committed SRAM record itself.
Decode followed by encode is canonical. No Bad Egg substitution occurs in
these helpers. ROM roster membership, non-null assets, valid game metadata,
directory references and live handle acquisition are additional validation
at the image/owner boundary, not inferred from structural codec success.
High-index tests exercise isolated word buffers without extending release
ROM tables. The legacy static save paths remain separate.

Both public entries preserve BC, DE, HL, stack, all bank selections and
interrupt state. A is 0 with carry clear on success. With carry set, A is
1 for a buffer crossing a WRAM window or outside WRAM, 2 for an index,
3 for egg state, 4 for text, 5 for checksum, 6 for reserved format bits
and 7 for inconsistent list tag. Failure leaves all 58 bytes unchanged.
The helpers do not use DI/EI, allocate, collect or touch translation state.
Interrupts may remain enabled when the caller exclusively owns the buffer.
They must not be called by an ISR sharing mainline staging.

### Actual allocation

The codec occupies 807 bytes at ROM bank $75:$5533–$5859. ROM0 remains
16,341 used / 43 free. ROMX is 1,572,273 used / 508,495 free.
Bank $75 is 6,405 used / 9,979 free. The linker places the existing small
dex, evolution and static bridge helpers after the new section and updates
their references. This is normal ROM relocation, with no live RAM changes.

No WRAM or SRAM reservation is assigned or enlarged. Tests temporarily
own the proposed bank-5 staging address $D4A7 in disposable emulator state.
Production palette clear/rebuild routines still own that padding, so no
production caller may use it until their lengths are narrowed at cutover.
All 16,656 existing RAM symbols match the approved M3c artifacts.

| Region/bank | Used / free |
|---|---:|
| SRAM 0, 1 | 7,648 / 544 and 8,151 / 41 |
| SRAM 2, 3 | 8,178 / 14 each |
| SRAM total | 32,155 / 613 |
| WRAM0 | 4,069 / 27 |
| WRAMX 1, 2 | 4,088 / 8 and 4,094 / 2 |
| WRAMX 3, 4 | 4,096 / 0 each |
| WRAMX 5 | 4,062 / 34 |
| WRAMX 6, 7 | 4,096 / 0 each |
| WRAMX total | 28,628 / 44 |
| HRAM | 127 / 0 |

The proposed two-image SRAM layout remains the M3d-1 design. Its 6,222-byte
images and 134 total free bytes are not the active allocation at M3d-2.
There is no new persistent dictionary or translation map.

### Verification and remaining gates

RGBDS 0.7.0 working and isolated archive builds succeeded. The latter
rebuilt assets and assembly in a separate temporary directory and produced
identical ROM, symbols and map. The original RAM symbols all match.
An initial audit expecting unchanged ROM symbol locations was corrected
after identifying normal section-size-based linker placement. Only RAM
address stability is asserted. The small-ROM-helper relocation is covered
by the full suites and unchanged frame benchmarks.

- make test passed both smoke tests and the compatibility probe.
- make test-regression passed 58 tests with the existing Gauntlet EXP
  expected failure. No original assertion or expected failure was changed.
- make test-migration passed all 273 collected cases, including the first
  63 new codec cases. Three additional capture/deposit, trade-constructor
  and contest/egg-step probes were then added and passed in a targeted
  four-case run including the existing padding/healing probe. Thus all
  210 prior migration cases and all 66 new cases have passed.
- make test-tools passed all four tool tests. Content validation reports
  the base-stat table valid. All three Tower arrivals pass, each checking
  143 frames, including the existing six-member facility coverage.
- make benchmark ran five repetitions with frames 27 / 8 / 8 / 199 in
  every repetition. No gameplay benchmark delta.

The independent host oracle and frozen m3d2_codec.json known answer
exercise the actual assembly through newfarcall. Coverage includes all
253 current species/move identities, boundary and shared-low-byte words,
every move-high-nibble and PP Up byte pattern, byte-value sweeps across
numeric metadata, all raw character values, canonical
round trips, all 376 single wire-bit corruptions, checksum-valid invalid
structure, reserved/zero/overflow words, divergent tags, invalid eggs
and WRAM-window boundaries. Both legacy ChecksumBufferMon assembly and
the frozen vector agree with the host checksum. Failures preserve the
entire staging area. Register, bank, IE, stack and buffer canaries pass
in all seven WRAM banks. The valid encode probe measured 22 bytes of
stack including newfarcall, and the general watermark guard bounds each
isolated call to 64 bytes. A private EI/ISR probe permits interrupts,
preserves the encoded result and leaves all 803 index-state bytes intact.

Legacy PC healing is compared with zero and poisoned padding. Stats, HP,
status and restored PP match while the old padding is retained. Capture
and deposit entry hooks observe zero padding and the expected list tag.
All four real NPC trades clear poisoned constructor padding. Contest
mask/restore retains a hidden egg and poisoned padding, and the egg-step
path updates the hatch counter without disturbing them. The full animated
hatching interface was not separately replayed in this checkpoint.
This codec remains outside every such production path.

The first build failed on five out-of-range JR branches. They now use
jmp, retaining JR elsewhere. The initial boundary fixture attempted a
banked PyBoy slice extending into echo RAM and failed before entering
assembly. Using the CPU-visible window fixed the fixture. Neither failure
required weakening an assertion or changing the accepted format.

| Artifact | SHA-256 |
|---|---|
| ROM | 8dc2045d8f8849b5de00a2aeb758b4720d52c3d6c6bf0d784298e8fe29529a8b |
| Symbols | cb0ab7a37965f1aca0bfb6fbeded933c86022f98007a01bafd4918e49c320d05 |
| Map | e3d48601869e0f3de290a76b4c46e9ecbf2fc5fb656c91370195ab032a3d6bc6 |

Remaining work follows M3d-3 through M3d-5 above. Implement images,
checks, reference validation, copy-on-write, parity and reset recovery
only in the subsequent isolated target. At cutover, validate installed
membership and all live/list/egg identities before staging, supply PP Ups
from live fields, preserve session ownership and narrow palette clears.
The generic codec accepts structurally representable word fixtures
independently of installed ROM membership. It does not certify that a
mon can be instantiated in the current release. Party and Factory
snapshots must use their own exact-PP/HP adapters, never the PC healing
decoder. No production caller, persistent format change, dynamic ID
activation or M3d-3 implementation is included. Stop for M3d-2 review.

## M3d-3 — Runtime species ownership and capacity

The requested checkpoint supersedes the earlier numbering. The isolated
image/recovery work listed under M3d-3 in the design is deferred and
still precedes any cutover. The starting point was approved f4195a5e7.
The release still uses static IDs and the existing save format. No boot,
gameplay or interrupt path calls the dormant tables. No items, moves,
roster entries, box slots or save writers changed.

### What fits

The raw M2b diagnostic inventory now covers 155 visits to 153 distinct
addresses. A private test fills 100 of those addresses with different
handles and demonstrates bounded failure. Scanning all aliases cannot
guarantee progress. The runtime collector takes one explicit owner.
Each list chains once into 31 common byte roots. RGBDS counts every
visit, including duplicate species, unused slots, eggs and stale scalar
aliases. The bound makes no assumption that a party list agrees with its
records, that rental teams coincide, or that stale values are zero.

| Owner in constants/index_tables.asm | Additional handle locations | Visits including common | Upper bound including 30 pins, 8 recent and 1 pending |
| --- | --- | ---: | ---: |
| Field | Wild candidate, field move, old/new evolution, enemy and player temporaries | 37 | 76 |
| PC | Party 6, box 20, held and quick icons, decoded record and alternate species | 61 | 100 |
| Dex | 15 rendered cells, grid species, cell scratch, previous-entry backup | 49 | 88 |
| Battle | OT list and structures, combat set, six Tower originals | 61 | 100 |
| Facility | OT list and structures, both six-member Tower buffers | 55 | 94 |
| Link | OT list and structures, outbound list and structures, both trade records and send/receive scalars | 59 | 98 |
| Hall | Six listed and six temporary Hall records | 43 | 82 |
| Contest | Three placings, temporary ranking and temporary enemy | 36 | 75 |
| Mail | Decoded temporary mail species | 32 | 71 |
| OddEgg | Generated egg record | 32 | 71 |
| Capture | OT list and structures, combat set, both decoded buffer species | 57 | 96 |
| Palette | Editor selection and temporary enemy | 33 | 72 |
| Tutorial | Combat set without the OT union | 43 | 82 |
| Preview | Both decoded buffer species and both temporary battlers | 35 | 74 |

Common roots are six player list bytes plus six structures even during
contest hiding, two parents, egg, three roamers, contest catch, hidden
second party species, Poképic, current species, current party species,
temporary mon, base dex number, named object, current icon, follower,
script variable, previous dex entry and animation species. The shared
named object byte also covers temporary species and temporary icon.
The script stack holds banked return addresses. The script variable
may outlive a command or contain a number. Mark it conservatively.
Menu commands, party positions, item/move selections, trainer slots,
seen bitsets, scene IDs, forms and pointers are not species. Preserve
the source animation species until picture teardown. The derived
SpeciesOrUnown value can be a letter. Stable order, grid, flag and
palette words need no handle. Legacy previous-entry and palette save
fields still require conversion at cutover.

The combat set comprises both active structures, wild and temporary
wild species, both temporary battlers, matchup and last-win opponents,
switch-against and Protect histories, and the two bank-5 simulation
originals. In matchup.asm, MSim_Begin saves the enemy at $D6A1 and
leaves eight words on the stack. In double_switch.asm, MSim_SavePlayerMon
saves the player at $D9C0. The extra field copy contains battle state,
not another party structure. A test runs both real saves, replaces both
active species, forces allocation and collection, then runs
MSim_PutBackPlayer and MSim_End on the original stack. All four distinct
handles and the pending fifth survive. Switched-from/to and turn-start
positions are slots.

### Borrowing and owner transitions

Use newfarcall with the M2b register contract. AcquireSpeciesHandle takes
the owner in A and an ordinary word in HL. CollectSpeciesForOwner takes
the same owner. Zero and out-of-range owners fail. The acquired guard
holds owner + 1 only inside the protected call. Guard 1 retains the raw
diagnostic path. The mark routine restores the source WRAM bank after
each byte. A full table permits one sweep and retry. Carry set with
A = HL = 0 stops the operation before publication. Never turn failure
into an empty slot, an egg or a fallback species. Stage updates, roll
back any pins on failure and leave the prior visible record intact.

Membership requires an ordinary word in 1–512, a matching dense base
data run and an entire record in ROMX $4000–$7FFF, bank 1–127.
The installed runs cover 1–253. Private extensions distinguish 1
and 257, accept 512 and reject even a mapped 513. Empty, egg ($FFFE),
terminator ($FFFF) and script-specific
sentinels must be handled by the field decoder before this API. The
raw table can deliberately represent uninstalled test words. It must
never bypass membership at a live input boundary.

CheckSpeciesBinding compares A with an expected stable HL word, including
after handle reuse. A handle alone cannot detect recycling. PinSpeciesHandle
checks the binding, reserves a free lock and returns A and the zero-based
position in HL. UnpinSpeciesHandle requires that pair. Nested borrowers
take separate pins. Release once, after publication or abandonment.
Discard the token after release. A full lock set, wrong slot or wrong
binding fails explicitly. The raw indexed lock setter can overwrite a
lock and is unsuitable for independent borrowers.

* Publish each successful result into a scanned byte or pin it before
  the next possible allocation, including cache hits. The ring is
  retention, never ownership. No batching of unrooted results.
* Before suspending an owner, finish any destructive union operation.
  Save needed data separately, retain stable words or pin displaced
  handles, including common scalars about to be overwritten. Pins keep
  identities alive but cannot restore overwritten structures. Reinstall
  the bytes before releasing pins. One complete owner has at most 30
  extra bytes. The test evacuates all 30 battle roots, fills all 61 PC
  bytes with other handles, retains eight recent IDs and obtains slot
  100. If other borrowers leave too few locks, defer the operation or
  use stable words. Never drop a root to make room.
* No allocations inside a party swap via wSwitchMonBuffer, encoded PC
  conversion, link serialization, AI scratch replacement, animation,
  or menu redraw. In move_details_menu.asm four species are pushed
  before substitution. entry_sim.asm saves an original across the
  gender check. Tower expansion saves wNamedObjectIndex around naming.
  These calls must stay nonallocating or acquire pins **before** the
  pushes. The collector does not scan register values or arbitrary
  stack bytes. Script results in A, trainer candidates in registers,
  pushed cursors and temporary copies obey the same rule.
* A suspended battle still needs its histories and Tower originals.
  Use Battle through combat, Facility for generation/copy/exchange,
  Capture for wild storage, and Preview only for a standalone preview.
  Do not infer ownership from a map, count, sprite or battle flag.
  No allocation while selectively rebuilding party/list pairs or
  while a foreign owner still needs unprotected data. PC traversal
  streams stable records. Factory snapshots, Gauntlet, mailbox, link
  payloads and persistent Hall data need stable identities at cutover.
  SRAM and encoded bytes are never scanned as live handles.

This establishes a tight **100** maximum for admitted calls. It does
not establish that arbitrary existing static readers can be switched
to allocating calls. A valid but wrong owner can discard the only copy
of a live handle. The inactive-owner tests demonstrate exactly that
boundary. Production activation remains blocked until each actual
caller proves its owner, suspended references, error path and timing.

### Memory ownership

WRAM0 $C608–$C798 is the complete 401-byte Tower temporary. It overlaps
battle data, Odd Egg, trade, Hall and dex scratch ($C670–$C6A3).
The PC icons at $C890–$C8AB share the overworld region with other
menu/link owners. WRAM1 $D002 is shared by decoded/encoded buffer,
swap, mail and contest work. Only the decoded alternate at $D032 is
a second PC handle. The enemy and OT regions also carry link or tutorial
data. Finish each copy before changing owners. The bank-5 dex grid,
palette and AI regions retain their existing addresses.

Bank 3 has a genuine pre-existing collision. The intro in
BattleTowerBattleRoom.asm runs after generation and before battle.
The fifth record starts at $D10B + 4 × 59 = $D1F7. BattleTowerText
wrote its selection at $D200, the middle byte of that record's EXP.
BattleFactory_CopyOpponentParty can subsequently copy the damaged
record. The new test observed $A5 becoming $08 at offset 256 before
the fix. Move only wBT_TrainerTextIndex to $D2E2 inside the unused
30-byte tail. Assert separation and run intro, loss and win with just
the text renderer stubbed. All 401 bytes must remain identical.

The complete $D100–$D290 originals, $D202 legacy alias, translation
state $D300–$D622, unused later trainer reservations, room map
$D800–$DA3F and dex words $DBFC–$DFFD remain separate from the changed
byte. Never use $D202 as a second independent trainer. No new bulk
clear or copy is introduced. M2a and M3c guards still apply. The table
block stays 803 bytes including both namespaces, 32-byte bitmap and
three control bytes. There is no new RAM allocation.

### Interrupt and stack measurements

The APIs reject any nonzero IE before switching WRAM, also reject
uninitialized or busy tables and never change IME, IE or IF. They
preserve BC, DE, SVBK and SP. Use newfarcall to preserve the caller
ROM bank. A VBlank vector with an ordinary installed input fails with
carry and unchanged table bytes. IME cannot be read. An ISR that first
clears IE would violate the contract and evade the source-mask check.
There are no callers outside engine/index. Keep VBlank, LCD, timer,
serial, audio, DMA and nested interrupt handlers allocation-free.

In home/init.asm, after ClearWRAM, stack setup and ROM bank setup but
before LCD enable, InitIndexTables would have exclusive mainline ownership.
Any reset requires invalidating every outstanding byte and token first.
For reconstruction or collection, use a quiescent loading boundary with
display and time-sensitive services stopped and no link transfer. Save
and clear IE in mainline, keep the mask across the entire banked call,
restore it after banks and result flags are safe, and leave pending IF
alone. Never unconditionally enable interrupts on return. A script read,
PC icon loop or dex redraw is not a safe place to assume a short hit.
Prepare identities in advance or keep stable words there. Dispatch
errors before storing the result, particularly at the existing dex byte
store which assumes a static reader.

The test redirects only the static call operand in two production routines
inside disposable PyBoy instances. A wrapper preserves HL and AF, changes
IE from $1F to zero and back, with IME off to isolate timing. Hooks sample
CPU T-cycles from just after zeroing IE through restoration. The GC column
runs from collector entry to the retry label, including the occupancy
check. Stack depth is relative to $C0FF, measured with a poison fill,
including the test call, real caller, far dispatch and wrapper. CGB
double speed was confirmed. The Battle row is a pressure test using
the script caller with the largest combat profile.

| Caller and owner | Hit mask | Forced mask | GC to retry | Stack hit / forced, bytes |
| --- | ---: | ---: | ---: | ---: |
| GetScriptSpecies, Field | 1,580 | 52,116 | 44,412 | 36 / 52 |
| Pokedex_SetSelectedIndex, Dex | 1,580 | 58,344 | 50,064 | 34 / 50 |
| GetScriptSpecies, Battle | 1,580 | 68,208 | 57,528 | 36 / 52 |

At 8,388,608 Hz the longest observed mask was 8.13 ms, including
6.86 ms to collect and reach retry. That exceeds a 9,120-cycle VBlank.
Even the measured hit spans more than one scanline. These figures
describe the sampled inputs. Do not budget a universal worst case from
them. Reserve at least the measured extra depth for those callers and
remeasure the entire real chain from its existing SP before wiring it.
The test bounds the injected probes at 64 bytes and one double-speed
frame. The separate M2b raw stack assertion remains intact.

### Verification and remaining gates

Working and isolated RGBDS 0.7.0 builds match for ROM, symbols and map.
The $75 dormant tables section grew from $0A7D to $0EE0 bytes
(+1,123). ROM0 used/free is 16,341/43 and ROMX 1,573,396/507,372.
All 16,656 existing RAM symbols remain, with only the dialogue byte
relocated. WRAM0, WRAMX, HRAM and SRAM used/free remain 4,069/27,
28,628/44, 127/0 and 32,155/613 respectively. ROM size is 2 MiB,
header $10/$06/$03. SHA-256 is
`c8f0aaa951c5ceac72ed7e8eb7697761f3eabb41ddd792428d6956eab2736689`.

Verified implementation 3ee601409. The clean build passed make test
(compatibility probe and two smoke cases), make test-regression (58
passes and the unchanged Gauntlet EXP expected failure), make
test-migration (276 existing and 49 new cases) and make test-tools
(four passes). The 49 cases also passed separately after tightening
inventory, ceiling, interrupt and script failure checks. In a private
full-table fixture Script_loadwildmon stopped after its two-byte operand
without consuming the level or changing the encounter. No prior test
or expected failure was edited. Content validation and all three Tower
arrivals passed, each over 143 frames.

The benchmark reporter requires git rev-parse HEAD, which failed in
the source archive with no .git directory. Running make benchmark in
the checkout with the byte-identical ROM completed all five repeats.
Movement, battle startup, AI and Protect stayed at 27/8/8/199 frames.
The timing probes above measure dormant code only. These unchanged
gameplay frames do not predict performance after activation.

M5 must independently bound the 230-slot move table. Four moves per
record, both facility copies, both simulation originals, move structs
and switch-in saves, transformed moves, disabled/last/counter/trapping
and used moves, Choice, Encore, Magic Bounce, TM/tutor/relearner and
menu buffers require typed review. Distinguish move positions, PP bits,
effects and animation numbers. Budget 18 locks, 16 recent and pending
allocations, validate installed move runs, force reuse and remeasure
latency and stack. Serialize stable move words and rebuild after reset.
The shared bitmap and guard forbid cross-domain nested collection.

## M3d-4a — Production caller and interrupt audit

Reviewed base 3ee601409 / fe960fc14. **Activation remains blocked.**
The release has zero live translation calls. The new dormant API can
defer a sweep, but an ordinary allocation can itself exceed VBlank.
The ownership proof below applies only to callers satisfying the M3d-3
contract. There is no proof for a wholesale replacement of static IDs.

### Caller inventory and publication rules

The source check in test_m3d4a.py covers engine and home outside the
index implementation. The three direct GetStaticSpeciesID paths are
GetFarSpeciesID, GetScriptSpecies and Pokedex_SetSelectedIndex. The
following inventory accounts for 25 direct far reads, 10 read_species
expansions, eight script reads and two dex selection calls. The source
check guards counts and named API use. Indirect dispatch, aliases,
hardcoded enums and future writers still require semantic review.

| Sites | Live ownership, failure handling and required changes |
| --- | --- |
| scripting.asm, 8 | Field for loadwildmon, givepoke and giveegg. All eight return on carry. The reader stops the script and clears the stack and variable. A full miss was injected before the level byte with no encounter publication. For a resumable operation preflight before advancing the script cursor. Keep checkpoke, checkpokelevel, name, cry and picture queries nonallocating. Zero can redirect to wScriptVar. Preserve C across the level read and root a picture before drawing. |
| wildmons.asm, 2 | Field. Validate the candidate in B, then publish wTempWildMonSpecies. The level has already been generated. Retain the same roll if deferring. FindNest now compares the decoded result, fixing a second read of just the low ROM byte. The remapped 257 fixture rejects a false match with handle 1. Use word comparisons for scans. |
| fish.asm, 2 and treemons.asm, 1 | Field. Zero selects the time table on the first rod read. D holds the result while E gets the level. The time subreader needs an explicit failure exit before use. Do not reinterpret temporary exhaustion as no bite or reroll a tree. |
| events.asm and bug_contest/judging.asm, 1 each | Contest. Wild selection and judging check carry. Keep the hidden party, placements and current candidate rooted. A skip or aborted roll cannot serve as a retry. |
| odd_egg.asm and npc_trade.asm, 1 each | OddEgg decodes before writing. Keep underlying species separate from the egg marker. The trade reader serves six calls including queries, flags, two records and naming. Use Link for trade scratch. Validate both words before the first flag or record write. Retain the first handle through the second acquisition. |
| read_trainer_party.asm, 1 | Battle. The reader unwinds the random-pool cursor on error. It publishes wCurPartySpecies ahead of TryAddMonToParty. Retain OT list and structures, party and source cursor. Preflight all six before level, nickname, shuffle or team mutation. A failed later read cannot leave a partial team. |
| battle_tower/load_trainer.asm, 2 | Facility for selection and expansion, Battle for combat. Preserve all six originals, all six WRAM0 copies while owned and OT records. Pick and expand the same stable word without an allocating gap. Compare uniqueness, forced Mewtwo and SRAM history by stable identity. Never collect while transferring a record or changing union owners. |
| evolve.asm, 3 far and 1 local | Field. Checks read the target, TryToEvolve publishes wEvolutionNewSpecies before animation and rereads without checking carry after animation. Reuse the rooted validated target at activation. Keep old/new and hidden originals through cancellation. Breeding, pre-evolution and learnset cursors must resolve stable words without allocating during scans. |
| pokegear.asm and radio.asm, 1 each | Presentation only. Overflow and missing branches exist. D or named-object scratch can be displaced. Query the word directly, keeping the enclosing owner. |
| pokedex_area_page.asm, 11, fishing page, 3, evolution page, 3 | Dex. Compare words without allocating across land, water, contest, casino, trade, event and time scans. Some reads ignore carry. The fishing pair retains D over another read, and evolution pages decrement a byte for pointer arithmetic. Resolve both before rendering and use word table readers. |
| pokedex.asm, 2 | Dex. Pokedex_SetSelectedIndex writes the word before conversion and stores A unconditionally. DexGrid_StaticIDFromWord also rejects high bytes. Keep the word authoritative and preflight the live cache before any visible change. The existing unavailable-entry behavior cannot act as a capacity fallback. |

PC, Hall, Mail, Preview, Palette, Tutorial, Capture and suspended menus
have no allocating bridge today. Use their exact M3d-3 owners when
decoding. Never scan encoded PC data, link wire bytes or saved copies.
Do not switch from Battle to a preview while an unpinned simulation
original, stack value or history is still needed. Save both the value
and its binding before overwriting a union. Never allocate inside AI,
sprite/animation callbacks, redraw, swap, ISR or link transfer. Pins
preserve identity only. Release on every error and successful handoff.

### Failure handling and capacity

TryAcquireSpeciesHandle accepts the same owner and ordinary HL word as
AcquireSpeciesHandle. It validates the installed base-data run and ROM
range first. Guard bit 7 suppresses implicit GC only for that operation.
An existing binding still succeeds at capacity. Carry with Z means
rejection, carry with NZ means no slot. Both return A = HL = 0.
The latter leaves all 803 bytes unchanged. Retain the word externally,
return to a quiescent boundary, revalidate the then-current owner,
collect explicitly and retry once. Abort if still unsuccessful. Never
spin, blindly advance a cursor, substitute zero or evict a live entry.
The original allocating API remains available only for controlled use.

The Factory failure branch popped the already-consumed party size and
could return through the wrong stack word. It now restores the actual
saved bank. Selection, expansion and forced replacement propagate errors.
Failed teams cannot reach copying, snapshot publication or battle entry.
The room cancels instead of counting a defeat. Private failures during
Tower and Factory entry reached cancellation with the original party,
all 12 point counters intact, no battle and no new team/offer writes.
This does not make separate valid snapshot writes atomic. A failure
after a successful first save still needs the planned recovery protocol.

All 14 profiles passed full-table hit, nonmutating deferral, explicit
sweep and retry. PC and Battle can require exactly 100 slots across
61 visits, 30 pins, eight recent and one pending. There is no margin for another unpublished
handle. The script and facility probes reject before publishing. Real
Tower entry reached battle with 12 bridge calls for six identities.
The sampled turn through the next menu had zero bridge calls, two AI
entries across the trace and three animation calls. Release collections
were zero. Replaying the Tower words against the actual dormant API
with each distinct result pinned required zero sweeps from empty and
one from full. Sequential 1–253 replacement with 20 PC or 15 dex cells
required two sweeps each, at requests 101/181 and 101/186 respectively.
These are isolated workload measurements. They are not a whole-game
collection rate or a proof for arbitrary suspended profiles.

### Timing and interrupt experiments

Double-speed PyBoy CPU T-cycles from dispatch through return, including
newfarcall. Stack bytes below $C0FF include dispatch. The fixtures use
installed words and the saturated Battle profile where applicable.

| Operation | Cycles | Stack bytes |
| --- | ---: | ---: |
| Check binding | 1,896 | 28 |
| Cached acquisition | 2,104 | 26 |
| Last-slot linear hit | 6,040 | 28 |
| First allocation | 5,992 | 26 |
| Allocation into final free slot | 11,212 | 28 |
| Full miss without collection | 6,188 | 28 |
| Standalone collection | 58,572 | 30 |
| Retry after collection | 6,860 | 28 |
| Inline forced collection and allocation | 68,748 | 42 |

The original caller mask probes reproduced 1,580 on hits and
52,144/58,372/68,236 on Field/Dex/Battle forced misses, 28 cycles
above the prior forced measurements for the added guard check.
The largest mask is still 8.13 ms. Collector entry to retry remains
57,528 cycles there. The difference from standalone timing is the
measurement boundary. The largest measured caller depth remains 52.
BC, DE, stack balance, guard, ROM and WRAM banks and IE were checked.
Simultaneous queued VBlank and STAT requests entered in priority order
after bank restoration. First service took 6,252 cycles on deferral
versus 68,812 inline. Repeated STAT edges can coalesce in IF.

Starting on LY 143 with the real VBlank0 handler gave the following
scanlines. These private probes isolate timing, with no live save changes.

| Path | VBlank entry | Tileset animation | Background update | Joypad | Sound |
| --- | ---: | ---: | ---: | ---: | ---: |
| Control | 144 | 144 | 146 | 147 | 147 |
| Deferred miss | 149 | 150 | skipped | 152 | 0 |
| Inline sweep | 64 | 65 | 66 | 67 | 68 |

Inline work pushed display operations into visible lines. Joypad and
sound entry moved from 3,632/4,292 to 71,488/72,148 cycles after the
probe start. This shows service jitter, not a measured audible glitch.
Even deferral lost a background update. The final free-slot allocation
alone exceeds the 9,120-cycle VBlank. Shortening only the sweep cannot
make unscheduled masking safe.

### Activation decision

1. Use a quiescent mainline loading boundary after ownership is fixed,
   with LCD, audio deadlines and link activity stopped. Keep IE zero
   over bank changes and restore the caller's mask without clearing IF
   or blindly enabling IME. No general in-frame window was established.
   Prepare page and team identities ahead of use. Incremental collection
   needs a write barrier or immutable roots and an atomic sweep. Simply
   unmasking between descriptors would permit premature reclamation.
2. Prove complete production transitions, including suspended owners,
   bounded pins, rollback, full-chain SP and retry deadlines, under
   forced pressure. Exercise both sides of each transition with
   permuted handles. Recheck real LCD modes, sound and input deadlines
   and battle frames with the eventual scheduler. Current measurements
   are sampled maxima, not CPU worst-case bounds.
3. Replace remaining byte arithmetic and enum comparisons before live
   use. Examples include GetBaseData, GetCryIndex, names, forms, icons,
   follower graphics, palette, abilities, held items and breeding.
   Membership currently covers installed 1–253 within the 512 limit.
   Check all required assets as well as the base run. Decode zero,
   $FFFE egg and $FFFF terminator only in the correct field context.
4. Prove stable primary/backup, party, Day Care, eggs, roamers, Hall,
   mail, PC, palette, Tower history, Factory and Gauntlet identities,
   interrupted writes and two-peer link translation before cutover.
   Never persist handles or restore them across a table reset. The
   approved packed codec, 16 boxes and 320 slots are unchanged. The
   isolated save-image proof is still pending. No M3d-4b work began.

### Verification

Working and isolated builds matched for ROM, symbols and map. ROM0
used/free remains 16,341/43. ROMX is 1,573,578/507,190 (+182 bytes,
97 for the dormant API and guard). All 16,656 RAM symbols match M3d-3.
The ROM SHA-256 is
`d4c2488c3f5cc854536044a3bd81614ad08d7cd417af1665b54a2b578a9bf900`.

The final engine passed 352 migration cases in the full run. Five
additional real-handler and cancellation probes passed separately.
The final focused rerun passed all 32 new cases and six M3d-3 mask
probes. Initial probe failures came from a zero-length PyBoy write
and using banked reads on HRAM. Empty fixtures now call initialization
directly and HRAM uses the unbanked address. Existing assertions stand.
Two smoke, 58 regression and four tool tests passed with the unchanged
Gauntlet EXP expected failure. Content validation and three 143-frame
Tower arrivals passed. All five benchmark repeats matched 27/8/8/199.

## M3d-4a-R — Interruptible species translation

Reviewed base a005727e5 and 2731fab1b. This revises the M3d-4a timing
decision for one audited mode. The release has no dynamic callers.

### Reference and interrupt ownership

At 1086a11b5, aaron's home/16bit.asm saves the ROM bank on the stack
and uses Bankswitch. Its table code selects and restores SVBK without
masking IE. engine/16/macros.asm checks both bytes on a cache hit, scans
for a binding or free slot and collects on exhaustion. Its retry can
repeat indefinitely. The reference VBlank saves registers and restores
the interrupted ROM bank. This explains why translation itself need
not mask IRQs. It does not establish safety for Frontier's extra handlers.
Keep Frontier's checked locks, separate bitmap initialization, scoped
roots, membership checks and single bounded collection/retry.

The six Mainline entries in engine/index/runtime_species.asm require
mainline ownership, enabled VBlank, mode 0, no VBlank hook, RETI LCD
dispatch, idle DMA and tile requests, no link or serial transfer and
disconnected serial status. Check these conditions **before** dispatch
at a loading boundary. A banked callee cannot rescue a pending transfer
that already read through the wrong bank during newfarcall. The second
check in index_api fails closed before selecting WRAM. IME cannot be
read. A successful gate does not authorize ISR calls or prove EI.
Reset, raw, move and legacy masked entries retain the IE-zero contract.

* The $40 handler saves AF/BC/DE/HL. VBlank0 backs up hROMBank and
  restores it after sound. Bankswitch writes the mirror first. If the
  interrupt falls between writes, its return selects the intended bank
  and the interrupted store repeats it. The audited paths do not borrow
  hTempBank or hFarCallSavedA/HL from newfarcall.
* Palette, tileset animation, music fade and GameTimer save and restore
  their WRAM selections. BG transfer uses fixed WRAM and temporarily
  redirects SP, restoring it before return. Turbo B was reading $D238
  through the interrupted bank. UpdateJoypad now selects bank 1 for
  wBattleMode then restores SVBK. Shared release/disabled counter resets
  and bit tests keep the fixed home section the same size.
* $48 must dispatch RETI. LCDGeneric indexes wLYOverrides assuming
  bank 5. Grid and PC palette handlers, hooks and other VBlank modes
  have different timing or interrupt contracts. Preload before installing
  them. Timer and joypad vectors return. The serial ISR uses transfer
  registers and HRAM. Live serial sessions remain excluded.
* No audited interrupt allocates, walks the table, publishes species or
  changes the owner. Root bytes must stay stable until return. The guard
  rejects nesting. No translation instruction changes IME, IE or IF.
  There is no shared table mutation requiring a critical section in
  this mode. A synchronous sweep avoids a scheduler, incremental mark
  barriers and retention of mutable roots across mainline calls.

### Ownership and failure

MainlineSpeciesIndex takes A and returns the installed ordinary word in
HL. MainlineAcquireSpecies takes A = owner and HL = word. Immediately
publish its result into a scanned cell before another allocation, or use
MainlineBorrowSpecies instead. Borrow first proves a lock is available,
then acquires and pins under the same guard, returning A = handle and
HL = lock position. MainlinePinSpecies checks a preexisting handle
against its expected word. MainlineUnpinSpecies checks both token fields.
MainlineCollectSpecies takes the current owner. Failure returns carry
with A and HL zero. An invalid borrow initially restored its input HL
on failure. The new rollback test caught this and the failure path now
clears both outputs.

All 14 profiles rejected a borrow with 30 occupied locks without changing
any table byte. With 24 occupied, six staged borrows survived intervening
sweeps. An invalid sixth word unwound the five independent pins in reverse
order. This rolls back ownership and leaves the destination untouched.
The table can retain unused bindings until collection. Capacity remains
61 visits + 30 locks + 8 recent + 1 pending = 100. Staging consumes the
existing lock budget. No extra capacity may be inferred from duplicates.

Private transitions suspended Field into each other profile, Facility
into Battle and Battle into Preview. Tests saved the profile-private
bytes outside the emulator, pinned them before overlay, forced allocation
and collection under the destination, restored the bytes before release
and collected again. This proves binding survival. It supplies no
production backing store for overwritten values. In particular Battle
can have 30 private bytes. Suspending all 30 leaves zero independent
pins for another borrower. Finish the simulation or restore its owner
first, publish directly to a proven destination or reject before mutation.
Never evict an original, depend on the recent ring or scan two union arms.

### Real callers and remaining production work

The M3d-4a caller inventory still applies. test_m3d4ar.py exercises the
following isolated boundaries without redirecting release calls.

* Script_loadwildmon → GetScriptSpecies → checked Field acquisition
  publishes a remapped handle for word 200 and level 42. The only
  intervening work before wTempWildMonSpecies is the return sequence.
  An interrupt landed inside collection at two different offsets.
* Tower entry naturally reached the bridge with IE $0F, SVBK 3 and
  every gate satisfied. Selection and expansion read 17, 48, 82, 228,
  74 and 88 twice each. A private trampoline borrowed under Facility,
  resolved and checked both bytes and released each pin before returning
  the stable result to the unchanged static consumers. From 100 occupied
  slots it swept once at read seven. The same team reached battle.
  Rejecting word 513 on read eleven reached cancellation with the
  original party and six history bytes intact, zero outstanding pins and
  a clear guard. No attempt was made to persist a temporary handle.
  Between observed bridge entries the stack watermark grew from 104 to
  118 bytes out of 255, including VBlank during translation. Its tiles,
  BG, input and audio calls began on lines 144, 145, 146 and 147.
* This establishes a safe timing window for the sampled Tower loader.
  Passing the remapped handle straight to GetBaseData would still index
  the wrong record. Tower uniqueness, forced Mewtwo and SRAM comparisons
  still consume static bytes. Factory team and offer writes are separate.
  Before activation, keep stable words through selection, validate all
  six records before publication and prove rollback across both writes.
* The other profiles are pressure fixtures. Their production callers
  cannot be certified by picking a profile alone. PC/Dex must finish
  staging before LCD installation and commit selection only on success.
  Pokedex_SetSelectedIndex currently writes the word before conversion.
  Trainer scaling and trade need complete team/pair preflight before
  mutating parties or flags. Preserve the original roll for fishing and
  contest retries and the old/new target across evolution. Keep queries
  on words. Do not allocate in AI snapshots, redraw, live link or an ISR.
  The M3d-4a storage, asset membership and byte-consumer gates remain.

### Timing and verification

PyBoy double-speed T-cycles for complete newfarcall dispatch, including
restoration. The first column starts on LY 20. The second includes a
real VBlank with active music, animation, a 180-tile BG copy and B held.

| Operation | Uninterrupted cycles | Interrupted cycles | Peak sampled stack bytes |
| --- | ---: | ---: | ---: |
| Handle to installed word | 2,156 | 15,408 | 34 |
| Cached acquisition | 2,520 | 15,724 | 34 |
| Last free slot | 12,108 | 25,360 | 50 |
| Battle collection alone | 62,120 | 75,372 | 52 |
| Full Battle miss with collection and retry | 72,872 | 86,112 | 44 |
| Script_loadwildmon with Field collection | — | 71,116 | 78 |

The 8.13 ms masked interval from M3d-3 is eliminated for these entries.
The longest sampled operation still occupies 10.27 ms including service.
Use loading boundaries for expensive work. Every synchronized interrupt
entered $40 on LY 144. The measured upper bounds were 64–80 cycles
(at most 9.54 microseconds), allowing 72 cycles for LY polling phase
against 912 cycles per scanline. The VBlank label followed the vector
by 16 cycles. Animation ran on 145, BG on 146, input on 150 and sound
on 151. GameTimer followed on visible line 4. Both ends of the VRAM
copy, half toggle, animation advance and Turbo B suppression were checked.
No missed display update was observed. These are sampled handler
deadlines, not proof of audio fidelity or arbitrary LCD workloads.

Working and isolated builds matched byte for byte for ROM, map and
symbols. Bank $75 grew 456 bytes. ROMX used/free is 1,574,034/506,734
and ROM0 remains 16,341/43. The same 16,656 RAM symbols, 803-byte
reservation, 2 MiB MBC3 ROM and active save format remain. SHA-256
`5d46383dbcdc480767f7a51537c4982ef0e4c4329943306cccab60a3a9fdadcd`.

The corrected build passed 397 migration cases in the full run and
all 46 focused cases after adding six more probes (403 distinct).
Two smoke, 58 regression and four tool cases passed. The expected
Gauntlet EXP failure remains. The isolated benchmark runner required
Git metadata, so the identical checkout build supplied the five repeats
at 27/8/8/199. Content validation and three 143-frame Tower arrivals
passed. Stop for review. Production activation remains blocked.
## M3d-4b.1 — Partial production checkpoint and backing-storage blocker

Started clean at reviewed 024dbab3b on codex/16bit-migration. Consulted
the existing reference at pinned 1086a11b566aa9d29adbf6be4c8853f6065652e8,
without using its moved checkout tip or changing the reference. This is
an incomplete checkpoint for architectural review, not M3d-4b.1 acceptance.

### Production changes

* ReadTrainerParty preflights every complete stable species word before
  clearing the OT party or changing live levels/type/nicknames. Fixed
  teams are bounded to six; random parties validate the requested size,
  pool and every candidate before consuming randomness. Existing structured
  skips preserve delimiters inside names, DVs, EVs, items and moves.
  Empty, egg, terminator and unavailable species cannot become party mons.
  Preflight preserves BC/DE/HL and restores the source bank on all exits.
  Direct ReadTrainerPartyPieces entry also preflights. These are static,
  nonallocating checks, not six-member dynamic acquisition or an assertion
  that all upstream battle-entry callers now handle failure.
* TryToEvolve validates before publishing its level/attempt flag, then
  commits wEvolutionNewSpecies after animation. It no longer rereads or
  reacquires the ROM target after the animation has selected an identity.
  The ordinary old/new species representation remains static. A complete
  evolution routine test invalidates the source after animation and still
  commits the validated target; its EI entry trampoline is an isolated
  routine test, not a naturally triggered gameplay evolution.
* BattleFactory_Start retains its first complete generated team in the
  existing OT-party buffer before generating offers. Initial room entry
  has no opponent owner. Both generations must finish before either SRAM
  snapshot is written. The 428-byte production backing span is bank 1
  $D28B-$D436, separate from the party at $DCD4-$DE7F, WRAM0 temporary
  $C608-$C798 and six bank-3 originals. Assembly asserts cover each record
  array offset and the entire extent. No allocation occurs during copying.
  Facility already traces its list and six structures; staging needs no
  independent pin, new owner profile or additional RAM. This handoff is
  specific to initial entry, not permission to overwrite a suspended OT
  party at exchange, during battle or under another union owner.

### Verified rollback, timing and memory

The new 60 focused cases cover all 32 optional trainer-field combinations,
late rejection without any original-party/type/level/species mutation,
whole-pool validation without random draws, invalid evolution preflight,
the retained animation target, Factory staging and the persistence gate.
No previous test expectation or Gauntlet EXP expected failure was changed.

During test development, the new fixtures initially selected WRAM bank 5
for bank-1 trainer scratch, named a nonexistent OT end symbol and used
the wrong synthetic pool-byte offset. Those fixture errors were corrected.
A full run collected an earlier Factory observer registering SaveOffers
twice: 457 passed and five observer-registration failures. The duplicate
hook was removed and all 60 final focused cases passed together. These
were harness errors, not accepted gameplay failures or new expected fails.
The final make test-migration rerun passed all 463 cases together in
564.13 seconds. make test passed two smoke cases and the compatibility
probe; make test-regression passed 58 with the unchanged Gauntlet EXP
expected failure; make test-tools passed four. Content validation passed.
All three Tower arrivals checked 143 frames each. make benchmark passed
five repeats at 27 / 8 / 8 / 199 frames, with no frame regression. Dynamic
production-chain performance remains unmeasured and is an activation gate.

Factory tests enter through the actual saved-game/warp/room script without
patching calls. Failures injected at decoded members 1, 6, 7 and 12 preserve
both entire snapshots, marker, offer kind, original player party and points;
no menu, battle or partial snapshot publication occurs. Success writes
both complete teams and restores the first from production OT backing,
with canaries around that span. Host copies are assertion expectations
only; they are never written back to restore emulator state.

The successful static initial-entry chain measured 3,201,732 double-speed
CPU cycles to the menu observation, including fades and both generations.
Its sampled stack watermark was 86 bytes from $C0FF, including interrupts;
22 observed VBlank entries were all on LY 144. This is not a dynamic
caller-chain measurement or a new bound on arbitrary interrupt work.
The interruptible API and its exact eligibility gate are unchanged.

Working and isolated clean RGBDS 0.7.0 builds match for ROM, symbols and
map. A rebuilt reviewed HEAD comparison preserves all 16,656 RAM symbol
bank/address pairs. ROM0 remains 16,341/43 used/free. ROMX is now
1,574,203/506,565, up 169 bytes. WRAM/SRAM/HRAM, the 803-byte reservation,
100-slot/30-pin bound, all 16 boxes and 320 visible slots are unchanged.
ROM SHA-256: 0981acf7a441604a21a88909515520e28c4d94ce532586733324edecd26401cd.

### Specific blocker and resumption boundary

The initial-entry backing problem above is resolved. Long-lived Factory
rentals/offers and the saved original player still depend on legacy SRAM
snapshots. BattleFactory_SaveParty copies 428 bytes verbatim from live
party fields; LoadParty copies them back without a stable word or matching
map. The new characterization test runs actual SaveTeam and LoadTeam:
raw global 257 acquires handle 1, SaveTeam writes that byte, live roots and
recent retention are cleared, Field collection reclaims it, global 258
reuses handle 1, and LoadTeam restores species 258 instead of 257. Raw
high-word bindings bypass membership deliberately; this is a storage
diagnostic, with no installed high-index assets or dynamic gameplay claim.

Pins protect bindings only while retained and cannot provide reset-safe
snapshot identities. The existing Battle profile can consume all 30 pins
before an independent borrower; SRAM records are not collector roots.
Scanning them as arbitrary handles or relying on recent retention would
violate the approved contract. Retaining an additional full team in an
inactive union would need a proved owner and restoration lifetime, not
just another pointer to the same overwritten bytes. Initial OT staging
cannot also stand for all long-lived templates and the saved player.

No safe stable-word backing/serialization and rollback design across these
owners was established within this checkpoint. Reinterpreting legacy
snapshot fields as word halves would change writer/reader formats; the
persistent writer cutover and cross-image transaction belong to deferred
M3d-4b.2. No claim is made that a solution is impossible. Review must decide
how M3d-4b.1 can retain stable identities through those production owners
without that cutover, additional linked WRAM or breaking the 100-slot
bound. Do not blindly replace the facility static bridge with allocation.

Global activation, new save formats and M5 remain disabled/unstarted.
Remaining stable-identity consumer conversions, scripts/encounters/trades,
team acquisition/publication, suspended Battle/Preview/PC/Dex lifetimes,
atomic menu selection and integrated nonidentity/high-index dynamic builds
are not complete. The unchanged legacy release never creates dynamic
handles, so these writers remain compatible only under that static gate.
Do not certify them as safe dynamic persistence. Resume from this blocker
with a stronger architectural review; do not repeat the completed audits
or redesign the approved table/interrupt infrastructure speculatively.

Verified runtime/tests/checkpoint record: 7dd07e547. Reviewed starting
commit: 024dbab3b. The following documentation-only update records that
verified commit for resumption; M3d-4b.1 remains incomplete and stopped
for review at the specific stable snapshot backing-storage boundary.
## M3d-4b.2a — Isolated storage implementation (in progress)

The user approved 7dd07e547/ca3536c2e and revised the sequence: isolated
storage/recovery proof, atomic static-ID production cutover, complete
M3d-4b.1, then dynamic activation. The M3d-1 architecture remains unchanged.

The storage-test target links its own SRAM object and standalone driver,
never legacy ram.o or legacy save code. Both versioned image layouts and
all working regions match the approved boundaries: 32,634 SRAM bytes used,
134 free, 174 records per pool and 320 visible slots. It links the existing
WRAM/HRAM declarations at their release addresses, with no added linked
WRAM. Tests compare every live RAM symbol against the release symbols.
The isolated test cartridge is not a playable replacement for the release.

Existing PackedPC_Encode/Decode are included unchanged. New banked CRC32
and CRC16 routines pass independent ISO-HDLC/CCITT-FALSE vectors. Envelope
checking verifies magic, version, size, schema, header CRC, guard, commit
state and complete body CRC without any SRAM stores. A separate invalid-
marker check supports later precommit verification. These functions do
not validate directory graphs, records, parity or owner semantics and
cannot certify a load or authorize reclamation/commit. SRAM is already
open/selected and WRAM bank 5 is exclusively owned by the test caller;
the routines do not switch banks or mask interrupts.

31 isolated assembly tests pass, including corruption at both image banks,
header/body boundaries and distinction between precommit and committed
envelopes. Zero-length PyBoy writes, the isolated OAM label reservation
and map parsing were corrected during fixture development. Release build
remains on the approved format; no production include references new code.
This is an intermediate implementation commit, not recovery acceptance.

First isolated implementation commit: e9d614e09. A second increment adds
unsigned 32-bit modular generation comparison, with exact-half-range
rejection, and a mirror primitive with an explicit already-validated-source
precondition. No complete semantic validator or caller satisfies that
precondition yet. The mirror invalidates/read-verifies the target marker,
copies frozen bytes excluding commit, checks the uncommitted envelope,
then writes/read-verifies commit last and restores source SRAM selection.
It does not sample live state or claim to implement new-generation saves.

CRC32 now uses four compile-time generated byte planes (1,024 ROM bytes),
avoiding bit-at-a-time bulk verification latency. This table exists only
in the isolated cartridge. All 55 targeted tests pass together. Tests
capture actual cartridge bytes synchronously before selected assembly SRAM
stores and instantiate a fresh emulator from that media, discarding all
registers/work RAM. Nine cuts cover invalidation, header, payload and final
commit. A surviving target envelope is byte-exact old or source; source
remains unchanged. This is mirror-envelope testing, not full-image recovery.
Hook exceptions cannot stop PyBoy safely; store-boundary media snapshots
replace that attempted fixture. End-exclusive SRAM reads at $C000 were
also corrected. These fixture issues do not weaken any recovery guarantee.

Second verified increment: 742dd08c3. The next increment adds the approved
Factory member layout (48-byte struct, snapshot list byte containing the
species high nibble, move nibbles at 18/19). Caller-owned stable words are
authoritative; current HP/PP/status/stats and byte items are preserved,
without PC healing. Decoding returns words and clears live padding. This
is not yet the six-member snapshot/control validator or live-owner adapter.
Tests cover 1/253/254/255/256/257/511/512, four move words up to 4095,
metadata preservation, table-independent decoding and atomic rejection.

StorageCheckReferences bounds a 528-byte directory before traversal,
rejects pointers outside 1..174, duplicate physical references, bank bits
on empty entries and unused selector bits. It builds the independent
44-byte bitmap in the approved bank-5 scratch. A 174/146 full-PC fixture
retains all 320 distinct entries. No source SRAM bytes change. This is
reference structure only, not record validation, names/themes, installed
identity membership, pool CRC/parity or COW allocation. No routine yet
combines these helpers into an acceptable committed-image validator.

All 75 isolated tests pass together. The release ROM retains SHA-256
0981acf7a441604a21a88909515520e28c4d94ce532586733324edecd26401cd;
new code is linked only by the isolated target. SRAM remains 32,634/134
used/free, with identical linked WRAM/HRAM. This is still implementation
in progress. Full owner serialization, COW, parity reconstruction,
transaction commit/selection/recovery and the full acceptance matrix
remain required; no architectural impossibility or completed recovery
proof is claimed, and the completion-wide checks have not been rerun.

Factory member/reference increment: 3df5652d5, with all 75 isolated tests
passing together after its final source changes. No genuine architectural
blocker has been established. The remaining work is unfinished
implementation and verification, not an approved change to the sequence
or a reason to certify M3d-4b.2a complete. Resume the recorded next task;
do not start M3d-4b.2b or activation from these partial primitives.

### Continued physical-record implementation after accepted 611d769c9

123 isolated tests now pass together. Incremental CRC32, per-image pool
scanning and PC integrity combine the envelope, bounded reference graph,
every referenced packed-codec check, ascending entry/record CRCs and XOR
parity. Free garbage is excluded. These are PC integrity checks, not full
owner/roster/name/theme admission. Record addressing uses bounded 47*n
arithmetic instead of repeated additions in each erasure trial.

Read-only recovery reconstructs a candidate using stored parity and other
referenced records, validates its codec and full pool CRC/parity, and
searches each referenced erasure at most once. It accepts only a unique
solution, then checks every virtual member using the production staging
and parity buffers. Reconstructing the proven winner for output does not
repeat a candidate trial. Checksum-detectable damage, valid-checksum wrong
records, wrong candidates and two erasures are tested in both pools. No
SRAM byte is repaired in place; durable repair publication remains pending.

Allocation unions admitted A/B references with the working directory in
the existing bank-2 44-byte maps. Reservation never overwrites roots and
distinguishes save-required slack from unavailable capacity. At 320 live
references it admits 18 reservations and leaves MIN_MONDB_SLACK=10. A
checked COW edit validates the staged packed record, reserves a fresh
entry, writes/read-verifies all 47 bytes, then publishes its working
pointer under exclusive SRAM ownership. Readback failure releases only
the fresh reservation and preserves the old directory/record. Tests cover
virtual slots 0/19/20/255/256/319 and every admission-mask combination.
Rebuild allocation only with no unpublished reservations; doing so can
reclaim exclusively working records after a completed pointer handoff.

Full 174-reference unknown-erasure searches at entries 1 and 174 measured
1,659 single-speed frames (116,501,620/116,501,612 CPU cycles) without
interrupts. With the isolated bank-independent VBlank counter they measured
1,664/1,665 frames (116,785,632/116,855,860 cycles), 1,662 interrupts, no
service outside LY144 and sampled stack watermarks of 30/28 bytes. This is
a bounded but slow corrupt-media path, not normal gameplay or production
VBlank/audio timing. The first interrupt fixture left the CGB boot ROM
mapped: the CPU entered boot code, and host hooks could reenter without
cycle progress. Direct probes now unmap FF50 before enabling interrupts.
Interrupt observation uses existing WRAM0/HRAM counters, separate from
hook-based trial tracing; no emulator timing bypass is used.

The approved SRAM allocation and all linked RAM addresses remain intact.
Release SHA-256 remains 0981acf7a441604a21a88909515520e28c4d94ce532586733324edecd26401cd.
Owner serialization, installed-identity/metadata admission, end-to-end
selection/commit/load/repair and completion-wide acceptance remain work
in progress. No architectural blocker or phase completion is claimed.

### Installed identities and complete Factory snapshot increment

The isolated target now uses the exact production base-data membership
predicate and installed table. Shared emitted bodies were moved into includes;
the normal ROM remains byte-identical. Disposable extended ROM descriptors
exercise 254/255/256/257/511/512 without extending the release roster.
PC admission, erasure candidates and COW edits reject uninstalled species
and moves. Move words remain static 0..253; the packed codec remains 12-bit.

Factory capture freezes each of six species once under a static or mapped
adapter, then writes the approved 428-byte snapshot into an invalid image.
It preflights count, list/struct agreement, names, unique full-word species
and static moves before its first data store. Both party/OT source buffers
and both team/offer image destinations are covered. Exact current PP, HP,
status, stats, item bytes and all 132 name bytes survive; no PC healing runs.
After resetting/recycling every handle binding, readers still return the
original global words. Static publication preflights all six words before
touching the destination and rejects an unavailable high word unchanged.
Factory ownership validation covers canonical inactive snapshots and all
menu controls, including legal tentative unequal replacement counts.

All 191 isolated tests pass. SRAM stays 32,634/134 and linked WRAM/HRAM
addresses match release. Release SHA-256 remains
0981acf7a441604a21a88909515520e28c4d94ce532586733324edecd26401cd.
This is another buildable increment within M3d-4b.2a; the remaining owners
and complete transaction/recovery coordinator are still required.

The game adapter now streams the unchanged 2,934-byte game span and uses
exactly the approved 55 high slots and two 64-byte flag sets. Capture
resolves owned species once, leaves live owners untouched, clears inactive
identity fields and converts party list bytes to contextual tags. An explicit
frozen contest length preserves hidden members (including a second-slot
egg and a hidden one-member party), rather than trusting a stale return
scalar. Day Care parent ownership follows bit 0 independently; generated
egg ownership follows compatibility OR ready, including a ready egg after
parent withdrawal. Roamers, contest catch and Pokepic identities retain
their separate optional domains. Names and each set dex bit are checked.
Static load validates every owner and unrepresentable word/flag before any
live copy and restores ordinary byte lists without consulting a handle map.

The combined run passed 213 isolated tests and all 66 M3d-2 codec tests.
The normal intermediate run passed smoke (2), regression (58 + existing
Gauntlet xfail), and 462 migration tests; its sole failure was the old
source guard forbidding even isolated codec calls. That guard now permits
the mutually exclusive storage adapters and asserts their absence from
the normal link; its updated test passes in the 66-test codec run. Complete
suite repetition is due after the remaining implementation. Memory and
normal ROM hash remain unchanged. No phase completion is claimed.

### Complete owners and transaction/repair increment

b195be3da contains the frozen game/Factory increment. The next buildable
increment implements palette keys/payloads, all sixteen mail records,
eight Tower control bytes plus six words, and both 110-byte Hall teams.
Inactive owners are canonical; live static adapters reject unavailable words
before publication. The loader preflights all durable owners before touching
options or the player. Frozen opaque spans cover options normalization,
PRNG, bag cursors/Options5 checks, the full Gauntlet stash, link, Crystal and
staged RTC bytes. Working SRAM is restored separately and is never evidence
for image validity. Explicit groups preserve unrelated serialized player/map,
PC, mail, facility and inventory state. The Pokemon/mail group retains the
independent Pokepic low/high pair along with unchanged player/map bytes.

The coordinator derives image bases from checked bank IDs. It fully validates
both candidates, applies modular generation ordering, rejects unequal ties
and half-range ambiguity, and preserves recognized committed future formats
or schemas even when the other image is compatible. Neither-invalid status
distinguishes blank, recognized interrupted and corrupt/unrecognized media.
Initialization/overwrite requires an explicit authorized entry; normal begin
never silently clears an unknown cartridge. Commit generates both referenced
pool CRCs/parities, header/body CRCs and guard, rereads the invalid image,
commits last, then mirrors exact verified bytes without resampling owners.
Allocation is disabled during transactions and after degraded redundancy.

Repair prefers a healthy image. Otherwise both candidates are independently
proved read-only, trying each erasure candidate once per pool. The chosen
recipes are rematerialized without repeating a search, written/read-verified
into fresh COW entries, and published by a corrected directory/new generation.
No damaged source record is overwritten. At 320 visible mons, one erasure
in each pool succeeds; two in one pool preserve every cartridge byte. Full
durable repair measured 7,045 single-speed frames for one erasure and 10,193
for one in each pool in these fixtures. This slow corrupt-media path remains
bounded; final interrupt/stack measurements follow. Full capacity permits
18 dirty edits before clean save-required refusal, then a verified save
restores capacity. Thirty-two repeat edits with completed-handoff map rebuilds
preserve committed records. Working move/swap/release never edits image roots.

The 268-test integrated run and seven subsequent capacity/recycling tests
pass (275 total). Store traces replay actual SRAM writes against all 32 KiB,
checking that replay exactly equals the real final cartridge. Every prefix
admits only a complete expected old/new serialized image: normal save 12,869
stores and first save 18,726 stores before the later scoped tests. Fresh
emulators reset at 28/40 cuts respectively, plus repair cuts including COW
record and working-pointer publication. Interrupted repair repeats from a
complete virtual source or the committed corrected generation. The Factory
proof now runs the real release collector/rebinding sequence: legacy handle
1 changes 257 to 258, while the new canonical snapshot still returns 257 and
all other original full words under the resulting recycled table.

SRAM remains 32,634 used / 134 free. No linked WRAM/HRAM/address changes or
normal ROM changes are introduced. Final fault, timing/canary and complete
verification checks remain due; M3d-4b.2a is not yet marked complete.

### M3d-4b.2a completion and recovery acceptance

58c38d850 contains the complete transaction/repair increment. Final changes
finish scoped inventory/reward and clock-mode consistency, bounded Hall
induction/first-team retention with the existing HOF_MASTER_COUNT=200 cap,
and authorized new-game reset. An explicit overwrite preserves a compatible
complete source even beside an unsupported peer; only its invalid target
is cleared. Hall and other new-game owners cannot leak from the old body.
Generation continuity and shared PC records are retained. The early invalid
signature identifies interrupted first saves where possible. Normal begin
still rejects unsupported committed formats/schemas without any overwrite.

Options-only saves retain unrelated clock/PRNG state. Changing NO_RTC pairs
the option with staged fake-clock/status bytes, including the 255-to-256-day
rollover; it retains the serialized PRNG. Facility and Pokemon/mail groups
include their frozen clock/PRNG snapshots. Reward flags, resulting inventory
and points are staged together, without capturing live rentals as the player.
Current bag, TM/HM quantities, cursors and the full original Gauntlet stash
are a single inventory group. Hardware RTC reconciliation and production
writer dispatch remain part of the later atomic cutover, not this target.

The isolated checksum uses the same codec/seed/weights and wire format with
six-bit shift/add for larger weights. Independent vectors cover all 253
static species, high packed moves, egg state and byte equality; normal ROM
keeps its original emitted checksum bytes. Within a frozen transaction,
already-established complete admission is reused after marker readback and
exact mirror verification. Allocation then rescans admitted reference graphs
without repeating record checks. Untrusted entry points still fully check
records/CRCs. No proof is cached across PC/owner mutation or boot, and no new RAM is
allocated. Repair no longer mirrors an already-mirrored corrected body twice.

| Acceptance area | Actual assembly evidence |
|---|---|
| Complete owners | All 55 game high slots, hidden six-member contest party/egg, one-member hidden case, independent parents and ready/unready egg, roamers/scalars/flags; 32 palettes; 16 mail; six rentals and six offers; Tower histories; first/latest Hall |
| Stable identity | Reset/permuted mappings; actual production collection/rebinding makes the legacy saved handle change 257 to 258 while the new snapshot retains all six original full words |
| Admission/selection | Invalid/version/schema/marker/header/body/owner cases; unused flags, names/themes, duplicate/dangling PC pointers; equal-generation byte equality, half-range rejection and generation wrap |
| COW/capacity | All 320 slots preserved; physical 174/174 boundaries; 18 dirty edits at full capacity, clean refusal, save/restored capacity, 32 repeated modifications, move/swap/release and a naturally saturated 348-record image union |
| Integrity/repair | Generated per-pool CRC/parity, checksum-preserving wrong records, unique single-erasure proof, one erasure per pool with all 320 slots occupied, fresh-entry repair publication; two erasures in one pool retain every cartridge byte |
| Interrupted writes | Trace replay equals the actual final 32-KiB cartridge. Every store prefix accepts only complete expected old/new serialized images; fresh emulator resets discard stale working state across body, pointer, marker, mirror and repair phases |
| Failure behavior | Precommit and mirror readback faults preserve a usable source and disable PC writes; redundancy retry succeeds without resampling owners. Unavailable static identities fail before options/player publication |
| New game/partial groups | First save and authorized overwrite cuts, compatible source beside future peer, no shared-PC erase, scoped player/map preservation, paired inventory/stash/reward, clock off/on and rollover |
| Memory/interrupts | Existing linked addresses, exact SRAM sum, entire WRAM5 outside the declared scratch/loaded palette ranges, allocation-map borders, SRAM tails, stack and unchanged translation-state canaries; bank-independent VBlank ISR runs on LY144 |

The normal-save trace has 12,869 stores/28 freshly replayed reset cuts;
first save and overwrite each have 18,734/41. Scoped options, Pokemon/mail,
inventory/reward and clock-mode traces replay all their store prefixes and
selected fresh cuts. Full-PC COW/forced save has 15,746 stores; durable repair
has 17,258 with 28 freshly replayed reset cuts. Working-only edits preserve
the committed image throughout. The shared-media guarantee remains exactly
M3d-1: one erasure per pool can be recovered, arbitrary common damage cannot.

Measurements use the isolated single-speed cartridge, frame-polled calls,
no hooks during interrupt stress, and the existing fixed-RAM ISR counter.
Observed cycle intervals include frame-poll granularity; these are not
production gameplay timings or a claim about the full production ISR chain.

| Operation, full 320-slot fixture unless noted | Frames | Observed cycles | Stack bytes | VBlanks on LY144 |
|---|---:|---:|---:|---:|
| Cold static selection/load | 574 | 40,238,540 | 32 | 572 |
| Frozen full save/commit/mirror | 1,052 | 73,805,640 | 34 | 1,050 |
| Selected working restore | 238 | 16,643,216 | 28 | 236 |
| Forced options save | 1,036 | 72,682,056 | 34 | 1,033 |
| Two-pool durable repair | 7,008 | 492,059,760 | 38 | 7,006 |

Completed facility exchange persistence measured 1,039 frames / 72,892,728
observed cycles, with individual offer read bounded by one polled frame.
Full save fell from 2,259 to 1,052 frames and cold static load from 2,873 to
574 by removing redundant scans and accelerating the isolated checksum.
Corrupt-media recovery remains slow but bounded and interruptible. No
kernel interrupt mask or out-of-range canary write was observed.

Final verification: clean RGBDS 0.7.0 normal/isolated builds; 297 isolated
tests; 463 migration; 2 smoke; 58 regression plus the unchanged Gauntlet EXP
xfail; 4 tool tests; valid base-stat content; all three Tower arrivals at
143 frames each. Five repeats of each normal benchmark remain movement 27,
battle startup 8, AI 8 and Protect 199 frames. Normal ROM is byte-identical:
0981acf7a441604a21a88909515520e28c4d94ce532586733324edecd26401cd,
with unchanged 506,608 free ROM bytes. SRAM is exactly 32,634 used / 134 free;
WRAM/HRAM linked addresses/allocations are unchanged. The isolated kernel
occupies $2e78 bytes in its test-only ROM bank, with no ROM-size expansion.

M3d-4b.2a is complete and stops for review with no remaining architectural
blocker in the isolated phase. M3d-4b.2b, production bank/owner/partial-writer
cutover and its full caller/ISR timing checks have not begun. Dynamic species
activation, live move conversion, negotiated link codec and legacy save
import remain outside this checkpoint. Keep the normal release format and
static gameplay IDs until the next reviewed atomic phase.

## M3d-4b.2b production cutover

Production adapter engine/pc/storage_production.asm (StorageBracket opens SRAM
bank 1 and WRAM5 scratch; wrappers preserve registers) replaces all legacy
SRAM readers/writers: full/hall/scoped saves, load, PC, party, Day Care, eggs,
contest, roamers, palettes, mail, Hall of Fame, Tower, Factory, Gauntlet,
rewards, options and RTC. Scoped groups run BeginTransaction, Capture,
CommitDraft; failure runs StorageRecoverCommitted. Factory snapshots keep the
canonical list/record format with owner/control checks. Legacy saves are not
imported. Incompatible link exchanges stay disabled.

Verification: m2a 15, m3d2 65, m3d4a 32, m3d4ar 46, m3d4b1 60, storage_images
297, save_reload 1 pass; clean build, 23.68% free ROM.
Benchmark: unpinned runs differed (14/13, later 9) because boot RNG gave each
build different player IDs/DVs and opponent stats. With the complete battle
data fixed (bench_battle.json) HEAD and cutover both read 27/8/8/199.

Follow-up: a Factory scoped-commit failure injected at capture and at commit
in the real entry flow restores the committed image, continues to the menu
and never resets (test_m3d4b2.py). No reverted adversarial test could be
found; related tests pass. Latency profile of a scoped commit (frames):
committed-image selection 34 (two CRC32), draft copy 8, seal 26, mirror 27,
map 5. A register-based CRC32 loop cut scoped commit 125 -> 101 and first
save 89 -> 74; load measures 75. Integrity checks and recovery are unchanged.

## M3d-4b.1 resumption assessment

Clean `make` after `make clean` (RGBDS 0.7.0) gives ROM, symbol and map files
byte-identical to the incremental build; the only warnings come from rgbgfx
PNG metadata. The long-lived identity blocker is resolved: Factory snapshots,
the saved player party, Tower history and other owners persist as stable
words in the production storage, with no temporary format.

Scoping the remaining species-caller integration found no production caller of
any acquisition API: every site converts a ROM word through the single static
bridge GetStaticSpeciesID, which is the documented activation replacement
point. Behaviour with a permuted runtime handle cannot be exercised through
real gameplay in the current tree: GetBaseData and the other byte adapters
index their tables by the live species byte (GetBaseData does dec a / AddNTimes
on wCurSpecies), and M3a states that an expanded species cannot yet play
through the byte-ID loop. Returning a permuted handle from the bridge would
make Tower, Factory, scripts and encounters read the wrong base data, names,
cries and graphics. Existing tests therefore use boundary trampolines that
round-trip words and hand static bytes to unchanged consumers.

Decision needed: either (a) keep M3d-4b.1 at boundary-trampoline level and
convert the remaining word-readers piecemeal, or (b) convert the byte adapters
(base data, names, cries, palettes, icons, forms, abilities, held items,
breeding) to handle-aware readers first, which is the activation prerequisite
listed in M3d-4a. Choosing (b) changes hot paths and is closer to M3d-4b.3.
No code was changed for M3d-4b.1 in this checkpoint.

Full-PC production latency (single speed, 320 identical valid records):
first save 300, overwrite 494, load 272 frames. Empty-PC: 74 / 103 / 75.


## M3d-4b.1 option B progress (dynamic build)

Option B was approved from bf46b5ec0. The dynamic variant defines
DYNAMIC_SPECIES; every live species byte is a runtime handle or EGG.
Central design points that hold for later work:

- Resolution never allocates: SpeciesLiveWord masks IE, calls
  GetPokemonIndexFromID and returns the stable word in BC (EGG = $fffe).
  Existing M3a word readers do the asset lookup; DynGet* adapters wrap them
  with the callers' register contracts. Unavailable identities degrade to egg
  graphics or an empty evolution/egg-move record (DynEmptyEvosAttacks,
  NoEggMoves), never stale data.
- Comparisons use cp_species (word compare, cp flags, all registers
  preserved); long chains resolve once with live_to_static. Branch ranges the
  adapters stretch use jr_dyn.
- Producers use static_to_live OWNER or read_species_live OWNER; the owner is
  always explicit. DynStaticToLive tries, collects for that owner once, then
  retries; callers must have rooted every handle they hold.
- Lazy table init lives in DynStaticToLive; trainer party, evolution, odd egg
  and intro producers are converted.
- Not yet done and tracked in PORT_PROGRESS.md: remaining static producers,
  save/load and PC conversion, storage restore, suspended owners, atomic menu selection,
  integrated gameplay verification and performance measurement.

### Dynamic persistence and PC (option B, continued)

The kernel already stores full words, so the dynamic build only changes the
live boundary. Capture runs in mode 1: StorageResolveSpeciesID reads the frozen
handle table (bank 3, guard and READY checked) and rejects an unbound handle.
Load never decodes through a byte: StorageDynAcquireFields walks the same 55
field table as capture, acquires each ordinary word with DynAcquireWord (one
collect-and-retry, lazy table init) and pins it. Pins are only taken when the
lock table is empty, so a single clear is an exact rollback; a held foreign
pin refuses the load before any mutation. Only then are the low bytes copied,
handles written over the owned species cells, the party list rebuilt from the
live member cells and the pins released. Hall teams do the same for the six
members (owner Hall). Box records carry the word on the wire; the list tag
follows it, and a read binds the word to a PC-owner handle before publishing.

SRAM-resident owners store stable words, never handles. Factory: list entry
= word high byte, record species = low byte (the image encoder accepts words
up to $200). Mail: Species = low, SpeciesHigh = high. Tower history and the
Tower team keep static IDs, converted with live_to_static at the compare and
store. All reacquire handles under their owner on read.

Producer owners and what each relies on (all forced-collection tested with a
full table): Factory load, Field (party list and records are common roots, each
handle is published before the next acquisition); Tower generation, Facility
(wBT_OT/OT roots plus the party); mail, Mail (wTempMailSpecies; the party is a
common root); link receive, Link (OT party and link buffers; party common);
dex grid, Dex (15 cell bytes plus cursor); palette picker, Palette (common
roots only). A wrong owner can discard the only copy of a live handle, so each
site must keep its held handles inside the owner's roots; this is argued per
producer, not proven globally.

Link wire: static IDs. Outgoing wLinkData is converted after
Link_PrepPartyData_Gen2, the received party after the OT copy. A word above the
static IDs, or no handle, abandons the link (LinkTimeout path).

Fixtures: words 254..260 reuse records 1..7 in every species table, with
distinct names (FixtureNames) and cries (FixtureCries directly after the
ordinary cry table, so the cry token stays an offset from PokemonCries).

Known open points: dex flags for words above 251 do not exist (the static
32-byte sets); the Day Care egg species register bug (EGG_LEVEL) predates this
work and affects the release; the dynamic Protect timing (191 against 199
frames) is unattributed; the dynamic hot path (about 430 resolutions per turn)
is left for M8.

M3d-4b.1 acceptance notes. Dex sets: 512 bits, 64 bytes each, LSB first, bit
word-1. WRAM: wPokedexCaught = the old caught + seen bytes; wPokedexSeen =
wSelectedFollower + 1 ($db85, the image seen position), then 55 workspace
bytes. The captured 2,934-byte block therefore already holds both sets in the
image layout. The dynamic PokedexFlagAction resolves SpeciesLiveWord and calls
DexIndexFlagAction with the 512 capacity; the release path keeps the static
byte index below NUM_POKEMON. CountSetBits saturates at 255 in the dynamic
build only (the release cannot reach 256 bits). Palette: entries keep the
ten-byte format (byte 0 = low key byte, compatibility only); the word key array
is authoritative, so zero in byte 0 means nothing. Removal swaps the last entry
into the hole. Day Care: the egg takes the mother's species through two
GetPreEvolution calls, which only follow the evolution rows that exist in this
roster. Link: DynLinkWireConvert failure ends before any data is sent.
Protect: identical events, results and counter on both builds; the frame count
varies with the input phase (dynamic 191 or 199, release 199).

## M3d-4b.3 — Activation

Global dynamic species IDs are enabled in the normal build (Makefile: production
and debug use -D DYNAMIC_SPECIES; make fixtures adds SPECIES_FIXTURES; make
static builds without it). Findings during the gates:
- Several static producers and consumers misread handles (listed in
  PORT_PROGRESS.md). The Grand Gauntlet Party Keeper stored static IDs in
  wCurPartySpecies and compared them with party handles; it now converts with
  static_to_live and live_to_static.
- Handles are runtime values: a reload renumbers them, so tests compare stable
  words (read_identity, species_word).
- The dormant-index canary tests and tests that pass static bytes to handle
  routines cannot run on a handle build; they remain as the static baseline.
- Remaining limits: link wire is static-only; words 261..512 have no data;
  one-byte script variables saturate at 255; optimisation is M8.


## M3d-5 — Integrated verification

Production gameplay and persistence were verified on the activated handle
build. 49 of 61 static-only tests were ported; 12 stay on the static baseline
because they test the dormant reservation or static byte contracts. Four real
regressions were fixed: Factory exchange handle acquisition, dex entry number,
party summary number (now 16-bit, three digits) and HL preservation in
DexIndexFlagAction. Interrupted saves recover at every tested cut point and
both old and new saves load. Dex displays count exactly to 512; script
variables and Critical Capture saturate at 255 by design. Link exchanges with
unrepresentable species remain safely refused. Limits carried forward: M7
static immediates for species above 253, static-only link wire, M8
optimisation.

## M4 — Extended species validation

Readers now resolve the full ROM word: wild, trainer, evolution, pre-evolution,
fishing, tree, contest, Odd Egg and script species either acquire a handle
(owner field, battle, contest or Odd Egg) or fail closed with no substitution.
The pre-evolution scan covers 1..SPECIES_WORD_SCAN_MAX (253 production, 512
fixtures). Ability, AI and battle lists use one classification: an ordinary
static ID scans the caller's byte list; an extended word matches only its own
entry in a separate word table, which is empty in production. The helpers live
in the bank, not ROM0, because ROM0 is full. Identity-specific compares remain
strict. Fixtures install 254..260, 331 and 512 with reused assets (record 8 and
9) and custom evolutions; they never enter the production roster. The content
tool resolves constants and words and rejects unavailable or malformed ones.
Gameplay checks cover encounter, capture, trainer, evolution, breeding,
hatching, assets, abilities, AI, Tower history, Factory, collection and
fail-closed acquisition. Limits unchanged: static link wire, M7 immediates, M8
speed. Ready for M5 after review.

## M5a — Move readers and capacity

Stable-word move readers (engine/index/move_words.asm) sit beside the species
readers and allocate nothing. Zero is absence, $ffff a terminator, 1..4095
identities; installed membership is the production roster 1..253, plus a
disposable fixtures-only set (254, 255, 256, 257, 511, 512, 4095). Holes,
4096 and low-byte aliases are rejected, never truncated. The existing
translation table, roots, collector and guard are reused unchanged. The
independent inventory gives 172 root slots (168 distinct) and a worst-case
bound of 207 of 230 handles including 18 locks, 16 recent and one pending
acquisition. Link staging stays outside the roots (boundary conversion) and the
Move Reminder list must hold stable words. Gameplay ownership proofs wait for
M5d. Consumers stay static until M5b; benchmark 27 / 11 / 11 / 191 is unchanged.

## M5b — Move source records and producers

ROM move records are stable words: level-up learnsets (level byte plus word,
level 0 ends), egg move lists, the TM/HM/tutor table, explicit trainer party
moves (item byte, then four words), Battle Tower compact records (11 bytes),
the evolution move table, the Dratini gift movesets and the Pokedex level-up and egg pages. Every reader validates
the full word at the static live boundary and refuses an extended word rather
than truncating or substituting it; learnset-style readers skip it and keep
parsing, trainer parties are refused whole before insertion, and a Tower record
is refused before any species handle is acquired. The Move Reminder keeps the
original byte list and its original capacity (limited only by the wd002 union
member), skips non-static words while reading the three-byte learnset entries,
and adds no WRAM; no handle is allocated and the 207 of 230 bound from M5a is
unchanged. TM table entries are asserted at build time to be static, and
AskTeachTMHM refuses a zero GetTMHMMove result before offering or teaching. Dynamic moves stay
inactive. Remaining static consumers (Moves users, battle, AI, byte roots,
field-move menu values, tutor script values, metronome list, link wire) are
tracked in PORT_PROGRESS.md for M5d. Benchmarks 27 / 11 / 11 / 191 are
unchanged; ROMX free space falls by about 2.6 KiB (2,649 bytes in production); WRAM, SRAM, the save format
and all 320 PC slots are unchanged.

## M5c — Move animation namespace

wFXAnimID (a word) held move IDs and special animation ids in one enum; the
specials started at $ff, so they collided with extended move words 254 and 255.
Special ids (ANIM_BATTLE_MISS .. ANIM_EAT_BERRY, NUM_BATTLE_ANIMS = 26) now start
at ANIM_SPECIAL_BASE = $f000, above MOVE_WORD_MAX and below the $ffff
terminator, with a build-time assert. ClearBattleAnims calls
ResolveBattleAnimIndex (bank 126): a word with high byte 0 and low byte
1..NUM_ATTACKS indexes BattleAnimations directly; $f000..$f000+25 index entries
NUM_ATTACKS+1.. in the same table; every other word (0, extended, unavailable,
4096 and above, other high bytes, $ffff) resolves to BattleAnim_Dummy and is never
truncated to its low byte. BattleAnimRunScript keeps its old grouping: moves
and ANIM_BATTLE_MISS take the scene setup, other specials run their script
only. BattleDodgeAnimation now writes the full word. Animation scripts,
objects, palettes, sounds, graphics and the engine are untouched; the
Rollout and Softboiled/Milk Drink checks already test the high byte first.
Extended fixture moves have no animation art yet and play the dummy script;
real animations for them belong to M5d. Table order is unchanged.

## M5d-1 — Handle-aware move engine and consumers

The development build (make movedev) turns every live move byte into a handle.
Nonallocating adapters resolve a handle to its stable word for compares, record
and name reads and animation dispatch; only producers (level-up, trainer, Tower,
gifts, Metronome, Struggle, Teleport, TM/tutor/Reminder selection) acquire
handles, always before the first write. Static-id flows (TM tables, tutor, dex,
menus, MOVE_ANIM bytes) use static variants so redraws never allocate. Animation
playback is verified frame by frame against production. Remaining paths and the
ownership assumptions (207/230 bound, 18 locks, unproven capacity) are listed in
PORT_PROGRESS.md and belong to M5d-2.

## M5d-2 — Move ownership and persistence

Handles are a runtime cache of stable words: every store (PC records, game save,
Day Care, Hall of Fame, Tower and Factory SRAM) writes the word and rebinds on
read; the link wire keeps static one-byte moves and converts at the boundary.
Acquisition is reserve-then-bind: DynReserveMoves frees handles with at most one
collection, then DynAcquireMoveWord cannot collect, so restores are atomic.
Handles are rooted through MoveIndexRoots (48 descriptors, 170 slots); with the
hidden references the bound limit is about 205 of 230. A pointer to banked ROM
passed to a farcall is read in the callee's bank, so word compares read the word
on the caller side (live_eq_word). Details and results are in PORT_PROGRESS.md.

## M5d-2a — Factory move words

The Factory member form already carries 12-bit move words: low byte in the move
slot, high nibble in spare bytes 18/19. The working SRAM copy now uses it, so no
format or RAM change is needed. Zero nibbles read as the old static form.
Binding is per member after an all-words-installed preflight; protection comes from
MoveIndexRoots, not the lock entries.

## M5d-2b — Extended move teaching and menus

Teaching paths read stable words and acquire a handle only when a move is actually
learned. Long lists stay as ordinals into ROM learnsets/egg lists (wd002 is 54 bytes,
so the cap is 52 and ordinals stay below 127; egg ordinals use bit 7). Production
keeps static IDs, so none of this is built there.

## M5d-2c — Move ownership and rollback

Reachable handles after any collection: distinct root addresses (166 of 170 slots)
plus 18 locks and 16 recents = 200, so 30 are free; a pending unrooted result is the
request, not an extra retained handle. Factory load reserves for the whole team
before writing, so binding cannot fail halfway; species acquisition remains a
separate, unproven-by-reachability failure. See PORT_PROGRESS.md.

## M5d-2d — Ownership closure and final verification

The Factory load order in the move-handle build is: check stored moves, reserve handles for
every stored move word (one collection at most), acquire species handles (species table
only), then write. A species failure restores the original species list and refuses with
carry before any write, so no state changes. Retained handles after a collection are 200
(30 free); the 24-word reserve plus 24 distinct new words peaks at 224 bound. No handle is
held across an allocating call unprotected. See PORT_PROGRESS.md for counts and benchmarks.

## M5d-3 — Dynamic moves active in production

Production now builds with DYNAMIC_SPECIES and DYNAMIC_MOVES: live move bytes are handles
1..230 resolving to stable words; the roster is the 253 existing moves and installed words
up to 4095 are supported by the tables. Synthetic words exist only with SPECIES_FIXTURES.
The static-move baseline (`make staticmoves`) is the pre-activation production. Cost: about
2.2 KB of ROM and 2 to 8 frames on battle startup and Protect; no RAM change. Wall-clock
dependent encounters were the cause of the order-dependent animation tests. See
PORT_PROGRESS.md for counts and limitations.

## M5 reopened — debug radio gift save failure

The debug radio script wrote static move IDs with `loadmem` into wPartyMon1Moves. In the
move-handle builds those bytes are handles, so the save's party capture found unbound handles and
refused the whole transaction (the committed image is restored, nothing changes). Any script that
writes a species or move byte directly must use the handle producers; the only such writes in the
tree were these four, now replaced by an acquisition routine that roots each handle in the party
slot before the next acquisition. No storage, capture or recovery code changed. See
PORT_PROGRESS.md for the route and the test.

## M6a - icons, validator, build-flag stamps

Icons: the move, type and contact icon routines now take the stable word in HL instead of a
low byte, so an extended word resolves its own record (no static-ID-0 fallback) and the lookup
uses the stable-word table without allocating, which keeps redraws allocation-free.

Validator: conditional blocks are tracked by a small stack in `_code_lines`. Only
`IF DEF(SPECIES_FIXTURES)` and its negation are decided; the production run skips fixture
blocks and the fixtures run (`--extended-moves`) includes them. Production validation is not
weakened: every line production assembles is still checked, and an uninstalled word outside the
fixture blocks fails in both modes.

Build flags: GNU make does not see changes in per-target variables, so the objects of a build
did not notice new flags. Each build now has a stamp file (`.build-flags/<build>`) that a FORCE
rule rewrites only when the recorded flags differ; make re-stats the file after the recipe, so
dependents rebuild only on a real change. The assembler flags the stamp records are those of
the build's own target-specific variables, duplicated in the STAMP calls: keep both in step when
a build's flags change.

## M8a-1 — Save/load baseline and PC checksum optimisation

Baseline profiling (`tools/benchmark_storage.py`, CGB double speed `rKEY1 = $80`, 140,448 T-cycles/frame)
on `95701b9d5` showed that a full-PC (320-slot) unchanged save took 498 frames internally
(70.03M cycles; 557 frames player-facing `SaveGameData` with VBlank/audio interrupts active, 615 frames
total `SavedTheGame` including ~58 frames of text/SFX). Of those 498 frames, `StorageScanPool` (8 calls,
4 full-PC scans across both pools) consumed 395 frames (79.0%), and `PackedPC_Checksum` (1,280 calls at
18,460 T-cycles each) alone accounted for 23.63M cycles (33.7% of total save, 42.7% of `StorageScanPool`).

`PackedPC_Checksum` computes `(127 + sum_{i=0..29} (i+1)*x_i + sum_{i=30..46} (i+2)*(x_i & $7f)) mod 65536`.
Replacing the per-byte weight loop / 6-bit shift-add multiply with a reverse running sum (`i = 46..30`
masked `$7f`, one extra `add hl, bc` for skipped weight 31, then `i = 29..0` unmasked; `HL = total`,
`BC = running sum <= 9,809`, `DE = pointer`; partially unrolled 4×/5×) reduces `PackedPC_Checksum` from
18,460 to 2,764 T-cycles (6.68× faster) at +20 bytes ROMX and 0 bytes ROM0/WRAM/HRAM/SRAM, with stack
use reduced from 6 to 4 bytes. Because addition mod 65536 is associative and commutative and the branchless
`add c; ld c, a; adc b; sub c; ld b, a` carry propagation is exact mod 65536, results are bit-for-bit
identical for all inputs (verified against the host oracle across all 47 byte weights, bit-7 text masking,
16-bit wraparound boundaries and random vectors; `test_m3d2` 66, `test_storage_images` 297, `test_m3d5` 16,
`test_save_reload` 1, `test_capture_save` 1 all pass).

After M8a-1, full-PC unchanged save drops from 498 to 355 frames internal (557 -> 397 player-facing
`SaveGameData`), first save 267 -> 195, scoped commit 490 -> 347, cold load preview 249 -> 171 and full
load 312 -> 230. Remaining full-PC unchanged-save bottlenecks for M8a-2: `StorageScanPool` is still 250f
(70.5%, driven by 4 redundant full-PC scans per save, per-record `StorageCRC32Update`, `PackedPC_Decode`
and `StorageCheckStagedPCIdentities`), envelope `StorageCRC32` is 51f (14.3%), and image copies/compares
are ~54f (15.2%).

## M8a-2 — Structural storage performance optimisation

Four provably redundant operations were eliminated without altering the save format, SRAM/WRAM budget,
or recovery/corruption contracts:
1. **Chunked cross-bank transfers (`cc60fba71`):** `StorageCopySelectedToDraft`, `StorageMirrorVerifiedImage`
   and `StorageCompareImages` stream 64-byte chunks through `STORAGE_STAGE` (196 bank switches instead of
   12,444 per 6,222-byte image, skipping `$1f` so the commit marker stays `0` throughout copies and keeping
   every `.write`/`.invalidate`/`.commit` trace point intact). `StorageTransferWorkingSpans` streams 48-byte
   chunks through `STORAGE_STAGE + 16..63`.
2. **Redundant PC scans and source envelope CRC32 passes (`03d630c4c`):**
   - `StorageSelectCommittedImage` compares A vs B first; when byte-for-byte identical, 1 envelope CRC32 and
     1 PC scan decide both images. When differing, envelopes are checked first and payload checks run
     newest-first (with full dual checks preserved for equal-gen mismatch and ambiguous wrap).
   - `StorageGeneratePoolMetadata` reuses a per-pool validation proof (`STORAGE_TX_PC_VALID` at `$d553`,
     `$f0 | draft_bank`, set only by `StorageBeginTransaction` and cleared on every exit/non-tx entry) only
     when the draft's 22-byte reference bitmap, 4-byte pool CRC and 47-byte pool parity still match the
     just-validated peer; any edited or tampered pool rescans in full.
   - `StorageSealDraft` finishes with `StorageCheckUncommittedEnvelope` instead of re-scanning unchanged
     owners and PC pools.
   - `StorageMirrorAdmittedImage` skips re-checking the just-verified source envelope while preserving full
     destination `StorageCheckUncommittedEnvelope` before `$a5` commit.
3. **Pool-scan inner loop (`88f44e3fc`):** `PackedPC_ValidateStaged` verifies checksum, 17 checksum bits,
   `$e0` format mask and 1..512 species bounds and extracts only the 5 identity words for `StorageScanPool`,
   and `StorageMemberCheck` / `StorageCheckMoveWord` inline the `1..NUM_POKEMON` / `0..NUM_ATTACKS` fast
   paths while deferring extended/invalid words to the banked readers.

Full-PC unchanged save dropped from 355f to **114f** internal (128f player-facing `SaveGameData`, 186f
`SavedTheGame` incl. ~58f text/SFX), empty-PC unchanged save from 102f to **65f**, full-PC cold load from
230f to **103f**, and boot preview from 171f to **67f** (`StorageScanPool` 8 -> 2 calls; envelope
`StorageCRC32` 6 -> 4 calls). All 303 `test_storage_images.py` tests (including 6 new M8a-2 adversarial
tests at `c951beb52`) and 20 production persistence/power-cut tests pass; RAM/ROM0 usage is unchanged
(-793 bytes ROMX). Further reduction below ~65f empty / ~114f full would require relaxing per-save SRAM
revalidation, skipping draft/mirror readback checks, or changing the CRC32 save format.

## M8a-3 — Final save/load verification and acceptance

A line-by-line structural audit of `cc60fba71`, `03d630c4c`, `88f44e3fc` and `c951beb52` confirmed
`STORAGE_TX_PC_VALID` lifetime/clearing and COW immutability, identical-mirror and newest-first selection
with fallback/ambiguity preservation, full draft and mirror SRAM readback verification before `$a5` commit,
exact `PackedPC_ValidateStaged` and inline roster membership equivalence, and exact chunked transfer bounds
and bank restoration. No storage code defects were found.

Consolidated verification passed with zero new warnings across production, `movedev` and `storage.gbc`:
`movedev` `test_m6c` (7, full 320-slot PC with extended species/moves) + `test_m5d2c` (30) = 37 passed;
production `test_smoke` + `test_m3d4b3` + `test_m5d2c` + `test_battle` = 92 passed, 1 skipped, 1 expected
xfail; gameplay benchmark 27 / 13 / 13 / 198 across 3 repeats; repeat `benchmark_storage.py` reproduced
every M8a-2 timing down to the exact CPU cycle (`114f` / `16,085,360` cycles full-PC unchanged save,
`-77.1%` vs `498f` pre-M8a). Only minor inner-loop CRC32/scan unrolling (~15–20f) remains without changing
architecture, format or recovery guarantees; M8a is ready for acceptance review before M8b.

## M8b-1 — Facility performance baseline and profiling

Profiling on `a4c0daa8a` (`tools/benchmark_facilities.py --repeats 3`, CGB double speed `rKEY1 = $80`,
fixed RTC/RNG, empty vs 320-slot PC) shows that **non-storage facility engine code is not a bottleneck**:
`LoadOpponentTrainerAndPokemon` (5f internal / 6f live), `BattleTower_GenerateRandomPlayerParty` (5f / 6f),
`BattleFactory_LoadTeam` (1f), `BattleFactory_LoadBattleParty` (2f), `BattleFactory_CopyOpponentParty` (1f),
`BattleFactory_SaveOffers` (0f), `StorageProdLoadPokemonData` (3f, PC-independent), and `GGDungeonBag_Enter` /
`Exit` (0f) all complete in 0–6 frames with 0 GC in normal runs.

Virtually all remaining facility engine latency comes from scoped storage commits (`StorageProdSaveTowerFactory` /
`StorageProdSaveTowerReward`: 58–59f internal / 67f live on empty PC; 107–108f internal / 122f live on full PC),
which account for ~95% of facility engine time on Tower arrival and ~89% on Factory entry. Two redundant
back-to-back commit pairs were identified in `maps/areas/BattleTower/asm/BattleTowerBattleRoom.asm`:
1. `Script_FailedBattleTowerChallenge`: `BATTLETOWERACTION_CHALLENGECANCELED` (`StorageProdSaveTowerFactory`)
   immediately followed by `TryQuickSave` (`StorageProdSaveFull`), which already persists the canceled state.
2. `Script_DontBattleNextOpponent`: `BATTLETOWERACTION_SAVEOPTIONS` (`StorageProdSaveOptions`) immediately
   followed by `BATTLETOWERACTION_SAVE_AND_QUIT` (`StorageProdSaveTowerFactory`).

Eliminating those two duplicate commit pairs in M8b-2 saves 67f (empty PC) / 122f (full PC) on each path
without touching storage architecture, save format, or recovery guarantees. Deeper facility gains would require
deferring/batching Factory entry commits (e.g. deferring `BattleFactory_SaveTeam` until after menu exit) or
changing storage architecture (already assessed in M8a-3).

## M8b-2 — Eliminate redundant facility storage transactions

Both redundant back-to-back commit pairs identified in M8b-1 were eliminated with stronger atomicity:
1. **`Script_FailedBattleTowerChallenge` (`74dde2138`):** Staging `sBattleTowerChallengeState = 0`
   via `StageBattleTowerChallengeCanceled` lets `TryQuickSave` (`StorageProdSaveFull`) commit challenge
   cancellation, reset streak points, and `BATTLE_TOWER_1F` position in one atomic transaction (2 -> 1
   commits; storage `140 -> 74f` empty, `251 -> 129f` full PC). A power cut before `$a5` recovers the
   previous committed `BATTLETOWER_CHALLENGE_IN_PROGRESS` image (preventing defeat avoidance); a refused
   overwrite falls back to `BATTLETOWERACTION_CHALLENGECANCELED`.
2. **`Script_DontBattleNextOpponent` (`dd310c3d1`):** `StorageCaptureTowerFactoryOptionsGroup` /
   `StorageProdSaveTowerFactoryOptions` commits Tower/Factory state (`BATTLETOWER_SAVED_AND_LEFT`, level
   group, rentals) and options (`wOptions`, `wOptions5`) in one atomic transaction (2 -> 1 commits;
   storage `135 -> 68f` empty, `248 -> 125f` full PC). Precommit failure propagates `FALSE` via
   `wScriptVar`, rolling back working/committed SRAM and skipping `SFX_SAVE`/`Reset`.

Verified with `test_m8b2.py` (7 passed), `test_storage_images.py` (303 passed), `test_smoke` +
`test_m3d4b2` + `test_m3b_facilities` (17 passed), gameplay benchmark (`27 / 13 / 13 / 198`), and zero
linked RAM growth (-71 bytes ROMX).

## M8b-3 — Final facility correctness and performance verification

Structural audit of `6fd9fb401..dee5ecc14` and the complete `TryQuickSave` return-value chain uncovered two
pre-existing defects in `engine/menus/save.asm`, both fixed in minimal separate commits:
1. **Carry propagation (`935225e3b`):** `SavedTheGame` and `ForceGameSave` cleared carry even when
   `SaveGameData` failed, causing `TryQuickSave` to report `TRUE` and skip the defeat fallback
   `BATTLETOWERACTION_CHALLENGECANCELED`. Fixed by returning `scf; ret` on `SaveGameData` failure in
   `SavedTheGame` and preserving `af` across `ResumeGameLogic` in `ForceGameSave`.
2. **Save-failure joypad softlock (`e64b7df06`):** `SavedTheGame` printed `CouldntSaveTheGameText` (which
   ends with `prompt`) while `wGameLogicPaused == TRUE` (`home/joypad.asm:49-51` disables `UpdateJoypad`),
   hanging permanently on any save failure. Fixed by calling `ResumeGameLogic` before `PrintText` on error.

All remaining M8b-2 invariants passed audit and targeted testing (`tests/emulator/test_m8b2.py`, 13/13 passed):
- Defeat pre-`$a5` interruption recovers `BATTLETOWER_CHALLENGE_IN_PROGRESS`; cold-booting into `BattleTower1F`
  triggers `BattleTower1FCheckStateScene` -> `BattleTower_LeftWithoutSaving` -> `BATTLETOWERACTION_CHALLENGECANCELED`
  (forfeiting the challenge with zero reward calls and no resume). Note: `BattleTower_LeftWithoutSaving` does
  not zero `wBattleTower*Points`, matching pre-M8b-2 mid-battle reset behaviour; M8b-2 is strictly more atomic.
- Actual `TryQuickSave` precommit failure triggers the fallback `StorageProdSaveTowerFactory` commit (state -> 0);
  if both fail, both transactions abort and roll back working and committed SRAM consistently to state = 2.
- Quick-save & quit precommit failure rolls back `wOptions`/`sBattleTowerChallengeState`, skips `Reset`, and
  continues cleanly through `Script_ContinueAndBattleNextOpponent` to `BattleMenu` with intact `sBTTrainers`
  and party.
- Interactive Battle Factory rental exchange menu verified end-to-end (empty & full PC: `270f` / `342f` total
  swap+exit including input/menu frames, `138f` / `250f` across 2x `BattleFactory_SaveTeam`, `3f`
  `StorageProdLoadPokemonData`), preserving all 6 team members, stable species/move words, items, PP, cold
  reload, and original party restoration.
- Worst-case forced GC under 100%-full species (100/100) and move (230/230) tables triggers both
  `CollectSpeciesForOwner` and `_MoveTableGarbageCollection` once each and finishes in 3–6 frames (`0.50M–0.94M`
  measured cycles) across Tower generation (`6f`), Factory generation (`6f`), Factory team load (`3f`), and
  party restoration (`4f`).

Consolidated benchmarks on `e64b7df06` match M8b-2, M8a, and gameplay baselines with zero variance across 3
repeats (`27 / 13 / 13 / 198`; `114f` full-PC unchanged save; `74/129f` defeat storage; `68/125f` quit storage).
All targeted suites pass (`test_m8b2` 13, `test_tower_arrival` 3/3, production `test_smoke`/`test_m3d4b2`/
`test_m3b_facilities` 17, `test_battle`/`test_save_reload` 58 + 1 expected xfail, `movedev` facility/M8b-2
19 passed + 7 static-only skipped, reused `test_storage_images` 303). ROM free space is `487,182` bytes
(-10 bytes vs M8b-2) with zero linked WRAM/HRAM/SRAM growth. M8b is complete and stops for review before M8c.

## M8c-1 — Battle engine, handle resolution and AI performance profiling

Profiling on approved M8b `99cb4c32c` (`tools/profile_battle.py`, CGB double speed, active interrupts,
locked RTC, fixed RNG `hRandomAdd=23, hRandomSub=83`, 3 reproducible repeats) established the exact cause
of the `+5`-frame regression in `battle_turn_startup` (`8 -> 13f`) and `trainer_ai_decision` (`8 -> 13f`):

- **Complete interval overlap:** `BattleTurn.loop -> BattleMenu` calls `AIChooseMove` directly
  (`1,861,940` of `1,880,600` cycles = 99.0%; `TrapAbilities` `6,320` cyc, `UpdateBattleMonInParty` `476` cyc,
  `AI_PlanSwitch` `9,812` cyc, `CheckPlayerLockedIn` `164` cyc). Both benchmarks measure the same single
  `+736,376`-cycle (`+5f`) regression.
- **Exact migration split:** Comparing `johtofrontier_static.gbc` (`8f`, `1,144,224` cyc),
  `johtofrontier_staticmoves.gbc` (`11f`, `1,622,140` cyc, `+477,916` cyc = 64.9%), and production
  `johtofrontier.gbc` (`13f`, `1,880,600` cyc, `+258,460` cyc = 35.1%) isolates species vs move overhead.
- **Species bottleneck (`+477,916` cyc, 64.9%):** `is_live_in_list` invokes `newfarcall IsLiveInListWord`
  -> `SpeciesLiveWord` **322 times** per baseline turn (`180` via `IsInAbilityList`, `142` direct; `344`
  total `SpeciesLiveWord` calls = `174,984` cyc, `IsLiveInListWord` excl `49,112` cyc, `IsInAbilityList`
  excl `163,912` cyc, plus ~`112K` cyc of `newfarcall` bank-switch overhead) — resolving only **2 unique
  handles** (`wBattleMonSpecies` and `wEnemyMonSpecies`).
- **Move bottleneck (`+258,460` cyc, 35.1%):** `DynGetMoveData` (`48` calls, `98,516` cyc, `2,052` cyc/call),
  `DynGetMoveField` (`52` calls, `91,416` cyc, `1,758` cyc/call), and `DynCpMove` (`63` calls, `39,012` cyc,
  `619` cyc/call) total `228,944` cyc (88.6% of move delta) — resolving only **6 unique move handles**
  `163` times while bouncing through 4 ROM bank switches and `AddNTimes(7)` per lookup.
- **O(1) occupancy:** Across 15%, 50%, 95%, and 100% table occupancy, `battle_turn_startup` stays exactly
  `1,880,600` cycles with `0` acquisitions and `0` GCs.
- **Scenario scaling:** Heavy 4-attack KO prediction (`2_ko_prediction`) shows `+10f` (`13 -> 23f`,
  `+1,310,392` cyc, `669` species / `228` move lookups); setup/recovery `+5f` (`7 -> 12f`), switching `+4f`
  (`6 -> 10f`), weather/hazards/status `+6f` (`9 -> 15f`), `movedev` extended species+moves `24f`
  (`3,352,304` cyc, `368` `IsExtendedWordInList` calls).

M8c-2 (ROM0 ordinary-handle fast resolution + direct `Moves` lookup replacing `AddNTimes(7)` and 4-bank
bounces) is projected to recover `~3.0–3.8f` on baseline (`~5–6f` on KO prediction) with zero new linked
RAM; M8c-3 (AI/battle hot-path reuse) targets the remaining `~0.7–1.2f` to approach the original 8f baseline.
Residual M8b items (post-double-failure defeat UI conclusion and bounded-exhaustion / heavily-occupied live
owner probes) are logged for M9.

## M8c-2 — Species and move handle resolution optimisation

Two minimal, independently verified commits eliminated **54.8%** (`-403,644` cycles, `-3` frames) of the
baseline battle startup / AI regression while freeing **+771 bytes** of ROM with zero linked RAM growth:

1. **ROM0 ordinary-species fast path (`e59d3ef8d`):** `IsLiveInListROM0` in `home/extra_functions.asm`
   replaces the 17-byte `is_live_in_list` macro with a 3-byte `call IsLiveInListROM0` (freeing 50 bytes in
   `home/extra_functions.asm` and ~800 bytes in ROMX). Splitting `GetFarSpeciesIDLive` into its own ROM0
   section packs `GetFarSpeciesID` (10 bytes) into the unused `$00f5-$00fe` gap, leaving 46 bytes free in
   ROM0 (`$002e`). Ordinary handles (`B == 0 && 1 <= C <= NUM_POKEMON`) resolve in ROM0 with `rIE` masked
   strictly across the `rSVBK = 3` table read and tail-jump directly to `IsInByteArray`, while extended words
   (`B != 0 || C > NUM_POKEMON`) dispatch via `farjp IsExtendedWordInList`. Saved **`-316,460` cycles
   (`13f -> 11f`)** and cut `SpeciesLiveWord` calls from `344 -> 21` (`-323` `newfarcall` bank switches).
2. **Ordinary-move shift-sub fast paths (`39b5b1060`):** `DynGetMoveData` and `DynGetMoveField`
   (`engine/index/move_live.asm`) inline ordinary move indexing (`Moves + (id - 1) * 7` via `index * 8 - index`,
   asserting `MOVE_LENGTH == 7` and `NUM_ATTACKS <= 255`) and bypass `GetMoveWordData`/`GetMoveWordField`/
   `_ResolveMoveWord`/`AddNTimes(7)`, falling back to `GetMoveWordData`/`GetMoveWordField` for extended or
   invalid words. `MoveLiveWord` and `SpeciesLiveWord` also use adjacent `wIndexActiveTables`/
   `wIndexCollectionGuard` reads and direct offset math. Saved an additional **`-87,184` cycles
   (`11f -> 10f`)** (`DynGetMoveData` `2,054 -> 1,309` cyc/call; `DynGetMoveField` `1,757 -> 1,014` cyc/call).
   Relocating `DynGetMoveData`/`DynGetMoveField` into `BANK(Moves)` (`$10`) was rejected because bank `$10`
   has `$0000` free bytes.

Gameplay benchmarks improved from `27 / 13 / 13 / 198` to **`27 / 10 / 10 / 191`** (`-3f` startup/AI,
`-7f` Protect); KO prediction improved `23f -> 18f` (`-715,536` cyc / `-5f`), setup/recovery `12f -> 9f`,
switching `10f -> 8f`, weather/hazards `15f -> 12f`, `movedev` extended `24f -> 21f`. Exhaustive boundary
tests (`test_m8c2.py`, 4 passed) verified all 253 ordinary moves byte-for-byte, extended moves/species on
`movedev`, low-byte alias non-aliasing, invalid handles, guards, and register/bank/rIE preservation.
Remaining gap vs `static` is `+332,732` cycles (`+2f`: `+160K` species, `+173K` moves); M8c-3 can target
caller-level move-data/ability reuse in `AI_SimMoveChoice` and `AIDamageCalc` to approach 8–9f.

## M8c-3 — Targeted AI hot-path optimisation

All outstanding M8c-2 checks closed cleanly: M8c-1 vs M8c-2 matched bit-for-bit across all 6 scenarios and
Protect `DoPlayerTurn` (`198 -> 191f` is purely 24-frame button-press phase alignment on text dismissal with
identical HP, PP, move, Protect count, and RNG), `$00f5-$00fe` (`GetFarSpeciesID`) is safely bracketed
between `_Divide` (`ret`) and `$0100` header, all 57 ROMX `is_live_in_list` callers consume only carry,
and all 3 `test_m4.py` Grounded extended-enemy cases pass on `johtofrontier_fixtures.gbc`.

Two minimal, zero-RAM, zero-ROM0 commits cut the remaining gap vs `static` in half (`+332,732 -> +181,296`
cycles, reaching **9 frames** — `+1f` above the 8f static reference):
1. **Move-data reuse (`e50554539`):** Single `DynLiveMoveToStatic` resolution in `GetMovePriority`
   (replacing 6 sequential `cp_move` bank switches with plain `cp`; extended moves take `.regular_priority`)
   and `cp NORMAL` guard before `cp_move FALSE_SWIPE` in `BattleCommand_Stab.SkipStab` /
   `BattleCheckTypeMatchup`. Saved `-72,904` cyc on baseline (`MoveLiveWord` `163 -> 109`) and `-126,640` cyc
   (`-1f`) on KO prediction.
2. **Ability-check short-circuits (`59cd4e8bd`):** Pure neutral-stage short-circuits in `UnawareAttackStat`
   and `_BattleCommand_CheckHit.UnawareStages`, plus skipping `CheckIgnoreGhostImmunity` (`AttackerHasScrappy`)
   for non-`NORMAL`/non-`FIGHTING` moves (`TypeMatchupsForesight` contains only `NORMAL`/`FIGHTING -> GHOST`).
   Saved an additional `-78,532` cyc (`10f -> 9f`, `IsInAbilityList` `180 -> 143`) and `-128,548` cyc
   (`17f -> 16f`) on KO prediction.

Cumulative M8c-1 -> M8c-3 results: gameplay `27 / 13 / 13 / 198 -> 27 / 9 / 9 / 191` (`-555,080` cyc =
**75.4%** of the 5f regression eliminated), KO prediction `23f -> 16f` (`-970,724` cyc = 74.1%), `movedev`
extended `24f -> 19f` (`-626,892` cyc). M8c-2 vs M8c-3 matched 7/7 bit-for-bit across all 6 scenarios +
Protect; all builds have zero warnings, ROM0 (`46` bytes free) and linked RAM (`+0` bytes) are unchanged,
and total ROM free is `487,942` bytes (`+760` bytes vs M8c-1). Stopped at 9f per the stopping criterion;
M8c-4 will perform final M8c consolidated verification.

## M8c-4 — Final battle correctness and performance acceptance

Final structural audit of `b9937d123..344127533` confirmed all four M8c-3 short-circuits (`GetMovePriority`,
`False Swipe`, `Unaware`, and non-`NORMAL`/non-`FIGHTING` Ghost-immunity bypass) preserve exact semantics
across ordinary, extended, and boundary inputs. Added interrupt-pressure and short-circuit edge-case tests
in `tests/emulator/test_m8c2.py` (6/6 passed), verifying exact `rIE`/`rSVBK`/`hROMBank` restoration and
immediate VBlank service with pending `rIF |= $01` (max masked window: 128 T-cycles / ~15.3 us in
`IsLiveInListROM0`, 156 T-cycles / ~18.6 us in `MoveLiveWord` at CGB double speed).

Consolidated verification reproduced every M8c-3 benchmark to the exact cycle (`27 / 9 / 9 / 191`; ordinary
`9f` / `1,325,520` cyc; KO prediction `16f` / `2,267,816` cyc; strictly O(1) across 15%–100% occupancy),
confirmed zero M8a/M8b regression (`114f` full-PC save, `128f` player save, `103f` cold load, `65f` empty,
`107f` scoped commit; Tower arrival `984f` & 3/3 arrivals; Factory entry `240f`; defeat `312f`; quit `264f`),
and kept the production ROM byte-identical (`9a0e7409fc75e55b693a81f248130bc608f47e227161b377b720c1eafa3f5872`,
`487,942` bytes ROM free, `46` bytes ROM0 free, `+0` linked RAM). M8c is ready for closure before M8d.

## M8d-1 — Move Reminder profiling and memory audit

Profiling (`tools/profile_move_reminder.py`, 3 identical repeats, CGB double speed, active interrupts, locked
RTC) and linker-map audit over approved M8c `e078f993d` (production ROM byte-identical):

- **Move Reminder (`engine/events/move_relearner.asm`):** Current production learnsets peak at 13 moves
  (`TyphlosionEvosAttacks`). At 16 offered moves (both production and `movedev` extended), `GetRemindableMoves`
  takes `1f` (`241.5K` / `247.4K` cyc), initial draw & cursor-down redraw take `<1f` (`90.6K–109.2K` cyc across
  15 `MoveList_OrdinalWord` calls), and `MoveList_AcquireAndName` takes `0.09f` (`12.9K` cyc, 1 acquisition, 0
  GCs). However, `MoveList_Build` scales $O(N^2)$ because `MoveList_EarlierSame` re-reads entries `1..e-1` via
  3 `GetFarByte` bank switches per entry: 40 moves = `7f` (`1.11M` cyc), 60 moves = `17f` (`2.48M` cyc), and
  250 moves (`MOVE_LIST_MAX`) = **`245f` (`34.45M` cyc, 95.2% in `MoveList_EarlierSame` with `93,116` `GetFarByte`
  calls)**.
- **ROM0 / ROMX:** ROM0 has only `46B` fragmented free (`3B` contiguous at `$3ffd-$3fff`), while 30 ROMX banks
  each have 8–16 KiB contiguous free. Relocating three zero-risk single-caller cold ROM0 routines
  (`HandleStoneQueue` `141B`, `GetTMHMName` `86B`, `ComputePathToWalkToPlayer` `80B`) recovers **~307B
  contiguous ROM0** with zero runtime impact on battle/storage/facilities.
- **WRAM / HRAM / SRAM:** Free headroom is WRAM0 `26B`, WRAMX `8/2/0/0/34/0/0B`, HRAM `0B`, SRAM `6/100/14/14B`
  (`134B` aggregate, informational only). Only 3 bytes of explicit unused scratch exist in `ram/wram.asm`
  (`:541`, `:574`); no safe bulk WRAM/HRAM recovery exists without risking aliasing or weakening guards.
- **Static reference clarification:** Frozen M8c-1 static reference (`b9937d123`) is `8f` (`1,144,224` cyc);
  current optimised static build (`e078f993d`, `6cb5a062...`) is `8f` (`1,091,960` cyc, `-52,264` cyc from
  shared M8c-3 battle short-circuits). Both are preserved separately.

Recommended M8d-2: execute the ~307B contiguous ROM0 recovery (3 cold single-caller routines), skip negligible
WRAM/HRAM edits, and either leave Move Reminder unchanged (already `<= 1f` for current production learnsets)
or apply a small in-bank scan in `MoveList_EarlierSame` to eliminate the `245f` 250-move worst-case stall.

## M8d-2 — ROM0 recovery and Move Reminder optimisation

Implemented from approved M8d-1 `3560c59fc` in three minimal production commits (`5672d2c2c`, `73f7082b4`, `47bb6652f`) plus targeted tests (`cb34571c8`):

- **ROM0 recovery (+166B net; largest contiguous block `3B → 169B` at `$3f57-$3fff`):**
  - `GetTMHMName` (`home/names.asm` → `engine/items/tmhm_name.asm`, bank 9, called via `newfarcall` from its sole caller `GetItemName`): `+86B` ROM0 recovered; `+572` cycles (`0.004f`) on cold menu lookup; exact `wStringBuffer1`, `wNamedObjectIndex`, `BC`, `HL`, `hROMBank`, and `SP` preserved.
  - `ComputePathToWalkToPlayer` (`home/movement.asm` → `engine/overworld/compute_path.asm`, bank 13, tail-jumped via `farjp` from its sole caller `TrainerWalkToPlayer.GetPathToPlayer` in bank 2): `+80B` ROM0 recovered; `+624` cycles (`0.004f`) on cold NPC pathing; exact `wMovementBuffer` output, `hROMBank`, and `SP` preserved.
  - **`HandleStoneQueue` (`home/stone_queue.asm`, 141B) rejected:** line 5 calls `SwitchToMapScriptsBank`, remapping ROMX to the map's script bank before reading warp/stone-table data directly; relocating it to ROMX would unmap itself under PC. Retained in ROM0.
- **Move Reminder duplicate-scan optimisation (`MoveList_EarlierSame`):**
  - Added in-bank helpers `EvosAttacks_EarlierSame` (`data/pokemon/evos_attacks.asm`) and `EggMoves_EarlierSame` (`data/pokemon/egg_moves.asm`) placed at the top of their sections (before pointer/data tables so ROM-patching fixtures cannot overwrite code), dispatched via a single `newfarcall` per `MoveList_EarlierSame` call with a fast exit for `E == 1`.
  - Preserves exact 16-bit full-word comparison, level gating (`level <= [wCurPartyLevel]`), `$00` / `$ffff` terminators, `DE` register contract, streamed `wd002` bitmap, and zero added RAM/ROM0.
  - `5_max_250_moves` (248 offered): `34,454,956 → 4,573,764` cycles (`245f → 32f`, `7.53×` faster; `GetFarByte` `93,116 → 752` calls); `large_60_moves`: `17f → 4f` (`-74.4%`); `3_large_40_moves`: `7f → 2f` (`-66.4%`); `2_typical_16_moves`: `1f → 0f` (`-44.3%`); `1_small_10_moves`: `-31.3%`.
- **Memory & non-regression:** Production ROM SHA-256 `5dc566f96c6bc2f497b042c33ae9db383a204f805495ed55dffd491de88f1976`, `487,879` bytes total ROM free (`-63B`), `212B` ROM0 free (`169B` contiguous), `+0` linked WRAM/HRAM/SRAM. All 5 RGBDS 0.7.0 builds pass cleanly; `test_m6b.py` (55/55), `test_m6br.py` (33 passed, 2 skipped), `test_m8d2.py` + `test_smoke.py` (4/4 prod, 3/3 static) pass; gameplay (`27 / 9 / 9 / 191`), M8a storage (`114/128/103/107/65f`), and M8b facility (`984/240/312/264f`) benchmarks are unchanged.

## M8d-3 — Consolidated M8 performance and memory acceptance

Final M8 acceptance audit over approved M8d-2 `e9a2b2c90` (zero production engine changes; production ROM remains byte-identical at `5dc566f96c6bc2f497b042c33ae9db383a204f805495ed55dffd491de88f1976`):

- **Gap closures (A–D):**
  - **A (`ComputePathToWalkToPlayer`):** Earlier probe failure was a local-label lookup typo (`GetPathToPlayer` vs `TrainerWalkToPlayer.GetPathToPlayer`), not a production bug; `test_m8d2.py` (`9a897c2b2`) now verifies multi-direction `TrainerWalkToPlayer.GetPathToPlayer` and full `TrainerWalkToPlayer` movement buffers.
  - **B (`GetTMHMName`):** `test_m8d2.py` now opens the live Start → Pack menu with `TM01` and `TM50`, confirms `GetTMHMName` executes, `"TM01"`/`"TM50"` render in `wTilemap`, and `hROMBank` restores cleanly on both production and static builds.
  - **C (Move Reminder helper placement):** Confirmed `EvosAttacks_EarlierSame` (`$4b92`, bank 16) and `EggMoves_EarlierSame` (`$61bd`, bank 8) precede all pointer/data tables; `tools/profile_move_reminder.py --repeats 3` reproduced every M8d-2 timing cycle-for-cycle (`20,960` / `82,992` / `134,544` / `140,188` / `254,412` / `371,856` / `634,652` / `4,573,764` cyc; `32f` / `248` offered at 250 source moves).
  - **D (Learnset bank boundaries):** Each section is linker-confined to one 16 KiB ROMX bank; scans are doubly bounded by `E = ordinal - 1` (already read in-bank) and `db 0` / `dw -1` terminators (`learn` macro enforces `1 <= level <= 100`, `1 <= move <= MOVE_WORD_MAX`).
- **Consolidated M8 results:** Gameplay `27 / 9 / 9 / 191` (`+1f` accepted residual battle overhead vs `27 / 8 / 8 / 199`; Protect `-8f` input-phase shift); all 6 battle scenarios (`9f/1,325,520`, `16f/2,267,816`, `8f/1,182,680`, `7f/1,065,108`, `11f/1,514,508`, `19f/2,725,376`) and 15%–100% occupancy probes ($O(1)$) verified; M8a storage (`65/114/128/103/107f`) and M8b facility (`984/240/312/129/264/125f`) benchmarks intact; ROM0 free `212B` (`169B` contiguous at `$3f57–$3fff`), total ROM free `487,879B`, `+0B` linked RAM.
- **Residual items carried to M9:** (1) post-double-failure defeat UI conclusion, (2) bounded exhaustion and heavily occupied valid live-owner configurations, (3) full migration-wide regression acceptance (preserving the known Gauntlet EXP expected failure).
- **Revised player-facing latency acceptance (M8e added before M9):** Owner playtesting confirmed that remaining latency during empty-PC manual saves (`65f` internal), quick saves, Battle Tower/Factory opponent starts, and facility battle transitions is still noticeably slower than the near-instantaneous pre-migration ROM. M8d-3 does **not** close storage/facility performance acceptance; M8e-1 (player-facing latency profiling across full save/quick-save/facility-transition boundaries, original ROM comparison, transaction/CRC/copy/empty-PC/incremental-validation/architectural analysis), M8e-2 (targeted storage and facility latency optimisation aiming toward `5–10f` empty-PC/scoped saves and PC-independent scoped commits without weakening recovery/parity/rollback guarantees or changing save format/memory without explicit approval), and M8e-3 (consolidated latency verification and owner playtesting) are scheduled prior to M9.

## M8e-1 — Player-facing storage and facility latency audit

Profiling-only audit (`tools/profile_storage_latency.py`, CGB double speed `rKEY1` bit 7 = 1, active interrupts, locked RTC, 3 repeats; zero production changes, ROM byte-identical at `5dc566f96c6bc2f497b042c33ae9db383a204f805495ed55dffd491de88f1976`):

- **Original pre-migration ROM (`c543b0a3a`, SHA-256 `190ba582...`) vs migrated (`5dc566f9...`):**
  - `SaveGameData`: `4f` (`699,036` cyc, PC-independent) vs `65f` (`9.22M` cyc, empty PC, `13.2×`) / `114f` (`16.15M` cyc, full PC, `23.0×`).
  - `SaveOptions`: `0f` (`788` cyc) vs `58f` (`8.18M` cyc, empty) / `107f` (`15.17M` cyc, full).
  - `CopyBTTrainer_FromBT_OT_TowBT_OTTemp` (every Tower/Factory opponent start before battle transition), `ResetBattleTowerTrainersSRAM`, `BattleFactory_SaveTeam`, `BattleTowerAction_SetByteToQuickSaveChallenge`: all `<1f` original vs `58–68f` empty / `107–125f` full migrated (`+1.0s` to `+2.1s` visible freeze).
- **Exact exclusive/inclusive bottleneck breakdown:**
  - Empty-PC scoped save (`58f` / `8.29M` cyc): 4× full-image `StorageCRC32` (`4.76M` cyc = `33.9f`, `57.4%`), 3× 6,222B cross-bank SRAM copy/compare (`1.66M` cyc = `11.8f`, `20.1%`), 6× `StorageCheckReferences` (`1.02M` cyc = `7.2f`, `12.3%`), 2× `StorageCheckOwnerPayload` (`524K` cyc = `3.7f`, `6.3%`), actual capture `3.9K–85.8K` cyc (`0.03–0.61f`).
  - Full-PC `+49f` penalty (`58f → 107f`, `65f → 114f`): `StorageSelectCommittedImage` unconditionally re-scans all 320 PC records via `StorageScanPool` × 2 (`6.36M` cyc = `+45.3f`: `3.05M` per-record CRC32, `1.60M` copy/XOR parity, `1.50M` `PackedPC_ValidateStaged`, `215K` `StorageCheckStagedPCIdentities`) plus `StorageCheckReferences` full delta (`+613K` cyc = `+4.4f`).
- **Ranked optimisation path & architectural approval gate:**
  - Without architectural refinement (Opts A1–A5: session-verified source + dedupe `StorageCheckReferences` + remove redundant draft readback CRC32 + unrolled copy), saves drop to `~21–24f` scoped / `~28–32f` manual (PC-independent, zero format change), leaving `~20.6f` of irreducible 2× full-image CRC32 + 2× 6,222B copy overhead.
  - With **ping-pong A/B commits** (Option B1: defer eager mirror while preserving A/B rollback, zero format change) + **incremental GF(2) CRC32** (Option B2a: exact IEEE 802.3 CRC32 over modified spans, zero format change) + **session-verified source** (16B WRAM5, cold boot still runs full scan/parity recovery) + **chunked `StorageSaveBody`**: projected **`~4–6f`** facility/options scoped saves and **`~7–10f`** manual/quick saves (empty AND full PC), restoring near-original responsiveness with zero save-format change. Requires explicit supervisor & owner approval before M8e-2.

## M8e-2a — Storage-kernel optimisations and M8e-2b/2c designs

Implemented A2 (`01cf644d2`), A3 (`8fd41c1eb`), and A4 (`2013025f1`) with eager mirroring and zero-trust source validation intact (`18d41aef5261e4d040f396a46dd03110512348a1699dfd7a6101e18428818b3e`, `487,765` B ROM free, `212` B ROM0 free / `169` B contiguous, `+0` linked RAM; 317/317 `test_storage_images.py` + `test_m8b2.py` + `test_smoke.py` passed; gameplay `27 / 9 / 9 / 191`):

- **A1 deferred:** Skipping mid-session source/PC-pool validation cannot detect silent SRAM payload/PC corruption with an unchanged header without explicitly approving an in-session trust boundary (cold boot still runs full validation). Remaining PC occupancy dependence (`+49f` on full PC) is directly caused by re-running `StorageScanPool` × 2 (`6.36M` cyc) in `StorageSelectCommittedImage`.
- **A2/A3/A4 measured savings:** Empty-PC unchanged save `65f → 46f` (`-19f`; player `73f → 52f`), empty-PC scoped `58f → 42f` (`-16f`), full-PC unchanged `114f → 95f` (`-19f`; player `128f → 106f`), full-PC scoped `107f → 90f` (`-17f`), cold load `48f → 42f` (empty) / `103f → 98f` (full), live Tower/Factory opponent save `67f → 49f` (empty) / `122f → 104f` (full).
- **M8e-2b Design (Incremental GF(2) CRC32):** IEEE 802.3 reflected CRC-32 (`$EDB88320`, init/final `$FFFFFFFF`, fixed body `$182E` = 6,190B) is affine over `GF(2)`. For any modified span `[o, o+k)`, $\text{CRC32}(M_{\text{new}}) = \text{CRC32}(M_{\text{old}}) \oplus \text{CRC32}_{\text{raw}}(\Delta_{[o, o+k)}) \cdot Z^{6190-(o+k)}$, where `Z^tail` is applied via 13 precomputed power-of-2 `32×32` GF(2) matrices (`~1.6 KiB` ROMX, or `~256B` ROMX squaring, `0B` extra RAM). Overlapping spans and repeated writes compose linearly (`(a^b)^(b^c)=a^c`). Header (`$00..$1F`) stays protected by `StorageCRC16` + `StorageCheckUncommittedHeader`. Verified via host-side oracle (`zlib.crc32` + `StorageCRC32`) over random images, boundaries, overlaps, and all production save types.
- **M8e-2c Design (Ping-Pong A/B + PC Reference Safety):**
  - `StorageBuildAllocationMap` ALREADY computes `STORAGE_ALLOCATION = A ∪ B ∪ Working`, so `StorageReserveCOWEntry` never reclaims records referenced by either retained generation `G` or `G+1`.
  - Worst-case 2-generation demand on the 348-slot pool (320 visible + 28 slack): editing `K` Pokémon in a full 320-slot PC pins `320 + K` slots across `G ∪ (G+1)`. Because `StorageReserveCOWEntry` enforces `free > MIN_MONDB_SLACK` per transaction, `G ∪ (G+1)` never exceeds `348 - MIN_MONDB_SLACK`. When a subsequent save overwrites `G` with `G+2`, `G`'s `K` old records are immediately freed; if `free <= MIN_MONDB_SLACK` after a heavy PC-edit commit, a single bounded auto-mirror/compaction restores full 28-slot slack.
  - Each retained generation keeps its own independent 47-byte pool parities and pool CRCs, and its COW records remain immutable while retained, preserving single-record erasure recovery for both `G` and `G+1`.
  - Required M8e-2c updates: skip `StorageMirrorAdmittedImage` in `StorageCommitDraft` (call `StorageBuildAdmittedAllocationMap(3)` for `A ∪ B ∪ Working`); order `StorageSelectCommittedImage` to compare generations before running both envelope CRC32s (avoiding 2nd envelope CRC32 on healthy ping-pong A/B); keep `StorageProdLoad` from eagerly mirroring healthy ping-pong pairs unless repairing corruption. No architectural blocker exists.

## M8e-2b — Session verification, incremental GF(2) CRC32, and refined M8e-2c ping-pong design

Implemented A1 (`5e9432a48`) and incremental GF(2) CRC32 (`af08674c1`) with eager mirroring retained (`1b7e2ebde908c621c2c2252b734f7e6b6a84e634b6f39b3c4967a36c18795837`, `485,467` B ROM free, `212` B ROM0 free / `169` B contiguous, `+16B` WRAM5 = exact allowance, `+0B` WRAM0/HRAM/SRAM):

- **A1 + Incremental CRC32 results:** Full-PC unchanged save `95f → 43f` (player `106f → 48f`), full-PC `SaveOptions` `90f → 31f` (empty `42f → 28f`), live Tower/Factory opponent save `104f → 39f` full / `49f → 36f` empty, Tower quick-save/quit `105f → 41f` full (`_total_quicksave_quit` `240f → 168f`). PC-occupancy dependence dropped from `+48f` to `+3f`. Assembly `StorageCRC32DraftSpanXor` matched `zlib.crc32` and `StorageCRC32` bit-for-bit (`test_m8e2b.py`); corrupted Image A payload is caught before overwriting Image B, and corrupted PC records are never legitimised and are COW-repaired via XOR parity on cold load.
- **Refined M8e-2c Ping-Pong Design (4-root physical demand & bounded auto-mirror):**
  - During a live session with ping-pong A/B, up to 4 roots can exist: Newest committed `G`, Previous committed `G-1`, Working `W`, and in-progress Draft `D`. Because `D` is copied from `G` and captures `W` (never allocating new slots itself — COW slots are allocated only during live PC edits into `W`), `D ⊆ G ∪ W`, so distinct physical slots across all 4 roots are bounded by `|G ∪ (G-1) ∪ W|`.
  - In a full 320-slot PC (`348` physical slots = `320` visible + `28` spare; *[historical M8e-2b design note originally drafted with `MIN_MONDB_SLACK = 4` / auto-mirror `<= 8`; actual implemented production thresholds in M8e-2c–M8e-2e are `MIN_MONDB_SLACK = 10` and auto-mirror `free <= 14`]*): `StorageReserveCOWEntry` checks `free > MIN_MONDB_SLACK` over `STORAGE_ALLOCATION = A ∪ B ∪ W` (`StorageBuildAdmittedAllocationMap(3)`, NOT `StorageBuildMirroredAllocationMap`!).
  - **Bounded auto-mirror policy:** Triggered **post-commit** inside `StorageCommitDraft` ONLY when `free_slots <= MIN_MONDB_SLACK + 4` (`<= 14` free slots remaining across `G ∪ (G+1)`). When triggered, `StorageCommitDraft` runs `StorageMirrorAdmittedImage` (`+12.3f`, rare — only after `>= 14` PC edits in a single full-PC save cycle!), replacing `G` with an identical copy of `G+1` and restoring all `28` spare slots atomically (recoverable if interrupted because `G+1` is already committed!).
  - For all ordinary saves and all facility/options saves (which never allocate PC records), auto-mirror NEVER triggers (`0%` frequency), eliminating the `12.3f` eager mirror AND enabling ping-pong `StorageSelectCommittedImage` (newest-first generation ordering without comparing 6,222B). No architectural blocker remains.

## M8e-2c — Ping-pong A/B save architecture

Implemented Gap 2A independent capture write verification (`4b27c21cb`), newest-first header selection & alternating A/B session state (`6c500e93c`), and alternating A/B ping-pong commits + bounded auto-mirror + ping-pong cold load (`a7b8490e2`, `185bce93f0c0823e0eb8d7810f552d4d4cc2f22b258d3a64e7c481afcde333c6`, `484,996` B ROM free, `+0B` ROM0, `+0B` additional RAM):

- **Measured ping-pong results (M8e-1 → M8e-2c):** Empty/full `SaveOptions` `58f/107f → 17f/22f` (`3.4×–4.9×` faster); empty/full unchanged manual save `65f/114f → 29f/34f` (player `73f/128f → 32f/38f`); live Tower/Factory opponent save `67f/122f → 24f/29f`; Tower defeat `74f/129f → 33f/39f`; Tower quick-save/quit `68f/125f → 26f/31f`; cold load `48f/75f/103f → 24f/52f/80f`.
- **4-root allocation & auto-mirror:** `MIN_MONDB_SLACK = 10` (28 spare slots across 348 physical slots). `StorageCommitDraft` builds `StorageBuildAdmittedAllocationMap(3)` (`A ∪ B ∪ W`) and triggers atomic post-commit auto-mirror only when `free <= MIN_MONDB_SLACK + 4` (`<= 14` free slots, verified in `test_m8e2c.py` via 15 edits on a 320-slot PC). `323/323` storage/oracle/ping-pong/facility/smoke tests and `27 / 9 / 9 / 191` gameplay benchmarks pass cleanly.
- **Remaining latency breakdown (`17f` empty `SaveOptions`, `24f` empty opponent save, `29f` empty manual save):** `~8.5f` source `StorageCheckEnvelope` (6,190B CRC32), `~3.7f` `StorageCopySelectedToDraft` (6,222B copy), `~2.5f` `StorageCheckOwnerPayload` + `StorageBuildAdmittedAllocationMap(3)`, plus `~8.5f` draft body CRC32 on manual `StorageProdSaveFull`. Reaching `4–6f` scoped / `7–10f` manual would require either (a) skipping full source `StorageCheckEnvelope` on warm sessions (trust-boundary decision for supervisor/owner) or (b) incremental CRC32 for `SaveBody` + faster unrolled copy.

## M8e-2d — Integrated production storage verification and M8e-2e design

Verified production ping-pong A/B recovery end-to-end on `johtofrontier.gbc` (`569ba5c4a29e8bcf205f4e8f6ad649b0263fbcc2a58fa06a1efe432ce7168e0d`, `484,853` B ROM free, `212` B ROM0 free / `169` B contiguous, `+0B` linked RAM) and `johtofrontier_movedev.gbc`:

- **Production vs standalone `STORAGE_FIXED_SECTION` audit:** Standalone `tests/storage/storage.gbc` (303 tests) guards out incremental GF(2) CRC32 (`StorageCRC32DraftSpanXor`), session state (`wStorageSession*` / `StorageSelectSessionFast`), `StorageCheckUncommittedHeader`, ping-pong `StorageCommitDraft`, bounded auto-mirror, and `StorageReclaimPingPongSlack`, retaining eager mirroring. All production-specific ping-pong paths are now directly verified by `tests/emulator/test_m8e2d.py` (6/6 passed with genuine cold boots from 32 KiB SRAM) alongside `test_m8e2c.py` (4/4), `test_m8e2b.py` (2/2), `test_m8b2.py` (13/13), `test_smoke.py` (1/1), `test_m6c.py` (7/7 movedev), and `test_m5d2c.py` (30/30 movedev) = **63/63 production/movedev + 303/303 standalone passed**.
- **Correctness fixes (`d54124b30`):**
  1. `StorageReclaimPingPongSlack`: mirrors already-committed `G` onto `G-1` (never committing unsaved working state `W`), rebuilds `STORAGE_ALLOCATION = G ∪ W`, and restores full 18-edit pre-ping-pong unsaved capacity on the 320-mon → 13-edit → commit (`free = 15 > 14`) → 18-edit pressure sequence.
  2. `StorageProdLoad.selected` fallback to `.restore_mirror` and `StorageCommitDraft` fallback to `.mirror_now` when peer has a valid 32B committed header but corrupt PC directory.
  3. `StorageSessionInvalidate` on `StorageSelectSessionFast.fallback`.
- **Facility anti-scumming audit:** Normal power cuts retain identical M8b-3 recovery guarantees (atomic `$a5` publication, zero hybrid state). Only post-commit SRAM corruption of `G` can trigger the owner-approved Option B 1-generation fallback (`G → G-1`), which rolls back party, bag, and Tower/Factory state atomically (no hybrid state or item duplication; defeated challenges forfeit on re-entry unless `G-1` was `SAVED_AND_LEFT`).
- **M8e-2e Performance Design (measured breakdown via `profile_storage_latency.py --mode breakdown`, design only — NOT implemented):**
  - **Measured baseline:** Empty/full `SaveOptions` `17f/22f` (`2.53M/3.23M` cyc); empty/full `SaveTowerFactory` `21f/25f` (`3.09M/3.65M` cyc; live `24f/29f–30f`); empty/full unchanged `SaveFull` `29f/34f` (`4.21M/4.92M` cyc); full 1-mon edit `79f` (`11.24M` cyc).
  - **Candidate A — Faster full `StorageCRC32Update` (currently `192` cyc/byte, `1,190K` cyc = `8.47f` per 6,190B pass, `2.38M` cyc on manual save, `5.43M` cyc on 1-mon edit):** Existing `StorageCRC32Table` is already a page-aligned 4×256 split-byte table (`1,024B` ROMX); a 16-entry nibble table (`~260` cyc/byte) is slower. 50% of the loop (`96` cyc/byte) is 6 WRAM5 `ld [a16]` accesses for `c1..c3`. Keeping `c0=B, c1=C` in registers + 16× unrolling drops cost to **`152` cyc/byte** (`-248K` cyc = **`-1.76f` per full pass**, `-3.5f` on manual save, `-1.1M` cyc on 1-mon edit; `+~220B` ROMX, `0B` ROM0/RAM, zero `di`). Optionally saving/restoring 2 verified non-ISR HRAM scratch bytes for `c2, c3` (`ldh` 12 cyc vs `ld` 16 cyc) reaches **`136` cyc/byte** (`-347K` cyc = **`-2.47f` per pass**).
  - **Candidate D — Eliminate redundant `StorageCheckReferences` calls (currently 5 calls = `811,580` cyc = `5.78f` on full PC, `121,500` cyc empty):** Reusing the just-validated `STORAGE_BITMAP` in `StorageBuildAdmittedAllocationMap` and `StorageCheckReusablePools` when `G+1` and `G` share an identical PC directory eliminates 3–4 of 5 calls (**`-500K` to `-650K` cyc = `-3.6f` to `-4.6f` on full PC**, collapsing the remaining `+5f` PC-occupancy gap to `<1f`!; `~80B` ROMX, `0B` ROM0/RAM).
  - **Candidate B — 8× unrolled `StorageCopySelectedToDraft` (currently `521,240` cyc = `3.71f`):** Unrolling `.read` and `.flush` 8× (`REPT 8`, same pattern as `StorageCompareImages`) saves **`-173K` cyc (`-1.23f`)** on every save (`~110B` ROMX, `0B` ROM0/RAM).
  - **Candidate C — Incremental CRC32 for manual `SaveBody`:** **Rejected** — `SaveBody` modifies `~5,800 / 6,190` bytes (`94%`), so incremental XOR hashes `~11,600` bytes (~2× slower than full `StorageCRC32`). Candidate A strictly dominates it.
  - **Candidate E — Owner validation & capture (`StorageCheckOwnerPayload` `261K` cyc = `1.86f`, `StorageSaveBody` `671K` cyc = `4.78f`):** `StorageCheckOwnerPayload` is required before commit; minor loop unrolling in `StorageCaptureWorking` / `StorageSaveBody` saves `~100K–150K` cyc (`~0.8–1.1f`) on manual saves (`~120B` ROMX, `0B` RAM).
  - **Candidate F — Full-PC 1-mon edit (`79f` / `11.24M` cyc):** Profile revealed `StorageScanPool` ran **twice** (`6.36M` cyc = `45.3f`) because Pool 0 was full (`174/174`), causing the new COW record to allocate in Pool 1 (mutating both pool bitmaps). Candidate A cuts `StorageScanPool` per-record `StorageCRC32Update` (`3.05M` cyc) by `21–29%` (`-640K` to `-880K` cyc = `-4.5f` to `-6.3f`).
  - **Recommended M8e-2e order:** 1. Candidate D (eliminates `+4.5f` full-PC gap on ALL saves), 2. Candidate A (cuts `-1.8f` to `-2.5f` per full CRC32 across all saves, cold loads, and PC edits), 3. Candidate B (`-1.2f` on all saves), 4. Candidate E (`-1.0f` on manual saves).
  - **Architectural floor without skipping source `StorageCheckEnvelope`:** Combined M8e-2e projections reach `~11–13f` empty/full `SaveOptions`, `~14–16f` empty/full `SaveTowerFactory`, `~20–22f` empty/full unchanged `SaveFull`, and `~62–66f` full-PC 1-mon edit. Reaching `4–6f` scoped / `7–10f` manual is blocked solely by the mandatory full source `StorageCheckEnvelope` (`8.5f` current / `~6.0f` after Candidate A) + `StorageCopySelectedToDraft` (`3.7f` / `~2.5f`), which remains retained under the current approved trust boundary.

## M8e-2e — Targeted storage performance optimisation

Implemented Candidates D (`84b29bc30`), A (`4ec9eea7c`), B (`f580714b2`), and E (`99a637303`) independently in exact approved order (`3798b5daba223648ea1d6f4bce50e09a2afadc75bc5bc04a03a0fc631bf72c26`, `483,778` B ROM free / `-1,075B` ROMX, `212` B ROM0 free / `169` B contiguous, `+0B` linked RAM; 66/66 production/movedev + 303/303 standalone tests passed; gameplay `27 / 9 / 9 / 191`):

- **Per-candidate measured progression (empty / full 320 PC, CGB double speed):**
  - M8e-2d baseline: `SaveOptions` `17f/22f` (`2.46M/3.14M`), manual `29f/34f` (`4.12M/4.79M`, player `32f/38f`), full 1-mon edit `79f` (`11.14M`), cold load `24f/80f`.
  - + Candidate D (exact 528B `StorageCompareDirectories` + `StorageBuildCommitAllocationMap` reusing freshly validated `STORAGE_BITMAP`, fallback to full `StorageCheckReferences` on any mismatch): `SaveOptions` `17f/18f` (`-557K` full), manual `29f/30f` (`-557K` full, player `32f/33f`), full 1-mon edit `77f` (`-303K`), PC-occupancy delta `+5f → +1f`.
  - + Candidate A (register-only 16× unrolled `StorageCRC32Update`, `c0=B, c1=C`, `155.9` cyc/B, zero HRAM/DI, verified bit-for-bit vs `zlib.crc32` incl. active VBlank interrupts): `SaveOptions` `15f/16f` (`-224K`), manual `26f/26f` (`-450K`, player `29f/30f`), full 1-mon edit `72f` (`-721K`), cold load `22f/49f/76f`.
  - + Candidate B (8× unrolled `StorageCopySelectedToDraft` 64B chunks, `-196,608` cyc = `-1.40f` per save): `SaveOptions` `14f/15f`, manual `24f/25f` (player `27f/28f`), full 1-mon edit `70f`.
  - + Candidate E (8× unrolled `StorageCaptureGame` & `StorageTransferWorkingSpans` 48B chunks, `-134,956` cyc = `-0.96f` manual, `-66,800` cyc cold load): `SaveOptions` `14f/15f`, manual `23f/24f` (player `26f/27f`), full 1-mon edit `69f`, cold load `22f/49f/76f`.
- **Facility benchmarks (M8e-2d → M8e-2e, 3 repeats):** Live Tower/Factory opponent save `24f/29f–30f → 20f/21f` (isolated `17f/18f`), Factory entry total full PC `168f → 144f` (identical to empty PC), Tower defeat save `33f/39f → 27f/28f`, Tower quick-save/quit `26f/31f → 21f/22f` (`_total_quicksave_quit` full PC `168f → 144f`, identical to empty PC).
- **Remaining architectural floor:** Under the approved trust boundary (mandatory full 6,190B source `StorageCheckEnvelope` at `6.87f` + 6,222B `StorageCopySelectedToDraft` at `2.31f` + `StorageCheckOwnerPayload` at `1.86f`), `14f/15f` `SaveOptions`, `20f/21f` live Tower/Factory opponent saves, and `23f/24f` unchanged manual saves represent the practical register-only floor without relaxing source validation or changing the save format. Ready for M8e-3 consolidated verification and owner playtesting.

## M8e-3 — Consolidated M8 performance verification and owner playtesting preparation

Automated M8e-3 verification completed on unchanged production ROM `johtofrontier.gbc` (SHA-256 `3798b5daba223648ea1d6f4bce50e09a2afadc75bc5bc04a03a0fc631bf72c26`; all 6 RGBDS 0.7.0 builds clean with 0 warnings; ROM free `483,778` B, ROM0 free `212` B / `169` B contiguous, WRAM0 `26` B, WRAMX `8/2/0/0/18/0/0` B, HRAM `0` B, SRAM `134` B). Owner playtesting and final M8 acceptance remain pending explicit owner feedback.

- **End-to-end latency progression (Original pre-migration `c543b0a3a` vs Pre-M8e `M8e-1` vs Current `M8e-3`, CGB double speed, active interrupts):**
  - Unchanged manual save (empty / full 320 PC): `4f` original → `65f / 114f` M8e-1 → **`23f / 24f`** M8e-3 (`~0.39s`, `2.8×–4.8×` faster; player-facing `73f / 128f → 26f / 27f`).
  - `SaveOptions` (empty / full): `<1f` original → `58f / 107f` M8e-1 → **`14f / 15f`** M8e-3 (`~0.24s`, `4.1×–7.1×` faster).
  - Live Tower/Factory opponent save (`CopyBTTrainer` / `BattleFactory_SaveTeam`): `<1f` original → `67f / 122f` M8e-1 → **`20f / 21f`** M8e-3 (`~0.34s`, `3.4×–5.8×` faster; full-PC Factory entry `144f` and Tower quick-save/quit `144f` now match empty PC).
  - Full-PC 1-mon edit (2 pools) / partial 1-pool edit: `159f` M8e-1 → **`69f` / `46f`** M8e-3; heavy 14-edit auto-mirror save **`84f`** (`11f` mirror); pre-allocation slack reclamation **`14f`** (`StorageProdWriteRecord` `19f`).
  - Cold load (empty / partial / full): `48f / 75f / 103f` M8e-1 → **`22f / 49f / 76f`** M8e-3.
  - Gameplay (`27 / 8 / 8 / 199` original → **`27 / 9 / 9 / 191`** M8e-3) and Move Reminder (250 source / 248 offered: `245f` M8d-1 → **`32f`** M8e-3).
- **Accepted trade-offs & remaining limitations:** Option B ping-pong retains `G-1` instead of immediately mirroring `G` (post-commit SRAM corruption of `G` rolls back 1 generation atomically; normal power cuts retain full atomic recovery); warm sessions skip unchanged PC pool scans while retaining full 6,190B source `StorageCheckEnvelope` (`6.87f`) and full cold-boot validation/parity recovery.
- **Verification & M9 carryover:** `67/67` production/movedev storage tests (incl. `04f04903e` gap closures for stale `STORAGE_BITMAP`, corrupt working directory, and interrupted `StorageReclaimPingPongSlack`) + `303/303` standalone eager-mirror kernel tests + `68 passed / 1 xfail (Grand Gauntlet EXP) / 28 skipped (movedev-only) / 1 missing baseline sym` battle/Move Reminder/save-reload tests. Retained for M9: Grand Gauntlet EXP xfail, 2 M8b interactive items, and full migration-wide acceptance.

## M8e-3R — Owner-reported PC save/duplication and battle accuracy defects

Owner playtesting of the M8e-3 ROM (`3798b5daba223648ea1d6f4bce50e09a2afadc75bc5bc04a03a0fc631bf72c26`) uncovered three serious gameplay defects despite all previously passing automated tests. Investigation on the production ROM confirmed each defect, established that none were caused by M8e-2e optimisations (Candidates A/B/D/E) or M8e-2c ping-pong, and identified the exact root causes:

1. **PC withdraw missing `$ff` party terminator (`engine/pc/bills_pc.asm`, earliest affected `7e7f9100b` M3d-4b.2b):**
   - `SetStorageBoxPointer` incremented `wPartyCount` and wrote the withdrawn Pokémon into `wPartySpecies[c - 1]` (overwriting the previous `$ff`), without writing `$ff` to `wPartySpecies[c]`. After any cold load (`StorageLoadGame` zeroes `wPartySpecies[count+1..5]`) or first-time party growth, `wPartySpecies[wPartyCount]` was `0`. `StorageCaptureGame.check_end` strictly rejected the save (`StorageReferenceFailure`), whereas pre-migration saves never validated the terminator.
   - Previous automated tests missed it because they withdrew only after shrinking from a larger party in the same session (leaving a stale `$ff` at `wPartySpecies[new_count]`) or wrote `wPartyEnd` directly.
   - Also fixed unchecked carry on `call ReleaseBoxSlot` in `SwapStorageBoxSlots` (`.empty_party_slot`) so a refused release cannot duplicate a box Pokémon into the party.
2. **Live save abort overwriting live working PC directory (`engine/pc/storage_transactions.asm`, `engine/pc/storage_repair.asm`, earliest affected `7e7f9100b` M3d-4b.2b):**
   - `StorageAbortTransaction` called `StorageRecoverCommitted` → `StorageTransferWorking(restore=1)`, overwriting all 9 working SRAM spans—including Span 0 (`sStorageDirectory` = `sNewBox1..16`)—with the last committed PC directory while leaving `wPartyMons` in WRAM untouched.
   - Any failed save after a withdrawal immediately restored the withdrawn Pokémon into the PC (duplication); any failed save after a deposit immediately erased the deposited Pokémon from the PC (permanent data loss). Subsequent deposit operations rewrote `$ff` to `wPartySpecies[wPartyCount]`, allowing saving to succeed and permanently committing the duplicated Pokémon.
   - Fixed `StorageRecoverCommitted` to mirror `G`, restore only non-PC working spans (Spans 1–8: Mail, Factory, Tower, Link, Crystal, RTC—preserving `test_m8b3_defeat_actual_quicksave_failure_triggers_fallback_and_both_fail_rolls_back`), preserve Span 0 (`sStorageDirectory`), and rebuild `STORAGE_ALLOCATION = A ∪ B ∪ W`. Cold-boot repair (`StorageRepairAndRecover.healthy`) still restores all 9 spans via `StorageRestoreSelectedCommitted`.
3. **Battle move accuracy always displaying `1%` & sure-hit ability live handle bugs (`engine/index/move_live.asm`, `engine/battle/core3.asm`, `engine/battle/effect_commands_far.asm`, `macros/scripts/events.asm`, earliest affected `d74e3bd67`/`a7c1f5c76`/`9aa8eb9d0` M5d-3 activation):**
   - `UpdateMoveData` stored the live move handle in `wCurSpecies` and `wNamedObjectIndex`, then called `GetMoveName` → `DynGetMoveName` → `GetMoveWordName`, which overwrote `wCurSpecies` with the static move ID for `GetName`. `_MoveInfoBox` (`core3.asm`) and `ShowBattleMoveInfo` (`move_info.asm`) then passed that static ID to `move_field_1` (`DynGetMoveField`), which failed with `A = 0` on unbound handle slots. `ConvertPercentages(0)` rounded `0 + 0.5` up to `1%`, and `PerfectAccuracyEffects` failed to match guaranteed-hit moves.
   - Additionally, `SpeciesHasSureHitAbility`, `AI_EnemyMoveAccuracy`, and `surefire_ability` (`_BattleCommand_CheckHit`) called `IsInByteArray` on live species handles and compared raw move bytes instead of resolving live handles (`is_live_in_list`, `live_move_to_static`, `cp_move`).
   - Fixed `DynGetMoveName` to restore `wCurSpecies = [wNamedObjectIndex]`, updated `_MoveInfoBox` to read `[wCurPlayerMove]`, and converted sure-hit ability checks to `is_live_in_list` + `live_move_to_static`/`cp_move`.

All 6 RGBDS 0.7.0 builds pass with 0 warnings (`johtofrontier.gbc` SHA-256 `8c06c5efa16e734906fedf55ed1bea7d69f14ad8d47f76f2866e11b814737e70`, ROM free `483,645` B / `-133B` ROMX, ROM0 free `212` B unchanged, `+0B` linked RAM), all regression suites pass (incl. new `test_m8e3r_pc_conservation.py` 5/5 and `test_m8e3r_accuracy.py` 4/4), and every gameplay/storage/facility benchmark matches M8e-3 frame-for-frame. Final M8 acceptance remains suspended pending supervisor review and renewed owner playtesting.

## M8e-3R2 — Owner-reported follower palette, Pokédex learnset, and recovery verification

Owner playtesting of M8e-3R (`8c06c5efa16e734906fedf55ed1bea7d69f14ad8d47f76f2866e11b814737e70`) confirmed no recurrence of the PC or Battle Tower accuracy defects, but uncovered two additional regressions (black follower Pokémon, blank Pokédex learnset pages), alongside the outstanding M8e-3R recovery verification items:

1. **Follower Pokémon black palette (`engine/overworld/party_follower.asm`, earliest affected `75bfe7d350`, active in production since M3d-4b.3 `717b91c46`):**
   - In `LoadPartyFollower`, `CheckShininess` left `B = HIGH(wPartyMonDVs)` (`$d2`/`$d3`). On static builds, `ld b, 0` zeroed `B` before indexing `MonMenuIconPalToNPCPalTable`, whereas `DynGetIconPalByte` preserved `BC`. Adding `BC` with `B = $d2/$d3` read garbage (`palIndex=$0d` instead of `$06` `PAL_NPC_RED`), producing a dark/black sprite palette. Fixed (`92735c4b9`) by inserting `ld b, 0` before `add hl, bc`.
2. **Blank Pokédex learnset pages & Evolution page (`engine/pokedex/pokedex_moves_page.asm`, `engine/pokedex/pokedex_evolution_page.asm`, earliest affected `8f3e51587` M3b / `717b91c46` M3d-4b.3 / `9a37f21ef` M5b):**
   - `Pokedex_Calc_LvlMovesPtr` indexed `EvosAttacksPointers` directly with a live species handle and called `.SkipEvoBytes`, which terminated on the `$00` high byte of 16-bit evolution target words. `Pokedex_Calc_EggMovesPtr` indexed `EggMovePointers` with a live species handle. `Pokedex_Print_NextLvlMoves` and `Pokedex_Print_Egg_moves` read 1-byte move IDs and called `GetMoveName`.
   - Related-interface audit also discovered 5 direct `EvosAttacksPointers` live-handle lookups in `pokedex_evolution_page.asm` causing evolving species to display `"Does Not Evolve"`.
   - Fixed (`ab1654cfc`) by migrating all species learnset/evolution pointer lookups to `DynGetEvosAttacks`/`DynGetEggMoves`, skipping evolutions via `SkipSpeciesEvolutions`, and resolving 16-bit move words via `GetMoveWordName` (zero move-handle allocation) while restoring `wCurSpecies = [wTempSpecies]`.
3. **Cross-owner Mail preservation on live save abort (`engine/pc/storage_transactions.asm`, `72b22ca92`):**
   - `StorageRecoverCommitted` previously restored working spans 1–8 (`sStorageMail` + Factory/Tower/Link/Crystal/RTC) while preserving Span 0 (`sStorageDirectory`). Because `sStorageMail` is coupled to live `wPartyMons` (held `MAIL` items), rolling back Span 1 on a live save abort could desynchronise live Party Mail. Updated `StorageRecoverCommitted` to start at `StorageWorkingSpans + 14` (`ld b, 7`), preserving both Span 0 (`sStorageDirectory`) and Span 1 (`sStorageMail`) while rolling back Spans 2–8.
4. **Noctowl Hypnosis (`DreamGazePokemon`) history:**
   - Verified in git history (`c543b0a3a` pre-migration baseline and `ae62518d03`) that `DreamGazePokemon` was intentionally empty and `NOCTOWL` was commented out of `KeenEyePokemon`/`ZenFocusPokemon` before migration began. Left untouched.

All 6 RGBDS 0.7.0 builds pass with 0 warnings (`johtofrontier.gbc` SHA-256 `470f1297708502e7c9c83cecd940ea2906d63cb7bc96bf43c95341087d36d0ee`, ROM free `483,753` B / `+108B` ROMX freed vs M8e-3R, ROM0 free `212` B unchanged, `+0B` linked RAM), **560 passed / 1 skipped / 1 xfailed / 0 failed** across all regression and new M8e-3R2 suites, and every gameplay/storage/facility/Move Reminder benchmark matches M8e-3R frame-for-frame. Final M8 acceptance remains suspended pending supervisor review and renewed owner playtesting.

## M9 — Final migration acceptance

Formal M8 approval (including M8e-3R and M8e-3R2 at `565ec5b70`) and owner manual playtesting confirmation were recorded before beginning the M9 final acceptance audit.

### 1. Corrective findings resolved during M9 (`9fda7497b`)

A systematic active-code audit of `DYNAMIC_SPECIES` + `DYNAMIC_MOVES` call sites (`engine/`, `home/`, `maps/`) and end-to-end `movedev` interactive Battle Factory cold-boot testing uncovered six genuine migration defects missed by prior component tests:

1. **`SendOutAbilityPopup` (`engine/abilities/send_out_popup.asm:37`):** Passed live species handle from `GetCurrentMon` to `call IsInByteArray` instead of `is_live_in_list`, breaking Pidgeot Gale Wings (and Prankster) send-out popups whenever handle != static ID.
2. **`TurnEndAbilities.Check` `.raw` branch (`engine/abilities/turn_end_abilities.asm:89`):** Passed live species handle to `call IsInByteArray` instead of `is_live_in_list`, breaking non-silent turn-end abilities (Tenacity / Haxorus, Solar Power HP loss, Recovery, Speed Boost, Harvest).
3. **`DoesPokemonHaveUberImmunity` (`engine/battle/ai/scoring.asm:1492`):** Passed live `wEnemyMonSpecies` handle to `call IsInByteArray` instead of `is_live_in_list` (latent defect for future roster expansion).
4. **`PriorityAbilityPopup` (`engine/battle/effect_commands_far.asm:32-52`):** Passed live species handle `b` to `call IsInByteArray` for `PreemptIronHeadPokemon_Popup` and `PreemptZenHeadbuttPokemon_Popup`, and compared raw/live move handle with `cp ZEN_HEADBUTT` after `cp_move IRON_HEAD`. Fixed by resolving once via `live_move_to_static` + `ret c` and using `is_live_in_list`.
5. **`AI_Smart_KingsShield` (`engine/battle/ai/layers/ai_smart.asm:174-178`):** Compared raw live `wCurEnemyMove` handle with `cp KINGS_SHIELD` after `cp_move PROTECT`, causing AI to encourage instead of discourage consecutive King's Shield. Fixed by resolving once via `live_move_to_static`.
6. **`StorageCheckStaticPayload` (`engine/pc/storage_static_load.asm:37-115`):** Under `DYNAMIC_SPECIES`, palette override keys (`$ba3`), Battle Tower history (`$1699`), Mail species (`.mail`), and Battle Factory snapshots (`.snapshot`) still enforced static `< EGG` / `high == 0` checks, causing cold-boot `StorageProdLoad` to reject valid saves containing extended species (> 253) in those owners. Updated under `IF DEF(DYNAMIC_SPECIES)` to validate via `StorageMemberCheck` (admitting installed extended words on `fixtures`/`movedev` and future expanded rosters while still rejecting uninstalled words on production; `static` and standalone `storage.gbc` builds remain byte-identical).

All six fixes required zero architectural changes, zero additional linked RAM, zero ROM0 growth, and zero save-format changes, while freeing `+35` bytes of ROMX (`483,753 → 483,788` bytes total ROM free).

### 2. Baseline breeding test, facility routes, and Grand Gauntlet EXP

- **Baseline breeding test (`test_m6br.py::test_egg_inherits_every_tm_and_hm_the_species_can_learn_from_a_parent`):** Reproducible prerequisite preparation is `make baseline` (`tools/build_baseline.sh`), which archives and builds the historical M5b static-move comparison baseline (`e2c61bd37`) into git-ignored `build/baseline/` (`johtofrontier.gbc` SHA-256 `64c6d32c566b15f073f53757d8efd1bd62975b821f35970120b8a741e4523a96`, `johtofrontier.sym` `4051082401aadfc12bd7f5fc7c5fe0f4745dd65c63fff27016926aa4bdff5bd6`). Executed and passed on production and `staticmoves`.
- **Battle Factory interactive exchange & Battle Tower defeat/reload (`tests/emulator/test_m9_facilities.py`, 3/3 passed):** Verified real `BattleFactory_Menu` summary screen rendering, exchange cancellation (zero mutation/save), exchange acceptance with exact slot replacement and field/item/PP/original-party preservation, cold-boot reload from cartridge SRAM, `movedev` extended species (`256`) + extended moves (`256`, `4095`) interactive exchange + cold-boot reload, full `Script_FailedBattleTowerChallenge` defeat persistence + `BattleTower1F` re-entry non-resumption, and clean player-facing `PlayerEvents` conclusion after double-failure defeat rollback.
- **Grand Gauntlet EXP expected failure:** `maps/areas/BattlePlaza/asm/BattlePlazaGrandGauntletBattleRoom50.asm` is byte-identical to pre-migration baseline `c543b0a3a`. `FinishGrandGauntlet` clears `wGrandGauntletRun` and calls `GGDungeonBag_Exit` without calling `ApplyExpMode`/`ApplyExpShare` (unlike `GrandGauntletGiveUpPenalty`). Confirmed pre-existing and unrelated to the 16-bit migration; does not affect other facilities or ordinary EXP; retained as a documented known issue.

### 3. Final storage integrity, performance, memory, and compatibility acceptance

- **Storage integrity:** Reconfirmed on both the production ping-pong ROM (`test_m8e2b`–`test_m8e3r2_*`, `test_m8b2`, `test_m9_facilities`, `test_save_reload`, `test_capture_save`: all passing) and the standalone eager-mirror kernel (`tests/storage/storage.gbc`, `test_storage_images.py`: 303/303 passed). Option B ping-pong trade-off (post-commit corruption of newest image `G` falls back atomically to `G-1`; interrupted writes recover `G` atomically), 320 visible PC slots, 348 physical records, `MIN_MONDB_SLACK = 10`, auto-mirror threshold `<= 14`, `A ∪ B ∪ W` allocation safety, and Span 0+1 preservation on live save abort all remain intact.
- **Performance (final ROM `7984f01d...`, CGB double speed, 3 repeats):** Zero regression vs M8e-3R2 across every benchmark (`27 / 9 / 9 / 191` gameplay; `32f` Move Reminder at 250 source moves; `14f/14f/15f` `SaveOptions`; `23f/24f/24f` unchanged manual / `26f/26f/27f` player-facing; `34f/57f/81f` blank-SRAM first save; `46f`/`69f` 1-mon edit; `22f/49f/76f` cold load; `20f/21f` live Tower/Factory opponent save; `144f` Factory entry & quick-save/quit totals; `216f` Tower defeat total; `1–3f` / `4f` / `6f` / `6–9f` Pokédex learnsets).
- **Memory & compatibility:** Total ROM free `483,788` B (`+35B` vs M8e-3R2), ROM0 `212` B (`169` B contiguous `$3f57-$3fff`), WRAM0 `26` B, WRAMX `8/2/0/0/18/0/0` B, HRAM `0` B, SRAM `6/100/14/14` (`134` B). All 7 RGBDS 0.7.0 builds produce zero warnings, 2 MiB ROM (`0x06`), MBC3+RTC+Battery (`0x10`), CGB-only (`0xC0`), 32 KiB SRAM (`0x03`), valid header & global checksums. Automated emulator evidence covers PyBoy (CGB double speed) and owner manual playtesting on their emulator; universal third-party emulator or physical cartridge compatibility is not inferred solely from PyBoy.

### 4. Post-migration future work (separate projects, documented only — not started)

1. **PC expansion feasibility (320 → 340 visible slots):** Separate feasibility and design study under the 32 KiB SRAM constraint and current 348-record physical pool / `MIN_MONDB_SLACK = 10` / ping-pong slack guarantees; feasibility is not assumed.
2. **Advanced save-system performance research:** Separate isolated-branch research targeting aspirational latencies (manual `7–10f`, options `1–5f`, Tower/Factory opponent `4–6f`, full-PC 1-mon edit `20–30f`, full-PC cold load `30–40f`) while preserving the approved migration as a stable baseline.
3. **Pokédex expansion from 253 towards 331 Pokémon:** Retaining the 2 MiB ROM target (`483,815` B ROMX free).
4. **Widening relevant legacy Pokédex and script counters:** Widen 8-bit script counters (e.g., `wScriptVar` Dex caught/seen counts, Critical Capture) before the expanded roster exceeds 255.
5. **New moves, abilities and gameplay content:** Built on top of the validated 512-species / 4095-move engine capacity.
6. **Correction of the pre-existing Grand Gauntlet Floor-50 EXP issue:** Separate non-migration fix to restore `ApplyExpMode`/`ApplyExpShare` in `FinishGrandGauntlet`.

### 5. M9 provisional-review follow-up & final reconciliation (`7b764d8ca`)

1. **Resolved `test_m8c2.py:157` `movedev` discrepancy:** Updated `test_m8c2.py` to verify uninstalled hole `0x0120` (288) on both production and `movedev`, retain `0x0101` (257) as uninstalled on production, and assert `0x0101` succeeds as an installed fixture move on `movedev`. Re-verified: **6/6 passed, 0 failed** on both production (`6c3a3665...`) and `movedev` (`7b70b78a...`).
2. **Confirmed stale-test corrections (`ec104fb56`):**
   - `test_m3d4b2.py`: `StorageProdSaveTowerFactory.body + 16` hooks the exact `jr c, StorageAbortTransaction` after `call StorageCaptureTowerFactoryGroup` under the M8e-2b incremental transaction architecture (matching the original pre-M8e-2b `StorageScopedGroup + 15` capture-failure fault injection). Verified **2/2 passed** on both production and `static`.
   - `test_m5b.py`: Comparing `johtofrontier.gbc` (`DynGetEvosAttacks`, `DynGetEggMoves`, `GetMoveWordName`, live species handles) against `johtofrontier_static.gbc` (`!DEF(DYNAMIC_SPECIES)` + `!DEF(DYNAMIC_MOVES)`: static `EvosAttacksPointers`, `EggMovePointers`, `GetStaticMoveName`) exercises completely separate code paths, so migration defects in dynamic handle resolution or 16-bit move-name lookup cannot be masked. Verified **17 passed, 4 skipped, 0 failed** on both production and `staticmoves`.
3. **Four-owner extended-species cold-load verification (`7b764d8ca`):**
   - Auditing all four persistent owners (Battle Factory snapshots, Mail species, Palette override keys, Battle Tower history) uncovered a seventh defect: `StorageLoadPalettes` (`engine/pc/storage_other_owners.asm:206-220`, called during `StorageProdLoad`) still executed a static-only `< EGG` / `high == 0` preflight loop after `StorageCheckPalettes` had already validated every active key via `StorageMemberCheck`.
   - Demonstrated failure on `68d0f05f...` (`StorageProdSaveFull` succeeded with species `256` in Mail/Palettes/Tower history, cold-boot `StorageProdLoad` rejected it), guarded lines 206–220 with `IF !DEF(DYNAMIC_SPECIES)` (`+27B` ROMX freed to `483,815` B, `+0B` RAM/ROM0, `static` and `storage.gbc` byte-identical), and verified all 4 owners pass genuine cold-boot reload on `7b70b78a...` (`test_m9_facilities.py` **4/4 passed**).
4. **Final checkpoint verification on `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377`:** All 7 RGBDS 0.7.0 builds clean (0 warnings), targeted storage/palette/M8/M9/smoke/debug suites (**159/159 passed, 0 failed** across `test_m9_*`, `test_m8c2` prod+movedev, `test_m3c`, `test_m3d4b2`, `test_m8b2`–`test_m8e3r2_*`, `test_smoke`, `test_harness`, `test_save_reload`, `test_debug_gift_save`), and consolidated benchmarks (`27 / 9 / 9 / 191`, `14f/15f` `SaveOptions`, `23f/24f` manual, `26f/27f` player, `69f` 1-mon edit, `22f/49f/76f` cold load, `20f/21f` live Tower/Factory opponent save) unchanged frame-for-frame. All mandatory M9 acceptance requirements are satisfied with zero unresolved failures.

### 6. Final Supervisor Acceptance & Project Closure (December 11, 2026)

- **Approval:** M9 formally approved at commit `4e10873b1` on branch `codex/16bit-migration` on **December 11, 2026** (local tag `16bit-migration-complete` created at `4e10873b1`).
- **Accepted production ROM SHA-256:** `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (`johtofrontier.sym`: `aa4ea62057f9dae319093142e940b196be4f524b6ce73c2df6b5ec5736c8e564`).
- **Status:** All milestones M0 through M9 are officially accepted. All architectural decisions, storage/recovery guarantees, limitations, performance benchmarks, regression evidence, and owner playtesting results are retained as the closed migration baseline. The six post-migration projects listed in Section 4 remain separate and unstarted.















