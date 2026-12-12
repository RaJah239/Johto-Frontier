# Johto Frontier — Storage Expansion & Save Latency Plan (S1 / S1-R / S2a / S2b)

Status: **S3 authorised and in progress (2026-12-12).** S2g accepted; final saving targets remain unmet. Complete integration/recovery and independent review before requesting S4 approval. See the authoritative S3 section in `STORAGE_PROGRESS.md`.
Accepted S2g checkpoint: `0d6f7d832` (documentation `7453ff057`).
S3 internal checkpoints: capture boundary `58cf74bb6`, Game owners `9a194bf43`, TF/reward recovery `0038384fb`, Factory owners `0fdbe7703`. These are isolated fixture results, not S3 acceptance. Actual reward-script transaction ordering and live/GUI integration remain required; see the authoritative progress section.
Latest internal work adds palette/Hall owners and scoped Core saves that preserve unsaved PC/mail and their witness; 175 S3 fixture tests pass. Core extras and actual full-game caller wiring remain in progress. No S3 acceptance or S4 authorisation is implied.
Current checkpoint adds opaque Core extras and fixes independently reproduced late-write legitimisation in D1 options/D3 headers, using intended-byte checksums and existing stack space. 242 S3 and 168 V2 tests pass; actual coordinator/UI integration remains unfinished. See progress for measured integrity cost, memory and resume tasks.
Latest owner checkpoint adds D1 options/clock admission and capture/load with schema refusal, semantic fallback and PC-state preservation; 277 S3 tests pass. Measured owner saves remain sub-frame (0.273–0.275f). Actual full-game caller wiring and S3 acceptance remain open.
Branch: `research/storage-360` (isolated; `16bit-migration-complete` / `4e10873b1` and `codex/16bit-migration` untouched).
Accepted M9 ROM SHA-256: `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (unchanged).
Supervisor decisions locked in S1-R/S2a/S2b: **Candidate D (45 B / 16-bit CRC16 / 380 slots / 3 A/B domains)**; **M1 Clean-Start Schema v2** (explicit v1 refusal `A=5`, no in-place migrator); **comprehensive source-envelope verification retained as production default**; reclaimed 44 B WRAM2 reserved until integrated verification; future S2g/S5 optimizations include table-driven CRC32 investigation, fused write+CRC32, and eliminating redundant copies of freshly written spans.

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

## 3. Exact Final Address-Level SRAM Bank Maps (Candidate D — Verified in S1-R)

S1-R source audit of `factory_menu.asm` and `battle_tower.asm` proved that `sStorageFactoryControls` (12 B) and `sStorageTower` (20 B) are mutated live by UI/script code before commits and **must be retained as live working copies**. Moving `sStorageTower` (20 B) to Bank 0 and keeping `sStorageFactoryControls` (12 B) in Bank 1 retains all **380 physical records** with **25 B free** across 32,768 B SRAM (`32,743 / 32,768 B`; verified by `tools/s1r_verify_architecture.py`).

| Bank | Region | Start–End | Bytes | Purpose & Atomicity Role |
|---|---|---|---:|---|
| **SRAM 0** | `Scratch` | `$a000–$a5ff` | 1,536 | Unchanged fixed 16B-aligned GDMA graphics scratch (`assert @ <= $a600`) |
| **SRAM 0** | `sCoreImageB` | `$a600–$bb04` | 5,381 | Domain 3 (Core) Image B: 32B hdr + 2,934B Game + 4B RNG + 354B Pal + 18B Cursors + 261B Stash + **594B Dir18** + 769B Mail + 220B Hall + 96B Link + 9B Crystal + 90B Parity |
| **SRAM 0** | `sOptImageA` | `$bb05–$bb24` | 32 | Domain 1 (Options+RTC) Image A: 16B hdr + 7B Options + 2B Options5 + 6B RTC + 1B EpochLo |
| **SRAM 0** | `sOptImageB` | `$bb25–$bb44` | 32 | Domain 1 (Options+RTC) Image B |
| **SRAM 0** | `sTFImageB` | `$bb45–$bed8` | 916 | Domain 2 (Tower/Factory) Image B: 20B hdr + 428B Team + 428B Offers + 12B Controls + 20B Tower + 4B RNG + 4B CoreEpoch |
| **SRAM 0** | `sStorageTower` | `$bed9–$beec` | 20 | **Retained live working Tower state** (`battle_tower.asm` writes before commit) |
| **SRAM 0** | `sPool0OverflowB0` | `$beed–$bffa` | 270 | Pool 0 overflow slots `183..188` (`6 × 45 B`), addressed via `bank=0, entry=183..188` |
| **SRAM 0** | Free | `$bffb–$bfff` | **5** | Unused headroom |
| **SRAM 1** | `sCoreImageA` | `$a000–$b504` | 5,381 | Domain 3 (Core) Image A (includes **594 B Dir18**) |
| **SRAM 1** | `sTFImageA` | `$b505–$b898` | 916 | Domain 2 (Tower/Factory) Image A |
| **SRAM 1** | `sStorageDirectory` | `$b899–$baea` | 594 | Live working PC directory (**18 × 33 B `newbox`**) |
| **SRAM 1** | `sStorageMail` | `$baeb–$bdeb` | 769 | Live working Mail (`sPartyMail` + `sMailboxCount` + `sMailboxes`) |
| **SRAM 1** | `sStorageFactoryControls` | `$bdec–$bdf7` | 12 | **Retained live working Factory UI controls** (`factory_menu.asm` mutates live) |
| **SRAM 1** | `sStorageRTC` | `$bdf8–$bdfd` | 6 | Live working RTC flags + `sFakeRTC` |
| **SRAM 1** | `sStorageAllocMap` | `$bdfe–$be2d` | 48 | Reconstructible COW allocation cache (25 B Pool 0 `1..198` + 23 B Pool 1 `1..182`) |
| **SRAM 1** | `sPool0OverflowB1` | `$be2e–$bfef` | 450 | Pool 0 overflow slots `189..198` (`10 × 45 B`), addressed via `bank=0, entry=189..198` |
| **SRAM 1** | Free | `$bff0–$bfff` | **16** | Unused headroom |
| **SRAM 2** | `sStoragePool2` | `$a000–$bffd` | 8,190 | Pool 0 main slots `1..182` (`182 × 45 B`) |
| **SRAM 2** | Free | `$bffe–$bfff` | **2** | Unused |
| **SRAM 3** | `sStoragePool3` | `$a000–$bffd` | 8,190 | Pool 1 main slots `1..182` (`182 × 45 B`) |
| **SRAM 3** | Free | `$bffe–$bfff` | **2** | Unused |

**Address uniqueness & overflow translation (`StoragePoolRecordPointer`)**:
- `pool == 0` (`bank bit = 0`):
  - `entry ∈ [1, 182]` → SRAM Bank 2, `$a000 + (entry - 1) × 45` (`$a000..$bfd0..$bffd`)
  - `entry ∈ [183, 188]` → SRAM Bank 0, `$beed + (entry - 183) × 45` (`$beed..$bfce..$bffa`)
  - `entry ∈ [189, 198]` → SRAM Bank 1, `$be2e + (entry - 189) × 45` (`$be2e..$bfc3..$bfef`)
  - `entry == 0` or `entry >= 199` → rejected (`StorageReferenceFailure`, carry set).
- `pool == 1` (`bank bit = 1`):
  - `entry ∈ [1, 182]` → SRAM Bank 3, `$a000 + (entry - 1) × 45` (`$a000..$bfd0..$bffd`)
  - `entry == 0` or `entry >= 183` → rejected (`StorageReferenceFailure`, carry set).
- All 380 physical slots map to strictly disjoint `(sram_bank, address..address+44)` ranges. `StoragePoolRecordPointer` selects the target SRAM bank and restores `[STORAGE_SOURCE]` / `[STORAGE_TARGET]` on return. Every overflow slot is covered by Pool 0's fixed-slot CRC32 (`M_0 = 198`) and 45 B XOR parity (`Parity0`).
- **Distinction between 18-box expansion and overflow addressing**: Expanding `NUM_BOXES` from 16 to 18 adds `+66 B` per directory copy (`528 → 594 B`, included in `sCoreImageA`, `sCoreImageB`, and `sStorageDirectory` above = `+198 B` total). Addressing overflow entries `183..198` requires **0 additional bits per slot** because `newbox.Entries` is already 8-bit (`1..255`).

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

## 5. Storage Ownership, Working SRAM Proof & Unequal-Pool Slack Resolution (S1-R)

### Classification & Reclamation Proof for M9 Working SRAM (2,296 B)
| Working Region | M9 Bytes | Authoritative Source & Live Writers | Candidate D Disposition |
|---|---:|---|---|
| `sStorageDirectory` | 528 → 594 | Live PC edits (`bills_pc.asm`, `storage_cow.asm`, `storage_edits.asm`); soft-reset must discard unsaved edits | **Retained** in Bank 1 (`594 B` for 18 boxes) |
| `sStorageMail` | 769 | Live Mail edits (`mail.asm`, `link.asm`); live abort preserves working Mail | **Retained** in Bank 1 (`769 B`) |
| `sStorageFactoryControls` | 12 | Live UI cursor/phase/slot mutations (`factory_menu.asm:44–461`) on every button press before commit | **Retained** in Bank 1 (`12 B`) — S1-R audit proved it cannot be removed |
| `sStorageTower` | 20 | `battle_tower.asm` writes level group, flags, reward, beaten count before `StorageProdSaveTowerFactory`/`Reward` | **Retained** in Bank 0 (`20 B`) — S1-R audit proved zero churn to `battle_tower.asm` |
| `sStorageRTC` | 6 | Live clock/day-count flags (`StorageBootClockFlags` merges across loads) | **Retained** in Bank 1 (`6 B`) |
| `sBattleFactoryTeam` + `sBattleFactoryOffers` | 856 | Written ONLY in `factory.asm:106,115` immediately before `StorageProdSaveTowerFactory`; read ONLY in `factory.asm` | **Reclaimed (−856 B)**: `factory.asm` reads active `sTFImageA/B` via `StorageGetActiveTFBase` and stages writes into inactive `sTFImageB/A` |
| `sStorageLink` | 96 | Mutated ONLY in `link_record.asm` / `core.asm:8256–8277`, immediately followed by `StorageProdSaveLink` | **Reclaimed (−96 B)**: reads active `sCoreImage`, stages update into inactive Core draft |
| `sStorageCrystal` | 9 | `wCrystalData` already lives in WRAM (`save.asm:260–271`); `sGSBallFlag` read once in `battle_tower.asm:456` | **Reclaimed (−9 B)**: captured directly from WRAM; `sGSBallFlag` read from active Core image |
| `sStorageStack` (`sStackTop`) | 2 | Written once in `save.asm:200`; zero readers anywhere in repo | **Reclaimed (−2 B)**: removed |

Total safely reclaimed: **963 B** (net of keeping `sStorageFactoryControls` 12 B and `sStorageTower` 20 B).

### Unequal-Pool (`198` vs `182`) Slack & Zero-Deadlock Proof (S1-R)
- **Why 180/180 or 178/182 distribution NEVER deadlocks Pool 1**:
  1. **COW allocation is 100% pool-agnostic**: `StorageReserveCOWEntry` scans the union bitmap `sStorageAllocMap` across Pool 0 (`1..198`) and Pool 1 (`1..182`) and allocates the first unreferenced physical record in *either* pool, updating the visible slot's `(Entries, Banks)` pointer atomically.
  2. **Per-pool erasure recovery does not require free slots**: Pool 0 (`Parity0`) and Pool 1 (`Parity1`) each have independent 45 B XOR parity and 32-bit CRC32; reconstructing an erased slot in a 182/182 full Pool 1 uses only the other 181 records + `Parity1`.
  3. **Worst-case slack invariant (`MIN_MONDB_SLACK = 10` preserved)**:
     - Total physical = `380`, max visible = `360`, total reserve = `20`.
     - If `G != G-1` (ping-pong) causes `free <= MIN_MONDB_SLACK`, `StorageReclaimPingPongSlack` mirrors `G → G-1` (never committing `W`) to release all `G-1 \ G` exclusive slots.
     - At `360/360` full PC (even with Pool 1 saturated at `182/182` = `0` free in Pool 1), a player can perform **10 consecutive unsaved COW edits** (all automatically served from Pool 0's 20 spare slots) while preserving `MIN_MONDB_SLACK = 10`; the 11th unsaved edit cleanly requests a save, and saving + auto-mirror (`<= 14` threshold) restores all 20 spare slots.
  4. **Verified adversarially** (`tools/s1r_verify_architecture.py`): Pool 1 saturated to `182/182` + 5,000 random edits/swaps/releases/deposits/saves/aborts at 355–360 occupancy → **0 deadlocks, 0 overwrites of `G ∪ G-1 ∪ W`, 0 duplicate refs**.

### Allocation Bitmap (`sStorageAllocMap`) Correctness & Performance
- **Reconstructible cache, never authoritative**: `sStorageAllocMap` (`$bdfe–$be2d`, 48 B in SRAM Bank 1) is valid **only** when WRAM5 `STORAGE_ALLOCATION_STATUS` (`$d560`) has bit 7 set. `ClearWRAM` clears `$d560` on every boot/reset; any abort, repair, or load clears `$d560` and rebuilds `sStorageAllocMap` from scratch from validated `G ∪ G-1 ∪ W` directories. A corrupted `sStorageAllocMap` is never persisted and cannot corrupt any committed image's directory or CRC.
- **Performance**: Eliminates every `rSVBK` WRAM5↔WRAM2 switch during `StorageMergeAllocationBitmap` and `StorageCountPoolFree` (~15–20% faster than M9's WRAM2 bitmap), and **frees 44 B of WRAM2** (`$d1d2–$d1fd`). Fully compatible with dynamic species/move handle tables (both run outside ISRs; no ISR touches SRAM or WRAM5 scratch).

---

## 6. Independent Save Domain Protocol, Caller Audit & Epoch-Gated 2PC (S1-R)

### Complete Save Caller Audit (`engine/` & `home/`)
| Caller | File | Domain(s) Modified | Protocol |
|---|---|---|---|
| `StorageProdSaveOptions` | `engine/menus/save.asm:170` | **D1** (Options+RTC) | Single-domain A/B commit (`32 B`, `<1f`) |
| `StorageProdSaveClock` | `engine/pc/storage_production.asm:286` | **D1** (Options+RTC) | Single-domain A/B commit (`32 B`, `<1f`) |
| `StorageProdSaveTowerFactory` | `battle_tower.asm:236,279,317,406`, `factory.asm:112` | **D2** (Tower/Factory) | Single-domain A/B commit (`916 B`, `~2–2.5f`), keeps `D2.CoreEpoch == D3.CoreEpoch` |
| `StorageProdSaveTowerFactoryOptions` | `battle_tower.asm:386` | **D2** then **D1** | Commit D2 (`916 B`), then D1 (`32 B`); independent, no shared items/mons |
| `StorageProdSaveTowerReward` | `battle_tower.asm:326` | **D2** (reward state) + **D3** (Inventory + `wBattlePoints`) | **Epoch-Gated 2PC**: (1) Commit `D2'` with `CoreEpoch = E+1, RECEIVED_REWARD`; (2) Commit `D3'` with `CoreEpoch = E+1, new Bag/BP`. Cold boot selects max valid `D2` with `D2.CoreEpoch <= D3.CoreEpoch` → **0 reward loss, 0 reward duplication** on any power cut! |
| `StorageProdSaveFull` | `engine/menus/save.asm:163` | **D3** (Core) + **D1** (if dirty) | Full D3 A/B commit (`CoreEpoch` unchanged or `+1` on New Game) |
| `StorageProdSaveHall` | `engine/menus/save.asm:73` | **D3** (Core + Hall) | Full D3 A/B commit |
| `StorageProdSaveTrade` | `engine/menus/save.asm:40` | **D3** (Party + Mail) | Scoped D3 A/B commit |
| `StorageProdSavePalettes` | `mon_palette_editor.asm:1185` | **D3** (Palettes) | Scoped D3 A/B commit (incremental body CRC32) |
| `StorageProdSaveLink` | `engine/battle/core.asm:8265` | **D3** (Link) | Scoped D3 A/B commit (incremental body CRC32) |
| `StorageProdSaveInventory` | `engine/pc/storage_production.asm:288` | **D3** (Bag + Stash + Cursors) | Scoped D3 A/B commit |

- **New Game (`StorageProdNewGame`)**: Increments `CoreEpoch = prev_epoch + 1` on first authorized save; any leftover `D2` with old `CoreEpoch < D3.CoreEpoch` is ignored on cold load.
- **Generation rollover**: 32-bit modular signed-difference (`StorageCompareGenerations`) verified across `$FFFFFFFE → $FFFFFFFF → $00000000 → $00000001`.
- **Single-domain corruption**: Each domain has an independent A/B pair (`D1A/B`, `D2A/B`, `D3A/B`); corrupting one slot in any domain cleanly recovers its peer without disturbing the other two domains.

---

## 7. Incremental Verification & Warm-Session Safety Assessment (S1-R)

### Extended GF(2) Pool CRC32 & Parity (Verified over 2,000 Ops)
- Verified across **both** Pool 0 (`198` slots incl. overflow `183..188` Bank 0 & `189..198` Bank 1) and Pool 1 (`182` slots Bank 3): bit-exact equivalence, order-sensitivity, multi-dirty commits, rollback, and overflow-slot erasure reconstruction (`tools/s1r_verify_architecture.py`).
- **Explicit safety boundary**: Algebraic equivalence proves `CRC32_incr(V') == CRC32_full(V')` *assuming untouched SRAM slots did not silently flip since cold load*. It does NOT detect a silent bit-flip in an untouched slot during the live session (that is caught on cold load or single-record read via the 16-bit per-record CRC16!).

### Honest Warm-Session Fast Verification Assessment (Section 10)
Fault-injection comparison (`tools/s1r_verify_architecture.py` Test 4D) proved a concrete, non-zero integrity difference between Full and Warm source-envelope verification:
- **Fault scenario**: Active committed Core `G` (`sCoreImageA`) suffers a silent SRAM bit-flip during an active session while fallback `G-1` (`sCoreImageB`) is healthy; player then executes a manual save.
  - **Full source-envelope CRC32 (`5,349 B`)**: Detects the flip in `G` *before* invalidating `G-1`, aborts safely, and preserves healthy `G-1` for recovery.
  - **Warm-session fast path (skipping source-envelope CRC32)**: Fails to detect the flip in `G`; (a) if the flip is in a copied span (`Hall` 220 B or `Link` 96 B), copying it into `G-1` and sealing a fresh CRC32 **legitimizes preexisting corruption**; (b) even if `Hall`+`Link` are verified separately, invalidating `G-1` while `G` is already corrupt exposes a power-cut window where neither `G` nor `G-1` is recoverable.
- **Conclusion & Safer Optimization Strategy (No Weakened Integrity)**:
  1. **Default policy = Full source-envelope verification retained** (100% corruption detection preserved).
  2. **Safer speedups that do NOT weaken integrity**:
     - **Eliminate `StorageCopySelectedToDraft` for freshly-written spans on full manual save**: `4,939 B` of the `5,349 B` Core body are overwritten directly from WRAM/Working; only `410 B` (`Hall` + `Link` + `Parity` + `RNG`) come from the source image (saves `~2.1f`!).
     - **Fused write + stream-CRC32**: Compute intended draft CRC from staged bytes as they are written; eliminate the separate checksum-construction pass, retaining mandatory independent final destination verification. S2g instead implemented verified-source delta derivation after measurements showed it was faster.
     - **Faster CRC32 inner loop** (ROMX-aligned 4-plane table optimization): Investigate reducing `156 cyc/B` toward `~120 cyc/B` in S2f/S2g.
  3. **Warm-session fast path: REJECTED.** The owner requires comprehensive source-envelope verification. Performance targets do not authorise weakening this protection.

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

## 11. Refined S2 Implementation Sequence (Isolated Prototype Milestones, S1-R)

All S2 milestones run in isolated experimental targets (`tests/storage/storage.gbc` or gated build flag) without modifying the accepted production ROM until S3 approval.

| Milestone | Scope | Coupled Dependencies | Acceptance Criteria & Gate |
|---|---|---|---|
| **S2a** | **45-byte packed codec** (`PackedPC45_Encode/Decode/ValidateStaged` + 16-bit CRC16) | **Self-contained** (zero SRAM/domain coupling) | Exhaustive emulator tests vs `tools/s1_storage_model.py` oracle (all 512 species, boundary moves/EXP/balls/Unown/text, 360 1-bit & burst CRC16 errors); cycle count measured; supervisor approval. |
| **S2b** | **SRAM layout, 16-record overflow & `StoragePoolRecordPointer`** (Bank 2/0/1 + Bank 3) | Coupled with **S2c** for live allocation testing | Exact linker map assertions (`32,743/32,768 B`, zero overlap); boundary read/write/verify at slots `1, 182, 183, 188, 189, 198` (Pool 0) & `1, 182` (Pool 1); bank restoration verified; supervisor approval. |
| **S2c** | **SRAM-backed `sStorageAllocMap` (48 B) + WRAM5 48 B `STORAGE_BITMAP` + COW slack** | Coupled with **S2b** | Pool-1 `182/182` saturation test, 10 consecutive unsaved COW edits at 360/360, `MIN_MONDB_SLACK=10` enforcement, `StorageReclaimPingPongSlack`, cold-boot cache invalidation, 44 B WRAM2 freed; supervisor approval. |
| **S2d** | **18-box / 360-slot directory & PC bounds** (`594 B` dir, `cp 104`, 18 default themes) | Requires **S2a–S2c** | Isolated 360-slot fill/swap/release/deposit, Box 16→17→18 wraparound, Box 18 Slot 20, full-PC refusal; supervisor approval. |
| **S2e** | **3 Independent A/B Save Domains (D1/D2/D3) + Epoch-Gated 2PC + M1 v1 Refusal** | Requires **S2a–S2d** | Fault injection at every D1/D2/D3 boundary + `TowerReward` 2PC mid-cut (0 loss/0 dup); single-domain corruption recovery; 32-bit rollover; explicit M9 v1 refusal (`A=5`) without mutating SRAM; supervisor approval. |
| **S2f** | **Fixed-Slot GF(2) Incremental Pool CRC32 + XOR Parity + Fused Draft Write** | Requires **S2e** | Bit-exact equivalence vs full pool scan across both pools + overflow; single-erasure recovery on Bank 0/1/2/3 slots; real ROM cycle measurements at 0/180/320/360; supervisor approval. |
| **S2g** | **Save-engine acceleration with comprehensive source verification and destination readback retained** | Requires owner approval after **S2f-R** | Profile revised engine; eliminate overwritten copies, investigate fused intended-output CRC and table/register/bank optimisations, accelerate scoped commits/mirroring; preserve new working-record witnesses. Three-repeat exact-cycle benchmarks and targeted corruption/interruption regressions. No warm-session source-check shortcut. Stop for owner approval before S3. |

### S2g completion and S3 gate — 2026-12-12

**APPROVED FOR NEXT MILESTONE — no material correctness blockers identified in the isolated implementation.** This is a technical recommendation; wait for owner approval before S3. Four-register CRC kernels, intended-CRC deltas from verified sources, verified copy unrolling and removal of actually overwritten D3 copies improve unchanged full-PC D3 **29.551 -> 20.573f**, normal D2 **3.857 -> 2.519–2.540f**, and mirror **20.615 -> 17.193f**. All integrity/recovery checks and memory budgets remain satisfied. Actual game manual saving is not integrated, and neither the original 4f/5f goals nor the intermediate 8–10f save goal has been demonstrated. S3 must integrate the full game and recovery; S4 must measure actual gameplay/save UI; S5 must address remaining CRC/copy/ownership costs and bulk-edit GF(2) work; S6 retains comprehensive final acceptance. Detailed verification and the next-task handoff are in the progress/analysis files. No architecture or final-performance exception is accepted here.

### Historical S2g readiness recommendation (owner subsequently approved)
**2026-12-12 revised recommendation: CONDITIONAL APPROVAL.** The added-record defect and additional concrete review defects are fixed; independent assembly/fault tests and paired performance measurements are recorded in the progress/analysis files. Retain the fixes and request owner approval to proceed with S2g, explicitly disclosing the temporary isolated costs (unchanged D3 27.947 -> 29.551f, committed COW 0.733 -> 1.102f, working COW 1.076 -> 1.727f; mirroring improves 24.501 -> 20.615f). These costs are not accepted as final performance. Every next major milestone requires owner approval under the new supervision policy. S3 remains unauthorised. Comprehensive source-envelope verification is mandatory; historical warm-session proposals remain rejected.

The following YES is historical and is superseded by this revision recommendation:

**YES — S2f-R is complete and verified (`StorageV2_ColdLoadSelect` integrated with `StorageV2_VerifyBothPools` + automatic D3 fallback preserving S2e-R cross-domain D2 epoch compatibility, unchanged-record & forged-CRC16 corruption safety proven, 92-cut 45-byte interrupted parity writeback sweep across Bank 2 & Bank-1 overflow, 2,500 live PyBoy assembly transitions / 480 bit-exact D3 commits / 167 cold-reboot parity repairs PASS, integrated empty cold load `9.022f` and full 360-mon cold load `67.752f`; 65/65 V2 tests PASS; exact `32,743/32,768 B` SRAM ledger unchanged; 44 B WRAM2 still reserved). S2g (fused core write + streaming envelope CRC32 + save-engine acceleration while preserving comprehensive source-envelope verification) is ready to begin upon supervisor approval.**

---

## 12. Required Correctness, Recovery & Regression Tests (S2–S4)

- **Codec**: All boundary values (species 1/253/255/256/511/512; moves 0/1/255/256/4095; EXP 0/156,250/1,250,000/2,097,151; all 15 balls + 0 + reserved; Unown 0..25; Lv 1/50/100/127; Eggs; 17-char max-density names), single/multi-bit corruption detection, range rejection.
- **380-Slot Pool & Overflow Boundaries**: Deposit/withdraw/swap/edit across slots `182/183/188/189/198` (Pool 0) and `182` (Pool 1); Box 16 → 17 → 18 wraparound; Box 18 Slot 20; full 360/360 refusal; sustained COW edits + `StorageReclaimPingPongSlack` conservation proof.
- **Fault Injection & Cold Boots**: Power cuts before/during/after every D1/D2/D3 invalidation, body write, pool write, and `$a5` commit flip; fresh cold boots with zero retained WRAM; single-domain corruption (corrupt D1A, D2A, D3A independently); cross-domain epoch mismatch recovery; single-record erasure recovery in Bank 2, Bank 3, AND Bank 0/1 overflow slots.
- **Regression Matrix**: Retain all 7 build configurations, M8e-3R/R2, M9 facilities, `test_storage_images.py`, `make test`, `make test-regression` (preserving existing Grand Gauntlet EXP xfail), `make test-migration`, `make test-moves`, `make test-movedev`, `make benchmark` (27/9/9/191).
