# Storage project analysis — living technical record

Current: **S3 authorised and in progress; S2g accepted at `0d6f7d832`.** See the S3 progress section for the current integration handoff. Final performance/full-game acceptance remains open; earlier design projections and milestone evidence are historical.

Latest D1 owner: full envelope/semantic admission of both slots, modular selection, schema refusal before writes, scoped option capture, RTC capture on mode change/explicit clock save, options-only preview and checked working-RTC restoration with boot-status merge. Existing EpochLo is preserved (fresh zero); no new epoch protocol. W/witness and other domains survive. All 277 S3 tests pass, including 35 owner cases and 22 fresh-emulator instruction cuts. Adapter save is 38,300–38,580 cycles (0.273–0.275f), three identical samples; no linked RAM growth, owner ROMX +373 B. This is assembled adapter evidence; real menu/coordinator and full-game integration remain unfinished.

Current S3 correctness review reproduced destination resealing gaps in D1 options and D3 header metadata (3/3 and 18/18 original safe-refusal cases failed). Expected options CRC now comes from staged intended bytes; expected Core HeaderCRC16 comes from retained intended generation/epoch/pool metadata and independently derived body CRC. A 16-byte stack shadow survives callbacks; pool calculations use its trusted baseline. Header construction temporarily stages 28 stack bytes after callbacks. Owner aliases hold the pointer only during pool preparation; status clears on all exits. Unchecksummed reserved/flag bytes are rechecked before publication; D2 flags survive callbacks in one stack word. SRAM/schema/source verification/recovery guarantees remain unchanged. Opaque Core extras now have checked capture and semantically preflighted load, preserving inherited GS Ball flags. Suites: 242 S3, 168 V2, 303 legacy, 2 smoke plus probe pass. Exact new memory/hashes and remaining full-game blockers are in progress. Measured isolated D1 is 0.160f (+176 cycles vs S2g); unchanged 360-slot Core is 20.600f (+3,720 cycles), three identical samples. Neither is complete playable-game saving. Final targets and S3 acceptance remain open.

Latest S3 owner/scoped checkpoint: palette and Hall serializers use intended-byte CRC streams and checked writes; inherited Hall relocation retains the independent original checksum contribution, so a late draft fault cannot become trusted. Selected-domain offset adapters cover new 18-box metadata/mail and TF history. Scoped Core transactions inherit committed directory/mail/pools, preserve uncommitted W and its witness, and refuse without a committed source. Allocator identical-root status does not bypass full source-envelope checks. Stale D2 states 1..3 close after a strictly newer paid/reset Core epoch, avoiding both reward replay and stale resume; 24 recovery cases retain same-epoch progress and test rollover. Current suites: 175 S3, 168 V2, 303 legacy, 2 smoke all pass. These are assembly fixtures, not actual game integration. Latest component timing, exact fixture memory/hashes and remaining caller defects are recorded in progress and the refreshed benchmark JSON; no final saving target or integrated regression is accepted.

