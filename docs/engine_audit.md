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

## Next

Last full suite: 3404 passed (2026-12-25, after E18, E19, E22).

1. Move effects with no test yet: Attract (read, no finding; genders come from DVs).
2. Pairs done for the abilities mons have (Substitute, Protect, Transform, Mold Breaker, Trick Room with Quick Claw). Send-out order done for a switch (`SpikesDamage`); a replacement after a faint and Baton Pass call the same routine. Entry abilities with mons done. Held items: every one in a battle has a test now (Amulet Coin is prize money, out of scope). `data/types`: read (the build asserts no duplicate matchup; inverse chart: N10). Battle Info's effect lists (`core2.asm` `FieldInfoEffects`, `StatusInfoEffects`, `OtherInfoEffects`): read, the same for both sides; Disable now reads the right byte (E15); "Trapped" reads the trapper's `CANT_RUN` as the escape checks do (Mean Look sets it on its user). Next: the HUD and HP bar files and `send_out_popup.asm`. Switching, Baton Pass and double faints done. End of turn done: timers, Perish Song (Leftovers, weather, Wrap, orbs and Trick Room had tests already). (Skipped: the 50 empty ability lists, no mon has them.)
3. Rules table: fill in from the move effects, abilities and items; write the table-driven tests.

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
| display: `check_battle_scene.asm`, `link_record.asm`, `sliding_intro.asm`, `trainer_huds.asm`, `update_battle_huds.asm`, `vs_intro.asm`, `thinking_list.asm` | unread (`thinking_list.asm` 42-90 read) | |
| `data/moves/*`, `data/items/*`, `data/types/*`, `data/abilities/*` | partly read | moves.asm, move descriptions, crit list, effect priorities, item attributes (held effects) and descriptions: cross-checked. Types: normal vs inverse chart compared (N10). Abilities: all 121 lists well-formed (dw, -1 end, real species, no duplicates). Items with tests now: damage items, type boosts, Quick Claw, Haste Herb, X Accuracy, Grip Claw, Rocky Helmet, Protect Pads, status and confusion berries. King's Rock and Focus Band tested here; Scope Lens and Brightpowder by earlier tests; Berry Juice shares HELD_BERRY with Berry. Out of the battle engine: Amulet Coin (prize money), Catch Charm (catching) |
| `engine/battle/ai/*` | out of scope (AI audit) | |

## Rules

