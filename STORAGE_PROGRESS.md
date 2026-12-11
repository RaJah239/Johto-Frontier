# Storage project progress

Status: **S0 complete — awaiting supervisor review and approval before S1.** Migration M0–M9 closed.
Accepted baseline: tag `16bit-migration-complete` → `4e10873b1`; closure docs `3cf16473f`; storage docs `7cb88016b`.
Goal: exactly 18 × 20 = 360 visible PC slots and original-like saving responsiveness.
Retain `DYNAMIC_SPECIES` / `DYNAMIC_MOVES` and all comparison builds.
Branch: `research/storage-360` (isolated local research branch created from `7cb88016b`; `codex/16bit-migration` and tag `16bit-migration-complete` preserved untouched).

## Stage checklist
- [x] S0 baseline and feasibility audit (complete; awaiting supervisor approval)
- [ ] S1 comparative design and explicit approval
- [ ] S2 isolated prototype and approval
- [ ] S3 production integration and approval
- [ ] S4 final tests and owner acceptance

## Checkpoint log
| Stage | Commit | ROM SHA-256 | Tests | Performance | Approval |
|---|---|---|---|---|---|
| M9 baseline | `4e10873b1` | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` | Accepted per migration documentation | 27/9/9/191; manual 23/24f; options 14/15f; 1-mon edit 69f | Approved |
| S0 audit | `research/storage-360` (read-only audit; no engine/ROM changes) | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (unchanged); orig `c543b0a3a` `190ba582a96c2bb933e08d0d6a68b01c4a2a87f05a47ca54817bdb06713ae542` | Read-only audit + 3-repeat profiling (`benchmark_storage.py`, `profile_storage_latency.py`, original vs M9 comparison) | Orig vs M9 (empty): `SaveGameData` 4f/5f vs 23f/26f; `SaveOptions` <1f (788 cyc) vs 14f; Tower/Factory `<1f` vs 17–18f; cold load 18f vs 25f (75f full) | Pending supervisor review |

## S0 key findings summary
1. **Baseline & toolchain verified**: `16bit-migration-complete` (`4e10873b1`), closure (`3cf16473f`), ROM SHA-256 (`6c3a3665…`), RGBDS `0.7.0`, Python `3.12.3`, ROM free `483,815 B` (ROM0 `212 B` / `169 B` contiguous), WRAM0 `26 B`, WRAMX `8/2/0/0/18/0/0 B`, HRAM `0 B`, SRAM `6/100/14/14 = 134 B`.
2. **Hard capacity blockers**:
   - **SRAM Pools (Banks 2 & 3)**: 348 × 47 B cannot fit 360 visible slots (−12 records before slack). Lossless repacking using proven repo legal ranges (`MAX_LEVEL=50`, 15 balls + none, Unown 0..25, 9-bit species, 5 wasted bits in byte 29) shrinks payload to **343 bits (43 B without per-record csum → 380 records / +20 slack)** or **351 bits (44 B with 8b CRC → 372 records / +12 slack)**; keeping a 16-bit per-record csum yields **45 B → 364 records (+4 slack, below `MIN_MONDB_SLACK=10`)**.
   - **SRAM Banks 0 & 1**: Expanding `Directory` from 16 to 18 boxes (+66 B/copy) overflows Bank 0 by **60 B** and Bank 1 by **32 B** even before pool growth; 2,296 B of working SRAM duplicates image data (6,888 B across 3 copies).
   - **WRAM2**: `STORAGE_ALLOCATION` (`$d1d2–$d1fd`, 44 B) has only **2 B free** before fixed `org $d200 "Attributes"`, capping a 2-pool bitmap at 46 B (184/pool = 368 total) unless relocated.
3. **Hard latency blockers**:
   - Two full 6,190 B `StorageCRC32` passes consume **55.0% (13.7f)** of an unchanged manual save (`24f`).
   - Scoped saves (`SaveOptions` 15f, `Tower/Factory` 18f) spend **97.6–99.8%** of cycles on monolithic envelope CRC32 (7.0f), 6,222 B draft copy (2.3f), and full-owner/directory re-validation (3.4f) vs `<1f` in original `c543b0a3a`.
   - Any 1-mon PC edit triggers full-pool rescans (`StorageScanPool`: **43.4f** at 320 slots, **~49f** projected at 360 slots).
4. **360-slot code audit**: `bills_pc.asm`, `bills_pc_ui.asm`, `item_effects.asm`, `search_owned.asm`, and `InitializeBoxes` already scale cleanly via `NUM_BOXES`/`MONS_PER_BOX` and 16-bit `BoxSlotToVirtual`. Hardcoded `16`/`174`/`175`/`320` (`cp 64`)/`528`/`22`/`44`/`47` sites are localized to `engine/pc/storage_*.asm`, `packed_codec.asm`, `ram/storage_images.asm`, and `data/pc/default_box_themes.asm` (16 → 18 themes).

## Next gate
- **Stop for supervisor review and approval of S0** before beginning **S1 (Comparative Design)**.
- Preserve pre-existing Grand Gauntlet EXP xfail; unrelated issues remain outside scope.