## Baseline verification (S0)
Verified against the actual repository on branch `research/storage-360` (branched from `7cb88016b`, preserving `codex/16bit-migration` and tag `16bit-migration-complete`):
- Accepted implementation tag: `16bit-migration-complete` → `4e10873b190b1cb7df531f27f21b14256ccf1e47`
- Closure documentation commit: `3cf16473f` (`Record formal M9 acceptance and close 16-bit migration`)
- Storage project docs commit: `7cb88016b` (`storage files`)
- Original pre-migration reference commit: `c543b0a3a8995047968e9d00cb8e1174d725341b`
- Toolchain: RGBDS `v0.7.0` (`/usr/local/bin/rgbasm`), Python `3.12.3` (`.venv/bin/python`) under WSL
- Accepted production ROM (`johtofrontier.gbc`): SHA-256 `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (exact match)
  - `johtofrontier.sym`: SHA-256 `aa4ea62057f9dae319093142e940b196be4f524b6ce73c2df6b5ec5736c8e564`
  - `johtofrontier.map`: SHA-256 `013eb0f99c5127536f6f1c3a6f5cb92ceb939b1705c03a9c6c21318c3e96e616`
- Isolated original pre-migration ROM (`/tmp/jf_orig/johtofrontier.gbc` from `c543b0a3a`): SHA-256 `190ba582a96c2bb933e08d0d6a68b01c4a2a87f05a47ca54817bdb06713ae542`
- Build configurations retained (`Makefile`): `product` (`-D DYNAMIC_SPECIES -D DYNAMIC_MOVES`), `debug`, `fixtures`, `static`, `movedev`, `staticmoves`, plus standalone `tests/storage/storage.gbc`.

---

## S0 evidence

### 1. Exact memory map

#### SRAM (32,768 B across 4 × 8,192 B banks; 32,634 B used / 134 B free)
| Bank | Region / owner | Start–end | Bytes | Alignment / reserved | Lifetime | Evidence |
|---|---|---|---:|---|---|---|
| SRAM 0 | `Scratch` (`sScratch`, `sPaddedEnemyFrontpic`, `sDexGridPicSprite`, `sDexGridLabel`) | `$a000–$a5ff` | 1,536 | `$a000` fixed; 16-byte aligned for GDMA (`assert @ <= $a600`) | Volatile graphics scratch | `ram/sram.asm:4-21`, `johtofrontier.map` |
| SRAM 0 | `Storage Image B` (`sImageB`) | `$a600–$be4d` | 6,222 | Fixed `$a600`; `$184e` B | Persistent committed/draft image | `ram/storage_images.asm:33-34` |
| SRAM 0 | `Storage Working Team` (`sStorageTeam` / `sBattleFactoryTeam`) | `$be4e–$bff9` | 428 | Fixed `$be4e`; `assert @ == $bffa` | Disposable working Factory team | `ram/storage_images.asm:35-38` |
| SRAM 0 | Free | `$bffa–$bfff` | **6** | — | Unused | `johtofrontier.map` (`TOTAL EMPTY: $0006`) |
| SRAM 1 | `Storage Image A` (`sImageA`) | `$a000–$b84d` | 6,222 | Fixed `$a000`; `$184e` B | Persistent committed/draft image | `ram/storage_images.asm:40-41` |
| SRAM 1 | `sStorageDirectory` (`sNewBox1..16`, 16 × 33 B `newbox`) | `$b84e–$ba5d` | 528 | Fixed `$b84e`; 4 unused bits/box in `Banks` byte 2 | Disposable working PC directory | `ram/storage_images.asm:44-48` |
| SRAM 1 | `sStorageMail` (6 party + 1 count + 10 mailbox × 48 B) | `$ba5e–$bd5e` | 769 | Contiguous; 47B `mailmsg` + 1B species high | Disposable working Mail | `ram/storage_images.asm:51-61` |
| SRAM 1 | `sStorageOffers` (`sBattleFactoryOffers`) | `$bd5f–$bf0a` | 428 | Contiguous | Disposable working Factory offers | `ram/storage_images.asm:62-63` |
| SRAM 1 | `sStorageFactoryControls` | `$bf0b–$bf16` | 12 | Contiguous | Disposable working Factory state | `ram/storage_images.asm:64-75` |
| SRAM 1 | `sStorageTower` (controls + 6 × 2B remembered opponents) | `$bf17–$bf2a` | 20 | Contiguous | Disposable working Tower state | `ram/storage_images.asm:77-91` |
| SRAM 1 | `sStorageLink` (wins/losses/draws + link battle records) | `$bf2b–$bf8a` | 96 | Contiguous | Disposable working Link stats | `ram/storage_images.asm:92-102` |
| SRAM 1 | `sStorageCrystal` (`sGSBallFlag`, `sCrystalData`, backup) | `$bf8b–$bf93` | 9 | Contiguous | Disposable working Crystal flags | `ram/storage_images.asm:103-107` |
| SRAM 1 | `sStorageRTC` (`sRTCStatusFlags` + 5B `sFakeRTC`) | `$bf94–$bf99` | 6 | Contiguous | Disposable working RTC state | `ram/storage_images.asm:108-111` |
| SRAM 1 | `sStorageStack` (`sStackTop`) | `$bf9a–$bf9b` | 2 | `assert @ == $bf9c` (not in `StorageWorkingSpans`) | Legacy stack save slot | `ram/storage_images.asm:112-114` |
| SRAM 1 | Free | `$bf9c–$bfff` | **100** | — | Unused | `johtofrontier.map` (`TOTAL EMPTY: $0064`) |
| SRAM 2 | `Storage Pool 2` (`sStoragePool2`, 174 × 47 B) | `$a000–$bff1` | 8,178 | Fixed `$a000`; `assert @ == $bff2` | Immutable COW PC records (Pool 0) | `ram/storage_images.asm:116-118` |
| SRAM 2 | Free | `$bff2–$bfff` | **14** | — | Unused | `johtofrontier.map` (`TOTAL EMPTY: $000e`) |
| SRAM 3 | `Storage Pool 3` (`sStoragePool3`, 174 × 47 B) | `$a000–$bff1` | 8,178 | Fixed `$a000`; `assert @ == $bff2` | Immutable COW PC records (Pool 1) | `ram/storage_images.asm:119-121` |
| SRAM 3 | Free | `$bff2–$bfff` | **14** | — | Unused | `johtofrontier.map` (`TOTAL EMPTY: $000e`) |

#### `storage_image` internal layout (6,222 B = `$184e`, duplicated in SRAM 0 and SRAM 1 = 12,444 B)
| Offset | Sub-region | Bytes | Contents & persistent owner |
|---|---|---:|---|
| `$0000–$001f` | `Header` | 32 | `$00–$03` `"JF16"`, `$04–$05` fmt `1,0`, `$06–$07` len `$184e`, `$08–$0b` 32b LE generation, `$0c–$0f` schema `1,0,0,0`, `$10–$13` Body CRC32 (`$20..$184d`, 6,190 B), `$14–$17` Pool 0 CRC32, `$18–$1b` Pool 1 CRC32, `$1c–$1d` Header CRC16 (`$00..$1b`), `$1e` guard `$5a`, `$1f` commit `$00`/`$a5` |
| `$0020–$0026` | `Options` | 7 | `wOptions..` (7 B) |
| `$0027–$0b9c` | `Game` | 2,934 | Verbatim `wPlayerData ($d47f)..wPokemonDataEnd ($dff5)` including 64 B `wPokedexSeen` (`$db85`), 55 B `STORAGE_GAME_HIGHS` (`$dbc5..$dbfb`, species/move high bytes for party/breed/egg/contest), 64 B `wPokedexCaught` (`$de99`) |
| `$0b9d–$0ba0` | `Random` | 4 | `hRandomState` |
| `$0ba1–$0d02` | `Palettes` | 354 | Count (1) + check (1) + 32 × 11 B (2B stable word + 1B flags + 8B normal/shiny pals) |
| `$0d03–$0d16` | `Cursors` | 20 | PC cursor/selection state + `wOptions5` (`$d15`) + `wOptions5 ^ OPTIONS5_CHECK` (`$d16`) |
| `$0d17–$0e1b` | `Stash` | 261 | Grand Gauntlet bag stash (`wGGBagStash`) |
| `$0e1c–$102b` | `Directory` | 528 | 16 × 33 B `newbox` (also duplicated in working SRAM 1 = 1,584 B across 3 copies) |
| `$102c–$132c` | `Mail` | 769 | 6 party + 1 count + 10 mailbox × 48 B (also duplicated in working SRAM 1 = 2,307 B across 3 copies) |
| `$132d–$1690` | `Factory` | 868 | 428 B Team + 428 B Offers + 12 B Controls (also duplicated in working SRAM 0/1 = 2,604 B across 3 copies) |
| `$1691–$16a4` | `Tower` | 20 | Tower challenge controls + 6 × 2B remembered opponent words (duplicated in working SRAM 1) |
| `$16a5–$1780` | `Hall` | 220 | 2 × 110 B Hall of Fame records (latest + first; no working SRAM copy) |
| `$1781–$17e0` | `Link` | 96 | Link battle stats & records (duplicated in working SRAM 1) |
| `$17e1–$17e9` | `Crystal` | 9 | GS Ball flag + Crystal data + backup (duplicated in working SRAM 1) |
| `$17ea–$17ef` | `RTC` | 6 | `sRTCStatusFlags` + 5B `sFakeRTC` (duplicated in working SRAM 1) |
| `$17f0–$184d` | `Parity` | 94 | 47 B Pool 0 XOR parity + 47 B Pool 1 XOR parity |

**Key SRAM structural observation:** Working SRAM duplicates 2,296 B of image data across Banks 0 and 1 (`sStorageTeam` 428 B in Bank 0; `Directory` 528 B + `Mail` 769 B + `Offers` 428 B + `FactoryControls` 12 B + `Tower` 20 B + `Link` 96 B + `Crystal` 9 B + `RTC` 6 B = 1,868 B in Bank 1, plus 2 B `sStackTop`). Together with `sImageA` and `sImageB`, **Directory + Mail + Factory + Tower + Link + Crystal + RTC occupy 3 × 2,296 = 6,888 B** (21% of total 32 KiB SRAM).

#### Non-SRAM memory budgets (verified from `johtofrontier.map`)
- **ROM0**: 212 B free (`$00d4`; 169 B contiguous at `$3f57–$3fff`, remainder in rst/ISR gaps).
- **ROMX**: 483,815 B free (23.07% of 2 MiB ROM).
- **WRAM0**: 26 B free (`$cfe6–$cfff`).
- **WRAMX**:
  - Bank 1: 8 B free (`$dff8–$dfff`).
  - Bank 2: **2 B free** (`$d1fe–$d1ff`, immediately after `Used Storage` `$d1d2–$d1fd`, 44 B, and immediately before fixed `org $d200` `Attributes`).
  - Bank 3: 0 B free (`Battle Tower RAM` `$d000–$dfff`).
  - Bank 4: 0 B free (`Metatiles` `$d000–$dfff`).
  - Bank 5: 18 B free (`$d2ff`, `$d6fc–$d6ff`, `$d7fe–$d7ff`, `$d9fe–$d9ff`, `$dff7–$dfff`). Note: storage kernel reuses 186 B of unused lookup padding inside `Mon Palette Overrides` (`$d4a7–$d560`: `STORAGE_STAGE` 64 B `$d4a7–$d4e6`, `STORAGE_PARITY` 47 B `$d4e7–$d515`, `STORAGE_BITMAP` 44 B `$d516–$d541`, `STORAGE_CRC` 4 B `$d542–$d545`, scalar vars `$d546–$d560`) plus 16 B in `Storage Session Verification` (`$d7dd–$d7ec`, `wStorageSession*` + `wStorageDraftCRC`).
  - Bank 6: 0 B free (`Scratch RAM`).
  - Bank 7: 0 B free (`Stack RAM`).
- **HRAM**: 0 B free (`$ff80–$fffe`).

---

### 2. Record encoding, legal ranges, and worst-case byte budgets

#### Current 47-byte (376-bit) packed PC record (`engine/pc/packed_codec.asm`)
| Byte(s) | Field | Current bits | Proven legal range in repo | Min exact bits | Spare bits | Evidence |
|---|---|---:|---|---:|---:|---|
| 0 (+29 b0..1) | Species ID | 10 | `1..512` (512 values; `species - 1` ∈ `0..511`) | 9 | 1 | `packed_codec.asm:14,127-140` (`PC_CODEC_SPECIES_LIMIT = 512`) |
| 1 | Held Item | 8 | `0..255` (8-bit item ID) | 8 | 0 | `STORAGE_PROJECT.md` (items remain 8-bit) |
| 2..5 (+18..19) | 4 Moves | 48 | `0..4095` each (4 × 12-bit) | 48 | 0 | `packed_codec.asm:15,142-155` (`PC_CODEC_MOVE_LIMIT = $fff`) |
| 6..7 | OT ID | 16 | `0..65535` (full 16-bit) | 16 | 0 | `savemon_struct` |
| 8..10 | Experience | 24 | `0..156,250` at `MAX_LEVEL=50` (Slow `5/4*50^3`); `0..1,250,000` at Lv 100 (`5/4*100^3`); arbitrary 24-bit in synthetic tests | 18 (Lv50) / 21 (Lv100) / 24 (raw) | 6 / 3 / 0 | `constants/battle_constants.asm:2` (`MAX_LEVEL EQU 50`), `data/growth_rates.asm` |
| 11..16 | 6 EVs | 48 | `0..252` each (`MAX_EV = 252`; `6*log2(253) = 47.90b`) | 48 | 0 | `constants/pokemon_data_constants.asm:295` |
| 17 | CaughtBall | 8 | 15 ball items + unset (`CaughtBallTiles` has 15 entries: `POKE_BALL..GAUNTLET_BALL`, fallback `POKE_BALL`); currently stores raw 8-bit item ID | 4 (exact 15+none) / 5 (≤31 balls) / 8 (raw item) | 4 / 3 / 0 | `engine/items/item_icons.asm:538-555` |
| 20 | UnownForm | 8 | `0..25` (26 Unown letters minus 1; 0 for non-Unown) | 5 | 3 | `constants/pokemon_data_constants.asm:93` |
| 21..22 | DVs | 16 | `0..65535` (4 × 4-bit) | 16 | 0 | `savemon_struct` |
| 23 | PP Ups | 8 | `0..3` × 4 moves (full 8-bit) | 8 | 0 | `savemon_struct` |
| 24 | Happiness / Egg Cycles | 8 | `0..255` (full 8-bit) | 8 | 0 | `savemon_struct` |
| 25 | PokerusStatus | 8 | Strain (4b) + Days (4b) (full 8-bit) | 8 | 0 | `savemon_struct` |
| 26..27 | CaughtData | 16 | Time (2b) + Level (6b, `0..63`) + Gender (1b) + Location (7b, `0..127`) | 16 | 0 | `constants/pokemon_data_constants.asm:161-166` |
| 28 | Level | 8 | `1..50` (`MAX_LEVEL = 50`); `0..100` for link/future safety | 6 (≤63) / 7 (≤127) / 8 (raw) | 2 / 1 / 0 | `constants/battle_constants.asm:2`, `engine/pokemon/party_menu.asm:394` |
| 29 (b2,3,5,6,7) | Egg + padding | 6 (1b egg + 5b zero) | Egg ∈ `0..1`; bits 2, 3, 5, 6, 7 are always 0 | 1 | **5** | `packed_codec.asm:186-191` |
| 30..39 | Nickname (10 chars) | 70 (+10b csum) | 10 × 7-bit reversible alphabet (`$00, $50, $7f, $80-$c5, $c9-$ff`) | 70 | 0 | `packed_codec.asm:75-92,196-215` |
| 40..46 | OT Name (7 chars) | 49 (+7b csum) | 7 × 7-bit reversible alphabet | 49 | 0 | `packed_codec.asm:75-92,196-215` |
| 30..46 (bit 7) | Per-record checksum | 17 (16b sum + 1b zero) | 16-bit weighted sum (`PackedPC_Checksum`); 17th bit is always 0 | 16 (or 8 / 0) | 1 | `packed_codec.asm:217-233,264-295` |

#### Worst-case record sizes & 2-bank pool capacity (16,384 B across SRAM 2 + SRAM 3)
No average-case compression is assumed; every record uses a fixed worst-case byte width:

| Record encoding tier | Payload bits | Per-record check | Total bits → Bytes | Records / 8 KiB bank | 2-bank total | Slack above 360 | Notes / trade-off |
|---|---:|---|---:|---:|---:|---:|---|
| Current `PackedPC` | 359 | 16-bit (in 17b) | 376 → **47 B** | 174 | 348 | **−12 (impossible)** | Cannot fit 360 visible slots |
| Conservative legal-range + 16b csum | 343 *(Lv100 EXP 21b, 5b Ball, 5b Unown, 7b Lv, 9b Species)* | 16-bit | 359 → **45 B** | 182 | 364 | **+4** | Below `MIN_MONDB_SLACK = 10` |
| Tight legal-range + 16b csum | 338 *(Lv50 EXP 18b, 4b Ball, 5b Unown, 6b Lv, 9b Species)* | 16-bit | 354 → **45 B** | 182 | 364 | **+4** | Still 45 B; below `MIN_MONDB_SLACK = 10` |
| Conservative legal-range + 8b CRC | 343 | 8-bit | 351 → **44 B** | 186 | 372 | **+12** | Exceeds `MIN_MONDB_SLACK = 10`, tight slack (12 vs 28) |
| Conservative legal-range, pool CRC32 only | 343 | 0 (Pool CRC32 + parity) | 343 → **43 B** | 190 | 380 | **+20** | 20 slack; relies on Pool CRC32 + parity instead of per-record csum on single read |
| Raw-preserving (24b EXP, 8b Ball), pool CRC32 only | 353 *(or 349 w/ 5b Unown + 7b Lv)* | 0 | 349 → **44 B** | 186 | 372 | **+12** | Preserves arbitrary 24b EXP and arbitrary 8b Ball ID |

**Critical Bank 0/1 arithmetic (independent of record size):**
- Growing `NUM_BOXES` from 16 to 18 adds `2 × 33 B = +66 B` per directory copy:
  - Bank 0 (`sImageB` +66 B): **6 B free → overflows by 60 B**.
  - Bank 1 (`sImageA` +66 B + `sStorageDirectory` +66 B = +132 B): **100 B free → overflows by 32 B**.
- Therefore, **record repacking alone cannot fit 18 boxes in SRAM**; Bank 0 and Bank 1 layout/duplication MUST also change.

---

### 3. Directory, box, and index audit (16 boxes / 320 slots → 18 boxes / 360 slots)

#### Sites already parameterized by `NUM_BOXES` / `MONS_PER_BOX` (safe or trivial)
- `constants/pokemon_data_constants.asm:185-189`: `MONS_PER_BOX EQU 20`, `MONDB_ENTRIES EQU 174`, `MIN_MONDB_SLACK EQU 10`, `NUM_BOXES EQU (MONDB_ENTRIES * 2 - MIN_MONDB_SLACK) / MONS_PER_BOX`.
- `engine/pc/bills_pc.asm`: `BoxSlotToVirtual` computes 16-bit `BC = (b-1)*20 + (c-1)` (safe through 359); `InitializeBoxes` formats `"BOX 1"`..`"BOX 19"` cleanly using `NUM_BOXES`; `FindEmptyBoxSlot` loops `d = NUM_BOXES`, `c = 1..MONS_PER_BOX`.
- `engine/pc/bills_pc_ui.asm`: Left/Right box navigation (`lines 1416-1424`) uses `NUM_BOXES` wraparound cleanly; per-box cursor uses `MONS_PER_BOX`.
- `engine/items/item_effects.asm:774-800`: Full-party capture uses `wBufferMonBox` and `wCurBox` via `GetBoxName` (no hardcoded 16).
- `engine/pokemon/search_owned.asm:52-58`: Uses `NUM_BOXES` and `MONS_PER_BOX`.
- `ram/storage_images.asm:45`: `for n, 1, NUM_BOXES + 1` generates `sNewBox1..18`.

#### Sites with hardcoded 16-box / 320-slot / 174-entry / 47-byte / 44-byte assumptions
1. **Default box themes (`data/pc/default_box_themes.asm:1-20`)**: 16 entries with `assert_table_length NUM_BOXES`. Needs 2 additional entries (24 themes exist in `constants/pc_constants.asm`, e.g., `THEME_STEEL` and `THEME_POKEDEX`).
2. **Visible slot bounds `0..319` (`320 = 256 + 64`)**:
   - `engine/pc/storage_cow.asm:8-14`: `cp 1` / `cp 64` → must become `cp 104` (`LOW(360)`).
   - `engine/pc/storage_edits.asm:4-14` (`StorageCheckVisibleSlot`): `cp 1` / `cp 64` → must become `cp 104`.
3. **Directory size `528 B` and box count `16`**:
   - `ram/storage_images.asm:11,22,23,48`: `ds 528`, offsets `$e1c`, `$102c`, `$132d`, `$1691`, `$17f0`, `$184e`.
   - `engine/pc/storage_references.asm:17,32`: `ld de, 527`, `ld a, 16`.
   - `engine/pc/storage_other_owners.asm:13` (`StorageCheckDirectoryMetadata`): `ld c, 16`.
   - `engine/pc/storage_working.asm:6,49`: `dw sStorageDirectory, 528`, `ld b, 16`.
   - `engine/pc/storage_allocation.asm:179-205` (`StorageCompareDirectories`): `8*64 + 16` and `132*4` (= 528 B).
   - `engine/pc/storage_integrity.asm:155,241,306-310` & `storage_transactions.asm:464-477,586,963,1309` & `storage_mirror.asm:36-50,142-151`: image length `$184e` / body length `$182e` and chunk counts.
4. **Physical pool capacity `174` / `175` and record width `47` / `94`**:
   - `ram/storage_images.asm:19,117,120`: `Parity ds 94`, `sStoragePool2/3 ds 174 * 47`.
   - `engine/pc/packed_codec.asm:16,22`: `assert SAVEMON_STRUCT_LENGTH == 47`, `assert NUM_BOXES == 16 && MONS_PER_BOX == 20 && MONDB_ENTRIES == 174`.
   - `engine/pc/storage_pools.asm:36,64,77,84,102,115-139,198,202`: `47*n = 48*n - n`, `cp 175`, 47 B copy/CRC/XOR/parity.
   - `engine/pc/storage_recovery.asm:22,53,57,79,93,108,134,150,185,198,231`: `cp 175`, 47 B parity/copy.
   - `engine/pc/storage_cow.asm:34,45`: 47 B write/verify.
   - `engine/pc/storage_production.asm:680,685,728,755`: 47 B copy/stride.
   - `engine/pc/storage_transactions.asm:717,721,768,778,779,823,839,840`: 47 B parity compare/write.
5. **Bitmap width `22 B / pool` (`44 B total`) — HARD WRAM2 & WRAM5 BLOCKERS**:
   - `ram/wram.asm:3401-3402`: `wPokeDB1UsedEntries` + `wPokeDB2UsedEntries` (`STORAGE_ALLOCATION` at WRAM2 `$d1d2–$d1fd`, 44 B). **WRAM2 only has 2 B free (`$d1fe–$d1ff`) before fixed `org $d200 "Attributes"`!** A 2-pool bitmap can grow to at most **46 B (23 B/pool = 184 entries/pool = 368 total)** in place; 24 B/pool (192/pool = 384 total) or 25 B/pool (200/pool = 400 total) **cannot fit at `$d1d2` without relocating `STORAGE_ALLOCATION`**.
   - WRAM5 `STORAGE_BITMAP` (`$d516–$d541`, 44 B) is immediately followed by `STORAGE_CRC` (`$d542`); growing it requires shifting `$d542–$d560` (note: `$d4a5–$d4a6` has 2 unused bytes at the start of the 188 B padding, and `STORAGE_PARITY` shrinks if record size < 47 B).
   - Hardcoded `22` / `44` sites: `storage_allocation.asm:24,77,116,302,373,419`, `storage_cow.asm:179`, `storage_pools.asm:160`, `storage_references.asm:25,132`, `storage_repair.asm:105`, `storage_transactions.asm:793,815,830-832,849`, `storage_production.asm:943,946`.
6. **8-bit counters and thresholds**:
   - `StorageProdFreeEntries` (`storage_production.asm:943-962`): uses 8-bit `MONDB_ENTRIES - used` per pool, then adds with carry saturation at 255. Safe as long as `MONDB_ENTRIES <= 255` (up to 510 total across 2 pools).
   - `StoragePoolSlot` (`STORAGE_POOL_SLOT`, `STORAGE_CANDIDATE`, `newbox.Entries`): 8-bit `1..MONDB_ENTRIES` (`0` = empty sentinel). Safe up to **255 records per pool**; if a single unified pool > 255 records were used, 1-byte `Entries` + 1-bit `Banks` would not suffice.
   - `StorageProdRebuildMap` (`storage_production.asm:917`): hardcoded `cp 28` (ping-pong auto-reclaim threshold); `StorageCommitDraft` (`storage_transactions.asm:1087`): `cp MIN_MONDB_SLACK + 5` (auto-mirror threshold <= 14). Both must be re-derived for the chosen slack budget.
   - `StorageRepair` (`storage_repair.asm:231`): `cp 64` (verify against `320` vs `360`).

---

### 4. Reproducible latency audit (CGB double speed = 140,448 cyc/frame, locked RTC)

#### A. Original pre-migration (`c543b0a3a`, SHA-256 `190ba582…`) vs M9 production (`6c3a3665…`) — Empty PC, 3 repeats
| Route / routine | Mode | Original `c543b0a3a` (frames / cycles) | Production M9 (frames / cycles) | Ratio |
|---|---|---|---:|---:|
| `SaveGameData` | Isolated (`call_iso`, 3×) | `[4, 4, 4]f` (`699,044 cyc`, `4.98f`) | `[23, 23, 23]f` (`3,334,960 cyc`, `23.75f`) | **4.8×** |
| `SaveOptions` | Isolated (`call_iso`, 3×) | `[0, 0, 0]f` (`788 cyc`, `0.01f`) | `[14, 14, 14]f` (`2,034,156 cyc`, `14.48f`) | **2,581×** |
| `CopyBTTrainer_FromBT_OT_TowBT_OTTemp` | Isolated (`call_iso`, 3×) | `[0, 0, 0]f` (`16,572 cyc`, `0.12f`) | `[17, 17, 17]f` (`2,442,732 cyc`, `17.39f`) | **147×** |
| `ResetBattleTowerTrainersSRAM` | Isolated (`call_iso`, 3×) | `[0, 0, 0]f` (`592 cyc`, `0.004f`) | `[17, 17, 17]f` (`2,425,180 cyc`, `17.27f`) | **4,097×** |
| `BattleTowerAction_SetByteToQuickSaveChallenge` | Isolated (`call_iso`, 3×) | `[0, 0, 0]f` (`296 cyc`, `0.002f`) | `[18, 18, 18]f` (`2,603,376 cyc`, `18.54f`) | **8,795×** |
| `StorageProdSaveTowerFactoryOptions` | Isolated (`call_iso`, 3×) | N/A | `[18, 18, 18]f` (`2,585,424 cyc`, `18.41f`) | — |
| `TryLoadSaveData` (cold preview) | Live, active IRQs (3×) | `[0, 0, 0]f` (`3,144 cyc`, `0.02f`) | `[14, 14, 14]f` (`2,019,028 cyc`, `14.38f`) | **642×** |
| `TryLoadSaveFile` (cold full load) | Live, active IRQs (3×) | `[18, 18, 18]f` (`2,545,288 cyc`, `18.12f`) | `[25, 25, 25]f` (`3,598,332 cyc`, `25.62f`) | **1.41×** |
| `SaveGameData` (player Start-menu save) | Live, active IRQs (3×) | `[5, 5, 5]f` (`784,476 cyc`, `5.59f`) | `[26, 26, 26]f` (`3,740,072 cyc`, `26.63f`) | **4.77×** |
| `SavedTheGame` (incl. text + SFX) | Live, active IRQs (3×) | `[64, 64, 64]f` (`8,988,592 cyc`, `64.00f`) | `[85, 85, 85]f` (`11,936,604 cyc`, `84.99f`) | **1.33×** |

#### B. Production M9 occupancy scaling (`tools/benchmark_storage.py`, `6c3a3665…`, CGB double speed)
| Scenario | Empty (0) | Partial (160) | Full (320) | Projected 360 (unchanged arch) |
|---|---|---|---|---|
| First save (`StorageProdSaveFull`) | `34f` (`4.84M`) | `57f` (`8.11M`) | `81f` (`11.38M`) | `~86f` |
| Unchanged manual save (`StorageProdSaveFull`) | `23f` (`3.33M`) | `24f` (`3.39M`) | `24f` (`3.46M`) | `~24–25f` |
| 1-mon PC edit save (`StorageProdSaveFull`) | `23f` (`3.37M`) | `46f` (`6.54M`, 1 pool) | `69f` (`9.79M`, 2 pools) | `~75f` (2 pools) |
| Player `SaveGameData` / `SavedTheGame` | `26f` / `84f` | `26f` / `85f` | `27f` / `85f` | `~27f` / `~86f` |
| Scoped `SaveOptions` (`StorageProdSaveOptions`) | `14f` (`2.04M`) | `14f` (`2.10M`) | `15f` (`2.16M`) | `~15f` |
| Cold load preview (`TryLoadSaveData`, mirrored) | `11f` (`1.57M`) | `34f` (`4.87M`) | `58f` (`8.20M`) | `~64f` |
| Cold load full (`TryLoadSaveFile`, mirrored) | `22f` (`3.13M`) | `49f` (`6.88M`) | `75f` (`10.66M`) | `~83f` |
| `PackedPC_Checksum` micro (1 record) | `2,764 cyc` | `2,764 cyc` | `2,764 cyc` | `2,764 cyc` |

#### C. Non-double-counted inclusive/exclusive cycle breakdown (`tools/profile_storage_latency.py --mode breakdown`)
| Route / occupancy | Routine | Calls | Inclusive cyc | Incl % | Exclusive cyc | Excl % | Equiv frames |
|---|---|---:|---:|---:|---:|---:|---:|
| **Full unchanged (320)** | **Total `StorageProdSaveFull`** | **1** | **3,511,200** | **100.0%** | — | — | **25.00f** (`24f`) |
| | `StorageCRC32` (source envelope + draft body) | 2 | 1,930,520 | 55.0% | 656 | 0.0% | 13.75f |
| | `StorageCRC32Update` (2 × 6,190 B) | 2 | 1,929,864 | 55.0% | 1,929,864 | 55.0% | 13.74f |
| | `StorageSaveBody` (copy working + Game + Pal + Extras) | 1 | 535,624 | 15.3% | 535,624 | 15.3% | 3.81f |
| | `StorageCopySelectedToDraft` (6,222 B bank copy) | 1 | 324,624 | 9.2% | 324,624 | 9.2% | 2.31f |
| | `StorageCheckOwnerPayload` (8 owners) | 1 | 260,704 | 7.4% | 260,704 | 7.4% | 1.86f |
| | `StorageCheckReferences` (walk 320 slots) | 1 | 162,316 | 4.6% | 162,316 | 4.6% | 1.16f |
| | `StorageCommitDraft` (excl: alloc map + session) | 1 | 1,594,052 | 45.4% | 108,488 | 3.1% | 0.77f excl |
| | `StorageCRC16` (4 header passes) | 4 | 61,088 | 1.7% | 61,088 | 1.7% | 0.43f |
| | `StorageCheckReusablePools` | 1 | 48,096 | 1.4% | 48,096 | 1.4% | 0.34f |
| **Full 1-mon edit (320)** | **Total `StorageProdSaveFull`** | **1** | **9,831,356** | **100.0%** | — | — | **70.00f** (`69f`) |
| | `StorageScanPool` (both pools, 320 records) | 2 | 6,090,492 | 61.9% | 1,596,152 | 16.2% | 43.36f |
| | `StorageCRC32Update` (640 record + 2 body calls) | 642 | 4,707,464 | 47.9% | 4,707,464 | 47.9% | 33.52f |
| | `PackedPC_ValidateStaged` (320 records) | 320 | 1,501,700 | 15.3% | 1,501,700 | 15.3% | 10.69f |
| | `StorageSaveBody` | 1 | 535,624 | 5.4% | 535,624 | 5.4% | 3.81f |
| | `StorageCheckReferences` | 3 | 486,964 | 5.0% | 486,964 | 5.0% | 3.47f |
| | `StorageCopySelectedToDraft` | 1 | 324,624 | 3.3% | 324,624 | 3.3% | 2.31f |
| | `StorageCheckOwnerPayload` | 1 | 260,704 | 2.7% | 260,704 | 2.7% | 1.86f |
| | `StorageCheckStagedPCIdentities` (320 records) | 320 | 215,040 | 2.2% | 215,040 | 2.2% | 1.53f |
| **Scoped Options (320)** | **Total `StorageProdSaveOptions`** | **1** | **2,247,172** | **100.0%** | — | — | **16.00f** (`15f`) |
| | `StorageCheckEnvelope` (full 6,190 B source CRC32) | 1 | 981,876 | 43.7% | 1,204 | 0.1% | 6.99f |
| | `StorageCRC32Update` (source 6,190B + 6 incremental spans) | 7 | 972,516 | 43.3% | 972,516 | 43.3% | 6.92f |
| | `StorageCopySelectedToDraft` (6,222 B copy for 15 B edit) | 1 | 324,624 | 14.4% | 324,624 | 14.4% | 2.31f |
| | `StorageCheckOwnerPayload` (all 8 owners) | 1 | 260,704 | 11.6% | 260,704 | 11.6% | 1.86f |
| | `StorageCheckReferences` + `ReusablePools` | 1+1 | 210,412 | 9.4% | 210,412 | 9.4% | 1.50f |
| | `StorageCommitDraft` (excl) | 1 | 628,780 | 28.0% | 108,488 | 4.8% | 0.77f excl |
| | `StorageCaptureOptions` (actual options write) | 1 | 3,788 | 0.2% | 3,788 | 0.2% | **0.03f** |
| **Scoped Tower/Factory (320)** | **Total `StorageProdSaveTowerFactory`** | **1** | **2,668,512** | **100.0%** | — | — | **19.00f** (`18f`) |
| | `StorageCRC32Update` (source 6,190B + 6 incremental spans) | 7 | 1,247,796 | 46.8% | 1,247,796 | 46.8% | 8.88f |
| | `StorageCopySelectedToDraft` | 1 | 324,624 | 12.2% | 324,624 | 12.2% | 2.31f |
| | `StorageCheckOwnerPayload` | 1 | 260,704 | 9.8% | 260,704 | 9.8% | 1.86f |
| | `StorageCheckReferences` + `ReusablePools` | 1+1 | 210,412 | 7.9% | 210,412 | 7.9% | 1.50f |
| | `StorageCaptureTowerFactoryGroup` (actual write) | 1 | 63,164 | 2.4% | 63,164 | 2.4% | **0.45f** |

---

### 5. Exact blockers and S1 candidate directions

#### Concrete blockers discovered in S0
1. **SRAM pool capacity blocker (Banks 2 & 3)**: 2 × 8,192 B = 16,384 B holds `348 × 47 B` records — **12 records short of 360 visible slots** even with zero COW slack, and **40 records (1,880 B) short** of 360 + 28 slack.
2. **SRAM Bank 0 & Bank 1 overflow blocker**: Growing `Directory` from 16 to 18 boxes (+66 B/copy) overflows Bank 0 by **60 B** (6 B free) and Bank 1 by **32 B** (100 B free), before any pool or metadata expansion.
3. **WRAM2 bitmap blocker**: `STORAGE_ALLOCATION` (`$d1d2–$d1fd`, 44 B) has only **2 B free** before fixed `org $d200 "Attributes"`, capping a 2-pool bitmap at 46 B (184/pool = 368 total) unless relocated. `STORAGE_BITMAP` in WRAM5 (`$d516–$d541`) is likewise 44 B.
4. **Latency structural blockers**:
   - **Monolithic 6,190 B envelope CRC32**: `StorageCRC32` costs **~965k cyc (6.9f)** per full pass (`~156 cyc/byte`). Running it twice on full saves costs **13.7f** alone; running it once on scoped saves (`SaveOptions`, `Tower/Factory`) costs **7.0f** plus **2.3f** for copying 6,222 B — making 99.8% of `SaveOptions` pure monolithic overhead!
   - **Full-pool rescan on any PC edit**: `StorageScanPool` rescans all 160–180 records in any modified pool (~19k cyc/record → **43f** for 320 slots, **~49f** at 360 slots) because Pool CRC32 is order-dependent over variable-occupancy records rather than algebraically/incrementally updatable (unlike XOR parity or fixed-slot XOR/GF(2) checksums!).
   - **Double cold-load scanning**: `TryLoadSaveData` (title preview) + `TryLoadSaveFile` (Continue) each call `StorageSelectCommittedImage` + full pool scans (**58f + 75f** at 320 slots).

#### Candidate directions for S1 (design-only; no implementation yet)
- **Option A — Lossless record repacking + Bank 0/1 working-deduplication**:
  - Repack PC records from 47 B to **43–44 B** (using proven legal ranges: 9b species, 21b Lv100 EXP or 18b Lv50 EXP, 5b CaughtBall, 5b UnownForm, 7b Level, eliminating 5 wasted bits in byte 29 and 1 wasted bit in text high bits) → **186–190 records/bank = 372–380 total** (360 visible + **12–20 COW slack**) in unchanged Banks 2 & 3.
  - Reclaim Bank 0/1 space by eliminating redundant working copies where safe (or compacting `Directory`/`Factory`/`Mail` working vs image copies) so 18-box directories fit with headroom.
  - Pair with incremental/fixed-slot pool checksum + parity updates (eliminating full-pool rescans on 1-mon edits) and faster integrity/split-envelope verification.
- **Option B — Split-domain / independent A/B sub-images (image & directory redesign)**:
  - Decompose the monolithic 6,222 B image into independent versioned A/B domains (e.g., tiny Options/RTC domain ~32 B, Tower/Factory domain ~900 B, Core Game + Directory domain) each with its own small CRC32/header.
  - Allows `SaveOptions` and `Tower/Factory` saves to commit in **<1f–3f** without touching or re-CRCing the 2,934 B `Game` block or 594 B `Directory`, while preserving full A/B atomicity and independent envelope verification.
- **Option C — Atomic checkpoint + compact delta/journal log**:
  - Maintain one full committed checkpoint + a bounded, CRC-protected append-only delta/journal region (for Options, Tower/Factory, and incremental PC directory/record updates) that rolls into a full checkpoint on manual save or journal fill.
  - Can free substantial Bank 0/1 SRAM (potentially eliminating the second full 6,222 B image copy if recovery/rollback guarantees are proven equivalent or via an explicitly approved trade-off) AND bring scoped saves near original `<1f–2f` latency.

---

## S1 design comparison
Full comparative specification, bit layouts, SRAM/WRAM maps, cross-domain protocols, and migration analysis are recorded in `STORAGE_PLAN.md`.

### S1 Audited Original (`c543b0a3a`) vs M9 Production Benchmarks (3 Repeats, Empty / Partial / Full PC)
Measured via `tools/benchmark_s1_compare.py --repeats 3 --occupancies empty partial full` (CGB double speed `140,448 cyc/f`, locked RTC, zero duplicate hooks, exact SP-matched return tracking, zero variance across all 3 repeats).
- Original `c543b0a3a`: `/tmp/jf_orig/johtofrontier.gbc` (`190ba582a96c2bb933e08d0d6a68b01c4a2a87f05a47ca54817bdb06713ae542`)
- M9 Production: `johtofrontier.gbc` (`6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377`)

| Occupancy | Route | Mode | Orig `c543b0a3a` (3× frames / cyc) | M9 Prod (3× frames / cyc) | Ratio |
|---|---|---|---:|---:|---:|
| **Empty (0)** | `SaveGameData` (unchanged) | Isolated | `[4,4,4]f` (`699,044`) | `[23,23,23]f` (`3,334,960`) | 4.8× |
| | `SaveGameData` (1-mon edit) | Isolated | `[4,4,4]f` (`699,044`) | `[24,24,24]f` (`3,390,788`) | 4.9× |
| | `SaveOptions` | Isolated | `[0,0,0]f` (`788`) | `[14,14,14]f` (`2,034,156`) | 2,581× |
| | `TryLoadSaveData` / `TryLoadSaveFile` | Live (IRQs) | `0f` (`3,144`) / `18f` (`2,545,288`) | `14f` (`2,018,972`) / `25f` (`3,598,316`) | 642× / 1.41× |
| | `SaveGameData` / `SavedTheGame` | Live (IRQs) | `5f` (`784,476`) / `64f` (`8,988,196`) | `26f` (`3,739,576`) / `85f` (`11,936,440`) | 4.77× / 1.33× |
| **Partial (160)** | `SaveGameData` (unchanged) | Isolated | `[4,4,4]f` (`699,044`) | `[24,24,24]f` (`3,377,312`) | 4.8× |
| | `SaveGameData` (1-mon edit) | Isolated | `[4,4,4]f` (`699,044`) | `[46,46,46]f` (`6,542,380`) | 9.4× |
| | `SaveOptions` | Isolated | `[0,0,0]f` (`788`) | `[14,14,14]f` (`2,083,340`) | 2,644× |
| | `TryLoadSaveData` / `TryLoadSaveFile` | Live (IRQs) | `0f` (`3,144`) / `21f` (`3,038,316`) | `34f` (`4,870,468`) / `48f` (`6,794,868`) | 1,549× / 2.24× |
| | `SaveGameData` / `SavedTheGame` | Live (IRQs) | `5f` (`784,476`) / `64f` (`8,988,196`) | `27f` (`3,792,748`) / `85f` (`11,936,052`) | 4.83× / 1.33× |
| **Full (320)** | `SaveGameData` (unchanged) | Isolated | `[4,4,4]f` (`699,044`) | `[24,24,24]f` (`3,440,112`) | 4.9× |
| | `SaveGameData` (1-mon edit) | Isolated | `[4,4,4]f` (`699,044`) | `[69,69,69]f` (`9,790,036`) | 14.0× |
| | `SaveOptions` | Isolated | `[0,0,0]f` (`788`) | `[15,15,15]f` (`2,146,364`) | 2,724× |
| | `TryLoadSaveData` / `TryLoadSaveFile` | Live (IRQs) | `0f` (`3,144`) / `25f` (`3,546,764`) | `58f` (`8,197,108`) / `74f` (`10,499,816`) | 2,607× / 2.96× |
| | `SaveGameData` / `SavedTheGame` | Live (IRQs) | `5f` (`784,476`) / `64f` (`8,988,196`) | `27f` (`3,859,648`) / `85f` (`11,936,052`) | 4.92× / 1.33× |

### S1 Harness Verification Audit (Section 9)
- **Duplicate hooks**: Eliminated — `call_iso` registers only `(0, $0100)` in `try/finally`; `CycleProfiler` tracks `_ret_hooks` set with clean deregistration.
- **Register access**: Verified against PyBoy `register_file` (`A, F, B, C, D, E, HL, SP, PC`).
- **Profiler interference**: Zero intermediate hooks in isolated runs; live runs hook only the 4 top-level routines.
- **IRQ & RTC**: Isolated uses `rIE=0`, live runs full active IRQs; all runs lock RTC (`rtc_lock_experimental(True)`) and verify `rKEY1` bit 7 = double speed.
- **Equivalent states**: Both ROMs filled via their native PC store APIs (`UpdateStorageBoxMonFromTemp` on `c543b0a3a`, `StoreBufferMonInBox` on M9) with identical 0/160/320 mons (Lv 2..49), committed, then tested unchanged and after 1-mon edit at Box 1 Slot 1.

### S1 Candidate Summary Table
| Candidate | Guaranteed capacity | SRAM per bank (of 8,192 B) | Worst-case slack | Recovery | Save latency (projected) | Compatibility | Verdict |
|---|---|---|---|---|---|---|---|
| Existing control (M9) | 320 | 8,186 / 8,092 / 8,178 / 8,178 | 28 spare | A/B + Pool CRC32 + Parity + 16b rec | 26–27f live manual; 14–15f opt; 69f 1-mon | v1 | Baseline |
| **A**: Repack + dedup + incr pool | 360 (380 phys) | 8,180 / 8,061 / 8,190 / 8,190 | 20 spare | Same + Fixed-slot CRC32 | 14–15f opt, 17–18f facility (**misses targets**) | v2 | Rejected |
| **B**: Split domains + repack | 360 (380 phys) | 8,167 / 8,164 / 8,190 / 8,190 | 20 spare | Per-domain A/B + Pool CRC32 + Parity | ~55–62f 1-mon edit (**misses target**) | v2 | Rejected |
| **C**: Checkpoint + 2 KiB journal | N/A | 17,371 / 16,384 in B0+B1 (**−987 B**) | N/A | Unsafe compaction w/ 1 ckpt | N/A | v2 | Rejected |
| **D**: Hybrid (A + B) | **360 (380 phys)** | **8,167 / 8,164 / 8,190 / 8,190 (57 free)** | **20 spare** | **Per-domain A/B + Fixed-slot CRC32 + Parity + 16b CRC16** | **<1f opt; ~2–2.5f fac; ~9–11f (or ~6–7f) manual & 1-mon** | **v2 (clean start or resumable migrator)** | **Recommended** |

---

## Decision log
- **2026-12-12 owner approved S3.** Integration begins with intended-byte capture callbacks/guarded draft overlays; 47 isolated boundary tests and 168 V2 regressions pass. The old Factory/Link/Crystal working-copy consumers require transactional access, not address aliases. Existing owner scratch overlaps persistent V2 selectors and must be relocated before reuse. Actual full-game integration is still pending; S4 requires owner approval after S3 review.
- **2026-12-12 S2g completion: APPROVED FOR NEXT MILESTONE recommendation; wait for owner S3 approval.** Source/destination integrity retained; 168 V2 tests pass; isolated unchanged 360-mon D3 29.551 -> 20.573f, D2 3.857 -> 2.519–2.540f. Final 4f/5f saving targets remain unmet and live saving is not integrated. ROMX +1,607 B, linked RAM/ROM0 +0. Owner previously approved S2f-R and authorised S2g. Complete evidence below supersedes earlier pending/blocker entries.
- **2026-12-12 S2f-R correctness revision: CONDITIONAL APPROVAL recommendation, owner gate pending.** Intended-byte working witnesses close the added-record CRC16-collision gap without a new save-time pool scan. Review also fixed destination-copy/header verification, mirror resealing, automatic directory-only reclamation, D1 active-bit masking and invalid working-reference bounds. Tests now distinguish synthetic byte mixtures from chronological assembly snapshots and clear all WRAM on simulated cold boots. See the revision evidence below for exact paired costs, memory, remaining integration boundaries and owner approval requirements. No S2g implementation started.
- **2026-12-12 independent S2f-R review: BLOCKED.** The historical S2f-R acceptance claims below do not cover CRC16-valid corruption of newly added working records. `StorageV2_IncrementalUpdatePool` checks CRC16, then computes the added GF(2) contribution and parity from SRAM; a payload collision between successful record write/readback and commit becomes the new trusted baseline. `StorageV2_ComputeFullPoolIntegrity` has the same gap on first save. A four-bit payload error at offsets 4/5/6 (`01/10/21`) preserves the original CRC16 bytes yet changes the record. Both saves succeed, subsequent pool verification reports healthy, and a fresh-emulator zero-WRAM cold load publishes the damaged record. Independent reproducer: `tests/emulator/test_s2fr_review_added_record.py` (2 strict xfails; `--runxfail` exposes 2 integrity assertion failures). This behavior predates S2f-R but blocks the requested review gate. Intended working bytes need independent protection before this window, or explicit supervisor resolution of the requirement; recomputing metadata from the same damaged source cannot establish integrity. No S2g work started. See `STORAGE_PROGRESS.md` for commands, scope limits and unchanged baselines.
- **S0 approved** at `161e77103` on `research/storage-360`.
- **S1 accepted** at `961d83ffc`; **S1-R approved** at `83ffcc1af`; **S2a approved** at `5e2c49b13`; **S2b approved** at `16329521c`; **S2c accepted** at `c12792a1e`; **S2c-R approved** at `61e05020d`; **S2d approved** at `cdcd0eb8b`; **S2e accepted** at `1246817ab`; **S2e-R approved** at `cee511c26`; **S2f accepted** at `9b56332d8`.
- **S2f-R complete (pending supervisor approval to begin S2g)**:
  - **Integrated cold-load pool verification & automatic D3 fallback (`StorageV2_VerifyBothPools` in `engine/pc/storage_v2_domains.asm`)**: `StorageV2_ColdLoadSelect` now verifies and repairs both Pool 0 and Pool 1 of the selected D3 image BEFORE publishing `W`, rebuilding `sV2StorageAllocMap`, or selecting D2/D1. If the newest D3 image has unrecoverable pool corruption (e.g., `≥2` damaged records or bad metadata), `ColdLoadSelect` automatically falls back to the peer D3 image AND selects a compatible D2 image (`D2.CoreEpoch <= peer.CoreEpoch`, verified across Reward 2PC and `0xFFFFFFFF → 0x00000000` rollover). If both D3 images fail pool verification, `ColdLoadSelect` returns `V2_ERR_NO_VALID_IMAGE (9)` with `V2_DOM_D3_SEL = 0` without publishing partial state.
  - **Unchanged-record & forged-CRC16 safety (Sections 3–5)**: Proven that silently corrupting an unchanged committed record is NEVER legitimized across unchanged saves, directory-only swaps, unrelated mon edits, 2PC, or mirroring—its original checksum/parity contribution stays preserved and full cold load reconstructs its exact original bytes via XOR parity. Deliberately forging CRC16 on a tampered old record being removed produces a PoolCRC32 mismatch caught on cold load (never silently legitimized); corrupting baseline `Pool0CRC32`/`Parity0` is caught immediately by comprehensive source-envelope verification (`HeaderCRC16`/`BodyCRC32`) before touching the peer.
  - **Shared-record recovery & 92-state interrupted writeback sweep (Sections 6–7)**: Swept all 46 partial writeback states (`k = 0..45`) on BOTH normal Bank 2 `(0, 1)` AND Bank-1 overflow `(0, 198)` with zero-WRAM cold reboots; 92/92 recovered byte-identically and left BOTH `G` and `G-1` 100% healthy.
  - **Extended live assembly reference-model verification (Section 10)**: **2,500 live PyBoy assembly transitions** across 5 seeds (`0x52F1..0x52F5`), **480** bit-exact D3 commits, **167** cold-reboot XOR parity repairs — 100% PASS.
  - **Memory**: Linked SRAM unchanged (`32,743 / 32,768 B`, `25 B` free); 0 new linked WRAM/HRAM/ROM0; 44 B WRAM2 reserved; `StorageV2_Domains` = `2,873 B` ROMX (`75:668c..75:71c5`, `+139 B` for integrated pool verification & fallback).
- **S2f accepted (`9b56332d8`)**:
  - Implemented fixed-slot GF(2) incremental Pool CRC32, 45-byte XOR parity, and single-record erasure recovery (`engine/pc/storage_v2_pool_crc.asm`, **`1,267 B`** code + **`128 B`** GF(2) Matrix 13 = **`1,395 B`** ROMX, extending M9's `StorageCRC32ShiftMatrices` to `0..16,383 B` to cover Pool 0 max tail `8,865 B`), integrated into `StorageV2_CommitD3` in `tests/storage/storage_v2.gbc`.
  - **Generation-specific integrity semantics (Section 6)**: Each committed D3 image `I` hashes logical Pool 0 (`1..198` = `8,910 B`: Bank 2 `1..182`, Bank 0 ov `183..188`, Bank 1 ov `189..198`) and logical Pool 1 (`1..182` = `8,190 B`: Bank 3 `1..182`), where referenced slots contribute their raw 45 bytes and unreferenced slots contribute canonical `0x00^45`. Writing to unreferenced/working-only records NEVER invalidates `G` or `G-1`.
  - **Incremental update & anti-legitimization (Sections 7 & 9)**: `StorageV2_ApplyIncrementalPoolsToDraft` computes the symmetric difference `Bitmap(G) ⊕ Bitmap(W)` in WRAM5 `V2_BITMAP`, verifies 16-bit `PackedPC45_CRC16` on every added/removed record BEFORE XORing into `PoolCRC32` and `Parity` (refusing `CommitD3` with `V2_ERR_POOL_CORRUPT (11)` if any changed record is corrupt), and updates only changed slots. Fresh saves use full pool computation (`StorageV2_ComputeFullPoolIntegrity`).
  - **XOR parity recovery (Section 8)**: `StorageV2_VerifyAndRecoverPool` verifies both PoolCRC32 and Parity (with a `0.219f` fast path for empty pools) and reconstructs any single obliterated 45-byte record across Bank 2, Bank 0 ov, Bank 1 ov, or Bank 3 (even at 198/198 Pool 0 saturation), verifying BOTH reconstructed CRC16 AND reconstructed PoolCRC32 before writing back to SRAM. Rejects ≥2 damaged records, corrupted parity, and corrupted PoolCRC32 metadata with 0 SRAM writes.
  - **Principal S2f objective achieved**: 1-Pokémon PC edit delta at 360/360 full PC dropped from **`+45.2f`** (M9 full-pool rescan) to **`+0.703f`** (`+98,760 cyc`), removing **`44.5 frames` (`98.4%`)**! Directory-only swap delta = **`+0.000f`**.
  - **Memory**: Linked SRAM unchanged (`32,743 / 32,768 B`, `25 B` free); 0 new linked WRAM/HRAM/ROM0; 44 B WRAM2 reserved.
- **S2e-R approved (`cee511c26`)**:
  - **Resolved critical interleaved D2/D3 fallback compatibility bug (Sections 2 & 3)**: Confirmed that in unmodified S2e, an independent `CommitD2` at epoch `E+1` immediately after a Reward 2PC overwrote the only `D2` image at epoch `E` (`D2_peer`) while `D3_peer` remained at epoch `E`, which would orphan `D3_peer` if `D3_active` subsequently corrupted. Implemented **`StorageV2_EnsureD2FallbackSafe`** in `engine/pc/storage_v2_domains.asm` (`+177 B` ROMX, `0 B` SRAM/WRAM): whenever `(D3_SEL & 3) == 3 && (D2_SEL & 3) == 3 && D3A.CoreEpoch != D3B.CoreEpoch`, `CommitD2` atomically mirrors `D3_active → D3_peer` (`StorageV2_MirrorCoreAtomic`, never committing `W`!) BEFORE invalidating `D2_target`. Verified in both A/B orientations and across `0xFFFFFFFF → 0x00000000` rollover; steady-state overhead is only **`+192 cycles (+0.0014f)`** (`510,784 cyc = 3.637f`), while the rare first post-2PC facility save takes `25.537f` (once per reward claim).
  - **Reconciled atomic mirroring free-record accounting (Section 6)**: Verified `free_count = 380 - popcount(G ∪ G-1 ∪ W ∪ R)` at 360/360 full PC: no unsaved edits → `20`; 1 unsaved release (`W ⊂ G`, S2e case) → `20`; 1 distinct unsaved COW replacement (`|G ∪ W| = 361`) → `19`; 3 distinct unsaved replacements (`|G ∪ W| = 363`) → `17`; directory-only swap → `20`.
  - **Extended Schema v2 refusal (Section 8)**: Hardened `StorageV2_CheckSchemaCompatibility` with `StorageV2_HasValidV2Header` and `V2_ERR_UNSUPPORTED_FUTURE (10)`. Verified all-`0x00`, all-`0xFF`, M9 v1 `"JF16"` (`A=7`), future `"JF2C"` v2.1/v3.0/v9.9 (`A=10`), mixed v1 + torn v2 (`A=7`, 0 mutations), and explicit clean-start v2.0 replacement.
  - **Extended fault-injection & live reference verification (Sections 9 & 10)**: Chronological byte-boundary interrupted-write sweep with zero-WRAM cold reboots (`D1=28, D2=6, D3=8, Mirror=4, 2PC_P1=6, 2PC_P2=5` = **57 cold reboots PASS**) + **2,000 live PyBoy assembly domain transitions** across 4 seeds (`279` cold reboots, `110` single-image corruptions across D1/D2/D3, 0 global inconsistencies).
  - **Memory**: Linked SRAM unchanged (`32,743 / 32,768 B`, `25 B` free); 0 new linked WRAM/HRAM/ROM0; 44 B WRAM2 reserved; `StorageV2_Domains` = **`2,734 B`** ROMX (`75:5a2c..75:64da`).
- **S2e accepted (`1246817ab`)**:
  - Implemented isolated 3-Domain A/B save engine (`engine/pc/storage_v2_domains.asm`, **`2,557 B`** ROMX, `75:5a2c..75:6429`, reusing `engine/pc/storage_integrity.asm`'s 16×-unrolled `StorageCRC32` with zero duplication) in `tests/storage/storage_v2.gbc`.
  - **Domain binary headers**: D1 Options/RTC (`32 B`, `"JF2O"`, `Gen32`, `CRC32`, `$a5` commit), D2 Tower/Factory (`916 B`, `"JF2T"`, `Gen32`, `CoreEpoch32`, `CRC32`, `$a5` commit), D3 Core (`5,381 B`, `"JF2C"`, `Gen32`, `CoreEpoch32`, `BodyCRC32`, `HeaderCRC16`, `$a5` commit).
  - **Rollover-safe modular ordering & Epoch-Gated 2PC**: `StorageV2_CompareU32Mod` & `StorageV2_IncU32` verified across `$FFFFFFFE → $FFFFFFFF → $00000000 → $00000001`. `StorageV2_CommitTowerReward2PC` commits D2' (`CoreEpoch = E+1`) then D3' (`CoreEpoch = E+1`); `StorageV2_ColdLoadSelect` enforces modular `D2.CoreEpoch <= D3.CoreEpoch`, proving 0 reward loss and 0 duplication on mid-2PC power cut AND automatic D2 rollback when newest D3' becomes corrupt post-2PC.
  - **M1 Clean-Start Schema v1 refusal**: `StorageV2_CheckSchemaCompatibility` detects M9 v1 `"JF16"` in Bank 1 `$a000` or Bank 0 `$a600` and returns `V2_ERR_UNSUPPORTED_V1 (7)` with **0 bytes mutated across all 32 KiB SRAM**.
  - **Safe full-envelope atomic committed-image mirroring**: `StorageV2_MirrorCoreAtomic` replaces S2c's directory-only fixture with full 5,381-byte atomic `G → G-1` mirroring (validates `G`, invalidates `G-1` `$00`, copies without touching `W`, read-back verifies `BodyCRC32` + `HeaderCRC16`, flips `$a5`, rebuilds `sV2StorageAllocMap = G ∪ W`), reclaiming all 10 `G-1`-only records at 360/360 without ever committing `W`.
  - **Memory & carry-forward**: Linked SRAM unchanged (`32,743 / 32,768 B`, `25 B` free); 0 new linked WRAM0/WRAMX/HRAM/ROM0 (domain selectors placed in existing WRAM5 `$d55b..$d55f`); 44 B WRAM2 reserved. Carry forward `SearchOwnedSpecies` (`41.143f` worst-case) as mandatory S4/S5 optimization work.
- **S2d approved (`cdcd0eb8b`)**:
  - **Complete 16-box / 320-slot assumption audit (Section 5)**: Audited `constants/`, `ram/`, `engine/`, `home/`, and `data/`. Almost all gameplay-facing PC files (`bills_pc.asm`, `bills_pc_ui.asm`, `search_owned.asm`, `item_effects.asm`, `move_mon.asm`) already parameterize via `NUM_BOXES` and `MONS_PER_BOX` with **zero** 4-bit `wCurBox` truncation masks (`cp $10` in `bills_pc_ui.asm` is cursor row `$10` header boundary, unrelated to box count). Files requiring update at S3 activation: `constants/pokemon_data_constants.asm` (`NUM_BOXES = 18`), `data/pc/default_box_themes.asm` (add Box 17 `THEME_STEEL`, Box 18 `THEME_POKEDEX`), and S2e/S2f storage engine files (`ram/storage_images.asm`, `storage_transactions.asm`, `storage_working.asm`, `storage_references.asm`, `storage_cow.asm`, `storage_edits.asm`, `storage_production.asm`).
  - **Isolated 18-box / 360-slot PC directory & gameplay layer**: Implemented `engine/pc/storage_v2_dir.asm` (`660 B` ROMX, `75:5000..75:5294`) in `tests/storage/storage_v2.gbc`, providing `StorageV2_InitBoxes` (`"BOX 1"`..`"BOX 18"`, `THEME_STEEL` for Box 17, `THEME_POKEDEX` for Box 18), `StorageV2_BoxSlotToVirtual` (all 360 slots + bounds rejection), `StorageV2_StepCurBox` (`17→0` / `0→17` wrap), `StorageV2_Get/SetBoxName`, `StorageV2_Get/SetBoxTheme`, `StorageV2_FreeReserveEntries`, `StorageV2_CountOccupiedSlots`, `StorageV2_FindFreeSlot` (exact 4-state `NewStorageBoxPointer` contract distinguishing `c|z` logical PC 360/360 full from `c|nz` physical reserve exhausted), `StorageV2_Read/Write/Swap/ReleaseBoxSlot`, and 16-bit `StorageV2_SearchOwnedSpecies`.
  - **S2e sequencing boundary (Section 15)**: Full-game Bill's PC UI activation (`johtofrontier.gbc` / live `ForceGameSave` retry) couples directly to `ram/storage_images.asm` and `storage_transactions.asm` (M9 528 B single-domain layout); per Section 15, production save-domain wiring is deferred cleanly to S2e/S3 without premature coupling.
  - **Memory & ROM footprint**: Linked SRAM unchanged (`32,743 / 32,768 B`, `25 B` free); zero new linked WRAM/HRAM/ROM0; 44 B WRAM2 reserved; `engine/pc/storage_v2_dir.asm` = **`660 B`** ROMX.
- **S2c-R approved (`61e05020d`)**:
  - **M9 reserve-exhaustion & PC gameplay audit (Sections 2 & 3)**: Audited `engine/pc/bills_pc.asm` and `engine/pc/bills_pc_ui.asm`. M9 (`348` phys − `320` vis − `10` slack = `18` distinct full-PC unsaved COW edits) already uses the exact same `A = 1` refusal and player-facing `YesNoBox` prompt `BillsPC_MustSaveToContinue` (`"Save the game to do this?"` → `ForceGameSave` on Yes, clean abort on No). Candidate D (`380 − 360 − 10 = 10` distinct full-PC unsaved COW edits) introduces **no new gameplay restriction or semantic conflict**, only narrowing the full-PC unsaved distinct-COW runway from `18 → 10` in exchange for `+40` visible Pokémon while keeping all directory-only ops (box move, box swap, withdraw, release, party swap, box rename/theme, cancel) **100% unrestricted**.
  - **Incremental allocation maintenance & unchanged-record skip (Sections 3, 4 & 8)**: Added `StorageV2_IsRefInDirectory` / `StorageV2_IsRefProtected` (fast `O(360)` per-dir scan, `42,740 cyc = 0.304f` across all 3 full dirs) and `StorageV2_TryReclaimOldRef` (clears replaced/released physical bit ONLY when proven absent from `G`, `G-1`, and `W`, then refreshes `V2_ALLOC_CRC`), plus 45-byte unchanged-record comparison in `StorageV2_COWPutSlot` (0 allocations, `0.138f`, works even at `free == 10`) and inlined bit-marking in `StorageV2_CheckDirectoryReferences`.
  - **CRC16-collision destructive-reuse guard (Section 5)**: `StorageV2_COWPutSlot` now runs `StorageV2_IsRefProtected(new_p, new_e)` **independently against authoritative `G`, `G-1`, and `W` directories before writing a single byte to physical SRAM**. Even a deliberately crafted CRC16-CCITT collision on `sV2StorageAllocMap` (valid bit 7, valid tail bits, matching `V2_ALLOC_CRC`) is caught before any write (`V2_CORRUPT_DETECTS` incremented), triggers full map reconstruction, and never overwrites a protected record.
  - **Extended verification (Sections 6, 7 & 9)**: **10,000 live PyBoy assembly transitions** across 5 reproducible seeds (`0x52C1..0x52C5`, occupancies `0/180/320/348/355`) with periodic SRAM bitmap corruption, verifying exact incremental bitmap vs independent `RefOwnershipModel` AND full assembly reconstruction; interrupted COW transitions across all 5 power-cut points; 6-occupancy (`0/160/320/350/359/360`) repeated PC operation matrix (0 full rebuilds during 100 edits + 100 swaps).
  - **Memory & ROM footprint**: Linked SRAM ledger unchanged (`32,743 / 32,768 B`, `25 B` free); zero new linked WRAM/HRAM/ROM0; 44 B WRAM2 remains reserved; `engine/pc/storage_v2_alloc.asm` = **`1,809 B`** ROMX (`+333 B` vs S2c).
- **S2c accepted (`c12792a1e`)**:
  - Implemented isolated Candidate D SRAM-backed allocation bitmap (`sV2StorageAllocMap`, 48 B in SRAM Bank 1 `$bdfe..$be2d`), transient WRAM5 48 B `V2_BITMAP` (`$d512..$d541`), pool-agnostic 198/182 COW allocator, `V2_MIN_MONDB_SLACK = 10` reserve enforcement, directory-only release/swap (0 physical allocations), `StorageV2_AbortWorking`, and isolated `StorageV2_ReclaimPingPongSlack` fixture in `engine/pc/storage_v2_alloc.asm` (linked only in `tests/storage/storage_v2.gbc`).
  - **Cache corruption defense (Section 4)**: `sV2StorageAllocMap` is treated strictly as a reconstructible cache, guarded by `V2_ALLOC_STATUS` bit 7 **AND** a WRAM5 16-bit CRC16-CCITT (`V2_ALLOC_CRC` at `$d546..$d547`, computed via `PackedPC45_CRC16`) **AND** unused tail-bit verification (`byte 24 & $c0 == 0`, `byte 47 & $c0 == 0`). Zero extra SRAM and zero extra linked WRAM required. Fault injection (zeroing all 48 bytes, flipping protected bits across all 4 SRAM banks, forging tail bits) while bit 7 stays set is caught on every call (`V2_CORRUPT_DETECTS` incremented) and automatically reconstructed from validated `G ∪ G-1 ∪ W` before any reservation is permitted.
  - **Memory & ROM footprint**: Linked SRAM ledger unchanged (`32,743 / 32,768 B`, `5 / 16 / 2 / 2 B` free); zero new linked WRAM0/WRAMX/HRAM/ROM0; 44 B WRAM2 (`$d1d2..$d1fd`) remains reserved and untouched (verified by canary); `engine/pc/storage_v2_alloc.asm` = **`1,476 B`** ROMX (`75:48ef..75:4eb3`).
  - **Verification**: 10,000 seeded randomized transitions on independent `RefOwnershipModel` + 250 live PyBoy assembly transitions (with periodic silent SRAM bitmap corruption), Pool 0 (198/198) & Pool 1 (182/182) saturation, Bank-0/Bank-1 overflow allocation/reclamation/reuse, 360/360 full PC, 100 consecutive same-mon edits (min free = 19, 0 reclaims), 100 consecutive swaps/moves (0 allocations, works at `free == 10`), 11th distinct full-PC edit refusal (`A = 1`, no silent autosave), write-verify failure rollback, and active VBlank (`rIE = 1`) + WRAM-bank preservation.
  - **S2c isolated fixture note**: `StorageV2_ReclaimPingPongSlack` mirrors committed `G` directory → `G-1` directory without touching/committing `W`; full atomic A/B envelope sealing for `G → G-1` mirroring remains S2e work.
- **S2b approved (`16329521c`)**:
  - Implemented isolated Candidate D 4-bank SRAM layout (`constants/storage_v2_constants.asm`, `ram/storage_v2_layout.asm`) and 380-record overflow-aware address translator & raw/codec access fixtures (`engine/pc/storage_v2_pools.asm`) in a dedicated experimental cartridge `tests/storage/storage_v2.gbc` (leaving both `johtofrontier.gbc` and M9 `tests/storage/storage.gbc` untouched).
  - Exact linked SRAM map verified (`storage_v2.map`): Bank 0 `8,187/8,192` (`5 B` free), Bank 1 `8,176/8,192` (`16 B` free), Bank 2 `8,190/8,192` (`2 B` free), Bank 3 `8,190/8,192` (`2 B` free); Total `32,743 / 32,768 B` (`25 B` free).
  - ROMX footprint of `engine/pc/storage_v2_pools.asm`: **`239 B`** (`$4800–$48ef`); zero WRAM0/WRAMX/HRAM/ROM0 changes (44 B WRAM2 remains reserved).
  - All 380 physical records exhaustively verified for bank, start/end address, disjointness, overflow boundaries (`182→183`, `188→189`, `198→199`, `P1 182→183`), `PackedPC45` read/write integration, non-record SRAM canaries across all 4 banks, bank restoration, stack depth (`≤ 22 B`), and active VBlank (`rIE=1`).

## Prototype and acceptance evidence

### S3 internal checkpoints — not milestone acceptance

Latest checkpoint `0fdbe7703` follows TF/recovery checkpoint `0038384fb`. Real Game and Factory serializers now write intended bytes with whole-span XOR CRC streams; Factory context uses bitmap 0..17 and Game context bitmap 20..22, released after pool preparation. Dispatch owns 46..47. Source/selector/cache/witness state remains separate. Current suites: **106 S3 / 168 V2 / 303 legacy / 2 smoke passed**, no failures/skips/xfails. Production/legacy rebuild byte-identically. Exact three-repeat component measurements and fixture memory/hashes are in `tests/emulator/fixtures/s3_checkpoint_benchmarks.json`; latest Game owner 13.090f, raw Game 9.517f, stash 1.123f, raw TF 2.778f, isolated D2 with one canonical static snapshot 4.733f. Game/Factory fixture ROMX 26,684 B total (bank 117 15,902 B, bank 118 3,445 B), fixture ROM0 273 B including existing game far-call machinery; no allocated SRAM/WRAM/HRAM growth.

The independent S3 review exposed a real cross-domain recovery defect: paid Core E+1 plus damaged newest D2 restored old claimable D2 E. An actual assembled protocol/Game serializer/static-loader reproducer produced `(BP=1, TowerState=3)`; the actual receptionist branches state 3 to the payout script. Without changing D2<=Core or committed media, recovery now marks that strictly older claim as received, while same-epoch unpaid states remain claimable; missing both D2 envelopes clears untrusted working controls. Eight corruption/interruption/rollover cases pass. Actual script execution is still pending. Caller audit additionally found early point publication/pack-full retry exposure in the prize script, an old load-time received-to-won conversion, and incomplete scoped capture of the twelve track counters; these MUST be corrected during actual V2 integration. Initial Factory generation must atomically publish its two fresh snapshots together. These are concrete S3 correctness tasks, not reasons to repeat completed S2 investigations or request another major-milestone approval.

Owner authorised S3. Boundary checkpoint `58cf74bb6` adds guarded intended-byte overlays, frozen WRAM1/2 and constant streams, and the captured D3 commit entry; Game-owner checkpoint `9a194bf43` adapts the established frozen Game serializer/validator/static loader to the new offsets and checked intended-byte sink. Scratch aliases avoid persistent V2 selectors/cache state; two unused legacy session bytes are reused, 15/16 total while this adapter is active. Real BetterFarCall code is used in the two-bank owner fixture. Complete intended 2,934-byte payloads, mapped species words through 512, hidden contest owners and invalid-source refusal are verified. The static fixture's high-word live-load refusal is expected and asserted; actual dynamic live loading, remaining owners, full-game save/PC/UI/recovery integration and real game ISRs remain unverified.

Current verification: 62 S3 fixture tests (47 boundary + 15 Game), 168 V2 regressions, 303 legacy storage tests, 2 smoke tests plus compatibility probe pass. Shared-source production/legacy ROMs rebuild byte-identically. Three-repeat raw Game span costs 1,315,412 cycles / 9.366f; full static six-party Game serializer 1,814,640 / 12.920f; 261-byte WRAM2 stash span 155,344 / 1.106f. These are component costs, not complete save timings. Generic delta reading, canonical field shifts and staging remain material optimisation work; no integrated performance regression is accepted. See progress for exact remaining tasks and fixture memory. The benchmark footprint helper now counts all bank-117 map sections, including test code after DomainsEnd; historical S2g values are unchanged, but the S3 boundary fixture's correct bank use is 15,510 B, not the formerly reported 15,480 B. Game fixture: 24,777 B total ROMX, bank 117 15,527 B, owner bank 118 1,913 B; fixture ROM0 273 B includes the existing production far-call machinery. Linked RAM/SRAM/HRAM remain unchanged; no reserved WRAM2 use.

### S2g completed — independent technical acceptance, 2026-12-12

Code/benchmark checkpoint **`0d6f7d832`**, branch `research/storage-360`. **APPROVED FOR NEXT MILESTONE — no material correctness blockers identified in the isolated implementation.** Owner must approve S3 before integration begins. This recommendation accepts the S2g implementation, not final performance or full-game compatibility. Earlier projections and intermediate checkpoints below are historical.

Implementation: V2-only four-register CRC32 with 32-byte long/16-byte short kernels; eight-byte verified copy unrolling; skip only the 1,363 directory/mail bytes and 90 parity bytes that this prototype actually overwrites. D3 still copies its 3,571-byte inherited prefix and 325-byte suffix. Intended D3 CRC is derived from the fully validated source plus zero-initialised CRCs of fixed-position XOR differences, advanced by the exact number of trailing bytes. Leading/trailing zero delta arithmetic is skipped; interior gaps use the existing GF(2) helper. Fresh saves start with the independently known zero-body CRC. D2 applies the same linearity to its 14-byte header and 32 working Tower/Factory bytes. D2 still inherits team/offers/RNG/body epoch and copies the complete body before overlaying 32 bytes; removing that small redundant copy did not justify additional complexity.

Correctness review covered the complete diff from accepted `4def3f24c`, including constants, conditional shared CRC inclusion, callers, scratch ownership, error unwinding, selectors, generation/epoch handling, fixtures and benchmark tools. Expected CRCs come from validated source/intended working bytes, never by sealing arbitrary destination bytes. Every copied/overlaid byte is checked, and a final independent full SRAM checksum precedes atomic publication. Both full source verification and full destination verification remain. Pool CRC32, generation parity, CRC16, intended-record witnesses and independent ownership guards remain intact. Development verification caught incorrect baseline-parity sourcing and condition-flag handling; both were corrected before acceptance. Sparse-delta hashing occurs after writing/readback, so GF(2) scratch cannot change pending intended bytes. No work was moved into unrelated gameplay.

Verification: warning-free RGBDS 0.7.0 build; final `make storage-v2-test` **168 passed** (53.96s); `make test` **2 passed** plus production compatibility probe; `make storage-test` **303 passed**. No final failures/skips/xfails; existing SDL2 provider warning only. New tests exercise arbitrary CRC continuation, zero/short/tail/page boundaries, 32 KiB stable ROM/VRAM/SRAM input, full 8,910-byte cross-bank Pool-0 stream, active VBlank, independent zlib CRCs, random inherited fields and Mail, sparse deltas/gaps, and late corruption of five D3/six D2 regions. Immediate working-body and first/eighth unrolled-copy write faults refuse publication. A new fault hook initially used an unsupported paired-register property; corrected to D/E and rerun, then the full suite passed. Previous 240-transition intended-byte oracle, CRC16-valid addition collisions, 10,000 allocator transitions, 2,500 integrity transitions, 92 partial reconstruction states, rollover/2PC, automatic reclamation/stack canaries and fresh-emulator publication cuts remain passing. Chronological snapshot hooks follow the new writes/seal and preserve approximately 64-byte sampling; this is sampled assembly execution, not exhaustive CPU-cycle or physical cartridge fault coverage. Historical synthetic byte mixtures remain labelled as such. These are actual assembled-ROM emulator checks, supplemented by independent Python/zlib oracles, not full-game integration results.

Performance is recorded in `tests/emulator/fixtures/s2g_benchmarks.json`, reproduced with `.venv/bin/python tools/benchmark_s2g.py --output <path>`. It rebuilds accepted S2f-R in a temporary directory and requires exact SHA `89490c80…` before comparison. Three independent RTC-locked CGB double-speed repetitions at 140,448 cycles/frame; min=median=max for every row. Full counts/CRC sizes/intermediate occupancies are in the artifact. Representative exact medians:

| Isolated operation | Accepted S2f-R cycles / frames | S2g cycles / frames |
|---|---:|---:|
| CRC32 5,349 bytes | 833,912 / 5.938 | 661,648 / 4.711 |
| D1 options | 23,180 / 0.165 | 22,328 / 0.159 |
| D1 RTC | 23,196 / 0.165 | 22,344 / 0.159 |
| D2 Tower / Factory | 541,652 / 3.857; 541,668 / 3.857 | 356,708 / 2.540; 353,760 / 2.519 |
| D3 unchanged 0 / 160 | 3,510,752 / 24.997; 3,792,992 / 27.006 | 2,249,928 / 16.020; 2,532,168 / 18.029 |
| D3 unchanged 320 / 360 | 4,078,648 / 29.040; 4,150,328 / 29.551 | 2,817,824 / 20.063; 2,889,504 / 20.573 |
| D3 directory-only, 360 | 4,150,372 / 29.551 | 2,933,116 / 20.884 |
| D3 1 / 5 / 10 edits, 360 | 4,265,580 / 30.371; 4,747,788 / 33.805; 5,307,024 / 37.786 | 3,055,628 / 21.756; 3,591,100 / 25.569; 4,139,852 / 29.476 |
| D3 overflow replacement | 4,235,960 / 30.160 | 3,075,020 / 21.894 |
| D3 all 360 newly added | 29,179,692 / 207.762 | 27,647,948 / 196.855 |
| First empty D3 | 5,743,780 / 40.896 | 4,554,284 / 32.427 |
| Atomic mirror, 360 | 2,895,352 / 20.615 | 2,414,776 / 17.193 |
| Reward 2PC, 360 | 4,829,944 / 34.390 | 3,480,164 / 24.779 |
| First D2 after reward coordination | 3,437,424 / 24.475 | 2,758,392 / 19.640 |
| Reserve refusal / save-and-retry | 48,544 / 0.346; 8,380,352 / 59.669 | 48,544 / 0.346; 6,735,116 / 47.955 |
| Committed / working COW replacement | 154,840 / 1.102; 254,864 / 1.815 | 153,652 / 1.094; 252,488 / 1.798 |
| Working release | 116,188 / 0.827 | 115,000 / 0.819 |
| Cold load, 0 / 360 | 2,360,940 / 16.810; 9,713,244 / 69.159 | 1,923,396 / 13.695; 8,824,260 / 62.829 |
| Cold one-record repair / image fallback, 360 | 9,755,288 / 69.458; 9,472,020 / 67.441 | 8,865,116 / 63.120; 8,583,036 / 61.112 |

Cold rows start with two valid domain images and clear all WRAM; earlier single-image empty-load results are different fixtures. Working COW costs depend on physical slot and ownership state; compare only the paired rows. One-byte CRC microbenchmark regresses **808 -> 1,024 cycles** (216 cycles, 0.00154f) due to four-register setup; all measured save operations improve. There is no material operation-level regression.

Final three-repeat nested D3 profile (`tools/profile_s2g.py`): total **2,889,524 cycles / 20.574f**, source validation exclusive 123,512, two full CRC updates 1,322,640, verified copies 343,716, working compare/write 331,752, pool/witness work 265,032, seal exclusive 7,896, ownership rebuild 371,316, other 123,660. The 20-cycle difference from the paired benchmark is fixture/call-state overhead, not timing variance within a repeated fixture. Full checksum passes alone cost **9.417f** with this kernel; therefore the original 4f and intermediate 8–10f goals cannot be reached merely by eliminating more copies with this kernel and the required two passes. A straightforward three-computation streaming implementation measured 25.695f and was superseded by the safe source-delta derivation. Larger unrolling/tables compete with the remaining ROMX bank space; no capacity or memory exception was taken. S5 should investigate faster checksum implementations/bank placement and batching dense changed-record contributions rather than per-record GF(2)/root scans, retaining independent intended-byte protection. No projected alternative is represented as measured performance.

Original `c543b0a3a` complete manual saving remains the target: approximately 4f isolated / 5f live versus M9 23–24f / 26–27f; original options 788 cycles, original facility operations 296–16.6k cycles versus M9 about 17–18f. V2 D1 is sub-frame and D2 much cheaper than M9, but original facility latency is not restored. Prototype D3 excludes full-game WRAM capture and save UI, so component-to-full-operation speedup is not established. All-360-additions at 196.855f is a measured adverse case, not hidden by typical unchanged results. Full pool cold-load verification, worst-case owned-species search (previously 41.143f), actual PC navigation and real interrupt/hardware compatibility remain S3/S4/S5/S6 work.

Memory: ROMX bank 117 **13,363 -> 14,970 B used (+1,607 B), 1,414 B free** including alignment. ROM0/SRAM/linked WRAM/HRAM **+0 B**, ROM capacity unchanged. Existing 1,024-byte CRC table retained; growth is code/unrolling. Five additional legacy session bytes (flags + draft CRC) are reused; together with the existing eight witness bytes this uses **13/16 existing WRAM5 session bytes**, exclusively owned by V2 while legacy transactions are inactive. CRC kernel uses at most four stack words including bookkeeping/temporary source, versus two in the old kernel; no stack allocation increase. Existing automatic-reclamation bottom-64-byte canaries pass within the 255-byte stack; actual game ISR nesting remains to audit in S3. SRAM **32,743/32,768 B**, bank free **5/16/2/2**, reserved 44 B WRAM2 untouched. Fixture SHA **`df94ebbcf45a003b865109504db8fd2f6ecf7514b401c0340c5ab6b579dae412`**; production and legacy fixture remain byte-identical to accepted baselines. No personal saves, merges or pushes.

### Historical S2g implementation checkpoints — authorisation and baseline profile

Owner approved S2f-R and the temporary experimental costs, and authorised S2g on 2026-12-12. S3 remains gated. `tools/profile_s2g.py` observes stack-validated entry/return boundaries, with nested inclusive/exclusive exact cycles; counts exclude each caller's CALL instruction. Three RTC-locked CGB double-speed repetitions agree exactly at checkpoint `4def3f24c`:

| Unchanged 360-mon D3 stage | Inclusive cycles | Exclusive cycles |
|---|---:|---:|
| Three `StorageCRC32Update` calls | 2,500,752 | 2,500,752 |
| Source `ValidateD3` (includes one CRC) | 957,096 | 123,512 |
| Three verified SRAM copies | 760,432 | 760,432 |
| Incremental pool update / witness comparison | 262,912 | 262,912 |
| Seal / destination verification (includes two CRCs) | 1,675,272 | 8,104 |
| Allocation ownership rebuild | 371,316 | 371,316 |
| Outside tracked routines | — | 123,344 |
| **Total** | **4,150,372 (29.551f)** | **4,150,372** |

CRC is already table-driven (four aligned 256-byte planes, 16-byte unrolling), not bitwise. Investigate four-register CRC state to reduce memory traffic, then streamed intended-output CRC with mandatory final SRAM readback. The prototype currently overwrites only directory/mail (1,363 B) and parity (90 B); the historical 4,939 B figure includes full-game WRAM overlays not yet integrated and must not be assumed here. Inherited game/palette/stash/RNG/Hall/Link/Crystal data must remain intact. Record new evidence and the owner S3 gate at completion.

First optimisation: V2-only four-register CRC32 (`storage_crc32_v2.asm`), selected by the isolated driver. Each byte keeps all CRC state in BC/DE and borrows HL for lookup with a stack-saved source; chunk bookkeeping uses the existing stack. No extra RAM or DI. Three 5,349-byte update calls fall **2,500,752 -> 2,039,916 cycles (18.4%)**; unchanged full-PC D3 **4,150,372 -> 3,689,536 cycles (29.551 -> 26.270f)**. `make storage-v2-test`: **140 passed**, including 28 new known-answer/random/continuation/boundary cases, zero-length, 8 KiB SRAM and full 16 KiB stable ROMX input, and an 8 KiB CGB double-speed update spanning active VBlank interrupts. GF(2) pool equivalence/recovery tests remain passing. Production and legacy fixture hashes remain unchanged. An exploratory short IRQ invocation after an LCD-off call hangs both the rebuilt old control and revision in the existing harness; the long active-IRQ test and existing COW IRQ test pass. No new IRQ regression was identified; actual game ISR integration remains S3 work.

D3 intended-output checkpoint: a simple streamed checksum still performs three full CRC computations and measured only **25.695f**. Instead the implemented path derives the intended body CRC from the fully verified source CRC and fixed-position XOR differences: directory/mail is compared and written in 32-byte chunks, zero-prefix arithmetic is skipped, and changed generation parity is patched from old/new WRAM parity. Only directory/mail and parity copies actually overwritten by this prototype are removed. Fresh saves use the independently known CRC of a zero body, plus the same deltas. Final full SRAM CRC readback and all byte-write checks remain. Five further existing session bytes (flags + draft CRC) are reused; no linked memory growth. Paired data/fault tests preserve random Game/RNG/palette/cursor/stash/Hall/Link/Crystal bytes, random Mail, and reject late corruption of every body span before marker publication. Updated assembly-snapshot hooks follow the new sealing/write entries.

Three-repeat unchanged full-PC profile at this checkpoint: **3,017,800 cycles / 21.487f**, with only two 5,349-byte full CRC updates (**1,359,944 cycles** total); source validation exclusive 123,512, three inherited/header copies 442,224, compared working-body writing 324,216, pool/witness handling 265,032, seal overhead 7,896, allocation rebuild 371,316, other work 123,660. Targeted domain/pool/reference tests **12 passed**, and new body plus S2f-R review tests **54 passed**. Continue scoped-save and copy/CRC-loop tuning before final broad S2g verification.

D2 checkpoint: similarly derive the intended options-independent facility envelope CRC from its validated source, patching the 14-byte header and 32 working Tower/Factory bytes; fresh commits start from the independent zero-envelope CRC. Keep source verification, byte comparisons, final full readback and epoch-gated coordination. Team/offers and RNG/body epoch bytes remain inherited intact (no layout/semantic changes). Three-repeat normal D2 **373,548 cycles / 2.660f**, compared with approved S2f-R approximately **3.86f**. Domain/rollover/recovery suites **15 passed**; body/inherited-data/late-write corruption and prior review cases are rerun. Two 910-byte verification passes and inherited copying remain bottlenecks.

### S2f-R revised implementation and independent review — 2026-12-12

Implementation/test/benchmark checkpoint: `22a6f929e`.

**Recommendation: CONDITIONAL APPROVAL.** No material correctness defect remains identified in the reviewed isolated implementation. Owner approval is required for the temporary measured performance costs and to begin S2g; this is not S3 readiness or final performance acceptance. Implementation and technical supervision are now performed in this session, with owner approval at each major milestone.

**Correctness argument and review scope.** For pool `p`, the working witness is `E_p = XOR C_p(r, intended_bytes)` over physical refs in `W minus active G`, using the existing fixed-slot zero-init CRC32 contribution. COW captures intended WRAM bytes after successful physical write/readback. Removing/replacing a working-only ref XORs its current contribution out; if those bytes were damaged, the resulting residual is detected on save rather than silently discarded. Swaps preserve the set. Fresh and incremental saves compare actual new contributions to the independent witness before sealing/publication; they never reinitialise it from uncommitted SRAM. Init/verified load/abort/successful commit reset it; mirror does not. This retains CRC32's existing collision model, not a cryptographic guarantee. Unchanged G metadata is inherited, so silently corrupted unchanged records cannot become a new expected baseline. CRC16-invalid changed records are refused; CRC16-valid damaged committed removals retain the existing pool-mismatch/fallback/safe-refusal protection.

The complete assembly/test diff was reviewed against `75b6a23d1`, including the original S2f-R diff against `9b56332d8`, scratch lifetimes, A/B marker ordering, bank/stack restoration and witness lifecycle. Cross-bank output is now compared against staging before a later checksum could legitimise a failed write. Direct semantic/header/pool metadata writes and marker invalidation are checked; final destination CRC/marker verification remains. Mirror validates the copied source checksums with commit marker zero, then publishes, instead of resealing a corrupt copy. Automatic COW reclamation now uses that full atomic mirror and saves/restores the 64-byte staging region on the existing stack; it cannot commit W. Invalid physical refs cannot reach bitmap reclamation. D1's source selector now retains bit 7 before validity masking. These are isolated fixes; full-game caller/ISR lifetime audits remain required in S3.

**Evidence.** The independent review test module now has 47 cases: intended-byte lifecycle oracle (240 transitions), 14 CRC16-collision additions across main/overflow/Pool-1 boundaries, damaged working removal, direct/copy write failures, ignored marker invalidations, late mirror corruption, D1 alternation/source checks, invalid-ref non-mutation, actual automatic reclamation/stack canaries, six fresh-emulator publication snapshots and three sampled chronological write-snapshot suites. The latter recover **111 D3 / 88 mirror / 128 reward-2PC states** atomically. Existing 92 partial reconstruction states and 2,500 integrity transitions also run with all WRAM cleared on cold loading. The historical 57-state S2e-R test is a sorted-address synthetic mixture test, not chronological power-cut proof; its name/docstring now say so. No expected failure is hidden as a pass.

**Paired performance control.** `.venv/bin/python tools/benchmark_s2fr_revision.py` rebuilds `75b6a23d1` in a temporary directory, asserts original fixture SHA `1080a5484279883c0c06f909e61440802354482dbbb8242a76f28cf75309fe88`, and compares both ROMs with one harness/identical intended records. RTC halted with time registers zero; CGB double speed `140,448 cyc/f`; three independent repetitions. In every cell below **min = median = max**; values are measured cycles (equivalent elapsed frames), not projections.

| Isolated operation | Before cycles (frames) | Revision cycles (frames) |
|---|---:|---:|
| Empty first D3 image | 5,259,016 (37.445) | 5,743,780 (40.896) |
| 360 additions after an empty committed image (bulk worst-case setup) | 23,771,840 (169.257) | 29,179,692 (207.762) |
| Full-PC unchanged D3 | 3,925,080 (27.947) | 4,150,372 (29.551) |
| Directory-only D3 | 3,925,036 (27.947) | 4,150,328 (29.551) |
| One distinct edit D3 | 4,025,016 (28.658) | 4,265,608 (30.371) |
| Five distinct edits D3 | 4,445,592 (31.653) | 4,747,824 (33.805) |
| Ten distinct edits D3 | 4,926,984 (35.080) | 5,306,908 (37.786) |
| Atomic full-PC committed mirror | 3,441,076 (24.501) | 2,895,364 (20.615) |
| Committed-record COW replacement | 102,888 (0.733) | 154,832 (1.102) |
| Working-only COW replacement | 151,084 (1.076) | 242,492 (1.727) |
| Working-only release | 56,020 (0.399) | 114,816 (0.817) |
| Committed-reference release | 8,216 (0.058) | 9,268 (0.066) |

The unchanged-save increase is approximately 1.604f, mainly per-byte copy/readback verification (`6,720 copied bytes * 32 additional cycles = 215,040 cycles`) plus small metadata/witness checks. The one-edit incremental save delta remains small, **0.820f** versus **0.712f** in this exact paired fixture. Witness capture adds work to the related record mutation itself; no work is shifted into idle gameplay/navigation. Working-only replacement must also remove its previous contribution. Bulk 360-add saves expose root-membership scan cost; this is a real worst-case regression, not an ordinary unchanged save. Mirror becomes faster because validation against inherited CRCs removes resealing work while preserving source and destination checks. The old S2c-R direct allocator fixtures do not set domain selectors, so their post-revision COW timings are not representative of the domain-enabled working-witness paths; use the paired domain-enabled benchmark above.

Original complete isolated manual saving remains about **4 frames**, accepted M9 about **23–24 frames** (live about 5 and 26 respectively). V2 currently measures a prototype D3 routine; full-game WRAM capture and actual manual-save UI are not integrated. Consequently none of these component measurements demonstrates restored live/manual saving speed, and no component-to-full-operation speedup is claimed. S2g must address the remaining envelope CRC passes, verified copy cost, changed-ref membership scans and GF(2) work before any production activation. Owned-species searching and full pool/cold-load latency remain mandatory later work. No checksum semantics or rejected warm-session policy changed.

**Exact memory comparison from linked symbols.** Control and revision share the same RAM object/layout; no SRAM/WRAM/HRAM/ROM0 allocation changes. Symbols give: pools 239 -> 239 B; allocator 1,809 -> 1,946 B; directory 660 -> 663 B; pool-integrity code/data after Matrix 13 1,253 -> 1,452 B; domains 2,873 -> 3,040 B. Net ROMX bank 117 use **12,741 -> 13,363 B (+622 B)** including **+116 B alignment padding**, leaving **3,021 B** in that bank. This corrects older prose footprint estimates; the symbol-derived control reproduces the exact original ROM hash. Eight existing WRAM5 session bytes `$d7e0..$d7e7` have new exclusive V2 ownership; no extra linked bytes. Extra 64 B temporary stack staging stays within the existing 255 B stack (bottom-64-B canaries tested); real-game interrupt-stack coverage remains S3 work. The SRAM ledger remains 8,187/8,176/8,190/8,190 B, total 32,743 B; 44 B WRAM2 remains reserved. Production ROM and migration references remain unchanged.

Build/test commands: `make tests/storage/storage_v2.gbc`; `make storage-v2-test`; `make test storage-test`; paired benchmark command above. Final suite totals and checkpoint are recorded in `STORAGE_PROGRESS.md`. Revision fixture SHA: `89490c8028e0201d0df20813b0e8b8a50bfd3e5dd0da60ed6fc7ab03a519baa4`.

- **S2f-R integrated cold-load & 2PC benchmarks (3 repeats, CGB double speed = `140,448 cyc/f`, zero jitter)**:

| Routine | Min / Med / Max cyc | Equiv frames | Notes |
|---|---:|---:|---|
| `StorageV2_ColdLoadSelect` (Integrated, 0 mon) | `1,267,192` | `9.022f` | Full D1+D2+D3 + `VerifyBothPools` fast path (`≤20f` target met!) |
| `StorageV2_ColdLoadSelect` (Integrated, 360 mon) | `9,515,636` | `67.752f` | Full D1+D2+D3 + all 360 records CRC16 + Pool0/1 CRC32 + Parity (**6.2f faster** than M9 320-mon `74f`!) |
| `StorageV2_ColdLoadSelect` (360 mon + OvB1 repair) | `9,535,868` | `67.896f` | `+0.144f` to reconstruct & write back obliterated Bank-1 overflow record |
| `StorageV2_CommitTowerReward2PC` (360 mon w/ pools) | `4,436,084` | `31.585f` | Unfused 3-pass envelope CRC32 (S2g acceleration target) |

- **S2f-R commands & verification results**:
  - `make tests/storage/storage_v2.gbc` → RGBDS 0.7.0 zero warnings, SHA-256 `1080a5484279883c0c06f909e61440802354482dbbb8242a76f28cf75309fe88`.
  - `make storage-v2-test` → **65/65 PASSED** (`test_s2f_r_verify.py` 6/6 + all S2a–S2f) in `42.35s`.
  - `make test` → probe + **2/2 PASSED** (`19.81s`); `make storage-test` → **303/303 PASSED** (`67.26s`).
  - `sha256sum johtofrontier.gbc` → `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (byte-identical).

