# Johto Frontier — Storage expansion and save latency project

## Objective and authority
This is a new post-M9 project, not a continuation of the 16-bit migration. Increase visible PC capacity from 320 to exactly 360 Pokémon: **18 boxes, exactly 20 slots per box**. Restore save responsiveness as close as safely possible to the original pre-migration ROM. Both objectives must be investigated together before selecting a design. No implementation until the owner approves the feasibility report.

Accepted implementation tag: `16bit-migration-complete` (4e10873b1). Closure documentation commit: 3cf16473f on codex/16bit-migration. Production ROM SHA-256: 6c3a366513fa333786d192e2f73b2f18a4208e7e1bdf4e528694e3deec3fd377. Verify these against the actual repository. Read AGENTS.md, CLAUDE.md if present, PORT_16BIT.md, PORT_PROGRESS.md, PORT_ANALYSIS.md, TESTING.md, and this project's STORAGE_PROGRESS.md before work. Existing repository instructions remain in force.

## Non-negotiable requirements
- 18 boxes × 20 slots, all visible and usable; no reduction in per-box capacity, hidden user slots, or capacity counted via party/daycare.
- 2 MiB MBC3+RTC ROM, 32 KiB SRAM; retain RGBDS 0.7.0 and supported CGB emulator behavior.
- Stable species IDs through 512, moves through 4095; items remain 8-bit. Preserve all persistent Pokémon fields and custom mechanics.
- Retain DYNAMIC_SPECIES, DYNAMIC_MOVES and historical static/staticmoves builds; retain production, debug, fixtures, movedev and standalone storage tests. Document configuration-specific behavior.
- No weaker integrity, atomicity, parity, owner consistency, anti-scumming or recovery guarantees without a separately approved, explicitly quantified trade-off. Full source envelope verification and the existing warm-session trust boundary are the default.
- No additional linked RAM, increased interrupt masking, SRAM/ROM size change, or save schema change without explicit approval. Save compatibility is preferred; if impossible, propose a versioned migration or clean-start option before implementation. Never touch owner saves.
- No unrelated content, balance, PC UI redesign (except necessary box navigation), counter expansion or Gauntlet fixes.
- Work on a new isolated branch, preserve the accepted tag and existing branch; no merge, push, destructive Git operations or changes to personal saves without approval.

## Known starting evidence (verify)
320 visible slots, 348 physical records (two pools of 174), packed 47-byte records, 28 spare records, MIN_MONDB_SLACK=10, post-commit mirror threshold <=14. Two 6,222-byte save images (6,190-byte bodies), CRC32, per-pool parity, COW, A/B ping-pong, four logical roots G/G-1/W/D with D subset G union W. Allocation protects A union B union W. Live abort preserves working PC and Mail; other spans roll back as appropriate. Existing Option B allows one-generation rollback after post-commit corruption; normal power cuts recover the old or new complete committed state.

360 visible slots already exceed 348 physical records by 12. Preserving 28 spare slots would require 388 physical records, 40 more than now: 1,880 additional bytes at 47 bytes/record before directory, alignment, metadata or parity growth. Only 134 bytes reported free in SRAM. This is not a simple box-constant change. Do not assume 388 records or a particular slot layout is mandatory if an alternative design proves equivalent capacity and recovery; quantify worst-case slack and usability.

Reported free memory: ROM 483,815 B; ROM0 212 B (169 contiguous); WRAM0 26 B; WRAMX 8/2/0/0/18/0/0 B; HRAM 0 B; SRAM banks 6/100/14/14 B. Verify exact byte maps and bank boundaries.

## Latency targets (frames, lower is better)
Use CGB double speed, active interrupts, deterministic matching routes, three repeats and cycle counts. Distinguish isolated storage work from player-facing route time. Targets are aspirational, never permission to weaken safety.
| Operation | Original pre-migration | Accepted M9 empty/full | Research target |
|---|---|---|---|
| Manual storage save | 4f (empty) | 23/24f | 4–10f, preferably ~4f |
| Player-facing manual save | measure | 26/27f | as close to original as possible |
| Options save | <1f | 14/15f | 1–5f, preferably <1f |
| Live facility opponent save | <1f | 20/21f | 4–6f, preferably near original |
| One-PC-record edit | measure | 46f partial/69f full | 20–30f or better |
| Cold load | measure | 22/49/76f empty/partial/full | 30–40f full or better |
Gameplay baseline 27/9/9/191; Move Reminder stress 32f. Also measure first save, heavy edits, auto-mirror, slack reclaim, combined scoped saves, Tower defeat, quick-save/quit and Factory entry. Compare at 0, partial, 320 and proposed 360 occupancy. Original reference c543b0a3a; do not conflate older M5b baseline e2c61bd37 with original.

