# Storage project progress

Status: **S2f-R independent review BLOCKED — CRC16-valid added-record corruption is legitimized. S2g not started.** Migration M0–M9 closed.
Accepted baseline: tag `16bit-migration-complete` → `4e10873b1`; closure docs `3cf16473f`; storage docs `7cb88016b`.
Selected architecture: **Candidate D** (45 B records w/ 16-bit CRC16-CCITT, 380 physical slots = 360 visible + 20 slack, 3 independent A/B domains, GF(2) fixed-slot incremental Pool CRC32 + parity, M1 Clean-Start Schema v2, comprehensive source-envelope verification default).
Retain `DYNAMIC_SPECIES` / `DYNAMIC_MOVES` and all comparison builds.
Branch: `research/storage-360` (isolated; `codex/16bit-migration` and tag `16bit-migration-complete` preserved untouched).

## Stage checklist
- [x] S0 baseline and feasibility audit (approved at `161e77103`)
- [x] S1 comparative design (accepted at `961d83ffc`)
- [x] S1-R final architecture verification (approved at `83ffcc1af`)
- [ ] S2 isolated prototype (`S2a`–`S2g`)
  - [x] **S2a — Isolated 45-byte packed Pokémon codec (`PackedPC45`)** (approved at `5e2c49b13`)
  - [x] **S2b — Isolated Candidate D SRAM layout, 16-record Pool-0 overflow & address translation** (approved at `16329521c`)
  - [x] **S2c — SRAM-backed `sV2StorageAllocMap` + CRC16 cache guard + WRAM5 48 B bitmap + pool-agnostic COW slack** (accepted at `c12792a1e`)
  - [x] **S2c-R — Incremental bitmap maintenance, CRC16-collision pre-write guard, unchanged-record skip, 10,000 live assembly transitions & M9 reserve audit** (approved at `61e05020d`)
  - [x] **S2d — Isolated 18-box / 360-slot PC directory, Boxes 17–18 metadata/wrapping & gameplay integration** (approved at `cdcd0eb8b`)
  - [x] **S2e — Isolated 3 independent A/B domains (D1/D2/D3), rollover-safe Epoch-Gated 2PC, atomic core mirroring & M1 v1 refusal** (accepted at `1246817ab`)
  - [x] **S2e-R — D2 fallback protection invariant (`EnsureD2FallbackSafe`), exact mirroring accounting, extended schema refusal, 57-cut interrupted-write sweep & 2,000 live domain transitions** (approved at `cee511c26`)
  - [x] **S2f — Fixed-slot GF(2) incremental Pool CRC32, XOR parity, overflow erasure recovery & D3 integration** (accepted at `9b56332d8`)
  - [ ] **S2f-R — Integrated cold-load pool recovery & D3 fallback, unchanged/forged-CRC16 safety, 92-cut parity writeback sweep & 2,500 live integrity transitions** (implementation present; independent review found added-record integrity blocker)
  - [ ] S2g — Fused write + streaming CRC32 & scoped-save optimization
- [ ] S3 production integration and approval
- [ ] S4 final tests and owner acceptance

