# CLOCK_PROGRESS.md — progress log and handoff

Last updated: 2026-12-14. Branch `000-Johto-Frontier`, base commit `c82dabde`.

## Phase status

| Phase | State | Commit |
|---|---|---|
| 0 Audit and design | **Done, awaiting owner approval** | (this commit) |
| 1 Clock separation | Not started | — |
| 2 Generic cooldown engine | Not started | — |
| 3 Event integration | Not started | — |
| 4 Final verification | Not started | — |

### Phase 0 results
* Documents written: `CLOCK_PROJECT.md`, `CLOCK_ANALYSIS.md`, this file. **No production code, ROM, or test was changed.**
* No tests or benchmarks were run in Phase 0 (nothing changed). Baselines recorded in `TESTING.md`: overworld step 27 frames, battle
  turn 8, AI decision 8, Protect 199; save/load latency baselines are still **to be measured** at the start of Phase 1.
* Main findings: (1) the adjustable game clock already exists as the `wStart*` offset; (2) the daily reset is driven by game time, which
  is the farm hole; (3) Daycare XP can be inflated by moving the game clock back (existing exploit); (4) the hardware RTC is written by
  `FixDays` (140-day wrap), `ClearClock` (no valid save) and the NO_RTC toggle; (5) memory is available: 0 B SRAM/WRAM and about
  365 B ROM (estimate, banks 66+ have 7-16 KB free; home has only 74 B).

## Decisions requested (Phase 0 approval)

| ID | Decision | Recommendation |
|---|---|---|
| D1 | Reward clock = raw `hRTC*` minutes in a 140-day cycle, 3-byte record, ceil to the next minute | Approve |
| D2 | NO_RTC mode: cooldown measured on the game's own fake clock (24 "RTC-hours" = 4 hours of play, frozen while off) | Approve (matches the existing `NO_RTC_SPEEDUP` convention). Alternative: no cooldown in NO_RTC mode. |
| D3 | Storage: carve N x 3 bytes from the tail of `ds 154` at `ram/wram.asm:2849` (N = 10, 30 B) | Approve. Fallbacks W2/W3/W4 are in the analysis. |
| D4 | Slot list: B1 Mystery Gift, B2 Moon Stone Clefairy, B3 Union Cave Lapras, B4 Bug Contest, B5 Bargain Merchant, C0 haircut (shared), B8 Buena points; 3 spare | Approve or edit |
| D5 | Claim moments: Mystery Gift after items granted; Bug Contest at judging; Lapras at encounter end (today's behaviour) | Approve; confirm Lapras should consume the cooldown on a failed catch |
| D6 | Shared groups. C0 haircut (already shared). C1 phone gifts (10 callers, 1 slot), C2 rematches (24 trainers, 1 slot) — each has gameplay consequences in the analysis | C0 yes; C1 and C2: your call (default: leave on game day) |
| D7 | Daycare XP and Pokérus tick use raw RTC days | Approve |
| D8 | Non-reward daily resets (swarm, sale, Otis, photograph) stay on game day | Approve |
| D9 | Keep Pokégear clock card + `RestartClock` as the only UI; no new menu | Approve |
| D10 | Kurt ball-making stays on game day | Approve |

## Next steps after approval
1. Measure save/load latency baselines; run `make test` and `make test-regression` to confirm a green baseline.
2. Phase 1: confirm weekday/time edit path is reachable at all times; write tests that edit `wStart*` and assert time-dependent behaviour;
   decide the NO_RTC edge; commit.
3. Phase 2: carve the table, add `ram/` symbols, routines, sweep hooks (`Continue`/`SaveGameData`/`FixDays` wrap), tests T1-T13 in
   `CLOCK_ANALYSIS.md` section 6; measure bytes; commit.
4. Phase 3: edit approved events only; read each script fully first; add per-event regression tests; commit each event group.
5. Phase 4: full suites, benchmarks vs `benchmarks/baseline.json`, structural audit; stop for final acceptance.

## Log
* 2026-12-14 — Phase 0 audit and design completed. Owner stated old-save compatibility is not required.
