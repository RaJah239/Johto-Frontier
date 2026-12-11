# Storage project progress

Status: **S1 complete — awaiting supervisor review and explicit design approval before S2.** Migration M0–M9 closed.
Accepted baseline: tag `16bit-migration-complete` → `4e10873b1`; closure docs `3cf16473f`; storage docs `7cb88016b`.
Goal: exactly 18 × 20 = 360 visible PC slots and original-like saving responsiveness.
Retain `DYNAMIC_SPECIES` / `DYNAMIC_MOVES` and all comparison builds.
Branch: `research/storage-360` (isolated local research branch; `codex/16bit-migration` and tag `16bit-migration-complete` preserved untouched).

## Stage checklist
- [x] S0 baseline and feasibility audit (approved at `161e77103`)
- [x] S1 comparative design and feasibility validation (complete; awaiting supervisor approval)
- [ ] S2 isolated prototype and approval
- [ ] S3 production integration and approval
- [ ] S4 final tests and owner acceptance

## Checkpoint log
| Stage | Commit | ROM SHA-256 | Tests / Models | Performance | Approval |
|---|---|---|---|---|---|
| M9 baseline | `4e10873b1` | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` | Accepted per migration documentation | 27/9/9/191; manual 23/24f; options 14/15f; 1-mon edit 69f | Approved |
| S0 audit | `161e77103` | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (unchanged) | Read-only audit + 3-repeat empty-PC profiling | Orig vs M9 empty-PC baseline recorded | Approved |
| S1 design | `research/storage-360` (design + research scripts only; no engine/ROM changes) | `6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377` (unchanged); orig `c543b0a3a` `190ba582a96c2bb933e08d0d6a68b01c4a2a87f05a47ca54817bdb06713ae542` | `tools/s1_storage_model.py` (503-rec codec + 200-op GF(2) CRC32/parity + SRAM ledgers PASS); `tools/benchmark_s1_compare.py` (3-repeat 0/160/320 orig vs M9 PASS) | Measured orig 0/160/320: `SaveGameData` 4f iso / 5f live / 64f `SavedTheGame`, `SaveOptions` 0f (788 cyc), `TryLoadSaveFile` 18/21/25f. Projected Candidate D: `<1f` options, `~2–2.5f` facility, `~9–11f` (or `~6–7f`) manual & 1-mon edit | Pending supervisor review |

## S1 deliverables & key decisions needed
- Deliverables committed on `research/storage-360`:
  - `STORAGE_PLAN.md` (12-section comparative architecture specification & S2 sub-milestone plan)
  - `STORAGE_ANALYSIS.md` (audited 0/160/320 benchmarks, harness verification, candidate summary)
  - `tools/s1_storage_model.py` (reproducible codec + GF(2) CRC32 + SRAM ledger verifier)
  - `tools/benchmark_s1_compare.py` (audited 3-repeat original vs M9 benchmark script)
- **Recommended architecture**: **Candidate D — Hybrid** (45 B records retaining **full 16-bit per-record CRC16**, 380 physical slots = **360 visible + 20 COW slack** via 16-record Pool 0 overflow in reclaimed Bank 0/1 space, **3 independent A/B domains** [Options+RTC, Tower+Factory, Core], `sStorageAllocMap` in working SRAM 1 freeing 44 B WRAM2, and **order-sensitive GF(2) fixed-slot incremental Pool CRC32 + XOR parity**).
- **Supervisor approvals requested before S2**:
  1. Approve **Candidate D (45 B / 16-bit CRC16 / 380 slots / 3 A/B domains)** (or request fallback `Option D-44`).
  2. Confirm **manual-save source-envelope policy** (keep full 5,349 B source-envelope CRC32 at `~9–11f` live, or approve warm-session dirty/header check for `~6–7f` live).
  3. Confirm **M9 v1 → v2 save compatibility policy** (Clean-Start Schema v2 with explicit v1 refusal `A=5`, or optional crash-resumable forward-only in-place migrator).

## Next gate
- **Stop for supervisor review and explicit approval of S1** before beginning **S2 (Isolated Prototype)**.
- Preserve pre-existing Grand Gauntlet EXP xfail; unrelated issues remain outside scope.