## Checkpoint log
| Stage | Commit | ROM SHA-256 | Tests | Performance | Approval |
|---|---|---|---|---|---|
| M9 baseline | `4e10873b1` | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` | Accepted per migration documentation | 27/9/9/191; manual 23/24f; options 14/15f; 1-mon edit 69f | Approved |
| S0 audit | `161e77103` | `6c3a3665…` (unchanged) | Read-only audit + 3-repeat empty-PC profiling | Orig vs M9 empty-PC baseline recorded | Approved |
| S1 design | `961d83ffc` | `6c3a3665…` (unchanged) | `s1_storage_model.py` + `benchmark_s1_compare.py` (0/160/320) | Orig 0/160/320 baselines measured; Candidate D selected | Conditional approval |
| S1-R verify | `83ffcc1af` | `6c3a3665…` (unchanged) | `s1r_verify_architecture.py` (5/5 exhaustive suites PASS) | Full-envelope retained default; S2a cleared | Approved |
| S2a codec | `5e2c49b13` | Prod `6c3a3665…` (unchanged); `storage.gbc` `d1a70740…` | `test_s2a_packed45.py` **14/14 PASS**; `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | `PackedPC45`: Encode `13.1k–14.0k`, Decode `11.7k`, ValidateStaged `6.5k`, CRC16 `4.7k` cyc | Approved |
| S2b layout & pools | `16329521c` | Prod `6c3a3665…` (byte-identical) | `test_s2b_layout_pools.py` **5/5 PASS**; `test_s2a_packed45.py` **14/14 PASS**; `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | `PoolRecordAddress`: `316` main / `336` B0 ov / `348` B1 ov cyc (`+32 cyc` max overflow); `ReadRecordDecoded` `14.0k`, `WriteRecordEncoded` `19.1k` cyc; `239 B` ROMX | Approved |
| S2c alloc & COW | `c12792a1e` | Prod `6c3a3665…` (byte-identical); `storage_v2.gbc` `09b3973a…` | `make storage-v2-test` **27/27 PASS** (`test_s2a` 14 + `test_s2b` 5 + `test_s2c` 8); `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | `VerifyCache_Hit` `5,556` cyc (`0.040f`); `ReserveCOWEntry` `42.5k–49.6k` cyc (`0.303–0.353f`, **8.9% faster** than M9 `54.4k` cyc); `BuildAllocMap_360` `618.0k` cyc (`4.400f`); `1,476 B` ROMX | Accepted (S2c-R auth) |
| S2c-R opt & verify | `61e05020d` | Prod `6c3a3665…` (byte-identical); `storage_v2.gbc` `b252bc2c…` | `make storage-v2-test` **33/33 PASS** (incl. **10,000 live PyBoy assembly transitions**, forged CRC16 collision guard, 6-occupancy matrix); `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | 360/360: `COWPut` `0.733f–1.074f` (**4.5–6.6× faster**), `Release` `0.056f–0.397f` (**11–28× faster**), `Swap` `0.885f` (**1.66× faster**), `BuildMap` `2.640f` (**1.66× faster**), `UnchangedSkip` `0.138f`; `1,809 B` ROMX | Approved |
| S2d 18-box PC | `cdcd0eb8b` | Prod `6c3a3665…` (byte-identical); `storage_v2.gbc` `4d743512…` | `make storage-v2-test` **39/39 PASS** (`test_s2d_18box_pc.py` 6/6 + all S2a–S2c-R); `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | 360/360: `ReadBoxSlot` `0.118f`, `WriteBoxSlot` `0.861f` (`0.148f` unchanged), `SwapBoxSlots` `0.912f`, `ReleaseBoxSlot` `0.418f`, `FindFreeSlot` `0.154–0.374f`; `660 B` ROMX | Approved |
| S2e 3-domains & 2PC | `1246817ab` | Prod `6c3a3665…` (byte-identical); `storage_v2.gbc` `981d5023…` | `make storage-v2-test` **45/45 PASS** (`test_s2e_domains_2pc.py` 6/6 + all S2a–S2d); `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | `CommitD1` `0.150f` (**~100× faster** than M9); `CommitD2` `3.635f` (**~5× faster** than M9); `CommitD3` `22.873f` (unfused 3-pass CRC32, S2f target); `CheckSchemaCompat` `0.003f`; `2,557 B` ROMX | Accepted (S2e-R auth) |
| S2e-R verify & harden | `cee511c26` | Prod `6c3a3665…` (byte-identical); `storage_v2.gbc` `bd58fb47…` | `make storage-v2-test` **54/54 PASS** (`test_s2e_r_verify.py` 9/9: interleaved D2/D3 rollover, 57-cut interrupted-write sweep, 2,000 live domain transitions); `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | `CommitD1` `0.150f`; `CommitD2` `3.637f` (`+192 cyc` guard, rare post-2PC coordinated `25.537f`); `CommitD3` `22.87–26.13f` (0–360); `ColdLoad` `14.97–18.22f` (0–360); `2,734 B` ROMX | Approved |
| S2f pool CRC32 & parity | `9b56332d8` | Prod `6c3a3665…` (byte-identical); `storage_v2.gbc` `4c05f613…` | `make storage-v2-test` **59/59 PASS** (`test_s2f_pool_crc_parity.py` 5/5: 10k GF(2) + 48 live bit-exact D3 commits, 8-region XOR recovery incl. saturated Pool 0 & Bank 0/1 overflow); `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | 360/360 1-mon edit delta: **`+0.703f`** (vs M9 **`+45.2f`** = **64× faster**, removing `44.5f`!); DirSwap `+0.000f`; Empty pool verify `0.219f`; `1,395 B` ROMX (incl. Matrix 13) | Accepted (S2f-R auth) |
| S2f-R recovery & safety | `research/storage-360` (isolated `storage_v2.gbc` only) | Prod `6c3a3665…` (byte-identical); `storage_v2.gbc` `1080a548…` | `make storage-v2-test` **65/65 PASS** (`test_s2f_r_verify.py` 6/6: unchanged-record & forged-CRC16 safety, 92-cut 45 B parity writeback sweep, integrated cold-load fallback + 2PC rollover, 2,500 live transitions / 480 commits / 167 repairs); `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | Integrated `ColdLoadSelect`: `9.022f` (0 mon, `≤20f` target met!) / `67.752f` (360 mon, **6.2f faster** than M9 320-mon `74f`!) / `67.896f` (w/ OvB1 repair); `Reward2PC_360` `31.585f` | Pending supervisor review |

