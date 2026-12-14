# CLOCK_PROJECT.md — requirements and proposed architecture

Project: stop daily-reward farming through clock changes in Johto Frontier while letting the player freely set day of week,
hours and minutes. Owner approval is required before each phase (see `CLOCK_PROGRESS.md`).

**Status of this document:** requirements are final; the architecture section is **PROPOSED, awaiting approval** (Phase 0).

## 1. Requirements (from the owner's brief)

1. Player can freely change weekday, hours, minutes. Daily rewards are not re-obtainable by doing so.
2. Two independent clocks:
   * **Game clock** = RTC + persistent offset. Controls morning/day/night, time-dependent encounters, weekday events, NPC
     schedules, shops, clock displays. Runs while the game is on or off. Never modifies the hardware RTC.
   * **Reward clock** = unadjusted RTC. Used for cooldowns. Game-clock edits must never reset, shorten, extend, or release a
     cooldown, or alter its stored timestamp. No penalty for editing the game clock.
3. Reusable persistent 24 h cooldowns, one per independent daily event; start on *successful claim*; run while off; survive save/reset/load;
   unrelated events never block each other; weekday rules still apply. Shared groups are supported but **never assigned without
   written consequences and owner approval**.
4. Audit and classify every time-dependent event (A game-time only, B independent cooldown, C shared group, D one-time unchanged,
   E other); owner approves the classification before any script is edited.
5. Constraints: 2 MiB ROM, 32 KiB SRAM, PC storage capacity, minimal persistent bytes, no new linked WRAM, no per-frame work
   (on-demand checks only), shared routines, documented timestamp precision/range/rollover, keep save integrity, checksums,
   recovery, species/move identities, and the save/load performance work. If memory is insufficient: report options with exact byte
   costs and stop.
6. RTC edge cases: counter rollover, weekday/midnight rollover, clock moved either way, external rollback, halted or missing RTC,
   power cycles, interrupted saves, invalid records. No indefinite lockouts. External tampering (save edits, emulator RTC edits) is
   out of scope and documented.
7. UI: reuse the existing interface and textbox sizes; no new menus or confirmation prompts. Cooldown message such as
   "Cooldown timer / 12 hrs 35 mins."
8. Tests in the existing emulator framework, production/debug/regression/storage/migration/tool suites, and benchmarks vs the
   accepted baseline (movement, battle turn, AI, save latency, load latency). Report actual measurements.
9. Phases: 0 audit/design -> 1 clock separation -> 2 cooldown engine -> 3 event integration -> 4 final verification. Stop for
   approval after Phase 0 and Phase 4.
10. Keep these three documents current; commit each verified milestone separately; clean tree at checkpoints. Project rules from `CLAUDE.md`
    apply (`jmp` not `jp`, `jr` where valid, `farjp` for farcall+ret, small commits, no AI attribution, no push).

Owner decision recorded 2026-12-14: **backward compatibility with existing saves is not required.**

## 2. Proposed architecture (details and numbers in `CLOCK_ANALYSIS.md`)

1. **Game clock: keep the current design.** `hRTC* + wStart*` already is an offset over the RTC; changing the time changes only
   `wStart*`. Phase 1 verifies this, fixes leaks, and adds tests. No new persistent bytes.
2. **Reward clock:** `R = hRTCDayLo*1440 + hRTCHours*60 + hRTCMinutes` (0..201,599, a 140-day cycle), seconds used to round up.
3. **Cooldown record (3 bytes):** 18-bit expiry minute + ACTIVE bit; all-zero = inactive; start = now + 24 h rounded up (never early,
   <= 59 s late); check is modular `(expiry - now) mod 201,600 <= 1440` so remaining time can never exceed 24 h (no indefinite lockout).
4. **Storage:** N x 3 bytes carved from the tail of the reserved `ds 154` in `wPlayerData` (`ram/wram.asm:2849`). Net 0 bytes in
   WRAM, SRAM and PC storage; automatically checksummed, saved, and backed up with the rest of `wPlayerData`.
5. **Engine:** one bank-resident routine set (`GetRewardMinute`, `StartCooldown`, `CheckCooldown`, `SweepCooldowns`,
   `PrintCooldownRemaining`) plus a script-level wrapper. About 365 B ROM (estimate), none in the full home bank.
6. **Integration:** per approved event, add `CheckCooldown(slot)` beside the existing weekday/time checks and `StartCooldown(slot)`
   exactly where the reward is granted. Remove only reward-flag dependence; leave swarm/sale/phone-timer/other game-day resets alone.
7. **Daycare XP and Pokérus tick** move to the raw RTC day so clock edits cannot grant levels (pending approval, class E1).
8. **UI:** no new menu. The Pokégear clock card's existing `RestartClock` stays the way to change time; Phase 1 verifies it is
   always reachable. The cooldown message uses the event's own textbox.
9. **NO_RTC mode:** reward clock = the game's own hRTC* (see decision D2).

## 3. Non-goals
Save-editing protection, emulator RTC tampering protection, changing PC storage capacity, changing the SRAM size, adding dependencies,
changing the ROM target.

## 4. Environment notes for a resuming agent
* Toolchain: RGBDS 0.7.0; on this machine `C:\cygwin64\usr\local\bin` (see user memory). Build + tests per `TESTING.md`
  (`make test`, `make test-regression`, `make benchmark`); `TOOLS.md` for tools.
* The Bash tool on this machine is Cygwin without `ls`/`head` on `PATH` unless `export PATH=/usr/bin:/bin:$PATH`.
* A built `johtofrontier.gbc/.map/.sym` from 2026-12-14 exists in the repo root (untracked build artifacts).
