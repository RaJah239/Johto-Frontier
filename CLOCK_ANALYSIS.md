# CLOCK_ANALYSIS.md — Phase 0 technical findings

Status: Phase 0 (audit and design). Nothing in production code has changed.
Baseline: branch `000-Johto-Frontier`, commit `c82dabde`, clean tree.
All sizes below were measured from `johtofrontier.map` / `.sym` (built 2026-12-14) unless marked *estimate*.

## 1. RTC architecture (as it exists today)

### 1.1 Clock layers

```
MBC3 hardware RTC  --GetClock-->  hRTCDayHi/DayLo/Hours/Minutes/Seconds   (HRAM, "raw RTC")
   (or, with option NO_RTC, hRTC* is advanced by UpdateNoRTC, 6 game-seconds per played second)
                                       |
                              FixDays  |  raw day count is reduced mod 140 and WRITTEN BACK to the hardware (SetClock)
                                       v
              FixTime = hRTC* + wStartDay/Hour/Minute/Second   (the persistent offset, 4 bytes in wPlayerData)
                                       v
              wCurDay, hHours, hMinutes, hSeconds   ("game clock")   -> GetTimeOfDay -> wTimeOfDay
```

Source: `home/time.asm` (GetClock, FixDays, FixTime, InitTime), `engine/rtc/rtc.asm` (StartClock, SaveRTC, `_InitTime`,
GetTimeOfDay), `home/game_time.asm` (UpdateNoRTC), `engine/menus/options_menu.asm:744` (Options_RealTimeClock).

**Key finding: the adjustable game clock is already an offset over the RTC.** `_InitTime` computes
`wStart* = desired time - raw RTC`; the hardware RTC is not modified when the player sets the time. The offset is saved with
`wPlayerData` (`TryLoadSaveData` copies `wStartDay` + 8 bytes), so it is inside the checksummed save and its backup.
Therefore Phase 1 is mainly *audit + leak-fixing*, not a rewrite.

### 1.2 Where the player can change the game clock today

| Entry | Code | Effect |
|---|---|---|
| New game | `InitClock` (`engine/rtc/timeset.asm`) + `SetDayOfWeek` special in `PlayersHouse1F` | hour, minute, weekday, DST |
| Mom (DST) | `engine/events/mom.asm:340-367` | ±1 hour via `wStartHour`/`wStartDay` |
| Pokégear clock card | `engine/pokegear/pokegear.asm:539 .clockreset` -> `RestartClock` (`engine/rtc/restart_clock.asm`) | weekday, hour, minute; then `Pokegear_CheckDailyReset` |

`RestartClock` already offers weekday / hour / minute with up/down/left/right. Phase 1 must confirm the button that reaches it
(`pokegear.asm:~504`) is available at all times, not only after an RTC overflow as in vanilla.

### 1.3 Everything that reads game time (all via hHours / wCurDay / wTimeOfDay, so all follow the offset)

Time-of-day wild encounters (`engine/overworld/wildmons.asm`), `checktime` / `VAR_WEEKDAY` map scripts and callbacks (NPC
schedules), shops (Bargain Merchant, Bitter Merchant, dept store), Pokégear clock + radio, phone-call delay timers
(`wReceiveCallDelay_*`), bug-contest timer, tileset time-of-day palettes. Requirement 2's "adjustable clock controls ..." is
therefore already satisfied; Phase 1 will prove it with tests rather than change it.

### 1.4 Leaks that make the current design farmable

1. **Daily reset runs on game time.** `CheckDailyResetTimer` (`engine/overworld/time.asm:71`) compares `wCurDay` with
   `wDailyResetTimer`; any change of the game day clears `wDailyFlags1/2`, `wSwarmFlags`, `wDailyRematchFlags`,
   `wDailyPhoneItemFlags`, `wDailyPhoneTimeOfDayFlags`. Moving the game clock forward = new day = all daily rewards again.
   Also runs from `Pokegear_CheckDailyReset` immediately after the clock is set.
2. **Daycare XP / Pokérus tick use game days.** `CheckPokerusTick` -> `CalcDaysSince(wTimerEventStartDay)` ->
   `DayCareXPBonus` (`daycare.asm:697`, +1 level per elapsed day beyond the first). `_CalcDaysSince` adds 140 on a negative
   difference, so setting the game clock **back** one day yields 139 "days" (about +138 daycare levels). Setting it forward N days
   yields N-1. This is an existing clock-manipulation exploit and is not covered by cooldown flags (see section 3, class E).