## Next gate
- **Resolve and independently review the added-record integrity blocker below before S2g.** Conditional S2g authorization did not activate. Do not begin S3.
- Mandatory S4/S5 carry-forward: optimize worst-case `SearchOwnedSpecies` (`41.143f` at 360/360).
- Preserve pre-existing Grand Gauntlet EXP xfail; unrelated issues remain outside scope.

## Independent S2f-R review — 2026-12-12

Reviewed checkpoint `4d72db6d7` against S2f `9b56332d8`; initial tree clean, branch and references matched. **BLOCKED**, not a complete acceptance review: stopped on the material defect as instructed. No S2g implementation or performance claims.

- **High-priority blocker:** after `StorageV2_WriteBoxSlot` successfully writes and verifies a new working record, a CRC16-preserving payload error before `CommitD3` is accepted as the intended record. `StorageV2_IncrementalUpdatePool` checks the added contribution only with CRC16 and derives Pool CRC32/parity from already damaged SRAM. The first-save full-pool path has the same limitation. Subsequent pool verification and integrated cold load succeed (`carry=0, A=0`) and publish the damaged record; the healthy empty fallback is not selected. This is a pre-existing S2f path missed by S2f-R, not a new regression in its domain change.
- **Reproducer:** `tests/emulator/test_s2fr_review_added_record.py`, incremental and first-save variants. XOR payload offsets 4/5/6 with `01/10/21` (four bits, CRC16 generator polynomial), leaving stored checksum bytes unchanged. Independent Python CRC16 confirms the collision. Reboot uses a fresh emulator, only synthetic SRAM retained, and all WRAM cleared. Both variants fail the safe-refusal/fallback/original-record assertion with `--runxfail`.
- **Coverage gap:** S2f tests cover CRC16-invalid additions; S2f-R covers CRC16-valid removals, not CRC16-valid additions. Its transition oracle computes expected metadata from current SRAM and does not inject this pre-publication collision. Metadata equivalence does not establish protection of intended added bytes.
- **Reproduced checks:** experimental build up to date, SHA-256 `1080a5484279883c0c06f909e61440802354482dbbb8242a76f28cf75309fe88`; committed S2f-R suite **6 passed**. New strict expected-failure regressions: **2 xfailed**; with `--runxfail`: **2 failed at the intended final integrity assertion**, no skips. Registered in `make storage-v2-test`; strict XPASS flags a later fix for marker removal. SDL2 emitted its existing binary-provider warning.
- **Source observations, not full acceptance:** unchanged references retain original expected pool metadata; changed contributions receive CRC16 checks; repair validates reconstructed CRC16 and Pool CRC32 before write/readback; cold load checks selected pools before copying W, falls back before epoch-compatible D2 selection, then rebuilds ownership. Comprehensive source-envelope verification remains in `ValidateD3` before target invalidation. Existing shared-record and interrupted-write tests passed, but their `full_cold_reboot` helper only clears selectors/allocator state, not all WRAM; do not describe them as fresh-emulator zero-WRAM reboots.
- **Registered-target verification:** `make storage-v2-test` completed with **65 passed, 2 xfailed, 0 skipped** in `37.71s`, with the existing SDL2 warning. This confirms the original V2 tests still pass and the new blockers are explicitly tracked; it is not integrity acceptance.
- **Limits:** stopped before complete ownership/fault-model signoff, independent memory-map audit, production/legacy regression reruns, or S2g profiling. Previous `make storage-test` 303/303 and `make test` 2/2 totals remain historical; neither was rerun for this documentation/test-only review. S3 readiness: **NO**.
- **Baseline protection:** production SHA-256 remains `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377`; tag `16bit-migration-complete` remains `4e10873b190b1cb7df531f27f21b14256ccf1e47`; `codex/16bit-migration` remains `7cb88016b8dad4a94ee703a779af9f2b88518762`. No assembly/layout/build-input changes: exact ROMX/ROM0/SRAM/WRAM/HRAM deltas all **0**; reserved 44 B WRAM2 untouched. No personal saves accessed, no merge or push.
- **Changed files:** `Makefile`, `STORAGE_PROGRESS.md`, `STORAGE_PLAN.md`, `STORAGE_ANALYSIS.md`, `tests/emulator/test_s2fr_review_added_record.py`.
- **Resume:** establish protection tied to intended working-record bytes before the collision window (or obtain explicit supervisor resolution of this integrity requirement), fix and remove strict xfail markers, reproduce fresh cold boots, finish S2f-R review, then evaluate conditional S2g authorization. Recomputing CRC32/parity from the same damaged SRAM is not a fix.

Reproduce under WSL Ubuntu from this repository:

```sh
make tests/storage/storage_v2.gbc
.venv/bin/python -m pytest -q tests/emulator/test_s2f_r_verify.py
.venv/bin/python -m pytest -q -rx tests/emulator/test_s2fr_review_added_record.py
.venv/bin/python -m pytest -q --runxfail tests/emulator/test_s2fr_review_added_record.py
```