- **S2f Pool CRC32, XOR Parity & Save Benchmarks (3 repeats, CGB double speed = `140,448 cyc/f`, zero jitter; unfused 3-pass envelope CRC32 pending S2g)**:

| Routine | Min / Med / Max cyc | Equiv frames | Notes |
|---|---:|---:|---|
| `StorageV2_VerifyAndRecoverPool` (Empty Pool 0 fast) | `30,792` | `0.219f` | Direct empty-CRC32 + zero-parity check |
| `StorageV2_SlotCRC32Contribution` (P0 slot 1 / 198) | `36,332` / `8,236` | `0.259f` / `0.059f` | Worst-case 8,865 B GF(2) shift vs 0 B shift |
| `StorageV2_VerifyAndRecoverPool` (Full P0 198 / P1 162) | `3,723,152` / `3,233,692` | `26.509f` / `23.024f` | Full cold-load pool verify + CRC16 on all refs |
| `StorageV2_VerifyAndRecoverPool` (Recover P0 OvB1 198) | `3,743,376` | `26.653f` | Reconstructs obliterated Bank-1 overflow record |
| `StorageV2_CommitD3` (360/360 Unchanged PC) | `3,925,080` | `27.947f` | Baseline unfused 3-pass envelope (S2g target) |
| `StorageV2_CommitD3` (360/360 Dir-only Swap) | `3,925,036` | `27.947f` | **`+0.000f` delta** (0 dirty pool slots) |
| `StorageV2_CommitD3` (360/360 1-Mon PC Edit) | `4,023,840` | `28.650f` | **`+0.703f` delta** vs M9 **`+45.2f`** (**64× faster!**) |
| `StorageV2_CommitD3` (360/360 5-Mon / 10-Mon Edit) | `4,446,964` / `4,930,708` | `31.663f` / `35.107f` | `+3.716f` / `+7.160f` incremental delta |