3. **The hardware RTC is written in three places**, so "raw RTC" is not strictly untouched:
   - `FixDays` -> `SetClock`: raw day counter reduced mod 140 (every 140 days, flag bits in `sRTCStatusFlags`).
   - `TryLoadSaveData .corrupt` -> `ClearClock`: zeroes the RTC when no valid save exists (only when there is no player progress).
   - `Options_RealTimeClock` toggling NO_RTC on/off (`GetClock` / `SetClock`).
4. Pre-existing, not changed by this project: `wCurDay = RTCDayLo + wStartDay` is not reduced, so it can reach 145. It stays
   weekday-correct because 140 is a multiple of 7.

### 1.5 NO_RTC ("Real Time Clock: Off") mode

`hRTC*` is the game's own clock: 6 game seconds per second *played*, frozen while the console is off, persisted in `sFakeRTC`.
A 24-real-hour cooldown cannot be measured in this mode. See decision D2.

## 2. Reward clock design (proposed)

Reward minute `R` = `hRTCDayLo*1440 + hRTCHours*60 + hRTCMinutes`, range 0..201,599 (the 140-day cycle, `CYCLE = 201,600`).
`hRTCSeconds` is used only to round up. It is read straight from `hRTC*` (after `GetClock`/`FixDays`, before `FixTime`), so it
is independent of `wStart*`, weekday edits and time edits. Reading it costs no RTC writes.

### 2.1 Cooldown record (3 bytes)

```
byte0  expiry minute, bits 0-7
byte1  expiry minute, bits 8-15
byte2  bits 0-1: expiry minute bits 16-17     bit 7: ACTIVE     (bits 2-6 reserved, must be 0)
```
All-zero = inactive, so a new game, wiped save or zeroed memory needs **no initialisation code**.

* `R` is the current minute rounded **down**. Start: `expiry = (R + 1440 + (seconds != 0)) mod CYCLE`, ACTIVE set. Only the claim is rounded
  up, so a reward is **never available early**; it can be at most 59 s late. Precision 1 minute.
* Check: `remaining = (expiry - R) mod CYCLE`. On cooldown iff `ACTIVE and 0 < remaining <= 1441` (`COOLDOWN_MAX_REMAINING`; 1441 because a claim
  with seconds != 0 is rounded up one minute). Otherwise available.
  If the record is available it is also cleared (self-healing; used by the sweep).
* Display: `hours = remaining / 60`, `minutes = remaining % 60`: "Come back in / 12 hrs 35 mins." (16 characters, fits an
  18-character line).
* **Hard cap:** a record counts as a cooldown only while `remaining <= 1441`, so *no input of any kind can lock a reward for more than 24 h 1 min
  from the moment it is checked*. This is the anti-indefinite-lockout guarantee.

### 2.2 Edge cases

| Case | Behaviour |
|---|---|
| Midnight / weekday rollover | Irrelevant: cooldown uses linear minutes, not weekday. |
| 140-day day-counter wrap (`FixDays`) | Modular subtraction mod `CYCLE` handles it; wrap happens at exact cycle boundary because `FixDays` subtracts exactly 140 days. |
| Stale record aliasing (claim older than 140 d - 24 h would look active again) | `SweepCooldowns` clears every record that is not in (0,1441] at game load and at each save (implemented; a `FixDays`-wrap hook was dropped: home bank has 74 free bytes and the load/save sweeps already bound the case). Worst case: console left running without saving or loading for 116+ days gives one false cooldown of < 24 h. |
| Game clock moved forward/backward any number of times | `wStart*` only changes. Reward minute is unaffected: **cooldown can't be reset, shortened or extended**. Tested by editing `wStart*` directly and through the UI. |
| External RTC rollback by X | `remaining` grows by X; any rollback of 1 minute or more pushes it past 1441, so the reward shows as available (fails open, record cleared). Never extends a cooldown. |
| External RTC forward jump | Cooldown ends early. Cannot be distinguished from time passing. Documented limitation. |
| RTC counter rollover (day 511 hardware limit) | `FixDays` wraps at 140 well before 511; the hardware overflow bit path (`sRTCStatusFlags` bit 6/7) leaves hRTCDay in 0..139, same arithmetic. |
| RTC halted / battery failure / no RTC | `StartClock` clears the halt bit at boot. If the RTC reads as frozen, `remaining` is frozen too, so a reward would stay locked. Escape hatch for the player: option "Real Time Clock: Off" (fake clock advances while playing). Documented. |
| Power cycle | RTC keeps running; record is in the save. |
| Interrupted save | Records live inside `sPlayerData`, so they follow the existing save protocol: `sWritingBackup` phase flag, checksum, backup copy, `WasMidSaveAborted`. Claim and reward item are in the same snapshot, so they cannot diverge. |
| Soft reset after a claim without saving | Reward and cooldown revert together (both live in the unsaved WRAM). |
| Invalid record (bit 2-6 set, or expiry >= CYCLE) | Treated as inactive and cleared. |
| Save editing, emulator RTC edits, save states | Not defended. Documented limitation. |

