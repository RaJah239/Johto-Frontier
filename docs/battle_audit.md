# Battle engine and AI audit

The working ledger. Read it first, then continue from **Next**. Update it after every batch.

- Goal: the AI's predictions match the engine, and it plays as strongly as it can without reading the player's input.
- Status words for findings: suspected, confirmed, fixed, rejected, intended, needs decision.
- Status words for rules: match, mismatch, not modelled, untested. **match** only where a test ran and passed.
- One commit per change. Nothing is pushed.

## Next

1. Status-move comparison (area a), starting with F1.

## Thinking time

`tools/benchmark_ai.py` times `AIChooseMove` + `AI_PlanSwitch` over 55 fixed cases (six-mon teams, four usable moves
each, long stall matchups), interrupts off. One frame is 140448 cycles (double speed).
Limit: the worst case may rise by 30 frames **in total** over the baseline (176.4 frames at most).

| When | Average | Worst | Case |
|---|---|---|---|
| Baseline (`d6c2577af2`, `benchmarks/ai_thinking.json`) | 60.0 | 146.4 | stall v setup 6 |
| A1, speed abilities | 60.1 | 146.6 | stall v setup 6 |
| `AI_StatusMoveFails` | 60.1 | 146.9 | stall v setup 6 |

The first figures committed (70.1 / 207.2) were wrong: the lab gave every mon the wrong types. Both rows were measured
again on their own ROMs after that was fixed.

## Areas

| Area | State |
|---|---|
| Speed abilities (first change) | done, except D9 |
| a. Status moves | open |
| b. Damage | open |
| c. Turn order | open |
| d. End of turn, hazards, switch-ins | open |
| e. AI decisions | open |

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
| F3 | `ai/matchup.asm:6647` | Simulated burn ignores Guts and Resilience | M | suspected |
| F4 | `ai/matchup.asm:6895, 6968` | A first-turn status ignores Infiltrator against Substitute and Safeguard | L | fixed (`AI_StatusMoveFails`) |
| F5 | `ai/player_setup_sim.asm:690-715` | The enemy's paralysis ignores Resilience | L | suspected |
| F6 | `ai/player_setup_sim.asm:439-640` | The player's status move always hits; plain poison, Leech Seed, confusion, Encore, Disable and Taunt aren't modelled | M | suspected |
| F7 | `layers/ai_smart.asm:714-764, 790-837, 2243-2298, 2718-2738` | List gaps: Taunt; burning Guts mons; Toxic into Poison Heal, Immunity, Guts; plain poison against Substitute | M | suspected |
| F8 | `layers/ai_smart.asm:2992` | Spite's PP check lacks `PP_MASK` | L | suspected |
| F9 | `layers/ai_smart.asm` `AI_Smart_Paralyze` | Ground against Thunder Wave is hard-coded (Foresight, inverse battles) | L | fixed (`AI_StatusMoveFails`) |
| F10 | `ai/redundant.asm` `.Swagger` | No Safeguard check (may be covered elsewhere) | L | suspected |
| F11 | `effect_commands.asm:2422-2430` | Unaware's stat redo applies the frostbite drop without a Resilience check | L | suspected |
| F12 | `move_effects/disable.asm` | PP check without `PP_MASK` | L | suspected |
| F13 | `ai/sim_moves.asm:737-783` | Speed-lowering hits credited through Contrary, Resilience, Substitute and Mist | M | suspected |
| F14 | `layers/ai_basic.asm` `.check_levitate` | Spikes, Rain Dance, Sunny Day and Toxic Spikes were dismissed when the player's ability blocks that type (Mew's Levitate) | M | fixed |
| F15 | `ai/immune_moves.asm` | The final choice only dismissed immune attacks: a status move that fails (Safeguard, Mist, lowest stat, Substitute, types) could still win | H | fixed (`AI_StatusMoveFails`) |

