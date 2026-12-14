# CLOCK_PROGRESS.md — progress log and handoff

Last updated: 2026-12-14. Branch `000-Johto-Frontier`, base commit `c82dabde`.

## Phase status

| Phase | State | Commit |
|---|---|---|
| 0 Audit and design | Done; owner said "continue" (recommended defaults assumed for D1-D10) | `9e115612` |
| 1 Clock separation | Done (no leak needed fixing; tests added) | `866b87d3` |
| 2 Generic cooldown engine | Done: 75 emulator tests pass | see git log |
| 3 Event integration | Done: 7 events + raw-RTC daycare; 88 emulator tests pass | see git log |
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

## Phase 1 results
* The game clock already is RTC + `wStart*`; the Pokégear clock card (A button) always reaches `RestartClock`. `tests/emulator/test_clock_separation.py` (3 tests) proves editing the offset never changes the raw RTC and that weekday/hour/minute/time-of-day follow it.
* Baseline: `make test` 2 passed; `make test-regression` 59 passed (before the new tests).

## Phase 2 results
* Code: `engine/overworld/cooldown.asm` (`StartCooldown`, `CheckCooldown`, `SweepCooldowns`, script wrappers `StartCooldownScript` / `CheckCooldownScript`, `CooldownRemainingText`); constants in `constants/misc_constants.asm`; table `wCooldowns` (21 bytes, 7 slots) in place of `wdc5f`/`wdc60`/`ds 19` in `ram/wram.asm` (the `ds 154` reserve is untouched, kept for future coordinate events); sweep hooks in `engine/menus/save.asm` (save, and both load paths).
* Cost measured: 295 B code section, -313 B free ROM in total, 0 B WRAM growth, 0 B SRAM, `wGrandGauntletRun` and `wPlayerDataEnd` addresses unchanged.
* Tests: `tests/emulator/test_cooldowns.py` (11 tests: exact 24:00:00 / 23:59:59, rounding, independent slots, 139->0 wrap, game-clock edits, RTC set back, garbage records, sweep, script wrappers, save + reload + damaged-primary backup).
* Design changes vs Phase 0: current time is rounded down and only the claim is rounded up; max cooldown window is 1441 min; no `FixDays` hook (see analysis).
* How to use from a script (Phase 3): `setval COOLDOWN_x` / `callasm CheckCooldownScript` -> `wScriptVar` TRUE if locked (then `farwritetext CooldownRemainingText`); `setval COOLDOWN_x` / `callasm StartCooldownScript` at the moment the reward is handed over.
* Running tests on this machine: use WSL (`wsl -e bash -lc "cd /mnt/c/cygwin64/home/RaJah239/JA && make test-regression"`); building also works from Cygwin.

## Log
* 2026-12-14 — Phase 0 audit and design completed. Owner stated old-save compatibility is not required.
* 2026-12-14 — Phase 1 committed. Phase 2 engine, hooks and tests committed (75 emulator tests green).

## Phase 3 addendum: more daily events (slots 7-12)

- Kurt's balls, Shuckie, Otis (all 5 maps share one slot), Cianwood photo and the swarm now use real-time cooldowns.
- Swarm: `IsSwarmActive` replaces the `DAILYFLAGS1_SWARM_F` tests (wild lookup, Pokedex, Pokegear); `swarm` starts the slot.
- Storage: three tables (7 + 5 + 1 slots) in unreferenced wPlayerData bytes. `wPlayerDataEnd` unchanged, the `ds 154` reserve untouched.
- Left on the game day by decision: Buena's password re-roll (reset by the broadcast itself), TM giveaway, flags with no script.
- Both Bug Contest guards now show "Come back in N hrs M mins." during the cooldown.
- Removed 58 unused rematch/phone engine flags; their 12 bytes stay reserved as `ds 12`.