- **S2f commands & verification results**:
  - `make tests/storage/storage_v2.gbc` → RGBDS 0.7.0 zero warnings, SHA-256 `4c05f613c3454894281287ba9fe4108187ea46e75a158876653fa9a14ce0befe`.
  - `make storage-v2-test` → **59/59 PASSED** (`test_s2f_pool_crc_parity.py` 5/5 + all S2a–S2e-R) in `28.37s`.
  - `make test` → probe + **2/2 PASSED** (`19.88s`); `make storage-test` → **303/303 PASSED** (`67.30s`).
  - `sha256sum johtofrontier.gbc` → `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (byte-identical).

- **S2e-R complete domain & occupancy benchmarks (3 repeats, CGB double speed = `140,448 cyc/f`, zero jitter; excludes S2f Pool CRC32/parity)**:

| Routine | Min / Med / Max cyc | Equiv frames | Notes |
|---|---:|---:|---|
| `StorageV2_CommitD1` (Options/RTC 32 B) | `21,028` | `0.150f` | Sub-frame preserved (**~100× faster** than M9) |
| `StorageV2_CommitD2` (Steady-state 916 B) | `510,784` | `3.637f` | Only **`+192 cyc (+0.0014f)`** for `EnsureD2FallbackSafe` |
| `StorageV2_CommitD2` (First post-2PC coordinated) | `3,586,640` | `25.537f` | Rare once-per-reward atomic D3 mirror before D2 write |
| `StorageV2_CommitD3` (0 / 160 / 320 / 360 mon) | `3,212,532` / `3,414,132` / `3,618,172` / `3,669,372` | `22.873f` / `24.309f` / `25.762f` / `26.126f` | Unfused 3-pass CRC32 (S2f/S2g fused target `≤10f`) |
| `StorageV2_MirrorCoreAtomic` (0 / 360 mon) | `3,075,604` / `3,441,076` | `21.899f` / `24.501f` | Full 5,381 B atomic `G → G-1` mirror |
| `StorageV2_ColdLoadSelect` (0 / 360 mon) | `2,101,764` / `2,558,604` | `14.965f` / `18.217f` | Domain A/B selection + dir/mail restore + alloc rebuild (excl. S2f pool verify) |
| `StorageV2_ColdLoadSelect` (Corrupt newest D3, 360) | `2,317,520` | `16.501f` | Clean fallback to peer D3 + compatible D2 |

- **S2e-R commands & verification results**:
  - `make tests/storage/storage_v2.gbc` → RGBDS 0.7.0 zero warnings, SHA-256 `bd58fb47fb94afd02acb81d230fb9ee5b4cd136acda88b1c0c0efc27eba0d2f6`.
  - `make storage-v2-test` → **54/54 PASSED** (`test_s2e_r_verify.py` 9/9 + all S2a–S2e) in `25.44s`.
  - `make test` → probe + **2/2 PASSED** (`19.61s`); `make storage-test` → **303/303 PASSED** (`66.71s`).
  - `sha256sum johtofrontier.gbc` → `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (byte-identical).

