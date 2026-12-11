# Storage project progress

Status: **S1-R complete — awaiting supervisor review and explicit approval to begin S2a.** Migration M0–M9 closed.
Accepted baseline: tag `16bit-migration-complete` → `4e10873b1`; closure docs `3cf16473f`; storage docs `7cb88016b`.
Selected architecture: **Candidate D** (45 B records w/ 16-bit CRC16, 380 physical slots = 360 visible + 20 slack, 3 independent A/B domains, GF(2) fixed-slot incremental Pool CRC32 + parity, M1 Clean-Start Schema v2).
Retain `DYNAMIC_SPECIES` / `DYNAMIC_MOVES` and all comparison builds.
Branch: `research/storage-360` (isolated; `codex/16bit-migration` and tag `16bit-migration-complete` preserved untouched).

## Stage checklist
- [x] S0 baseline and feasibility audit (approved at `161e77103`)
- [x] S1 comparative design (accepted at `961d83ffc`)
- [x] S1-R final architecture verification (complete; awaiting supervisor approval for S2a)
- [ ] S2 isolated prototype (`S2a`–`S2g`) and approval
- [ ] S3 production integration and approval
- [ ] S4 final tests and owner acceptance

## Checkpoint log
| Stage | Commit | ROM SHA-256 | Tests / Models | Performance | Approval |
|---|---|---|---|---|---|
| M9 baseline | `4e10873b1` | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` | Accepted per migration documentation | 27/9/9/191; manual 23/24f; options 14/15f; 1-mon edit 69f | Approved |
| S0 audit | `161e77103` | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (unchanged) | Read-only audit + 3-repeat empty-PC profiling | Orig vs M9 empty-PC baseline recorded | Approved |
| S1 design | `961d83ffc` | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (unchanged) | `s1_storage_model.py` + `benchmark_s1_compare.py` (0/160/320) | Orig 0/160/320 baselines measured; Candidate D selected | Conditional approval |
| S1-R verify | `research/storage-360` (verification + docs only; no engine/ROM changes) | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (unchanged) | `tools/s1r_verify_architecture.py` (all 5 exhaustive verification suites PASS) | Full-envelope retained as default + fused write/CRC strategy; warm-session trade-off documented | Pending supervisor review |

## S1-R key verification outcomes
1. **Unequal pools (`198` vs `182`)**: Pool-agnostic COW allocation + per-pool parity proved 0 deadlocks and 0 overwrites even at `182/182` Pool-1 saturation + 5,000 adversarial operations (`MIN_MONDB_SLACK = 10` preserved).
2. **Working SRAM audit**: Retained live `sStorageFactoryControls` (`12 B`, Bank 1) and `sStorageTower` (`20 B`, Bank 0); reclaimed `963 B` (`sBattleFactoryTeam/Offers` 856 B, `sStorageLink` 96 B, `sStorageCrystal` 9 B, `sStackTop` 2 B). Final SRAM ledger: **`32,743 / 32,768 B` (`25 B` free)**.
3. **Cross-domain atomicity**: Audited all 11 `StorageProdSave*` callers; resolved `StorageProdSaveTowerReward` (D2+D3) via **Epoch-Gated 2PC** (0 reward loss, 0 duplication).
4. **Warm-session safety**: Fault injection proved skipping full source-envelope CRC32 cannot detect a silent SRAM flip in `G` before invalidating `G-1`; comprehensive source-envelope verification remains default, with fused write+stream-CRC32 as the primary integrity-preserving speedup.
5. **S2a readiness**: **Ready for S2a (`PackedPC45` standalone codec in isolated `tests/storage/`)** upon explicit supervisor approval.

## Next gate
- **Stop for supervisor review and explicit approval of S1-R** before beginning **S2a**.
- Preserve pre-existing Grand Gauntlet EXP xfail; unrelated issues remain outside scope.
