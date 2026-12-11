# Storage project progress

Status: S0 not started. Migration M0–M9 closed.
Accepted baseline: tag 16bit-migration-complete → 4e10873b1; closure docs 3cf16473f.
Goal: exactly 18 × 20 = 360 visible PC slots and original-like saving responsiveness.
Retain DYNAMIC_SPECIES / DYNAMIC_MOVES and comparison builds.
Branch: to be created from the verified closure checkpoint.

## Stage checklist
- [ ] S0 baseline and feasibility audit
- [ ] S1 comparative design and explicit approval
- [ ] S2 isolated prototype and approval
- [ ] S3 production integration and approval
- [ ] S4 final tests and owner acceptance

## Checkpoint log
| Stage | Commit | ROM SHA-256 | Tests | Performance | Approval |
|---|---|---|---|---|---|
| M9 baseline | 4e10873b1 | 6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377 | Accepted per migration documentation | 27/9/9/191; manual 23/24f | Approved |
| S0 | Pending | | | | Pending |

## Outstanding work
- Verify baseline and exact SRAM map; do not change engine.
- Quantify whether 360 slots plus safe transaction capacity fit in 32 KiB.
- Profile saving and compare with original benchmark.
- Record options, risks, owner decisions and any deviations.
- Preserve pre-existing Grand Gauntlet EXP xfail; unrelated issues remain outside scope.
