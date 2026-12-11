# Johto Frontier — Storage Expansion & Save Latency Plan (S1 Design)

Status: **S1 complete — awaiting supervisor review and explicit design approval before S2.**
Branch: `research/storage-360` (isolated; `16bit-migration-complete` / `4e10873b1` and `codex/16bit-migration` untouched).
Accepted M9 ROM SHA-256: `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (unchanged).

---

## 1. Comparative Architecture Decision Matrix

Four candidates were evaluated against the M9 Control (320 slots, 47 B records, monolithic 6,222 B A/B images) using exact byte ledgers (`tools/s1_storage_model.py`) and measured M9 / pre-migration `c543b0a3a` cycle constants (`tools/benchmark_s1_compare.py`).

| Criterion | M9 Control | Candidate A (Repack + Dedup + Incr Pool) | Candidate B (Split Domains + Repack, Full Pool Scan) | Candidate C (Checkpoint + 2 KiB Delta Journal) | **Candidate D — Hybrid (A + B) [RECOMMENDED]** |
|---|---|---|---|---|---|
| **Visible / Physical PC Slots** | 320 / 348 | **360 / 380** (+20 slack) | **360 / 380** (+20 slack) | **REJECTED** (overflows Bank 0+1 by **987 B** if atomic; or loses atomic compaction with 1 checkpoint) | **360 / 380** (+20 slack; 2× `MIN_MONDB_SLACK=10`) |
| **Record Format & Per-Record Check** | 47 B (16-bit weighted) | **45 B (16-bit CRC16)** | **45 B (16-bit CRC16)** | 45 B (if it fit) | **45 B (16-bit CRC16)** *(D-44 alt: 44 B / CRC8, 372 slots)* |
| **SRAM Bank 0 / 1 / 2 / 3 (of 8,192 B)** | 8,186 / 8,092 / 8,178 / 8,178 (134 B free) | 8,180 / 8,061 / 8,190 / 8,190 (147 B free) | 8,167 / 8,164 / 8,190 / 8,190 (57 B free) | 17,371 / 16,384 in B0+B1 (**−987 B overflow**) | **8,167 / 8,164 / 8,190 / 8,190 (57 B free)** |
| **WRAM / HRAM / ROM0 Delta** | Baseline | **−44 B WRAM2 freed**, 0 WRAM0/5/HRAM/ROM0 | **−44 B WRAM2 freed**, 0 WRAM0/5/HRAM/ROM0 | +WRAM journal cursor | **−44 B WRAM2 freed**, 0 WRAM0/5/HRAM/ROM0 |
| **Estimated ROMX Delta** | Baseline | ~+1.2 KiB (of 483.8 KiB free) | ~+1.8 KiB | ~+3.5 KiB | **~+2.2 KiB** (0.45% of free ROMX) |
| **Manual Save (`SaveGameData`, live, projected)** | 26–27f (meas) | ~11–13f (full src env) / ~7–9f (warm seg) | ~10–12f (full src env) / ~6–8f (warm seg) | N/A (rejected) | **~9–11f (full src env) / ~6–8f (warm seg)** |
| **`SaveOptions` (isolated, projected)** | 14–15f (meas) | ~14–15f (**FAILS ≤2f target**) | **<1f (~0.3f, ~40k cyc)** | N/A (rejected) | **<1f (~0.3f, ~40k cyc)** |
| **Facility Quick Save (isolated, projected)** | 17–18f (meas) | ~17–18f (**FAILS ≤3f target**) | **~2.0–2.5f (~290k cyc)** | N/A (rejected) | **~2.0–2.5f (~290k cyc)** |
| **1-Mon PC Edit Save (360 slots, projected)** | 69f@320 / ~75f@360 | **~11–13f** (O(1) GF(2) pool update) | ~55–62f (**FAILS ≤15f target**) | N/A (rejected) | **~9–12f** (O(1) GF(2) pool update) |
| **Cold Load Empty / Full (live, projected)** | 25f / 74f@320 | ~22f / ~78f@360 | ~18f / ~76f@360 | N/A (rejected) | **~17–19f empty / ~42–48f full@360** (single-pass boot+skip-zero) |
| **Integrity & Recovery** | Full A/B + Pool CRC32 + Parity + 16b rec | Full A/B + Fixed-Slot Pool CRC32 + Parity + 16b rec | Full per-domain A/B + Pool CRC32 + Parity + 16b rec | Fails atomic compaction in 32 KiB | **Full per-domain A/B + Fixed-Slot Pool CRC32 + Parity + 16b rec** |
| **Verdict** | Baseline (cannot fit 360) | **Rejected** (fails `SaveOptions` ≤2f & Facility ≤3f) | **Rejected** (fails 1-mon PC edit ≤15f) | **Rejected** (SRAM overflow or unsafe compaction) | **SELECTED** (only candidate meeting all capacity, safety & latency goals) |

---

## 2. Complete Packed-Record Bit Layouts (43 B, 44 B, 45 B)

All persistent attributes of `savemon_struct` were audited against repository producers/consumers (`packed_codec.asm`, `battle_constants.asm`, `growth_rates.asm`, `pokemon_data_constants.asm`, `item_icons.asm`, `move_mon.asm`, `link.asm`, `bills_pc.asm`).

### Shared 343-Bit Exact Lossless Payload (Bytes `0..42`, bit `343` reserved = `0`)
| Bit Range | Width | Field | Encoding & Proven Repo Range |
|---|---:|---|---|
| `0..8` | 9 | `Species` | `species - 1` (`0..511` ↔ `1..512`); `0` rejected on encode; `512` exact |
| `9` | 1 | `Egg` | `0` = normal, `1` = egg (`SAVEMON_ALTSPECIES` reconstructed on decode: `EGG` if 1 else `LOW(species)`) |
| `10..17` | 8 | `HeldItem` | Raw 8-bit item ID (`0..255`) |
| `18..65` | 48 | `Moves[0..3]` | 4 × 12-bit (`0..4095`; `0` = empty slot; `$fff` max) |
| `66..81` | 16 | `OT_ID` | Raw 16-bit (`0..65535`) |
| `82..102` | 21 | `EXP` | `0..2,097,151` (covers `MAX_LEVEL=50` Slow `156,250` by 13.4× AND Lv 100 Slow `1,250,000` by 1.68×) |
| `103..150` | 48 | `EVs[0..5]` | 6 × 8-bit (`0..255`; covers `MAX_EV=252` with no loss) |
| `151..155` | 5 | `CaughtBall` | 5-bit ball table index (`0` = unset, `1..15` = all 15 `CaughtBallTiles` balls, `16..31` = 16 reserved future balls) |
| `156..160` | 5 | `UnownForm` | `0..31` (covers all 26 Unown forms `0..25` + 6 reserved; 0 for non-Unown) |
| `161..176` | 16 | `DVs` | Raw 16-bit (`0..65535`, 4 × 4-bit) |
| `177..184` | 8 | `PP_Ups` | Raw 8-bit (`4 × 2-bit`) |
| `185..192` | 8 | `Happiness` | Raw 8-bit (`0..255` / egg cycles) |
| `193..200` | 8 | `Pokerus` | Raw 8-bit (4b strain + 4b days) |
| `201..216` | 16 | `CaughtData` | Raw 16-bit (2b time + 6b level + 1b gender + 7b location) |
| `217..223` | 7 | `Level` | `0..127` (covers `MAX_LEVEL=50`, eggs, and future Lv 100) |
| `224..293` | 70 | `Nickname` | 10 × 7-bit exact existing reversible alphabet (`$00, $50, $7f, $80-$c5, $c9-$ff`) |
| `294..342` | 49 | `OT_Name` | 7 × 7-bit exact existing reversible alphabet |
| `343` | 1 | `Reserved` | Must be `0` (verified on decode) |

### Format Comparison (Verified on 503 Boundary & Worst-Case Records in `tools/s1_storage_model.py`)
- **45-byte format (360 bits) — SELECTED**: `343b payload + 1b reserved(0) + 16-bit CRC16-CCITT (bytes 43..44)`.
  - Retains **full 16-bit per-record corruption detection** (`1/65,536` false accept, guaranteed detection of all single/double/odd-bit errors and all burst errors ≤ 16 bits) on single-record PC reads without scanning the pool.
  - Fits `182 + 182 = 364` records in Banks 2+3 plus `16` overflow records (`720 B`) in reclaimed Bank 0/1 space = **380 physical records (360 visible + 20 slack)**.
- **44-byte format (352 bits) — Fallback (`Option D-44`)**: `343b payload + 1b reserved(0) + 8-bit CRC8 (byte 43)`.
  - Fits `186 + 186 = 372` records purely in Banks 2+3 (`360 + 12` slack, no Bank 0/1 overflow pool), but weakens per-record single-read check from 16-bit to 8-bit (`1/256` false accept) and tightens COW slack to 12.
- **43-byte format (344 bits) — Rejected**: `343b payload + 1b reserved(0)`, **0-bit per-record check**.
  - Fits `190 + 190 = 380` records purely in Banks 2+3, but loses all single-read corruption detection (cannot detect bit flips on `StorageProdReadRecord` without scanning the whole pool).

*Note on arbitrary raw EXP/Ball bytes*: No gameplay producer can exceed Lv 100 EXP (`1,250,000 < 2,097,151`) or produce non-ball `CaughtBall` values (`LoadStatsScreenCaughtBall` maps any non-ball ID to `POKE_BALL`). Synthetic unit tests (`test_m3d2.py`) that fuzz raw byte 8 (`$ff`) or raw byte 17 must be updated to use legal ranges (`0..2,097,151` and ball table indices) or tested explicitly for range rejection.

---

## 3. Exact Proposed SRAM Bank Maps (Candidate D — 45 B Records, 380 Physical Slots)

Total SRAM: **32,711 / 32,768 B** (`57 B` free across 4 banks; zero MBC3/SRAM size change).

| Bank | Region | Start–End | Bytes | Purpose & Atomicity Role |
|---|---|---|---:|---|
| **SRAM 0** | `Scratch` | `$a000–$a5ff` | 1,536 | Unchanged fixed 16B-aligned GDMA graphics scratch |
| **SRAM 0** | `sCoreImageB` | `$a600–$bb04` | 5,381 | Domain 3 (Core) Image B: 32B hdr + 2,934B Game + 4B RNG + 354B Pal + 18B Cursors + 261B Stash + 594B Dir18 + 769B Mail + 220B Hall + 96B Link + 9B Crystal + 90B Parity |
| **SRAM 0** | `sOptImageA` | `$bb05–$bb24` | 32 | Domain 1 (Options+RTC) Image A: 16B hdr + 7B Options + 2B Options5 + 6B RTC + 1B EpochLo |
| **SRAM 0** | `sOptImageB` | `$bb25–$bb44` | 32 | Domain 1 (Options+RTC) Image B |
| **SRAM 0** | `sTFImageB` | `$bb45–$bed8` | 916 | Domain 2 (Tower/Factory) Image B: 20B hdr + 428B Team + 428B Offers + 12B Controls + 20B Tower + 4B RNG + 4B CoreEpoch |
| **SRAM 0** | `sPool0OverflowB0` | `$bed9–$bfe6` | 270 | Pool 0 overflow slots `183..188` (`6 × 45 B`), addressed via `bank=0, entry=183..188` |
| **SRAM 0** | Free | `$bfe7–$bfff` | **25** | Unused headroom |
| **SRAM 1** | `sCoreImageA` | `$a000–$b504` | 5,381 | Domain 3 (Core) Image A |
| **SRAM 1** | `sTFImageA` | `$b505–$b898` | 916 | Domain 2 (Tower/Factory) Image A |
| **SRAM 1** | `sStorageDirectory` | `$b899–$baea` | 594 | Live working PC directory (`18 × 33 B newbox`: 20B Entries + 3B Banks + 9B Name + 1B Theme) |
| **SRAM 1** | `sStorageMail` | `$baeb–$bdeb` | 769 | Live working Mail (`sPartyMail` + `sMailboxCount` + `sMailboxes`) |
| **SRAM 1** | `sStorageRTC` | `$bdec–$bdf1` | 6 | Live working RTC flags + `sFakeRTC` |
| **SRAM 1** | `sStorageAllocMap` | `$bdf2–$be21` | 48 | Working COW allocation bitmap (25 B Pool 0 `1..198` + 23 B Pool 1 `1..182`); valid iff WRAM5 `STORAGE_ALLOCATION_STATUS` bit 7 = 1 |
| **SRAM 1** | `sPool0OverflowB1` | `$be22–$bfe3` | 450 | Pool 0 overflow slots `189..198` (`10 × 45 B`), addressed via `bank=0, entry=189..198` |
| **SRAM 1** | Free | `$bfe4–$bfff` | **28** | Unused headroom |
| **SRAM 2** | `sStoragePool2` | `$a000–$bffd` | 8,190 | Pool 0 main slots `1..182` (`182 × 45 B`) |
| **SRAM 2** | Free | `$bffe–$bfff` | **2** | Unused |
| **SRAM 3** | `sStoragePool3` | `$a000–$bffd` | 8,190 | Pool 1 main slots `1..182` (`182 × 45 B`) |
| **SRAM 3** | Free | `$bffe–$bfff` | **2** | Unused |

**Why Pool 0 overflow needs ZERO directory bit growth**: `newbox.Entries` is 8-bit (`1..255`), and `newbox.Banks` is 1 bit/slot (`0` = Pool 0, `1` = Pool 1). Mapping `bank=0, entry=1..182` → SRAM 2, `bank=0, entry=183..188` → SRAM 0 `$bed9`, `bank=0, entry=189..198` → SRAM 1 `$be22`, and `bank=1, entry=1..182` → SRAM 3 addresses all **380 physical records** with the exact existing 33 B/box `newbox` structure!

---

## 4. Exact Proposed WRAM Allocation Maps (Resolving the Bitmap Blocker)

1. **`STORAGE_ALLOCATION` (persistent 48 B COW bitmap — 25 B Pool 0 + 23 B Pool 1)**:
   - **Moved from WRAM2 (`$d1d2–$d1fd`, 44 B) to disposable working SRAM Bank 1 (`sStorageAllocMap`, `$bdf2–$be21`, 48 B)**.
   - **Ownership & safety proof**: `STORAGE_ALLOCATION` is accessed *exclusively* inside `StorageBracket` (which always selects WRAM5 and opens SRAM; no ISR, battle routine, or overworld routine ever touches SRAM or `STORAGE_ALLOCATION`). Its validity gate `STORAGE_ALLOCATION_STATUS` remains in WRAM5 (`$d560`), which `ClearWRAM` zeros on every boot/reset so stale SRAM bits are never trusted before rebuild.
   - **Bonus**: **Frees 44 B of WRAM2** (`$d1d2–$d1fd` → 46 B contiguous WRAM2 free) and eliminates every `rSVBK` WRAM5↔WRAM2 switch in `StorageMergeAllocationBitmap` and `StorageCountPoolFree`.
2. **`STORAGE_BITMAP` (transient 48 B per-image reference bitmap in WRAM5 `$d4a5–$d560`, 188 B reused padding)**:
   - `$d4a5–$d4e4` (`64 B`): `STORAGE_STAGE` (shifted down 2 B using unused `$d4a5–$d4a6`; stays strictly within page `$d4xx` so `inc e`/`inc l` single-page optimizations remain valid!).
   - `$d4e5–$d511` (`45 B`): `STORAGE_PARITY` (shrunk from 47 B to 45 B).
   - `$d512–$d541` (`48 B`): `STORAGE_BITMAP` (25 B Pool 0 + 23 B Pool 1 = 380 slots; **+4 B gained without moving a single byte at `$d542–$d560`**!).
   - `$d542–$d560` (`31 B`): `STORAGE_CRC` + all existing scalar variables unchanged.
3. **Domain session metadata (`Storage Session Verification`, WRAM5 `$d7dd–$d7f5`)**:
   - Currently uses 16 B (`$d7dd–$d7ec`); adding active bank/generation caches for Domains 1 & 2 uses 6 B of the existing WRAM5 free bytes (`$dff7–$dfff`, 9 B free) — **zero WRAM0, WRAM1, WRAM3, WRAM4, WRAM6, WRAM7, HRAM, or ROM0 growth**.

---

## 5. Storage Ownership, Working SRAM Classification & Slack Derivation

### Classification of the 2,296 B of M9 Working SRAM
| Working Region | M9 Bytes | Classification | Candidate D Disposition |
|---|---:|---|---|
| `sStorageDirectory` | 528 → 594 | **Essential live working copy** (player edits boxes unsaved; soft-reset must not persist) | Retained in Bank 1 (`594 B` for 18 boxes) |
| `sStorageMail` | 769 | **Essential live working copy** (`mail.asm` & `link.asm` mutate unsaved; live abort preserves) | Retained in Bank 1 (`769 B`) |
| `sStorageRTC` | 6 | **Essential live working copy** (clock/day flags update live before save) | Retained in Bank 1 (`6 B`) |
| `sStorageTeam` + `sStorageOffers` + `sStorageFactoryControls` | 868 | **Redundant 3rd copy** (written & immediately committed on Factory entry/exchange) | **Deduplicated**: Factory reads directly from active `sTFImageA/B` and stages edits into inactive `sTFImageB/A` (**saves 868 B**) |
| `sStorageTower` | 20 | **Redundant 3rd copy** (committed immediately via Tower hooks) | **Deduplicated**: lives in active `sTFImageA/B` (**saves 20 B**) |
| `sStorageLink` | 96 | **Redundant 3rd copy** (updated & committed immediately via `StorageProdSaveLink`) | **Deduplicated**: read from active `sCoreImageA/B`, staged into inactive draft (**saves 96 B**) |
| `sStorageCrystal` | 9 | **Redundant 3rd copy** (already lives in WRAM `wCrystalData`) | **Deduplicated**: captured directly from WRAM (**saves 9 B**) |
| `sStorageStack` (`sStackTop`) | 2 | **Legacy unused** (written once in `save.asm:200`, never read) | **Removed** (**saves 2 B**) |

Total reclaimed from redundant working copies: **995 B**, resolving both Bank 0/1 overflow and funding the 16-record (`720 B`) Pool 0 overflow with `53 B` left over across Banks 0+1!

### Minimum Transaction Slack Derivation (`MIN_MONDB_SLACK = 10` preserved)
- Worst-case live physical references under A/B ping-pong:
  - Full PC (`360` visible slots in `G`), plus `k` distinct overwritten slots in unsaved working `W`, plus `m` distinct slots retained by `G-1` before mirroring.
  - Because `StorageReclaimPingPongSlack` mirrors `G → G-1` (freeing all `G-1 \ G` exclusive slots without committing `W`) whenever free slots fall below threshold, the steady-state worst case with `360` visible slots is `360` committed (`G`) + `k` unsaved COW edits (`W \ G`).
  - Keeping `MIN_MONDB_SLACK = 10` (unchanged!) with **380 physical records** provides **20 spare slots** (`10` usable unsaved COW edits at 100% full 360/360 PC before a save is requested, plus `10` reserved safety slack; auto-mirror trigger at `<= 14` free slots preserved).

---

## 6. Independent Save Domain Protocol & Cross-Domain Consistency (Candidate D)

| Domain | A/B Size | Header & Checks | Independent Commit | Cross-Domain Binding |
|---|---:|---|---|---|
| **D1: Options + RTC** | 32 B × 2 | 16 B hdr (`"JF2O"`, gen32, CRC32, CRC16, `$5a`, `$a5`) | `SaveOptions`, `SaveClock` — writes inactive 32 B slot, CRC32(16 B), flip `$a5` | `EpochLo` byte bound to D3 `CoreEpoch` (no pointers into PC/Party/Mail) |
| **D2: Tower / Factory** | 916 B × 2 | 20 B hdr (`"JF2F"`, gen32, `CoreEpoch32`, CRC32, CRC16, `$5a`, `$a5`) | `CopyBTTrainer`, `ResetBT`, `QuickSave`, `Factory` — writes inactive 916 B slot, validates Tower/Factory owners, CRC32(896 B), flip `$a5` | Carries `CoreEpoch32`; if `D2.CoreEpoch != D3.CoreEpoch` on cold load (e.g. power cut during New Game), D2 is ignored/cleared cleanly |
| **D3: Core + Dir + Mail + Parity** | 5,381 B × 2 | 32 B hdr (`"JF2C"`, fmt `2,0`, gen32, `CoreEpoch32`, Body CRC32, Pool0/1 CRC32, CRC16, `$5a`, `$a5`) | `SaveGameData`, `SaveHall`, `SaveTrade`, `SavePalettes`, `SaveLink`, `SaveInventory` | Authoritative `CoreEpoch32`; full manual save commits D3 (and D1 if dirty). Tower reward / Factory exit updates D2 first, then D3; on cold load, D3's `CoreEpoch` + `sBattleTowerChallengeState` resolves any mid-boundary cut deterministically |

- **Generation rollover**: Same 32-bit modular signed-difference comparison (`StorageCompareGenerations`) as M9.
- **Single-domain corruption**: Each domain has its own independent A/B pair. Corrupting `sOptImageA` recovers `sOptImageB` without touching Core or Tower/Factory; corrupting `sTFImageA` recovers `sTFImageB`; corrupting `sCoreImageA` recovers `sCoreImageB` (plus single-record XOR parity recovery in Pools 0/1).
- **Cold-load validation**: Cold boot (`TryLoadSaveData` preview) admits D1 (`32 B`) + D3 header/envelope (`5,349 B`, skipping pool scan during title preview if deferred to `TryLoadSaveFile`, or scanning once and caching session proof across `TryLoadSaveData → TryLoadSaveFile` so full PC is NEVER scanned twice!).

---

## 7. Incremental Verification & Equivalence Proof

1. **Fixed-Slot GF(2) Pool CRC32 + XOR Parity (PC Pools 0 & 1)**:
   - Logical vector `V_p[1..M_p]` of `M_p × 45 B` (`M_0 = 198`, `M_1 = 182`), where `V_p[i] = rec_i` if slot `i` is marked in the image's bitmap, else `0^45`.
   - **Algebraic proof**: Standard CRC32 (`init=$FFFFFFFF`, `xorout=$FFFFFFFF`) over fixed length `L = M_p * 45` satisfies `CRC32(V ^ Δ) = CRC32(V) ^ CRC32_0(Δ)`. For a single changed slot `i` (`old_rec → new_rec`), `Δ` is nonzero only at `[i*45 .. i*45+44]`, so `CRC32_0(Δ) = ShiftZeros(CRC32_0(old_rec ^ new_rec), (M_p - 1 - i) * 45)` using the **existing `StorageCRC32ShiftZeros` GF(2) matrices**.
   - **Order sensitivity**: Swapping two occupied slots `i ≠ j` shifts their contributions by `(j - i) * 45` zero bytes, producing a distinct 32-bit CRC32 (`tools/s1_storage_model.py` verified 200 random ops bit-exact + swap detection + single-erasure recovery).
   - **Safety**: Never updates an unverified pool; only runs when `STORAGE_TX_PC_VALID` proves the source image was validated in-session, and still runs `PackedPC_ValidateStaged` + `StorageCheckStagedPCIdentities` on every newly added slot!
2. **Core Body CRC32 Optimization (Eliminating Redundant Passes)**:
   - **Stream-CRC on write**: Compute draft body CRC32 *while* streaming `Game` (2,934 B) and modified working spans into the draft bank, or update from source body CRC32 via `StorageCRC32DraftSpanXor` (already proven in M8e-2d!).
   - **Cold-load double-scan elimination**: Cache the validated session proof from `TryLoadSaveData` (title preview) so pressing Continue (`TryLoadSaveFile`) does not re-scan all 360 PC records a second time (cutting cold-boot total nearly in half!).

---

## 8. Measured vs Projected Performance Comparison (CGB Double Speed = 140,448 cyc/f)

All **Measured** numbers are 3-repeat deterministic runs from `tools/benchmark_s1_compare.py` (zero variance across all 3 repeats). All **Candidate D** numbers are **model projections** (not ROM measurements) calibrated to M9's measured `156 cyc/B` CRC32 and `52 cyc/B` cross-bank copy rates.

| Operation | Orig `c543b0a3a` (Measured, 0/160/320) | M9 Prod (Measured, 0/160/320) | S1 Target | **Candidate D Projected (0 / 360)** |
|---|---|---|---|---|
| `SaveGameData` (isolated unchanged) | `4f / 4f / 4f` (`699k cyc`) | `23f / 24f / 24f` (`3.33–3.44M`) | ≤10f (live) | **~8–9f** (full src env) / **~5–6f** (warm seg) |
| `SaveGameData` (live Start menu, IRQs) | `5f / 5f / 5f` (`784k cyc`) | `26f / 27f / 27f` (`3.74–3.86M`) | **≤10f** | **~9–11f** (full src env) / **~6–7f** (warm seg) |
| `SavedTheGame` (player-facing incl. text/SFX) | `64f / 64f / 64f` (`8.99M`) | `85f / 85f / 85f` (`11.94M`) | **≤69f** | **~68–70f** (full src env) / **~65–66f** (warm seg) |
| `SaveOptions` (isolated) | `0f / 0f / 0f` (`788 cyc`) | `14f / 14f / 15f` (`2.03–2.15M`) | **≤2f** | **<1f (`~0.3f`, ~40k cyc)** |
| Facility quick saves (`CopyBT`/`ResetBT`/`QuickSave`) | `0f` (`296–16.6k cyc`) | `17f–18f` (`2.43–2.60M`) | **≤3f** | **~2.0–2.5f (`~290k cyc`)** |
| 1-Mon PC edit save (isolated) | `4f / 4f / 4f` (`699k cyc`) | `24f / 46f / 69f` (`3.39–9.79M`) | **≤15f** | **~9–11f** (full src env) / **~6–8f** (warm seg) |
| `TryLoadSaveData` (live cold preview) | `0f / 0f / 0f` (`3.1k cyc`) | `14f / 34f / 58f` (`2.02–8.20M`) | — | **~1f** (D1 + D3 header/envelope preview) or **~9f** |
| `TryLoadSaveFile` (live cold full load) | `18f / 21f / 25f` (`2.55–3.55M`) | `25f / 48f / 74f` (`3.60–10.50M`) | **≤20f empty** | **~17–19f empty / ~42–48f full (360)** |

*Supervisor decision note on manual save*: Preserving **full 5,349 B source-envelope CRC32** on every warm-session manual save adds `~5.9f` (`835k cyc`), putting live `SaveGameData` at `~9–11f` (`SavedTheGame` `~68–70f`). With a **warm-session header + dirty-span check** (relying on the existing warm-session trust boundary while still running full source-envelope CRC32 on cold boot/recovery/session-invalid), live `SaveGameData` reaches **`~6–7f` (`SavedTheGame` `~65–66f`, within 1–2 frames of original `c543b0a3a`!)**. S2 will measure both and default to full source-envelope verification unless the supervisor approves the warm-session fast path.

---

## 9. Save Compatibility Assessment (M9 Schema v1 → Schema v2)

- **Hard SRAM constraint**: A full 320-slot M9 v1 save occupies `320 × 47 B = 15,040 B` across Banks 2 & 3. Repacking to `320 × 45 B = 14,400 B` in place overwrites earlier v1 records (`45*i` overlaps `47*i`), and 32 KiB SRAM cannot hold both copies simultaneously. Therefore, **rollback-to-v1-safe in-place migration is physically impossible in 32 KiB SRAM**.
- **Two honest options for supervisor decision**:
  1. **Option M1 — Clean-Start Schema v2 (Recommended default)**: Format version `2,0` (`"JF2C"`). `StorageCheckSupportedHeaders` explicitly detects M9 v1 (`"JF16"`, `1,0`) and returns unsupported (`A=5`) without mutating or erasing SRAM. Zero risk of half-migrated saves; zero extra ROMX complexity.
  2. **Option M2 — Crash-Resumable Forward-Only v1→v2 Migrator** (~1.5 KiB ROMX): Preflights full v1 save + all 320 records for v2 range legality (`EXP < 2^21`, legal `CaughtBall`); requires explicit player confirmation; writes a 64 B atomic per-record undo/cursor journal in Bank 1 scratch and repacks Pools 0/1 forward (`i = 0..173`) so any power cut resumes cleanly to v2 on next boot (cannot roll back to v1 once started).

---

## 10. Identified Blockers & Unresolved Risks

1. **Bank 0/1 tightness (25 B / 28 B free in Candidate D)**: Tight but exact; any future persistent owner growth would require either switching to `Option D-44` (+736 B free across B0/B1) or trimming `Pool 0 Overflow` from 16 to 12 records (+180 B free, still 376 slots = +16 slack).
2. **Pool 0 split across 3 SRAM banks** (`1..182` in Bank 2, `183..188` in Bank 0, `189..198` in Bank 1): Adds a 15-instruction bank/address dispatch helper in `StoragePoolRecordPointer`; must be thoroughly fault-injected at all bank boundaries (`182↔183`, `188↔189`, `198`).
3. **Factory direct-read refactor**: `factory.asm` currently reads fixed symbols `sBattleFactoryTeam`/`sBattleFactoryOffers`; under Candidate D, it must read via the active `sTFImageA/B` pointer (a clean banked helper, zero gameplay behavior change, must preserve all M9 facility tests).
4. **Full source-envelope vs warm-session manual save**: At `5,349 B`, full source-envelope CRC32 alone costs `~5.9f`, placing live `SaveGameData` right at the `~9–11f` boundary of the `≤10f` target.

---

## 11. Proposed S2 Implementation Sub-Milestones (Isolated Prototype Only)

1. **S2a — Standalone 45-byte Codec Prototype**: Implement `PackedPC45_Encode/Decode/ValidateStaged` with 16-bit CRC16 in isolated `tests/storage/`, prove 100% round-trip and error rejection against `tools/s1_storage_model.py` oracle.
2. **S2b — Fixed-Slot GF(2) Pool CRC32 + 380-Slot Overflow Pool**: Implement `StoragePoolRecordPointer` (Bank 2/0/1 + Bank 3), `sStorageAllocMap` in SRAM 1, 48 B `STORAGE_BITMAP` in WRAM5, and O(1) incremental Pool CRC32/parity; prove bit-exactness and single-erasure recovery at 380 slots.
3. **S2c — 3-Domain A/B Transaction Kernel**: Implement Domains D1 (Options+RTC), D2 (Tower+Factory), D3 (Core) in isolated `tests/storage/storage.gbc`; run full power-cut fault injection at every publication/invalidation boundary and single-domain corruption recovery.
4. **S2d — Prototype Emulator Benchmarks**: Measure real Z80/SM83 cycle counts on isolated prototype ROM for all operations at 0, 180, 320, and 360 occupancy; submit S2 report for supervisor approval before S3 production integration.

---

## 12. Required Correctness, Recovery & Regression Tests (S2–S4)

- **Codec**: All boundary values (species 1/253/255/256/511/512; moves 0/1/255/256/4095; EXP 0/156,250/1,250,000/2,097,151; all 15 balls + 0 + reserved; Unown 0..25; Lv 1/50/100/127; Eggs; 17-char max-density names), single/multi-bit corruption detection, range rejection.
- **380-Slot Pool & Overflow Boundaries**: Deposit/withdraw/swap/edit across slots `182/183/188/189/198` (Pool 0) and `182` (Pool 1); Box 16 → 17 → 18 wraparound; Box 18 Slot 20; full 360/360 refusal; sustained COW edits + `StorageReclaimPingPongSlack` conservation proof.
- **Fault Injection & Cold Boots**: Power cuts before/during/after every D1/D2/D3 invalidation, body write, pool write, and `$a5` commit flip; fresh cold boots with zero retained WRAM; single-domain corruption (corrupt D1A, D2A, D3A independently); cross-domain epoch mismatch recovery; single-record erasure recovery in Bank 2, Bank 3, AND Bank 0/1 overflow slots.
- **Regression Matrix**: Retain all 7 build configurations, M8e-3R/R2, M9 facilities, `test_storage_images.py`, `make test`, `make test-regression` (preserving existing Grand Gauntlet EXP xfail), `make test-migration`, `make test-moves`, `make test-movedev`, `make benchmark` (27/9/9/191).