### Damage

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| F20 | `ai/scoring.asm:72-135` | The layers' damage lacks Solid Rock, Fur Coat and Tinted Lens | M | suspected |
| F21 | `ai/matchup.asm:2170, 2292`, `ai/sim_moves.asm:281, 492, 949` | `MSim_DefensiveAbilities` applied to fixed-damage moves | M | suspected |
| F22 | `effect_commands.asm:2514-2532` | `SpeciesItemBoost` reads `wTempEnemyMonSpecies`: a benched Pikachu's Light Ball is missed in simulations | M | suspected |
| F23 | `ai/matchup.asm:2127-2135` | `MSim_HalveHits` misses the Hyper Beam and Gale Wings hits | M | suspected |
| F24 | `effective_defensive_abilities.asm:12-15` | Tinted Lens only at exactly 1/2, not on double resists | M | suspected |
| F25 | `effect_commands.asm:1566-1656` | A Sturdy mon's Focus Band never works; Sturdy at full HP uses up a Focus Sash | L | suspected |
| F26 | `layers/ai_basic.asm:293-373` | The knock-out bonus uses the highest roll and ignores Focus Sash, Sturdy and charge turns | M | suspected |
| F27 | `layers/ai_types.asm:32-100`, `layers/ai_aggressive.asm:9-73` | Fixed-damage moves get the super-effective bonus; moves with no PP or Disabled count | L | suspected |
| F28 | `ai/ko_checks.asm:71-109` | A charging player isn't treated as locked in | L | suspected |
| F29 | `ai/matchup.asm:8018-8043, 7472-7545` | Counter and Mirror Coat judged by the higher stat, doubled from the player's highest roll | M | suspected |
| F30 | `layers/ai_smart.asm:2364-2385` | Light Clay is credited to the wrong screen | L | suspected |

### Turn order

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| F40 | `move_order.asm:111-138, 250-280` | A failed Quick Draw roll, or both sides having it, skips the weather speed abilities | M | fixed with A1 |
| F41 | `core.asm:609` | Prankster is missing from the AI's priority helpers | M | suspected |
| F42 | `ai/matchup.asm:1182-1233` | A Speed tie counts as a win | L | suspected |

### End of turn, hazards, switch-ins

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| F50 | `effect_commands.asm:5609-5636` | King's Rock flinches an Unshaken mon | L | suspected |
| F51 | `core.asm:3790` | Sticky Web leaves `hBattleTurn` switched; prints "Speed fell" even when blocked | L | suspected |
| F52 | `core.asm:944` | Magic Guard's exit never reports a faint (probably masked) | L | suspected |
| F53 | `ai/matchup.asm:7832-7845` | Benched candidates inherit the active mon's trap turns | M | suspected |
| F54 | `ai/matchup.asm:424-447, 8443` | The slow pivot and Substitute checks ignore the player's Hyper Beam hit | M | suspected |
| F55 | `ai/matchup.asm:7036-7060` | `MSim_ResetActive` doesn't restore the contact, punish, knock, recoil and choice flags | M | suspected |

### Decisions

| ID | Where | Case | Sev | Status |
|---|---|---|---|---|
| F60 | `ai/switching.asm:243-280` | `AI_FindTeleportSlot` ignores Taunt and Assault Vest | H | suspected |
| F61 | `layers/ai_smart.asm:1412-1444` | `AI_Smart_SetupDance` has no "up to +2" encouragement; its partner list is short | M | suspected |
| F62 | `ai/matchup.asm:7560-7588, 6829-6843` | A move that can miss must win after a first-turn miss; its damage comes from the missed run | M | suspected |
| F63 | `ai/scoring.asm:18-30, 571-579` | The boost list lacks Mystic Dance, Barrier and Agility; the 2HKO rule is skipped against physical attackers | M | suspected |
| F64 | `ai/last_turn.asm:37-54, 456-465`, `ai/sim_moves.asm:585-593` | Scores floor at 1, making ties; `AI_LastTurn` lacks Taunt and Magic Bounce checks | M | suspected |
| F65 | `ai/switching.asm:168-209` | A smart switch isn't compared with staying, and doesn't fall back to `AI_MatchupSwitch` | M | suspected |
| F66 | `ai/switching.asm:282-303` | A pivot move is picked against a player in the air or underground | L | suspected |
| F67 | `ai/turn_reads.asm:27-34` | Stale `wMSimMoveWinsVs` | L | suspected |

