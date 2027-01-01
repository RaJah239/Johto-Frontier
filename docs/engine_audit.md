# Battle engine audit

The working ledger for the engine audit (rules as the engine plays them, not the AI's choices). Read it first, then
continue from **Next**. Update it after every batch. The earlier AI audit is `docs/battle_audit.md`: its findings
F1-F77 and decisions D1-D12 are not repeated here.

- Sources, in order: the docs and code comments, the in-game descriptions, the same rule elsewhere in the engine and for
  the other side, the official games (a hint only). If they disagree, or it may be intended: **needs decision**.
- Finding status: suspected, confirmed (a test fails), rejected, intended, needs decision, fixed.
- Rule state: correct (a test ran and passed), wrong, needs decision, untested.
- Severity: H changes who wins, M costs turns or HP in common fights, L is rare or small.
- Tests: `tests/emulator/test_engine_audit.py` (uses `battle_lab.py`). One commit per fix. Nothing is pushed.
- Tests while auditing: the new tests on their own, then `make test-battle` (about 11 minutes) before each commit that changes the engine. The full suite only once, at the end of the audit: it is about the battle system (the user's rule, 2026-12-26).

## Next

Full suite (the audit's end, 2026-12-26, at 27d3619c3e; two halves, 17 and 30 min): 4561 passed, 3 failed, none from the audit: `test_debug_menu.py::test_debug_basics_gives_the_old_debug_radio_kit` (Debug Basics' first mon has species ID 116, the test expects 115) and `test_learn_move.py::test_one_press_on_the_text_opens_the_move_screen` (ForgetMove, not ChooseMoveToReplace) fail the same on d425c8acfa, before the audit's last day; `test_16bit_storage.py::test_static_storage_sites` passes there and fails here only on `.claude/worktrees/evo-spotlight` (another session's prunable worktree inside the repo folder). Previous: 3523 passed (2026-12-25).

1. Every move effect has a test now.
2. Pairs done for the abilities mons have (Substitute, Protect, Transform, Mold Breaker, Trick Room with Quick Claw). Send-out order done for a switch (`SpikesDamage`); a replacement after a faint and Baton Pass call the same routine. Entry abilities with mons done. Held items: every one in a battle has a test now (Amulet Coin is a mod now). `data/types`: read (the build asserts no duplicate matchup; inverse chart: N10). Battle Info's effect lists (`core2.asm` `FieldInfoEffects`, `StatusInfoEffects`, `OtherInfoEffects`): read, the same for both sides; Disable now reads the right byte (E15); "Trapped" reads the trapper's `CANT_RUN` as the escape checks do (Mean Look sets it on its user). HUD files and `send_out_popup.asm`: read (E25). HUD drawing in `core.asm` read (E26; gender from the original mon, shininess from the copied DVs, both sides). Attract tested. Magic Guard tested and N14 done. Solar Power, Quick Draw and Neutralizing Gas tested (no bug). The damage abilities tested (Rivalry: E27). N15, N16, D12 (E28), D7 (E29), D6 (E30), D11 (E31), D9 (E32) and D10 (E33) done (the user's decisions D6-D12). Next: the rest of the empty ability lists (via `lab.ability`; about 70: `test_battle_audit.py` compares some with the AI's copy, not with their descriptions): accuracy and crits done (the never-miss ones, Keen Eye; Super Luck, Slash / Leaf Blade Crits; Sniper with the damage ones) and defense done (Flame Ward, Waterproof, Immunity, Rough Skin, Sturdy, Unshaken, Sticky Hold, Serenity, Overcoat's powder; Magic Guard, Oblivious had tests) and entry done (all 20 empty lists, Allure and Chaotic Boost apart) and the KO ones (E34), Aftermath, Pressure, Unaware, Feral Mind, Kindle, Sure Shock and Harvest, then Stall, Snow Cloak and Overcoat's sandstorm done (Tinted Lens had a test; the comments promised Overcoat snow immunity, but snow does no damage: fixed); the empty ability lists are finished. Pairs for them: Mold Breaker against the defensive ones done (Flame Ward, Waterproof, Immunity, Pillow Fort, Chrysalis Hide, Sturdy, Unaware, Leaf Guard; Thick Fat and Multiscale had tests). Substitute with the entry ones: the AI's comparison covered all but Allure and Imposter; Imposter (E35) and Allure done; the player's entry abilities against the enemy's Substitute done (no bug); Imposter against a transformed or hidden mon (E36) done. Transform takes the target's stat ability (Super Luck; Levitate: E26) and Baton Pass into an entry stat ability stacks (Battle Drive, Fade In): done, no bug. The pairs are finished. Switching, Baton Pass and double faints done. End of turn done: timers, Perish Song (Leftovers, weather, Wrap, orbs and Trick Room had tests already). (The empty ability lists were skipped at first: no mon has them; now tested, their pairs next.)
3. Rules table: fill in from the move effects, abilities and items; write the table-driven tests. The untested rows now have tests (the weather heal, Encore's count and the Choice lock's item loss were new: E37; the damage rows had theirs in `test_damage_factors`); Taunt tested too; only the HP fractions are left as correct by reading (max HP 714 at most). Step 3 done: next the full suite (step 4).
4. Then the full suite once (the audit's end): done, see above. The engine audit is finished; next step 5 (F75, D1 and the Trick Room turn-order pairs done; `core.asm` was read here; thinking time goes on as step 6.1).
5. After the engine audit: the AI audit's open **Next** items in `docs/battle_audit.md` (D1, thinking time, F75,
   turn-order pairs with Trick Room) (the user's order, 2026-12-26).
6. Then the AI strength plan (the user's order, 2026-12-26), in this order:
   1. Thinking time: profile the worst turns (`tools/benchmark_ai.py`; worst about 91.6 frames, goal 30), cache more
      (the hits memo), cut options early; then a test that fails if any benchmark turn goes over a set budget.
      Done: the profile (`docs/battle_audit.md` Thinking time) and the budget test (`test_ai_budget.py`, in
      `make test-battle`: 96 frames a turn, 42 on average; lower them as the AI gets faster). Speed-up (the user's
      choice: ability flags per decision, fewer bank-switched calls, same choices): the flag cache is done
      (`ability_flags.asm`; `tools/ai_fingerprint.py --compare`: 415 cases, 0 differ; worst 90.8, average 40.5).
      The far calls are left as they are (no free room in the AI's banks to move code next to its callers; about 5
      frames at most): the user's decision (2026-12-26), stop here and keep the cache. Step 6.1 is done.
   2. Predictions against outcomes: thousands of random seeded battles; each turn, the sim's predicted damage, KOs,
      move order and end-of-turn HP against what the engine did. Every gap is a bug or an unmodelled rule.
      Damage done (2026-12-26): `tools/fuzz_ai_damage.py 1500 2` (random species and their abilities, 43 plain
      damaging moves, 13 held items on either side, the 5 weathers): 0 gaps in 1467 cases; with every species (past index 254 too), `fuzz_ai_damage.py 2000 5`: 0 gaps in 2000. Its engine hit loads
      the move struct first, as choosing the move does (CheckTurn's Taunt / Assault Vest checks read it). Left:
      Move order done: `tools/fuzz_ai_order.py 2000 2` (random species and their speed abilities, Choice Scarf,
      Quick Claw with no roll landing, paralysis, Speed stages, weather, Trick Room): 0 gaps in 2000 (12 exact ties
      skipped). End of turn done: `tools/fuzz_ai_end_of_turn.py 2000 2` (random species, statuses, held items,
      weather, and Toxic, both Leech Seeds, Curse, Nightmare and Wrap at once): it found F78 (a Leech Seed KO
      didn't heal the seeder in the simulation, fixed); after it, the only gaps were Tenacity's 1/3 roll (the
      simulation counts the cure on the 3rd turn: Haxorus left out). Whole turns with KOs: `tools/fuzz_ai_turn.py`
      (test_battle_audit.whole_turn: the engine's move order, both moves, residual and end of turn against
      MSim_ChooseActions + MSim_PlayTurn; draining, recoil, Life Orb, Focus Sash, Rocky Helmet, statuses, weather;
      moves that lower the user's own stats left out, as they aren't played out): it found F79 (a KO hit lost its
      drain, recoil and Life Orb cost, and drain came after Life Orb; fixed) and F80 (an immune hit still paid its costs;
      a Knock Off KO no longer took the Rocky Helmet first; fixed). `fuzz_ai_turn.py 2000 2` after F80, with
      the stats a status gives applied first (`status_stats`: the lab sets a burn without halving Attack): 2 gaps, both
      a Life Orb that Knock Off takes, whose boost and cost go on in the simulation (documented as not modelled).
      Multi-hit (`fuzz_ai_turn.py N seed jobs --multi`: the engine plays the hits the simulation counts, 2 for the
      AI's 2-5 hit move and 3 for the player's, `test_battle_audit.multi_hits`; their worst-case Life Orb and
      contact recoil left out): it found F81 (Life Orb once per move, not per hit; fixed). `--multi 1000 3`: 10 gaps,
      all F82 (fixed: the move is played hit by hit, so a KO ends it, a user Rocky Helmet downs deals no more and
      Focus Sash / Sturdy save only from the first hit). `--multi 1000 3 4` after F82: 2 gaps, both documented
      approximations (a Life Orb Knock Off takes; a Choice Band Knock Off takes, its boost about 2/3 off). Room for F82:
      cold parts of `ai/matchup.asm` moved to `ai/matchup_far.asm`; `test_near_calls.py` checks no near call or jump
      crosses banks in engine/battle and engine/abilities (one did, and changed choices). Other move effects
      (`fuzz_ai_turn.py N seed jobs --effects`: fixed damage, power from a status, HP, item or weight, recharge, trapping,
      Sucker Punch, Counter / Mirror Coat, Explosion, False Swipe...): `--effects 600 5 4`: 37 gaps. Fixed so far: F83
      (False Swipe: hits Ghosts, leaves 1 HP). Sorted: Sucker Punch and Counter were harness gaps (`engine_turn`
      now sets `wEnemyGoesFirst` and the counter moves, which the battle loop and the silenced used-move text set).
      Fixed: F84 (Super Fang was played as a fixed hit of half the HP at the start of the fight; now half the
      HP the target has when it lands) and F85 (the enemy's trap damage came first; `HandleWrap` hurts the player's
      mon first) and F86 (Sucker Punch hit in full when it moved second or met a status move). `--effects 600 5 4`
      after F86: 9 gaps, 8 of them Flail / Reversal; the last a Sucker Punch against a move the simulation doesn't
      play out (Dream Eater on an awake target: its priority isn't counted), left as an approximation. Open: (b) Flail / Reversal take their power from the
      HP at the start of the fight, not when used: decided (2026-12-26) to work it out per HP band in the simulation,
      at some thinking cost: done, F88 (`--effects` after F88: 3 gaps, 2 Flail / Reversal rounding at large power
      ratios, 1 Sucker Punch vs Dream Eater; all approximations; the Flail rounding fixed later, F90: worked out again at the new HP; Sucker Punch vs Dream Eater, F91: `--effects` 0 gaps). (c) The AI's forced Counter / Mirror Coat match the engine
      (`test_simulated_counter_hits_back_what_it_took`, a Focus Sash too); Explosion's trade not yet compared. The
      player's Counter / Mirror Coat aren't played out: decided (2026-12-26) to model them: done, F87. Explosion's trade matches the engine (`test_simulated_explosion_trades_as_the_engines`). Step 2 done; next: step 3.
   3. No input reading: the same battle state with different player menu choices must give the same AI decision.
      Done: `test_the_players_action_this_turn_never_changes_the_ais_choice` (the choice made after it thinks) and
      `test_menu_leftovers_never_change_the_ais_choice` (what the menu and the last turn's choice leave in RAM while it
      thinks: cursors, joypad, the last chosen move / action / item). No leak found.
   4. Decision scenarios: positions with a clear best action (a KO, a safe switch-in, a safe set-up turn, a coming
      revenge kill); each test asserts the AI's pick. `SCENARIOS` (`test_ai_makes_the_clearly_right_choice`): 38
      before, +2 for the player's Counter / Mirror Coat, which found F89. The switch-in after a faint:
      `test_ai_sends_out_the_clearly_right_mon_after_a_faint` (a revenge kill by speed or priority, an immune mon):
      right. Step 4 done.
   5. Strength by self-play: the AI against an older build and simple baselines (random, greedy damage) over many
      seeded battles; win rates show whether a change made it stronger. Tool: `tools/selfplay_ai.py` (TESTING.md).
      `400 11 6` (800 battles, 16 sets, 3 on 3): vs random 88.5% (the 2026-12-25 build 88.9%), vs greedy 70.0%
      (71.8%). Battle by battle vs greedy, 774 the same, the old build wins 20 that this one loses and loses 6 that this
      one wins (vs random 9 and 6). Bisected to F79 (`cbb71829ed` plays as the old build, `b403b4670f` as this one): a
      KO now costs its user its Life Orb / recoil, as the engine does, and the switch-in pick (`MSim_FindBest`: the
      winner that loses the smallest share of its max HP) then passes over a Life Orb winner for one that wins as
      cleanly without it (battle 197: Dragonite, locked into Outrage, over Gengar for a 54 HP Milotic; with no Life
      Orb on Gengar this build picks Gengar and wins). The model is right; the ranking was "needs decision".
      Tried both (F92): ranking winners by the damage the foe deals (own Life Orb / recoil left out) wins 20 paired
      battles the old ranking loses and loses 7 (2400 battles), so it's kept; it wins back 3 of F79's 14. Self-play
      then got 24 more sets (40) and a `smart` player (sure KOs, safe heals / set-up / status, best matchup): the AI
      wins 69.4% vs greedy, 57.8% vs smart (`400 31 6`, F91), 58.9% vs smart with F92. Step 5 done.
      Two more rounds (2026-12-26, the user's last self-play tuning): (1) the battles the 2026-12-25 build wins and
      HEAD loses (`400 31 6`: 30 old-only, 17 HEAD-only) traced to F79 (150.1, 201.1: the player's own Life Orb cost
      counted as the AI's damage), F92's own trade-off (214.0, left) and noise (270.0); F93 (a share that wrapped
      round) and F94 (F92's mirror for the player's costs) kept: +30 net over 3200 paired battles vs HEAD; vs smart
      59.1% (`400 31 6`), vs greedy 70.8%. (2) Average damage rolls (236/255 for the player's hits, or for both sides,
      behind an `AI_ROLLS` build switch; off played as HEAD, fingerprint 0 differ): 1600 paired battles each vs HEAD,
      player side only net -7 (smart 465, greedy 555), both sides net -22 (464, 541): dropped, not committed. Tuning by
      self-play stops here.
      A stronger yardstick (2026-12-26): `--policy lookahead` plays out two turns in a model of the two mons out,
      for each move and switch, and switches by choice. The AI wins 50.1% (`400 31 6`) and 50.0% (`400 11 6`, 40
      sets) against it: level. With its switches turned off it is no better than smart (the AI wins 58.8%), so what
      the AI loses to is switching. In Elo terms the AI is about +355 over random, +155 over greedy, +65 over smart
      and level with lookahead.
      Three guesses from traces of battles lost only to lookahead, probed (2026-12-27; keep rule: +10 net over 800
      paired battles each vs lookahead, smart and greedy, no bot -10). (1) "The 1-on-1 runs out of turns and reads no
      loss": wrong, it sees the loss (28.0: Snorlax and Scizor really lose to Clefable coming in); the gap is the
      player's heal timing. One piece of it: "heal only if it is bigger than the hit" leaves Leftovers out (2.0: Recover
      103 + Leftovers 12 = Aerodactyl's 115). Counting them (heal + Leftovers >= the hit): net +1 (+2, 0, -1;
      benchmark worst 91.5, average 41.2): dropped. (2) "Switching into resists is free": rare where the AI could know
      (165 switches in 200 battles, 35 after the player's 2nd, 5 with a better hedging attack); expecting a switch
      after one (`AI_SWITCHY_PLAYER` 1): net +1 (+1, 0, 0): dropped. (3) "Roar wasted": wrong, it was Stealth Rock +
      Roar (2.0). Nothing kept.
      `files/BATTLE AI.md` checked against the AI sources (2026-12-27): about a dozen claims fixed (what the AI sees of
      the player's team, heal scoring, smart switching's Accuracy rule, the switch-in tie-break's trigger, ...). One
      code bug: Dragon Dance / Mystic Dance kept boosting past +2 into a 2HKO against a physical attacker (F95).
      Not every sentence was traced through the code: the 1-on-1 details were checked against the routines' header
      comments, the move scoring against each handler.

Full suite (the AI plan's end, 2026-12-26, at cd98621331; two halves, 29 and 21 min): 4627 passed, 5 failed. Two were
`test_battle_menu_thinking.py`'s "odd damage" list screens: F84 (Super Fang played out when it lands) cut that
matchup's thinking to 5 frames, too short to look at every move; the screen now uses `rotated(WALLS, 2)` (96 frames),
same moves (115 passed). The other 3 are the ones above (Debug Basics' species, ForgetMove, `.claude/worktrees`).

Full suite (after F93, F94 and the test fixes, 2026-12-26, at 27fef47dd6; two halves, 19 and 26 min): 4644 passed,
0 failed. The three old failures are fixed: Debug Basics now gives Gyarados and level 50 mons (the test was stale); the
storage scan skips hidden folders (other worktrees); learning a fourth move takes a press on each text box (3, then the
move screen: the old one-press test failed from its own commit) and the prompt's doubled "to" is gone.

## Coverage

Line ranges are this audit's reads. "AI audit" means read in `docs/battle_audit.md` (with the AI in mind).

| File | State | Read |
|---|---|---|
| `core.asm` (8680) | read (all; 2841-3120 send-out display and 7200-end Exp bar, intro, battle start read here last) | AI audit: 127-1146, 3500-4450, 5512-5745, 6306-6900. Here: 1140-1760 (residual tail, HP fractions, SubtractHP, RestoreHP, enemy faint, Exp. Share), 1761-2081 (win, money, Pay Day, victory music), 2082-2260 (player faint, send-out), 2383-2482 (loss), 2592-2840 (forced and AI enemy switch, LoadEnemyMonToSwitchTo, final-mon music), 5808-6305 (LoadEnemyMon), 3153-3336 (fit-mon check, running away, link forfeit), 5020-5167 (player switch, TeleportUserTrapped), 3121-3152, 3346-3499, 5164-5213, 5636-5807, 6961-7200 (EVs, Exp), 5214-5640 (Run, MoveSelectionScreen, move swap, CheckPlayerHasUsableMoves), 2261-2591 (party menu, faint animation), 4450-5019 (HUDs, battle menu, Pack, PKMN menu) |
| `core2.asm` | read | AI audit: 560-980, 1500-1850. Here: all the rest (accuracy helpers, field weather, Exp. Share EVs, Battle Info pages) |
| `effect_commands.asm` | read | AI audit: 46-6860. Here again: 700-810 (DoTurn, Choice lock), 905-995 (weather, STAB), 2140-2280 (player's damage stats), 2860-3250 (damage formula, items, cap, crits), 6640-6800 (weather heal), 6860-end (weather shards, Type Sync), 200-360 and 480-625 (turn checks: Disable, Taunt, confusion, attraction, Assault Vest; both sides match) |
| `misc.asm` | read | `DoWeatherModifiers` again |
| `core3.asm` 365-438 (`HandleWrap`) | read again | |
| `wild_flee.asm`, `wild_item_drop.asm`, `move_info.asm`, `evolve_battle.asm` | read | |
| `start_battle.asm` | read | 1-256; E24 |
| `move_effects/baton_pass.asm`, `knock_off.asm`, `thief.asm`, `trick.asm`, `hitandswitch.asm`, `encore.asm` 30-55 | read again | |
| `turn_end_effects.asm` 1-100 (Encore, Trick Room) | read again | |
| `entry_abilities.asm` 1-190 | read again | |
| `read_trainer_party.asm` | read | AI audit: 1-140. Here: the rest (scaled parties, PP, traits, EVs, Cal, shuffle, borrowed party, reward, dynamic levels) |
| `move_effects/*` | read | AI audit |
| `engine/abilities/*` | read | AI audit (`send_out_popup.asm`: display, unread) |
| `core3.asm`, `effect_commands_2.asm`, `effect_commands_far.asm`, `consume_held_item.asm`, `contact_recoil.asm`, `damage_preview.asm`, `hidden_power.asm`, `misc.asm`, `move_order.asm`, `read_trainer_attributes.asm`, `read_trainer_dvs.asm`, `turn_end_effects.asm`, `type_chart_scan.asm` | read | AI audit |
| `far_command_index.asm`, `wild_area_special_moves.asm`, `menu.asm`, `final_text.asm`, `returntobattle_useball.asm` | read | |
| `used_move_text.asm`, `start_battle.asm` | read | |
| display: `check_battle_scene.asm`, `trainer_huds.asm`, `update_battle_huds.asm`, `send_out_popup.asm` | read | E25; party balls, caught and item icons, popup flags (both sides alike) |
| display: `link_record.asm`, `sliding_intro.asm`, `vs_intro.asm`, `thinking_list.asm` | unread (`thinking_list.asm` 42-90 read) | intros and link records: no battle rule |
| `data/moves/*`, `data/items/*`, `data/types/*`, `data/abilities/*` | partly read | moves.asm, move descriptions, crit list, effect priorities, item attributes (held effects) and descriptions: cross-checked. Types: normal vs inverse chart compared (N10). Abilities: all 121 lists well-formed (dw, -1 end, real species, no duplicates). Items with tests now: damage items, type boosts, Quick Claw, Haste Herb, X Accuracy, Grip Claw, Rocky Helmet, Protect Pads, status and confusion berries. King's Rock and Focus Band tested here; Scope Lens and Brightpowder by earlier tests; Berry Juice shares HELD_BERRY with Berry. Out of the battle engine: Catch Charm (catching) |
| `engine/battle/ai/*` | out of scope (AI audit) | |

## Rules

| Rule | Where | Should | Source | State |
|---|---|---|---|---|
| The same hit does the same damage whichever side uses it | `BattleCommand_DamageStats`, `DamageCalc`, `Stab`, `ApplyDamage` | equal | rule 3 | correct: the AI audit's 120 damage cases (types, abilities, items, weather, fixed-damage and conditional moves, burn, screens, stages), both rolls, with and without a crit (`test_damage_is_the_same_for_both_sides`) |
| Critical hit 1.5x; Sniper 2.25x | `.CriticalMultiplier` | 1.5x after the +2, cap 999 | comment | correct (Sniper: `test_damage_abilities`) |
| Life Orb 1.3x | `DamageCalc .life_orb` | 1.3x | description, comment | correct (`test_damage_factors`) |
| Expert Belt 1.2x on super / extremely effective only | `BattleCommand_Stab` Expert Belt block | 1.2x on SE, 1x neutral | description, comment | correct (`test_damage_factors`) |
| Trap count 3-6, Grip Claw 8 | `BattleCommand_TrapTarget` | 2-5 hurting turns; Grip Claw 7 | description, N11 | correct (`test_trap_count_and_grip_claw`) |
| Rocky Helmet hurts contact attackers; Protect Pads block it | `contact_recoil.asm` | no hurt with Pads or a non-contact move | descriptions | correct (`test_rocky_helmet_and_protect_pads`) |
| Type-boost items (18): +parameter% (20) on their type only; Never-Melt Ice also ICE2 | `BattleCommand_DamageCalc` `TypeBoostItems` | 1.2x own type, 1x other | descriptions, comment | correct (`test_type_boost_items`) |
| X Accuracy: +1 accuracy at the end of a turn the holder started, then used up | `HandleStatBoostingHeldItems` | not on the turn it was sent out | descriptions, `SentOutThisTurn` comment | correct (`test_end_of_turn_stat_up_items`) |
| Haste Herb: +1 Speed as soon as the holder is at 1/3 max HP or less (after each move, each end-of-turn HP loss, on entry), then used up | `CheckHasteHerbs`, `UseHeldHasteHerb` | not above 1/3 HP, not at 0 HP, never from the end-of-turn item pass | description, comments | correct (`test_haste_herb_third_hp`, `test_haste_herb_right_after_hit`, `test_haste_herb_after_residual_damage`, `test_haste_herb_on_entry`) |
| Quick Claw: holder first when BattleRandom < 60 (equal priority, before Trick Room) | `DetermineMoveOrder` | | description | correct (`test_quick_claw`) |
| Status berries cure their own status only, then are used up; MiracleBerry all (and confusion) | `UseHeldStatusHealingItem` | | `held_heal_status.asm`, descriptions | correct (`test_status_berries`) |
| Bitter Berry / MiracleBerry cure confusion, then are used up | `UseConfusionHealingItem` | | descriptions | correct (`test_confusion_berries`) |
| King's Rock: flinch when BattleRandom < 30 | `BattleCommand_HeldFlinch` | | description | correct (`test_kings_rock`) |
| Focus Band: 1 HP left from a KO when its roll < 30 | `BattleCommand_ApplyDamage .focus_band` | | description | correct (`test_focus_band`) |
| Stat-change effects (Kinesis, Mud-Slap, AncientPower, Steel Wing, Charm, Aurora Beam, Howl, Bulk Up, Leer, Screech, Metal Sound, Wood Bash): the stages each changes, on whom | effect scripts | | effect names, descriptions | correct (`test_stat_change_effects`) |
| Secondary effects: Confusion, Blizzard, Flare Blitz / Volt Tackle / Wild Charge (and 1/3 recoil), Sacred Fire (and 1/2 drain), the fangs (status and flinch), Photon Blast | effect scripts | | descriptions | correct (`test_secondary_effects`) |
| Perish Song (4 on both), Safeguard (5 turns), Mist, Destiny Bond, Foresight: what each sets, on whom | effect scripts | | descriptions | correct (`test_field_and_substatus_effects`) |
| False Swipe leaves 1 HP and hits Ghosts; Pain Split averages HP; Gust x2 against a mon in the air (Fly) | effect scripts | | descriptions | correct (`test_false_swipe`, `test_pain_split`, `test_gust_doubles_against_a_flying_target`) |
| Always Hit (Swift, Aerial Ace) lands through +6 evasion; Jump Kick hurts the user when it misses, not when it hits | accuracy check, `EFFECT_JUMP_KICK` | | descriptions | correct (`test_always_hit_moves_ignore_evasion`, `test_jump_kick_crash`) |
| Disable: the target's last move, a slot and count; it can't use it. Spite: -5 PP | `disable.asm`, `spite.asm` | fail if the target doesn't know the move | descriptions | fixed E15, E16 |
| King's Shield: Protect, +2 Def and Sp.Def; fails if repeated | `kingsshield.asm` | no boost when it fails | description | correct (`test_kings_shield`) |
| Heal Bell cures the user's whole party, not the foe; Rollout doubles each hit in a row; Sketch copies the foe's last move into its slot, in battle and in the party | `move_effects` | | descriptions | correct (`test_heal_bell_cures_the_whole_party`, `test_rollout_doubles_each_hit`, `test_sketch_copies_the_foes_last_move`) |
| Type Sync (Espeon, Flareon, Jolteon, Porygon-Z, Vaporeon): STAB 2x, not 1.5x | `BattleCommand_Stab` | | list comment | correct (`test_type_sync_stab`) |
| Damage abilities: Analytic 1.3x moving last; Iron Arm / Zen Focus 1.5x Steel / Psychic; Technician 1.5x at power 60 or less; Sand Force 1.3x Rock/Ground/Steel in sand; Rain Surge 1.5x special in rain; Sharpness, Ballistics, Strong Jaw 1.5x on their moves; Huge Power 2x physical; Sniper 2.25x crits; the target's Thick Fat 0.5x Fire/Ice, Multiscale 0.5x at full HP, Pillow Fort 0.75x physical, Chrysalis Hide 0.5x special; none under Neutralizing Gas, the target's not against Mold Breaker. Sand Force, Sharpness, Ballistics, Strong Jaw and Iron Fist skip STAB moves (their code comments) | `boosting_abilities.asm`, `PolarFangorLightBallBoost`, `.CriticalMultiplier` | | list comments | correct (`test_damage_abilities`) |
| Ultimate (Mewtwo): Rest works; no recoil from recoil moves (Struggle's still), no Life Orb cost, its own Orbs don't status it; the AI's sim the same | `effect_commands.asm`, `turn_end_effects.asm`, `MSim_*` | | N16 | correct (`test_ultimate_*`, `test_simulated_ultimate_takes_no_recoil_or_life_orb_cost`, `test_simulated_end_of_turn_matches_the_engine`) |
| Accuracy abilities: True Horn, Astral Aim: their move never misses; Stormbound, True Flame, Frost Lock, Hydro Aim, Stonebound: their type's moves (Electric, Fire, Ice, Water, Rock) never miss; Drowsy Aura: its sleep moves (EFFECT_SLEEP) never miss (not under Neutralizing Gas, not their other moves); Combatant: its punches and kicks (`CombatantMoves`) never miss, popup once per send-out; Keen Eye 1.3x accuracy after the stages, capped at 100% | `_BattleCommand_CheckHit` (`effect_commands_far.asm`) | | | correct (`test_surefire_abilities`, `test_keen_eye`) |
| Crit abilities: Super Luck +1 stage; Slash Crits / Leaf Blade Crits: that move always crits (not into Crit Guard); none under Neutralizing Gas | `_BattleCommand_Critical` | | | correct (`test_super_luck`, `test_always_crit_abilities`) |
| Defensive abilities: Flame Ward / Waterproof / Immunity no damage from their type; Rough Skin 1/8 to a contact attacker; Sturdy survives at full HP; Unshaken no flinch; Sticky Hold keeps its item (Knock Off, Covet, Trick); Serenity no status (moves and added effects); Overcoat no powder moves; none under Neutralizing Gas | the moves' effect commands, `defensive_abilities.asm`, `sticky_hold.asm` | | | correct (`test_type_immunity_abilities`, `test_rough_skin`, `test_sturdy`, `test_unshaken`, `test_sticky_hold`, `test_serenity`, `test_overcoat_stops_powder_moves`) |
| Entry abilities: each of the 20 empty lists does what its description says as its mon comes in, both sides; nothing against a Neutralizing Gas foe; Allure only the opposite gender (not genderless, not Oblivious); Chaotic Boost raises one of its own stats whatever the roll | `SpikesDamage`, `entry_abilities.asm` | | | correct (`test_entry_abilities_do_what_they_say`, `test_allure`, `test_chaotic_boost`) |
| Aftermath 1/4 to the mon that KOs it; Pressure one more PP (not a move on the user); Unaware ignores the other mon's stages both ways; Feral Mind no rampage lock; Kindle / Sure Shock always burn / paralyse with Flamethrower / Thunderbolt only; Harvest regrows a used Berry 50% (always in the sun); none under Neutralizing Gas | `aftermath.asm`, `pressure.asm`, `effect_commands.asm`, `turn_end_abilities.asm` | | | correct (`test_aftermath`, `test_pressure`, `test_unaware`, `test_feral_mind`, `test_sure_status_abilities`, `test_harvest`) |
| Stall Speed 0 (also after a stage change); Snow Cloak +1 evasion once in snow; Overcoat no sandstorm damage (snow hurts no one); none under Neutralizing Gas | `ApplyStallEffectOnSpeed`, `SnowCloakCheck`, `HandleWeather` | | | correct (`test_stall`, `test_snow_cloak`, `test_overcoat_takes_no_weather_damage`) |
| Mold Breaker ignores Flame Ward, Waterproof, Immunity, Pillow Fort, Chrysalis Hide, Sturdy, Unaware and Leaf Guard (its hit is the same with and without them; they still work on others) | `mold_breaker.asm` | | | correct (`test_mold_breaker_ignores_the_empty_list_abilities`, `test_mold_breaker_ignores_sturdy`, `test_mold_breaker_ignores_unaware`, `test_mold_breaker_ignores_leaf_guard`) |
| Pairs: Transform takes the target's ability (it reads the copied species); Baton Pass passes the stages, then the recipient's entry ability adds its own | `transform.asm`, `BattleCommand_BatonPass` | | | correct (`test_transform_takes_the_targets_stat_ability`, `test_baton_pass_into_an_entry_stat_ability_stacks`) |
| Rivalry: 1.25x on the same gender, 0.75x on the opposite, neither against a genderless mon or under Neutralizing Gas | `HandleRivalry`, `CheckOppositeGender` | | list comment | fixed E27 (`test_rivalry`) |
| Iron Fist (Metagross): +20% on `PunchingMoves` only | `HandleIronFist` | | list comment | correct (`test_iron_fist`); DynamicPunch: N12 |
| Rock Head (Aerodactyl): no recoil | `effect_commands.asm` `RockHeadPokemon` | | list comment | correct (`test_rock_head_takes_no_recoil`) |
| Stonebound / Stonefall (Aerodactyl): Stone Edge / Rock Slide never miss | `surefire_ability` | | list comments | correct (`test_stonebound_and_stonefall_never_miss`) |
| Crit Guard (Omastar): no crits against it | `_BattleCommand_Critical .CritGuard` | | list comment | correct (`test_crit_guard`) |
| Hazard Guard (Aggron), Heavy Boots: no entry hazard damage | `SpikesDamage .Hazards` | | list comment, description | correct (`test_hazard_guard_and_heavy_boots`) |
| Bloodlust (Salamence): +1 Attack and Sp.Atk after a KO | `KOBoost .bloodlust` | | list comment | correct (`test_bloodlust`) |
| Preempt Iron Head (Blastoise), Preempt Zen Headbutt (Drowzee, Hypno): priority 2 for that move | `GetMovePriority` | | list comments | correct (`test_preempt_moves_go_first`) |
| Safeguard, Mist, Light Screen, Reflect: count down at the end of the turn, end at 0, per side | `turn_end_effects.asm` `TickSideTimer`, `HandleScreens` | | descriptions | correct (`test_side_timers_count_down`) |
| Perish Song: count down each turn, faint at 0 (battle and party), per side | `core3.asm` `HandlePerishSong` | | description | correct (`test_perish_song_counts_down_and_faints`) |
| Solar Power: in sun special moves x1.5 (not physical, not other weather), 1/8 max HP lost at the end of a sunny turn; neither under Neutralizing Gas | `HandleSolarPowerBoost`, `HandleSolarPowerHPLoss` | | list comment | correct (`test_solar_power_boost`, `test_solar_power_hp_loss`) |
| Avalanche: x2 when hit first this turn | `avalanche.asm`, `BattleTurn` | | description | fixed E18 (`test_avalanche_*`) |
| Switch-in resets substatus, Disable, Protect, Minimize, Taunt, turns taken, Wrap, last moves; frees the foe from Mean Look; leaves the other side's alone | `NewBattleMonStatus`, `NewEnemyMonStatus` | | | correct (`test_switch_in_resets_the_same_for_both_sides`) |
| Substitute blocks Toxic, Thunder Wave, Growl, Leech Seed and added effects; the decoy takes the hit | `CheckSubstituteOpp` callers | | description | correct (`test_substitute_blocks_status_drops_and_added_effects`) |
| Protect blocks attacks, status and drops aimed at it (Swift too); the user's own boosts still work | `core2.asm` `ProtectMiss` | | description | correct (`test_protect_blocks_moves_aimed_at_it`) |
| Transform copies species, moves, types, stats but HP, stages, DVs; keeps its nature and HP | `transform.asm` | | description, code comment | fixed E22 |
| Mold Breaker (Haxorus) ignores Levitate (Mew) and Grounded (Jolteon) | `mold_breaker.asm` | | list comment | correct (`test_mold_breaker_ignores_immunity_abilities`); the other abilities it ignores have no mons |
| Neutralizing Gas: the other mon's ability off while the gas mon stands (two cancel, Ultimate beats it); a popup-less one (Swift Swim) simply off, Intimidate doesn't go off on entry; when it leaves, the freed side's entry abilities go off (Intimidate then) | `neutralizing_gas.asm`, `NeutralizingGasBits`, `IsSideSuppressed` | | file comment | correct (`test_neutralizing_gas_*`, `test_intimidate_goes_off_when_the_gas_leaves`) |
| Turn order: faster first; Trick Room reverses it; Quick Claw puts its holder first either way | `move_order.asm` | | Trick Room, Quick Claw descriptions | correct (`test_turn_order`) |
| Quick Draw: first when BattleRandom < 85 (1/3), equal priority; not when paralysed, the foe at +2 Speed or more, its own at -2 or less, or suppressed | `DetermineMoveOrder .speed_check` | | list comment, code comments | correct (`test_quick_draw`); in Trick Room too, as Quick Claw (N15, `test_quick_draw_in_trick_room`) |
| Entry hazards: Spikes 1/8 (not Flying/Levitate); Stealth Rock 1/16-1/4 by type; Toxic Spikes poison (not Flying/Steel, a grounded Poison type absorbs them); Sticky Web -1 Speed (not Flying/Levitate) | `core.asm` `SpikesDamage .Hazards` | | descriptions | correct (`test_entry_hazards`) |
| Send-out order mid-battle: entry ability, then hazards, then entry item (Tyranitar: sandstorm, Stealth Rock, then a Rain Shard's rain stays) | `SpikesDamage` | | code comments | correct (`test_send_out_order_ability_hazard_item`) |
| Intimidate (Salamence) -1 foe's Attack; Menace (Fearow) -1 foe's Attack and Speed (Scrappy / Oblivious keep the Attack); Download (Porygons) +1 Attack or Sp.Atk against the weaker defense; Seedfall (Cradily) seeds a non-Grass foe | `entry_abilities.asm` | | list comments | correct (`test_entry_abilities`) |
| Swift Swim (Omastar) x2 Speed in rain; Hydration (Vaporeon) cures status at the end of a rainy turn | `move_order.asm`, `TurnEndAbilities` | | list comments | correct (`test_swift_swim_and_hydration`) |
| Metronome: a random move (not its exclusions or the user's own), which runs; Metronome's PP down 1 | `metronome.asm` | | description, list comment | correct (`test_metronome_uses_the_random_move`); King's Shield: N13 |
| Berry 10 HP, Berry Juice 20, Gold Berry 1/3, Silver Berry 1/4 at half HP or less, used up | `HandleHealingItems` | | descriptions | correct (`test_healing_berries`) |
| Attract | `attract.asm` | opposite genders only (from DVs), not Oblivious, not twice | description | correct (`test_attract`) |
| Choice Band / Specs 1.5x, physical / special only | `DamageCalc` | as said | comment (`core2.asm:861`) | correct (`test_damage_factors`) |
| Muscle Band / Wise Glasses 1.1x, physical / special only | `DamageCalc` | as said | comment | correct (`test_damage_factors`) |
| Reflect / Light Screen double the defense, by category; not on a crit; not the user's own | `PlayerAttackDamage`, `EnemyAttackDamage` | halve the hit | Gen 2 rule, code | correct (`test_damage_factors`) |
| Sun: Fire 1.5x, Water 0.5x; rain the reverse; sand and snow: neither | `DoWeatherModifiers`, `data/battle/weather_modifiers.asm` | as the table | data | correct (`test_weather_damage_factors`) |
| Solar Beam halved in rain, snow and sandstorm | `WeatherMoveModifiers` | halved | N2 | correct (`test_weather_damage_factors`) |
| Morning Sun / Moonlight / Synthesis heal | `BattleCommand_WeatherBasedHeal` | 1/2; 2/3 in sun; 1/3 in other weather | code | correct (Healing Light is the one such move: `test_weather_based_heals`; N1) |
| Choice lock: Encore's bit with count 255, no countdown, ends when the move has no PP, when the item goes (Knock Off, Thief, Trick) or on a switch | `DoTurn_PayForMove`, `HandleEncore`, `knock_off.asm`, `thief.asm`, `trick.asm` | locked to the first move | code | fixed E37 (`test_losing_the_choice_item_ends_the_lock`; the lock, its switch and PP ends: `test_battle.py` `test_choice_item_locks_user_to_move_used`, `test_switching_clears_choice_item_move_lock`, `test_choice_lock_neither_counts_down_nor_says_encore_ended`; Trick: `test_trick_only_ends_choice_locks`) |
| Encore lasts 3-6 turns | `encore.asm` | | code | correct (a count of 3-6; 'repeat 2-6 times': `test_encore_count`) |
| Struggle when no move can be picked: no PP, Disabled, or a status move while Taunted | `PlayerHasPickableMove` (`core.asm`), used by `CheckPlayerHasUsableMoves` and `PrepareThinkingMoveList` | Struggle | the menu's own blocks, main games | correct (`test_struggle_when_no_move_can_be_picked`) |
| Taunt blocks power-0 moves (variable-power moves have power 1), counts down only when the mon moves | `MoveSelectionScreen`, `CheckPlayerTurn`/`CheckEnemyTurn` | | code | correct (`test_taunt`: counts down before the move; Swords Dance blocked, Tackle and Seismic Toss go; its last turn ends it first. The check reads the move struct before DoTurn's UpdateMoveData, as loaded when the move was chosen; the AI's thinking in between saves and restores both structs (MSim_EndRest): not tested end to end; E6) |
| HP fractions: at least 1; 1/3 needs max HP < 768 | `GetSixteenthMaxHP` ... `GetThirdMaxHP` | | code | correct by reading (max HP 714 at most) |

## Findings

| ID | Where | Case | Happens | Should | Sev | Status |
|---|---|---|---|---|---|---|
| E1 | `core2.asm` `BattleInfoEffectColumn` | A Choice-locked mon (count 255) on Battle Info's status page | "Encor 5": a turn count that isn't there | no count (as permanent weather and Trick Room) | L | fixed (`test_battle_info_encore_turns`) |
| E3 | `core.asm` `ForceEnemySwitch` / `LoadEnemyMonToSwitchTo` | The trainer's Ditto Transforms, then the player's Roar (or the Ditto's U-turn or Baton Pass) brings in Snorlax | Snorlax gets the Ditto's DVs, nature and Hidden Power type: `LoadEnemyMon` restores the transformed backup because `SUBSTATUS_TRANSFORMED` is only cleared after the load | the new mon's own | M | fixed (`test_roar_on_a_transformed_foe_brings_in_its_own_dvs`) |
| E5 | `core.asm` `TryPlayerSwitch` | The player's bound (or Mean Looked) mon tries to switch from the menu | Run Away was read from `GetOpposingMon`, so with `hBattleTurn` 0 (the player moved last) the foe's Run Away freed it and its own didn't | its own Run Away frees it, whoever moved last (`TeleportUserTrapped`'s rule) | M | fixed (`test_run_away_frees_a_bound_mon_in_the_switch_menu`) |
| E6 | `core.asm` `CheckPlayerHasUsableMoves` | The player's last mon, Taunted, has PP only in status moves (Chansey: Toxic, Protect, Softboiled) | the menu refuses each move and Struggle is never forced; Taunt only counts down when the mon moves, so in a trainer battle it can never act again (softlock) | Struggle (the enemy, in the same spot, picks a status move, fails and counts Taunt down) | H | fixed (`test_struggle_when_no_move_can_be_picked`) |
| E7 | `engine/pokemon/mon_menu.asm` `MoveScreenLoop.place_move` | In battle, PKMN > (the mon that's out) > Moves: swap Toxic and Tackle | only the party copy changes (`ld a, [wBattleMode]` sets no flags and `AddNTimes` leaves Z, so the battle copy is always skipped; it would also have indexed the battle struct by party slot). The move menu keeps the old order and PP is paid by slot from the party's other move; Disable and an Encore's slot stay put | the mon out swaps too, with its PP, Disable slot and `wCurMoveNum` (not when Transformed) | M | fixed (`test_party_move_screen_swap_follows_into_battle`) |
| E9 | `read_trainer_party.asm` `ReadPlayerPartyAsTrainerPartyPieces .recalc` | Cal (the Copy Trainer) copies the player's Adamant Machamp | its DVs, EVs, moves, PP and item are the player's, but its nature is a random roll, and its stats are computed with that nature (so not the player's mon's stats) | the player's nature, before the stats are computed | M | fixed (`test_copy_trainer_mirrors_the_players_nature`) |
| E10 | `read_trainer_party.asm` `ReadCopyOfTrainerParty` | A borrowed team (the trainer's party copied to the player) | the stats are the trainer's, but each mon keeps the nature TryAddMonToParty rolled: the stats screen shows the wrong one, and a stat recalculation (level up) would use it | the trainer's nature (`CopyPartyUnownForms` now copies `MON_AWAY` too) | L | fixed (`test_borrowed_party_keeps_the_trainers_nature`) |
| E12 | `data/moves/descriptions.asm` `MoveDescriptions` | Look at Toxic in the move menu, the party screen or the move tutor | 8 pairs of pointers are out of the move-ID order (Snore/Snow, Spike Cannon/Spikes, Superpower/Supersonic, Thunderpunch/Thundershock, Tickle/Toxic, Volt Tackle/Water Gun, Water Pulse/Waterfall, Work Up/Wrap), so 14 moves show their neighbour's text: Toxic reads "Lowers the foe's Attack & Defense.", Wrap reads "Raises Attack and Special Attack." | each move's own text | M | fixed (`test_every_move_shows_its_own_description`) |
| E13 | `data/moves/descriptions.asm` `SpikesDescription` | Spikes' description | "Hurts foes when they switch out."; it hurts them as they come in (`SpikesDamage` on entry), like the other three hazards' texts say | "switch in." (also fixed the "thay" typo in the accuracy-down text) | L | fixed (`test_entry_hazard_descriptions_say_switch_in`) |
| E14 | `data/items/descriptions.asm` shard texts, `turn_end_effects.asm:249` | Rain/Sun/Sand/Frost Shard descriptions | "EOT: Sets 8 turn Rain."; since d0ba22aac5 (Set "Shards" to last 4 turns) `StartWeatherItem` sets 4 | "Sets 4 turn" (comment too) | L | fixed (`test_shard_descriptions_give_the_shards_weather_turns`) |
| E15 | `move_effects/disable.asm` `BattleCommand_Disable` | The player Disables the enemy's Thunderpunch | the disable count is set, but the move is written to `wDisabledMove + 1` (`wEnemyDisabledMove` until b0573c1ff7 moved it after `wEnemySubStatus5`; now `wWhichMonFaintedFirst`): `wEnemyDisabledMove` stays 0, so the enemy can go on using Thunderpunch, Battle Info shows nothing, and the faint-order byte is overwritten | the enemy's move in `wEnemyDisabledMove`; it can't use it | H | fixed (`test_disable_stops_the_targets_move`) |
| E16 | `move_effects/disable.asm`, `spite.asm` | Disable or Spite on a transformed Ditto (its last move is Transform, which its copied moves don't have) | the search for the move runs past the 4 slots and acts on whatever byte matches: the player's Disable set a count for "slot 15" | it fails | M | fixed (`test_disable_and_spite_fail_when_the_last_move_is_not_known`) |
| E17 | `move_effects/sketch.asm` `.find_sketch` | Sketch's search for itself in the user's moves has no end | | | L | rejected: Sketch only runs from the moveset (Metronome excludes it; Sleep Talk picks the user's own moves) |
| E18 | `core.asm` `BattleTurn`; `move_effects/avalanche.asm` | Player's Machamp is Tackled on turn 1; on turn 2 the foe goes first with Growl, then Machamp uses Avalanche | 70 damage: doubled, as `wPlayerDamageTaken` still holds turn 1's hit (it was only cleared on a switch-in or faint) | 35: 'Damage doubles if user is hit first.' (this turn) | M | fixed: both words cleared at the start of each turn (`test_avalanche_needs_a_hit_this_turn`) |
| E19 | `move_effects/baton_pass.asm` `.Enemy` | Foe's Pikachu Minimizes and later Baton Passes to Hitmontop | Hitmontop's Fake Out fails (turns taken still counted), it takes double from moves that punish Minimize, its Protect count carries over | the same as the player's recipient (`PassedBattleMonStatus` clears them) | M | fixed: cleared on the enemy's Baton Pass (`test_baton_pass_recipient_starts_fresh`) |
| E20 | `move_effects/transform.asm` (`ld bc, 8` stat levels) | The foe Transforms | 8 bytes copied for 7 stat levels: the player's padding byte lands on `wTeamMaxLevel` | 7 | L | rejected: harmless, `SetTeamMaxLevel` sets it again before every trainer party is read (Tower and link don't read one) |
| E21 | `core.asm` `HandleEnemyMonFaint` | Both mons faint from one move, the enemy's checked first: `UpdateFaintedPlayerMon` isn't called there | suspected: the player's mon keeps its status and happiness | as when the player's is checked first | M | rejected: the same status and happiness either way (`test_a_double_faint_handles_the_players_mon_the_same_either_way`) |
| E22 | `move_effects/transform.asm` (since e4b8454732 added `Away` after the moves, 2026-12-18) | Ditto (166 HP) Transforms into Gyarados | it copies from `Away`, one byte early: max HP becomes 10 (Gyarados' low byte), it stays Water/Normal, its Sp. DV isn't copied, it takes the target's nature; the foe's backup (`wEnemyBackup*`) is one byte off, so catching a transformed foe or Attract's gender check reads the wrong DVs | max HP stays its own, both types, Hidden Power type, form and DVs copied; the foe's own 5 bytes saved in `wEnemyBackupAway` | H | fixed (`test_transform_copies_the_target`); the AI's Imposter sim (`entry_sim.asm`) was right; it gives 5 PP where Transform gives full PP: not changed |
| E23 | `core.asm` `DoBattle` `.not_linked_2` | Link battle, the external-clock game: the foe's first mon doesn't go through `SpikesDamage` | suspected: its entry abilities and items not queued | as on the other game | L | rejected: `StartBattleEntryAbilities` queues both sides' abilities and items itself; no hazards at the start (base code) |
| E24 | `start_battle.asm` `PlayBattleMusic` `.trainermusic` | The rival at Indigo Plateau who took Cyndaquil or Totodile (`RIVAL2_2_CYNDAQUIL`, `_TOTODILE`) | the rival theme (`jr z` after `cp RIVAL2_2_CHIKORITA`: only Chikorita's) | the Champion theme, as the comment says for the rival in Indigo Plateau | L | fixed (`test_rival_at_indigo_plateau_gets_the_champion_theme`); note: the hex comments in music_constants.asm and trainer_constants.asm are stale |
| E25 | `trainer_huds.asm` `DrawEnemyHUDBorder` | A foe sent out holding a weather shard (Rain Shard) | its HUD shows the held-item icon until the shard is used | no icon, as `PrintPlayerHUD` does for the player's (`ENTRY_ITEM_ENEMY_F`) | L | fixed (`test_hud_hides_a_weather_shard_about_to_be_used`) |
| E26 | `core.asm` `PrintPlayerHUD`, `DrawEnemyHUD` | Ditto Transforms into a Levitate mon (or a Levitate mon into another) | the float icon follows the original species, though the engine reads abilities from the copied one (Ground moves miss the transformed Ditto, no icon) | the icon from `wBattleMonSpecies` / `wEnemyMonSpecies` | L | fixed (`test_hud_float_icon_follows_transform`) |
| E27 | `boosting_abilities.asm` `HandleRivalry` | A Rivalry mon hits a foe of its own gender | no boost: `CheckOppositeGender` sets carry for the same gender (and for a genderless mon), and `ret c` left before the 1.25x (which also skipped the Neutralizing Gas check) | 1.25x ('attacks do 1.25x on same gender targets') | L (no mon has it) | fixed: `CheckOppositeGender` also returns z for the same gender, nz for a genderless mon (`test_rivalry`; the AI's damage reads the same code) |
| E28 | `effect_commands.asm` `CheckMist` (entry drops) | Intimidate, Menace, Stifling Aura, Infernal Howl or Sticky Web against a side with Mist, after a move that isn't a stat-lowering one | the drop lands: `CheckMist` reads the user's (stale) move effect. Fixed: `EntryStatDown` runs the drop with a stat-down move effect, then puts the real one back; the AI's sim checks Mist too (D12) | fixed (`test_mist_stops_intimidate`, `test_mist_stops_sticky_web`, `test_simulated_mist_stops_entry_drops`) |
| E29 | `core.asm` `SpikesDamage.ToxicSpikes` | A grounded Steel / Poison mon (Steel first) comes in on Toxic Spikes | they stay down: the Steel check came first. Per D7 a Poison type absorbs them whatever its other type; the AI's sim already did (`MSim_PlayerHazards`; its candidates aren't poisoned either way) | fixed (`test_steel_poison_absorbs_toxic_spikes`) |
| E30 | `rapid_spin.asm` `BattleCommand_ClearHazards` | Rapid Spin with hazards on the foe's side | they were cleared too. Per D6 only the user's side; the AI's `AI_HazardRemoval` now only spares the player's hazards for Defog | fixed (`test_rapid_spin_clears_only_the_users_side`, `test_rapid_spin_says_when_hazards_go`, `test_hazard_removal_spins_even_with_the_players_hazards_up`) |
| E31 | `transform.asm` `BattleCommand_Transform` | Transform into a mon behind a Substitute | it worked. Per D11 it fails (`CheckSubstituteOpp`: Infiltrator gets past it, as for the other Substitute rules). The AI already dismissed it there (`SubstituteImmuneEffects`, also with Infiltrator: cautious) | fixed (`test_transform_fails_against_a_substitute`; the AI: `test_ai_makes_the_clearly_right_choice`) |
| E32 | `unburden.asm` `CheckUnburdenSide` | An Unburden mon loses its item | +1 Speed. Per D9 +2 (doubled, as Agility); the AI's copies too (`MSim_LostItem`, `MSim_EntryShard`, the Disarm drop in `MSim_PlayerEntryAbilities`, `MSim_PlayerShard`) | fixed (`test_unburden_doubles_speed`, `test_simulated_unburden_after_a_shard_matches_the_engine`; `MSim_LostItem` (a Berry or Focus Sash used up in the 1-on-1) untested) |
| E33 | `wild_flee.asm` `TryWildFleeBattle` | Running from a wild mon with Swift Swim in the rain (or another weather speed ability) | the plain Speed stat was compared. Per D10 the Speeds the turn order uses (`GetBattleSpeeds`: stages, paralysis, weather speed abilities); the lead's plain Speed when no mon is out (after a faint) stays. The AI doesn't model running | fixed (`test_fleeing_uses_the_battle_speeds`) |
| E34 | `core.asm` `FaintEnemyPokemon` / `FaintYourPokemon` (KOBoost) | A foe fainting on its own turn (poison, recoil, Spikes...) in front of a Moxie / Flash Step / Ignis / Life Drain / Renewal mon | nothing: KOBoost ran as hBattleTurn's side, the fainted mon. Their lists say 'when knocks out or a foe faints in front of it': now run as the survivor's side. The AI predicts only its own KOs: unchanged | fixed (`test_ko_stat_boosts`, `test_life_drain_and_renewal_on_a_ko`) |
| E35 | `entry_sim.asm` `.imposter` (the AI's copy of the entry abilities) | An Imposter candidate the AI might send in against the player's Substitute | the AI counted it as a copy of the player's mon; the engine's Imposter is Transform, which fails against a Substitute (D11) unless the user has Infiltrator: now the same | fixed (`test_simulated_imposter_and_allure_match_the_engine`; benchmark the same: worst 91.7, average 40.1) |
| E36 | `entry_sim.asm` `.imposter` | An Imposter candidate the AI might send in against a player's mon that has Transformed or is in Fly / Dig | the AI counted it as a copy; the engine's Imposter is Transform, which fails against those (`BattleCommand_Transform`, `CheckHiddenOpponent`): now the same | fixed (`test_simulated_imposter_fails_as_transform_does`; benchmark the same) |
| E37 | `move_effects/knock_off.asm`, `thief.asm` | Trick hands a Choice item to a mon under a real Encore (Trick keeps it), then the foe's Knock Off or Covet / Peck / Bug Bite takes the item | the real Encore ended too: they cleared the Encore bit for any Choice item. Now, as Trick, only the Choice lock (count $ff) ends | fixed (`test_losing_the_choice_item_ends_the_lock`) |
| E4 | `effect_commands.asm` `BattleCommand_TrapTarget` | Wrap sets a count of 3-6; the description says "2-5 turns" | `HandleWrap` hurts while the count goes down and frees on the last: 2-5 hurting turns (Grip Claw: 6, freed on the 7th) | | L | rejected: matches the description |
| E8 | `core.asm` `CleanUpBattleRAM` | Battle end clears `wPlayerSubStatus1` up to, not including, `wEnemyTauntCount` | both Taunt counts outlive the battle | | L | rejected: `ClearBattleRAM` clears all of `wBattle` before the next one |
| E11 | `read_trainer_party.asm` `SetDynamicLevel` | A relative level below `PARTY_LV` (negative offset) with a low-level team | wraps and is capped at 100 | | L | rejected: no party uses a negative offset |
| E2 | `knock_off.asm`, `thief.asm` | Knock Off or Thief takes a Choice item from a mon under a real Encore | the Encore ends too (Trick keeps it) | | L | rejected: a Choice holder's next move turns any Encore into the item's lock (count 255), and Encore fails on a locked mon, so the two never stand together |

## Needs decision

None open.

Decided 2026-12-25 (the user's answers), all done:

- N1: weather heal stays 1/3 in rain, sandstorm and snow; the comment now says so (95243183aa).
- N2: Solar Beam is halved in a sandstorm too (5171997868; the AI's damage reads the same table).
- N3: items Knock Off, Thief and Trick move from or to the player's mons come back after the battle (233ac36042):
  `RecordPlayerItemLent` (thief.asm) keeps each slot's first item in `wPartyItemsBefore` (WRAMX bank 2), `ReturnLentItems`
  (core2.asm, from `ExitBattle`) puts it back. Used-up items stay used; what the player's Thief takes from a wild mon is kept.
  A trainer battle (not linked) lends every slot at the start (`InitLentItems`, start_battle.asm): all held items come
  back after it, used-up ones too.
- N4: the dead heal checks in `WinTrainerBattle` are gone (0f380e4762).
- N5: a bind counts down behind a Substitute, without damage (e138db1eea).
- N6/N7: the move menu blocks status moves with an Assault Vest as with Taunt, each with its own message; with none left,
  Struggle (7726b3d993).
- N8: the Champion theme for every Indigo Plateau rival (E24, 6cbc5cc064) stays.
- N9: trainers' automatic EVs go by each mon's own level (6fb3d1e515; every party in the data has one level, so no trainer changes today).
- N10: the inverse chart is exactly the normal one flipped (369ad122b8, `test_inverse_chart_is_the_normal_one_flipped`).
- N11: Grip Claw's traps hurt for 7 turns (count 8), as its description says; the AI's copy too (49345b7c24).
- N12: Iron Fist boosts DynamicPunch (db9a7c8142).
- N13: Metronome can't call King's Shield (43511ef390).
- Run Away (the user's note): it frees a bound or Mean Looked mon when fleeing (both sides) and in the AI's switch checks
  (`IsEnemyTrapped`, the sim's player-switch check) (63d6ca928e). The Run Away list is empty today.
- N16 (decided 2026-12-26): Ultimate (Mewtwo) can Rest, takes no recoil from recoil moves and no Life Orb cost, and its own Toxic / Flame Orb doesn't status it (`BattleCommand_Recoil`, `BattleCommand_CheckFaint`, `HandleFlameOrb`, `HandleToxicOrb`). Struggle's recoil still hurts it, as with Magic Guard (N14; not said: kept). The AI's copy too: the sim (`MSim_*LifeOrb`, `MSim_MoveRecoil`, `MSim_TurnEndOrbs`) and its recoil penalty (`AI_Smart_RecoilHit`); PlainFight hands Life Orb and Orbs to the sim already (`.Special`: `wMSimFlags7`), and the hits memo keys on both battle mons. The two Ultimate comments now agree. Rocky Helmet, Jump Kick's crash and its own Outrage confusion still hurt it (not part of the decision).
- N15 (decided 2026-12-26): Quick Draw works in Trick Room, as Quick Claw: `DetermineMoveOrder` checks it before Trick Room (`.quick_draw_check`). The AI doesn't count on it (a 1/3 roll, like Quick Claw outside the luck replays), so no AI copy changed.
- N14 (decided: block recoil moves, keep Struggle's): Magic Guard now stops the recoil of recoil moves (Double-Edge, Sky Attack,
  Flare Blitz...; `BattleCommand_Recoil`), not Struggle's. The AI's copy too: the sim (`MSim_EnemyMoveRecoil`,
  `MSim_PlayerMoveRecoil`) and its recoil penalty (`AI_Smart_RecoilHit`). Tests: `test_magic_guard_against_hit_side_damage`.

## Skipped combinations

- Damage factors: one attacker per category against Snorlax, the highest roll; Sniper, type-boosting items and the
  abilities' own factors not yet compared with their descriptions (only side symmetry).