## 3. Event inventory and classification

Method: grep of `DAILYFLAGS*`, `ENGINE_*` daily flags (`data/events/engine_flags.asm:98-193`), `VAR_WEEKDAY`, `checktime`, and the
callers of `CheckDailyResetTimer` / `CalcDaysSince`. Items marked **(verify)** need a script read before Phase 3; they do not
change the proposal.

### A. Controlled only by adjustable game time (no change; verified by tests in Phase 1)
* Time-of-day encounters, tileset palettes, Pokégear clock/radio, `checktime` NPC appearances.
* Weekday NPC schedules: Wesley (Wed, Lake of Rage), Monica (Mon, Route 12), Tuscany (Tue, Route 1), Frieda (Fri, Route 4),
  Arnie (Route 8, **verify**), Santos (Sat, Blackthorn), Sunny (Route 7/9, **verify**) — their gifts are one-time (see D).
* Shops by weekday/time: Bitter Merchant (Sat/Sun), Bargain Merchant (Mon morning), Goldenrod Underground barbers' weekday
  split (Tue/Thu/Sat older, Sun/Wed/Fri younger), dept store Sunday receptionist, `SWARMFLAGS_GOLDENROD_DEPT_STORE_SALE`.
* Swarm selection (`DAILYFLAGS1_SWARM_F`, `wSwarmFlags`): "time-dependent wild encounters" are game-time by requirement. Keeps
  resetting with the game day.
* Phone-call delay timers, Otis' 10% appearance (`ENGINE_MET_OTIS_TODAY`, **verify what he gives**), Buena's Password day cycle.

### B. Repeatable rewards needing an independent 24 h cooldown (proposed slots)