- **S2e 3-domain save & cold-load benchmarks (3 repeats, CGB double speed = `140,448 cyc/f`, zero jitter)**:

| Routine | Min / Med / Max cyc | Equiv frames | Notes |
|---|---:|---:|---|
| `StorageV2_CheckSchemaCompatibility` | `448` | `0.003f` | M1 v1 `"JF16"` detection, 0 SRAM writes |
| `StorageV2_CommitD1` (Options + RTC, 32 B) | `21,028` | `0.150f` | **~100× faster than M9** (`14–15f`), sub-frame! |
| `StorageV2_CommitD2` (Tower + Factory, 916 B) | `510,592` | `3.635f` | **~5× faster than M9** (`17–18f`); unfused CRC32 |
| `StorageV2_CommitD3` (Core 5,381 B, 0 mon) | `3,212,532` | `22.873f` | Unfused 3-pass CRC32 (src + seal + verify); S2f/S2g fused target `≤10f` |
| `StorageV2_MirrorCoreAtomic` (5,381 B, 0 mon) | `3,075,604` | `21.899f` | Full-envelope atomic `G → G-1` mirror (never commits `W`) |
| `StorageV2_CommitTowerReward2PC` (D2 + D3) | `3,723,416` | `26.511f` | Atomic 2PC across rollover (`CoreEpoch = E+1`) |
| `StorageV2_ColdLoadSelect` (3 domains, 0 mon) | `2,250,664` | `16.025f` | Full A/B validation across D1+D2+D3 + alloc rebuild (`≤20f` target met!) |