Dead code: `ai/matchup.asm:546-549`, `ai/double_switch.asm:633-636`, `layers/ai_smart_switch.asm:38-40`. The comments at
`trainer_data_constants.asm:16` and `battle_constants.asm:36` disagree.

Not modelled by the simulation (known): confusion self-hits, full paralysis, Sleep Talk while asleep, Double Team as a
boost; the strongest move is picked by damage alone.

## Needs decision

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
- D10: fleeing from wild mons still compares the plain Speeds.

## Rules

Implementation, AI copies and state per rule. Rules are added as their area is worked on.

| Rule | Engine | AI copies | State |
|---|---|---|---|
| Swift Swim, Chlorophyll, Sand Rush, Slush Rush double Speed | `GetBattleSpeeds` (`move_order.asm`) | the same routine: `DoesAIOutSpeedPlayer`, `AI_WeatherMoveHelps`, the simulation's Speed changes | match for order, Trick Room and Info tab; the simulation's own Speed changes are untested |
| A status move's failure: type, powder on Grass, status already there, Safeguard, Substitute, Mist, lowest stat, Taunt | the move's effect commands | `AI_StatusMoveFails`: `AI_Basic`, `AI_DismissImmuneMoves`, `MSim_T1Inflict` | match: 21 moves x 9 targets x 13 field states |
| Abilities that stop one: Serenity, Leaf Guard, Overcoat, Magic Bounce, Oblivious, Resilience, Ultimate, Contrary, Grounded, Immunity, Flame Ward, Levitate, with Neutralizing Gas and Mold Breaker; Infiltrator | the same | the same | match |

Skipped combinations (status moves): two field states at once, an ability with a field state other than sun, moves against a
mon in the air or underground. Attract, Disable, Encore, Spite, Mean Look, Foresight, Roar, Transform and Perish Song were
compared once by hand (types x field states) without a kept test: only Transform differed (D11).

## Coverage

**Read** in full: all of `engine/battle/ai/` except `contact_recoil.asm`; `move_order.asm`, `turn_end_effects.asm`,
`effect_commands_far.asm`; in `engine/abilities/`: `effective_defensive_abilities.asm`, `gale_wings.asm`,
`entry_abilities.asm`; in `move_effects/`: barrier, counter_mirror_coat, curse, defog, destiny_bond, disable, encore,
fury_drive, hitandswitch, kingsshield, knock_off, leech_seed, mystic_dance, pain_split, perish_song, protect, pursuit,
rapid_spin, sleep_talk, spite, substitute, sucker_punch, taunt, teleport, thief, trick, trick_room.

**Partly read**: `core.asm` (127-1146, 3500-3906, 5512-5680, 6306-6620), `effect_commands.asm` (46-725, 881-1350,
1560-1699, 2052-3221, 3497-4538, 5554-6653, 6816-6860), `core2.asm` (560-980, 1500-1700).

**Unread**: `core3.asm`, `effect_commands_2.asm`, `consume_held_item.asm`, `contact_recoil.asm`,
`ai/contact_recoil.asm`, `type_chart_scan.asm`, `read_trainer_attributes.asm`, `read_trainer_dvs.asm`,
`read_trainer_party.asm`, `hidden_power.asm`, `far_command_index.asm`, `damage_preview.asm`, `move_info.asm`,
`misc.asm`, `start_battle.asm`, `used_move_text.asm`, `wild_flee.asm`, `wild_item_drop.asm`,
`wild_area_special_moves.asm`, `auto_wild.asm`, `evolve_battle.asm`, `ability_popup.asm`, `menu.asm`, `final_text.asm`,
`returntobattle_useball.asm`; display only: `anim_hp_bar.asm`, `battle_transition.asm`,
`battlestart_copytilemapatonce.asm`, `check_battle_scene.asm`, `link_record.asm`, `sliding_intro.asm`,
`trainer_huds.asm`, `update_battle_huds.asm`, `vs_intro.asm`; the other `move_effects/*.asm`; the other
`engine/abilities/*.asm`.
