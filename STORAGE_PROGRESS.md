# Storage project progress

Status: **S2b complete — awaiting supervisor review and explicit approval to begin S2c.** Migration M0–M9 closed.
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
  - [x] **S2b — Isolated Candidate D SRAM layout, 16-record Pool-0 overflow & address translation** (complete; awaiting supervisor approval)
  - [ ] S2c — SRAM-backed `sStorageAllocMap` + WRAM5 48 B bitmap + COW slack
  - [ ] S2d — 18-box / 360-slot directory & PC bounds
  - [ ] S2e — 3 independent A/B domains + Epoch-Gated 2PC + M1 v1 refusal
  - [ ] S2f — Fixed-slot GF(2) incremental Pool CRC32/parity + fused draft write
  - [ ] S2g — Full-envelope vs warm-session benchmarking & scoped-save optimization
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
| S2b layout & pools | `research/storage-360` (isolated `storage_v2.gbc` only) | Prod `6c3a3665…` (byte-identical) | `test_s2b_layout_pools.py` **5/5 PASS**; `test_s2a_packed45.py` **14/14 PASS**; `make test` **2/2 PASS**; `make storage-test` **303/303 PASS** | `PoolRecordAddress`: `316` main / `336` B0 ov / `348` B1 ov cyc (`+32 cyc` max overflow); `ReadRecordDecoded` `14.0k`, `WriteRecordEncoded` `19.1k` cyc; `239 B` ROMX | Pending supervisor review |

## Next gate
- **Stop for supervisor review and explicit approval of S2b** before beginning **S2c**.
- Preserve pre-existing Grand Gauntlet EXP xfail; unrelated issues remain outside scope.
