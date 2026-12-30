# Battle engine and AI audit

The working ledger. Read it first, then continue from **Next**. Update it after every batch.

- Goal: the AI's predictions match the engine, and it plays as strongly as it can without reading the player's input.
- Status words for findings: suspected, confirmed, fixed, rejected, intended, needs decision.
- Status words for rules: match, mismatch, not modelled, untested. **match** only where a test ran and passed.
- One commit per change. Nothing is pushed.
- Tests while auditing: the new tests on their own, then `make test-battle` (about 11 minutes) before each commit that changes the engine. The full suite only once, at the end of the audit: it is about the battle system (the user's rule, 2026-12-26).

## Next

1. Thinking time: the worst turns are still over the 30-frame goal (see **What the player waits**). What is left is mostly real damage
   calculations (about 160 moves on an offence v offence turn). The AI thinks behind the battle menu and the move list.
2. F75: fixed (no finding is still suspected).
3. Turn-order pairs: done. Quick Claw or Quick Draw with Trick Room: the engine in `test_quick_draw_in_trick_room` (N15), the AI in `test_ai_knows_who_moves_first_with_a_quick_item_or_ability` (either side, in Trick Room or not: when the roll doesn't land, `DoesAIOutSpeedPlayer` agrees with `DetermineMoveOrder`; it counts on neither roll).
4. The parts of `core.asm` still unread: done, read in full by the engine audit (`docs/engine_audit.md` coverage).
5. The answers to **Needs decision**.

## Thinking time

`tools/benchmark_ai.py` times `AIChooseMove` + `AI_PlanSwitch` over 55 fixed cases (six-mon teams, four usable moves
each, long stall matchups), interrupts off. One frame is 140448 cycles (double speed).
Limit: the worst case may rise by 30 frames **in total** over the baseline (176.4 frames at most).

| When | Average | Worst | Case |
|---|---|---|---|
| Baseline (`d6c2577af2`, `benchmarks/ai_thinking.json`) | 60.0 | 146.4 | stall v setup 6 |
| A1, speed abilities | 60.1 | 146.6 | stall v setup 6 |
| `AI_StatusMoveFails` | 60.1 | 146.9 | stall v setup 6 |
| Smart layer and damage fixes | 60.3 | 147.0 | stall v setup 6 |
| Turn order | 60.5 | 147.5 | stall v setup 6 |
| Switch-ins and end of turn | 60.7 | 147.8 | stall v setup 6 |
| Everything up to F72 | 60.8 | 147.9 | stall v setup 6 |
| F73-F74 (Eviolite: item checked first) | 60.3 | 146.9 | stall v setup 6 |
| F76-F77 (Baton Pass) | 60.3 | 146.9 | stall v setup 6 |
| Same decisions, less work (below) | 39.8 | 90.7 | offense v offense 3 |
| F79-F80 (a KO hit's own effects) | 40.3 | 92.2 | offense v offense 3 |
| Ability flags per decision (below) | 40.5 | 90.8 | offense v offense 3 |
| Before the 4-byte `farcall` (`8408b4459d`) | 41.0 | 91.7 | offense v offense 3 |
| 4-byte `farcall` everywhere (below) | 42.0 | 94.3 | offense v offense 3 |

Less work, same result (each step: the 55 cases and 340 random turns gave the same choice, random state, move scores and stats):

- Ability boosts check the move and the weather before the species list; the list search is a tighter loop.
- A set-up plan with more boosts goes on from where the shorter one stopped (`MSim_BoostCheckpoint`), not from turn 1.
- Hits already worked out for the same state are kept for the rest of the decision (`hits_memo.asm`). A new input to the hits must go in its key.
- Fights with nothing special going on have their own short loop (`plain_fight.asm`). A new rule in the turn loop needs a check in its `.Special`.
- Faster `_Multiply` and `_Divide`; one index lookup in `GetMovePriority`.
- The 35 most-checked ability lists start with an `AFLAG_*` marker (`engine/battle/ai/ability_flags.asm`): while
  `AI_Think` runs, `IsInSpeciesList` answers them from a table of each species' flags, worked out the first time the
  species is checked that decision (WRAM bank 6, `wAbilityFlags`). On the worst case the list searches fell from 3965
  to 999, but the worst turn only from 92.2 to 90.8 frames and the average rose 0.2 (working out a species costs 35
  searches): the far calls around each check stay. A new hot ability list gets a marker, an `ability_flag` and a
  registry line (`test_16bit_ability_lists.py` checks they agree). ROM0 has 164 bytes left (2026-12-30).

- Not less work: every `farcall` is now the 4-byte stack-only `rst BetterFarCall` (any bank, all registers kept; about
  4 KB of ROM back). It costs about 150 cycles a call against about 95 for the old 6-byte one: every case 2-3% slower,
  the same choices, so `test_ai_budget.py`'s average limit went from 42.0 to 42.5 on purpose.

`tests/emulator/test_ai_shortcuts.py` switches the kept hits and the plain loop off and compares the decisions.
Stack: 122 of 256 bytes at most, interrupts off; 146 with the menu or move list open (the test allows 160).

Where the worst case goes (offense v offense 3, 7.29M cycles; every ROM label hooked, each charged the cycles
until the next label's hit; 2026-12-26):

| Share | What |
|---|---|
| about 20% | bank-switched calls: `Bankswitch` 9.3%, `RstBetterFarCall` 4.4%, `FarCall_hl`, `ReturnFarCall`, the rst stubs |
| about 17% | 16-bit ID to index and list searches: `GetPokemonIndexFromID` 6.7% (2443 calls), `_IsInIndexList` 5.2%, `IsInSpeciesList` 2.6%, `GetMoveIndexFromID` 2.1% (mostly ability checks, a species list searched on every simulated hit) |
| 5% | `AddNTimes` (table lookups: items, moves) |
| 4.3% | `GetBattleVarAddr` |
| about 10% | the arithmetic: `_Multiply`, `_Divide`, `DivideProductBy10` |

Each lookup is already short (about 200 cycles), so a faster routine gains little: the gain is in calling them less.
The flags are now worked out once per decision (above). What is left of the 20% is the far calls themselves (4480 on
the worst case, 13464 bank switches): no hot caller shares a bank with its target, and the AI's banks are full
(bank 41, `AI Matchup`, has 50 bytes free), so cutting them means moving code between banks. All of them together
are worth about 5 frames of the worst turn. `tests/emulator/test_ai_budget.py` fails if a turn goes
over 96 frames or the average over 42.

### What the player waits

The AI thinks behind the open battle menu (`BattleMenu`, `AI_Think`, `BattleMenuThinkingJoypad`): VBlank moves the cursor
and keeps an early button for when the AI is done. Same 55 cases in real frames, interrupts on (`tools/benchmark_menu.py`);
with sound and screen updates the worst decision takes 106 frames, not 90.7.

| A pressed | Average wait | Worst wait | Over 30 frames |
|---|---|---|---|
| (before: menu opened after the thinking) | 74.5 | 171 | |
| as the menu opens (7 frames) | 47.4 (was 71.2) | 106 (171) | 33 of 55 (38) |
| 0.5 s later | 21.4 (43.5) | 76 (141) | 21 of 55 (30) |
| 1 s later | 6.2 (26.0) | 46 (111) | 3 of 55 (19) |
| 2 s later | 2.0 (5.8) | 2 (51) | none (3) |

Fight doesn't wait: it opens the move list while the AI thinks (`engine/battle/thinking_list.asm`). `PrepareThinkingMoveList`
works out every move's name, info box and icons before the menu opens and keeps them in WRAM bank 2, in the memory of the
mid-battle evolution backup; the AI never uses that bank. VBlank only copies from there: the ordinary drawing code shares the
math HRAM, `wBattleMon` and the name buffers with the AI. A, B, Select or Start is kept for `MoveSelectionScreen`, which takes
over with the same cursor. Encore, Struggle and a swap in progress wait as in the table above. The menu opens 4 frames later
(11, was 7; at most 5 later in the cases tried: 16, was 11, in weather). Fight pressed as the menu opens, then a move some frames after the
list shows (menu to choice = the whole time from the menu opening until the move is accepted):

| | Before | Now |
|---|---|---|
| The list shows after | 53.1 average, 112 worst | 6 always |
| Menu to choice, move picked at once | 55.1, 114 worst | 51.5, 109 worst |
| picked after 0.5 s | 85.1, 144 worst | 56.0, 109 worst |
| picked after 1 s | 115.1, 174 worst | 71.3, 109 worst |
| picked after 2 s | 175.1, 234 worst | 128.0, 128 worst |
| Wait after picking (at once / 0.5 s / 1 s / 2 s), worst | 2 / 2 / 2 / 2 | 103 / 73 / 43 / 2 |

All 55 choices, and the random state after them, are the same as before. Not hidden: a turn the player is locked into (no menu).
Goal: 30 frames at most, without a weaker AI. Not met if A is pressed within about 1.3 seconds on the slowest turns.

The first figures committed (70.1 / 207.2) were wrong: the lab gave every mon the wrong types. The first two rows were measured
again on their own ROMs after that was fixed.

Two of the 55 choices changed, both for the better: Dragonite sets up on Skarmory (it used Outrage), and Milotic
attacks Tyranitar with Surf (it used Toxic).

## Areas

| Area | State |
|---|---|
| Speed abilities (first change) | done, except D9 |
| a. Status moves | rules compared; the player's own status moves only in part (F6) |
| b. Damage | rules compared; pairs in part |
| c. Turn order | rules compared; pairs in part |
| d. End of turn, hazards, switch-ins | rules compared; pairs in part |
| e. AI decisions | 36 scenarios pass; the player's action never changes the choice |

## Findings

All were found by reading, so each is **suspected** until a test reproduces it. Severity: H changes who wins, M costs
turns or HP in common fights, L is rare or small. Many abilities have an empty species list in the current ROM (only
`-1`), so findings about them are latent until a mon is given the ability.

### Asked for

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| A1 | `move_order.asm:111-349` | Swift Swim, Chlorophyll, Sand Rush and Slush Rush make the mon move first outright; they should double its Speed, shown in the Info tab | H | fixed (`GetBattleSpeeds`, `HasWeatherSpeed`) |

### Status moves

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| F1 | `ai/matchup.asm:6957`, `layers/ai_smart.asm:2614` | No AI check knows Sleep Powder, Stun Spore and PoisonPowder fail on Grass types | H | fixed (`AI_StatusMoveFails`) |
| F2 | `ai/matchup.asm:6979-6987` | Sleep moves need a type matchup in the simulation; `DoSleep` has no type check (Hypnosis into Dark, Sing into Ghost) | M | fixed (`AI_StatusMoveFails`) |
| F3 | `ai/matchup.asm:6647` | Simulated burn ignores Guts and Resilience | M | fixed |
| F4 | `ai/matchup.asm:6895, 6968` | A first-turn status ignores Infiltrator against Substitute and Safeguard | L | fixed (`AI_StatusMoveFails`) |
| F5 | `ai/player_setup_sim.asm:690-715` | The enemy's paralysis ignores Resilience | L | fixed |
| F6 | `ai/player_setup_sim.asm:439-640` | The player's status move always hits; plain poison, Leech Seed, confusion, Encore, Disable and Taunt aren't modelled | M | fixed for whether it works (Infiltrator, powder, abilities, sleep types); its hit chance, plain poison, Leech Seed, confusion, Encore, Disable and Taunt: not modelled |
| F7 | `layers/ai_smart.asm:714-764, 790-837, 2243-2298, 2718-2738` | List gaps: Taunt; burning Guts mons; Toxic into Poison Heal, Immunity, Guts; plain poison against Substitute | M | fixed |
| F8 | `layers/ai_smart.asm:2992` | Spite's PP check lacks `PP_MASK` | L | fixed |
| F9 | `layers/ai_smart.asm` `AI_Smart_Paralyze` | Ground against Thunder Wave is hard-coded (Foresight, inverse battles) | L | fixed (`AI_StatusMoveFails`) |
| F10 | `ai/redundant.asm` `.Swagger` | No Safeguard check (may be covered elsewhere) | L | rejected: `AI_StatusMoveFails` already stops it (scenario "no Swagger into Safeguard") |
| F11 | `effect_commands.asm:2422-2430` | Unaware's stat redo applies the frostbite drop without a Resilience check | L | fixed |
| F12 | `move_effects/disable.asm` | PP check without `PP_MASK` | L | fixed |
| F13 | `ai/sim_moves.asm:737-783` | Speed-lowering hits credited through Contrary, Resilience, Substitute and Mist | M | fixed |
| F14 | `layers/ai_basic.asm` `.check_levitate` | Spikes, Rain Dance, Sunny Day and Toxic Spikes were dismissed when the player's ability blocks that type (Mew's Levitate) | M | fixed |
| F15 | `ai/immune_moves.asm` | The final choice only dismissed immune attacks: a status move that fails (Safeguard, Mist, lowest stat, Substitute, types) could still win | H | fixed (`AI_StatusMoveFails`) |
| F69 | `heal_bell.asm`, `knock_out_abilities.asm`, `turn_end_abilities.asm` | Heal Bell, Renewal, Hydration and Tenacity left the bad-poison flag set: the next plain poison was a bad one | M | fixed |
| F70 | `turn_end_abilities.asm` `Hydration_Activate` | Hydration cured paralysis or a burn but the Speed or Attack stayed low | M | fixed |
| F71 | `magic_bounce.asm` `AI_MagicBounceBlocksMove` | A Mold Breaker mon (Haxorus) never used a status move on Espeon, though it lands | M | fixed |
| F72 | `boosting_abilities.asm` `HandleAnalytic` | The AI's damage uses last turn's order (`wEnemyGoesFirst`); no mon has Analytic | L | latent, not modelled |

### Damage

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| F20 | `ai/scoring.asm:72-135` | The layers' damage lacks Solid Rock, Fur Coat and Tinted Lens | M | fixed |
| F21 | `ai/matchup.asm:2170, 2292`, `ai/sim_moves.asm:281, 492, 949` | `MSim_DefensiveAbilities` applied to fixed-damage moves | M | fixed |
| F22 | `effect_commands.asm:2514-2532` | `SpeciesItemBoost` reads `wTempEnemyMonSpecies`: a benched Pikachu's Light Ball is missed in simulations | M | fixed |
| F23 | `ai/matchup.asm:2127-2135` | `MSim_HalveHits` misses the Hyper Beam and Gale Wings hits | M | fixed |
| F24 | `effective_defensive_abilities.asm:12-15` | Tinted Lens only at exactly 1/2, not on double resists | M | fixed |
| F25 | `effect_commands.asm:1566-1656` | A Sturdy mon's Focus Band never works; Sturdy at full HP uses up a Focus Sash | L | fixed |
| F26 | `layers/ai_basic.asm:293-373` | The knock-out bonus uses the highest roll and ignores Focus Sash, Sturdy and charge turns | M | fixed |
| F27 | `layers/ai_types.asm:32-100`, `layers/ai_aggressive.asm:9-73` | Fixed-damage moves get the super-effective bonus; moves with no PP or Disabled count | L | fixed |
| F28 | `ai/ko_checks.asm:71-109` | A charging player isn't treated as locked in | L | fixed |
| F29 | `ai/matchup.asm:8018-8043, 7472-7545` | Counter and Mirror Coat judged by the higher stat, doubled from the player's highest roll | M | fixed |
| F30 | `layers/ai_smart.asm:2364-2385` | Light Clay is credited to the wrong screen | L | fixed |
| F31 | `ai/matchup.asm` | Brick Break's screens stayed up in the simulation | M | fixed |
| F73 | `effect_commands.asm` `UnevolvedEviolite` | The Everstone (Eviolite) went by the species that's out: a benched Chansey's didn't count in the simulation | M | fixed |
| F74 | `effect_commands.asm` `UnevolvedEviolite` | Its +50% was added to the low byte alone: Defense 200 became 406, 300 became 322 | H | fixed |

### Turn order

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| F40 | `move_order.asm:111-138, 250-280` | A failed Quick Draw roll, or both sides having it, skips the weather speed abilities | M | fixed with A1 |
| F41 | `core.asm:609` | Prankster is missing from the AI's priority helpers | M | fixed |
| F42 | `ai/matchup.asm:1182-1233` | A Speed tie counts as a win | L | intended: a tie is ranked below any sure win |
| F43 | `ai/matchup.asm` | Trick Room battles: priority and Speed changes in the simulated order | M | fixed |

### End of turn, hazards, switch-ins

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| F50 | `effect_commands.asm:5609-5636` | King's Rock flinches an Unshaken mon | L | fixed |
| F51 | `core.asm:3790` | Sticky Web leaves `hBattleTurn` switched; prints "Speed fell" even when blocked | L | fixed |
| F52 | `core.asm:944` | Magic Guard's exit never reports a faint (probably masked) | L | fixed |
| F53 | `ai/matchup.asm:7832-7845` | Benched candidates inherit the active mon's trap turns | M | fixed |
| F54 | `ai/matchup.asm:424-447, 8443` | The slow pivot and Substitute checks ignore the player's Hyper Beam hit | M | fixed |
| F55 | `ai/matchup.asm:7036-7060` | `MSim_ResetActive` doesn't restore the contact, punish, knock, recoil and choice flags | M | fixed |
| F56 | `ai/matchup.asm` | Nightmare wasn't in the simulated end of turn | L | fixed |
| F57 | `core.asm` | Toxic Spikes read the wrong side's Safeguard; Sticky Web ignored Resilience and Contrary | M | fixed |
| F58 | `ai/matchup.asm` | Weather running out was a turn off | L | fixed |
| F59 | `ai/matchup.asm` | Seedfall was credited through a Substitute | L | fixed |
| F68 | `ai/matchup.asm` `MSim_Endures` | A simulated Focus Sash was never used up: it saved a healed mon again, and Unburden didn't go off | M | fixed |
| F75 | `core.asm` `UseConfusionHealingItem` | A Bitter Berry (or a Miracleberry that only cures confusion) doesn't go through `ConsumeHeldItem`, so Harvest can't regrow it (latent: no mon has Harvest) | L | fixed: it calls `RecordHarvestBerry` (`test_a_confusion_berry_can_be_harvested`) |
| F76 | `core.asm` `PassedBattleMonEntrance` | The player's Baton Pass passed the stat stages only; the enemy's also passes Substitute, Focus Energy, Leech Seed, Curse, confusion, Taunt, the bad-poison flag and being trapped (was D13; decided: the player's passes the same) | M | fixed |
| F77 | `ai/matchup.asm` `MSim_LoadCandidate` | The AI's simulation of its own Baton Pass passed the stat stages only: no Substitute (nor its taking the hit on the way in), Leech Seed or Taunt | M | fixed |
| F78 | `ai/matchup.asm` `msim_residual` | When Leech Seed drained a mon's last HP, the simulation gave the seeder nothing; the engine heals it by the HP drained (what that mon had left). Found by `tools/fuzz_ai_end_of_turn.py` | L | fixed (`test_simulated_leech_seed_ko_still_heals`; benchmark unchanged) |
| F79 | `ai/matchup.asm` `msim_acts`, `ai/plain_fight.asm` `plain_acts` | A hit that knocked the target out ended the simulated turn at once: no drain heal (the engine heals by the HP the target had left), no recoil and no Life Orb cost (the engine takes both, and they can make it a double KO). A draining hit also healed after the Life Orb cost instead of before it. Found by `tools/fuzz_ai_turn.py` | M | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects`, `test_plain_fight_drains_on_a_ko`; benchmark: setup v setup 4 switches to Celebi, not Dragonite) |
| F80 | `ai/matchup.asm` `msim_acts`, `ai/plain_fight.asm` `PlainSetup` | A hit the target is immune to (0 damage) still cost its user Rocky Helmet / Rough Skin recoil and Life Orb, and drained 1 HP; the engine's move fails, with no costs. And since F79 a Knock Off KO no longer took the Rocky Helmet before it hurt (the engine takes it first). Found by `tools/fuzz_ai_turn.py` | M | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `immune hit`, `knock off`; benchmark unchanged) |
| F81 | `ai/matchup.asm` `MSim_MoveContactHits`, `msim_acts` | A multi-hit move's Life Orb cost was taken once; the engine takes 1/10 after every hit (`BattleCommand_CheckFaint` runs per hit; files/BATTLE AI.md: "after each hit it deals"). Now counted per hit as Rocky Helmet is: two-hit moves 2, a 2-5 hit move the worst case for the AI (5 for its own, 2 for the player's; the count rides in the high nibble of `wMSimContact`). Found by `tools/fuzz_ai_turn.py --multi` | M | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `two-hit life orb`, `test_simulated_multi_hit_life_orb_counts_the_worst_case`; benchmark unchanged) |
| F82 | `ai/matchup.asm` `msim_acts`, `MSim_*MultiHit` | A multi-hit move was simulated as one hit: a Focus Sash or Sturdy saved its target from the whole move (the engine's only from the first hit), the costs of every counted hit were paid after one that knocked the target out (the engine's move ends there), and a user knocked out by Rocky Helmet mid-move still dealt the rest. Now played hit by hit, with the costs per hit (the AI's worst-case hits past the last one still paid when nothing faints). Found by `tools/fuzz_ai_turn.py --multi` | M | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `two-hit ko`, `two-hit ko on a helmet`, `helmet ko mid-move`, `sash vs multi-hit`; `test_near_calls.py` for the code moved to `ai/matchup_far.asm` to make room; benchmark unchanged) |
| F83 | `effect_commands.asm` (the type matchup), `ai/matchup.asm` `MSim_*Endures` | The AI's simulation saw False Swipe as doing nothing to a Ghost type (the engine picked False Swipe out by the move ID, `wCurPlayerMove` / `wCurEnemyMove`, which the simulation never sets; it now goes by the move's effect, the same in battle) and as able to knock a target out (it leaves 1 HP). Now a side's False Swipe (its strongest move, or the AI's forced first-turn move) leaves its target at least 1 HP (`MSIM_SWIPE_*` in `wMSimChoice`, in the hits memo; the plain loop hands such fights to the simulation). Found by `tools/fuzz_ai_turn.py --effects` | M | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `false swipe on a ghost`, `false swipe leaves 1 hp` and their player versions; the test now also checks that the same mons faint; benchmark unchanged) |
| F84 | `ai/matchup.asm` `MSim_MoveContactHits`, `MSim_*Endures` | The AI's simulation played Super Fang as a fixed hit of half the target's HP when the fight started, so two Super Fangs knocked out a mon from full HP; the engine halves the HP the target has when it lands (`BattleCommand_ConstantDamage`). Now marked in the hit's contact byte (`MSIM_HC_FANG_F`) and worked out from the target's HP at each hit (`MSim_FangHit`; the plain loop hands such fights to the simulation). Found by `tools/fuzz_ai_turn.py --effects` | M | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `super fang after poison` and the enemy's; benchmark unchanged) |
| F85 | `ai/matchup.asm` `MSim_TrapDamage` | At the end of a simulated turn the enemy's mon took its trap damage first and a KO there skipped the player's; `HandleWrap` hurts the player's mon first, then the enemy's, and only then checks who fainted. Now in that order, both ticks taken (both down: the player wins, as for sandstorm). Found by `tools/fuzz_ai_turn.py --effects` | L | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `trap damage player first`; end-of-turn fuzz 0 gaps; benchmark unchanged) |
| F86 | `ai/matchup.asm` `MSim_*Sucker`, `MSim_PlayTurn` | A simulated Sucker Punch always hit in full; the engine's does half damage when its target moved first or uses a status move (`BattleCommand_SuckerPunch`; the move's description: "Idle foes cuts damage"). Now halved when the user moves second, or its target heals, uses its forced first-turn status move, boosts or uses its status move (the player's set-up plans; not when its hit KOs) (`MSIM_E_FIRST_THIS_F` per turn; the hit's contact byte marks Sucker Punch: bit 7 without the multi-hit bits). Found by `tools/fuzz_ai_turn.py --effects` | M | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `sucker punch moving second` and the player's; benchmark unchanged) |
| F87 | `ai/matchup.asm` `MSim_PlayerCounterTakes`, `ai/matchup_far.asm` `MSim_PlayerCounterTurn` | The player's Counter / Mirror Coat were never played out in the AI's simulation (their power-1 hit counted). Decision (2026-12-26): model them. On a turn the enemy hits with its strongest move of the right kind and the player's mon lives it, the player counters when twice that beats its own hit: it goes last (`MSIM_P_COUNTERS_THIS_F`) and its hit is twice the enemy's as it lands (`BattleCommand_Counter`: wCurDamage, capped at $ffff; no Life Orb boost, burn or crit). Not against Ghost / Dark, a heal, recharge, sleep, priority or multi-hit turn. Per-run bits `MSIM_P_COUNTER_F` / `MSIM_P_MIRROR_COAT_F` in wMSimDrainRates (kept hits key: hits_memo); plain fight refuses them (.Special) | M | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `player counter`, `player mirror coat`, `player counter on a ghost`; `test_plain_fight_plays_the_full_fights_rules`; benchmark and fingerprint unchanged) |
| F88 | `ai/matchup.asm` `msim_acts`, `ai/matchup_far.asm` `MSim_FlailHit` | A simulated Flail / Reversal kept the power of its user's HP at the start of the fight; the engine's comes from the HP when it's used (`GetFlailPower`), so it grows as its user is hurt, even within the turn. Decision (2026-12-26): work it out per HP band. When a side's strongest move is one (`MSIM_E/P_BEST_FLAIL_F` in wMSimDrainRates, set with the best move's category; kept-hits key) and that's its hit this turn, the hit *= the band power at the simulated HP / the power it was worked out with, just before it lands. Plain fight refuses them. Approximation: scaling, not a new damage calc, so within rounding (`--effects 600 5 4`: Flail / Reversal gaps 8 to 2, at most 5 HP, with large power ratios); not the AI's forced first-turn Flail, nor when Flail isn't the strongest move at the start | M | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `flail after a hit`, `player reversal after a hit`; benchmark worst 91.6, fingerprint unchanged) |
| F89 | `ai/matchup_far.asm` `MSim_PlayerCounterTurn` | F87's Counter / Mirror Coat skipped the turn with the AI's forced first-turn attack, the one being decided, so it still hit into a Counter that knocks it out. Now that attack counts too, by its own category (`MSIM_T1_SPECIAL_F` in wMSimChoice, set where it's captured). Found by a decision scenario (step 4) | M | fixed (`test_ai_makes_the_clearly_right_choice` `no physical hit into a lethal Counter`, `no special hit into a lethal Mirror Coat`; benchmark and fingerprint unchanged) |
| F90 | `ai/matchup_far.asm` `MSim_FlailHit` | F88 scaled a Flail / Reversal hit by the power ratio, but the damage formula adds +2 and rounds after the power, so at a big power change (x5, x10) the hit was up to 5 HP off (`--effects 600 5 4`: 2 gaps). Now, when the band has changed and the hit is still the one worked out at the start (no boost since), the damage is worked out again with the simulated HP in the mon's place (`AIDamageCalc` / `AIPlayerDamageCalc` with its Flail / Reversal loaded: exact, these don't roll; `MSim_Begin` saved what that overwrites); else it still scales | L | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `player flail, power x5`, `reversal, power changed`, failing before; `--effects`: no Flail gaps; benchmark worst 91.6, fingerprint unchanged) |
| F91 | `ai/matchup.asm` `MSim_EnemyMoveDamage`, `MSim_PlayerMoveDamage`, `MSim_KeepDud` | A Dream Eater on an awake target was dropped from a side's moves, so a side with no other attack moved at normal priority; in the engine it fails but moves at priority 2 (`MoveEffectPriorities`), as Sucker Punch, so the faster one goes first, and a Sucker Punch after it fails (half damage). Now it's kept as a 0 hit with its priority (`MSim_KeepBest`: an equal hit with priority wins), so it only counts when the side has no other attack; kept-hits key unchanged (`BEST_PRIO` is in it) | L | fixed (`test_simulated_ko_turn_keeps_the_hits_own_effects` `player sucker punch vs a failing dream eater` and the enemy's, failing before; all four AI fuzzes 0 gaps; benchmark worst 91.6, fingerprint unchanged) |
| F92 | `ai/matchup.asm` `MSim_SubtractCost`, `MSim_RestartHP`, `ai/matchup_far.asm` `MSim_CandidateTakenShare` | Decision (after F79): the switch-in picker ranked winners by all the HP they lose, so since F79 (a KO costs its Life Orb / recoil) it passed over Life Orb and recoil winners. Now a winner's own costs add up in `wMSimEnemyOwnCost` (reset with each run's start HP, kept by the set-up checkpoint) and are left out of its share; they still decide whether it wins. The voluntary switch's 1/8 and 3/4 thresholds read the same share. Self-play, 2400 paired battles (`400 31 6` vs greedy and smart, 40 sets; `400 11 6 --sets 16` vs greedy): better in 20, worse in 7; vs smart 58.9% (57.8%). Fingerprint: no choice changes; benchmark worst 91.6. `test_switch_in_ranking_counts_only_the_damage_the_foe_deals` |
| F93 | `ai/matchup.asm` `MSim_PlayerDealtShare` | The share of the player's max HP a candidate's losing run took off (the "most damage" fallback pick, `wMSimBestDealt`) was its HP before less its HP after, with no floor: a player's mon that ended above where it started (Leftovers, drain, a heal, while the candidate did little) wrapped round to a huge share, so that candidate looked like the one that does the most damage. Now it's 0 then. Self-play vs HEAD, 3200 paired battles (`400 31 6` and `400 11 6 --sets 16`, vs smart and greedy): better in 38, worse in 24. Fingerprint 35 differ (the picks); all four AI fuzzes 0 gaps; benchmark worst 91.6 | M | fixed (`test_a_player_mon_that_ends_above_its_start_hp_took_nothing`, failing before) |
| F94 | `ai/matchup.asm` `MSim_SubtractCost`, `MSim_PlayerDealtShare`, `MSim_PlayerLeftShare`, `MSim_SetActiveHP`, `player_setup_sim.asm` | Decision (the mirror of F92, the user's choice): since F79 the player's mon's own Life Orb / recoil costs counted as damage the AI's mon did. Staying in on a Life Orb attacker looked better than it was (self-play 150.1: Zapdos stays in at 129 HP vs a Life Orb Espeon and loses; the old build switched to Houndoom), and a candidate knocked out before it moves still "dealt" the attacker's Life Orb cost (201.1). Now the player's costs add up in `wMSimPlayerOwnCost` (reset with the enemy's, with each active run's start HP, kept by the set-up checkpoint) and are given back in both shares (at most its max HP). Self-play vs F93, 3200 paired battles: better in 40, worse in 24 (vs HEAD with F93: 78 and 48, net +30; it wins back 17 of the 30 battles the 2026-12-25 build won and HEAD lost). Fingerprint vs HEAD 40 differ; all four AI fuzzes 0 gaps; benchmark worst 91.5 | M | fixed (`test_a_mon_knocked_out_before_it_moves_deals_nothing` Life Orb, recoil; the clearly-right choice "switch to an immune winner when staying loses badly"; failing before) |
| F95 | `ai/layers/ai_smart.asm` `AI_Smart_SetupDance` | Found checking `files/BATTLE AI.md` against the code: past +2, Swords Dance, Nasty Plot, Calm Mind, Quiver Dance and Bulk Up stop boosting once their hits already 2HKO, but Dragon Dance and Mystic Dance didn't. `ShouldAIBoost` only covers that when the player isn't a physical attacker, so against one they kept boosting. Now they check `CanAI2HKO` too. Self-play (2400 paired battles vs lookahead, smart, greedy): no battle changes; fingerprint vs F94 0 differ; all four AI fuzzes 0 gaps; benchmark worst 91.5, average 41.0 | L | fixed (`test_ai_past_plus_two_stops_boosting_once_it_2hkos`, Dragon Dance and Mystic Dance failing before) |

### Decisions

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| F60 | `ai/switching.asm:243-280` | `AI_FindTeleportSlot` ignores Taunt and Assault Vest | H | fixed |
| F61 | `layers/ai_smart.asm:1412-1444` | `AI_Smart_SetupDance` has no "up to +2" encouragement; its partner list is short | M | fixed |
| F62 | `ai/matchup.asm:7560-7588, 6829-6843` | A move that can miss must win after a first-turn miss; its damage comes from the missed run | M | fixed |
| F63 | `ai/scoring.asm:18-30, 571-579` | The boost list lacks Mystic Dance, Barrier and Agility; the 2HKO rule is skipped against physical attackers | M | fixed (list); skipping the 2HKO rule against physical attackers is intended |
| F64 | `ai/last_turn.asm:37-54, 456-465`, `ai/sim_moves.asm:585-593` | Scores floor at 1, making ties; `AI_LastTurn` lacks Taunt and Magic Bounce checks | M | fixed |
| F65 | `ai/switching.asm:168-209` | A smart switch isn't compared with staying, and doesn't fall back to `AI_MatchupSwitch` | M | fixed |
| F66 | `ai/switching.asm:282-303` | A pivot move is picked against a player in the air or underground | L | fixed |
| F67 | `ai/turn_reads.asm:27-34` | Stale `wMSimMoveWinsVs` | L | fixed |

Dead code: `ai/matchup.asm:546-549`, `ai/double_switch.asm:633-636`, `layers/ai_smart_switch.asm:38-40`. The comments at
`trainer_data_constants.asm:16` and `battle_constants.asm:36` disagree.

Not modelled by the simulation (known): confusion self-hits, full paralysis, Sleep Talk while asleep, Double Team as a
boost; the strongest move is picked by damage alone.

## Needs decision

Decided by the user, 2026-12-26 (the engine ones are done in `docs/engine_audit.md`, the AI ones after it):

- D1: change: a mon doesn't always have to stay in for one turn after it switched in. Done: the next turn it goes out again only to a mon that wins the 1-on-1 (not just to do more damage, nor to switch ahead of the player's likely switch-in, so there is no back-and-forth); `AI_MatchupSwitch`, `test_ai_matchup_switch_right_after_a_switch`. Benchmark unchanged (40.1 average, 91.7 worst).
- D2, D3, D4, D5, D8: keep.
- D6: change: Rapid Spin clears the hazards on the user's side only. Done: `docs/engine_audit.md` E30, with `AI_HazardRemoval`.
- D7: change: a Steel / Poison mon (either type order) absorbs Toxic Spikes. Done: `docs/engine_audit.md` E29.
- D9: change: Unburden doubles Speed, as Agility does (+2 stages). Done: `docs/engine_audit.md` E32.
- D10 (done: `docs/engine_audit.md` E33): change: fleeing compares the Speeds as the battle has them (stages such as Agility's, weather speed abilities and the other Speed changes), not the plain stats.
- D11: change: Transform fails against a Substitute; the AI knows it. Done: `docs/engine_audit.md` E31 (the AI already dismissed it).
- D12: bug: Mist always stops Intimidate and Sticky Web. Done: `docs/engine_audit.md` E28 (Menace, Stifling Aura and Infernal Howl too), the sim's entry drops and Sticky Web check Mist.

As they were:

- D1: a mon always stays in for one turn after it switched in.
- D2: other trainers stop after 5 voluntary switches (`AI_NONBOSS_SWITCH_CAP`).
- D3: 10% of the time the AI stays in anyway.
- D4: Smeargle never switches.
- D5: trainers use no items.
- D6: Rapid Spin clears the hazards on both sides (`rapid_spin.asm:10`).
- D7: a Steel / Poison mon with Steel first doesn't absorb Toxic Spikes (`core.asm:3673-3689`).
- D8: Solid Rock quarters 4x hits.
- D9: Unburden gives +1 Speed stage when the item is lost (it doubles Speed in the main games). Left as it is: the change
  covered the abilities that made a mon move first. Speed Boost is +1 stage a turn, as in the main games.
- D11: Transform works on a mon behind a Substitute (it fails in the main games). The AI never tries it there.
- D12: Mist stops Intimidate and Sticky Web only if the last move used was a stat-lowering one (`CheckMist` reads a
  stale move effect).
- D10: fleeing from wild mons still compares the plain Speeds.

## Rules

Implementation, AI copies and state per rule. Rules are added as their area is worked on.

| Rule | Engine | AI copies | State |
|---|---|---|---|
| Swift Swim, Chlorophyll, Sand Rush, Slush Rush double Speed | `GetBattleSpeeds` (`move_order.asm`) | the same routine: `DoesAIOutSpeedPlayer`, `AI_WeatherMoveHelps`, the simulation's Speed changes | match for order, Trick Room and Info tab; the simulation's own Speed changes are untested |
| A status move's failure: type, powder on Grass, status already there, Safeguard, Substitute, Mist, lowest stat, Taunt | the move's effect commands | `AI_StatusMoveFails`: `AI_Basic`, `AI_DismissImmuneMoves`, `MSim_T1Inflict` | match: 21 moves x 9 targets x 13 field states |
| Abilities that stop one: Serenity, Leaf Guard, Overcoat, Magic Bounce, Oblivious, Resilience, Ultimate, Contrary, Grounded, Immunity, Flame Ward, Levitate, with Neutralizing Gas and Mold Breaker; Infiltrator | the same | the same | match |
| Ultimate: no recoil from recoil moves (Struggle's still), no Life Orb cost, its own Toxic / Flame Orb doesn't status it (`docs/engine_audit.md` N16) | `BattleCommand_Recoil`, `BattleCommand_CheckFaint`, `HandleFlameOrb`, `HandleToxicOrb` | `MSim_MoveRecoil`, `MSim_*LifeOrb`, `MSim_TurnEndOrbs`, `AI_Smart_RecoilHit` | match (recoil, Life Orb, Orbs at the end of a turn); the recoil penalty untested |
| The player's status moves on the enemy's mon | as above | `MSim_PlayerStatusFind` | match for sleep, paralysis, burn and Toxic; the rest not modelled |
| Burn and paralysis on the stats (Guts, Resilience) | `ApplyBrnEffectOnAttack`, `ApplyPrzEffectOnSpeed` | the same routines | match |
| Stat drops from hits (Icy Wind...) | `BattleCommand_StatDown` | `AI_StatDropFails` | match |
| Curing a status | Heal Bell, Renewal, Hydration, Tenacity | none needed | engine tested; the simulation doesn't play out Hydration or Tenacity cures |
| Damage: abilities, items, fixed damage, multi-hit | `effect_commands.asm`, `boosting_abilities.asm`, `effective_defensive_abilities.asm` | the engine's own routines; `MSim_DefensiveAbilities` | match, except the average of multi-hit moves (counted as one hit) |
| Turn order: priority, Prankster, Gale Wings, Quick Draw, paralysis, Choice Scarf, Trick Room | `DetermineMoveOrder` | `DoesAIOutSpeedPlayer`, the simulation | match |
| End of turn: weather, poison, burn, Leech Seed, Curse, Nightmare, traps, Leftovers, orbs, Berries | `core.asm`, `turn_end_effects.asm` | `MSim_*Residual` | match; Bad Dreams not modelled (no mon has it) |
| Entry hazards, entry abilities | `SpikesDamage`, `entry_abilities.asm` | `MSim_LoadSlot`, `entry_sim.asm` | match |
| Focus Sash, Sturdy, Focus Band | `BattleCommand_ApplyDamage` | `MSim_Endures` | match; Focus Band only as a luck check |

Skipped combinations (status moves): two field states at once, an ability with a field state other than sun, moves against a
mon in the air or underground. Attract, Disable, Encore, Spite, Mean Look, Foresight, Roar, Transform and Perish Song were
compared once by hand (types x field states) without a kept test: only Transform differed (D11).

Skipped elsewhere: two abilities and an item at once; damage with weather, a screen and an item together; three or more end-of-turn effects on one mon; hazards with a held weather item and an
entry ability; link battles; inverse battles; Battle Tower rules.

## Coverage

**Read** in full: all of `engine/battle/ai/`; all of `engine/abilities/` except `send_out_popup.asm` (display); all of `engine/battle/move_effects/`; `core3.asm`, `effect_commands_2.asm`,
`effect_commands_far.asm`, `consume_held_item.asm`, `contact_recoil.asm`, `damage_preview.asm`, `hidden_power.asm`,
`misc.asm`, `move_order.asm`, `read_trainer_attributes.asm`, `read_trainer_dvs.asm`, `turn_end_effects.asm`,
`type_chart_scan.asm`.

**Partly read** here (`core.asm`: read in full by the engine audit): `effect_commands.asm` (46-6860), `core2.asm` (560-980, 1500-1850), `read_trainer_party.asm` (1-140).

**Unread**: `far_command_index.asm`, `move_info.asm`, `start_battle.asm`, `used_move_text.asm`, `wild_flee.asm`,
`wild_item_drop.asm`, `wild_area_special_moves.asm`, `auto_wild.asm`, `evolve_battle.asm`, `ability_popup.asm`,
`menu.asm`, `final_text.asm`, `returntobattle_useball.asm`; display only: `anim_hp_bar.asm`, `battle_transition.asm`,
`battlestart_copytilemapatonce.asm`, `check_battle_scene.asm`, `link_record.asm`, `sliding_intro.asm`,
`trainer_huds.asm`, `update_battle_huds.asm`, `vs_intro.asm`, `send_out_popup.asm`.