- **S2e commands & verification results**:
  - `make tests/storage/storage_v2.gbc` → RGBDS 0.7.0 zero warnings, SHA-256 `981d502395b54d8c10c5ad3aef3eb0c4a7b64117bce9b6134a01828c4b648df8`.
  - `make storage-v2-test` → **45/45 PASSED** (`test_s2a` 14 + `test_s2b` 5 + `test_s2c` 8 + `test_s2c_r_verify` 6 + `test_s2d_18box_pc` 6 + `test_s2e_domains_2pc` 6) in `15.93s`.
  - `make test` → probe + **2/2 PASSED** (`20.09s`); `make storage-test` → **303/303 PASSED** (`67.09s`).
  - `sha256sum johtofrontier.gbc` → `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (byte-identical).

- **S2d gameplay-facing PC benchmarks at 360/360 full PC (3 repeats, CGB double speed = `140,448 cyc/f`, zero jitter)**:

| Routine | Min / Med / Max cyc | Equiv frames | Notes |
|---|---:|---:|---|
| `StorageV2_InitBoxes` (18 boxes) | `16,920` | `0.120f` | Names `"BOX 1"`..`"BOX 18"` + 18 default themes |
| `StorageV2_BoxSlotToVirtual` (Box 18 Slot 20) | `236` | `0.002f` | 1-based `(18, 20)` → `359` w/ bounds check |
| `StorageV2_GetBoxName` / `GetBoxTheme` (Box 18) | `724` / `280` | `0.005f` / `0.002f` | Sub-millisecond box header metadata |
| `StorageV2_CountOccupiedSlots` (360) | `16,832` | `0.120f` | Scans all 18 boxes × 20 slots |
| `StorageV2_FreeReserveEntries` (360) | `30,848` | `0.220f` | `StorageProdFreeEntries` V2 equivalent |
| `StorageV2_FindFreeSlot` (Full 360 / Wrap to Box 18) | `21,612` / `52,520` | `0.154f` / `0.374f` | `c\|z` logical full vs `nc\|nz` wrap + reserve check |
| `StorageV2_ReadBoxSlot` (Box 18 Slot 20) | `16,528` | `0.118f` | Overflow-aware raw read + `PackedPC45_Decode` |
| `StorageV2_WriteBoxSlot` (Unchanged / COW 360) | `20,852` / `120,944` | `0.148f` / `0.861f` | Sub-frame COW w/ pre-write `IsRefProtected` guard |
| `StorageV2_SwapBoxSlots` (Box 17 ↔ Box 18, 360) | `128,112` | `0.912f` | Sub-frame, 0 physical allocations |
| `StorageV2_ReleaseBoxSlot` (Box 18 Slot 20, 360) | `58,776` | `0.418f` | Sub-frame, 0 physical allocations |
| `StorageV2_SearchOwnedSpecies` (Worst 360, sp=512) | `5,778,420` | `41.143f` | Full 360-mon CRC16-verified 16-bit decode scan |

- **S2d commands & verification results**:
  - `make tests/storage/storage_v2.gbc` → RGBDS 0.7.0 zero warnings, SHA-256 `4d7435125d4774f9bfd093c6738cb1dbfa80e4d68bd5e4a4ab19417c4ae7c63a`.
  - `make storage-v2-test` → **39/39 PASSED** (`test_s2a` 14 + `test_s2b` 5 + `test_s2c` 8 + `test_s2c_r_verify` 6 + `test_s2d_18box_pc` 6) in `15.95s`.
  - `make test` → probe + **2/2 PASSED** (`20.52s`); `make storage-test` → **303/303 PASSED** (`63.87s`).
  - `sha256sum johtofrontier.gbc` → `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (byte-identical).