## Stages and approval gates
### S0 — Baseline and feasibility audit (read-only engine/data)
Verify tag, hashes, clean tree, toolchain, test manifests, original reference and current timings. Create complete byte-level SRAM map with per-bank allocation, alignment, directory widths, image duplication, parity, scratch, reserved bytes and every persistent owner. Inventory all 16-box/320-slot assumptions, UI selection/navigation, scripts, map, indexes, bitmaps, sentinel values and bounds; identify all 8-bit counters and operands that cannot represent 360. Identify data that may be losslessly repacked and prove worst-case sizes using actual legal field ranges. Audit all storage latency by inclusive/exclusive routine cycles; avoid double counting. Report exact blockers. No engine changes.
### S1 — Alternative designs (design only)
Compare at least three genuinely distinct options, including (a) lossless record/metadata repacking, (b) image/directory or transaction layout redesign, (c) journal/delta or incremental persistence with atomic checkpoint/recovery. Consider reducing duplicate data only if worst-case redundancy and rollback guarantees are demonstrated; consider incremental pool CRC/parity and dirty tracking without blessing previously corrupt data. Keep current design as control. For each option provide bank-by-bank byte budget and worst-case occupancy, 360 visible slots and slack behavior, record encoding/range proof, migration compatibility, transaction publication protocol, interrupted-write and corruption recovery, CRC/parity coverage, owner consistency, interrupt/stack/WRAM/ROM costs, cycle estimates, complexity and test burden. Identify whether original near-instant timings are achievable under unchanged integrity. No speculative performance promises. If infeasible, report why and which constraints would have to change. Obtain explicit owner approval of one design before coding.
### S2 — Isolated prototype
Only approved design. Build standalone model/reference codec and emulator prototypes on isolated branch. Validate worst-case encoding and allocation, fault injection at every publication boundary, cold boots from 32 KiB SRAM, both A/B directions or equivalent transaction directions, and complete persistent owner states. Measure latency on real ROM; no production activation until reviewed. Separate commits per change.
### S3 — Production integration
Implement approved storage design, 18-box UI and all dependent readers/writers. Preserve interface otherwise. Verify all 360 slots, box 18 slot 20, navigation and wraparound, full PC refusal, deposit/withdraw/swap/move, repeated saves, scoped saves, facilities, mail, daycare, evolution, extended species/moves, save failures and retry. Preserve Pokémon conservation and COW slack under sustained edits. Version or migrate saves only under approved policy. No unrelated changes.
### S4 — Final verification and owner acceptance
Rebuild all seven configurations; run full applicable migration and storage matrix, tools, benchmarks; keep standalone vs production coverage separate. Report exact commands, ROM/symbol hashes, passes/skips/xfails/xpasses. Existing Gauntlet EXP xfail remains unless separately authorized. Verify current static paths or document approved historical comparison strategy if a new layout makes direct comparisons unsuitable. Test both maximum and typical workload. Owner tests on handheld/emulator with disposable save; no acceptance without feedback. Preserve new checkpoint and documentation; no merge/push without approval.

## Required safety testing
- Compare full Pokémon identity and every persistent field across party, PC, Mail, daycare, facilities, committed and working state; no duplicates/loss.
- Power interruptions before/during/after every write/publication/reclamation boundary; fresh emulator cold boots, no retained WRAM; compare full old/new state, not just headers.
- Corrupt each relevant image/header/directory/record/parity and test recoverability, ambiguity, generation wrap, shared and exclusive records, invalid refs, stale caches, session invalidation, failure/retry, first save, full PC and worst-case legal records.
- Never reclaim any record referenced by a recoverable generation or working/draft state; prove allocation invariants and bounded slack. Preserve no-hidden-save behavior.
- Verify independent CRC oracle and write verification; do not recompute checksums to legitimize preexisting corruption. If using deltas, prove old/new data and checkpoint ordering.
- Test all PC menus via actual game input, including box 16→17→18 and wraparound, 18th box last slot, full 360 fill, deletion and repeat edits, distinct records, real cold boots.
- Test live abort after deposits/withdrawals/swaps and Mail ownership; Tower/Factory restore and continuation; extended owners (Mail, palettes, history, rentals). Retain M8e-3R/R2 and M9 regression tests.

At each stage update STORAGE_PROGRESS.md and STORAGE_ANALYSIS.md; record exact commits, hashes, measurements, known risks and next gate. Stop at each gate for supervisor/owner approval.
