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

1. Read `core.asm` 1761-2081 and 2261-3120 (win and loss, enemy switch and send-out), then 3153-3345.
2. Read `core.asm` 4450-5163 and 5214-5511, 5808-6305 (HUDs, menus, player switch, LoadEnemyMon).
3. Read `core2.asm`, `effect_commands.asm` 6860-end, `read_trainer_party.asm` 140-end.
4. Read the unread small files (see Coverage).
5. Rules table: fill in from the move effects, abilities and items; write the table-driven tests.

## Coverage

Line ranges are this audit's reads. "AI audit" means read in `docs/battle_audit.md` (with the AI in mind).

| File | State | Read |
|---|---|---|
| `core.asm` (8640) | partly read | AI audit: 127-1146, 3500-4450, 5512-5745, 6306-6900. Here: 1140-1760 (residual tail, HP fractions, SubtractHP, RestoreHP, enemy faint, Exp. Share), 2082-2260 (player faint, send-out), 3121-3152, 3346-3499, 5164-5213, 5636-5807, 6961-7200 (EVs, Exp) |
| `core2.asm` | partly read | AI audit: 560-980, 1500-1850. Here: 1600-1870 (Battle Info effect rows) |
| `effect_commands.asm` | partly read | AI audit: 46-6860. Here again: 700-810 (DoTurn, Choice lock), 905-995 (weather, STAB), 2140-2280 (player's damage stats), 2860-3250 (damage formula, items, cap, crits), 6640-6800 (weather heal), 7075-7100 |
| `misc.asm` | read | `DoWeatherModifiers` again |
| `move_effects/baton_pass.asm`, `knock_off.asm`, `thief.asm`, `trick.asm`, `hitandswitch.asm`, `encore.asm` 30-55 | read again | |
| `turn_end_effects.asm` 1-100 (Encore, Trick Room) | read again | |
| `entry_abilities.asm` 1-190 | read again | |
| `read_trainer_party.asm` | partly read | AI audit: 1-140 |
| `move_effects/*` | read | AI audit |
| `engine/abilities/*` | read | AI audit (`send_out_popup.asm`: display, unread) |
| `core3.asm`, `effect_commands_2.asm`, `effect_commands_far.asm`, `consume_held_item.asm`, `contact_recoil.asm`, `damage_preview.asm`, `hidden_power.asm`, `misc.asm`, `move_order.asm`, `read_trainer_attributes.asm`, `read_trainer_dvs.asm`, `turn_end_effects.asm`, `type_chart_scan.asm` | read | AI audit |
| `far_command_index.asm`, `move_info.asm`, `start_battle.asm`, `used_move_text.asm`, `wild_flee.asm`, `wild_item_drop.asm`, `wild_area_special_moves.asm`, `evolve_battle.asm`, `menu.asm`, `final_text.asm`, `returntobattle_useball.asm` | unread | |
| display: `check_battle_scene.asm`, `link_record.asm`, `sliding_intro.asm`, `trainer_huds.asm`, `update_battle_huds.asm`, `vs_intro.asm`, `thinking_list.asm` | unread | |
| `data/moves/*`, `data/items/*`, `data/types/*`, `data/abilities/*` | unread | |
| `engine/battle/ai/*` | out of scope (AI audit) | |

## Rules

| Rule | Where | Should | Source | State |
|---|---|---|---|---|
| The same hit does the same damage whichever side uses it | `BattleCommand_DamageStats`, `DamageCalc`, `Stab`, `ApplyDamage` | equal | rule 3 | correct: the AI audit's 120 damage cases (types, abilities, items, weather, fixed-damage and conditional moves, burn, screens, stages), both rolls, with and without a crit (`test_damage_is_the_same_for_both_sides`) |
| Critical hit 1.5x; Sniper 2.25x | `.CriticalMultiplier` | 1.5x after the +2, cap 999 | comment | correct for 1.5x; Sniper untested |
| Life Orb 1.3x | `DamageCalc .life_orb` | 1.3x | description, comment | correct |
| Choice Band / Specs 1.5x, physical / special only | `DamageCalc` | as said | comment (`core2.asm:861`) | correct |
| Muscle Band / Wise Glasses 1.1x, physical / special only | `DamageCalc` | as said | comment | correct |
| Reflect / Light Screen double the defense, by category; not on a crit; not the user's own | `PlayerAttackDamage`, `EnemyAttackDamage` | halve the hit | Gen 2 rule, code | correct |
| Sun: Fire 1.5x, Water 0.5x; rain the reverse; sand and snow: neither | `DoWeatherModifiers`, `data/battle/weather_modifiers.asm` | as the table | data | correct |
| Solar Beam halved in rain and snow | `WeatherMoveModifiers` | halved | data | untested; see N2 |
| Morning Sun / Moonlight / Synthesis heal | `BattleCommand_WeatherBasedHeal` | 1/2; 2/3 in sun; 1/3 in other weather | code | untested; see N1 |
| Choice lock: Encore's bit with count 255, no countdown, ends when the move has no PP, when the item goes (Knock Off, Thief, Trick) or on a switch | `DoTurn_PayForMove`, `HandleEncore`, `knock_off.asm`, `thief.asm`, `trick.asm` | locked to the first move | code | untested (Battle Info: E1) |
| Encore lasts 3-6 turns | `encore.asm` | | code | untested |
| HP fractions: at least 1; 1/3 needs max HP < 768 | `GetSixteenthMaxHP` ... `GetThirdMaxHP` | | code | correct by reading (max HP 714 at most) |

## Findings

| ID | Where | Case | Happens | Should | Sev | Status |
|---|---|---|---|---|---|---|
| E1 | `core2.asm` `BattleInfoEffectColumn` | A Choice-locked mon (count 255) on Battle Info's status page | "Encor 5": a turn count that isn't there | no count (as permanent weather and Trick Room) | L | fixed (`test_battle_info_encore_turns`) |
| E2 | `knock_off.asm`, `thief.asm` | Knock Off or Thief takes a Choice item from a mon under a real Encore | the Encore ends too (Trick keeps it) | | L | rejected: a Choice holder's next move turns any Encore into the item's lock (count 255), and Encore fails on a locked mon, so the two never stand together |

## Needs decision

- N1: Morning Sun, Moonlight and Synthesis heal 1/3 in rain, sandstorm and snow; the comment at
  `effect_commands.asm:6703` says "/2 in rain/sandstorm" (the main games: 1/4). Recommendation: keep 1/3, fix the comment.
- N2: Solar Beam is halved in rain and snow, not in a sandstorm (the main games halve it in all three).
  Recommendation: add sandstorm to `WeatherMoveModifiers` (and the AI's copy) if the main-game rule is wanted.
- N3: Knock Off, Thief (the enemy's) and Trick change the player's party item for good: a Leftovers knocked off is gone
  after the battle (Thief's comment says that's meant; the main games give a knocked-off item back since Gen 5).
  Recommendation: keep (Gen 2 style), say so in the descriptions.

## Skipped combinations

- Damage factors: one attacker per category against Snorlax, the highest roll; Sniper, type-boosting items and the
  abilities' own factors not yet compared with their descriptions (only side symmetry).