- **S2c-R before-and-after benchmarks at 360/360 full PC (3 repeats, CGB double speed = `140,448 cyc/f`, zero jitter)**:

| Routine | S2c (`c12792a1e`) cyc (f) | S2c-R cyc (f) | Speedup / Notes |
|---|---:|---:|---|
| `StorageV2_COWPutSlot` (unchanged mon) | `674,200` (`4.800f`) | `19,440` (`0.138f`) | **34.7× faster** (0 allocs, works at `free == 10`) |
| `StorageV2_COWPutSlot` (replace committed) | `674,200` (`4.800f`) | `102,956` (`0.733f`) | **6.55× faster** (sub-frame, w/ pre-write guard) |
| `StorageV2_COWPutSlot` (replace working-only) | `674,200` (`4.800f`) | `150,808` (`1.074f`) | **4.47× faster** (reclaims old working-only ref) |
| `StorageV2_ReleaseWorkingSlot` (committed retained) | `623,988` (`4.443f`) | `7,932` (`0.056f`) | **78.7× faster** (sub-frame incremental) |
| `StorageV2_ReleaseWorkingSlot` (working reclaimed) | `623,988` (`4.443f`) | `55,740` (`0.397f`) | **11.2× faster** (sub-frame incremental) |
| `StorageV2_SwapWorkingSlots` (360 mon) | `207,088` (`1.474f`) | `124,364` (`0.885f`) | **1.67× faster** (`≤ 1.0f` target met w/ full preflight) |
| `StorageV2_BuildAllocationMap` (360 mon) | `617,988` (`4.400f`) | `370,812` (`2.640f`) | **1.67× faster** (`−247k cyc`, inlined bit-mark) |
| `StorageV2_AbortWorking` / `ReclaimPingPongSlack` | `670,040` (`4.771f`) | `423,368` (`3.014f`) | **1.58× faster** |
| `StorageV2_IsRefProtected` (absent worst-case 360) | N/A | `42,740` (`0.304f`) | Independent 3-dir scan (closes CRC16 collision gap) |