| # | Event | Today | Weekday gate kept | Claim moment (proposed) |
|---|---|---|---|---|
| B1 | Carrie's Mystery Gift, Goldenrod Dept 5F (`ENGINE_DAILY_MYSTERY_GIFT`, 3 items) | daily flag, set *before* the save prompt and cleared on Decline | no | after the 3 items are granted (today the flag is set earlier; Phase 3 moves the claim) |
| B2 | Mt. Mortar Square Clefairy dance -> Moon Stone (`MT_MOON_SQUARE_CLEFAIRY`) | daily flag | Monday + night | when the scene ends and the Moon Stone is placed |
| B3 | Union Cave B2F Lapras (`UNION_CAVE_LAPRAS`) | daily flag, set after the battle | Friday | after the encounter ends (preserves today's behaviour; **see D5**) |
| B4 | Bug-Catching Contest (`ENGINE_DAILY_BUG_CONTEST`, prizes) | flag set at entry | Tue/Thu/Sat | when the contest is judged and the prize is handed out; **see D5** |
| B5 | Goldenrod Underground Bargain Merchant (`GOLDENROD_UNDERGROUND_BARGAIN`, one discounted item) | daily flag set on purchase (`engine/items/mart.asm:56`) | Monday morning | on purchase |
| B6 | Daily phone-call gifts (`wDailyPhoneItemFlags`, 10 callers) | per-caller bit, cleared daily | n/a | when the item is handed over (**C1 or 10 slots**) |
| B7 | Trainer rematches (`wDailyRematchFlags`, 24 trainers) | per-trainer bit cleared daily | n/a | after the rematch (**C2 or stays on game day**) |

### C. Shared-cooldown candidates (NOT assigned; each needs your approval)
| Group | Members | Gameplay consequence if shared |
|---|---|---|
| C0 haircut (already shared today) | older brother + younger brother share `ENGINE_GOLDENROD_UNDERGROUND_GOT_HAIRCUT` | Preserves today's behaviour: one haircut per 24 h across both brothers (the weekday split already alternates them). Recommended. |
| C1 phone gifts | the 10 `wDailyPhoneItemFlags` callers | 1 slot (3 B) instead of 10 (30 B). A gift from any caller blocks all callers for 24 h. Gifts become scarcer than now (today up to 10 per game day). |
| C2 rematches | the 24 `wDailyRematchFlags` trainers | 1 slot. At most one rematch battle per 24 h, a large change; alternative is to leave rematches on game day (class E, XP/money only). |

### D. One-time events (unchanged; their `EVENT_*` flags are not time-driven)
Wesley's BlackBelt, Monica's Sharp Beak, Tuscany's Pink Bow, Frieda's Poison Barb, Santos' Spell Tag, Arnie's/Sunny's items
(**verify**), dept-store TM giveaways (`EVENT_TM_DARK_PULSE`, `EVENT_TM_FAIRY_FLASH`; the daily flag
`GOLDENROD_DEPT_STORE_TM_GIVEAWAY` only stops two on one Sunday and is already weekly-gated), Mania's Shuckle
(`GOT_SHUCKIE_TODAY` is a one-off "come back tomorrow" timer, not a repeatable reward). Other `EVENT_*`-gated rewards found by grep are unchanged by design; the full per-script read happens in Phase 3 before any edit.

### E. Other recurring mechanics needing special consideration
* **E1 Daycare XP / Pokérus tick** (leak 1.4-2): driven by game-day differences; clock-back gives +138 levels. Proposal: base it on the
  raw RTC day (`hRTCDayLo`) instead of `wCurDay` so game-clock edits cannot influence it. Needs approval (D7).
* **E2 Kurt's ball making** (`KURT_MAKING_BALLS`): a production delay of one game day on resources the player has already
  spent. Not a free reward. Proposal: leave on game day; flag only.
* **E3 Daily flags unused by scripts** (`DAISYS_GROOMING`, `INDIGO_PLATEAU_RIVAL_FIGHT`, `MOVE_TUTOR`, `BUENAS_PASSWORD` mirrors, `TM27_RETURN`):
  no map/script references found; no change, nothing to cooldown.
* **E4 Cianwood photograph** (`DAILYFLAGS1_CIANWOOD_PHOTOGRAPH`): cosmetic; stays on game day. **verify** it gives no item.
* **E5 Fruit-tree regrowth**: Mulch-based, not time-based. No change.
* **E6 Buena's Password / Blue Card points** (`wBuenasPassword`, radio.asm:886-1103): daily password; points farmable by
  changing the day. **verify** whether to add slot B8 (proposal: yes, claim = when points are awarded).
* **E7 Pokegear_CheckDailyReset after setting the clock**: remains (swarm etc. follow the game day) — it just no longer controls rewards.

Proposed initial slot count **N = 8** (B1-B5, C0 shared haircut counted once, B6 as C1, B8) with 2 spare => **N = 10, 30 bytes**.
Per-event slot assignment is part of the approval, as required.

## 4. Memory budget

### 4.1 ROM (2 MiB MBC3 target preserved)
* Total free in the 128 banks: **487,080 bytes**. Bank 0 (home) has only **74 bytes** free; banks 66-71 each have 7.7-16 KB free.
  New code goes in a ROMX bank (banks 66+); home gets at most a trampoline if unavoidable.
* *Estimated* new code (to be replaced by measured values after Phase 2):

| Routine | Bytes (est.) |
|---|---|
| GetRewardMinute (18-bit mins + seconds carry) | 40 |
| StartCooldown(slot) / CheckCooldown(slot) incl. modular math | 110 |
| SweepCooldowns (load/save/FixDays-wrap hook) | 45 |
| Remaining-time text (text_asm + "hrs"/"mins" strings) | 80 |
| Script glue (`callasm` wrappers, scripting helpers) | 30 |
| Call sites (per event, farcall ~5 B each) | ~10 sites x 6 = 60 |
| **Total** | **~365** (range 300-450) |

**Measured (Phase 2):** section "Reward Cooldowns" = **295 bytes** (`$0127`), placed in a switchable bank; plus 3 `farcall SweepCooldowns` hooks in `engine/menus/save.asm`. Total free ROM fell from 487,080 to 486,767 bytes (**-313**). ROM size stays 2 MiB; home bank unchanged.

### 4.2 WRAM and SRAM
* SRAM: **0 bytes added.** 32 KiB configuration unchanged. Bank 1 has only 41 bytes free; not used.
* WRAM: **0 bytes added.** **Implemented location (changed after the owner asked to keep `ds 154` free for coordinate events):** `wCooldowns` replaces the
  unreferenced `wdc5f`, `wdc60` and the 19 reserved bytes after them (21 bytes = 7 slots) inside `wPlayerData`. `wPlayerDataEnd` is unchanged (`$dca3`)
  and the `ds 154` scene-ID reserve is whole again. The original proposal (tail of `ds 154`, N = 10) is superseded; `NUM_COOLDOWN_SLOTS` is now 7.
  - Original option W1: N = 10 -> 30 bytes -> reserve 154 -> 124 (not used).
  - Because it is inside `wPlayerData`, it is copied by `SavePlayerData`, covered by `sChecksum`, and mirrored to `sBackupPlayerData`: **no new save code
    and no weakened recovery**.
* Alternatives considered:

| Option | Cost | Verdict |
|---|---|---|
| W1 `ds 154` tail (above) | 0 net | **Proposed** |
| W2 `ds 19` at wram.asm:2980 | 18 B usable = 6 slots, contiguous | Fallback if the 154 block must stay whole |
| W3 SRAM padding after `sOptions5` (48 B in `sOptions`/backup area) | outside checksum, needs check byte + save/load code x2 | Rejected: weaker integrity |
| W4 new SRAM bank section | 29 B free at most in bank 1 | Rejected: would change SRAM layout |

* Scratch for the text buffer reuses `wStringBuffer*`. No per-frame work; checks happen on demand in script `callasm`s.

### 4.3 PC storage / species / moves
Untouched. No box or species data layout is edited; `sNewBox*`, `sBackupNewBox*`, and `wPokemonData` are not referenced.

## 5. Save compatibility and recovery
* Backward compatibility with old saves is **not required** (confirmed by the project owner). Old saves would simply read zero (inactive) in the carved reserve if the
  reserve was zero, so they load anyway.
* Because the table is in `wPlayerData`, the existing guarantees stay intact: `ValidateSave`, `sWritingBackup` phase flag,
  `SaveChecksum`, `WriteBackupSave`, `TryLoadSaveFile` fallback to backup, and the "finish an aborted mid-save" path.
* Save/load latency: no extra bytes copied (same `wPlayerData` size). `SweepCooldowns` adds 10 records x ~60 cycles = ~600 cycles
  per save/load, well under one frame.

## 6. Test plan (maps to section 8 of the brief)

Fixtures use the existing `tests/emulator/harness.py` (`Game`, `write`, `read`, `symbol`, `call_rom_routine`, `export_cartridge`).
New file `tests/emulator/test_clock_cooldowns.py`, added to `make test-regression`.

| Requirement | Test |
|---|---|
| Weekday / hour / minute change doesn't touch cooldowns | write `wStart*`, then call `CheckCooldown`; assert record bytes unchanged and remaining equal |
| Repeated forward/back edits | 200 random `wStart*` writes, remaining unchanged |
| 23:59:59 unavailable / 24:00:00 available | set hRTC* through the harness' RTC image: claim at T, check at T+86399 s and T+86400 s |
| Survives save / reset / load | `export_cartridge`, new `Game(ram=..., rtc=...)`, compare |
| Multiple independent cooldowns | claim slots 0 and 3, assert slot 1 free, slot 3 locked |
| Shared group (if approved) | claim via member A, member B blocked, others unaffected |
| RTC wrap (day 139 -> 0) and no premature release | claim on day 139 23:00, check after wrap at +1 h, +23 h, +24 h |
| Unsuccessful claim doesn't consume | script path with full bag: record stays zero |
| One-time rewards unchanged | existing `EVENT_*` assertions run before/after |
| Encounters / NPC schedules use game time | change weekday via `wStartDay`, assert `VAR_WEEKDAY` and Wesley/Monica appearance callbacks |
| Unrelated recurring systems | swarm/shop-sale reset on game-day change still works |
| Interrupted save | existing corrupt-primary-checksum recovery test + a new mid-save abort test with an active cooldown |
| Rollback / invalid record | external RTC rollback; random byte garbage in a slot; assert `remaining <= 1440` always |

Benchmarks: run `make benchmark` with `--compare benchmarks/baseline.json`; baseline per `TESTING.md` is overworld step 27 f,
battle turn 8 f, AI 8 f, Protect 199 f. Add two microbenchmarks: save latency and load latency (frames between the save
routine entry and its return, measured the same way). Not yet run in Phase 0 (no code changed).

## 7. Open decisions (need your answer)
See `CLOCK_PROGRESS.md`, "Decisions requested".