| Rule | Where | Should | Source | State |
|---|---|---|---|---|
| The same hit does the same damage whichever side uses it | `BattleCommand_DamageStats`, `DamageCalc`, `Stab`, `ApplyDamage` | equal | rule 3 | correct: the AI audit's 120 damage cases (types, abilities, items, weather, fixed-damage and conditional moves, burn, screens, stages), both rolls, with and without a crit (`test_damage_is_the_same_for_both_sides`) |
| Critical hit 1.5x; Sniper 2.25x | `.CriticalMultiplier` | 1.5x after the +2, cap 999 | comment | correct for 1.5x; Sniper untested |
| Life Orb 1.3x | `DamageCalc .life_orb` | 1.3x | description, comment | correct |
| Expert Belt 1.2x on super / extremely effective only | `BattleCommand_Stab` Expert Belt block | 1.2x on SE, 1x neutral | description, comment | correct (`test_damage_factors`) |
| Trap count 3-6, Grip Claw 7 | `BattleCommand_TrapTarget` | 2-5 hurting turns; Grip Claw: see N11 | description | correct (`test_trap_count_and_grip_claw`) |
| Rocky Helmet hurts contact attackers; Protect Pads block it | `contact_recoil.asm` | no hurt with Pads or a non-contact move | descriptions | correct (`test_rocky_helmet_and_protect_pads`) |
| Type-boost items (18): +parameter% (20) on their type only; Never-Melt Ice also ICE2 | `BattleCommand_DamageCalc` `TypeBoostItems` | 1.2x own type, 1x other | descriptions, comment | correct (`test_type_boost_items`) |
| Haste Herb / X Accuracy: +1 Speed / accuracy at the end of a turn the holder started, then used up | `HandleStatBoostingHeldItems` | not on the turn it was sent out | descriptions, `SentOutThisTurn` comment | correct (`test_end_of_turn_stat_up_items`) |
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
| Iron Fist (Metagross): +20% on `PunchingMoves` only | `HandleIronFist` | | list comment | correct (`test_iron_fist`); DynamicPunch: N12 |
| Rock Head (Aerodactyl): no recoil | `effect_commands.asm` `RockHeadPokemon` | | list comment | correct (`test_rock_head_takes_no_recoil`) |
| Stonebound / Stonefall (Aerodactyl): Stone Edge / Rock Slide never miss | `surefire_ability` | | list comments | correct (`test_stonebound_and_stonefall_never_miss`) |
| Crit Guard (Omastar): no crits against it | `_BattleCommand_Critical .CritGuard` | | list comment | correct (`test_crit_guard`) |
| Hazard Guard (Aggron), Heavy Boots: no entry hazard damage | `SpikesDamage .Hazards` | | list comment, description | correct (`test_hazard_guard_and_heavy_boots`) |
| Bloodlust (Salamence): +1 Attack and Sp.Atk after a KO | `KOBoost .bloodlust` | | list comment | correct (`test_bloodlust`) |
| Preempt Iron Head (Blastoise), Preempt Zen Headbutt (Drowzee, Hypno): priority 2 for that move | `GetMovePriority` | | list comments | correct (`test_preempt_moves_go_first`) |
| Safeguard, Mist, Light Screen, Reflect: count down at the end of the turn, end at 0, per side | `turn_end_effects.asm` `TickSideTimer`, `HandleScreens` | | descriptions | correct (`test_side_timers_count_down`) |
| Perish Song: count down each turn, faint at 0 (battle and party), per side | `core3.asm` `HandlePerishSong` | | description | correct (`test_perish_song_counts_down_and_faints`) |
| Solar Power HP loss | `turn_end_abilities.asm` | | list comment | untested: no mon has it |
| Avalanche: x2 when hit first this turn | `avalanche.asm`, `BattleTurn` | | description | fixed E18 (`test_avalanche_*`) |
| Switch-in resets substatus, Disable, Protect, Minimize, Taunt, turns taken, Wrap, last moves; frees the foe from Mean Look; leaves the other side's alone | `NewBattleMonStatus`, `NewEnemyMonStatus` | | | correct (`test_switch_in_resets_the_same_for_both_sides`) |
| Substitute blocks Toxic, Thunder Wave, Growl, Leech Seed and added effects; the decoy takes the hit | `CheckSubstituteOpp` callers | | description | correct (`test_substitute_blocks_status_drops_and_added_effects`) |
| Protect blocks attacks, status and drops aimed at it (Swift too); the user's own boosts still work | `core2.asm` `ProtectMiss` | | description | correct (`test_protect_blocks_moves_aimed_at_it`) |
| Transform copies species, moves, types, stats but HP, stages, DVs; keeps its nature and HP | `transform.asm` | | description, code comment | fixed E22 |
| Mold Breaker (Haxorus) ignores Levitate (Mew) and Grounded (Jolteon) | `mold_breaker.asm` | | list comment | correct (`test_mold_breaker_ignores_immunity_abilities`); the other abilities it ignores have no mons |
| Neutralizing Gas | `neutralizing_gas.asm` | | list comment | untested: no mon has it |
| Turn order: faster first; Trick Room reverses it; Quick Claw puts its holder first either way | `move_order.asm` | | Trick Room, Quick Claw descriptions | correct (`test_turn_order`); Quick Draw untested: no mon has it |
| Entry hazards: Spikes 1/8 (not Flying/Levitate); Stealth Rock 1/16-1/4 by type; Toxic Spikes poison (not Flying/Steel, a grounded Poison type absorbs them); Sticky Web -1 Speed (not Flying/Levitate) | `core.asm` `SpikesDamage .Hazards` | | descriptions | correct (`test_entry_hazards`) |
| Send-out order mid-battle: entry ability, then hazards, then entry item (Tyranitar: sandstorm, Stealth Rock, then a Rain Shard's rain stays) | `SpikesDamage` | | code comments | correct (`test_send_out_order_ability_hazard_item`) |
| Intimidate (Salamence) -1 foe's Attack; Download (Porygons) +1 Attack or Sp.Atk against the weaker defense; Seedfall (Cradily) seeds a non-Grass foe | `entry_abilities.asm` | | list comments | correct (`test_entry_abilities`) |
| Swift Swim (Omastar) x2 Speed in rain; Hydration (Vaporeon) cures status at the end of a rainy turn | `move_order.asm`, `TurnEndAbilities` | | list comments | correct (`test_swift_swim_and_hydration`) |
| Metronome: a random move (not its exclusions or the user's own), which runs; Metronome's PP down 1 | `metronome.asm` | | description, list comment | correct (`test_metronome_uses_the_random_move`); King's Shield: N13 |
| Berry 10 HP, Berry Juice 20, Gold Berry 1/3, Silver Berry 1/4 at half HP or less, used up | `HandleHealingItems` | | descriptions | correct (`test_healing_berries`) |
| Attract | `attract.asm` | opposite genders (by DVs), not Oblivious | description | read, no finding; untested (genders come from DVs the lab doesn't set) |
| Choice Band / Specs 1.5x, physical / special only | `DamageCalc` | as said | comment (`core2.asm:861`) | correct |
| Muscle Band / Wise Glasses 1.1x, physical / special only | `DamageCalc` | as said | comment | correct |
| Reflect / Light Screen double the defense, by category; not on a crit; not the user's own | `PlayerAttackDamage`, `EnemyAttackDamage` | halve the hit | Gen 2 rule, code | correct |
| Sun: Fire 1.5x, Water 0.5x; rain the reverse; sand and snow: neither | `DoWeatherModifiers`, `data/battle/weather_modifiers.asm` | as the table | data | correct |
| Solar Beam halved in rain and snow | `WeatherMoveModifiers` | halved | data | untested; see N2 |
| Morning Sun / Moonlight / Synthesis heal | `BattleCommand_WeatherBasedHeal` | 1/2; 2/3 in sun; 1/3 in other weather | code | untested; see N1 |
| Choice lock: Encore's bit with count 255, no countdown, ends when the move has no PP, when the item goes (Knock Off, Thief, Trick) or on a switch | `DoTurn_PayForMove`, `HandleEncore`, `knock_off.asm`, `thief.asm`, `trick.asm` | locked to the first move | code | untested (Battle Info: E1) |
| Encore lasts 3-6 turns | `encore.asm` | | code | untested |
| Struggle when no move can be picked: no PP, Disabled, or a status move while Taunted | `PlayerHasPickableMove` (`core.asm`), used by `CheckPlayerHasUsableMoves` and `PrepareThinkingMoveList` | Struggle | the menu's own blocks, main games | correct (`test_struggle_when_no_move_can_be_picked`) |
| Taunt blocks power-0 moves (variable-power moves have power 1), counts down only when the mon moves | `MoveSelectionScreen`, `CheckPlayerTurn`/`CheckEnemyTurn` | | code | partly tested (E6) |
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
| E4 | `effect_commands.asm` `BattleCommand_TrapTarget` | Wrap sets a count of 3-6; the description says "2-5 turns" | `HandleWrap` hurts while the count goes down and frees on the last: 2-5 hurting turns (Grip Claw: 6, freed on the 7th) | | L | rejected: matches the description |
| E8 | `core.asm` `CleanUpBattleRAM` | Battle end clears `wPlayerSubStatus1` up to, not including, `wEnemyTauntCount` | both Taunt counts outlive the battle | | L | rejected: `ClearBattleRAM` clears all of `wBattle` before the next one |
| E11 | `read_trainer_party.asm` `SetDynamicLevel` | A relative level below `PARTY_LV` (negative offset) with a low-level team | wraps and is capped at 100 | | L | rejected: no party uses a negative offset |
| E2 | `knock_off.asm`, `thief.asm` | Knock Off or Thief takes a Choice item from a mon under a real Encore | the Encore ends too (Trick keeps it) | | L | rejected: a Choice holder's next move turns any Encore into the item's lock (count 255), and Encore fails on a locked mon, so the two never stand together |

## Needs decision

- N1: Morning Sun, Moonlight and Synthesis heal 1/3 in rain, sandstorm and snow; the comment at
  `effect_commands.asm:6703` says "/2 in rain/sandstorm" (the main games: 1/4). Recommendation: keep 1/3, fix the comment.
- N2: Solar Beam is halved in rain and snow, not in a sandstorm (the main games halve it in all three).
  Recommendation: add sandstorm to `WeatherMoveModifiers` (and the AI's copy) if the main-game rule is wanted.
- N3: Knock Off, Thief (the enemy's) and Trick change the player's party item for good: a Leftovers knocked off is gone
  after the battle (Thief's comment says that's meant; the main games give a knocked-off item back since Gen 5).
  Recommendation: keep (Gen 2 style), say so in the descriptions.

- N4: `WinTrainerBattle` (`core.asm:1796-1802`) means to heal the party after a won Can-Lose, Inverse or Trick Room
  battle, but the checks can never reach `.do_heal` (only Can-Lose passes the first, and it fails the last). No effect
  today: the Grand Gauntlet and Battle Plaza scripts heal, and Battle Tower wins leave earlier. Recommendation: delete the
  dead checks (or fix them to `jr z, .do_heal` for each type).

- N5: a bound mon that makes a Substitute stops its bind count (`core3.asm` `HandleWrap` returns before `dec [hl]`), so it
  stays unable to switch for as long as the Substitute stands; Magic Guard keeps the count going. Same as Gen 2.
  Recommendation: count down behind a Substitute too (no damage).

- N6: the move menu answers a Taunted status move with "The move is disabled!" (no Taunt text). Recommendation: add a
  Taunt line if there's room.
- N7: Assault Vest doesn't block status moves in the move menu (Taunt does): the move is picked and fails in the turn
  (both sides alike). Recommendation: keep (the turn's message explains it), or block it in the menu like Taunt.

- N8 (not a battle rule): `PlayBattleMusic` plays the champion theme only for `RIVAL2_2_CHIKORITA` (`jr z` after the
  `cp`): the Indigo Plateau rival with Cyndaquil or Totodile gets the plain rival theme (Crystal: all three).
  Recommendation: `jr .done`, unless meant. Done as E24 (6cbc5cc064) before this was noticed: revert if the Chikorita-only theme was meant.
- N10: the inverse type chart (`data/types/type_matchups.asm` `InverseTypeMatchups`) flips all 130 entries of the normal chart,
  plus 3 that the normal chart does not have: Grass vs Ice, Ghost vs Steel and Dark vs Steel are super effective in an inverse
  battle though they are neutral normally (Ghost/Dark vs Steel look like Gen 2 leftovers). Recommendation: drop the 3, so the
  inverse chart is exactly the normal one flipped (and add a test comparing the two matrices).
- N11: Grip Claw's description says trapping moves "last 7 turns"; it sets a count of 7, which by the count Wrap's "2-5 turns"
  uses (E4) is 6 hurting turns, freed on the 7th. Recommendation: set 8 if 7 hurting turns are meant, else say "6 turns".
- N13: Metronome's exclusions (`metronome_exception_moves.asm`) leave out King's Shield, though Protect is in (and Transform, which only copies).
  Recommendation: add King's Shield; leave Transform.
- N12: Iron Fist's `PunchingMoves` (`boosting_abilities.asm`) leaves out DynamicPunch, though its name and the official games call it a punch.
  Recommendation: add it (unless its sure confusion is meant to stay unboosted).
- N9: trainers' automatic EVs (`read_trainer_party.asm` `.auto_evs`) go by the highest level among the mons read so far,
  so they depend on the party's order: listed weakest first, each mon gets EVs for its own level; listed ace first,
  all get the ace's. Recommendation: use the whole party's highest level (or each mon's own), whichever is meant.

AI note (not engine): `IsEnemyTrapped` (`ai/switching.asm:485`) doesn't let Run Away free the enemy from a bind, though
`TeleportUserTrapped` does (latent: check which mons have Run Away).

## Skipped combinations

- Damage factors: one attacker per category against Snorlax, the highest roll; Sniper, type-boosting items and the
  abilities' own factors not yet compared with their descriptions (only side symmetry).
