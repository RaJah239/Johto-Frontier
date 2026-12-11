# Storage project analysis — living technical record

## Baseline facts to verify
See STORAGE_PROJECT.md and the completed PORT_* documents. Current 348 × 47 B physical record pool cannot fit 360 visible records, let alone 28 spare. At unchanged record size and spare count, 388 records require 1,880 B more than 348, plus metadata changes; SRAM free is reportedly only 134 B. This arithmetic is a preliminary lower bound for that design, not a proven final layout.

## S0 evidence
### Exact memory map
| Bank | Region/owner | Start/end | Bytes | Alignment/reserved | Lifetime | Evidence |
|---|---|---|---|---|---|---|
| Pending | | | | | | |

### Record encoding and legal ranges
Document each field, current width, legal range, worst-case combinations, encoding/decoding proof and version compatibility. Identify non-compressible worst-case records. No average-case compression assumptions for fixed guaranteed capacity.

### Directory, box and index audit
List each implementation site and invariant affected by 18 boxes, 360 visible slots, physical slot count, bitmaps, bank selectors, bounds and counters.

### Timing breakdown
| Route / occupancy | Routine | Inclusive cycles | Exclusive cycles | Frames | Repeats | ROM hash |
|---|---|---|---|---|---|---|
| Pending | | | | | | |

## S1 design comparison
| Candidate | Guaranteed capacity | SRAM per bank | Worst-case slack | Recovery | Save latency | Compatibility | Risk |
|---|---|---|---|---|---|---|---|
| Existing control | 320 | Verify | 28 spare when mirrored | Existing | 23–24f manual | Existing | Baseline |
| Lossless repacking | TBD | | | | | | |
| Image/directory redesign | TBD | | | | | | |
| Journal/delta persistence | TBD | | | | | | |

For each viable proposal attach a byte ledger, algorithm/pseudocode, invariants, proof of all reachable reference roots, interruption and corruption matrix, migration policy, interrupt/stack/RAM budget, estimated and measured timing, and rejection criteria.

## Decision log
No design or change to save format, recovery policy or memory allocation approved yet.

## Prototype and acceptance evidence
Record exact commands, commits, ROM/symbol hashes, results per configuration, failure traces, cycle measurements, unresolved risks, and owner approvals. Separate test/model results from actual production ROM evidence.