- **S2c-R commands & verification results**:
  - `make tests/storage/storage_v2.gbc` → RGBDS 0.7.0 zero warnings, SHA-256 `b252bc2c2a1bf6e1d56907265d3ead47014aadeefed61b240ccc79b985af8a92`.
  - `make storage-v2-test` → **33/33 PASSED** (`test_s2a` 14 + `test_s2b` 5 + `test_s2c` 8 + `test_s2c_r_verify` 6, incl. 10,000 live PyBoy transitions) in `13.93s`.
  - `make test` → probe + **2/2 PASSED** (`18.31s`); `make storage-test` → **303/303 PASSED** (`63.65s`).
  - `sha256sum johtofrontier.gbc` → `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (byte-identical).

- **S2c isolated allocation & COW benchmarks (3 repeats, CGB double speed = `140,448 cyc/f`, locked RTC, zero variance)**:

| Routine | Min / Med / Max cyc | Equiv frames | Notes |
|---|---:|---:|---|
| M9 `StorageCheckReferences` (0 mon, 16-box) | `24,300` | `0.173f` | M9 baseline in `storage.gbc` |
| M9 `StorageReserveCOWEntry` (0 mon, WRAM2, no CRC) | `54,436` | `0.388f` | M9 baseline in `storage.gbc` |
| S2c `StorageV2_VerifyOrRebuildAllocMap` (cache hit) | `5,556` | `0.040f` | Full 48 B CRC16-CCITT + tail-bit check |
| S2c `StorageV2_ReserveCOWEntry` (Pool 0 slot 1) | `49,600` | `0.353f` | **−4,836 cyc (−8.9%) faster than M9** w/ CRC16 guard |
| S2c `StorageV2_ReserveCOWEntry` (P0 B0 ov 183) | `43,080` | `0.307f` | Sub-frame overflow allocation |
| S2c `StorageV2_ReserveCOWEntry` (P0 B1 ov 189) | `42,864` | `0.305f` | Sub-frame overflow allocation |
| S2c `StorageV2_ReserveCOWEntry` (Cross-Pool 1 slot 1) | `42,508` | `0.303f` | Pool 0 saturated at 198/198 |
| S2c `StorageV2_BuildAllocationMap` (0 / 160 / 320 / 360 mon) | `97,212` / `329,532` / `560,388` / `617,988` | `0.692f` / `2.346f` / `3.990f` / `4.400f` | Full 3-dir (`G ∪ G-1 ∪ W`) 18-box rebuild + CRC16 |
| S2c `StorageV2_VerifyOrRebuildAllocMap` (corrupt 360) | `623,644` | `4.440f` | CRC16 mismatch detect + full 3-dir rebuild |
| S2c `StorageV2_SwapWorkingSlots` (360 mon) | `207,088` | `1.474f` | Directory-only, 0 physical allocations |
| S2c `StorageV2_ReleaseWorkingSlot` (360 mon) | `623,988` | `4.443f` | Directory-only release + map rebuild/reclaim |
| S2c `StorageV2_COWPutSlot` (360 mon) | `674,200` | `4.800f` | Encode + reserve + write-verify + publish + rebuild |
| S2c `StorageV2_AbortWorking` (360 mon) | `670,040` | `4.771f` | Restore `W ← G` (594 B) + map rebuild |
| S2c `StorageV2_ReclaimPingPongSlack` (360 mon) | `670,088` | `4.771f` | Isolated fixture mirror `G → G-1` + map rebuild |

- **S2c commands & verification results**:
  - `make tests/storage/storage_v2.gbc` → RGBDS 0.7.0 zero warnings, SHA-256 `09b3973a9402d5336078a350dfaec2b9423a1550fd96000e671031c9e34b60a8`.
  - `make storage-v2-test` → **27/27 PASSED** (`test_s2a_packed45.py` 14 + `test_s2b_layout_pools.py` 5 + `test_s2c_alloc_cow.py` 8) in `5.23s`.
  - `make test` → probe + **2/2 PASSED** (`18.58s`).
  - `make storage-test` → **303/303 PASSED** (`63.65s`).
  - `sha256sum johtofrontier.gbc` → `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (byte-identical).

- **S2b isolated addressing & record-access benchmarks (3 repeats, CGB double speed = `140,448 cyc/f`, locked RTC, zero variance)**:

| Routine | Min / Med / Max cyc | Equiv frames | Notes |
|---|---:|---:|---|
| M9 `StoragePoolRecordPointer` (slot 174, no bounds/bank) | `156` | `0.00111f` | M9 baseline in `storage.gbc` |
| S2b `StorageV2_PoolRecordAddress` (P0 main 182 / P1 main 182) | `316` | `0.00225f` | Full pool/range validation + bank return |
| S2b `StorageV2_PoolRecordAddress` (P0 Bank-0 ov 188) | `336` | `0.00239f` | `+20 cyc` vs main |
| S2b `StorageV2_PoolRecordAddress` (P0 Bank-1 ov 198) | `348` | `0.00248f` | `+32 cyc` (`0.00023f`) worst-case overflow |
| S2b `StorageV2_PoolRecordAddress` (invalid P0 199) | `176` | `0.00125f` | Safe reject (`HL=0`, carry set) |
| S2b `StorageV2_ReadRecordRaw` (main 182 / ov B1 198) | `2,320` / `2,352` | `0.0165f` / `0.0168f` | 45 B copy + SRAM bank switch/restore |
| S2b `StorageV2_WriteRecordRaw` (main 182 / ov B1 198) | `4,900` / `4,932` | `0.0349f` / `0.0351f` | 45 B write + 45 B readback verify |
| S2b `StorageV2_ReadRecordDecoded` (main 182 / ov B1 198) | `14,032` / `14,064` | `0.0999f` / `0.1001f` | Raw read + `PackedPC45_Decode` |
| S2b `StorageV2_WriteRecordEncoded` (main 182 / ov B1 198) | `19,080` / `19,144` | `0.1359f` / `0.1363f` | `PackedPC45_Encode` + raw write + verify |

- **S2a isolated codec benchmarks (3 repeats, CGB double speed = `140,448 cyc/f`, locked RTC, zero variance)**:

| Routine | 47 B `PackedPC` (min/med/max cyc) | 45 B `PackedPC45` (min/med/max cyc) | Delta cyc (%) | Equiv frames |
|---|---:|---:|---:|---:|
| `Encode` (typical) | `9,036` (`0.0643f`) | `13,128` (`0.0935f`) | `+4,092` (`+45.3%`) | `+0.029f` |
| `Encode` (worst: sp=512, mv=4095, egg=1) | `9,172` (`0.0653f`) | `13,972` (`0.0995f`) | `+4,800` (`+52.3%`) | `+0.034f` |
| `Decode` (typical) | `8,040` (`0.0572f`) | `11,664` (`0.0830f`) | `+3,624` (`+45.1%`) | `+0.026f` |
| `Decode` (worst) | `8,016` (`0.0571f`) | `11,656` (`0.0830f`) | `+3,640` (`+45.4%`) | `+0.026f` |
| `ValidateStaged` (worst) | `4,712` (`0.0335f`) | `6,472` (`0.0461f`) | `+1,760` (`+37.4%`) | `+0.013f` |
| Checksum / CRC16 (43–47 B) | `2,764` (weighted) / `23,436` (bitwise `StorageCRC16`) | `4,684` (table `PackedPC45_CRC16`) | `+1,920` vs weighted / **−80.0% (5.0× faster)** vs bitwise CRC16 | `0.033f` |
| Invalid-record reject (`Decode`) | `3,508` (`0.0250f`) | `5,060` (`0.0360f`) | `+1,552` (`+44.2%`) | `+0.011f` |

- **S2a commands & verification results**:
  - `make tests/storage/storage.gbc` → RGBDS 0.7.0 zero warnings, SHA-256 `d1a7074085c8e0ba78b43af827659dda1228ba53b8546b6ab7f97b2504a0bb3a`.
  - `.venv/bin/python -m pytest -v tests/emulator/test_s2a_packed45.py` → **14/14 PASSED** (`1.73s`).
  - `.venv/bin/python tests/emulator/test_s2a_packed45.py` → 3-repeat benchmark table above.
  - `make test` → probe + **2/2 PASSED** (`18.49s`).
  - `make storage-test` → **303/303 PASSED** (`63.13s`).
  - `sha256sum johtofrontier.gbc` → `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (byte-identical).
- S0 / S1 / S1-R commands preserved in commit history (`161e77103`, `961d83ffc`, `83ffcc1af`).
