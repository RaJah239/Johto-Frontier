; 1-on-1 matchup simulation for the enemy trainer AI.
;
; At the start of a turn the AI plays out "the mon that's out vs the player's
; mon". If it would lose, it plays out each other mon in its party (after
; entry hazards and the player's best hit on the way in) and switches to one
; that would win, taking the least damage. Forced replacements (KO, U-turn,
; Baton Pass) use the same ranking without the entry hit.
;
; Damage: the AI's moves at their lowest roll, the player's at their highest
; (no crits). Each side uses its strongest move every turn, or a priority move
; when that move KOs for sure. A recharge move (Hyper Beam, Giga Impact; not
; with Overdrive) is used only when it KOs and the strongest move doesn't, or
; does more than twice its damage; its user then loses its next action (also
; when it's recharging already in the real battle). Order: higher priority
; first, then speed (ties: the player first).
;
; Also played out, for both sides:
; - Gale Wings: a Flying hit has priority on the turns its mon is at full HP;
; - Leaf Guard: in the sun, no status for its mon and no Rest;
; - healing moves (Recover etc. 1/2, Slack Off 1/3 with priority, Healing
;   Light by weather, Rest: full HP + sleep, cures status), used when the
;   mon can't KO this turn, the other side's best hit would KO it, and the
;   heal is bigger than that hit;
; - draining moves (the best move heals half its damage, Drain Kiss: 3/4);
; - sleep (turns from the status counter, as CheckEnemyTurn counts them);
; - after each side acts: poison / burn / frostbite 1/16, bad poison n/16,
;   Leech Seed 1/8 (to the other side), Curse 1/4; Magic Guard ignores them;
; - end of turn: sandstorm 1/16 while it lasts (snow does no damage),
;   Leftovers 1/16.
;
; The enemy's mon also gets a second try with "set up, then attack" when it
; has a boosting move (MSim_RunBest / MSim_RunBoost): boost N times (N = 1 ..
; MSIM_MAX_BOOSTS, the fewest that wins), healing in between when the healing
; rule says so, and stop setting up as soon as its hit KOs. The player is
; assumed to attack (or heal).
;
; A benched mon is simulated by loading it into the wEnemyMon battle struct
; (stats from its party data, stat stages reset, Sticky Web applied). The real
; struct, stats, stat stages and substatus are saved in WRAMX bank 5 and put
; back afterwards, together with the move structs and damage variables.

DEF MSIM_MAX_TURNS EQU 32
DEF MSIM_MAX_BOOSTS EQU 6 ; MSim_RunBoost plans up to this many boosts
; wMSimLuckNext (MSim_LuckReplays)
DEF MSIM_LUCK_FIRST_F  EQU 0 ; first turn: the player moves first (Quick Claw)
DEF MSIM_LUCK_FLINCH_F EQU 1 ; first turn: the enemy flinches (King's Rock)
DEF MSIM_LUCK_FOCUS_F  EQU 2 ; the player's mon lives its next KO hit at 1 HP (Focus Band)
DEF MSIM_LUCK_ECRIT_F  EQU 3 ; the enemy's next hit is a critical hit (MSim_LuckyWin)

; wMSimRecharge
DEF MSIM_E_RECHARGING_F     EQU 0 ; it loses its next action (Hyper Beam)
DEF MSIM_P_RECHARGING_F     EQU 1
DEF MSIM_E_RECHARGE_THIS_F  EQU 2 ; (per turn) its hit is its recharge move
DEF MSIM_P_RECHARGE_THIS_F  EQU 3
DEF MSIM_T1_RECHARGE_F      EQU 4 ; AI_SimMoveChoice's forced first-turn attack needs a recharge
DEF MSIM_E_FIRST_THIS_F     EQU 5 ; (per turn) the enemy moves first, or uses a status move
                                  ; whoever goes first (Sucker Punch fails: MSim_*Sucker)
DEF MSIM_P_COUNTERS_THIS_F  EQU 6 ; (per turn) the player hits back with Counter / Mirror Coat:
                                  ; after the enemy, twice what its hit took (MSim_PlayerCounter*)

; wMSimFlags
DEF MSIM_E_BEST_PRIO_F  EQU 0 ; the enemy's strongest move has priority
DEF MSIM_P_BEST_PRIO_F  EQU 1 ; the player's strongest move has priority
DEF MSIM_E_FASTER_F     EQU 2 ; the enemy outspeeds the player
DEF MSIM_E_PRIO_THIS_F  EQU 3 ; (per turn) the enemy uses priority
DEF MSIM_P_PRIO_THIS_F  EQU 4 ; (per turn) the player uses priority
DEF MSIM_DMG_CONSTANT_F EQU 5 ; (per move) fixed damage: no damage roll
DEF MSIM_E_BEST_DRAIN_F EQU 6 ; the enemy's strongest move drains
DEF MSIM_P_BEST_DRAIN_F EQU 7 ; the player's strongest move drains

; wMSimFlags2
DEF MSIM_E_LEFTOVERS_F   EQU 0
DEF MSIM_P_LEFTOVERS_F   EQU 1
DEF MSIM_E_MAGIC_GUARD_F EQU 2
DEF MSIM_P_MAGIC_GUARD_F EQU 3
DEF MSIM_E_REST_F        EQU 4 ; its heal move is Rest
DEF MSIM_P_REST_F        EQU 5
DEF MSIM_E_HEAL_PRIO_F   EQU 6 ; its heal move has priority (Slack Off)
DEF MSIM_P_HEAL_PRIO_F   EQU 7

; wMSimFlags3
DEF MSIM_E_CURED_F       EQU 0 ; Rest cured its status
DEF MSIM_P_CURED_F       EQU 1
DEF MSIM_E_HEALS_F       EQU 2 ; (per turn) it heals instead of attacking
DEF MSIM_P_HEALS_F       EQU 3
DEF MSIM_MOVE_DRAINS_F   EQU 4 ; (per move) the move being scored drains
DEF MSIM_E_ENDURES_F     EQU 5 ; at full HP it lives a KO with 1 HP (Sturdy, Focus Sash)
DEF MSIM_P_ENDURES_F     EQU 6
DEF MSIM_HIT_KO_F        EQU 7 ; (per hit, MSim_*Acts) the hit knocked the target out

; wMSimFlags4 (the player's bit is always the enemy's + 1)
DEF MSIM_E_TE_HEAL_F      EQU 0 ; heals 1/16 at the end of each turn
DEF MSIM_P_TE_HEAL_F      EQU 1
DEF MSIM_E_TE_WEATHER_F   EQU 2 ; (its turn-end ability needs the weather to last)
DEF MSIM_P_TE_WEATHER_F   EQU 3
DEF MSIM_E_TE_HYDRATION_F EQU 4 ; rain cures its status at the end of the turn
DEF MSIM_P_TE_HYDRATION_F EQU 5
DEF MSIM_E_TE_SOLAR_F     EQU 6 ; Solar Power: loses 1/8 at the end of each turn
DEF MSIM_P_TE_SOLAR_F     EQU 7

; wMSimFlags5
DEF MSIM_E_POISON_HEAL_F  EQU 0 ; poison heals it instead
DEF MSIM_P_POISON_HEAL_F  EQU 1
DEF MSIM_E_SPEED_BOOST_F  EQU 2 ; +1 Speed at the end of each turn
DEF MSIM_P_SPEED_BOOST_F  EQU 3
DEF MSIM_E_SB_SKIP_F      EQU 4 ; not this turn: it just came in
DEF MSIM_E_TENACITY_F     EQU 5 ; Tenacity: counted as curing its status on the 3rd turn
DEF MSIM_P_TENACITY_F     EQU 6

; wMSimFlags6
DEF MSIM_E_BERRY_F        EQU 0 ; it holds its Berry (MSim_BerryItem)
DEF MSIM_P_BERRY_F        EQU 1
DEF MSIM_E_HARVEST_F      EQU 2 ; Harvest regrows it
DEF MSIM_P_HARVEST_F      EQU 3
DEF MSIM_E_UNBURDEN_F     EQU 4 ; Unburden: +2 Speed each time it loses its item
DEF MSIM_P_UNBURDEN_F     EQU 5
DEF MSIM_E_SASH_F         EQU 6 ; it holds a Focus Sash (not used up yet)
DEF MSIM_P_SASH_F         EQU 7

; wMSimFlags7 (set by MSim_SetupItems; the ORB_ON bits per run)
DEF MSIM_E_LIFE_ORB_F     EQU 0 ; 1/10 of its max HP after each hit it deals
DEF MSIM_P_LIFE_ORB_F     EQU 1
DEF MSIM_E_TOXIC_ORB_F    EQU 2 ; badly poisoned at the end of a turn it ends without a status
DEF MSIM_P_TOXIC_ORB_F    EQU 3
DEF MSIM_E_FLAME_ORB_F    EQU 4 ; burned the same way
DEF MSIM_P_FLAME_ORB_F    EQU 5
DEF MSIM_E_ORB_ON_F       EQU 6 ; (per run) its Orb gave it that status
DEF MSIM_P_ORB_ON_F       EQU 7

; wMSimFlags8 (per run, from MSim_OrbStatus)
DEF MSIM_E_ORB_HALF_F     EQU 0 ; its (physical) hits are halved by the Orb's burn
DEF MSIM_P_ORB_HALF_F     EQU 1
DEF MSIM_E_ORB_BOOST_F    EQU 2 ; Guts: its (physical) hits get 1.5x from the Orb's status
DEF MSIM_P_ORB_BOOST_F    EQU 3

; wMSimRecoil: recoil moves (1/3 of the damage they deal, not with Rock Head)
DEF MSIM_E_RECOIL_F  EQU 0 ; the enemy's strongest move recoils
DEF MSIM_P_RECOIL_F  EQU 1 ; the player's strongest move recoils
DEF MSIM_T1_RECOIL_F EQU 2 ; AI_SimMoveChoice's forced first-turn attack recoils
DEF MSIM_E_STANCE_F  EQU 3 ; (per run) Aegislash has left Defense Mode
DEF MSIM_P_STANCE_F  EQU 4
DEF MSIM_E_TRAPS_F   EQU 5 ; the enemy's strongest move traps (Wrap, Fire Spin...)
DEF MSIM_P_TRAPS_F   EQU 6
DEF MSIM_SCREEN_SPECIAL_F EQU 7 ; (per run) the enemy's screen is Light Screen

; wMSimFieldTurns: bits 3-5 = turns left of the enemy's new screen (Reflect /
; Light Screen, MSim_ApplyT1Field)
DEF MSIM_FIELD_SCREEN_MASK EQU %00111000
; bits 0-2 = turns left of the enemy's new Trick Room
DEF MSIM_FIELD_TR_MASK EQU %00000111
; bits 6-7 = the player's hits the enemy's Substitute still takes
DEF MSIM_SUB_MASK EQU %11000000 ; (also wMSimTrapTurns bits 6-7: the player's Substitute)

; wMSimTrapTurns: bits 0-2 = the enemy's mon's trap damage turns left (1/8
; each end of turn), bits 3-5 = the player's mon's
DEF MSIM_TRAP_ENEMY_MASK  EQU %00000111
DEF MSIM_TRAP_PLAYER_MASK EQU %00111000

; wMSimDrainRates: each side's best move heals 3/4 rather than 1/2.
DEF MSIM_E_DRAIN_KISS_F   EQU MSIM_E_BEST_DRAIN_F
DEF MSIM_P_DRAIN_KISS_F   EQU MSIM_P_BEST_DRAIN_F
; and whether each side's best move is special
DEF MSIM_E_SPECIAL_F      EQU 0
DEF MSIM_P_SPECIAL_F      EQU 1
; and the player's Counter (it hits back physical hits) / Mirror Coat (special)
DEF MSIM_P_COUNTER_F      EQU 2
DEF MSIM_P_MIRROR_COAT_F  EQU 3
; and whether each side's best move is Flail / Reversal (its power from the
; user's HP when it's used: MSim_FlailHit)
DEF MSIM_E_BEST_FLAIL_F   EQU 4
DEF MSIM_P_BEST_FLAIL_F   EQU 5
	assert MSIM_E_SPECIAL_F != MSIM_E_DRAIN_KISS_F && MSIM_E_SPECIAL_F != MSIM_P_DRAIN_KISS_F
	assert MSIM_P_SPECIAL_F != MSIM_E_DRAIN_KISS_F && MSIM_P_SPECIAL_F != MSIM_P_DRAIN_KISS_F

DEF MSIM_SIDE_ENEMY  EQU 0
DEF MSIM_SIDE_PLAYER EQU 1

; wMSimContact: how many hits of each kind of a side's hit make contact (Rocky
; Helmet, Rough Skin; 0: none): the enemy's kinds first, then the player's
DEF MSIM_C_E_BEST EQU 0 ; its strongest move
DEF MSIM_C_E_PRIO EQU 1 ; its best priority move
DEF MSIM_C_E_GW   EQU 2 ; its best Gale Wings move
DEF MSIM_C_E_HB   EQU 3 ; its recharge move (Hyper Beam)
DEF MSIM_C_P_BEST EQU 4
DEF MSIM_C_P_PRIO EQU 5
DEF MSIM_C_P_GW   EQU 6
DEF MSIM_C_P_HB   EQU 7
; wMSimHitContact: the contact hits of this turn's hit (the kind
; MSim_ChooseActions picked) for each side, and of the enemy's forced first-turn
; attack (AI_SimMoveChoice)
DEF MSIM_HC_E  EQU 0
DEF MSIM_HC_P  EQU 1
DEF MSIM_HC_T1 EQU 2
; (and in wMSimContact) bits 0-2 the contact hits; bit 3 the hit is Super Fang;
; bits 4-6 the Life Orb hits - 1 (multi-hit moves: not 0); bit 7 with bits 4-6 the
; player's Multi Hit move, without them Sucker Punch (MSIM_HC_SUCKER)
DEF MSIM_HC_FANG_F EQU 3
DEF MSIM_HC_CONTACT EQU %00000111
DEF MSIM_HC_MULTI   EQU %01110000
DEF MSIM_HC_SUCKER  EQU %10000000 ; (and bits 4-6 clear)

; wMSimKnock: Knock Off as a side's strongest move (it takes the target's item)
DEF MSIM_K_E_PENDING EQU 0 ; its strongest move is Knock Off and the target's item can be taken
DEF MSIM_K_P_PENDING EQU 1
DEF MSIM_K_E_THIS    EQU 2 ; (per turn) the hit it uses is that Knock Off
DEF MSIM_K_P_THIS    EQU 3
DEF MSIM_K_E_DONE    EQU 4 ; (per run) it already took the item
DEF MSIM_K_P_DONE    EQU 5
DEF MSIM_K_E_HELM    EQU 6 ; the item it takes is a Rocky Helmet
DEF MSIM_K_P_HELM    EQU 7

; wMSimChoice: a Choice Band / Specs boosts a side's strongest move (so Knock Off
; taking it costs the 1.5x)
DEF MSIM_CH_E      EQU 0
DEF MSIM_CH_P      EQU 1
DEF MSIM_CH_E_BEST EQU 2 ; (per turn) the enemy's hit is its strongest move
DEF MSIM_CH_P_BEST EQU 3
; and False Swipe (it leaves the target at least 1 HP: MSim_SwipeCap)
DEF MSIM_SWIPE_E  EQU 4 ; the enemy's strongest move is False Swipe
DEF MSIM_SWIPE_P  EQU 5
DEF MSIM_SWIPE_T1 EQU 6 ; AI_SimMoveChoice's forced first-turn attack is False Swipe
DEF MSIM_T1_SPECIAL_F EQU 7 ; and it's special (the player's Mirror Coat, not Counter)
; wMSimFreeEnemy / wMSimFreePlayer: a side locked into a move by a Choice item: its
; strongest hit (a word) and that hit's contact hits without the item and lock,
; for when Knock Off takes the item

; wMSimT1Kind (AI_SimMoveChoice's forced first-turn move)
DEF MSIM_T1_DAMAGE  EQU 1
DEF MSIM_T1_STATUS  EQU 2
DEF MSIM_T1_HEAL    EQU 3
DEF MSIM_T1_CAPTURE EQU 4 ; (MSim_EnemyMoveDamage stores into wMSimT1Dmg)
DEF MSIM_T1_PRIO_F  EQU 7

; wMSimT1Effect for a first-turn effect that isn't a status (MSim_ApplyT1Field)
DEF MSIM_FIELD_F EQU 7
DEF MSIM_FIELD_COUNTER     EQU $81
DEF MSIM_FIELD_MIRROR_COAT EQU $82
DEF MSIM_FIELD_REFLECT      EQU $83
DEF MSIM_FIELD_LIGHT_SCREEN EQU $84
DEF MSIM_FIELD_TRICK_ROOM   EQU $85
DEF MSIM_FIELD_SUBSTITUTE   EQU $86
DEF MSIM_FIELD_PROTECT      EQU $87 ; (engine/battle/ai/sim_moves.asm)
DEF MSIM_FIELD_STAT_DROP_F  EQU 6 ; with bit 7: bits 3-5 = the stat (Attack .. Sp. Def), bits 0-2 = stages

; wMSimInflict / wMSimT1Effect
DEF MSIM_INF_PSN_F  EQU 0
DEF MSIM_INF_TOX_F  EQU 1
DEF MSIM_INF_BRN_F  EQU 2
DEF MSIM_INF_SEED_F EQU 3
DEF MSIM_INF_SLP_F  EQU 4
DEF MSIM_INF_PAR_F  EQU 5


; wMSimMode
DEF MSIM_MODE_ENTRY_HIT_F EQU 0 ; candidates take the player's best hit as they come in
DEF MSIM_MODE_SETUP_F     EQU 1 ; AI_SimMoveChoice's 2nd pass: boosting and status moves

DEF MSIM_SAVED_STRUCT_LENGTH EQU 35 ; wEnemyMonSpecies .. wEnemyMonStructEnd
DEF MSIM_SAVED_LEVELS_LENGTH EQU 7  ; wEnemyAtkLevel .. wEnemyEvaLevel
DEF MSIM_SAVED_SUBSTATUS_LENGTH EQU 6

	assert wEnemyMonStructEnd - wEnemyMonSpecies == MSIM_SAVED_STRUCT_LENGTH
	assert wEnemyEvaLevel - wEnemyAtkLevel + 1 == MSIM_SAVED_LEVELS_LENGTH
	assert wEnemyDisabledMove - wEnemySubStatus1 + 1 == MSIM_SAVED_SUBSTATUS_LENGTH
	assert wMSimSavedStats - wMSimSavedStruct == MSIM_SAVED_STRUCT_LENGTH
	assert wMSimSavedLevels - wMSimSavedStats == NUM_BATTLE_STATS * 2
	assert wMSimSavedSubStatus - wMSimSavedLevels == MSIM_SAVED_LEVELS_LENGTH
	assert wMSimSavedBoostLevels - wMSimSavedSubStatus == MSIM_SAVED_SUBSTATUS_LENGTH
	assert wEnemySpDef - wEnemyStats + 2 == NUM_BATTLE_STATS * 2

AI_MatchupSwitch:
; Start-of-turn switch decision (trainer battles; the caller checked that the
; enemy isn't trapped). Return carry and wEnemySwitchMonIndex (1-6) to switch.
; - A mon it just switched in (wMSimJustSwitched, this call only) goes out
;   again only to a mon that wins: not just to do more damage, nor ahead of
;   the player's likely switch-in (no back-and-forth; D1).
; - It stays if the move choice found a move that wins (AI_SimMoveChoice:
;   a status move, Haze / Roar against a boosted player, ...).
; - It stays if the mon that's out wins the 1-on-1.
; - It switches to the mon that wins taking the least damage when the
;   current one loses badly (the player keeps more than 1/4 of its HP) and
;   that mon wins comfortably (it keeps at least 1/4 of its own).
; - Otherwise it switches only to a mon that takes at least 1/4 of the
;   player's max HP more off it than staying would.
; - Even then, 10% of the time it stays (so it isn't fully predictable;
;   every trainer, see AI_SwitchStayChance).
; - A slower mon with U-turn / Volt Switch that lives the player's hit this
;   turn goes out with it after that hit (MSim_SlowPivot): the mon that comes
;   in takes no hit, and wAISlowPivot tells AI_PivotInsteadOfSwitch.
	xor a
	ld [wAISlowPivot], a
	; the move choice found a move that wins (a status move, Haze...):
	; stay in and use it (if the player's mon is still the same one)
	ld hl, wMSimMoveWinsVs
	ld a, [hl]
	ld [hl], 0
	and a
	jr z, .no_winning_move
	ld hl, wBattleMonSpecies
	cp [hl]
	jmp z, .active_wins
.no_winning_move
	farcall FindAliveEnemyMons
	jmp c, .stay ; nobody to switch to
	call MSim_Begin

	; the mon that's out
	call MSim_SetupActiveCached
	call MSim_RunBest
	jmp c, .stay_end ; it wins: stay in
	call MSim_PlayerDealtShare
	ld [wMSimActiveDealt], a
	call MSim_PlayerLeftShare
	ld [wMSimActiveLeft], a

	call MSim_SlowPivot
	ld a, 1 << MSIM_MODE_ENTRY_HIT_F
	jr nc, .got_mode
	ld a, 1
	ld [wAISlowPivot], a
	xor a ; (no hit coming in)
.got_mode
	ld [wMSimMode], a
	call MSim_FindBest
	call MSim_SacrificeForWinner
	xor a
	ld [wMSimMode], a
	call MSim_End

	; a comfortable winner, and the current mon loses badly?
	ld a, [wMSimBestIndex]
	cp MSIM_BEST_SACRIFICE
	jr z, .stay
	cp $ff
	jr z, .by_damage
	; (or any winner, when staying in to lose costs extra: MSim_EagerSwitch)
	call MSim_EagerSwitch
	jr c, .take_best
	; a winner that comes out almost untouched (immune to the player's
	; locked-in move, say): take it even when staying in only narrowly loses
	ld a, [wMSimBestTaken]
	cp 255 / 8 + 1
	jr c, .take_best
	ld a, [wMSimBestTaken]
	cp 3 * 255 / 4 + 1
	jr nc, .by_damage
	ld a, [wMSimActiveLeft]
	cp 255 / 4 + 1
	jr c, .by_damage
.take_best
	ld a, [wMSimBestIndex]
	jr .switch

.by_damage
	; (not for a mon it just switched in)
	ld a, [wMSimJustSwitched]
	and a
	jr nz, .stay
	; a mon that does clearly more damage than staying
	ld a, [wMSimDealtIndex]
	cp $ff
	jr z, .stay
	; (a hurt Regenerator mon only needs one that does as much: going out
	; heals it a third, and it comes back later)
	call MSim_ActiveRegenerates
	ld a, [wMSimActiveDealt]
	jr c, .regenerator
	add 255 / 4
	jr c, .stay
	; (ahead on healthy mons: 1/2 more; they can afford to trade)
	ld b, a
	call MSim_TeamBalance
	ld a, b
	jr z, .regenerator
	jr c, .regenerator
	add 255 / 4
	jr c, .stay
.regenerator
	ld b, a
	ld a, [wMSimBestDealt]
	cp b
	jr c, .stay
	; not the only answer to another of the player's mons
	ld a, [wMSimDealtIndex]
	call MSim_AnswerKept
	jr c, .stay

.switch
	push af
	newfarcall AI_SwitchStayChance ; a = the chance it stays in
	push af
	call Random
	pop bc ; b = chance
	cp b
	pop bc ; b = the mon to switch to
	jr c, .stay
	ld a, b
	inc a
	ld [wEnemySwitchMonIndex], a
	xor a
	ld [wMSimJustSwitched], a
	scf
	ret

.stay_end
	call MSim_End
.active_wins
	; switch ahead of the player's likely switch-in (not a mon it just
	; switched in)
	ld a, [wMSimJustSwitched]
	and a
	jr nz, .stay
	call MSim_DoubleSwitch
	jr c, .switch
.stay
	xor a ; (no carry)
	ld [wAISlowPivot], a
	ld [wMSimJustSwitched], a
	ret

DEF MSIM_BEST_SACRIFICE EQU $fe ; (wMSimBestIndex) MSim_SacrificeForWinner: stay in

MSim_SacrificeForWinner:
; (AI_MatchupSwitch, after MSim_FindBest with the player's hit on the way in)
; no mon wins coming in to the player's hit, but one wins coming in
; for free, as it does after the mon that's out goes down: then the mon
; that's out stays in and fights to the end, and the winner isn't worn down
; coming in. wMSimBestIndex = MSIM_BEST_SACRIFICE for that; otherwise the
; first search's results stay as they were.
	ld a, [wMSimMode]
	and a
	ret z ; (it already came in for free: MSim_SlowPivot)
	ld a, [wMSimBestIndex]
	cp $ff
	ret nz
	ld a, [wMSimDealtIndex]
	ld b, a
	ld a, [wMSimBestDealt]
	ld c, a
	push bc
	xor a
	ld [wMSimMode], a
	call MSim_FindBest
	pop bc
	ld a, b
	ld [wMSimDealtIndex], a
	ld a, c
	ld [wMSimBestDealt], a
	ld a, [wMSimBestIndex]
	cp $ff
	ret z
	ld a, MSIM_BEST_SACRIFICE
	ld [wMSimBestIndex], a
	ret

MSim_SlowPivot:
; (AI_MatchupSwitch, the mon that's out loses) Carry if it can go out for
; free with U-turn / Volt Switch: it's slower than the player's mon, lives
; the player's best hit this turn, and knows such a move with PP left that
; isn't Disabled and hits the player's mon (not locked into another move).
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr nz, .no
	ld a, [wMSimFlags]
	bit MSIM_E_FASTER_F, a
	jr nz, .no
	; its HP now > the player's best hit (a recharge move's too)
	ld hl, wMSimPlayerDmg
	call .lives
	jr nc, .no
	ld hl, wMSimPlayerHBDmg
	call .lives
	jr nc, .no
	ld c, 0
.loop
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	jr z, .no
	ld hl, wEnemyDisabledMove
	cp [hl]
	jr z, .next
	ld b, a
	push bc
	ld hl, wEnemyMonPP
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop bc
	and PP_MASK
	jr z, .next
	push bc
	ld a, b
	ld de, wEnemyMoveStruct
	call MSim_LoadMove
	pop bc
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_HIT_AND_SWITCH
	jr nz, .next
	; it does damage (not into an immune type or ability)
	push bc
	ld a, MSIM_T1_CAPTURE
	ld [wMSimT1Kind], a
	xor a
	ld [wMSimT1Dmg], a
	ld [wMSimT1Dmg + 1], a
	call MSim_EnemyMoveDamage
	ld a, [wMSimT1Kind]
	ld d, a
	xor a
	ld [wMSimT1Kind], a
	pop bc
	ld a, d
	cp MSIM_T1_CAPTURE
	jr z, .next
	ld a, [wMSimT1Dmg]
	ld d, a
	ld a, [wMSimT1Dmg + 1]
	or d
	jr z, .next
	scf
	ret
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
.no
	and a
	ret

.lives
; carry if the hit at hl leaves the mon that's out some HP
	ld a, [wEnemyMonHP]
	cp [hl]
	jr c, .faints
	jr nz, .survives
	inc hl
	ld a, [hl]
	ld hl, wEnemyMonHP + 1
	cp [hl]
	ret
.survives
	scf
	ret
.faints
	and a
	ret

MSim_EagerSwitch:
; (the mon that's out loses the 1-on-1, and another one wins it) Carry if
; the AI should switch to that winner even when it isn't a comfortable win:
; - the player's mon has a knock-out ability that would go off (Moxie and
;   the like): don't hand it the KO;
; - the mon that's out has Regenerator and is at 2/3 HP or less: switching
;   out heals it;
; - it has fewer healthy mons than the player: it can't afford to
;   lose this one.
	ld a, [wBattleMonSpecies]
	ld c, 0
	newfarcall KOAbilityGain_Far ; engine/abilities/knock_out_abilities.asm
	ret c
	call MSim_TeamBalance
	ret c
	jr MSim_ActiveRegenerates

MSim_TeamBalance:
; carry if the enemy has fewer healthy (not fainted) mons than the
; player, nz (no carry) if it has more; z (no carry) if even.
; (The player's count is what its party's balls show.) Preserves b.
	push bc
	ld hl, wOTPartyMon1HP
	ld a, [wOTPartyCount]
	call .Count
	push bc
	ld hl, wPartyMon1HP
	ld a, [wPartyCount]
	call .Count
	ld a, c
	pop bc
	ld b, a ; the player's
	ld a, c ; the enemy's
	pop hl ; (b)
	cp b
	ld b, h
	ret
.even
	pop bc
	xor a
	ret

.Count:
; hl = the first mon's HP, a = the party count: c = the mons with HP left.
	ld b, a
	ld c, 0
	and a
	ret z
	ld de, PARTYMON_STRUCT_LENGTH - 1
.loop
	ld a, [hli]
	or [hl]
	jr z, .fainted
	inc c
.fainted
	add hl, de
	dec b
	jr nz, .loop
	ret

MSim_ActiveRegenerates:
; Carry if the enemy's mon that's out has Regenerator and HP <= 2/3 of its
; max HP (so going out heals it fully a third).
	ld a, [wEnemyMonSpecies]
	newfarcall IsRegeneratorSpecies ; engine/abilities/regenerator.asm
	ret nc
	; HP * 3/2 <= max HP?
	ld hl, wEnemyMonHP
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld h, b
	ld l, c
	srl b
	rr c
	add hl, bc
	ld a, [wEnemyMonMaxHP + 1]
	sub l
	ld a, [wEnemyMonMaxHP]
	sbc h
	ccf
	ret

AI_MatchupPick:
; Switch-in choice for the switch-in picker: the mon that wins the 1-on-1
; taking the least damage, else the one that does the most damage, or $ff in
; b if none can do anything. wMSimMode says whether the candidates take an
; entry hit (cleared afterwards).
	call MSim_Begin
	call MSim_FindBest
	call MSim_KeepAnswer
	call MSim_PickVsSwitchIn
	call MSim_End
	xor a
	ld [wMSimMode], a
	ld [wMSimJustSwitched], a
	ld a, [wMSimBestIndex]
	cp $ff
	jr nz, .got
	ld a, [wMSimDealtIndex]
.got
	ld b, a
	ret

MSim_FindBest:
; Simulate every other alive mon in the OT party. wMSimBestIndex = the
; winner that loses the smallest share of its max HP (wMSimBestTaken), or
; $ff; wMSimDealtIndex = the mon that takes the biggest share off the
; player's max HP (wMSimBestDealt), or $ff.
	ld a, $ff
	ld [wMSimBestIndex], a
	ld [wMSimBestTaken], a
	ld [wMSimDealtIndex], a
	xor a
	ld [wMSimBestDealt], a
	ld b, 0
.loop
	ld a, [wOTPartyCount]
	cp b
	ret z
	ld a, [wCurOTMon]
	cp b
	jr z, .next
	; (MSim_KeepAnswer) kept for another of the player's mons
	push bc
	ld a, b
	call MSim_CandidateBit
	ld hl, wMSimExclude
	and [hl]
	pop bc
	jr nz, .next
	; don't bring in a stat-lowering entry ability that a Contrary
	; player mon would profit from
	ld hl, wOTPartySpecies
	ld a, l
	add b
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	newfarcall IsBadEntryVsContrary
	jr c, .next
	push bc
	call MSim_TryCandidate
	pop bc
	push af
	ld a, [wMSimLastDealt]
	ld hl, wMSimBestDealt
	cp [hl]
	jr c, .dealt_done
	jr z, .dealt_done
	ld [hl], a
	ld a, b
	ld [wMSimDealtIndex], a
.dealt_done
	pop af
	jr nc, .next
	; a = share of max HP lost (0-254): keep the smallest
	ld hl, wMSimBestTaken
	cp [hl]
	jr nc, .next
	ld [hl], a
	ld a, b
	ld [wMSimBestIndex], a
.next
	inc b
	jr .loop

MSim_TryCandidate:
; b = OT party index. Return carry if it wins the 1-on-1, with a = the share
; of its max HP it loses doing so (0-254). wMSimLastDealt = the share of the
; player's max HP it takes off either way.
	xor a
	ld [wMSimLastDealt], a
	push bc
	ld hl, wOTPartyMon1HP
	ld a, b
	call GetPartyLocation
	pop bc
	ld a, [hli]
	or [hl]
	ret z ; fainted (carry clear)

	ld a, b
	ld [wMSimCandIndex], a
	call MSim_LoadCandidate

	; hazards on the way in
	call MSim_HazardDamage
	call MSim_SubtractEnemyHP
	jmp c, .loses

	call MSim_CandidateDamages
	; Speed Boost doesn't go off the turn it comes in
	ld hl, wMSimFlags5
	bit MSIM_E_SPEED_BOOST_F, [hl]
	jr z, .no_skip
	set MSIM_E_SB_SKIP_F, [hl]
.no_skip
	ld a, [wBattleMonHP]
	ld [wMSimPlayerHP], a
	ld a, [wBattleMonHP + 1]
	ld [wMSimPlayerHP + 1], a

	; the player's best hit as it comes in
	ld a, [wMSimMode]
	bit MSIM_MODE_ENTRY_HIT_F, a
	jr z, .fight
	; (Hyper Beam when it pays: then the player recharges on the first turn)
	ld hl, wMSimPlayerDmg
	ld de, wMSimPlayerHit
	call MSim_CopyWord
	call MSim_PlayerPickRecharge
	ld hl, wMSimRecharge
	bit MSIM_P_RECHARGE_THIS_F, [hl]
	ld a, MSIM_C_P_BEST
	jr z, .entry_kind
	ld a, MSIM_C_P_HB
	res MSIM_P_RECHARGE_THIS_F, [hl]
	set MSIM_P_RECHARGING_F, [hl]
.entry_kind
	call MSim_UseContactKind
.entry_hit
	; (Baton Pass: the Substitute it was passed takes it)
	call MSim_PlayerHitsSubstitute
	jr c, .fight
	ld a, [wMSimPlayerHit]
	ld b, a
	ld a, [wMSimPlayerHit + 1]
	ld c, a
	call MSim_EnemyEndures
	call MSim_SubtractEnemyHP
	jr c, .loses
	; (a contact hit on it: the player's mon takes the recoil, maybe fainting)
	ld a, [wMSimHitContact + MSIM_HC_P]
	and MSIM_HC_CONTACT
	jr z, .fight
	call MSim_PlayerContactRecoil
	jr nc, .fight
	scf
	jr .won

.fight
	call MSim_TryResetFirst
	call nc, MSim_RunBest
.won
	push af
	; what its entry ability is worth later in the battle (MSim_TeamValue)
	call MSim_TeamValue
	push af
	call MSim_PlayerDealtShare
	ld b, a
	pop af
	ld d, a
	ld a, b
	call MSim_AddTeamValue
	ld [wMSimLastDealt], a
	pop af
	ret nc
	push de

	; share of max HP the player's mon took off it, less its abilities' worth
	newfarcall MSim_CandidateTakenShare ; engine/battle/ai/matchup_far.asm
	; and its team value: a share of HP it may lose more (or less)
	pop de
	ld e, a
	ld a, d
	cpl
	inc a
	ld d, a
	ld a, e
	call MSim_AddTeamValue
	scf
	ret

.loses
	and a
	ret

MSim_AddTeamValue:
; a = a share (0-254, or 255 for "it KOs as it goes down": kept), d = a
; signed change: a = a + d, from 0 to 254.
	cp 255
	ret z
	bit 7, d
	jr nz, .minus
	add d
	jr c, .cap
	cp 255
	ret c
.cap
	ld a, 254
	ret
.minus
	add d
	ret c ; (no borrow past 0)
	xor a
	ret

MSim_TeamValue:
; (MSim_TryCandidate) a = what the candidate's entry ability is worth to the
; rest of the battle, as a signed share of HP (it counts as dealing that much
; more, and losing that much less): MSim_TeamValueHazards + MSim_WeatherValue
; + MSim_StatDropValue (engine/battle/ai/sim_moves.asm).
	call MSim_TeamValueHazards
	push af
	call MSim_WeatherValue
	pop bc
	add b
	push af
	newfarcall MSim_StatDropValue
	pop bc
	add b
	ret

MSim_WeatherValue:
; The weather the candidate brings (its ability or shard): +1/16 if it
; replaces weather that helps the player's side and the new one doesn't
; (the player's next mons face it too), -1/16 the other way round.
	ld a, [wMSimWeatherBefore]
	ld c, a
	ld a, [wBattleWeather]
	cp c
	jr z, .none
	ld b, a
	ld a, c
	call MSim_WeatherHelpsPlayer
	sbc a
	ld c, a ; $ff: the old weather helped the player
	ld a, b
	call MSim_WeatherHelpsPlayer
	sbc a ; $ff: the new one does
	cp c
	jr z, .none
	ld a, c
	and a
	ld a, 255 / 16
	ret nz
	ld a, -(255 / 16)
	ret
.none
	xor a
	ret

MSim_WeatherHelpsPlayer:
; a = weather: carry if it helps the player's mon: a weather ability (Swift
; Swim, Rain Dish, Hydration; Chlorophyll, Solar Power, Photosynthesis; Sand
; Rush, Sand Body; Slush Rush, Ice Body) or its type (Water in rain, Fire in
; sun, Rock in a sandstorm, Ice in snow). Preserves bc.
	push bc
	cp WEATHER_RAIN
	jr z, .rain
	cp WEATHER_SUN
	jr z, .sun
	cp WEATHER_SANDSTORM
	jr z, .sand
	cp WEATHER_SNOW
	jr z, .snow
	pop bc
	and a
	ret
.rain
	ld a, WATER
	call .type
	jr z, .yes
	ld hl, SwiftSwimPokemon_AI
	ld d, BANK(SwiftSwimPokemon_AI)
	call .list
	jr c, .yes
	ld hl, RainDishPokemon_AI
	ld d, BANK(RainDishPokemon_AI)
	call .list
	jr c, .yes
	ld hl, HydrationPokemon_AI
	ld d, BANK(HydrationPokemon_AI)
	jr .last
.sun
	ld a, FIRE
	call .type
	jr z, .yes
	ld hl, ChlorophyllPokemon_AI
	ld d, BANK(ChlorophyllPokemon_AI)
	call .list
	jr c, .yes
	ld hl, SolarPowerPokemon_AI
	ld d, BANK(SolarPowerPokemon_AI)
	call .list
	jr c, .yes
	ld hl, PhotosynthesisPokemon_AI
	ld d, BANK(PhotosynthesisPokemon_AI)
	jr .last
.sand
	ld a, ROCK
	call .type
	jr z, .yes
	ld hl, SandRushPokemon_AI
	ld d, BANK(SandRushPokemon_AI)
	call .list
	jr c, .yes
	ld hl, SandBodyPokemon_AI
	ld d, BANK(SandBodyPokemon_AI)
	jr .last
.snow
	ld a, ICE
	call .type
	jr z, .yes
	ld hl, SlushRushPokemon_AI
	ld d, BANK(SlushRushPokemon_AI)
	call .list
	jr c, .yes
	ld hl, IceBodyPokemon_AI
	ld d, BANK(IceBodyPokemon_AI)
.last
	call .list
	pop bc
	ret
.yes
	pop bc
	scf
	ret

.type
; z if the player's mon has type a
	ld hl, wBattleMonType1
	cp [hl]
	ret z
	inc hl
	cp [hl]
	ret

.list
	ld a, [wBattleMonSpecies]
	jmp MSim_IsInFarAbilityList

MSim_TeamValueHazards:
; The candidate's entry ability, for the hazards:
; - Rock Snare / Caltropper / Venom Field / Silk Snare: +1/8 when that hazard
;   isn't on the player's side yet and the player has 2+ other healthy mons
;   (it lays it as it comes in, for the mons that come in later);
; - Spin Guard (it clears the hazards on its own side as it comes in): +1/8
;   when hazards are on the enemy's side and it has another mon left (+1/16
;   more for two or more kinds of hazard).
	call .Setter
	and a
	jr z, .spin_guard
	ld hl, wPlayerScreens
	and [hl]
	jr nz, .none ; already up
	newfarcall AI_PlayerHazardVictims ; (not Ultimate mons)
	cp 2
	jr c, .none
	ld a, 255 / 8
	ret

.spin_guard
	ld a, [wEnemyMonSpecies]
	ld hl, SpinGuardPokemon
	ld d, BANK(SpinGuardPokemon)
	call MSim_IsInFarAbilityList
	jr nc, .none
	call MSim_EnemyAliveOthers
	and a
	jr z, .none
	ld a, [wEnemyScreens]
	and MSIM_HAZARDS
	jr z, .none
	; one kind: a & (a - 1) = 0
	ld b, a
	dec a
	and b
	ld a, 255 / 8
	ret z
	ld a, 255 / 8 + 255 / 16
	ret

.none
	xor a
	ret

.Setter:
; a = the hazard (SCREENS_* bit) the candidate's entry ability lays, or 0.
	ld a, [wEnemyMonSpecies]
	ld hl, RockSnarePokemon
	ld d, BANK(RockSnarePokemon)
	call MSim_IsInFarAbilityList
	ld a, 1 << SCREENS_STEALTH_ROCK
	ret c
	ld a, [wEnemyMonSpecies]
	ld hl, CaltropperPokemon
	ld d, BANK(CaltropperPokemon)
	call MSim_IsInFarAbilityList
	ld a, 1 << SCREENS_SPIKES
	ret c
	ld a, [wEnemyMonSpecies]
	ld hl, VenomFieldPokemon
	ld d, BANK(VenomFieldPokemon)
	call MSim_IsInFarAbilityList
	ld a, 1 << SCREENS_TOXIC_SPIKES
	ret c
	ld a, [wEnemyMonSpecies]
	ld hl, SilkSnarePokemon
	ld d, BANK(SilkSnarePokemon)
	call MSim_IsInFarAbilityList
	ld a, 1 << SCREENS_STICKY_WEB
	ret c
	xor a
	ret

DEF MSIM_HAZARDS EQU (1 << SCREENS_SPIKES) | (1 << SCREENS_STEALTH_ROCK) | (1 << SCREENS_TOXIC_SPIKES) | (1 << SCREENS_STICKY_WEB)

MSim_EnemyAliveOthers:
; a = the enemy's mons other than the one played out (wMSimCandIndex) with HP
; left (the mon that's out included). Preserves b.
	push bc
	ld hl, wOTPartyMon1HP
	lb bc, 0, 0
.loop
	ld a, [wOTPartyCount]
	cp c
	jr z, .done
	ld a, [wMSimCandIndex]
	cp c
	jr z, .next
	ld a, [hli]
	or [hl]
	dec hl
	jr z, .next
	inc b
.next
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	inc c
	jr .loop
.done
	ld a, b
	pop bc
	ret

MSim_TryResetFirst:
; A candidate that knows Haze / Roar / Whirlwind, against a boosted player:
; play out "it uses that first" (MSim_RunReset). Carry if that wins (the
; run's HP stay); otherwise everything is put back for MSim_RunBest.
	call MSim_FindResetMove
	ret nc
	call MSim_ResetUseful
	ret nc
	push bc
	call MSim_SaveStart
	call .stages
	pop bc
	call MSim_RunReset
	ret c
	; lost: back to where it was
	ld hl, wMSimSavedPreReset
	ld de, wEnemyStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_FromSaveBank
	ld de, wEnemyMonAttack
	ld c, NUM_BATTLE_STATS * 2
	call MSim_FromSaveBank
	ld de, wPlayerStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_FromSaveBank
	ld de, wBattleMonAttack
	ld c, NUM_BATTLE_STATS * 2
	call MSim_FromSaveBank
	call MSim_ComputeDamages
	call MSim_RestartHP
	ld a, [wMSimStartRecharge]
	ld [wMSimRecharge], a
	and a
	ret

.stages
	ld de, wMSimSavedPreReset
	ld hl, wEnemyStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_ToSaveBank
	ld hl, wEnemyMonAttack
	ld c, NUM_BATTLE_STATS * 2
	call MSim_ToSaveBank
	ld hl, wPlayerStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_ToSaveBank
	ld hl, wBattleMonAttack
	ld c, NUM_BATTLE_STATS * 2
	jmp MSim_ToSaveBank

MSim_FindResetMove:
; Carry and b = the effect if the loaded enemy mon has a usable Haze, Roar
; or Whirlwind.
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	ld c, NUM_MOVES
.loop
	ld a, [hli]
	and a
	ret z ; (no carry)
	ld b, a
	ld a, [de]
	inc de
	and PP_MASK
	jr z, .next
	ld a, b
	newfarcall MoveData_GetEffect
	ld b, a
	cp EFFECT_RESET_STATS
	jr z, .found
	cp EFFECT_FORCE_SWITCH
	jr z, .found
.next
	dec c
	jr nz, .loop
	and a
	ret
.found
	scf
	ret

DEF MSIM_NEAR_WIN_LEFT EQU 255 / 13 ; (about 7.5%: what average rolls add)

MSim_SpeedTieWin:
; (AI_SimMoveChoice, before MSim_End) no move wins, and its mon ties
; the player's in Speed (the sim lets the player move first on a tie): the
; move that does the most damage counts as a win if it wins when its mon
; moves first (a coin flip in battle). Not under Trick Room.
	ld a, [wMSimBestMask]
	and a
	ret nz
	ld a, [wMSimDealtIndex]
	cp $ff
	ret z
	ld a, [wTrickRoomCount]
	and a
	ret nz
	newfarcall GetBattleSpeeds
	ld a, d
	cp h
	ret nz
	ld a, e
	cp l
	ret nz
	; the saved flags (MSim_ResetActive): it moves first
	ld hl, wMSimHitsActive + 8
	ld de, wMSimFlags
	ld c, 1
	call MSim_FromSaveBank
	ld a, [wMSimFlags]
	push af
	set MSIM_E_FASTER_F, a
	ld [wMSimFlags], a
	ld hl, wMSimFlags
	ld de, wMSimHitsActive + 8
	ld c, 1
	call MSim_ToSaveBank
	ld a, [wMSimDealtIndex]
	ld c, a
	call MSim_EvalSlot
	jr nc, .put_back
	; a win (the lowest key: after any sure one)
	xor a
	ld [wMSimBestKey], a
	ld a, [wMSimDealtIndex]
	call MSim_CandidateBit
	ld [wMSimBestMask], a
.put_back
	pop af
	ld [wMSimFlags], a
	ld hl, wMSimFlags
	ld de, wMSimHitsActive + 8
	ld c, 1
	jmp MSim_ToSaveBank

MSim_NearWin:
; (AI_SimMoveChoice, no move wins) the move that does the most damage
; counts as a win when, on the weakest rolls for it and the strongest for the
; player, the player's mon would keep at most MSIM_NEAR_WIN_LEFT of its max HP:
; on average rolls it would go down first.
	ld a, [wMSimBestMask]
	and a
	ret nz
	ld a, [wMSimDealtIndex]
	cp $ff
	ret z
	ld a, [wMSimBestDealt]
	inc a
	ret z ; (255: it already takes it: AI_SimMoveChoice .take_it)
	; the share of its max HP the player's mon has now
	ld a, [wBattleMonHP]
	ld b, a
	ld a, [wBattleMonHP + 1]
	ld c, a
	call MSim_PlayerShare
	ld b, a
	ld a, [wMSimBestDealt]
	add MSIM_NEAR_WIN_LEFT
	jr c, .near
	cp b
	ret c
.near
	ld a, [wMSimDealtIndex]
	call MSim_CandidateBit
	ld [wMSimBestMask], a
	ret

MSim_PlayerDealtShare:
; a = the share of the player's max HP the last run took off (0-255): none if
; it ends with more than it started with (it healed), and not counting the
; costs it paid itself (wMSimPlayerOwnCost).
	call MSim_PlayerHPNoCost
	ld a, [wBattleMonHP + 1]
	sub c
	ld c, a
	ld a, [wBattleMonHP]
	sbc b
	ld b, a
	jr nc, MSim_PlayerShare
	ld bc, 0
	jr MSim_PlayerShare

MSim_PlayerLeftShare:
; a = the share of its max HP the player's mon has left after the last run,
; with the costs it paid itself (wMSimPlayerOwnCost) given back.
	call MSim_PlayerHPNoCost
	jr MSim_PlayerShare

MSim_PlayerHPNoCost:
; bc = wMSimPlayerHP + wMSimPlayerOwnCost, at most its max HP.
	ld a, [wMSimPlayerHP + 1]
	ld hl, wMSimPlayerOwnCost + 1
	add [hl]
	ld c, a
	ld a, [wMSimPlayerHP]
	dec hl
	adc [hl]
	ld b, a
	ld a, [wBattleMonMaxHP + 1]
	sub c
	ld a, [wBattleMonMaxHP]
	sbc b
	ret nc
	ld a, [wBattleMonMaxHP]
	ld b, a
	ld a, [wBattleMonMaxHP + 1]
	ld c, a
	ret

MSim_PlayerShare:
	ld a, [wBattleMonMaxHP]
	ld d, a
	ld a, [wBattleMonMaxHP + 1]
	ld e, a
	; fallthrough

MSim_ShareOf::
; a = bc * 255 / de (bc <= de, de > 0), at most 255.
.scale
	ld a, d
	and a
	jr z, .scaled
	srl d
	rr e
	srl b
	rr c
	jr .scale
.scaled
	ld a, e
	and a
	jr nz, .ok
	inc e
.ok
	xor a
	ldh [hMultiplicand + 0], a
	ld a, b
	ldh [hMultiplicand + 1], a
	ld a, c
	ldh [hMultiplicand + 2], a
	ld a, 255
	ldh [hMultiplier], a
	push de
	call Multiply
	pop de
	ld a, e
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	and a
	ld a, 255
	ret nz
	ldh a, [hQuotient + 3]
	ret

MSim_SubtractEnemyHP:
; wMSimEnemyHP -= bc; carry (and 0) if that leaves nothing.
	ld hl, wMSimEnemyHP
	jr MSim_SubtractHP

MSim_SubtractPlayerHP:
; wMSimPlayerHP -= bc; carry (and 0) if that leaves nothing.
	ld hl, wMSimPlayerHP
	jr MSim_SubtractHP

MSim_SubtractCost:
; MSim_SubtractHP for a cost a side pays itself (Life Orb, recoil): it adds up
; in wMSimEnemyOwnCost (hl = wMSimEnemyHP) or wMSimPlayerOwnCost, which the
; picks don't count as damage done (MSim_CandidateTakenShare,
; MSim_PlayerDealtShare, MSim_PlayerLeftShare).
	push hl
	ld a, l
	cp LOW(wMSimEnemyHP)
	ld hl, wMSimEnemyOwnCost + 1
	jr z, .add
	ld hl, wMSimPlayerOwnCost + 1
.add
	ld a, [hl]
	add c
	ld [hld], a
	ld a, [hl]
	adc b
	ld [hl], a
	pop hl
	; fallthrough

MSim_SubtractHP:
; [hl] (big-endian) -= bc; carry (and 0) if that leaves nothing.
	inc hl
	ld a, [hl]
	sub c
	ld [hld], a
	ld a, [hl]
	sbc b
	ld [hli], a
	jr c, .zero
	or [hl]
	jr z, .zero
	and a
	ret
.zero
	xor a
	ld [hld], a
	ld [hl], a
	scf
	ret

MSim_SetupActive:
; Simulate the mon that's out, as it is now.
	call MSim_SetActiveHP
	jmp MSim_ComputeDamages

MSim_SetActiveHP:
	; the mon that's out didn't just come in: no Speed Boost skip
	ld hl, wMSimFlags5
	res MSIM_E_SB_SKIP_F, [hl]
	ld a, [wEnemyMonHP]
	ld [wMSimEnemyHP], a
	ld a, [wEnemyMonHP + 1]
	ld [wMSimEnemyHP + 1], a
	ld a, [wBattleMonHP]
	ld [wMSimPlayerHP], a
	ld a, [wBattleMonHP + 1]
	ld [wMSimPlayerHP + 1], a
	jmp MSim_NoOwnCost

MSim_LoadCandidate:
; b = OT party index. Load that mon into the wEnemyMon battle struct (and
; wEnemyStats) as it would be right after switching in, its entry ability
; included (MSim_EntryEffects), and set wMSimEnemyHP to its HP.
	push bc
	call MSim_RestoreField ; (the last candidate's entry ability is gone)
	pop bc
	ld a, b
	ld hl, wOTPartyMon1Species
	call GetPartyLocation
	push hl
	ld de, wEnemyMonSpecies
	ld bc, MON_MOVES + NUM_MOVES ; species, item, moves
	call CopyBytes
	pop hl
	push hl
	ld bc, MON_DVS
	add hl, bc
	ld de, wEnemyMonDVs
	ld bc, 2 + NUM_MOVES ; DVs, PP
	call CopyBytes
	pop hl
	push hl
	ld bc, MON_HIDDEN_POWER
	add hl, bc
	ld a, [hl]
	ld [wEnemyMonHiddenPowerType], a

	; Trainer mons battle at max happiness (see core.asm).
	ld a, $ff
	ld [wEnemyMonHappiness], a

	pop hl
	push hl
	ld bc, MON_LEVEL
	add hl, bc
	ld a, [hl]
	ld [wEnemyMonLevel], a
	pop hl
	push hl
	ld bc, MON_STATUS
	add hl, bc
	ld de, wEnemyMonStatus
	ld bc, 2 + 2 + 2 + NUM_BATTLE_STATS * 2 ; status, HP, max HP, stats
	call CopyBytes
	pop hl
	ld bc, MON_ATK
	add hl, bc
	ld de, wEnemyStats
	ld bc, NUM_BATTLE_STATS * 2
	call CopyBytes

	; types
	ld a, [wEnemyMonSpecies]
	ld de, BaseData + BASE_TYPES
	ld bc, BASE_DATA_SIZE
	call GetSpeciesTableEntry
	ld a, BANK(BaseData)
	call GetFarWord
	ld a, l
	ld [wEnemyMonType1], a
	ld a, h
	ld [wEnemyMonType2], a

	; switching in resets stat stages and substatus
	ld hl, wEnemyStatLevels
	ld a, BASE_STAT_LEVEL
	ld bc, MSIM_SAVED_LEVELS_LENGTH
	call ByteFill
	ld a, [wAIBatonPass]
	and a
	jr z, .no_pass
	; (Baton Pass: it gets the stat stages and substatus of the mon that's out,
	; and its Taunt, but for what ResetBatonPassStatus clears)
	ld hl, wMSimSavedLevels
	ld de, wEnemyStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_FromSaveBank
	ld hl, wMSimSavedSubStatus
	ld de, wEnemySubStatus1
	ld c, MSIM_SAVED_SUBSTATUS_LENGTH
	call MSim_FromSaveBank
	ld hl, wEnemySubStatus1
	res SUBSTATUS_NIGHTMARE, [hl]
	res SUBSTATUS_IN_LOVE, [hl]
	ld hl, wEnemySubStatus5
	res SUBSTATUS_TRANSFORMED, [hl]
	res SUBSTATUS_ENCORED, [hl]
	xor a
	ld [wEnemyDisabledMove], a
	jr .got_substatus
.no_pass
	; (nor is it Taunted or Disabled)
	ld hl, wEnemySubStatus1
	xor a
	ld [wEnemyTauntCount], a
	ld bc, MSIM_SAVED_SUBSTATUS_LENGTH
	call ByteFill
.got_substatus
	; (a switch ends both sides' traps)
	xor a
	ld [wPlayerWrapCount], a
	ld [wEnemyWrapCount], a

	; its entry ability (first: Neutralizing Gas can switch off Hazard Guard)
	ld a, [wBattleWeather]
	ld [wMSimWeatherBefore], a
	newfarcall MSim_EntryEffects ; engine/abilities/entry_sim.asm

	; Sticky Web: -1 Speed (as for Spikes: not if it's immune to hazards)
	ld a, [wEnemyScreens]
	bit SCREENS_STICKY_WEB, a
	jr z, .stats
	call MSim_HazardImmune
	jr c, .stats
	call MSim_Grounded
	jr nc, .stats
	; Contrary raises it; Resilience stops it
	ld a, [wEnemyMonSpecies]
	newfarcall IsContrarySpecies
	jr nc, .web_lowers
	ld hl, wEnemySpdLevel
	ld a, [hl]
	cp MAX_STAT_LEVEL
	jr nc, .stats
	inc [hl]
	jr .stats
.web_lowers
	; Mist stops it (D12)
	ld a, [wEnemyScreens]
	bit SCREENS_MIST, a
	jr nz, .stats
	ld a, [wEnemyMonSpecies]
	ld hl, ResiliencePokemon_AI
	ld d, BANK(ResiliencePokemon_AI)
	call MSim_IsInFarAbilityList
	jr c, .stats
	ld hl, wEnemySpdLevel
	dec [hl]
	jr nz, .stats
	inc [hl]
.stats
	call MSim_ToxicSpikes
	ld a, 1
	ldh [hBattleTurn], a
	callfar CalcEnemyStats

	ld a, [wEnemyMonHP]
	ld [wMSimEnemyHP], a
	ld a, [wEnemyMonHP + 1]
	ld [wMSimEnemyHP + 1], a
	ret

MSim_HazardImmune:
; Carry if the loaded mon ignores entry hazards: Ultimate, Hazard Guard, Spin
; Guard (it clears them as it comes in) or Heavy Boots.
	ld a, [wEnemyMonSpecies]
	call IsUltimateSpecies
	ret c
	ld hl, HazardGuardMons
	ld d, BANK(HazardGuardMons)
	call MSim_IsInFarAbilityList
	ret c
	ld a, [wEnemyMonSpecies]
	ld hl, SpinGuardPokemon
	ld d, BANK(SpinGuardPokemon)
	call MSim_IsInFarAbilityList
	ret c
	ld a, [wEnemyMonItem]
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_HEAVY_BOOTS
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

MSim_Grounded:
; Carry if the loaded mon touches the ground: not Flying-type, no Levitate.
	ld a, [wEnemyMonType1]
	cp FLYING
	jr z, .no
	ld a, [wEnemyMonType2]
	cp FLYING
	jr z, .no
	ld a, [wEnemyMonSpecies]
	ld hl, LevitatePokemon
	call IsInAbilityList
	ccf
	ret
.no
	and a
	ret

MSim_ToxicSpikes:
; Toxic Spikes poison the loaded mon as it comes in (as SpikesDamage): not
; when it ignores hazards, doesn't touch the ground, is a Poison (it absorbs
; them) or Steel type, has a status, Safeguard (Sanctuary), Leaf Guard in the
; sun, Serenity or Immunity.
	ld a, [wEnemyScreens]
	bit SCREENS_TOXIC_SPIKES, a
	ret z
	call MSim_HazardImmune
	ret c
	call MSim_Grounded
	ret nc
	ld a, [wEnemyMonType1]
	call .immune_type
	ret z
	ld a, [wEnemyMonType2]
	call .immune_type
	ret z
	ld a, [wEnemyMonStatus]
	and a
	ret nz
	ld a, [wEnemyScreens]
	bit SCREENS_SAFEGUARD, a
	ret nz
	ld a, 1
	ldh [hBattleTurn], a
	newfarcall UserHasLeafGuardInSun
	ret c
	newfarcall UserHasSerenity
	ret c
	newfarcall UserHasImmunity
	ret c
	ld hl, wEnemyMonStatus
	set PSN, [hl]
	ret

.immune_type
; z if type a is Poison or Steel
	cp POISON
	ret z
	cp STEEL
	ret

MSim_HazardDamage:
; Return bc = the damage the loaded mon takes from Spikes and Stealth Rock as
; it switches in, by SpikesDamage's rules.
	ld bc, 0
	ld a, [wEnemyScreens]
	and (1 << SCREENS_SPIKES) | (1 << SCREENS_STEALTH_ROCK)
	ret z
	call MSim_HazardImmune
	ld bc, 0
	ret c

	; Spikes: 1/8; not Flying types or SpikesImmunePokemon
	ld a, [wEnemyScreens]
	bit SCREENS_SPIKES, a
	jr z, .stealth_rock
	ld a, [wEnemyMonType1]
	cp FLYING
	jr z, .stealth_rock
	ld a, [wEnemyMonType2]
	cp FLYING
	jr z, .stealth_rock
	ld a, [wEnemyMonSpecies]
	ld hl, SpikesImmunePokemon
	ld d, BANK(SpikesImmunePokemon)
	call MSim_IsInFarList
	jr c, .stealth_rock
	ld a, 3
	call MSim_MaxHPShare
	ld b, d
	ld c, e

.stealth_rock
	ld a, [wEnemyScreens]
	bit SCREENS_STEALTH_ROCK, a
	ret z
	push bc
	ld a, [wEnemyMonSpecies]
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	pop bc
	ret c
	push bc
	call SetEnemyTurn
	callfar CheckStealthRockTypeMatchup ; (the enemy's types, by hBattleTurn)
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	ld a, 2 ; super effective: 1/4
	jr nc, .got_share
	ld a, [wTypeMatchup]
	cp EFFECTIVE - 1
	ld a, 3 ; neutral: 1/8
	jr nc, .got_share
	ld a, 4 ; resisted: 1/16
.got_share
	call MSim_MaxHPShare
	pop bc
	ld a, c
	add e
	ld c, a
	ld a, b
	adc d
	ld b, a
	ret

MSim_MaxHPShare:
; de = the loaded mon's max HP >> a (at least 1). Preserves bc.
	push bc
	ld b, a
	ld a, [wEnemyMonMaxHP]
	ld d, a
	ld a, [wEnemyMonMaxHP + 1]
	ld e, a
.loop
	srl d
	rr e
	dec b
	jr nz, .loop
	pop bc
	ld a, d
	or e
	ret nz
	inc e
	ret

MSim_IsInFarAbilityList:
; MSim_IsInFarList for a species list of an ability: never while Neutralizing
; Gas suppresses that mon's ability. Preserves d.
	call IsSpeciesSuppressed
	ccf
	ret nc
	; fallthrough

MSim_IsInFarList:
; Carry if species a is in the dw species list at d:hl. Preserves d.
	jmp IsInFarSpeciesList

MSim_ComputeDamages:
; MSim_ComputeHits, then the per-side state for a new run (MSim_SetupSides).
	call MSim_ComputeHits
	jmp MSim_SetupSides

DEF MSIM_HITS_CACHE_SIZE EQU 8 + 1 + 4 + 4 + 9 + 8 + 2
DEF MSIM_HITS_ACTIVE_SLOT EQU PARTY_LENGTH ; (the mon that's out: MSim_ResetActive, AI_MatchupSwitch)
	assert wMSimHitsActive - wMSimHitsCache == MSIM_HITS_CACHE_SIZE * MSIM_HITS_ACTIVE_SLOT
	assert wMSimPlayerPrioDmg + 2 - wMSimEnemyDmg == 8
	assert wMSimPlayerHBDmg + 2 - wMSimEnemyHBDmg == 4
	assert wMSimPlayerGWDmg + 2 - wMSimEnemyGWDmg == 4
	assert wMSimContact + 8 - wMSimPunish == 9
	assert wMSimFreePlayer + 3 - wMSimKnock == 8
	assert wMSimRecoil + 1 - wMSimDrainRates == 2

MSim_HitsCacheRanges:
; what MSim_ComputeHits fills: address, length (MSIM_HITS_CACHE_SIZE in all)
	dw wMSimEnemyDmg ; .. wMSimPlayerPrioDmg
	db 8
	dw wMSimFlags
	db 1
	dw wMSimEnemyHBDmg ; and wMSimPlayerHBDmg
	db 4
	dw wMSimEnemyGWDmg ; and wMSimPlayerGWDmg
	db 4
	dw wMSimPunish ; and wMSimContact
	db 9
	dw wMSimKnock ; .. wMSimFreePlayer
	db 8
	dw wMSimDrainRates ; and wMSimRecoil
	db 2
	dw 0

MSim_CandidateDamages:
; (MSim_TryCandidate) MSim_ComputeDamages for OT party mon wMSimCandIndex,
; with the hits worked out the first time it was played out since the last
; MSim_SaveField (they're the same: same player's mon and field).
	ld a, [wMSimHitsOff]
	and a
	jr nz, MSim_ComputeDamages ; (MSim_IsOnlyAnswer: another player's mon)
	ld a, [wMSimCandIndex]
	call MSim_CandidateBit
	ld hl, wMSimHitsCached
	and [hl]
	jr z, .compute
	ld a, [wMSimCandIndex]
	call MSim_HitsLoad
	jmp MSim_SetupSides

.compute
	call MSim_ComputeHits
	ld a, [wMSimCandIndex]
	call MSim_HitsStore
	ld a, [wMSimCandIndex]
	call MSim_CandidateBit
	ld hl, wMSimHitsCached
	or [hl]
	ld [hl], a
	jmp MSim_SetupSides

MSim_SetupActiveCached:
; (AI_MatchupSwitch) MSim_SetupActive, with the hits AI_SimMoveChoice worked
; out for the mon that's out earlier this turn (wMSimActiveCached; nothing
; happens between AIChooseMove and AI_PlanSwitch).
	ld hl, wMSimActiveCached
	ld a, [hl]
	ld [hl], 0
	and a
	jmp z, MSim_SetupActive
	call MSim_SetActiveHP
	ld a, MSIM_HITS_ACTIVE_SLOT
	call MSim_HitsLoad
	jmp MSim_SetupSides

MSim_HitsLoad:
; Put back the hits kept in wMSimHitsCache slot a (MSim_HitsStore).
	call MSim_HitsCacheEntry
	ld h, d
	ld l, e
	ld de, MSim_HitsCacheRanges
.load
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	ld b, a
	inc de
	or c
	jr z, .loaded
	ld a, [de]
	inc de
	push de
	ld d, b
	ld e, c
	ld c, a
	call MSim_FromSaveBank
	pop de
	jr .load
.loaded
	xor a
	ld [wCriticalHit], a
	ret

MSim_HitsStore:
; Keep what MSim_ComputeHits filled in wMSimHitsCache slot a.
	call MSim_HitsCacheEntry
	ld hl, MSim_HitsCacheRanges
.store
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	ret z
	ld a, [hli]
	push hl
	ld h, b
	ld l, c
	ld c, a
	call MSim_ToSaveBank
	pop hl
	jr .store

MSim_CandidateBit:
; a = party index (0-5): a = 1 << a.
	ld b, a
	inc b
	ld a, $80
.loop
	rlca
	dec b
	jr nz, .loop
	ret

MSim_HitsCacheEntry:
; a = slot (an OT party index, or MSIM_HITS_ACTIVE_SLOT): de = its
; wMSimHitsCache entry.
	ld hl, wMSimHitsCache
	ld bc, MSIM_HITS_CACHE_SIZE
	call AddNTimes
	ld d, h
	ld e, l
	ret

MSim_ComputeHits:
; Fill wMSimEnemyDmg / wMSimEnemyPrioDmg (lowest roll) and wMSimPlayerDmg /
; wMSimPlayerPrioDmg (highest roll) for the loaded enemy mon vs the player's
; mon, the priority flags, and who is faster.
	xor a
	ld [wCriticalHit], a
	newfarcall MSim_ComputeFreeHits ; (its own bank: engine/battle/ai/matchup_far.asm)
	call MSim_ComputeEnemyHits
	call MSim_ComputePlayerHits
	; fallthrough

MSim_ComputeSpeed:
	ld hl, wMSimFlags
	res MSIM_E_FASTER_F, [hl]
	farcall DoesAIOutSpeedPlayer
	ret nc
	ld hl, wMSimFlags
	set MSIM_E_FASTER_F, [hl]
	ret

MSim_ComputeEnemyHits::
; The enemy's side of MSim_ComputeHits: its best hits, priority and drain.
	xor a ; MSIM_SIDE_ENEMY
	farjp MSim_MemoHits ; engine/battle/ai/hits_memo.asm

MSim_WorkOutEnemyHits::
	xor a
	ld hl, wMSimEnemyDmg
	ld bc, 4 ; and wMSimEnemyPrioDmg
	call ByteFill
	xor a
	ld [wMSimEnemyGWDmg], a
	ld [wMSimEnemyGWDmg + 1], a
	ld [wMSimEnemyHBDmg], a
	ld [wMSimEnemyHBDmg + 1], a
	ld hl, wMSimFlags
	res MSIM_E_BEST_PRIO_F, [hl]
	res MSIM_E_BEST_DRAIN_F, [hl]
	ld hl, wMSimDrainRates
	res MSIM_E_DRAIN_KISS_F, [hl]
	ld hl, wMSimRecoil
	res MSIM_E_RECOIL_F, [hl]
	res MSIM_E_TRAPS_F, [hl]
	ld e, 0
	call MSim_ResetPunish

	; enemy moves
	ld de, wEnemyMonMoves
	ld hl, wEnemyMonPP
	ld b, NUM_MOVES
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .enemy_loop
	; locked into one move (choice item or Encore)
	ld a, [wCurEnemyMoveNum]
	ld c, a
	ld a, e
	add c
	ld e, a
	adc d
	sub e
	ld d, a
	ld a, l
	add c
	ld l, a
	adc h
	sub l
	ld h, a
	ld b, 1
.enemy_loop
	ld a, [de]
	and a
	jr z, .done
	push bc
	push de
	push hl
	ld b, a
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, .enemy_next
	ld a, [hl]
	and PP_MASK
	call nz, MSim_EnemyMoveDamage
.enemy_next
	pop hl
	pop de
	pop bc
	inc de
	inc hl
	dec b
	jr nz, .enemy_loop

.done
	; no usable move: Struggle
	ld hl, wEnemyMonPP
	ld de, wEnemyMonMoves
	ld a, [wEnemyDisabledMove]
	ld c, a
	call MSim_NoUsableMove
	call c, MSim_EnemyMoveDamage
	; infatuated: it only gets to attack half the time
	ld a, [wEnemySubStatus1]
	bit SUBSTATUS_IN_LOVE, a
	ret z
	ld hl, wMSimEnemyHBDmg
	call MSim_HalveHits.word
	ld hl, wMSimEnemyGWDmg
	call MSim_HalveHits.word
	ld hl, wMSimEnemyDmg
	jmp MSim_HalveHits

MSim_ComputePlayerHits::
; The player's side of MSim_ComputeHits.
	ld a, MSIM_SIDE_PLAYER
	farjp MSim_MemoHits

MSim_WorkOutPlayerHits::
	xor a
	ld hl, wMSimPlayerDmg
	ld bc, 4 ; and wMSimPlayerPrioDmg
	call ByteFill
	xor a
	ld [wMSimPlayerGWDmg], a
	ld [wMSimPlayerGWDmg + 1], a
	ld [wMSimPlayerHBDmg], a
	ld [wMSimPlayerHBDmg + 1], a
	ld hl, wMSimFlags
	res MSIM_P_BEST_PRIO_F, [hl]
	res MSIM_P_BEST_DRAIN_F, [hl]
	ld hl, wMSimDrainRates
	res MSIM_P_DRAIN_KISS_F, [hl]
	res MSIM_P_COUNTER_F, [hl]
	res MSIM_P_MIRROR_COAT_F, [hl]
	ld hl, wMSimRecoil
	res MSIM_P_RECOIL_F, [hl]
	res MSIM_P_TRAPS_F, [hl]
	ld e, 1
	call MSim_ResetPunish

	; player moves
	ld de, wBattleMonMoves
	ld hl, wBattleMonPP
	ld b, NUM_MOVES
	; locked into one move: Choice item / Encore, or a rampage (Outrage,
	; Thrash), a charged move or Rollout in progress
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr nz, .player_locked
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_CHARGED
	jr nz, .player_locked
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_ROLLOUT, a
	jr z, .player_loop
.player_locked
	ld a, [wCurMoveNum]
	ld c, a
	ld a, e
	add c
	ld e, a
	adc d
	sub e
	ld d, a
	ld a, l
	add c
	ld l, a
	adc h
	sub l
	ld h, a
	ld b, 1
.player_loop
	ld a, [de]
	and a
	jr z, .done
	push bc
	push de
	push hl
	ld b, a
	ld a, [wDisabledMove]
	cp b
	jr z, .player_next
	ld a, [hl]
	and PP_MASK
	call nz, MSim_PlayerMoveDamage
.player_next
	pop hl
	pop de
	pop bc
	inc de
	inc hl
	dec b
	jr nz, .player_loop

.done
	; no usable move: Struggle
	ld hl, wBattleMonPP
	ld de, wBattleMonMoves
	ld a, [wDisabledMove]
	ld c, a
	call MSim_NoUsableMove
	call c, MSim_PlayerMoveDamage
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_IN_LOVE, a
	ret z
	ld hl, wMSimPlayerHBDmg
	call MSim_HalveHits.word
	ld hl, wMSimPlayerGWDmg
	call MSim_HalveHits.word
	ld hl, wMSimPlayerDmg
	jr MSim_HalveHits

MSim_NoUsableMove:
; hl = PP, de = moves, c = Disabled move: carry and b = STRUGGLE if none is
; usable.
	ld b, NUM_MOVES
.loop
	ld a, [de]
	and a
	jr z, .none
	cp c
	jr z, .next
	ld a, [hl]
	and PP_MASK
	ret nz
.next
	inc de
	inc hl
	dec b
	jr nz, .loop
.none
	ld hl, STRUGGLE
	call GetMoveIDFromIndex
	ld b, a
	scf
	ret

MSim_HalveHits:
; Halve the side's best hit and best priority hit at hl.
	call .word
.word
	srl [hl]
	inc hl
	rr [hl]
	inc hl
	ret

MSim_EnemyMoveDamage:
; b = move. Work out its damage (lowest roll) and keep the best values.
	push bc
	ld a, b
	ld de, wEnemyMoveStruct
	call MSim_LoadMove
	pop bc
	ret z
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld e, a
	ld a, [wBattleMonStatus]
	call MSim_CheckDrain
	jmp z, .dud ; Dream Eater on an awake target
	push bc
	ld a, 1
	ldh [hBattleTurn], a
	newfarcall MSim_SureCrit
	farcall AIDamageCalc ; (hBattleTurn = 1; handles fixed-damage moves)
	newfarcall MSim_TwoTurnDamage
	pop bc
	push bc
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	pop bc
	ret c
	push bc
	ld a, [wMSimFlags]
	bit MSIM_DMG_CONSTANT_F, a
	call z, MSim_LowestRoll
	pop bc
	; priority? (carry if above normal)
	farcall GetEnemyMovePriority_Far
	ld a, [wMSimT1Kind]
	cp MSIM_T1_CAPTURE
	jr z, .capture
	; Gale Wings only works at full HP: MSim_ChooseActions adds it per turn
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld c, a
	ld a, [wEnemyMonSpecies]
	ld d, a
	ld e, 1 ; enemy
	ld hl, wMSimEnemyGWDmg
	ld a, MSIM_C_E_GW
	ld [wMSimSide], a
	call MSim_GaleWingsHit
	; a recharge move (Hyper Beam) is kept apart: MSim_ChooseActions uses it
	; only when it pays for the turn it then loses
	ld a, [wEnemyMonSpecies]
	ld e, a
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	call MSim_MoveRecharges
	ld hl, wMSimEnemyHBDmg
	ld a, MSIM_C_E_HB
	ld [wMSimSide], a
	jmp c, MSim_KeepBiggerHit
	ld a, BASE_PRIORITY
	cp b
	ld hl, wMSimEnemyDmg
	lb bc, MSIM_E_BEST_PRIO_F, MSIM_E_BEST_DRAIN_F
	jmp MSim_KeepBest
.capture
	; (AI_SimMoveChoice) this move's damage and priority for the first turn
	; (Gale Wings included: that's the mon's HP now)
	push bc
	ld e, 0
	call MSim_MoveContactHits
	ld [wMSimHitContact + MSIM_HC_T1], a
	pop bc
	ld a, BASE_PRIORITY
	cp b
	ld a, MSIM_T1_DAMAGE
	jr nc, .no_prio
	ld a, MSIM_T1_DAMAGE | 1 << MSIM_T1_PRIO_F
.no_prio
	ld [wMSimT1Kind], a
	ld a, [wCurDamage]
	ld [wMSimT1Dmg], a
	ld a, [wCurDamage + 1]
	ld [wMSimT1Dmg + 1], a
	; A forced drain move may differ from the side's strongest move.
	ld a, [wMSimFlags3]
	bit MSIM_MOVE_DRAINS_F, a
	ld a, NO_MOVE
	jr z, .save_drain_move
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
.save_drain_move
	ld [wMSimT1Effect], a
	; a recoil move
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	call MSim_IsRecoilEffect
	ld hl, wMSimRecoil
	res MSIM_T1_RECOIL_F, [hl]
	jr nc, .t1_no_recoil
	set MSIM_T1_RECOIL_F, [hl]
.t1_no_recoil
	ld hl, wMSimChoice
	res MSIM_SWIPE_T1, [hl]
	res MSIM_T1_SPECIAL_F, [hl]
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_FALSE_SWIPE
	jr nz, .t1_no_swipe
	set MSIM_SWIPE_T1, [hl]
.t1_no_swipe
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	cp SPECIAL
	jr c, .t1_physical
	set MSIM_T1_SPECIAL_F, [hl]
.t1_physical
	; a recharge move: the enemy loses its second turn
	ld a, [wEnemyMonSpecies]
	ld e, a
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	call MSim_MoveRecharges
	ld hl, wMSimRecharge
	res MSIM_T1_RECHARGE_F, [hl]
	ret nc
	set MSIM_T1_RECHARGE_F, [hl]
	ret
.dud
	; it fails, but at its priority: kept as a 0 hit, so a side with no other
	; attack moves by it (a Sucker Punch against it, F91)
	ld a, [wMSimT1Kind]
	cp MSIM_T1_CAPTURE
	ret z
	farcall GetEnemyMovePriority_Far
	ld hl, wMSimEnemyDmg
	ld de, MSIM_E_BEST_PRIO_F << 8 | MSIM_E_BEST_DRAIN_F
	jmp MSim_KeepDud
.none
	ret

MSim_PlayerMoveDamage:
; b = move. Work out its damage (highest roll) and keep the best values.
	push bc
	ld a, b
	ld de, wPlayerMoveStruct
	call MSim_LoadMove
	pop bc
	ret z
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	ld hl, wMSimDrainRates
	cp EFFECT_COUNTER
	jr nz, .not_counter
	set MSIM_P_COUNTER_F, [hl]
	ret
.not_counter
	cp EFFECT_MIRROR_COAT
	jr nz, .not_mirror_coat
	set MSIM_P_MIRROR_COAT_F, [hl]
	ret
.not_mirror_coat
	ld e, a
	ld a, [wEnemyMonStatus]
	call MSim_CheckDrain
	jr z, .dud ; Dream Eater on an awake target
	push bc
	xor a
	ldh [hBattleTurn], a
	newfarcall MSim_SureCrit
	farcall AIPlayerDamageCalc
	; 2-5 hits: it counts 2, but the player's average 3
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_MULTI_HIT
	ld hl, wCurDamage
	ld de, 3 << 8 | 2
	call z, MSim_ScaleWord
	newfarcall MSim_TwoTurnDamage
	pop bc
	push bc
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsEnemyImmuneByAbility
	pop bc
	ret c
	farcall GetPlayerMovePriority_Far
	; Gale Wings only works at full HP: MSim_ChooseActions adds it per turn
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	ld c, a
	ld a, [wBattleMonSpecies]
	ld d, a
	ld e, 0 ; player
	ld hl, wMSimPlayerGWDmg
	ld a, MSIM_C_P_GW
	ld [wMSimSide], a
	call MSim_GaleWingsHit
	ld a, [wBattleMonSpecies]
	ld e, a
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	call MSim_MoveRecharges
	ld hl, wMSimPlayerHBDmg
	ld a, MSIM_C_P_HB
	ld [wMSimSide], a
	jr c, MSim_KeepBiggerHit
	ld a, BASE_PRIORITY
	cp b
	ld hl, wMSimPlayerDmg
	lb bc, MSIM_P_BEST_PRIO_F, MSIM_P_BEST_DRAIN_F
	jmp MSim_KeepBest
.dud
	; (as the enemy's)
	farcall GetPlayerMovePriority_Far
	ld hl, wMSimPlayerDmg
	ld de, MSIM_P_BEST_PRIO_F << 8 | MSIM_P_BEST_DRAIN_F
	; fallthrough

MSim_KeepDud:
; b = a failing move's priority, hl = the side's best damage, de = its flags
; (as MSim_KeepBest's bc): keep it as a 0 hit.
	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ld a, BASE_PRIORITY
	cp b
	ld b, d
	ld c, e
	jmp MSim_KeepBest

MSim_MoveRecharges:
; a = a move's effect, e = its user's species. Carry if the user must
; recharge after it (Hyper Beam, Giga Impact; not with Overdrive, unless
; Neutralizing Gas suppresses it). Preserves bc.
	cp EFFECT_HYPER_BEAM
	jr nz, .no
	push bc
	ld a, e
	ld hl, OverdrivePokemon_AI
	ld d, BANK(OverdrivePokemon_AI)
	call MSim_IsInFarAbilityList
	pop bc
	ccf
	ret
.no
	and a
	ret

MSim_KeepBiggerHit:
; Keep the bigger of the word at hl (big-endian) and wCurDamage.
	ld a, [wCurDamage]
	ld d, a
	ld a, [wCurDamage + 1]
	ld e, a
	ld a, [hli]
	cp d
	jr c, .new
	ret nz
	ld a, [hl]
	cp e
	ret nc
.new
	ld [hl], e
	dec hl
	ld [hl], d
	ld a, [wMSimSide] ; (the kind: the caller set it)
	jmp MSim_StoreKindContact

MSim_GaleWingsHit:
; b = the priority of move c used by species d on side e; hl = that side's
; Gale Wings hit. If Gale Wings gives the move priority at full HP, take its
; +1 back out of b (the mon's HP changes during a run) and keep the biggest
; such hit (wCurDamage) at hl.
	push bc
	newfarcall GaleWingsSimCheck_Far ; engine/abilities/gale_wings.asm
	pop bc
	ret nc
	; a = 1 if b counted it (the mon is at full HP now)
	ld c, a
	ld a, b
	sub c
	ld b, a
	ld a, [wCurDamage]
	cp [hl]
	ret c
	jr nz, .bigger
	inc hl
	ld a, [wCurDamage + 1]
	cp [hl]
	dec hl
	ret c
.bigger
	ld a, [wCurDamage]
	ld [hli], a
	ld a, [wCurDamage + 1]
	ld [hl], a
	ld a, [wMSimSide] ; (the kind: the caller set it)
	jmp MSim_StoreKindContact

MSim_EnemyGaleWingsTurn:
; Carry if the enemy's mon has a Gale Wings hit and is at full HP this turn.
; Preserves bc, de and hl.
	push hl
	push de
	push bc
	ld hl, wMSimEnemyGWDmg
	ld de, wMSimEnemyHP
	ld bc, wEnemyMonMaxHP
	jr MSim_GaleWingsTurn

MSim_PlayerGaleWingsTurn:
; The same for the player's mon.
	push hl
	push de
	push bc
	ld hl, wMSimPlayerGWDmg
	ld de, wMSimPlayerHP
	ld bc, wBattleMonMaxHP
	; fallthrough

MSim_GaleWingsTurn:
; (with hl, de and bc pushed) Carry if the word at hl isn't 0 and the HP at
; de equals the max HP at bc.
	ld a, [hli]
	or [hl]
	jr z, .done ; (no carry)
	ld a, [de]
	ld h, a
	ld a, [bc]
	cp h
	jr nz, .no
	inc de
	inc bc
	ld a, [de]
	ld h, a
	ld a, [bc]
	cp h
	jr nz, .no
	scf
	jr .done
.no
	and a
.done
	pop bc
	pop de
	pop hl
	ret

MSim_KeepBest:
; wCurDamage is a move's damage; carry if it has priority. hl = the side's
; best damage (followed by its best priority damage); b = that side's
; "best move has priority" flag, c = its "best move drains" flag. Keep the
; biggest of each.
	push af
	ld a, c
	ld [wMSimSide], a
	ld a, [wCurDamage]
	ld d, a
	ld a, [wCurDamage + 1]
	ld e, a
	; best damage: bigger, or equal with priority
	ld a, [hli]
	ld c, [hl]
	dec hl
	cp d
	jr c, .new_best
	jr nz, .check_prio
	ld a, c
	cp e
	jr c, .new_best
	jr nz, .check_prio
	pop af
	push af
	jr nc, .check_prio
.new_best
	ld a, d
	ld [hli], a
	ld a, e
	ld [hld], a
	pop af
	push af
	push hl
	ld hl, wMSimFlags
	ld a, b
	call MSim_SetFlagCarry
	ld a, [wMSimFlags3]
	bit MSIM_MOVE_DRAINS_F, a
	scf
	jr nz, .drains
	ccf
.drains
	ld a, [wMSimSide]
	call MSim_SetFlagCarry
	; Keep Drain Kiss's 3/4 rate with the chosen best hit on either side.
	ld a, [wMSimSide]
	cp MSIM_E_BEST_DRAIN_F
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	jr z, .got_drain_move
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
.got_drain_move
	cpmove DRAIN_KISS
	scf
	jr z, .set_drain_rate
	ccf
.set_drain_rate
	ld hl, wMSimDrainRates
	ld a, [wMSimSide]
	call MSim_SetFlagCarry
	newfarcall MSim_StoreBestCategory
	ld a, [wMSimSide]
	cp MSIM_E_BEST_DRAIN_F
	ld a, MSIM_C_E_BEST
	jr z, .best_kind
	ld a, MSIM_C_P_BEST
.best_kind
	call MSim_StoreKindContact
	call MSim_StoreBestRecoil
	call MSim_StoreBestTraps
	pop hl
.check_prio
	pop af
	ret nc
	inc hl
	inc hl
	ld a, [hli]
	ld c, [hl]
	dec hl
	cp d
	jr c, .new_prio
	ret nz
	ld a, c
	cp e
	ret nc
.new_prio
	ld a, d
	ld [hli], a
	ld [hl], e
	ld a, [wMSimSide]
	cp MSIM_E_BEST_DRAIN_F
	ld a, MSIM_C_E_PRIO
	jmp z, MSim_StoreKindContact
	ld a, MSIM_C_P_PRIO
	jmp MSim_StoreKindContact

MSim_ResetPunish:
; e = 0: the enemy's mon attacks / 1: the player's. Store the number of
; punishers (Rocky Helmet, Rough Skin) its contact hits run into (0 with Magic
; Guard) in wMSimPunish, and forget how many of its hits make contact. Keeps all.
	push af
	push bc
	push de
	push hl
	push de
	newfarcall AI_ContactPunishCount ; engine/battle/ai/contact_recoil.asm
	pop de
	ld b, a
	ld hl, wMSimPunish
	ld a, e
	and a
	ld a, [hl]
	jr nz, .player
	and $f0
	or b
	ld [hl], a
	ld hl, wMSimKnock
	res MSIM_K_E_PENDING, [hl]
	res MSIM_K_E_HELM, [hl]
	ld hl, wMSimChoice
	res MSIM_CH_E, [hl]
	res MSIM_SWIPE_E, [hl]
	ld hl, wMSimContact
	jr .clear
.player
	and $0f
	swap b
	or b
	ld [hl], a
	ld hl, wMSimKnock
	res MSIM_K_P_PENDING, [hl]
	res MSIM_K_P_HELM, [hl]
	ld hl, wMSimChoice
	res MSIM_CH_P, [hl]
	res MSIM_SWIPE_P, [hl]
	ld hl, wMSimContact + 4
.clear
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	pop hl
	pop de
	pop bc
	pop af
	ret

MSim_MoveContactHits:
; e = 0: the enemy's move struct, 1: the player's. a = its hits as its user
; pays for them: the low nibble how many make contact (0 if it doesn't; Rocky
; Helmet, Rough Skin), bits 4-6 how many more than one cost a Life Orb, bit 7
; set for the player's Multi Hit move (its damage counts 3 hits, else 2:
; MSim_*MultiHit; Sucker Punch: bit 7 alone), bit 3 (MSIM_HC_FANG_F) set for Super Fang (its hit is half
; the target's HP when it lands: MSim_FangHit). Hits paid for: 1, or 2 for a
; two-hit move, or for Multi Hit the worst case for the one who pays (the
; enemy's moves 5, the player's 2). Clobbers bc, de, hl.
	ld a, e
	and a
	jr nz, .player
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld c, a
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	ld d, 5
	ld hl, wEnemyMoveStruct + MOVE_EFFECT
	jr .check
.player
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	ld c, a
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	ld d, 2
	ld hl, wPlayerMoveStruct + MOVE_EFFECT
.check
	push de
	push hl
	newfarcall ContactMoveCheck ; engine/battle/contact_recoil.asm
	pop hl
	pop de
	ld e, 0
	jr nc, .got_contact
	ld e, $ff ; (contact: all its hits)
.got_contact
	ld a, [hl]
	cp EFFECT_MULTI_HIT
	jr z, .multi
	ld d, 2
	cp EFFECT_POISON_MULTI_HIT
	jr z, .got_hits
	cp EFFECT_DOUBLE_FLINCH_HIT
	jr z, .got_hits
	ld d, 1
	cp EFFECT_SUPER_FANG
	jr z, .fang
	cp EFFECT_SUCKER_PUNCH
	jr nz, .got_hits
	call .got_hits
	or MSIM_HC_SUCKER
	ret
.fang
	call .got_hits
	or 1 << MSIM_HC_FANG_F
	ret
.got_hits
	ld a, d
	and e
	and $0f
	ld e, a
	ld a, d
	dec a
	swap a
	or e
	ret
.multi
	ld a, d
	cp 5
	jr z, .got_hits
	call .got_hits
	or $80
	ret

MSim_StoreKindContact:
; a = a MSIM_C_* kind of hit: store how many contact hits the move now in its
; side's move struct has. Keeps bc, de and hl.
	push bc
	push de
	push hl
	ld b, a
	ld e, 0
	cp 4
	jr c, .got_side
	inc e
.got_side
	push bc
	call MSim_MoveContactHits
	pop bc
	ld hl, wMSimContact
	ld c, b
	ld b, 0
	add hl, bc
	ld [hl], a
	; its strongest move may be Knock Off
	ld a, c ; (the kind)
	and 3
	jr nz, .done
	ld a, c
	srl a
	srl a
	ld e, a
	push de
	newfarcall MSim_StoreKnockInfo ; (engine/battle/ai/matchup_far.asm)
	pop de
	newfarcall MSim_StoreChoiceInfo
.done
	pop hl
	pop de
	pop bc
	ret

MSim_TwoThirdsWord:
; The big-endian word at hl *= 2/3 (about: 1/2 + 1/8 + 1/32 + 1/128).
	ld a, [hli]
	ld b, a
	ld c, [hl]
	dec hl
	push hl
	ld de, 0
	srl b
	rr c
	call .add
	rept 2
	srl b
	rr c
	endr
	call .add
	rept 2
	srl b
	rr c
	endr
	call .add
	rept 2
	srl b
	rr c
	endr
	call .add
	pop hl
	ld a, d
	ld [hli], a
	ld [hl], e
	ret
.add
	ld a, e
	add c
	ld e, a
	ld a, d
	adc b
	ld d, a
	ret

MSim_UseContactKind:
; a = a MSIM_C_* kind: this turn's hit is of that kind, so it has that
; kind's contact hits (wMSimHitContact). Keeps bc, de and hl.
	push bc
	push de
	push hl
	ld c, a
	ld b, 0
	ld hl, wMSimContact
	add hl, bc
	ld d, [hl]
	ld a, c
	srl a
	srl a ; (0: the enemy, 1: the player)
	ld c, a
	ld hl, wMSimHitContact
	add hl, bc
	ld [hl], d
	pop hl
	pop de
	pop bc
	ret

MACRO msim_contact_recoil
; \1 = Enemy / Player, \2 = E / P: this side's mon hit the other with a move
; that makes contact, a = how many times, and takes 1/8 of its max HP per
; punisher per hit. Carry if that KOs it. Keeps bc.
MSim_\1ContactRecoil:
	push bc
	ld e, a
	ld a, [wMSimPunish]
	IF !STRCMP("\1", "Player")
	swap a
	ENDC
	and $0f
	ld d, a
	; a Rocky Helmet that Knock Off took is gone
	ld a, [wMSimKnock]
	and 1 << MSIM_K_\2_DONE | 1 << MSIM_K_\2_HELM
	cp 1 << MSIM_K_\2_DONE | 1 << MSIM_K_\2_HELM
	jr nz, .keep
	ld a, d
	and a
	jr z, .keep
	dec d
.keep
	ld a, d
	and a
	jr z, .done
	xor a
.total
	add d
	dec e
	jr nz, .total
	ld d, a
.loop
	push de
	ld a, 3
	call MSim_\1MaxShare
	call MSim_Subtract\1HP
	pop de
	jr c, .done
	dec d
	jr nz, .loop
	and a
.done
	pop bc
	ret
ENDM

	msim_contact_recoil Enemy, E
	msim_contact_recoil Player, P

MACRO msim_knock_off
; \1 = this side (Enemy / Player), \2 = E / P, \3 = the other side's E / P
MSim_\1KnockTurn:
; Its strongest move is this turn's hit (wMSim\1Hit): if that's a Knock Off,
; the first hit takes the target's item, and later hits lose the 1.5x boost
; for a target that has one.
	ld hl, wMSimKnock
	bit MSIM_K_\2_PENDING, [hl]
	ret z
	bit MSIM_K_\2_DONE, [hl]
	jr nz, .boost_gone
	set MSIM_K_\2_THIS, [hl]
	ret
.boost_gone
	ld hl, wMSim\1Hit
	jmp MSim_TwoThirdsWord

MSim_\1KnockOff:
; After this side's hit: if it was a Knock Off that takes the target's item,
; the target loses its Leftovers and Focus Sash (a Rocky Helmet is handled by
; MSim_\1ContactRecoil). Keeps bc.
	ld hl, wMSimKnock
	bit MSIM_K_\2_THIS, [hl]
	ret z
	bit MSIM_K_\2_DONE, [hl]
	ret nz
	set MSIM_K_\2_DONE, [hl]
	ld hl, wMSimFlags2
	res MSIM_\3_LEFTOVERS_F, [hl]
	ld hl, wMSimFlags6
	res MSIM_\3_SASH_F, [hl]
	res MSIM_\3_BERRY_F, [hl]
	; Unburden raises the target's Speed, and without a Choice Scarf it's slower
	push bc
	IF !STRCMP("\1", "Enemy")
	ld a, 1 ; (the player's mon lost it)
	ELSE
	xor a
	ENDC
	call MSim_LostItem
	call MSim_RecheckSpeed
	; if the target hasn't moved yet this turn, its hit loses the Choice boost
	; (or is free of the Choice lock) now
	ld a, [wMSimChoice]
	bit MSIM_CH_\3_BEST, a
	jr z, .no_target_hit
	IF !STRCMP("\1", "Enemy")
	call MSim_PlayerChoiceTurn
	ELSE
	call MSim_EnemyChoiceTurn
	ENDC
.no_target_hit
	pop bc
	ret

MSim_\1ChoiceTurn:
; Its strongest move is this turn's hit: once the other side's Knock Off has
; taken its Choice item, a locked side is free to use its best move (its hit
; without the item and lock), and a Choice Band / Specs boost is gone.
	ld a, [wMSimChoice]
	set MSIM_CH_\2_BEST, a
	ld [wMSimChoice], a
	ld a, [wMSimKnock]
	bit MSIM_K_\3_DONE, a
	ret z
	ld hl, wMSimFree\1
	ld a, [hli]
	or [hl]
	jr z, .boost
	dec hl
	ld de, wMSim\1Hit
	call MSim_CopyWord
	ld a, [wMSimFree\1 + 2]
	ld [wMSimHitContact + MSIM_HC_\2], a
	ret
.boost
	ld a, [wMSimChoice]
	bit MSIM_CH_\2, a
	ret z
	ld hl, wMSim\1Hit
	jmp MSim_TwoThirdsWord
ENDM

	msim_knock_off Enemy, E, P
	msim_knock_off Player, P, E

MSim_SetFlagCarry:
; Set bit a of [hl] if carry, else reset it.
	push af
	ld c, 1
	and a
	jr z, .got_mask
.shift
	sla c
	dec a
	jr nz, .shift
.got_mask
	pop af
	ld a, c
	jr nc, .reset
	or [hl]
	ld [hl], a
	ret
.reset
	cpl
	and [hl]
	ld [hl], a
	ret

MSim_IsInFarList_Bank:
; Carry if a is in the $ff-terminated list ConstantDamageEffects.
	ld d, BANK(ConstantDamageEffects)
	jmp IsInFarByteList

MSim_LoadMove::
; Copy move a into the move struct at de. Return z to skip it: no power,
; Explosion, or Solar Beam with a turn to charge. Sets MSIM_DMG_CONSTANT_F for
; fixed-damage moves.
	push de
	push af
	ld hl, wMSimFlags
	res MSIM_DMG_CONSTANT_F, [hl]
	pop af
	call AILoadMoveStruct
	pop hl
	inc hl ; MOVE_EFFECT
	ld b, [hl]
	inc hl ; MOVE_POWER
	ld a, [hl]
	and a
	ret z
	ld a, b
	cp EFFECT_EXPLOSION
	ret z
	newfarcall MSim_SkipsCharge
	ret z
	push bc
	ld hl, ConstantDamageEffects
	call MSim_IsInFarList_Bank
	pop bc
	jr nc, .done
	ld hl, wMSimFlags
	set MSIM_DMG_CONSTANT_F, [hl]
.done
	or 1 ; nz
	ret

MSim_LowestRoll:
; wCurDamage = its lowest damage roll (as BattleCommand_DamageVariation:
; * (85 percent + 1) / (100 percent), not below 1 or 0 damage). None for
; Flail and Reversal, which don't vary (constantdamage, no damagevariation).
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_FLAIL
	ret z
	ld a, [wCurDamage]
	and a
	jr nz, .go
	ld a, [wCurDamage + 1]
	cp 2
	ret c
.go
	xor a
	ldh [hMultiplicand + 0], a
	ld a, [wCurDamage]
	ldh [hMultiplicand + 1], a
	ld a, [wCurDamage + 1]
	ldh [hMultiplicand + 2], a
	ld a, 85 percent + 1
	ldh [hMultiplier], a
	call Multiply
	ld a, 100 percent
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld [wCurDamage], a
	ldh a, [hQuotient + 3]
	ld [wCurDamage + 1], a
	ret

DEF MSIM_ENEMY_WINS  EQU 1
DEF MSIM_PLAYER_WINS EQU 2

MSim_CheckDrain:
; e = move effect, a = the target's status. Set MSIM_MOVE_DRAINS_F if the
; move drains. Return z to skip it (Dream Eater on an awake target).
	ld d, a
	ld hl, wMSimFlags3
	res MSIM_MOVE_DRAINS_F, [hl]
	ld a, e
	cp EFFECT_LEECH_HIT
	jr z, .drains
	cp EFFECT_SACRED_FIRE
	jr z, .drains
	cp EFFECT_DREAM_EATER
	jr nz, .ok
	ld a, d
	and SLP_MASK
	ret z
.drains
	set MSIM_MOVE_DRAINS_F, [hl]
.ok
	or 1 ; nz
	ret

MSim_SetupSides:
; Per-side setup for MSim_Run: Leftovers, Magic Guard, turn-end abilities,
; Sturdy / Focus Sash, sleep and bad-poison counters, weather turns, heal
; moves, recharging.
	; Aegislash starts each run in the stance it's in now
	ld hl, wMSimRecoil
	res MSIM_E_STANCE_F, [hl]
	res MSIM_P_STANCE_F, [hl]
	call MSim_SetupTraps
	call MSim_SetupSubstitutes
	; the player's planned boosts (MSim_PlayerSetupTurn), all still to use
	ld a, [wMSimPlayerBoostTurns]
	and $f0
	ld b, a
	swap a
	or b
	ld [wMSimPlayerBoostTurns], a
	; recharging after Hyper Beam last turn: it loses its first action
	xor a
	ld hl, wEnemySubStatus4
	bit SUBSTATUS_RECHARGE, [hl]
	jr z, .player_recharge
	set MSIM_E_RECHARGING_F, a
.player_recharge
	ld hl, wPlayerSubStatus4
	bit SUBSTATUS_RECHARGE, [hl]
	jr z, .got_recharge
	set MSIM_P_RECHARGING_F, a
.got_recharge
	ld [wMSimRecharge], a
	xor a
	ld [wMSimFlags2], a
	ld [wMSimFlags3], a
	ld [wMSimPStatusThis], a
	ld [wMSimCritNext], a
	ld a, [wMSimLuckForce]
	ld [wMSimLuckNext], a
	ld hl, wMSimKnock
	res MSIM_K_E_DONE, [hl]
	res MSIM_K_P_DONE, [hl]
; Aqua Ring heals as Leftovers do (with both, the sim heals only once)
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_AQUA_RING, a
	jr nz, .enemy_leftovers
	ld a, [wEnemyMonItem]
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_LEFTOVERS
	jr nz, .player_leftovers
.enemy_leftovers
	ld hl, wMSimFlags2
	set MSIM_E_LEFTOVERS_F, [hl]
.player_leftovers
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_AQUA_RING, a
	jr nz, .player_heals
	ld a, [wBattleMonItem]
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_LEFTOVERS
	jr nz, .magic_guard
.player_heals
	ld hl, wMSimFlags2
	set MSIM_P_LEFTOVERS_F, [hl]
.magic_guard
	ld a, [wEnemyMonSpecies]
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	jr nc, .player_magic_guard
	ld hl, wMSimFlags2
	set MSIM_E_MAGIC_GUARD_F, [hl]
.player_magic_guard
	ld a, [wBattleMonSpecies]
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	jr nc, .endures
	ld hl, wMSimFlags2
	set MSIM_P_MAGIC_GUARD_F, [hl]
.endures
	call MSim_SetupTurnEnd
	call MSim_SetupItems
	; Sturdy (Mold Breaker gets through it); Focus Sash: MSim_SetupItems
	ld a, [wEnemyMonSpecies]
	ld hl, SturdyPokemon_AI
	ld d, BANK(SturdyPokemon_AI)
	call MSim_IsInFarAbilityList
	jr nc, .player_endures
	ld a, [wBattleMonSpecies]
	ld hl, MoldBreakerPokemon
	ld d, BANK(MoldBreakerPokemon)
	call MSim_IsInFarAbilityList
	jr c, .player_endures
	ld hl, wMSimFlags3
	set MSIM_E_ENDURES_F, [hl]
.player_endures
	ld a, [wBattleMonSpecies]
	ld hl, SturdyPokemon_AI
	ld d, BANK(SturdyPokemon_AI)
	call MSim_IsInFarAbilityList
	jr nc, .counters
	ld a, [wEnemyMonSpecies]
	ld hl, MoldBreakerPokemon
	ld d, BANK(MoldBreakerPokemon)
	call MSim_IsInFarAbilityList
	jr c, .counters
	ld hl, wMSimFlags3
	set MSIM_P_ENDURES_F, [hl]
.counters
	ld a, [wEnemyMonStatus]
	and SLP_MASK
	ld [wMSimEnemySleep], a
	ld a, [wBattleMonStatus]
	and SLP_MASK
	ld [wMSimPlayerSleep], a
	ld a, [wEnemyToxicCount]
	ld [wMSimEnemyToxic], a
	ld a, [wPlayerToxicCount]
	ld [wMSimPlayerToxic], a
	ld a, [wWeatherCount]
	ld [wMSimWeatherTurns], a
	ld a, MSIM_SIDE_ENEMY
	call MSim_FindHeal
	ld a, MSIM_SIDE_PLAYER
	; fallthrough

MSim_FindHeal:
; a = side. Store its usable heal move's HP gain in wMSim*Heal (0 if none)
; and its Rest / priority flags. (None while it's Taunted, or locked into a
; move by Encore or a Choice item.)
	ld [wMSimSide], a
	and a
	ld a, [wEnemySubStatus5]
	jr z, .got_lock
	ld a, [wPlayerSubStatus5]
.got_lock
	bit SUBSTATUS_ENCORED, a
	jr nz, .taunted
	ld a, [wMSimSide]
	and a
	ld a, [wEnemyTauntCount]
	jr z, .got_taunt
	ld a, [wPlayerTauntCount]
.got_taunt
	and a
	jr z, .not_taunted
.taunted
	ld de, 0
	jmp .store
.not_taunted
	ld a, [wMSimSide]
	and a
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	jr z, .got_moves
	ld hl, wBattleMonMoves
	ld de, wBattleMonPP
.got_moves
	ld b, NUM_MOVES
.loop
	ld a, [hli]
	and a
	jr z, .none
	ld c, a
	ld a, [de]
	inc de
	and PP_MASK
	jr z, .next
	newfarcall MSim_SideMoveDisabled
	jr z, .next
	ld a, c
	newfarcall MoveData_GetEffect
	cp EFFECT_HEAL
	jr z, .heal
	cp EFFECT_SLACK_OFF
	jr z, .slack_off
	cp EFFECT_WEATHER_HEAL
	jr z, .weather_heal
.next
	dec b
	jr nz, .loop
.none
	ld de, 0
	jr .store

.heal
	ld a, c
	cpmove REST
	ld a, 1 ; 1/2
	jr nz, .share
	; Leaf Guard: Rest fails in the sun, so it isn't a heal move
	call MSim_SideLeafGuard
	jr c, .next
	ld a, MSIM_E_REST_F
	call .set_flag
	xor a ; full
	jr .share

.slack_off
	ld a, MSIM_E_HEAL_PRIO_F
	call .set_flag
	call .max_hp
	call MSim_DivDEBy3
	jr .store

.weather_heal
	ld a, [wBattleWeather]
	and a ; WEATHER_NONE
	ld a, 1 ; 1/2
	jr z, .share
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	ld a, 0 ; full
	jr z, .share
	ld a, 2 ; 1/4
.share
	push af
	call .max_hp
	pop af
	and a
	jr z, .store
.shift
	srl d
	rr e
	dec a
	jr nz, .shift
.store
	ld a, [wMSimSide]
	and a
	ld hl, wMSimEnemyHeal
	jr z, .store_it
	ld hl, wMSimPlayerHeal
.store_it
	ld [hl], d
	inc hl
	ld [hl], e
	ret

.set_flag
; set the side's flag a (the enemy's bit; the player's is the next one)
	ld b, a
	ld a, [wMSimSide]
	add b
	ld hl, wMSimFlags2
	scf
	jmp MSim_SetFlagCarry

.max_hp
	ld a, [wMSimSide]
	and a
	ld hl, wEnemyMonMaxHP
	jr z, .got_max
	ld hl, wBattleMonMaxHP
.got_max
	ld d, [hl]
	inc hl
	ld e, [hl]
	ret

MSim_SideLeafGuard:
; Carry if wMSimSide's mon has Leaf Guard and the sun is out.
; Preserves bc, de and hl.
	ld a, [wMSimSide]
	and a ; MSIM_SIDE_ENEMY
	ld a, [wEnemyMonSpecies]
	jr z, .got_species
	ld a, [wBattleMonSpecies]
.got_species
	farjp LeafGuardActive_Far ; engine/abilities/leaf_guard.asm

MSim_DivDEBy3:
	xor a
	ldh [hDividend + 0], a
	ldh [hDividend + 1], a
	ld a, d
	ldh [hDividend + 2], a
	ld a, e
	ldh [hDividend + 3], a
	ld a, 3
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld d, a
	ldh a, [hQuotient + 3]
	ld e, a
	ret

MSim_Run:
; Play out the 1-on-1 from wMSimEnemyHP / wMSimPlayerHP. Return carry if the
; enemy wins (the player's mon goes down first) within MSIM_MAX_TURNS.
	ld a, MSIM_MAX_TURNS
	ld [wMSimTurns], a
MSim_RunOn:
; (MSim_RunBoostPlans) MSim_Run, counting on from the turns wMSimTurns has left.
.turn
	newfarcall MSim_PlainFight ; engine/battle/ai/plain_fight.asm
	jr c, .finished
	call MSim_ChooseActions
	call MSim_PlayTurn
	and a
	jr nz, .result
	xor a
	ld [wMSimT1Kind], a ; (a forced move is only for the first turn)
	ld hl, wMSimLuckNext
	res MSIM_LUCK_FIRST_F, [hl]
	res MSIM_LUCK_FLINCH_F, [hl]
	ld hl, wMSimTurns
	dec [hl]
	jr nz, .turn
	; out of turns: no win (a = 0, carry clear)
	ret
.finished
	and a
	ret z
.result
	cp MSIM_ENEMY_WINS
	jr z, .enemy_wins
	call MSim_DoubleKOWins
	ret nc
.enemy_wins
	scf
	ret

MSim_DoubleKOWins:
; (MSim_Run: the player wins) Carry if both mons went down and that ends the
; battle for the player: its mon was its last one with HP, and the enemy has
; another left. Otherwise a = MSIM_PLAYER_WINS, carry clear.
	ld hl, wMSimEnemyHP
	ld a, [hli]
	or [hl]
	jr nz, .no
	ld hl, wMSimPlayerHP
	ld a, [hli]
	or [hl]
	jr nz, .no
	newfarcall AI_PlayerHealthyOthers ; engine/battle/ai/last_turn.asm
	and a
	jr nz, .no
	call MSim_EnemyAliveOthers
	and a
	jr z, .no
	scf
	ret
.no
	ld a, MSIM_PLAYER_WINS
	and a
	ret

MSim_PlayTurn:
; One turn with the actions MSim_ChooseActions chose. a = 0, or the winner.
	; a forced Counter / Mirror Coat goes last (priority 0)
	ld a, [wMSimT1Kind]
	and $7f
	cp MSIM_T1_STATUS
	jr nz, .order
	ld a, [wMSimT1Effect]
	cp MSIM_FIELD_COUNTER
	jr z, .player_first
	cp MSIM_FIELD_MIRROR_COAT
	jr z, .player_first
.order
	; the player's Counter / Mirror Coat (-5 priority) goes last
	ld a, [wMSimRecharge]
	bit MSIM_P_COUNTERS_THIS_F, a
	jr nz, .enemy_first
	; order: higher priority first, then speed (ties: the player)
	ld a, [wMSimFlags]
	ld b, a
	and 1 << MSIM_E_PRIO_THIS_F | 1 << MSIM_P_PRIO_THIS_F
	jr z, .by_speed
	cp 1 << MSIM_E_PRIO_THIS_F | 1 << MSIM_P_PRIO_THIS_F
	jr z, .by_speed
	cp 1 << MSIM_E_PRIO_THIS_F
	jr z, .enemy_first
	jr .player_first
.by_speed
	ld a, [wMSimLuckNext]
	and 1 << MSIM_LUCK_FIRST_F | 1 << MSIM_LUCK_FLINCH_F
	jr nz, .player_first
	bit MSIM_E_FASTER_F, b
	jr z, .player_first
.enemy_first
	ld hl, wMSimRecharge
	set MSIM_E_FIRST_THIS_F, [hl]
	call MSim_EnemyActs
	and a
	ret nz
	call MSim_PlayerActs
	and a
	ret nz
	jmp MSim_EndOfTurn
.player_first
	ld hl, wMSimRecharge
	res MSIM_E_FIRST_THIS_F, [hl]
	call MSim_PlayerActs
	and a
	ret nz
	ld a, [wMSimLuckNext]
	bit MSIM_LUCK_FLINCH_F, a
	jmp nz, MSim_EndOfTurn
	call MSim_EnemyActs
	and a
	ret nz
	jmp MSim_EndOfTurn

MSim_ChooseActions:
; Each side uses its strongest move, or its best priority move when that
; KOs for sure, or its heal move (MSim_*ShouldHeal). Sets wMSimEnemyHit /
; wMSimPlayerHit and the per-turn priority and heal flags.
	ld hl, wMSimFlags
	res MSIM_E_PRIO_THIS_F, [hl]
	res MSIM_P_PRIO_THIS_F, [hl]
	ld hl, wMSimFlags3
	res MSIM_E_HEALS_F, [hl]
	res MSIM_P_HEALS_F, [hl]
	ld hl, wMSimRecharge
	res MSIM_E_RECHARGE_THIS_F, [hl]
	res MSIM_P_RECHARGE_THIS_F, [hl]
	res MSIM_P_COUNTERS_THIS_F, [hl]
	xor a
	ld [wMSimHitContact + MSIM_HC_E], a
	ld [wMSimHitContact + MSIM_HC_P], a
	ld hl, wMSimKnock
	res MSIM_K_E_THIS, [hl]
	res MSIM_K_P_THIS, [hl]
	ld hl, wMSimChoice
	res MSIM_CH_E_BEST, [hl]
	res MSIM_CH_P_BEST, [hl]
	; enemy: a forced first-turn move (AI_SimMoveChoice)?
	ld a, [wMSimT1Kind]
	and $7f
	jr z, .enemy
	cp MSIM_T1_HEAL
	jmp z, .player
	ld hl, wMSimT1Dmg ; (status moves: 0)
	ld de, wMSimEnemyHit
	call MSim_CopyWord
	; a forced Hyper Beam: it recharges on the next turn
	ld a, [wMSimT1Kind]
	and $7f
	cp MSIM_T1_DAMAGE
	jr nz, .t1_no_recharge
	ld a, [wMSimHitContact + MSIM_HC_T1]
	ld [wMSimHitContact + MSIM_HC_E], a
	ld hl, wMSimRecharge
	bit MSIM_T1_RECHARGE_F, [hl]
	jr z, .t1_no_recharge
	set MSIM_E_RECHARGE_THIS_F, [hl]
.t1_no_recharge
	ld a, [wMSimT1Kind]
	bit MSIM_T1_PRIO_F, a
	jr z, .player
	ld hl, wMSimFlags
	set MSIM_E_PRIO_THIS_F, [hl]
	jr .player
.enemy
	; its best priority hit (at full HP, Gale Wings's Flying hit counts too)
	ld hl, wMSimEnemyPrioDmg
	call MSim_EnemyGaleWingsTurn
	jr nc, .enemy_prio
	ld hl, wMSimEnemyGWDmg
	ld de, wMSimEnemyPrioDmg
	call MSim_WordGE
	ld hl, wMSimEnemyGWDmg
	jr c, .enemy_prio
	ld hl, wMSimEnemyPrioDmg
.enemy_prio
	push hl
	ld de, wMSimPlayerHP
	call MSim_PrioKOs
	pop hl
	jr nc, .enemy_best
	ld a, l
	cp LOW(wMSimEnemyGWDmg)
	ld a, MSIM_C_E_PRIO
	jr nz, .enemy_prio_kind
	ld a, MSIM_C_E_GW
.enemy_prio_kind
	call MSim_UseContactKind
	ld de, wMSimEnemyHit
	call MSim_CopyWord
	ld hl, wMSimFlags
	set MSIM_E_PRIO_THIS_F, [hl]
	jr .player
.enemy_best
	ld a, MSIM_C_E_BEST
	call MSim_UseContactKind
	ld hl, wMSimEnemyDmg
	ld de, wMSimEnemyHit
	call MSim_CopyWord
	call MSim_EnemyKnockTurn
	call MSim_EnemyChoiceTurn
	ld hl, wMSimFlags
	bit MSIM_E_BEST_PRIO_F, [hl]
	jr nz, .enemy_best_prio
	; at full HP its best hit may be a Gale Wings Flying move
	call MSim_EnemyGaleWingsTurn
	jr nc, .enemy_recharge
	ld hl, wMSimEnemyGWDmg
	ld de, wMSimEnemyDmg
	call MSim_WordGE
	jr nc, .enemy_recharge
	ld hl, wMSimFlags
.enemy_best_prio
	set MSIM_E_PRIO_THIS_F, [hl]
.enemy_recharge
	call MSim_EnemyPickRecharge
.player
	ld hl, wMSimPlayerPrioDmg
	call MSim_PlayerGaleWingsTurn
	jr nc, .player_prio
	ld hl, wMSimPlayerGWDmg
	ld de, wMSimPlayerPrioDmg
	call MSim_WordGE
	ld hl, wMSimPlayerGWDmg
	jr c, .player_prio
	ld hl, wMSimPlayerPrioDmg
.player_prio
	push hl
	ld de, wMSimEnemyHP
	call MSim_PrioKOs
	pop hl
	jr nc, .player_best
	ld a, l
	cp LOW(wMSimPlayerGWDmg)
	ld a, MSIM_C_P_PRIO
	jr nz, .player_prio_kind
	ld a, MSIM_C_P_GW
.player_prio_kind
	call MSim_UseContactKind
	ld de, wMSimPlayerHit
	call MSim_CopyWord
	ld hl, wMSimFlags
	set MSIM_P_PRIO_THIS_F, [hl]
	jr .heals
.player_best
	ld a, MSIM_C_P_BEST
	call MSim_UseContactKind
	ld hl, wMSimPlayerDmg
	ld de, wMSimPlayerHit
	call MSim_CopyWord
	call MSim_PlayerKnockTurn
	call MSim_PlayerChoiceTurn
	ld hl, wMSimFlags
	bit MSIM_P_BEST_PRIO_F, [hl]
	jr nz, .player_best_prio
	call MSim_PlayerGaleWingsTurn
	jr nc, .player_recharge
	ld hl, wMSimPlayerGWDmg
	ld de, wMSimPlayerDmg
	call MSim_WordGE
	jr nc, .player_recharge
	ld hl, wMSimFlags
.player_best_prio
	set MSIM_P_PRIO_THIS_F, [hl]
.player_recharge
	call MSim_PlayerPickRecharge

.heals
	ld a, [wMSimT1Kind]
	and $7f
	jr z, .heal_check
	cp MSIM_T1_HEAL
	jr nz, .player_heal ; a forced attack or status move
	scf
	jr .heal_decided
.heal_check
	call MSim_EnemyShouldHeal
.heal_decided
	jr nc, .player_heal
	ld hl, wMSimFlags3
	set MSIM_E_HEALS_F, [hl]
	ld hl, wMSimFlags
	res MSIM_E_PRIO_THIS_F, [hl]
	ld a, [wMSimFlags2]
	bit MSIM_E_HEAL_PRIO_F, a
	jr z, .player_heal
	set MSIM_E_PRIO_THIS_F, [hl]
.player_heal
	call MSim_PlayerShouldHeal
	jr nc, .player_counter
	ld hl, wMSimFlags3
	set MSIM_P_HEALS_F, [hl]
	ld hl, wMSimFlags
	res MSIM_P_PRIO_THIS_F, [hl]
	ld a, [wMSimFlags2]
	bit MSIM_P_HEAL_PRIO_F, a
	ret z
	set MSIM_P_PRIO_THIS_F, [hl]
	ret
.player_counter
	ld a, [wMSimDrainRates]
	and 1 << MSIM_P_COUNTER_F | 1 << MSIM_P_MIRROR_COAT_F
	ret z
	farjp MSim_PlayerCounterTurn ; (engine/battle/ai/matchup_far.asm)

MSim_EnemyFlail:
	ld a, MSIM_SIDE_ENEMY
	jr MSim_FlailFar
MSim_PlayerFlail:
	ld a, MSIM_SIDE_PLAYER
MSim_FlailFar:
	farjp MSim_FlailHit ; (engine/battle/ai/matchup_far.asm)

MSim_PrioKOs:
; Carry if the (nonzero) priority damage at hl >= the HP at de.
	ld a, [hli]
	ld b, a
	ld a, [hld]
	ld c, a
	or b
	ret z
	ld a, [de]
	ld h, a
	inc de
	ld a, [de]
	ld l, a
	; damage - HP: no borrow = KO
	ld a, c
	sub l
	ld a, b
	sbc h
	ccf
	ret

MSim_CopyWord:
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ret

MSim_WordGE:
; Carry if the word at hl >= the word at de (big-endian). Preserves bc.
	push bc
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld a, [de]
	ld h, a
	inc de
	ld a, [de]
	ld l, a
	ld a, c
	sub l
	ld a, b
	sbc h
	ccf
	pop bc
	ret

MACRO msim_pick_recharge
; \1 = this side (Enemy / Player), \2 = the other side, \3 = E / P
MSim_\1PickRecharge:
; Use this side's recharge move (Hyper Beam) instead of wMSim\1Hit when it
; KOs and that hit doesn't, or when it does more than twice that hit (so it's
; worth the turn it then loses). Sets MSIM_\3_RECHARGE_THIS_F.
	ld hl, wMSim\1HBDmg
	ld a, [hli]
	or [hl]
	ret z
	; the hit KOs: keep it
	ld hl, wMSim\1Hit
	ld de, wMSim\2HP
	call MSim_WordGE
	ret c
	; the recharge move KOs
	ld hl, wMSim\1HBDmg
	ld de, wMSim\2HP
	call MSim_WordGE
	jr c, .use
	; more than twice the hit
	ld a, [wMSim\1Hit]
	ld d, a
	ld a, [wMSim\1Hit + 1]
	ld e, a
	sla e
	rl d
	ret c ; (twice the hit is more than any damage)
	ld hl, wMSim\1HBDmg
	ld a, [hli]
	ld l, [hl]
	ld h, a
	; twice the hit - recharge hit: a borrow means the recharge hit is bigger
	ld a, e
	sub l
	ld a, d
	sbc h
	ret nc
.use
	ld hl, wMSimKnock
	res MSIM_K_\3_THIS, [hl]
	ld hl, wMSimChoice
	res MSIM_CH_\3_BEST, [hl]
	ld a, MSIM_C_\3_HB
	call MSim_UseContactKind
	ld hl, wMSim\1HBDmg
	ld de, wMSim\1Hit
	call MSim_CopyWord
	ld hl, wMSimFlags
	res MSIM_\3_PRIO_THIS_F, [hl]
	ld hl, wMSimRecharge
	set MSIM_\3_RECHARGE_THIS_F, [hl]
	ret

MSim_\1Threat:
; hl = this side's biggest hit: wMSim\1Dmg, or its recharge move's.
; Preserves bc.
	ld hl, wMSim\1HBDmg
	ld de, wMSim\1Dmg
	call MSim_WordGE
	ld hl, wMSim\1HBDmg
	ret c
	ld hl, wMSim\1Dmg
	ret
ENDM

	msim_pick_recharge Enemy, Player, E
	msim_pick_recharge Player, Enemy, P

MACRO msim_should_heal
; \1 = this side (Enemy / Player), \2 = the other side, \3 = E / P,
; \4 = the jr condition on MSIM_E_FASTER_F that means this side moves first,
; \5 = the other side's E / P
MSim_\1ShouldHeal:
; Carry if this side heals this turn: it has a heal move, isn't asleep, can't
; KO now (or would be KO'd first), it's in KO range (the other side's best hit; two of them if it
; moves second), and the heal is bigger than that hit (Rest: its max HP).
	ld hl, wMSim\1Heal
	ld a, [hli]
	ld b, a
	ld c, [hl]
	or c
	ret z
	ld a, [wMSim\1Sleep]
	cp 2
	jr nc, .no
	; recharging: it can't act
	ld a, [wMSimRecharge]
	bit MSIM_\3_RECHARGING_F, a
	jr nz, .no
	ld hl, wMSim\1Hit
	ld de, wMSim\2HP
	call MSim_WordGE
	jr nc, .no_ko
	; it can KO: attack, unless it moves second and the other side's hit
	; KOs it first (not while that side recharges)
	ld a, [wMSimRecharge]
	bit MSIM_\5_RECHARGING_F, a
	jr nz, .no
	ld a, [wMSimFlags]
	bit MSIM_E_FASTER_F, a
	jr \4, .no
	call MSim_\2Threat
	ld de, wMSim\1HP
	call MSim_WordGE
	jr nc, .no
.no_ko
	; KO range: the other side's best hit, doubled if this side moves second
	call MSim_\2Threat
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, [wMSimFlags2]
	bit MSIM_\3_HEAL_PRIO_F, a
	jr nz, .threshold
	; (the other side recharges this turn: only its next hit counts)
	ld a, [wMSimRecharge]
	bit MSIM_\5_RECHARGING_F, a
	jr nz, .threshold
	ld a, [wMSimFlags]
	bit MSIM_E_FASTER_F, a
	jr \4, .threshold
	sla e
	rl d
	jr nc, .threshold
	ld de, $ffff
.threshold
	ld hl, wMSim\1HP
	ld a, [hli]
	ld l, [hl]
	ld h, a
	; range - HP: a borrow means it isn't in range yet
	ld a, e
	sub l
	ld a, d
	sbc h
	jr c, .no
	; the other side's best hit < heal
	call MSim_\2Threat
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, e
	sub c
	ld a, d
	sbc b
	ret
.no
	and a
	ret
ENDM

	msim_should_heal Enemy, Player, E, nz, P
	msim_should_heal Player, Enemy, P, z, E

MACRO msim_acts
; \1 = this side (Enemy / Player), \2 = the other side, \3 = E / P,
; \4 = this side's win code
MSim_\1Acts:
; This side's action and its residual damage. a = 0, or the winner.
	; asleep: it wakes up (and acts) when the counter runs out
	ld hl, wMSim\1Sleep
	ld a, [hl]
	and a
	jr z, .awake
	dec [hl]
	jp nz, .residual ; has to be `jp`
.awake
	; recharging after Hyper Beam: this action is lost
	ld hl, wMSimRecharge
	bit MSIM_\3_RECHARGING_F, [hl]
	jr z, .not_recharging
	res MSIM_\3_RECHARGING_F, [hl]
	jp .residual ; has to be `jp`
.not_recharging
	ld a, [wMSimFlags3]
	bit MSIM_\3_HEALS_F, a
	jr z, .attack
	ld a, [wMSimFlags2]
	bit MSIM_\3_REST_F, a
	jr z, .heal
	ld a, REST_SLEEP_TURNS
	ld [wMSim\1Sleep], a
	ld hl, wMSimFlags3
	set MSIM_\3_CURED_F, [hl]
.heal
	ld hl, wMSim\1Heal
	ld a, [hli]
	ld b, a
	ld c, [hl]
	call MSim_Heal\1
	jp .residual ; has to be `jp`

.attack
	IF !STRCMP("\1", "Player")
	; it sets up instead (MSim_PlayerSetupBeats, MSim_BoostVsPlayerSetup)
	call MSim_PlayerSetupTurn
	jp c, .residual ; has to be `jp`
	; or uses its status move instead (MSim_PlayerStatusBeats)
	call MSim_PlayerStatusTurn
	jp c, .residual ; has to be `jp`
	ENDC
	; a recharge move: it loses its next action
	ld hl, wMSimRecharge
	bit MSIM_\3_RECHARGE_THIS_F, [hl]
	jr z, .hit
	set MSIM_\3_RECHARGING_F, [hl]
.hit
	; Flail / Reversal: their power from the HP it has now
	ld a, [wMSimDrainRates]
	bit MSIM_\3_BEST_FLAIL_F, a
	call nz, MSim_\1Flail
	; a Substitute takes the hit
	call MSim_\1HitsSubstitute
	jp c, .residual ; has to be `jp`
	ld a, [wMSim\1Hit]
	ld b, a
	ld a, [wMSim\1Hit + 1]
	ld c, a
	IF !STRCMP("\1", "Player")
	; (Counter / Mirror Coat: twice the damage taken, nothing else)
	ld a, [wMSimRecharge]
	bit MSIM_P_COUNTERS_THIS_F, a
	jr nz, .one_hit
	call MSim_\1OrbHit
	call MSim_PlayerCritHit
	ELSE
	call MSim_\1OrbHit
	call MSim_EnemyCritHit
	ENDC
	; a two-hit or Multi Hit move: hit by hit
	ld a, [wMSimHitContact + MSIM_HC_\3]
	and MSIM_HC_MULTI
	jr z, .one_hit
	call MSim_\1MultiHit
	jp c, .user_down ; has to be `jp`
	ld a, [wMSimFlags3]
	bit MSIM_HIT_KO_F, a
	call z, MSim_\1Stance
	jp .costs_paid ; has to be `jp`
.one_hit
	call MSim_\2Endures
	IF !STRCMP("\1", "Enemy")
	call MSim_PlayerCounterTakes
	ENDC
	; (a KO deals only the HP the target had left: the drain and a recoil
	; move go by that, as the engine's wCurDamage does)
	ld hl, wMSim\2HP
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld a, l
	sub c
	ld a, h
	sbc b
	jr nc, .dealt
	ld b, h
	ld c, l
.dealt
	push bc
	call MSim_Subtract\2HP
	pop bc
	ld hl, wMSimFlags3
	res MSIM_HIT_KO_F, [hl]
	jr nc, .no_ko
	set MSIM_HIT_KO_F, [hl]
	; (a Knock Off still takes the item, before its Rocky Helmet hurts)
	call MSim_\1KnockOff
	jr .drain_check
.no_ko
	call MSim_\1KnockOff
	call MSim_\1Stance
	call MSim_\1Traps
.drain_check
	; (the user's own costs of the hit still happen after a KO, in the
	; engine's order: drain, recoil move, contact recoil, Life Orb; none when
	; the hit did nothing, as the engine's move fails)
	ld a, b
	or c
	jr z, .costs_paid
	push bc
	IF !STRCMP("\1", "Enemy")
	; A forced first-turn attack uses that move's drain rate.
	ld a, [wMSimT1Kind]
	and $7f
	jr z, .best_drain
	cp MSIM_T1_DAMAGE
	jr nz, .drained
	ld a, [wMSimT1Effect]
	and a
	jr z, .drained
	call GetDrainHealingAmount
	jr .drain_heal
.best_drain
	ENDC
	; its strongest move drains: heal the move's share of the damage
	ld a, [wMSimFlags]
	bit MSIM_\3_BEST_DRAIN_F, a
	jr z, .drained
	; (not if it used a priority move that isn't its strongest)
	and 1 << MSIM_\3_PRIO_THIS_F | 1 << MSIM_\3_BEST_PRIO_F
	jr z, .drain
	cp 1 << MSIM_\3_PRIO_THIS_F | 1 << MSIM_\3_BEST_PRIO_F
	jr nz, .drained
.drain
	ld a, [wMSimDrainRates]
	bit MSIM_\3_DRAIN_KISS_F, a
	call nz, GetDrainKissHealingAmount ; (returns nz)
	call z, GetHalfDrainHealingAmount
.drain_heal
	call MSim_Heal\1
.drained
	pop bc
	; a recoil move hurts this side
	call MSim_\1MoveRecoil
	jr c, .user_down
	; a contact hit on a Rocky Helmet / Rough Skin mon hurts this side (and
	; a KO there leaves no Life Orb cost)
	ld a, [wMSimHitContact + MSIM_HC_\3]
	and MSIM_HC_CONTACT
	jr z, .life_orb
	call MSim_\1ContactRecoil
	jr c, .user_down
.life_orb
	; a Life Orb costs this side 1/10 of its max HP
	call MSim_\1LifeOrb
	jr c, .user_down
.costs_paid
	ld hl, wMSimFlags3
	bit MSIM_HIT_KO_F, [hl]
	res MSIM_HIT_KO_F, [hl]
	ld a, \4
	ret nz
	IF !STRCMP("\1", "Enemy")
	push bc
	call MSim_ApplyInflict
	pop bc
	and a
	ret nz
	ENDC
.residual
	jmp MSim_\1Residual

.user_down
	; its own hit's cost KOs it: the other side wins, or both are down (the
	; player wins: MSim_Run works out a double KO)
	ld hl, wMSimFlags3
	bit MSIM_HIT_KO_F, [hl]
	res MSIM_HIT_KO_F, [hl]
	ld a, MSIM_PLAYER_WINS
	ret nz
	IF !STRCMP("\1", "Player")
	ld a, MSIM_ENEMY_WINS
	ENDC
	ret
ENDM

	msim_acts Enemy, Player, E, MSIM_ENEMY_WINS
	msim_acts Player, Enemy, P, MSIM_PLAYER_WINS

MACRO msim_multi_hit
; \1 = this side (Enemy / Player), \2 = the other side, \3 = E / P
MSim_\1MultiHit:
; bc = this side's whole hit with a two-hit or Multi Hit move
; (wMSimHitContact): played hit by hit, as the engine does. Each hit (its
; damage counted 2 times, 3 for the player's Multi Hit move) can be saved by
; Sturdy or a Focus Sash (at full HP: the first), ends the move if it KOs
; (MSIM_HIT_KO_F), and costs its contact recoil and Life Orb while there are
; hits its user pays for (MSim_MoveContactHits); with no KO, the ones it pays
; for past those (the AI's worst case) cost too. Carry if a cost KOs this side.
	ld hl, wMSimFlags3
	res MSIM_HIT_KO_F, [hl]
	ld a, [wMSimHitContact + MSIM_HC_\3]
	ld d, a
	ld a, b
	ldh [hDividend + 0], a
	ld a, c
	ldh [hDividend + 1], a
	ld a, 2
	bit 7, d
	jr z, .got_hits
	inc a
.got_hits
	ld e, a ; the hits
	ldh [hDivisor], a
	ld a, d
	swap a
	and 7
	inc a
	ld d, a ; the hits it pays for
	push de
	ld b, 2
	call Divide
	pop de
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a ; one hit
.hit
	push de
	push bc
	call MSim_\2Endures
	; (a KO deals only the HP the target had left)
	ld hl, wMSim\2HP
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld a, l
	sub c
	ld a, h
	sbc b
	jr nc, .dealt
	ld b, h
	ld c, l
.dealt
	call MSim_Subtract\2HP
	jr nc, .hit_done
	ld hl, wMSimFlags3
	set MSIM_HIT_KO_F, [hl]
.hit_done
	pop bc
	pop de
	call .cost
	ret c
	ld a, [wMSimFlags3]
	bit MSIM_HIT_KO_F, a
	ret nz ; (no carry)
	dec e
	jr nz, .hit
.extra
	call .cost
	ret c
	ld a, d
	and a
	jr nz, .extra
	ret

.cost
; d = the hits still to pay for: if any, one more (contact recoil, Life Orb).
	ld a, d
	and a
	ret z
	dec d
	push de
	ld a, [wMSimHitContact + MSIM_HC_\3]
	and MSIM_HC_CONTACT
	jr z, .orb
	ld a, 1
	call MSim_\1ContactRecoil
	jr c, .cost_done
.orb
	call MSim_\1LifeOrb
.cost_done
	pop de
	ret
ENDM

	msim_multi_hit Enemy, Player, E
	msim_multi_hit Player, Enemy, P

MSim_PlayerCounterTakes:
; (MSim_EnemyActs) bc = the enemy's hit on the player's mon. When the player
; counters this turn, its hit = twice that (BattleCommand_Counter: wCurDamage,
; at most $ffff). Preserves bc.
	ld a, [wMSimRecharge]
	bit MSIM_P_COUNTERS_THIS_F, a
	ret z
	ld h, b
	ld l, c
	add hl, hl
	jr nc, .got
	ld hl, $ffff
.got
	ld a, h
	ld [wMSimPlayerHit], a
	ld a, l
	ld [wMSimPlayerHit + 1], a
	ret

MSim_PlayerSucker:
; bc = the player's hit. Its Sucker Punch fails (half damage, as
; BattleCommand_SuckerPunch) when the enemy moves first or uses a status
; move: heals, or its forced first-turn status move. Preserves bc otherwise.
	ld a, [wMSimHitContact + MSIM_HC_P]
	and MSIM_HC_SUCKER | MSIM_HC_MULTI
	cp MSIM_HC_SUCKER
	ret nz
	ld a, [wMSimRecharge]
	bit MSIM_E_FIRST_THIS_F, a
	jr nz, MSim_HalveHit
	ld a, [wMSimFlags3]
	bit MSIM_E_HEALS_F, a
	jr nz, MSim_HalveHit
	ld a, [wMSimT1Kind]
	and $7f
	cp MSIM_T1_STATUS
	jr z, MSim_HalveHit
	cp MSIM_T1_HEAL
	ret nz
	; fallthrough

MSim_HalveHit:
	srl b
	rr c
	ret

MSim_EnemySucker:
; bc = the enemy's hit: the same when the player moves first or uses a status
; move: heals, sets up or uses its status move (MSim_PlayerSetupTurn,
; MSim_PlayerStatusTurn: not when its hit KOs).
	ld a, [wMSimHitContact + MSIM_HC_E]
	and MSIM_HC_SUCKER | MSIM_HC_MULTI
	cp MSIM_HC_SUCKER
	ret nz
	ld a, [wMSimRecharge]
	bit MSIM_E_FIRST_THIS_F, a
	jr z, MSim_HalveHit
	ld a, [wMSimFlags3]
	bit MSIM_P_HEALS_F, a
	jr nz, MSim_HalveHit
	ld a, [wMSimPlayerBoostTurns]
	and $0f
	ld hl, wMSimPStatusThis
	or [hl]
	ret z
	push de
	ld hl, wMSimPlayerHit
	ld de, wMSimEnemyHP
	call MSim_WordGE
	pop de
	ret c ; (it attacks)
	jr MSim_HalveHit

MSim_FangHit:
; a = the hit's wMSimHitContact, hl = the target's HP (big-endian), bc = the
; hit. For Super Fang (not 0: an immune or Ultimate target), bc = half the HP
; it has now, at least 1 (as BattleCommand_ConstantDamage). Preserves de.
	bit MSIM_HC_FANG_F, a
	ret z
	ld a, b
	or c
	ret z
	ld a, [hli]
	ld c, [hl]
	srl a
	rr c
	ld b, a
	or c
	ret nz
	inc c
	ret

MSim_SwipeCap:
; hl = HP (big-endian), bc = a False Swipe hit: bc = at most HP - 1. Carry.
	ld a, [hli]
	ld l, [hl]
	ld h, a
	dec hl
	ld a, l
	sub c
	ld a, h
	sbc b
	jr nc, .fits
	ld b, h
	ld c, l
.fits
	scf
	ret

MSim_EnemyEndures:
; bc = a hit on the enemy's mon. If Sturdy or a Focus Sash would save it
; (it's at full HP and the hit would KO it), the hit leaves it at 1 HP; the
; player's False Swipe leaves it at least 1 HP; its Super Fang is half its HP.
	ld a, [wMSimHitContact + MSIM_HC_P]
	ld hl, wMSimEnemyHP
	call MSim_FangHit
	call MSim_PlayerSucker
	ld a, [wMSimChoice]
	and 1 << MSIM_SWIPE_P | 1 << MSIM_CH_P_BEST
	cp 1 << MSIM_SWIPE_P | 1 << MSIM_CH_P_BEST
	ld hl, wMSimEnemyHP
	jr z, MSim_SwipeCap
	ld a, [wMSimFlags3]
	and 1 << MSIM_E_ENDURES_F
	jr nz, .check
	ld a, [wMSimFlags6]
	bit MSIM_E_SASH_F, a
	ret z
	call .check
	ret nc
	; the Focus Sash is used up
	ld hl, wMSimFlags6
	res MSIM_E_SASH_F, [hl]
	ld a, 0
	call MSim_LostItem
	scf
	ret
.check
	ld hl, wMSimEnemyHP
	ld de, wEnemyMonMaxHP
	jr MSim_Endures

MSim_PlayerEndures:
; The same for a hit on the player's mon (also a Focus Band replay: any HP),
; and the enemy's False Swipe (its strongest move or its forced first-turn one)
; and Super Fang.
	ld a, [wMSimHitContact + MSIM_HC_E]
	ld hl, wMSimPlayerHP
	call MSim_FangHit
	call MSim_EnemySucker
	ld a, [wMSimChoice]
	bit MSIM_SWIPE_T1, a
	jr z, .no_t1
	ld a, [wMSimT1Kind]
	and $7f
	cp MSIM_T1_DAMAGE
	jr z, .swipe
	ld a, [wMSimChoice]
.no_t1
	and 1 << MSIM_SWIPE_E | 1 << MSIM_CH_E_BEST
	cp 1 << MSIM_SWIPE_E | 1 << MSIM_CH_E_BEST
	jr nz, .no_swipe
.swipe
	ld hl, wMSimPlayerHP
	jr MSim_SwipeCap
.no_swipe
	ld a, [wMSimLuckNext]
	bit MSIM_LUCK_FOCUS_F, a
	jr z, .usual
	ld hl, wMSimPlayerHP + 1
	ld a, c
	sub [hl]
	dec hl
	ld a, b
	sbc [hl]
	jr c, .usual
	ld a, [hli]
	ld b, a
	ld c, [hl]
	dec bc
	ld hl, wMSimLuckNext
	res MSIM_LUCK_FOCUS_F, [hl]
	scf
	ret
.usual
	ld a, [wMSimFlags3]
	and 1 << MSIM_P_ENDURES_F
	jr nz, .check
	ld a, [wMSimFlags6]
	bit MSIM_P_SASH_F, a
	ret z
	call .check
	ret nc
	; the Focus Sash is used up
	ld hl, wMSimFlags6
	res MSIM_P_SASH_F, [hl]
	ld a, 1
	call MSim_LostItem
	scf
	ret
.check
	ld hl, wMSimPlayerHP
	ld de, wBattleMonMaxHP
	; fallthrough

MSim_Endures:
; hl = HP, de = max HP (big-endian), bc = the hit. Carry (and bc = HP - 1)
; if it's at full HP and the hit would KO it.
	ld a, [de]
	cp [hl]
	jr nz, .no
	inc de
	inc hl
	ld a, [de]
	cp [hl]
	jr nz, .no
	; at full HP: does the hit KO?
	ld a, c
	sub [hl]
	dec hl
	ld a, b
	sbc [hl]
	jr c, .no
	ld a, [hli]
	ld b, a
	ld c, [hl]
	dec bc
	scf
	ret
.no
	and a
	ret

MSim_LostItem:
; Side a (0: enemy, 1: player) has just lost its held item (a Berry eaten, a
; Focus Sash used up): Unburden raises its Speed 2 stages. Preserves bc.
	push bc
	ld b, 1 << MSIM_E_UNBURDEN_F
	and a
	jr z, .got_bit
	ld b, 1 << MSIM_P_UNBURDEN_F
.got_bit
	ld c, a
	ld a, [wMSimFlags6]
	and b
	jr z, .done
	ld a, c
	call MSim_AddSpeedStep
	ld a, c
	call MSim_AddSpeedStep
	call MSim_RecheckSpeed
.done
	pop bc
	ret

MSim_AddSpeedStep:
; One more Speed stage for side a (0: enemy, 1: player) in wMSimSpeedSteps
; (not past +6).
	and a
	jr nz, .player
	ld a, [wMSimSpeedSteps]
	and $0f
	ld b, a
	ld a, [wEnemySpdLevel]
	add b
	cp MAX_STAT_LEVEL
	ret nc
	ld hl, wMSimSpeedSteps
	inc [hl]
	ret
.player
	ld a, [wMSimSpeedSteps]
	swap a
	and $0f
	ld b, a
	ld a, [wPlayerSpdLevel]
	add b
	cp MAX_STAT_LEVEL
	ret nc
	ld a, [wMSimSpeedSteps]
	add $10
	ld [wMSimSpeedSteps], a
	ret

MACRO msim_residual
; \1 = this side (Enemy / Player), \2 = E / P, \3 = the other side's win
; code, \4 = this side's battle mon prefix (wEnemyMon / wBattleMon),
; \5 = its substatus prefix (wEnemySubStatus / wPlayerSubStatus),
; \6 = the other side (Enemy / Player)
MSim_\1Residual:
; Poison / burn / frostbite, Leech Seed, Nightmare, Curse after this side acts.
; a = 0, or the other side's win code if this KOs it.
	ld a, [wMSimFlags2]
	bit MSIM_\2_MAGIC_GUARD_F, a
	jmp nz, .none
	ld a, [wMSimFlags3]
	bit MSIM_\2_CURED_F, a
	jr nz, .seed
	ld a, [\4Status]
	and 1 << PSN | 1 << BRN | 1 << FRZ
	jr nz, .has_status
	IF !STRCMP("\1", "Player")
	ld a, [wMSimInflict]
	and 1 << MSIM_INF_PSN_F | 1 << MSIM_INF_TOX_F | 1 << MSIM_INF_BRN_F
	ELSE
	ld a, [wMSimFlags7] ; (its Orb's status)
	and 1 << MSIM_E_ORB_ON_F
	ENDC
	jr z, .seed
.has_status
	call MSim_\1PoisonHeals
	ld a, 4
	call MSim_\1MaxShare
	ld a, [\55]
	bit SUBSTATUS_TOXIC, a
	jr nz, .toxic
	IF !STRCMP("\1", "Player")
	ld a, [wMSimInflict]
	bit MSIM_INF_TOX_F, a
	ELSE
	call MSim_EnemyOrbToxic
	ENDC
	jr z, .status_damage
.toxic
	ld hl, wMSim\1Toxic
	inc [hl]
	ld a, [hl]
	call MSim_MultiplyBC
	jr .poison_heal_toxic
.status_damage
	; Poison Heal: 1/8 instead of 1/16 damage (Toxic: the same amount)
	ld a, [wMSimFlags5]
	bit MSIM_\2_POISON_HEAL_F, a
	jr z, .take_damage
	ld a, 3
	call MSim_\1MaxShare
.poison_heal_toxic
	ld a, [wMSimFlags5]
	bit MSIM_\2_POISON_HEAL_F, a
	jr z, .take_damage
	call MSim_Heal\1
	jr .seed
.take_damage
	call MSim_Subtract\1HP
	jr c, .faints
.seed
	ld a, [\54]
	bit SUBSTATUS_LEECH_SEED, a
	IF !STRCMP("\1", "Player")
	jr nz, .seeded
	ld a, [wMSimInflict]
	bit MSIM_INF_SEED_F, a
	ENDC
	jr z, .curse
.seeded
	ld a, 3
	call MSim_\1MaxShare
	; (a KO drains only the HP it had left: the other side still gets that)
	ld hl, wMSim\1HP
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld a, l
	sub c
	ld a, h
	sbc b
	jr nc, .drain
	ld b, h
	ld c, l
.drain
	push bc
	call MSim_Subtract\1HP
	pop bc
	push af
	call MSim_Heal\6
	pop af
	jr c, .faints
.curse
	ld a, [\51]
	and 1 << SUBSTATUS_NIGHTMARE | 1 << SUBSTATUS_CURSE
	jr z, .none
	bit SUBSTATUS_NIGHTMARE, a
	jr z, .cursed
	ld a, [wMSim\1Sleep]
	and a
	jr z, .no_nightmare
	ld a, 3
	call MSim_\1MaxShare
	call MSim_Subtract\1HP
	jr c, .faints
.no_nightmare
	ld a, [\51]
	bit SUBSTATUS_CURSE, a
	jr z, .none
.cursed
	ld a, 2
	call MSim_\1MaxShare
	call MSim_Subtract\1HP
	jr c, .faints
.none
	xor a
	ret
.faints
	ld a, \3
	ret
ENDM

	msim_residual Enemy, E, MSIM_PLAYER_WINS, wEnemyMon, wEnemySubStatus, Player
	msim_residual Player, P, MSIM_ENEMY_WINS, wBattleMon, wPlayerSubStatus, Enemy

MSim_EnemyPoisonHeals:
; Poison Heal only works on poison: clear its flag if the enemy's status
; isn't poison (a burn still hurts).
	ld a, [wEnemyMonStatus]
	and 1 << PSN
	ret nz
	call MSim_EnemyOrbToxic
	ret nz
	ld hl, wMSimFlags5
	res MSIM_E_POISON_HEAL_F, [hl]
	ret

MSim_PlayerPoisonHeals:
	ld a, [wBattleMonStatus]
	and 1 << PSN
	ret nz
	ld a, [wMSimInflict]
	and 1 << MSIM_INF_PSN_F | 1 << MSIM_INF_TOX_F
	ret nz
	ld hl, wMSimFlags5
	res MSIM_P_POISON_HEAL_F, [hl]
	ret

MSim_EndOfTurn:
; Sandstorm while it lasts (snow does no damage), then Leftovers. a = 0, or
; the winner (if both go down, the player wins).
	ld hl, wMSimWeatherTurns
	ld a, [hl]
	and a
	jr z, .leftovers
	inc a ; WEATHER_PERMANENT: never counts down
	jr z, .weather_up
	dec [hl]
.weather_up
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	jr nz, .leftovers
	call MSim_PlayerWeather
	jr nc, .enemy_weather
	call MSim_EnemyWeather
	ld a, MSIM_PLAYER_WINS
	ret c
	ld a, MSIM_ENEMY_WINS
	ret
.enemy_weather
	call MSim_EnemyWeather
	ld a, MSIM_PLAYER_WINS
	ret c
.leftovers
	call MSim_TrapDamage
	and a
	ret nz
	call MSim_FieldTurnEnd
	call MSim_TurnEndAbilities
	and a
	ret nz
	call MSim_SpeedBoostTurn
	call MSim_TurnEndItems
	call MSim_TurnEndOrbs
	ld a, [wMSimFlags2]
	bit MSIM_E_LEFTOVERS_F, a
	jr z, .player_leftovers
	ld a, 4
	call MSim_EnemyMaxShare
	call MSim_HealEnemy
.player_leftovers
	ld a, [wMSimFlags2]
	bit MSIM_P_LEFTOVERS_F, a
	jr z, .done
	ld a, 4
	call MSim_PlayerMaxShare
	call MSim_HealPlayer
.done
	xor a
	ret

MSim_TurnEndAbilities:
; Solar Power's HP loss, then healing abilities (Recovery, Rain Dish, Ice
; Body, Sand Body, Photosynthesis: 1/16) and Hydration. The weather ones only
; while the weather lasts. a = 0, or the winner.
	ld a, [wMSimFlags4]
	and a
	ret z
	ld b, a
	ld a, [wMSimWeatherTurns]
	and a
	jr nz, .weather_on
	; the weather is over: abilities that need it stop
	bit MSIM_E_TE_WEATHER_F, b
	jr z, .enemy_keeps
	ld a, b
	and %10101010
	ld b, a
.enemy_keeps
	bit MSIM_P_TE_WEATHER_F, b
	jr z, .weather_on
	ld a, b
	and %01010101
	ld b, a
.weather_on
	; Solar Power (the player's first: if both go down, the player wins)
	bit MSIM_P_TE_SOLAR_F, b
	jr z, .enemy_solar
	push bc
	ld a, 3
	call MSim_PlayerMaxShare
	call MSim_SubtractPlayerHP
	pop bc
	ld a, MSIM_ENEMY_WINS
	ret c
.enemy_solar
	bit MSIM_E_TE_SOLAR_F, b
	jr z, .heals
	push bc
	ld a, 3
	call MSim_EnemyMaxShare
	call MSim_SubtractEnemyHP
	pop bc
	ld a, MSIM_PLAYER_WINS
	ret c
.heals
	bit MSIM_E_TE_HEAL_F, b
	jr z, .player_heal
	push bc
	ld a, 4
	call MSim_EnemyMaxShare
	call MSim_HealEnemy
	pop bc
.player_heal
	bit MSIM_P_TE_HEAL_F, b
	jr z, .hydration
	push bc
	ld a, 4
	call MSim_PlayerMaxShare
	call MSim_HealPlayer
	pop bc
.hydration
	ld hl, wMSimFlags3
	bit MSIM_E_TE_HYDRATION_F, b
	jr z, .player_hydration
	set MSIM_E_CURED_F, [hl]
	xor a
	ld [wMSimEnemySleep], a
.player_hydration
	bit MSIM_P_TE_HYDRATION_F, b
	jr z, .done
	set MSIM_P_CURED_F, [hl]
	xor a
	ld [wMSimPlayerSleep], a
.done
	xor a
	ret

MSim_SpeedBoostTurn:
; Speed Boost: +1 Speed stage for each side that has it (not the turn it came
; in), then who's faster is worked out again with the new stages.
	ld hl, wMSimFlags5
	ld a, [hl]
	and 1 << MSIM_E_SPEED_BOOST_F | 1 << MSIM_P_SPEED_BOOST_F
	ret z
	bit MSIM_E_SB_SKIP_F, [hl]
	res MSIM_E_SB_SKIP_F, [hl]
	jr nz, .player
	bit MSIM_E_SPEED_BOOST_F, [hl]
	jr z, .player
	xor a
	call MSim_AddSpeedStep
.player
	ld hl, wMSimFlags5
	bit MSIM_P_SPEED_BOOST_F, [hl]
	jr z, MSim_RecheckSpeed
	ld a, 1
	call MSim_AddSpeedStep
	; fallthrough

MSim_RecheckSpeed:
; Who's faster, with the Speed stages gained in the sim (wMSimSpeedSteps):
; the stats with them, DoesAIOutSpeedPlayer, then the stats put back.
	ld a, [wMSimSpeedSteps]
	and a
	jr nz, .go
	; (or an item Knock Off took: no Choice Scarf then)
	ld a, [wMSimKnock]
	and 1 << MSIM_K_E_DONE | 1 << MSIM_K_P_DONE
	ret z
.go
	ld de, wMSimSavedSBStats
	ld hl, wEnemyMonAttack
	ld c, NUM_BATTLE_STATS * 2
	call MSim_ToSaveBank
	ld hl, wBattleMonAttack
	ld c, NUM_BATTLE_STATS * 2
	call MSim_ToSaveBank
	ld a, [wEnemySpdLevel]
	push af
	ld a, [wPlayerSpdLevel]
	push af
	ld a, [wMSimSpeedSteps]
	and $0f
	ld hl, wEnemySpdLevel
	call .add_steps
	ld a, [wMSimSpeedSteps]
	swap a
	and $0f
	ld hl, wPlayerSpdLevel
	call .add_steps
	; an item Knock Off took is gone while the stats are worked out
	ld a, [wEnemyMonItem]
	push af
	ld a, [wBattleMonItem]
	push af
	ld a, [wMSimKnock]
	bit MSIM_K_P_DONE, a
	jr z, .enemy_item_kept
	xor a
	ld [wEnemyMonItem], a
.enemy_item_kept
	ld a, [wMSimKnock]
	bit MSIM_K_E_DONE, a
	jr z, .player_item_kept
	xor a
	ld [wBattleMonItem], a
.player_item_kept
	ld a, 1
	ldh [hBattleTurn], a
	callfar CalcEnemyStats
	xor a
	ldh [hBattleTurn], a
	callfar CalcPlayerStats
	pop af
	ld [wBattleMonItem], a
	pop af
	ld [wEnemyMonItem], a
	farcall DoesAIOutSpeedPlayer
	ld hl, wMSimFlags
	res MSIM_E_FASTER_F, [hl]
	jr nc, .restore
	set MSIM_E_FASTER_F, [hl]
.restore
	pop af
	ld [wPlayerSpdLevel], a
	pop af
	ld [wEnemySpdLevel], a
	ld hl, wMSimSavedSBStats
	ld de, wEnemyMonAttack
	ld c, NUM_BATTLE_STATS * 2
	call MSim_FromSaveBank
	ld de, wBattleMonAttack
	ld c, NUM_BATTLE_STATS * 2
	jmp MSim_FromSaveBank

.add_steps
	add [hl]
	cp MAX_STAT_LEVEL + 1
	jr c, .level_ok
	ld a, MAX_STAT_LEVEL
.level_ok
	ld [hl], a
	ret

MSim_SetupItems:
; wMSimFlags6 (Berries, Harvest, Unburden, Focus Sash) and Tenacity, for both
; mons (abilities: not while Neutralizing Gas suppresses them).
	xor a
	ld [wMSimFlags6], a
	ld [wMSimFlags7], a
	ld [wMSimFlags8], a
	ld c, 0
	call .side
	ld c, 1
	; fallthrough
.side
; c = side (0: enemy, 1: player)
	ld a, c
	call MSim_SideSpecies
	ld e, a
	push de
	; Tenacity
	ld hl, TenacityPokemon
	ld d, BANK(TenacityPokemon)
	push bc
	call MSim_IsInFarAbilityList
	pop bc
	jr nc, .no_tenacity
	ld a, 1 << MSIM_E_TENACITY_F
	call .shift
	ld hl, wMSimFlags5
	or [hl]
	ld [hl], a
.no_tenacity
	pop de
	ld b, 0 ; its wMSimFlags6 bits (the enemy's positions)
	; held item: Focus Sash, a Berry
	push de
	ld a, c
	call MSim_SideItem
	pop de
	and a
	jr z, .no_item
	push bc
	push de
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	pop de
	pop bc
	cp HELD_FOCUS_SASH
	jr nz, .not_sash
	set MSIM_E_SASH_F, b
.not_sash
	call .flags7
	call MSim_IsBerryEffect
	jr nc, .not_berry
	set MSIM_E_BERRY_F, b
.not_berry
	; Unburden (it holds something to lose)
	ld a, e
	push bc
	newfarcall IsUnburdenSpecies
	pop bc
	jr nc, .no_item
	set MSIM_E_UNBURDEN_F, b
.no_item
	; Harvest, with a Berry to regrow
	ld a, e
	push bc
	newfarcall IsHarvestSpecies
	pop bc
	jr nc, .store
	ld a, c
	push bc
	call MSim_BerryItem
	pop bc
	and a
	jr z, .store
	set MSIM_E_HARVEST_F, b
.store
	ld a, b
	call .shift
	ld hl, wMSimFlags6
	or [hl]
	ld [hl], a
	ret

.flags7
; a = held item effect: its wMSimFlags7 bit (Life Orb, Toxic / Flame Orb).
; Preserves a, bc, de.
	push af
	push bc
	ld b, 1 << MSIM_E_LIFE_ORB_F
	cp HELD_LIFE_ORB
	jr z, .got_flags7
	ld b, 1 << MSIM_E_TOXIC_ORB_F
	cp HELD_TOXIC_ORB
	jr z, .got_flags7
	ld b, 1 << MSIM_E_FLAME_ORB_F
	cp HELD_FLAME_ORB
	jr nz, .flags7_done
.got_flags7
	ld a, b
	call .shift
	ld hl, wMSimFlags7
	or [hl]
	ld [hl], a
.flags7_done
	pop bc
	pop af
	ret

.shift
; a <<= c (the player's bits are one up)
	dec c
	inc c
	ret z
	add a
	ret

MSim_SideSpecies:
; a = side (0: enemy, 1: player): a = its species. Preserves bc, de, hl.
	and a
	ld a, [wEnemyMonSpecies]
	ret z
	ld a, [wBattleMonSpecies]
	ret

MSim_SideItem:
; a = side: a = its held item. Preserves bc, de, hl.
	and a
	ld a, [wEnemyMonItem]
	ret z
	ld a, [wBattleMonItem]
	ret

MSim_BerryItem:
; a = side: a = the Berry it holds, or the one it used up and Harvest can
; regrow (wHarvestBerries), or 0. Preserves bc, de, hl.
	push hl
	ld l, a
	call MSim_SideItem
	and a
	jr nz, .held
	ld a, l
	and a
	ld a, [wHarvestBerries + 1] ; the enemy's
	jr z, .done
	ld a, [wHarvestBerries] ; the player's
	jr .done
.held
	; a held item counts only if it's a Berry
	push bc
	push de
	ld b, a
	push bc
	callfar GetItemHeldEffect
	ld a, b
	pop bc
	call MSim_IsBerryEffect
	ld a, b
	pop de
	pop bc
	jr c, .done
	xor a
.done
	pop hl
	ret

MSim_IsBerryEffect:
; Carry if held item effect a is a Berry's (HP or status). Preserves bc, de, hl.
	cp HELD_BERRY
	jr z, .yes
	cp HELD_BERRY_4TH
	jr z, .yes
	cp HELD_BERRY_3RD
	jr z, .yes
	cp HELD_HEAL_POISON
	jr c, .no
	cp HELD_HEAL_STATUS + 1
	ret c
.no
	and a
	ret
.yes
	scf
	ret

MSim_EnemyOrbToxic:
; nz if the enemy's mon is badly poisoned by its Toxic Orb (this run).
	ld a, [wMSimFlags7]
	and 1 << MSIM_E_ORB_ON_F | 1 << MSIM_E_TOXIC_ORB_F
	cp 1 << MSIM_E_ORB_ON_F | 1 << MSIM_E_TOXIC_ORB_F
	jr nz, .no
	and a
	ret
.no
	xor a
	ret

MSim_EnemyOrbHit:
; bc = the enemy's hit, changed by the status its Orb gave it this run (a
; burn halves a physical hit; Guts: 1.5x). Preserves de.
	ld a, [wMSimFlags8]
	and 1 << MSIM_E_ORB_HALF_F | 1 << MSIM_E_ORB_BOOST_F
	ret z
	jr MSim_OrbHit

MSim_PlayerOrbHit:
	ld a, [wMSimFlags8]
	and 1 << MSIM_P_ORB_HALF_F | 1 << MSIM_P_ORB_BOOST_F
	ret z
	rrca ; (the enemy's positions)
	; fallthrough

MSim_OrbHit:
; a = MSIM_E_ORB_HALF_F / MSIM_E_ORB_BOOST_F bits, bc = the hit.
	ld h, b
	ld l, c
	srl h
	rr l
	bit MSIM_E_ORB_HALF_F, a
	jr nz, .got
	add hl, bc
.got
	ld b, h
	ld c, l
	ret

MSim_TurnEndOrbs:
; End of turn: a Toxic / Flame Orb gives its holder bad poison / a burn if it
; has no status (not Poison / Steel types / Immunity for Toxic, Fire types
; for Flame; not Serenity, Leaf Guard in the sun or Ultimate). Its physical hits then
; drop to half from the burn, or get 1.5x with Guts.
	ld c, 0
	call .side
	ld c, 1
.side
; c = side (0: enemy, 1: player)
	ld a, [wMSimFlags7]
	dec c
	inc c
	jr z, .got_bits
	rrca ; (the enemy's positions)
.got_bits
	bit MSIM_E_ORB_ON_F, a
	ret nz
	and 1 << MSIM_E_TOXIC_ORB_F | 1 << MSIM_E_FLAME_ORB_F
	ret z
	ld b, a ; the Orb
	; no status now (asleep counts)
	dec c
	inc c
	jr nz, .player_status
	ld a, [wMSimEnemySleep]
	and a
	ret nz
	ld a, [wEnemyMonStatus]
	and a
	ret nz
	ld hl, wEnemyMonType1
	ld a, 1 ; hBattleTurn: the enemy
	jr .got_status
.player_status
	ld a, [wMSimPlayerSleep]
	and a
	ret nz
	ld a, [wBattleMonStatus]
	and a
	ret nz
	ld a, [wMSimInflict]
	and 1 << MSIM_INF_PSN_F | 1 << MSIM_INF_TOX_F | 1 << MSIM_INF_BRN_F | 1 << MSIM_INF_SLP_F | 1 << MSIM_INF_PAR_F
	ret nz
	ld hl, wBattleMonType1
	xor a
.got_status
	ldh [hBattleTurn], a
	; immune types
	ld d, [hl]
	inc hl
	ld e, [hl]
	ld a, FIRE
	bit MSIM_E_FLAME_ORB_F, b
	jr nz, .check_type
	ld a, POISON
	cp d
	ret z
	cp e
	ret z
	ld a, STEEL
.check_type
	cp d
	ret z
	cp e
	ret z
	newfarcall UserHasSerenity
	ret c
	newfarcall UserHasLeafGuardInSun
	ret c
	call GetCurrentMon
	call IsUltimateSpecies ; (not an Ultimate mon: N16, HandleFlameOrb)
	ret c
	bit MSIM_E_FLAME_ORB_F, b
	jr nz, .status
	newfarcall UserHasImmunity
	ret c
.status
	; it has the Orb's status from now on
	ld a, 1 << MSIM_E_ORB_ON_F
	call MSim_SetupItems.shift
	ld hl, wMSimFlags7
	or [hl]
	ld [hl], a
	bit MSIM_E_FLAME_ORB_F, b
	jr nz, .burn
	; bad poison, counted from 0
	xor a
	dec c
	inc c
	jr nz, .player_toxic
	ld [wMSimEnemyToxic], a
	jr .hits
.player_toxic
	ld [wMSimPlayerToxic], a
	ld hl, wMSimInflict
	set MSIM_INF_TOX_F, [hl]
	jr .hits
.burn
	dec c
	inc c
	jr z, .hits
	ld hl, wMSimInflict
	set MSIM_INF_BRN_F, [hl]
.hits
	; physical hits only (by its best move)
	ld a, c
	and a
	jr nz, .player_special
	call MSim_EnemyHitsSpecial
	jr .got_special
.player_special
	call MSim_PlayerHitsSpecial
.got_special
	and a
	ret nz
	ld a, c
	call MSim_SideSpecies
	push bc
	ld hl, GutsPokemon
	ld d, BANK(GutsPokemon)
	call MSim_IsInFarAbilityList
	pop bc
	ld e, 1 << MSIM_E_ORB_BOOST_F
	jr c, .got_change
	bit MSIM_E_FLAME_ORB_F, b
	ret z ; (poison doesn't change hits)
	ld a, c
	call MSim_SideSpecies
	push bc
	ld hl, ResiliencePokemon_AI
	ld d, BANK(ResiliencePokemon_AI)
	call MSim_IsInFarAbilityList
	pop bc
	ret c
	ld e, 1 << MSIM_E_ORB_HALF_F
.got_change
	ld a, e
	call MSim_SetupItems.shift
	ld hl, wMSimFlags8
	or [hl]
	ld [hl], a
	ret

MSim_TurnEndItems:
; After the turn-end abilities: Harvest regrows a used Berry (always in the
; sun, else every other turn: it's 50%), a Berry is eaten (HP ones below half
; HP, status ones when the mon has that status) and Unburden goes off;
; Tenacity cures on the 3rd turn (it's 1/3 a turn).
	ld c, 0
	call .side
	ld c, 1
.side
	; Tenacity
	ld a, 1 << MSIM_E_TENACITY_F
	call MSim_SetupItems.shift
	ld hl, wMSimFlags5
	and [hl]
	jr z, .harvest
	ld a, [wMSimTurns]
	cp MSIM_MAX_TURNS - 2 ; (the 3rd end of turn)
	call z, .cure
.harvest
	ld a, [wMSimFlags6]
	ld b, a
	ld a, 1 << MSIM_E_HARVEST_F
	call MSim_SetupItems.shift
	and b
	jr z, .eat
	ld a, 1 << MSIM_E_BERRY_F
	call MSim_SetupItems.shift
	and b
	jr nz, .eat ; still has it
	ld a, [wMSimWeatherTurns]
	and a
	jr z, .no_sun
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .regrow
.no_sun
	ld a, [wMSimTurns]
	and 1
	jr z, .eat
.regrow
	ld a, 1 << MSIM_E_BERRY_F
	call MSim_SetupItems.shift
	ld hl, wMSimFlags6
	or [hl]
	ld [hl], a
.eat
	ld a, [wMSimFlags6]
	ld b, a
	ld a, 1 << MSIM_E_BERRY_F
	call MSim_SetupItems.shift
	and b
	ret z
	ld a, c
	call MSim_BerryItem
	and a
	ret z
	push bc
	ld b, a
	callfar GetItemHeldEffect ; b = effect, c = its value
	ld a, b
	ld e, c
	pop bc
	cp HELD_BERRY
	jr z, .hp_berry
	cp HELD_BERRY_4TH
	jr z, .hp_berry
	cp HELD_BERRY_3RD
	jr z, .hp_berry
	; a status Berry: cures its status (MSim_TurnEndStatusMask)
	push bc
	ld b, a
	ld hl, HeldStatusHealingEffects
	ld d, BANK(HeldStatusHealingEffects)
.find
	ld a, d
	push de
	call GetFarByte
	pop de
	inc hl
	cp -1
	jr z, .pop_none
	cp b
	jr z, .found
	inc hl
	jr .find
.found
	ld a, d
	call GetFarByte
	pop bc
	ld b, a
	call MSim_SideStatus
	and b
	ret z
	call .cure
	jr .eaten
.pop_none
	pop bc
	ret

.hp_berry
	; below half its max HP?
	push bc
	ld d, a
	ld a, c
	and a
	ld hl, wMSimEnemyHP
	ld bc, wEnemyMonMaxHP
	jr z, .got_hp
	ld hl, wMSimPlayerHP
	ld bc, wBattleMonMaxHP
.got_hp
	push de
	ld a, [hli]
	ld d, a
	ld e, [hl] ; de = HP
	sla e
	rl d ; * 2
	ld a, [bc]
	ld h, a
	inc bc
	ld a, [bc]
	ld l, a ; hl = max HP
	ld a, e
	sub l
	ld a, d
	sbc h
	pop de
	pop bc
	ret nc ; not below half
	; the amount
	push bc
	ld a, c
	and a
	ld a, d
	ld hl, wEnemyMonMaxHP
	jr z, .got_max
	ld hl, wBattleMonMaxHP
.got_max
	cp HELD_BERRY
	jr z, .fixed
	ld b, [hl]
	inc hl
	ld c, [hl]
	cp HELD_BERRY_4TH
	jr z, .quarter
	; a third
	ld h, b
	ld l, c
	ld bc, 0
.third
	ld a, l
	sub 3
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	jr c, .got_amount
	inc bc
	jr .third
.quarter
	srl b
	rr c
	srl b
	rr c
	jr .got_amount
.fixed
	ld b, 0
	ld c, e
.got_amount
	ld a, b
	or c
	jr nz, .heal
	inc c
.heal
	pop de ; e = side
	push de
	ld a, e
	and a
	jr nz, .heal_player
	call MSim_HealEnemy
	jr .healed
.heal_player
	call MSim_HealPlayer
.healed
	pop bc
.eaten
	ld a, 1 << MSIM_E_BERRY_F
	call MSim_SetupItems.shift
	cpl
	ld hl, wMSimFlags6
	and [hl]
	ld [hl], a
	ld a, c
	jmp MSim_LostItem

.cure
; side c: its status counts as cured (and it wakes up)
	ld a, 1 << MSIM_E_CURED_F
	call MSim_SetupItems.shift
	ld hl, wMSimFlags3
	or [hl]
	ld [hl], a
	xor a
	dec c
	inc c
	jr nz, .player_awake
	ld [wMSimEnemySleep], a
	ret
.player_awake
	ld [wMSimPlayerSleep], a
	ret

MSim_SideStatus:
; c = side: a = its status as the sim sees it (0 once cured). Preserves bc.
	ld a, 1 << MSIM_E_CURED_F
	call MSim_SetupItems.shift
	ld hl, wMSimFlags3
	and [hl]
	ld a, 0
	ret nz
	dec c
	inc c
	ld a, [wEnemyMonStatus]
	ret z
	ld a, [wBattleMonStatus]
	and a
	ret nz
	; a status inflicted in the sim
	push bc
	ld a, [wMSimInflict]
	ld c, a
	ld b, 0
	and 1 << MSIM_INF_PSN_F | 1 << MSIM_INF_TOX_F
	jr z, .not_psn
	set PSN, b
.not_psn
	bit MSIM_INF_BRN_F, c
	jr z, .not_brn
	set BRN, b
.not_brn
	bit MSIM_INF_PAR_F, c
	jr z, .not_par
	set PAR, b
.not_par
	bit MSIM_INF_SLP_F, c
	jr z, .not_slp
	inc b ; (a sleep count)
.not_slp
	ld a, b
	pop bc
	ret

MSim_SetupTurnEnd:
; wMSimFlags4 / wMSimFlags5 for both mons' turn-end abilities (by the
; weather now; not while Neutralizing Gas suppresses them).
	; (clear the last run's bits: they were only ever set; a switch-in's
	; Speed Boost skip for this run stays)
	ld hl, wMSimFlags5
	ld a, [hl]
	and 1 << MSIM_E_SB_SKIP_F
	ld [hl], a
	ld a, [wEnemyMonSpecies]
	ld c, a
	call .bits
	ld a, b
	ld [wMSimFlags4], a
	ld a, [wBattleMonSpecies]
	ld c, a
	call .bits
	sla b
	ld a, [wMSimFlags4]
	or b
	ld [wMSimFlags4], a
	; Poison Heal
	ld hl, wMSimFlags5
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, PoisonHealPokemon
	ld d, BANK(PoisonHealPokemon)
	call MSim_IsInFarAbilityList
	pop hl
	jr nc, .player_poison_heal
	set MSIM_E_POISON_HEAL_F, [hl]
.player_poison_heal
	ld a, [wBattleMonSpecies]
	push hl
	ld hl, PoisonHealPokemon
	ld d, BANK(PoisonHealPokemon)
	call MSim_IsInFarAbilityList
	pop hl
	jr nc, .speed_boost
	set MSIM_P_POISON_HEAL_F, [hl]
.speed_boost
	; Speed Boost
	xor a
	ld [wMSimSpeedSteps], a
	ld a, [wEnemyMonSpecies]
	newfarcall IsSpeedBoostSpecies
	jr nc, .player_speed_boost
	set MSIM_E_SPEED_BOOST_F, [hl]
.player_speed_boost
	ld a, [wBattleMonSpecies]
	newfarcall IsSpeedBoostSpecies
	ret nc
	set MSIM_P_SPEED_BOOST_F, [hl]
	ret

.bits
; c = species: b = its bits (in the enemy's positions).
	ld b, 0
	ld a, c
	ld hl, RecoveryPokemon
	ld d, BANK(RecoveryPokemon)
	call MSim_IsInFarAbilityList
	jr c, .heal
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	jr z, .rain
	cp WEATHER_SNOW
	jr z, .snow
	cp WEATHER_SANDSTORM
	jr z, .sand
	cp WEATHER_SUN
	ret nz
	ld a, c
	ld hl, SolarPowerHPLossPokemon
	ld d, BANK(SolarPowerHPLossPokemon)
	call MSim_IsInFarAbilityList
	jr c, .solar
	ld a, c
	ld hl, PhotosynthesisPokemon
	ld d, BANK(PhotosynthesisPokemon)
	jr .weather_heal
.rain
	ld a, c
	ld hl, HydrationPokemon
	ld d, BANK(HydrationPokemon)
	call MSim_IsInFarAbilityList
	jr c, .hydration
	ld a, c
	ld hl, RainDishPokemon
	ld d, BANK(RainDishPokemon)
	jr .weather_heal
.snow
	ld a, c
	ld hl, IceBodyPokemon
	ld d, BANK(IceBodyPokemon)
	jr .weather_heal
.sand
	ld a, c
	ld hl, SandBodyPokemon
	ld d, BANK(SandBodyPokemon)
.weather_heal
	call MSim_IsInFarAbilityList
	ret nc
	ld b, 1 << MSIM_E_TE_HEAL_F | 1 << MSIM_E_TE_WEATHER_F
	ret
.heal
	ld b, 1 << MSIM_E_TE_HEAL_F
	ret
.hydration
	ld b, 1 << MSIM_E_TE_HYDRATION_F | 1 << MSIM_E_TE_WEATHER_F
	ret
.solar
	ld b, 1 << MSIM_E_TE_SOLAR_F | 1 << MSIM_E_TE_WEATHER_F
	ret

MSim_EnemyWeather:
; Carry if this turn's weather damage KOs the enemy's mon.
	ld a, [wMSimFlags2]
	bit MSIM_E_MAGIC_GUARD_F, a
	jr nz, MSim_WeatherImmune
	ld a, [wEnemyMonSpecies]
	newfarcall IsSandImmuneSpecies ; (Overcoat, Ultimate)
	jr c, MSim_WeatherImmune
	ld hl, wEnemyMonType1
	call MSim_WeatherImmuneTypes
	jr c, MSim_WeatherImmune
	ld a, 4
	call MSim_EnemyMaxShare
	jmp MSim_SubtractEnemyHP

MSim_PlayerWeather:
; Carry if this turn's weather damage KOs the player's mon.
	ld a, [wMSimFlags2]
	bit MSIM_P_MAGIC_GUARD_F, a
	jr nz, MSim_WeatherImmune
	ld a, [wBattleMonSpecies]
	newfarcall IsSandImmuneSpecies ; (Overcoat, Ultimate)
	jr c, MSim_WeatherImmune
	ld hl, wBattleMonType1
	call MSim_WeatherImmuneTypes
	jr c, MSim_WeatherImmune
	ld a, 4
	call MSim_PlayerMaxShare
	jmp MSim_SubtractPlayerHP

MSim_WeatherImmune:
	and a
	ret

MSim_WeatherImmuneTypes:
; hl = a mon's two types. Carry if they're immune to sandstorm (Rock, Ground,
; Steel).
	ld a, [hli]
	call .sand
	ret c
	ld a, [hl]
.sand
	cp ROCK
	jr z, .yes
	cp GROUND
	jr z, .yes
	cp STEEL
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

MSim_HealEnemy:
; HP += bc, up to the max.
	ld hl, wMSimEnemyHP
	ld de, wEnemyMonMaxHP
	jr MSim_HealHP

MSim_HealPlayer:
	ld hl, wMSimPlayerHP
	ld de, wBattleMonMaxHP
	; fallthrough

MSim_HealHP:
; [hl] += bc, capped at [de] (big-endian words).
	push hl
	inc hl
	ld a, [hl]
	add c
	ld c, a
	dec hl
	ld a, [hl]
	adc b
	ld b, a
	jr c, .cap
	inc de
	ld a, [de]
	sub c
	dec de
	ld a, [de]
	sbc b
	jr c, .cap
	pop hl
	ld [hl], b
	inc hl
	ld [hl], c
	ret
.cap
	pop hl
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hl], a
	ret

MSim_EnemyMaxShare:
; bc = the enemy mon's max HP >> a (at least 1).
	ld hl, wEnemyMonMaxHP
	jr MSim_HLMaxShare

MSim_PlayerMaxShare:
	ld hl, wBattleMonMaxHP
	; fallthrough

MSim_HLMaxShare:
	ld b, [hl]
	inc hl
	ld c, [hl]
.loop
	srl b
	rr c
	dec a
	jr nz, .loop
	ld a, b
	or c
	ret nz
	inc c
	ret

MSim_MultiplyBC:
; bc *= a (a >= 1).
	ld h, b
	ld l, c
	dec a
	ret z
.loop
	add hl, bc
	dec a
	jr nz, .loop
	ld b, h
	ld c, l
	ret


MSim_RunBest:
; MSim_Run from the current HP (a win must also hold against
; the player setting up: MSim_RunVsSetup). If that loses and the enemy's
; mon has a usable boosting move, try setting up first (MSim_RunBoost).
; Carry if either way wins.
	call MSim_SaveStart
	call MSim_RunVsSetup
	ret c

	; asleep for more than this turn: it can't boost first
	ld a, [wEnemyMonStatus]
	and SLP_MASK
	cp 2
	jr nc, .no
	call MSim_FindBoost
	jr nc, .no
	push hl
	call MSim_RunBoost
	pop hl
	ret nc
	; a win must also hold if the player's mon sets up too
	jmp MSim_BoostVsPlayerSetup

.no
	and a
	ret

MSim_SaveStart:
; wMSimStartHP and wMSimStartRecharge = the HP and recharge state now: where
; MSim_RunBoost starts each plan from (no own costs paid yet).
	ld hl, wMSimEnemyHP
	ld de, wMSimStartHP
	ld bc, 4
	call CopyBytes
	ld a, [wMSimRecharge]
	ld [wMSimStartRecharge], a
	jr MSim_NoOwnCost

MSim_RestartHP:
; Both sides' HP back to wMSimStartHP, with no own costs paid.
	ld hl, wMSimStartHP
	ld de, wMSimEnemyHP
	ld bc, 4
	call CopyBytes
MSim_NoOwnCost:
	xor a
	ld [wMSimEnemyOwnCost], a
	ld [wMSimEnemyOwnCost + 1], a
	ld [wMSimPlayerOwnCost], a
	ld [wMSimPlayerOwnCost + 1], a
	ret

MSim_RunHealBoost:
; MSim_RunBoost, healing on the first turn instead of boosting.
	ld a, TRUE
	jr MSim_RunBoostPlans

MSim_RunBoost:
; hl = stat stage changes (MSim_BoostEffects). Play out "set up, then fight"
; from wMSimStartHP / wMSimStartRecharge, for N = 1 .. MSIM_MAX_BOOSTS boosts,
; stopping at the first N that wins. The enemy boosts on the first turn; on
; each setup turn after that it boosts again, or heals instead when
; MSim_EnemyShouldHeal says so (or sleeps / recharges), or stops setting up
; as soon as its hit KOs. After its N boosts it fights (MSim_Run). The player
; attacks (or heals) every turn, hitting the boosted mon if it's slower. A
; bigger plan is only tried when this one lost the fight after all its
; boosts (otherwise it would play out the same), and left the player with
; less HP than the plan before (more setup has stopped paying). Carry if a
; plan wins.
; Leaves the enemy's stats raised.
	xor a
	; fallthrough

MSim_RunBoostPlans:
	ld [wMSimBoostFirstHeal], a
	; Growth raises both attacking stats by two stages in sunlight.
	dec hl
	ld a, [hli] ; the effect before the stat changes
	cp EFFECT_GROWTH
	jr nz, .got_changes
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr nz, .got_changes
	ld hl, .sun_growth
.got_changes
	ld a, l
	ld [wMSimBoostPtr], a
	ld a, h
	ld [wMSimBoostPtr + 1], a
	ld hl, wEnemyStatLevels
	ld de, wMSimSavedBoostLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_ToSaveBank
	ld a, $ff
	ld [wMSimBoostPlayerLeft], a
	ld [wMSimBoostPlayerLeft + 1], a
	ld a, 1
	ld [wMSimBoostsPlanned], a
	ld [wMSimBoostsLeft], a
	ldh [hBattleTurn], a
	callfar CalcEnemyStats
	call MSim_ComputeHits
	call MSim_SetupSides
	call MSim_RestartHP
	ld a, [wMSimStartRecharge]
	ld [wMSimRecharge], a
	ld a, MSIM_MAX_TURNS
	ld [wMSimTurns], a
	xor a
	ld [wMSimT1Kind], a
	ld a, [wMSimBoostFirstHeal]
	and a
	jr nz, .first_heal
	; awake to boost (MSim_RunBest: asleep for no more than this turn)
	xor a
	ld [wMSimEnemySleep], a
	jr .boost_turn

.first_heal
	ld a, MSIM_T1_HEAL
	ld [wMSimT1Kind], a
	call MSim_ChooseActions
	call MSim_PlayTurn
	push af
	xor a
	ld [wMSimT1Kind], a
	pop af
	and a
	jr nz, .turn_result
	; fallthrough

; (A plan with more boosts plays the same turns until this one's last boost:
; it goes on from there, MSim_BoostCheckpoint. When this one ends before that,
; by losing or by fighting early, so would every bigger plan, so there are no
; more.)
.setup_turn
	ld hl, wMSimTurns
	dec [hl]
	jmp z, .no ; out of turns while setting up
	call MSim_ChooseActions
	; its hit KOs now: stop setting up and fight
	ld hl, wMSimEnemyHit
	ld de, wMSimPlayerHP
	call MSim_WordGE
	jr c, .last_fight
	; it heals instead, or it can't act (asleep, recharging): a plain turn
	ld a, [wMSimFlags3]
	bit MSIM_E_HEALS_F, a
	jr nz, .plain_turn
	ld a, [wMSimEnemySleep]
	and a
	jr nz, .plain_turn
	ld a, [wMSimRecharge]
	bit MSIM_E_RECHARGING_F, a
	jr z, .boost_chosen
.plain_turn
	call MSim_PlayTurn
	and a
	jr z, .setup_turn
.turn_result
	cp MSIM_ENEMY_WINS
	jmp nz, .no ; it went down while setting up
	scf
	ret

.boost_turn
	call MSim_ChooseActions
.boost_chosen
	; a boost that would raise nothing more: fight now, and no bigger plans
	call MSim_BoostUseful
	jr c, .boost
.last_fight
	ld a, MSIM_MAX_BOOSTS
	ld [wMSimBoostsPlanned], a
	jr .fight
.boost
	ld hl, wMSimRecharge ; (its boost: the player's Sucker Punch fails)
	set MSIM_E_FIRST_THIS_F, [hl]
	; the player hits first (priority, or faster): then the boost
	ld a, [wMSimFlags]
	bit MSIM_P_PRIO_THIS_F, a
	jr nz, .player_first
	bit MSIM_E_FASTER_F, a
	jr z, .player_first
	; the boost first: the player then hits the boosted mon
	call MSim_RaiseBoost
	call MSim_ChooseActions
	call MSim_PlayerActs
	and a
	jr nz, .turn_result
	jr .boost_residual
.player_first
	call MSim_PlayerActs
	and a
	jr nz, .turn_result
	call MSim_RaiseBoost
.boost_residual
	call MSim_EnemyResidual
	and a
	jr nz, .turn_result
	call MSim_EndOfTurn
	and a
	jr nz, .turn_result
	ld hl, wMSimBoostsLeft
	dec [hl]
	jr nz, .setup_turn
	; the fight starts next turn
	xor a
	call MSim_BoostCheckpoint
	ld hl, wMSimTurns
	dec [hl]
	jr z, .no
.fight
	; (the turns go on counting: a win's turns count the set-up ones too)
	call MSim_RunOn
	ret c
	; one more boost only while more boosts leave the player with less HP
	ld hl, wMSimPlayerHP
	ld de, wMSimBoostPlayerLeft
	call MSim_WordGE
	jr c, .no
	ld hl, wMSimPlayerHP
	ld de, wMSimBoostPlayerLeft
	call MSim_CopyWord
	ld hl, wMSimBoostsPlanned
	ld a, [hl]
	cp MSIM_MAX_BOOSTS
	jr nc, .no
	inc [hl]
	ld a, 1
	ld [wMSimBoostsLeft], a
	call MSim_BoostCheckpoint
	jmp .setup_turn
.no
	and a
	ret

.sun_growth
	db 2, 0, 0, 2, 0 ; Attack, Defense, Speed, Sp. Atk, Sp. Def

MSim_BoostCheckpoint:
; a = 0: keep the state of the run after a plan's last boost, for the plan with
; one more; else go back to it. (Not the plan's own variables:
; wMSimBoostsPlanned .. wMSimBoostPlayerLeft.)
	assert wMSimBoostsPlanned - wMSimEnemyHP + wMSimPlayerBoostPtr - wMSimEnemyGWDmg + wMSimLuckNext + 1 - wMSimPStatusThis + 1 + 4 == wMSimSavedCheckpointEnd - wMSimSavedCheckpoint
	ld de, wMSimSavedCheckpoint
	ld hl, wMSimEnemyHP
	ld c, wMSimBoostsPlanned - wMSimEnemyHP
	call .copy
	ld hl, wMSimEnemyGWDmg
	ld c, wMSimPlayerBoostPtr - wMSimEnemyGWDmg
	call .copy
	ld hl, wMSimPStatusThis
	ld c, wMSimLuckNext + 1 - wMSimPStatusThis
	call .copy
	ld hl, wMSimPlayerBoostTurns
	ld c, 1
	call .copy
	assert wMSimPlayerOwnCost == wMSimEnemyOwnCost + 2
	ld hl, wMSimEnemyOwnCost
	ld c, 4
	; fallthrough

.copy
; (in WRAM0, so only the save's bank is needed)
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMSimSavedCheckpoint)
	ldh [rSVBK], a
	ld a, b
	and a
	jr nz, .load
.store
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .store
	jr .copied
.load
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .load
.copied
	pop af
	ldh [rSVBK], a
	ld a, b
	ret

MSim_BoostUseful:
; Carry if wMSimBoostPtr's changes would raise a stat stage that isn't maxed
; (and Belly Drum's HP cost can be paid).
	ld hl, wMSimBoostPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
.changes ; (hl)
	call MSim_IsBellyDrum
	jr nz, .not_belly_drum
	ld de, wMSimEnemyHP
	newfarcall MSim_EnemyCanPayHalf
	ret nc
.not_belly_drum
	ld de, wEnemyStatLevels
	ld c, NUM_BATTLE_STATS
.loop
	ld a, [hli]
	dec a
	add a
	jr c, .next ; 0 or lowered (Curse's Speed)
	ld a, [de]
	cp MAX_STAT_LEVEL
	ret c
.next
	inc de
	dec c
	jr nz, .loop
	and a
	ret

MSim_IsBellyDrum:
; z if hl (the stat changes of an MSim_BoostEffects entry, or .sun_growth) are
; Belly Drum's: no other has their low byte.
	ld a, l
	cp LOW(MSim_BellyDrumChanges)
	ret
	assert LOW(MSim_BellyDrumChanges) != LOW(MSim_RunBoostPlans.sun_growth)
	assert MSim_BellyDrumChanges.end - MSim_BoostEffects <= 256

MSim_RaiseBoost:
; Raise the enemy's stat stages by wMSimBoostPtr's changes (up to
; MAX_STAT_LEVEL), then work out its stats, both sides' hits and who's
; faster again (Belly Drum: after paying half its max HP). (The per-side state
; of the run stays.)
	ld hl, wMSimBoostPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call MSim_IsBellyDrum
	jr nz, .raise_stats
	push hl
	ld a, 1
	call MSim_EnemyMaxShare
	call MSim_SubtractEnemyHP ; (MSim_BoostUseful: it has more)
	pop hl
.raise_stats
	ld de, wEnemyStatLevels
	ld c, NUM_BATTLE_STATS
.raise
	ld a, [de]
	add [hl]
	cp MAX_STAT_LEVEL + 1
	jr c, .got_level
	ld a, MAX_STAT_LEVEL
.got_level
	and a
	jr nz, .in_range
	inc a ; (at -6 already)
.in_range
	ld [de], a
	inc de
	inc hl
	dec c
	jr nz, .raise
	ld a, 1
	ldh [hBattleTurn], a
	callfar CalcEnemyStats
	; its own hits: Attack, Sp. Atk, or Defense (Body Press)
	ld hl, wMSimBoostPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	ld a, [hli] ; Attack
	or [hl] ; Defense
	inc hl
	inc hl
	or [hl] ; Sp. Atk
	call nz, MSim_ComputeEnemyHits
	pop hl
	; the player's hits: Defense, Sp. Def
	inc hl
	ld a, [hli] ; Defense
	inc hl
	inc hl
	or [hl] ; Sp. Def
	call nz, MSim_ComputePlayerHits
	call MSim_ComputeSpeed
	jmp MSim_RecheckSpeed

MSim_RunReset:
; b = the move's effect: EFFECT_RESET_STATS (Haze: both sides' stat stages
; back to normal) or EFFECT_FORCE_SWITCH (Roar / Whirlwind: the mon it drags
; in is taken as this one without its boosts). wMSimStartHP = the HP to start
; from. On the first turn the player still attacks: with its boosts if it
; goes first (always against Roar / Whirlwind, which go last), else without.
; Then MSim_Run. Carry if the enemy wins; else a = 1 if it lived to use the
; move, 0 if the player's first hit KO'd it.
	push bc
	call MSim_RestartHP
	call MSim_ChooseActions
	ld hl, wMSimRecharge ; (a status move: the player's Sucker Punch fails)
	set MSIM_E_FIRST_THIS_F, [hl]
	pop bc
	ld a, b
	cp EFFECT_FORCE_SWITCH
	jr z, .player_first
	; Haze has priority: the player only goes first with priority and speed
	ld a, [wMSimFlags]
	bit MSIM_P_PRIO_THIS_F, a
	jr z, .reset_first
	bit MSIM_E_FASTER_F, a
	jr nz, .reset_first
.player_first
	push bc
	call MSim_PlayerActs
	pop bc
	cp MSIM_PLAYER_WINS
	jr z, .fainted
	call .reset
	jr .end_of_turn

.reset_first
	call .reset
	call MSim_ChooseActions
	call MSim_PlayerActs
	cp MSIM_PLAYER_WINS
	jr z, .lost
.end_of_turn
	call MSim_EnemyResidual
	cp MSIM_PLAYER_WINS
	jr z, .lost
	call MSim_EndOfTurn
	and a
	jr z, .fight
	cp MSIM_ENEMY_WINS
	jr nz, .lost
	scf
	ret

.fight
	xor a
	ld [wMSimT1Kind], a
	call MSim_Run
	ret c
.lost
	ld a, 1
	and a
	ret

.fainted
	xor a
	ret

.reset
; (b = the effect) Stat stages back to normal, stats and damages again.
	push bc
	ld hl, wPlayerStatLevels
	call .normal_levels
	xor a
	ldh [hBattleTurn], a
	callfar CalcPlayerStats
	pop bc
	ld a, b
	cp EFFECT_RESET_STATS
	jr nz, .damages
	ld hl, wEnemyStatLevels
	call .normal_levels
	ld a, 1
	ldh [hBattleTurn], a
	callfar CalcEnemyStats
.damages
	jmp MSim_ComputeDamages

.normal_levels
	ld a, BASE_STAT_LEVEL
	ld c, MSIM_SAVED_LEVELS_LENGTH
.level_loop
	ld [hli], a
	dec c
	jr nz, .level_loop
	ret

MSim_ResetUseful:
; b = EFFECT_RESET_STATS or EFFECT_FORCE_SWITCH. Carry if using it now
; would undo something: the player's raised stat stages (Haze: or the
; enemy's lowered ones). Roar / Whirlwind need another mon for the player
; to switch to, and fail on Suction Cups. Not while the enemy's mon is asleep
; for more than this turn, nor against Ultimate (neither works on it).
; Preserves b.
	ld a, [wBattleMonSpecies]
	call IsUltimateSpecies
	jr c, .no
	ld a, [wEnemyMonStatus]
	and SLP_MASK
	cp 2
	jr nc, .no
	ld a, b
	cp EFFECT_FORCE_SWITCH
	jr nz, .levels
	ld a, [wBattleMonSpecies]
	newfarcall IsSuctionCupsSpecies
	jr c, .no
	call MSim_PlayerHasBench
	jr nc, .no
.levels
	ld hl, wPlayerStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
.player
	ld a, [hli]
	cp BASE_STAT_LEVEL + 1
	jr nc, .yes
	dec c
	jr nz, .player
	ld a, b
	cp EFFECT_RESET_STATS
	jr nz, .no
	ld hl, wEnemyStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
.enemy
	ld a, [hli]
	cp BASE_STAT_LEVEL
	ret c ; lowered
	dec c
	jr nz, .enemy
.no
	and a
	ret
.yes
	scf
	ret

MSim_PlayerHasBench:
; Carry if the player has another mon that can still fight. Preserves b.
	ld a, [wPartyCount]
	ld c, a
	ld e, 0
	ld hl, wPartyMon1HP
.loop
	ld a, [wCurBattleMon]
	cp e
	jr z, .next
	ld a, [hli]
	or [hl]
	dec hl
	jr z, .next
	scf
	ret
.next
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	inc e
	dec c
	jr nz, .loop
	and a
	ret

MSim_PlayerBoostThreat:
; a = 255 if the player's mon is set up to sweep (Attack, Sp. Atk, Speed or
; evasion at +2 or more), else 0. Preserves bc.
	ld hl, wPlayerAtkLevel
	call .high
	ld hl, wPlayerSAtkLevel
	call .high
	ld hl, wPlayerSpdLevel
	call .high
	ld hl, wPlayerEvaLevel
	call .high
	xor a
	ret
.high
	ld a, [hl]
	cp BASE_STAT_LEVEL + 2
	ret c
	pop hl ; (out of the caller)
	ld a, 255
	ret

MSim_FindBoost:
; Carry and hl = the stat changes (Atk, Def, Spe, SpA, SpD) of the enemy
; mon's first usable boosting move (MSim_FirstBoost).
; (none with Contrary: they would lower its stats)
	ld a, [wEnemyMonSpecies]
	newfarcall IsContrarySpecies
	ccf
	ret nc
	; nor when it can't use status moves, or is locked into a move
	newfarcall MSim_StatusMovesBlocked
	ccf
	ret nc
	ld a, [wEnemySubStatus5]
	and 1 << SUBSTATUS_ENCORED
	ret nz ; (carry clear)
	xor a
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	; fallthrough

MSim_FirstBoost:
; a = side, hl = its mon's moves, de = their PP. Carry and hl = the stat
; changes of its first usable boosting move: the first that raises an
; attacking stat, if any.
	ld [wMSimSide], a
	xor a
	ld [wCurDamage], a ; (free scratch: the first defensive one)
	ld b, NUM_MOVES
.loop
	ld a, [hli]
	and a
	jr z, .none
	ld c, a
	ld a, [de]
	inc de
	and PP_MASK
	jr z, .next
	newfarcall MSim_SideMoveDisabled
	jr z, .next
	push hl
	push de
	push bc
	ld a, c
	newfarcall MoveData_GetEffect
	ld c, a
	call MSim_BoostEntry
	pop bc
	pop de
	jr nc, .next_pop
	push hl
	ld a, [hli] ; Attack
	inc hl
	inc hl
	or [hl] ; Sp. Atk
	pop hl
	jr nz, .found
	ld a, [wCurDamage]
	and a
	jr nz, .next_pop
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
.next_pop
	pop hl
.next
	dec b
	jr nz, .loop
.none
	ld a, [wCurDamage + 1]
	ld l, a
	ld a, [wCurDamage]
	ld h, a
	add $ff ; carry if there's one
	ret
.found
	pop de ; (hl stays the table entry)
	scf
	ret

MSim_BoostEntry:
; c = the effect of a move of side wMSimSide's mon. Carry and hl = its stat
; changes in MSim_BoostEffects if it's a boosting move (a Ghost's Curse
; isn't).
	ld a, c
	cp EFFECT_CURSE
	jr nz, .find_effect
	newfarcall MSim_SideIsGhost
	ccf
	ret nc
.find_effect
	ld hl, MSim_BoostEffects
.find
	ld a, [hli]
	cp -1
	ret z ; (no carry)
	cp c
	scf
	ret z
	ld de, NUM_BATTLE_STATS
	add hl, de
	jr .find

MSim_BoostEffects:
; effect, then stat stage changes: Attack, Defense, Speed, Sp. Atk, Sp. Def
	db EFFECT_ATTACK_UP_2,  2, 0, 0, 0, 0 ; Swords Dance
	db EFFECT_SP_ATK_UP_2,  0, 0, 0, 2, 0 ; Nasty Plot
	db EFFECT_SPEED_UP_2,   0, 0, 2, 0, 0 ; Agility
	db EFFECT_SP_DEF_UP_2,  0, 0, 0, 0, 2 ; Amnesia
	db EFFECT_DRAGON_DANCE, 1, 0, 1, 0, 0
	db EFFECT_CALM_MIND,    0, 0, 0, 1, 1
	db EFFECT_BULK_UP,      1, 1, 0, 0, 0
	db EFFECT_QUIVER_DANCE, 0, 0, 1, 1, 1
	db EFFECT_GROWTH,       1, 0, 0, 1, 0
	db EFFECT_WORK_UP,      1, 0, 0, 1, 0
	db EFFECT_HONE_CLAWS,   1, 0, 0, 0, 0 ; (and +1 Accuracy)
	db EFFECT_MYSTIC_DANCE, 0, 0, 1, 1, 0
	db EFFECT_FURY_DRIVE,   2, -1, 2, 2, -1 ; Shell Smash
	db EFFECT_BELLY_DRUM
MSim_BellyDrumChanges: ; (and half the max HP: MSim_RaiseBoost)
	db 12, 0, 0, 0, 0
	db EFFECT_CURSE,        1, 1, -1, 0, 0
	db EFFECT_BARRIER,      0, 1, 0, 0, 1
	db EFFECT_DEFENSE_UP,   0, 1, 0, 0, 0 ; Harden
	db EFFECT_DEFENSE_CURL, 0, 1, 0, 0, 0
	db -1
.end

; ===== Move choice by simulation =====
;
; After the scoring layers (and AI_DismissImmuneMoves), every move the AI
; would consider (score within 20 of its favourite) is played out: "use this
; move now, then play on as in MSim_Run". Damaging moves hit with their own
; damage and priority; boosting moves set up (MSim_RunBoost: one or more
; boosts, healing in between, the player hitting each turn); healing moves
; heal (only when MSim_EnemyShouldHeal would), then fight, or set up if
; fighting straight away loses; sleep, poison, bad poison, burn, paralysis and Leech
; Seed are inflicted on the player's mon (when they can work). If any move
; wins, the quickest winners (1st pass only: an attack that can miss still
; has to win after a miss), then those that keep the most HP (100%-accurate
; moves first) get score 1 and every other usable move at least 21. If none
; wins, the move that takes the most HP off the player gets a small nudge.
; Boosting and status moves are only played out when no attack (or heal)
; wins; a boost whose stats are all maxed never is.

AI_MoveChoiceFinal:
; Farcalled by AIChooseMove after NormalizeAIMoveScores.
	farcall AI_DismissImmuneMoves
	; fallthrough

AI_SimMoveChoice:
	call MSim_Begin
	call MSim_SetupActive
	; (AI_MatchupSwitch reuses these hits this turn: MSim_SetupActiveCached)
	ld a, MSIM_HITS_ACTIVE_SLOT
	call MSim_HitsStore
	ld a, 1
	ld [wMSimActiveCached], a

	; d = the lowest score of a usable move
	ld d, $fe
	ld c, 0
.find_min
	call .slot
	jr z, .min_done
	call .unusable
	jr c, .next_min
	ld a, [hl]
	cp d
	jr nc, .next_min
	ld d, a
.next_min
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .find_min
.min_done
	; d = the cutoff: lowest + 20 (at most $fe)
	ld a, d
	add 20
	jr c, .cap
	cp $fe
	jr c, .got_cutoff
.cap
	ld a, $fe
.got_cutoff
	ld d, a

	xor a
	ld [wMSimBestKey], a
	ld [wMSimBestTurns], a
	ld [wMSimBestMask], a
	ld [wMSimBestDealt], a
	ld hl, wMSimSlotKeys
	ld c, 2 * NUM_MOVES ; (and wMSimSlotDealt)
.clear_slots
	ld [hli], a
	dec c
	jr nz, .clear_slots
	ld [wMSimSlotGamble], a
	dec a
	ld [wMSimDealtIndex], a
	; 1st pass: attacks (and heals); 2nd pass, only if none of those wins:
	; boosting and status moves. Setting up when attacking already wins just
	; gives the player time (to heal, switch or set up itself).
	ld hl, wMSimMode
	res MSIM_MODE_SETUP_F, [hl]
.pass
	ld c, 0
.eval_loop
	call .slot
	jr z, .evaluated
	call .unusable
	jr c, .eval_next
	ld a, [hl]
	cp d
	jr nc, .eval_next
	push bc
	push de
	call MSim_EvalSlot
	pop de
	pop bc
	jr nc, .loses
	; a winner: the quickest wins first (fewer turns for the player's crits,
	; heals and switches), then the best key; in the 2nd pass (set-up and
	; status plans) only the key counts. Only the quickest keep their key
	; (MSim_NearEqualWinners).
	ld e, a
	ld a, [wMSimMode]
	bit MSIM_MODE_SETUP_F, a
	ld a, 0
	jr nz, .got_turns
	ld a, [wMSimWinTurns]
.got_turns
	ld hl, wMSimBestTurns
	cp [hl]
	jr c, .eval_next ; slower
	jr z, .same_turns
	; quicker than every winner so far: they drop out
	ld [hl], a
	xor a
	ld hl, wMSimSlotKeys
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a ; (NUM_MOVES)
	ld [wMSimBestKey], a
	ld [wMSimBestMask], a
.same_turns
	ld hl, wMSimSlotKeys
	ld b, 0
	add hl, bc
	ld a, e
	ld [hl], a
	ld hl, wMSimBestKey
	cp [hl]
	jr c, .eval_next
	jr z, .add_winner
	ld [hl], a
	xor a
	ld [wMSimBestMask], a
.add_winner
	call .slot_bit
	ld hl, wMSimBestMask
	or [hl]
	ld [hl], a
	jr .eval_next
.loses
	call .note_gamble
	ld hl, wMSimSlotDealt
	ld b, 0
	add hl, bc
	cp [hl]
	jr c, .dealt_kept ; (the 2nd pass doesn't play attacks out)
	ld [hl], a
.dealt_kept
	ld hl, wMSimBestDealt
	cp [hl]
	jr c, .eval_next
	jr z, .eval_next
	ld [hl], a
	ld a, c
	ld [wMSimDealtIndex], a
.eval_next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .eval_loop
.evaluated
	ld hl, wMSimMode
	bit MSIM_MODE_SETUP_F, [hl]
	jr nz, .passes_done
	set MSIM_MODE_SETUP_F, [hl]
	ld a, [wMSimBestMask]
	and a
	jmp z, .pass
.passes_done
	ld hl, wMSimMode
	res MSIM_MODE_SETUP_F, [hl]
	newfarcall MSim_NearEqualWinners
	call MSim_SpeedTieWin
	newfarcall MSim_LuckyWin
	call MSim_End
	call MSim_NearWin

	; a winning move: tell the start-of-turn switch check (AI_MatchupSwitch)
	ld a, [wMSimBestMask]
	and a
	jr z, .no_win_noted
	ld a, [wBattleMonSpecies]
.no_win_noted
	ld [wMSimMoveWinsVs], a
	; (not a sure win: MSim_LuckyWin's move only when nothing else wins)
	ld hl, wMSimBestMask
	ld a, [hl]
	and a
	jr nz, .got_mask
	ld a, [wMSimLuckyMask]
	ld [hl], a
.got_mask

	ld a, [wMSimBestMask]
	and a
	jr z, .no_winner
	ld e, a
	ld c, 0
.apply
	call .slot
	ret z
	ld a, [hl]
	cp $fe
	jr nc, .apply_next
	srl e
	jr nc, .not_best
	ld [hl], 1
	jr .apply_next_e
.not_best
	cp 21
	jr nc, .apply_next_e
	ld [hl], 21
	jr .apply_next_e
.apply_next
	srl e
.apply_next_e
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .apply
	ret

.no_winner
	; nudge the move that does the most damage
	ld a, [wMSimDealtIndex]
	cp $ff
	ret z
	ld c, a
	call .slot
	ld a, [wMSimBestDealt]
	inc a
	jr z, .take_it ; 255: it KOs as it goes down, or it resets a sweeper's boosts
	farjp MSim_NudgeNearBest
.take_it
	ld a, [hl]
	cp $fe
	ret nc
	ld [hl], 1
	ret

.slot
; c = slot: hl = its score; z if the slot is empty.
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld hl, wEnemyAIMoveScores
	add hl, bc
	and a
	ret

.unusable
; c = slot: carry if it's out of PP or disabled (can't win: it can't be
; picked). Preserves bc, hl.
	push hl
	ld hl, wEnemyMonPP
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop hl
	and PP_MASK
	scf
	ret z
	ld a, [wEnemyDisableCount]
	swap a
	and $f
	dec a ; disabled slot, or $ff
	cp c
	scf
	ret z
	and a
	ret

.note_gamble
; c = a losing slot: if it wins unless it misses (MSim_EvalSlot set bit 7),
; note it for MSim_TieNearBest. A gamble played out inside another slot's run
; (Baton Pass) may be noted for that slot, or the next loser: that only keeps
; MSim_TieNearBest from tying. Preserves af, bc.
	ld hl, wMSimSlotGamble
	bit 7, [hl]
	ret z
	res 7, [hl]
	push af
	call .slot_bit
	or [hl]
	ld [hl], a
	pop af
	ret

.slot_bit
; a = 1 << c
	push bc
	ld a, 1
	inc c
.bit_loop
	dec c
	jr z, .bit_done
	add a
	jr .bit_loop
.bit_done
	pop bc
	ret

MSim_EvalSlot:
; c = move slot of the enemy's active mon. Play out "use this move now, then
; play on". Return carry if that wins, with a = key (100%-accurate: 128 +;
; plus half the share of its HP left); else a = the share of the player's
; HP it takes off (0 if the move isn't simulated).
; A Choice holder that isn't locked yet is locked into the move it picks: it
; keeps using that attack, and a status move isn't played out (it would be
; stuck using it).
	call MSim_ChoiceLockSlot
	and a
	jr z, MSim_EvalSlotFree
	dec a
	jr nz, .locked
	ret ; a = 0, no carry
.locked
	ld a, [wCurEnemyMoveNum]
	push af
	ld a, c
	ld [wCurEnemyMoveNum], a
	ld hl, wEnemySubStatus5
	set SUBSTATUS_ENCORED, [hl]
	call MSim_EvalSlotFree
	push af
	ld hl, wEnemySubStatus5
	res SUBSTATUS_ENCORED, [hl]
	; its hits free to use any move again (the next slot's run)
	call MSim_ComputeEnemyHits
	pop de
	pop af
	ld [wCurEnemyMoveNum], a
	push de
	pop af
	ret

MSim_ChoiceLockSlot:
; c = move slot. a = 0: play it out as usual; 1: don't (a status move would
; lock the enemy's Choice holder into it); 2: lock it into this attack.
; Preserves bc.
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr nz, .usual ; (already locked)
	push bc
	ld a, [wEnemyMonItem]
	newfarcall MSim_HoldsChoiceItem ; (engine/battle/ai/matchup_far.asm)
	pop bc
	jr nc, .usual
	push bc
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld de, wEnemyMoveStruct
	call MSim_LoadMove
	pop bc
	; (Trick gives the item away: played out as usual)
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_TRICK
	jr z, .usual
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ld a, 1
	ret z
	inc a
	ret
.usual
	xor a
	ret

MSim_EvalSlotFree:
	ld a, 1
	ld [wMSimCritRobust], a
	push bc
	call MSim_ResetActive
	pop bc
	xor a
	ld [wMSimT1Kind], a
	ld [wMSimInflict], a
	ld [wMSimT1Dmg], a
	ld [wMSimT1Dmg + 1], a
	ld hl, wMSimRecoil
	res MSIM_T1_RECOIL_F, [hl]
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld b, a
	push bc
	ld de, wEnemyMoveStruct
	call MSim_LoadMove
	pop bc
	newfarcall AI_EnemyMoveAccuracy
	push af ; its hit chance
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .non_damaging
	ld a, [wMSimMode]
	bit MSIM_MODE_SETUP_F, a
	jmp nz, .not_simulated ; (1st pass)
	; Counter / Mirror Coat: they hit back after the player's hit
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_COUNTER
	jmp z, .counter
	cp EFFECT_MIRROR_COAT
	jmp z, .mirror_coat
	; Explosion: a trade (engine/battle/ai/sim_moves.asm)
	cp EFFECT_EXPLOSION
	jr nz, .not_explosion
	newfarcall MSim_ExplosionShare
	ld b, a
	jmp .lost
.not_explosion

	; damaging: its own damage and priority on the first turn
	ld a, MSIM_T1_CAPTURE
	ld [wMSimT1Kind], a
	call MSim_EnemyMoveDamage
	ld a, [wMSimT1Kind]
	cp MSIM_T1_CAPTURE
	jmp z, .not_simulated ; no damage at all (immune, or Dream Eater on an awake target)
	; a move that does nothing now isn't played out: it would still "win" if
	; the rest of the fight does (e.g. Dream Eater while the player is awake)
	ld a, [wMSimT1Dmg]
	ld b, a
	ld a, [wMSimT1Dmg + 1]
	or b
	jmp z, .not_simulated
	; the player's mon is out of reach this turn (Fly / Dig)
	newfarcall MSim_T1MissesInAir
	jmp c, .not_simulated
	; locked into it (a Choice item, MSim_EvalSlot): its only hit from now on
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	call nz, MSim_ComputeEnemyHits
	jmp .run

.non_damaging
	newfarcall MSim_StatusMovesBlocked
	jmp c, .not_simulated
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_BATON_PASS
	jr nz, .not_baton_pass
	ld a, [wMSimMode]
	bit MSIM_MODE_SETUP_F, a
	jmp z, .not_simulated ; (1st pass)
	call MSim_BatonPassWins
	jmp nc, .not_simulated
	pop af ; accuracy
	ld a, 1 ; (the lowest key: after any win that doesn't need it)
	scf
	ret
.not_baton_pass
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld c, a
	; boosting move
	xor a
	ld [wMSimSide], a
	call MSim_BoostEntry
	jr nc, .not_boost
	ld a, [wMSimMode]
	bit MSIM_MODE_SETUP_F, a
	jmp z, .not_simulated ; (2nd pass)
	; with Contrary it would lower them instead
	ld a, [wEnemyMonSpecies]
	newfarcall IsContrarySpecies
	jmp c, .not_simulated
	; a boost that raises nothing (its stats are all maxed) isn't played out
	push hl
	call MSim_BoostUseful.changes
	pop hl
	jmp nc, .not_simulated
	push hl
	call MSim_SaveStart
	pop hl
	push hl
	call MSim_RunBoost
	pop hl
	; a win must also hold if the player's mon sets up too
	call c, MSim_BoostVsPlayerSetup
	call MSim_EvalKey
	push af
	call MSim_RestoreEnemy
	pop af
	ld b, a
	jmp nc, .lost
	pop af ; accuracy (boosting moves don't miss)
	ld a, b
	add 128
	scf
	ret

.not_boost
	ld a, c
	cp EFFECT_DESTINY_BOND
	jmp z, .destiny_bond
	cp EFFECT_PERISH_SONG
	jmp z, .perish_song
	cp EFFECT_RESET_STATS
	jmp z, .reset_stats
	cp EFFECT_FORCE_SWITCH
	jmp z, .reset_stats
	cp EFFECT_HEAL
	jmp z, .heal
	cp EFFECT_SLACK_OFF
	jmp z, .heal
	cp EFFECT_WEATHER_HEAL
	jmp z, .heal
	ld a, [wMSimMode]
	bit MSIM_MODE_SETUP_F, a
	jmp z, .not_simulated ; (2nd pass)
	; Taunt, Encore, Disable... (engine/battle/ai/sim_moves.asm)
	push bc
	newfarcall MSim_SimMoveExtra
	pop bc
	jmp nz, .result
	; a weather move: the weather from the start, then play on
	call MSim_WeatherOfEffect
	jmp nz, .weather
	; a first-turn effect that isn't a status (screens...)
	call MSim_T1FieldCode
	jmp nz, .field_run
	call MSim_T1Inflict
	jmp z, .not_simulated
	ld [wMSimT1Effect], a
	ld a, MSIM_T1_STATUS
	ld [wMSimT1Kind], a
	; paralysis and burn change the player's stats: apply them from the
	; start, recompute, and put the stats back after the run
	ld a, [wBattleMonSpeed]
	ld d, a
	ld a, [wBattleMonSpeed + 1]
	ld e, a
	push de
	ld a, [wBattleMonAttack]
	ld d, a
	ld a, [wBattleMonAttack + 1]
	ld e, a
	push de
	ld a, [wMSimT1Effect]
	ld b, 1 << PAR
	bit MSIM_INF_PAR_F, a
	jr nz, .got_stat_status
	ld b, 1 << BRN
	bit MSIM_INF_BRN_F, a
	jr z, .status_run
.got_stat_status
	; (it has no status now: AI_StatusMoveFails)
	ld a, b
	ld [wBattleMonStatus], a
	ldh a, [hBattleTurn]
	push af
	ld a, 1 ; the player's mon is the target
	ldh [hBattleTurn], a
	newfarcall ApplyPrzEffectOnSpeed ; (Resilience)
	newfarcall ApplyBrnEffectOnAttack ; (Resilience, Guts)
	pop af
	ldh [hBattleTurn], a
	call MSim_ComputeDamages
	xor a
	ld [wBattleMonStatus], a
.status_run
	call MSim_RunVsSetup
	pop de
	push af
	ld a, d
	ld [wBattleMonAttack], a
	ld a, e
	ld [wBattleMonAttack + 1], a
	pop af
	pop de
	push af
	ld a, d
	ld [wBattleMonSpeed], a
	ld a, e
	ld [wBattleMonSpeed + 1], a
	pop af
	jmp .result

.destiny_bond
	; (2nd pass) it moves first and the player's hit KOs it this turn: the
	; player's mon goes down with it
	ld a, [wMSimMode]
	bit MSIM_MODE_SETUP_F, a
	jmp z, .not_simulated
	call MSim_DestinyBondTrade
	jmp nc, .not_simulated
	ld b, 255 ; (as a KO while going down)
	jmp .lost

.perish_song
	; (2nd pass) the player's mon can't get away and this one lives 3 turns,
	; then switches out: the player's mon perishes
	ld a, [wMSimMode]
	bit MSIM_MODE_SETUP_F, a
	jmp z, .not_simulated
	call MSim_PerishSongWins
	jmp nc, .not_simulated
	ld b, 255
	jmp .lost

.weather
	; (not when that weather is up already)
	ld b, a
	ld a, [wBattleWeather]
	cp b
	jmp z, .not_simulated
	ld a, b
	ld [wBattleWeather], a
	ld a, [wEnemyMonItem]
	cp WEATHER_ROCK
	ld a, 16
	jr z, .got_weather_turns
	ld a, 5
.got_weather_turns
	ld [wWeatherCount], a
	call MSim_ComputeDamages
	ld a, MSIM_T1_STATUS
	ld [wMSimT1Kind], a
	xor a
	ld [wMSimT1Effect], a
	call MSim_RunVsSetup
	push af
	push bc
	call MSim_RestoreField ; (the real weather back)
	pop bc
	pop af
	jmp .result

.counter
	ld a, MSIM_FIELD_COUNTER
	jr .field_run
.mirror_coat
	ld a, MSIM_FIELD_MIRROR_COAT
.field_run
	; a first-turn effect (MSIM_FIELD_*): MSim_ApplyT1Field when it lands
	ld [wMSimT1Effect], a
	ld a, MSIM_T1_STATUS
	ld [wMSimT1Kind], a
	call MSim_RunVsSetup
	jmp c, .result
	; a Substitute: or set up behind it
	call MSim_SubThenBoost
	jmp .result

.reset_stats
	; Haze, Roar, Whirlwind (2nd pass): when they'd undo the player's boosts
	ld a, [wMSimMode]
	bit MSIM_MODE_SETUP_F, a
	jmp z, .not_simulated
	ld b, c
	call MSim_ResetUseful
	jmp nc, .not_simulated
	call MSim_PlayerBoostThreat
	push af ; 255: the player is set up to sweep
	push bc
	ld hl, wMSimEnemyHP
	ld de, wMSimStartHP
	ld bc, 4
	call CopyBytes
	pop bc
	call MSim_RunReset
	jr c, .reset_won
	push af ; 1 if it lived to use it
	and a ; (no carry)
	call MSim_EvalKey
	push af ; the share of the player's HP it took off
	call MSim_RestoreEnemy
	call MSim_RestoreField
	pop bc
	pop af
	ld c, a
	pop af
	; it loses, but if it got the player's boosts off a sweeper, that's
	; worth more than any losing attack: the next mon gets a fair fight
	dec c
	jr nz, .reset_share
	and a
	jr nz, .reset_lost
.reset_share
	ld a, b
.reset_lost
	ld b, a
	jmp .lost

.reset_won
	call MSim_EvalKey
	push af
	call MSim_RestoreEnemy
	call MSim_RestoreField
	pop bc
	pop af ; (threat)
	pop af ; accuracy (Haze, Roar and Whirlwind don't miss)
	ld a, b
	add 128
	scf
	ret

.heal
	ld a, [wMSimMode]
	bit MSIM_MODE_SETUP_F, a
	jmp nz, .not_simulated ; (1st pass)
	; only when the healing rule would heal now (it can't KO first, it's in
	; KO range, and the heal beats the player's hit); otherwise healing
	; first just wastes a turn, though it would end the fight with more HP
	ld hl, wMSimEnemyDmg
	ld de, wMSimEnemyHit
	call MSim_CopyWord
	call MSim_EnemyShouldHeal
	jr nc, .not_simulated
	ld a, MSIM_T1_HEAL
	ld [wMSimT1Kind], a
	call MSim_SaveStart
	call MSim_RunVsSetup
	jr c, .result
	; heal now, then set up (healing again when needed)
	call MSim_FindBoost
	jr nc, .result
	call MSim_RunHealBoost
	push af
	call MSim_RestoreEnemy
	pop af
	jr .result
.run
	ld a, [wMSimT1Kind]
	push af
	call MSim_RunVsSetup
	pop bc ; b = the first-turn kind (MSim_Run clears it)
	jr nc, .result
	ld a, [wMSimTurns]
	ld [wMSimRunTurns], a
	; (its turns: those of the win when it hits; the replays below don't count)
	ld [wMSimWinTurns], a
	; does it also win when the player lands one critical hit?
	call MSim_BossCritCheck
	; a move that can miss must also win when it misses on the first turn
	pop af ; accuracy
	push af
	call MSim_MissStillWins
	jr c, .run_result
	; it wins unless it misses
	pop af ; accuracy
	push af
	ld c, a
	call MSim_GambleWorth
	ld b, a
	ld hl, wMSimSlotGamble
	set 7, [hl]
	jr .lost
.result
	; the turns it had left when it won (AI_SimMoveChoice: a quicker win
	; first; MSim_AllHitChance for a status move that can miss)
	ld a, [wMSimTurns]
	ld [wMSimWinTurns], a
	ld [wMSimRunTurns], a
.run_result
	call MSim_EvalKey
	ld b, a
	jr nc, .lost
	; +128 if 100% accurate
	pop af ; accuracy
	ld c, a
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr nz, .sure_hit
	farcall NoGuardCheck ; (b and c survive)
	jr c, .sure_hit
	ld a, c
	jr .check_acc
.sure_hit
	ld a, 100 percent
.check_acc
	cp 100 percent
	ld a, b
	jr c, .key
	add 128
.key
	call MSim_BossCritKey
	scf
	ret

.lost
	pop af
	ld a, b
	and a
	ret

.not_simulated
	pop af
	xor a
	ret

MSim_T1Inflict:
; c = a status move's effect (wEnemyMoveStruct loaded). Return the
; MSIM_INF_* bits it would inflict on the player's mon, or z if it can't
; (or isn't simulated).
	; Ultimate blocks it; Magic Bounce sends it back
	newfarcall AI_UltimateBlocksMove ; engine/abilities/ultimate.asm
	jr c, .none
	ld a, c
	ld b, 1 << MSIM_INF_SEED_F
	cp EFFECT_LEECH_SEED
	jr z, .inflict
	ld b, 1 << MSIM_INF_SLP_F
	cp EFFECT_SLEEP
	jr z, .inflict
	ld b, 1 << MSIM_INF_BRN_F
	cp EFFECT_BURN
	jr z, .inflict
	ld b, 1 << MSIM_INF_PAR_F
	cp EFFECT_PARALYZE
	jr z, .inflict
	ld b, 1 << MSIM_INF_PSN_F
	cp EFFECT_POISON
	jr z, .poison
	ld b, 1 << MSIM_INF_TOX_F
	cp EFFECT_TOXIC
	jr z, .poison
.none
	xor a
	ret

.poison
	; Poison Heal would heal it
	push bc
	ld a, [wBattleMonSpecies]
	ld hl, PoisonHealPokemon
	ld d, BANK(PoisonHealPokemon)
	call MSim_IsInFarAbilityList
	pop bc
	jr c, .none
.inflict
	newfarcall AI_StatusMoveFails ; engine/battle/ai/immune_moves.asm
	jr c, .none
	ld a, b
	and a
	ret

MSim_ApplyInflict:
; The enemy's first-turn status move lands: add its effect. a = 0, or the
; winner (a Counter that knocks the player's mon out).
	ld a, [wMSimT1Kind]
	and $7f
	cp MSIM_T1_STATUS
	jr nz, .none
	ld a, [wMSimT1Effect]
	bit MSIM_FIELD_F, a
	jmp nz, MSim_ApplyT1Field
	call .status
.none
	xor a
	ret

.status
	ld a, [wMSimT1Effect]
	ld hl, wMSimInflict
	or [hl]
	ld [hl], a
	bit MSIM_INF_TOX_F, a
	jr z, .sleep
	xor a
	ld [wMSimPlayerToxic], a
	ld a, [hl]
.sleep
	bit MSIM_INF_SLP_F, a
	ret z
	ld a, [wMSimPlayerSleep]
	and a
	ret nz
	ld a, 2 ; the shortest sleep: one skipped turn
	ld [wMSimPlayerSleep], a
	ret

MSim_ResetActive:
; Back to the start for the mon that's out: HP, the hits AI_SimMoveChoice
; kept (with their contact, recoil and item flags), and the per-side state.
	call MSim_SetActiveHP
	ld a, [wMSimRecoil]
	and 1 << MSIM_T1_RECOIL_F ; (the forced first-turn move's)
	push af
	ld a, MSIM_HITS_ACTIVE_SLOT
	call MSim_HitsLoad
	pop af
	ld hl, wMSimRecoil
	or [hl]
	ld [hl], a
	jmp MSim_SetupSides

MSim_EvalKey:
; After a run: carry (won) and a = half the share of its HP left, or no carry
; and a = the share of the player's max HP it took off.
	jr nc, .lost
	ld a, [wMSimEnemyHP]
	ld b, a
	ld a, [wMSimEnemyHP + 1]
	ld c, a
	ld a, [wEnemyMonMaxHP]
	ld d, a
	ld a, [wEnemyMonMaxHP + 1]
	ld e, a
	call MSim_ShareOf
	srl a
	scf
	ret
.lost
	call MSim_PlayerDealtShare
	and a
	ret

MSim_Begin:
; Save what the simulation overwrites.
	newfarcall MSim_MemoBegin
	xor a
	ld [wMSimT1Kind], a
	ld [wMSimLuckForce], a
	ld [wMSimInflict], a
	pop hl ; return address
	ldh a, [hBattleTurn]
	push af
	ld a, [wCurDamage]
	push af
	ld a, [wCurDamage + 1]
	push af
	ld a, [wTypeMatchup]
	push af
	ld a, [wTypeModifier]
	push af
	ld a, [wCriticalHit]
	push af
	ld a, [wCurType]
	push af
	ld a, [wAttackMissed]
	push af
	push hl
	ld hl, wEnemyMoveStruct
	ld de, wSwitchInSavedEnemyMove
	ld bc, MOVE_LENGTH
	call CopyBytes
	ld hl, wPlayerMoveStruct
	ld de, wSwitchInSavedPlayerMove
	ld bc, MOVE_LENGTH
	call CopyBytes
	ld hl, wEnemyMonSpecies
	ld de, wMSimSavedStruct
	ld c, MSIM_SAVED_STRUCT_LENGTH
	call MSim_ToSaveBank
	ld hl, wEnemyStats
	ld de, wMSimSavedStats
	ld c, NUM_BATTLE_STATS * 2
	call MSim_ToSaveBank
	ld hl, wEnemyStatLevels
	ld de, wMSimSavedLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_ToSaveBank
	call MSim_SaveField
	ld hl, wEnemySubStatus1
	ld de, wMSimSavedSubStatus
	ld c, MSIM_SAVED_SUBSTATUS_LENGTH
	jmp MSim_ToSaveBank

MSim_End:
; Put back what MSim_Begin saved.
	call MSim_RestoreEnemy
	call MSim_RestoreField
	jmp MSim_EndRest

; The parts of the field a candidate's entry ability can change in the sim
; (MSim_EntryEffects, engine/abilities/entry_sim.asm), saved in this order.
; (wPlayerScreens .. wWeatherCount: screens, their counters, weather)
DEF MSIM_FIELD_SCREENS_LENGTH EQU 13
	assert wWeatherCount - wPlayerScreens + 1 == MSIM_FIELD_SCREENS_LENGTH
	assert wPlayerEvaLevel - wPlayerAtkLevel + 1 == MSIM_SAVED_LEVELS_LENGTH
	assert wPlayerSubStatus4 - wPlayerSubStatus1 == 3
	assert wPlayerTauntCount == wEnemyTauntCount + 1
	assert wEnemyWrapCount == wPlayerWrapCount + 1

MSim_SaveField:
	; (a new player's mon or field: no hits kept from before)
	xor a
	ld [wMSimHitsCached], a
	ld [wMSimHitsOff], a
	ld [wMSimExclude], a
	ld de, wMSimSavedField
	ld hl, wPlayerAtkLevel
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_ToSaveBank
	ld hl, wBattleMonAttack
	ld c, NUM_BATTLE_STATS * 2
	call MSim_ToSaveBank
	ld hl, wPlayerScreens
	ld c, MSIM_FIELD_SCREENS_LENGTH
	call MSim_ToSaveBank
	ld hl, wPlayerSubStatus1
	ld c, 4
	call MSim_ToSaveBank
	ld hl, wTrickRoomCount
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wNeutralizingGas
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wBattleMonItem
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wEnemyTauntCount
	ld c, 2
	call MSim_ToSaveBank
	ld hl, wPlayerWrapCount
	ld c, 2
	jmp MSim_ToSaveBank

MSim_RestoreField:
	ld hl, wMSimSavedField
	ld de, wPlayerAtkLevel
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_FromSaveBank
	ld de, wBattleMonAttack
	ld c, NUM_BATTLE_STATS * 2
	call MSim_FromSaveBank
	ld de, wPlayerScreens
	ld c, MSIM_FIELD_SCREENS_LENGTH
	call MSim_FromSaveBank
	ld de, wPlayerSubStatus1
	ld c, 4
	call MSim_FromSaveBank
	ld de, wTrickRoomCount
	ld c, 1
	call MSim_FromSaveBank
	ld de, wNeutralizingGas
	ld c, 1
	call MSim_FromSaveBank
	ld de, wBattleMonItem
	ld c, 1
	call MSim_FromSaveBank
	ld de, wEnemyTauntCount
	ld c, 2
	call MSim_FromSaveBank
	ld de, wPlayerWrapCount
	ld c, 2
	jr MSim_FromSaveBank

MSim_RestoreEnemy:
; Put back the enemy mon's battle struct, stats, stat stages and substatus.
	ld hl, wMSimSavedStruct
	ld de, wEnemyMonSpecies
	ld c, MSIM_SAVED_STRUCT_LENGTH
	call MSim_FromSaveBank
	ld hl, wMSimSavedStats
	ld de, wEnemyStats
	ld c, NUM_BATTLE_STATS * 2
	call MSim_FromSaveBank
	ld hl, wMSimSavedLevels
	ld de, wEnemyStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_FromSaveBank
	ld hl, wMSimSavedSubStatus
	ld de, wEnemySubStatus1
	ld c, MSIM_SAVED_SUBSTATUS_LENGTH
	jr MSim_FromSaveBank

MSim_EndRest:
	ld hl, wSwitchInSavedEnemyMove
	ld de, wEnemyMoveStruct
	ld bc, MOVE_LENGTH
	call CopyBytes
	ld hl, wSwitchInSavedPlayerMove
	ld de, wPlayerMoveStruct
	ld bc, MOVE_LENGTH
	call CopyBytes
	pop hl ; return address
	pop af
	ld [wAttackMissed], a
	pop af
	ld [wCurType], a
	pop af
	ld [wCriticalHit], a
	pop af
	ld [wTypeModifier], a
	pop af
	ld [wTypeMatchup], a
	pop af
	ld [wCurDamage + 1], a
	pop af
	ld [wCurDamage], a
	pop af
	ldh [hBattleTurn], a
	jp hl

MSim_ToSaveBank:
; Copy c bytes from hl (WRAMX bank 1) to de (the save bank).
	ldh a, [rSVBK]
	ld b, a
.loop
	ld a, [hli]
	di
	push af
	ld a, BANK(wMSimSavedStruct)
	ldh [rSVBK], a
	pop af
	ld [de], a
	ld a, b
	ldh [rSVBK], a
	ei
	inc de
	dec c
	jr nz, .loop
	ret

MSim_FromSaveBank:
; Copy c bytes from hl (the save bank) to de (WRAMX bank 1).
	ldh a, [rSVBK]
	ld b, a
.loop
	di
	ld a, BANK(wMSimSavedStruct)
	ldh [rSVBK], a
	ld a, [hli]
	push af
	ld a, b
	ldh [rSVBK], a
	ei
	pop af
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	ret

MSim_IsRecoilEffect:
; Carry if move effect a costs its user 1/3 of the damage (BattleCommand_Recoil).
	cp EFFECT_RECOIL_HIT
	jr z, .yes
	cp EFFECT_FLARE_BLITZ
	jr z, .yes
	cp EFFECT_RECOIL_PARA_HIT
	jr z, .yes
	cp EFFECT_RECOIL_DEF_DN_HIT
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

MSim_StoreBestRecoil:
; (MSim_KeepBest, a new strongest move for side wMSimSide) Note whether it
; recoils. Preserves de, hl.
	push hl
	ld a, [wMSimSide]
	cp MSIM_E_BEST_DRAIN_F
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld b, 1 << MSIM_E_RECOIL_F
	jr z, .got_side
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	ld b, 1 << MSIM_P_RECOIL_F
.got_side
	call MSim_IsRecoilEffect
	ld hl, wMSimRecoil
	ld a, b
	jr c, .set
	cpl
	and [hl]
	jr .store
.set
	or [hl]
.store
	ld [hl], a
	pop hl
	ret

MSim_EnemyLifeOrb:
; bc = the hit the enemy's mon just dealt (a KO too). A Life Orb costs it
; 1/10 of its max HP (at least 1; nothing with Magic Guard or Ultimate). Carry
; if that knocks it out. Preserves bc.
	ld a, [wMSimFlags7]
	and 1 << MSIM_E_LIFE_ORB_F
	ret z
	ld a, [wMSimFlags2]
	and 1 << MSIM_E_MAGIC_GUARD_F
	ret nz
	ld a, [wEnemyMonSpecies]
	call IsUltimateSpecies
	ccf
	ret nc
	ld hl, wEnemyMonMaxHP
	ld de, wMSimEnemyHP
	jr MSim_LifeOrb

MSim_PlayerLifeOrb:
; The same for the player's mon.
	ld a, [wMSimFlags7]
	and 1 << MSIM_P_LIFE_ORB_F
	ret z
	ld a, [wMSimFlags2]
	and 1 << MSIM_P_MAGIC_GUARD_F
	ret nz
	ld a, [wBattleMonSpecies]
	call IsUltimateSpecies
	ccf
	ret nc
	ld hl, wBattleMonMaxHP
	ld de, wMSimPlayerHP
	; fallthrough

MSim_LifeOrb:
; hl = max HP, de = HP (big-endian), bc = the hit (0: no Life Orb).
	ld a, b
	or c
	ret z
	push bc
	ld a, [hli]
	ldh [hDividend + 0], a
	ld a, [hl]
	ldh [hDividend + 1], a
	ld a, 10
	ldh [hDivisor], a
	push de
	ld b, 2
	call Divide
	pop hl
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	or b
	jr nz, .got
	inc c
.got
	call MSim_SubtractCost
	pop bc
	ret

MSim_EnemyMoveRecoil:
; bc = the hit the enemy's mon just dealt (a KO too). A recoil move costs
; it 1/3 of that (at least 1; not with Rock Head, Magic Guard or Ultimate). Carry if that
; knocks it out. Preserves bc.
	ld a, [wMSimT1Kind]
	and $7f
	jr z, .best
	cp MSIM_T1_DAMAGE
	jr nz, MSim_NoRecoil
	ld a, [wMSimRecoil]
	bit MSIM_T1_RECOIL_F, a
	jr z, MSim_NoRecoil
	jr .recoil
.best
	ld a, [wMSimRecoil]
	bit MSIM_E_RECOIL_F, a
	jr z, MSim_NoRecoil
	; (its strongest move only: not a priority move that isn't, or Hyper Beam)
	ld a, [wMSimRecharge]
	bit MSIM_E_RECHARGE_THIS_F, a
	jr nz, MSim_NoRecoil
	ld a, [wMSimFlags]
	and 1 << MSIM_E_PRIO_THIS_F | 1 << MSIM_E_BEST_PRIO_F
	jr z, .recoil
	cp 1 << MSIM_E_PRIO_THIS_F | 1 << MSIM_E_BEST_PRIO_F
	jr nz, MSim_NoRecoil
.recoil
	ld a, [wMSimFlags2] ; (Magic Guard: none)
	and 1 << MSIM_E_MAGIC_GUARD_F
	jr nz, MSim_NoRecoil
	ld a, [wEnemyMonSpecies]
	ld hl, wMSimEnemyHP
	jr MSim_MoveRecoil

MSim_PlayerMoveRecoil:
; The same for the player's mon.
	ld a, [wMSimRecoil]
	bit MSIM_P_RECOIL_F, a
	jr z, MSim_NoRecoil
	ld a, [wMSimRecharge]
	bit MSIM_P_RECHARGE_THIS_F, a
	jr nz, MSim_NoRecoil
	ld a, [wMSimFlags]
	and 1 << MSIM_P_PRIO_THIS_F | 1 << MSIM_P_BEST_PRIO_F
	jr z, .recoil
	cp 1 << MSIM_P_PRIO_THIS_F | 1 << MSIM_P_BEST_PRIO_F
	jr nz, MSim_NoRecoil
.recoil
	ld a, [wMSimFlags2] ; (Magic Guard: none)
	and 1 << MSIM_P_MAGIC_GUARD_F
	jr nz, MSim_NoRecoil
	ld a, [wBattleMonSpecies]
	ld hl, wMSimPlayerHP
	; fallthrough

MSim_MoveRecoil:
; a = species, hl = its HP, bc = the hit: 1/3 of it off the HP (at least 1),
; unless it has Rock Head or Ultimate. Carry if that leaves nothing. Preserves bc.
	call IsUltimateSpecies
	jr c, MSim_NoRecoil
	push bc
	push hl
	ld hl, RockHeadPokemon_AI
	ld d, BANK(RockHeadPokemon_AI)
	call MSim_IsInFarAbilityList
	pop hl
	jr c, .none
	pop de
	push de
	push hl
	call MSim_DivDEBy3
	pop hl
	ld b, d
	ld c, e
	ld a, b
	or c
	jr nz, .got
	inc c
.got
	call MSim_SubtractCost
	pop bc
	ret
.none
	pop bc
	; fallthrough

MSim_NoRecoil:
	and a
	ret

MSim_EnemyStance:
; (the enemy's mon just attacked) Aegislash leaves Defense Mode with its first
; attack: its Defense and Sp. Def drop by 2 (as DisplayUsedMoveText does), so
; the player's hits on it get stronger for the rest of the run. Preserves bc.
	ld a, [wEnemyMonSpecies]
	call IsAegislash
	ret nz
	ld hl, wMSimRecoil
	bit MSIM_E_STANCE_F, [hl]
	ret nz
	set MSIM_E_STANCE_F, [hl]
	push bc
	; the defense the player's hits go against
	ld a, [wBattleMonSpclAtk]
	ld d, a
	ld a, [wBattleMonSpclAtk + 1]
	ld e, a
	ld a, [wBattleMonAttack + 1]
	sub e
	ld a, [wBattleMonAttack]
	sbc d
	ld a, [wEnemyDefLevel]
	jr nc, .got_level
	ld a, [wEnemySDefLevel]
.got_level
	call MSim_StanceRatio
	jr nc, .done
	ld hl, wMSimPlayerDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerPrioDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerGWDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerHBDmg
	call MSim_ScaleWord
.done
	pop bc
	ret

MSim_PlayerStance:
; The same for the player's Aegislash.
	ld a, [wBattleMonSpecies]
	call IsAegislash
	ret nz
	ld hl, wMSimRecoil
	bit MSIM_P_STANCE_F, [hl]
	ret nz
	set MSIM_P_STANCE_F, [hl]
	push bc
	ld a, [wEnemyMonSpclAtk]
	ld d, a
	ld a, [wEnemyMonSpclAtk + 1]
	ld e, a
	ld a, [wEnemyMonAttack + 1]
	sub e
	ld a, [wEnemyMonAttack]
	sbc d
	ld a, [wPlayerDefLevel]
	jr nc, .got_level
	ld a, [wPlayerSDefLevel]
.got_level
	call MSim_StanceRatio
	jr nc, .done
	ld hl, wMSimEnemyDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyPrioDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyGWDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyHBDmg
	call MSim_ScaleWord
.done
	pop bc
	ret

MSim_StanceRatio:
; a = a defense stage: carry and d / e = how much harder hits get when it
; drops by 2 (only from a raised stage, as the stance change).
	cp BASE_STAT_LEVEL + 1
	ccf
	ret nc
	ld b, a ; the stage now
	sub 2
	; d / e = multiplier(now) / multiplier(dropped)
	call MSim_PlayerBoost.Multipliers
	scf
	ret

MSim_MissStillWins:
; (MSim_EvalSlot, a damaging move that won) a = its accuracy, b = its
; first-turn kind. Carry if it can't miss (100%, a sleeping target, No
; Guard), or it still wins after missing on the first turn: no damage,
; contact, drain, recoil or recharge that turn.
	cp 100 percent
	jr nc, .sure
	ld c, a
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr nz, .sure
	push bc
	farcall NoGuardCheck
	pop bc
	jr c, .sure
	push bc
	call MSim_ResetActive
	call MSim_KeepChoiceLock
	pop bc
	ld a, b
	ld [wMSimT1Kind], a
	xor a
	ld [wMSimT1Dmg], a
	ld [wMSimT1Dmg + 1], a
	ld [wMSimHitContact + MSIM_HC_T1], a
	ld [wMSimT1Effect], a ; NO_MOVE: no drain
	ld hl, wMSimRecoil
	res MSIM_T1_RECOIL_F, [hl]
	jmp MSim_Run
.sure
	scf
	ret

MSim_GambleWorth:
; (MSim_EvalSlot, an attack that wins when it hits, but loses after a miss on
; the first turn) c = its accuracy: a = what it's worth as a losing move (the
; share of the player's HP it takes off): the chance that it hits every turn
; the win took, but too little for MSim_NearWin (it's no win), and at least
; what it took off in the run with the miss.
	call MSim_AllHitChance
	push af
	ld a, [wBattleMonHP]
	ld b, a
	ld a, [wBattleMonHP + 1]
	ld c, a
	call MSim_PlayerShare
	pop bc ; b = the chance
	sub MSIM_NEAR_WIN_LEFT + 1
	jr nc, .got_cap
	xor a
.got_cap
	cp b
	jr c, .capped
	ld a, b
.capped
	push af
	call MSim_PlayerDealtShare
	pop bc
	cp b
	ret nc
	ld a, b
	ret

MSim_BossCritCheck:
; (MSim_EvalSlot, an attack that won) b = its first-turn kind.
; wMSimCritRobust = 0 if a replay where the player's first hit is a critical
; hit (1.5x) loses. The HP left after the first run are kept. Preserves b.
	ld hl, wMSimEnemyHP
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push de
	ld a, [hli]
	ld d, a
	ld e, [hl]
	push de
	push bc
	call MSim_ResetActive
	call MSim_KeepChoiceLock
	pop bc
	push bc
	ld a, b
	ld [wMSimT1Kind], a
	ld a, 1
	ld [wMSimCritNext], a
	call MSim_Run
	sbc a
	and 1
	ld [wMSimCritRobust], a
	xor a
	ld [wMSimT1Kind], a
	ld [wMSimCritNext], a
	pop bc
	pop de
	ld hl, wMSimPlayerHP + 1
	ld a, e
	ld [hld], a
	ld a, d
	ld [hld], a
	pop de
	ld a, e
	ld [hld], a
	ld [hl], d
	farjp MSim_LuckReplays

MSim_BossCritKey:
; (MSim_EvalSlot, a win) a = its key (bit 7: 100% accurate; the rest: half the
; share of its HP left), c = its accuracy. a = bit 7 as it was, bit 6
; if it also wins against one critical hit (wMSimCritRobust), and in the low
; bits a quarter of that share; for a move that can miss, the chance that it
; hits every turn of the fight instead (MSim_AllHitChance), so a win that
; needs fewer risky hits comes first.
	ld b, a
	bit 7, a
	jr nz, .share
	call MSim_AllHitChance
	srl a
	srl a
	jr .got_low
.share
	and $7f
	srl a
.got_low
	ld c, a
	ld a, b
	and $80
	or c
	ld c, a
	ld a, [wMSimCritRobust]
	and a
	ld a, c
	ret z
	or $40
	ret

MSim_AllHitChance:
; c = accuracy (0-255): a = the chance it hits on every turn the winning run
; lasted (accuracy ^ turns, 0-255).
	ld a, MSIM_MAX_TURNS + 1
	ld hl, wMSimRunTurns
	sub [hl]
	ld b, a
	ld a, 255
.loop
	push bc
	; a = a * c / 256
	ld hl, 0
	ld d, 0
	ld e, c
.mul
	srl a
	jr nc, .no_add
	add hl, de
.no_add
	sla e
	rl d
	and a
	jr nz, .mul
	ld a, h
	pop bc
	dec b
	jr nz, .loop
	ret

MSim_EnemyCritHit:
; bc = the enemy's hit: 1.5x if it's the lucky critical hit of MSim_LuckyWin.
	ld hl, wMSimLuckNext
	bit MSIM_LUCK_ECRIT_F, [hl]
	ret z
	res MSIM_LUCK_ECRIT_F, [hl]
	jr MSim_HalfMore

MSim_PlayerCritHit:
; bc = the player's hit: 1.5x if it's the critical hit of MSim_BossCritCheck.
	ld hl, wMSimCritNext
	ld a, [hl]
	and a
	ret z
	ld [hl], 0
MSim_HalfMore:
	ld h, b
	ld l, c
	srl h
	rr l
	add hl, bc
	ld b, h
	ld c, l
	ret

MSim_KeepChoiceLock:
; (after MSim_ResetActive, which puts back the hits of a mon free to use any
; move) A Choice holder MSim_EvalSlot locked into its move: its only hit.
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	ret z
	jmp MSim_ComputeEnemyHits

MSim_DestinyBondTrade:
; (MSim_EvalSlot, after MSim_ResetActive) Carry if the enemy's mon moves
; before the player's this turn (faster, and the player's hit has no
; priority) and that hit knocks it out (no Sturdy or Focus Sash to save it).
	ld a, MSIM_T1_STATUS
	ld [wMSimT1Kind], a
	call MSim_ChooseActions
	xor a
	ld [wMSimT1Kind], a
	ld a, [wMSimFlags]
	bit MSIM_P_PRIO_THIS_F, a
	jr nz, .no
	bit MSIM_E_FASTER_F, a
	jr z, .no
	ld a, [wMSimPlayerHit]
	ld b, a
	ld a, [wMSimPlayerHit + 1]
	ld c, a
	call MSim_EnemyEndures
	jr c, .no
	ld hl, wMSimPlayerHit
	ld de, wMSimEnemyHP
	jmp MSim_WordGE
.no
	and a
	ret

MSim_PerishSongWins:
; (MSim_EvalSlot, after MSim_ResetActive) Carry if Perish Song would take the
; player's mon down and not the enemy's: the player's mon can't switch out
; (trapped, or none left to switch to) and isn't perishing yet, the enemy's
; mon can switch out (another mon left, not trapped), and it lives through
; the next 3 turns (or wins in them).
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_PERISH, a
	jr nz, .no
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_AQUA_RING, a ; rooted
	jr nz, .player_stuck
	farcall IsPlayerRunAway ; (escapes Mean Look and binds)
	jr c, .player_free
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jr nz, .player_stuck
	ld a, [wPlayerWrapCount]
	and a
	jr nz, .player_stuck
.player_free
	call MSim_PlayerHasBench
	jr c, .no
.player_stuck
	farcall FindAliveEnemyMons
	jr c, .no
	farcall IsEnemyTrapped
	jr c, .no
	; 3 turns, Perish Song's turn first
	ld a, MSIM_T1_STATUS
	ld [wMSimT1Kind], a
	ld a, 3
.turn
	push af
	call MSim_ChooseActions
	call MSim_PlayTurn
	ld b, a
	xor a
	ld [wMSimT1Kind], a
	pop af
	inc b
	dec b
	jr nz, .ended
	dec a
	jr nz, .turn
	scf
	ret
.ended
	ld a, b
	cp MSIM_ENEMY_WINS
	scf
	ret z
.no
	and a
	ret

MSim_StoreBestTraps:
; (MSim_KeepBest, a new strongest move for side wMSimSide) Note whether it
; traps (Wrap, Fire Spin, Whirlpool, Sand Tomb...), and whether it's False
; Swipe (MSIM_SWIPE_*). Preserves de, hl.
	push hl
	ld a, [wMSimSide]
	cp MSIM_E_BEST_DRAIN_F
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	lb bc, 1 << MSIM_E_TRAPS_F, 1 << MSIM_SWIPE_E
	jr z, .got_side
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	lb bc, 1 << MSIM_P_TRAPS_F, 1 << MSIM_SWIPE_P
.got_side
	ld hl, wMSimChoice
	push af
	ld a, c
	cpl
	and [hl]
	ld [hl], a
	pop af
	cp EFFECT_FALSE_SWIPE
	jr nz, .no_swipe
	ld a, c
	or [hl]
	ld [hl], a
	ld a, EFFECT_FALSE_SWIPE
.no_swipe
	ld hl, wMSimRecoil
	cp EFFECT_TRAP_TARGET
	ld a, b
	jr z, .set
	cpl
	and [hl]
	jr .store
.set
	or [hl]
.store
	ld [hl], a
	pop hl
	ret

MSim_SetupTraps:
; (MSim_SetupSides) The trap damage turns from the real battle: each wrap
; count left hurts once before it runs out (HandleWrap).
	ld a, [wEnemyWrapCount]
	call .ticks
	ld b, a
	ld a, [wPlayerWrapCount]
	call .ticks
	add a
	add a
	add a
	or b
	ld [wMSimTrapTurns], a
	ret
.ticks
	and a
	ret z
	dec a
	cp 7
	ret c
	ld a, 7
	ret

MSim_EnemyTraps:
; (the enemy's mon just hit the player's) Its strongest move traps: the
; player's mon takes 1/8 of its max HP at the end of the next 2 turns (the
; shortest trap; a Grip Claw: 7), unless trapped already, behind a
; Substitute or Ultimate. Preserves bc.
	ld a, [wMSimRecoil]
	bit MSIM_E_TRAPS_F, a
	ret z
	ld a, [wBattleMonSpecies]
	call IsUltimateSpecies
	ret c
	ld a, [wMSimT1Kind]
	and $7f
	ret nz ; (a forced first-turn move: not its strongest)
	ld a, [wMSimFlags]
	and 1 << MSIM_E_PRIO_THIS_F | 1 << MSIM_E_BEST_PRIO_F
	jr z, .best
	cp 1 << MSIM_E_PRIO_THIS_F | 1 << MSIM_E_BEST_PRIO_F
	ret nz
.best
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	ld a, [wMSimTrapTurns]
	and MSIM_TRAP_PLAYER_MASK
	ret nz
	ld a, [wEnemyMonItem]
	call .turns
	add a
	add a
	add a
	ld hl, wMSimTrapTurns
	or [hl]
	ld [hl], a
	ret
.turns
; a = the trapper's item: a = how many turns it hurts
	push bc
	ld [wNamedObjectIndex], a
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	pop bc
	cp HELD_GRIP_CLAW
	ld a, 2
	ret nz
	ld a, 7
	ret

MSim_PlayerTraps:
; The same for the player's mon: the longest trap (5 turns; Grip Claw: 7).
	ld a, [wMSimRecoil]
	bit MSIM_P_TRAPS_F, a
	ret z
	ld a, [wEnemyMonSpecies]
	call IsUltimateSpecies
	ret c
	ld a, [wMSimFlags]
	and 1 << MSIM_P_PRIO_THIS_F | 1 << MSIM_P_BEST_PRIO_F
	jr z, .best
	cp 1 << MSIM_P_PRIO_THIS_F | 1 << MSIM_P_BEST_PRIO_F
	ret nz
.best
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	ld a, [wMSimTrapTurns]
	and MSIM_TRAP_ENEMY_MASK
	ret nz
	ld a, [wBattleMonItem]
	call MSim_EnemyTraps.turns
	cp 7
	jr z, .got
	ld a, 5
.got
	ld hl, wMSimTrapTurns
	or [hl]
	ld [hl], a
	ret

MSim_TrapDamage:
; (MSim_EndOfTurn) Trapped mons lose 1/8 of their max HP (not with Magic
; Guard), the player's first, as HandleWrap does. a = 0, or the winner (if
; both go down, the player wins).
	call .player
	jr nc, .enemy_only
	call .enemy
	ld a, MSIM_PLAYER_WINS
	ret c
	ld a, MSIM_ENEMY_WINS
	ret
.enemy_only
	call .enemy
	ld a, MSIM_PLAYER_WINS
	ret c
	xor a
	ret
.enemy
; carry if it knocks the enemy's mon out
	ld hl, wMSimTrapTurns
	ld a, [hl]
	and MSIM_TRAP_ENEMY_MASK
	ret z
	dec [hl]
	ld a, [wMSimFlags2]
	bit MSIM_E_MAGIC_GUARD_F, a
	ret nz
	ld a, 3
	call MSim_EnemyMaxShare
	jmp MSim_SubtractEnemyHP
.player
; carry if it knocks the player's mon out
	ld hl, wMSimTrapTurns
	ld a, [hl]
	and MSIM_TRAP_PLAYER_MASK
	ret z
	ld a, [hl]
	sub 1 << 3
	ld [hl], a
	ld a, [wMSimFlags2]
	bit MSIM_P_MAGIC_GUARD_F, a
	ret nz
	ld a, 3
	call MSim_PlayerMaxShare
	jmp MSim_SubtractPlayerHP

MSim_ApplyT1Field:
; (MSim_ApplyInflict) The enemy's first-turn effect a (MSIM_FIELD_*) happens.
; a = 0, or the winner.
	cp MSIM_FIELD_COUNTER
	jr z, .counter
	cp MSIM_FIELD_MIRROR_COAT
	jr z, .mirror_coat
	cp MSIM_FIELD_REFLECT
	jmp z, .reflect
	cp MSIM_FIELD_LIGHT_SCREEN
	jmp z, .light_screen
	cp MSIM_FIELD_SUBSTITUTE
	jmp z, MSim_ApplySubstitute
	cp MSIM_FIELD_TRICK_ROOM
	jr z, .trick_room
	cp MSIM_FIELD_PROTECT
	jr nz, .not_protect
	farjp MSim_ApplyProtect
.not_protect
	bit MSIM_FIELD_STAT_DROP_F, a
	jmp nz, MSim_ApplyStatDrop
.none
	xor a
	ret

.counter
	; twice a physical hit back; Ghost types are immune
	lb bc, GHOST, 0
	jr .hit_back
.mirror_coat
	; twice a special hit back; Dark types are immune
	lb bc, DARK, 1
.hit_back
	ld hl, wBattleMonType1
	ld a, b
	cp [hl]
	jr z, .none
	inc hl
	cp [hl]
	jr z, .none
	; the player's mon attacked before it (didn't heal or sleep)
	ld a, [wMSimFlags3]
	bit MSIM_P_HEALS_F, a
	jr nz, .none
	ld a, [wMSimPlayerSleep]
	and a
	jr nz, .none
	; with the right kind of hit
	call MSim_PlayerHitsSpecial
	cp c
	jr nz, .none
	ld a, [wMSimPlayerHit]
	ld b, a
	ld a, [wMSimPlayerHit + 1]
	ld c, a
	or b
	jr z, .none
	sla c
	rl b
	jr nc, .got
	ld bc, $ffff
.got
	; (it's the highest roll: down to the lowest, 217 / 255 of it, by taking
	; off 1/8 and 1/32)
	ld d, b
	ld e, c
	ld l, 3
	call .take_off
	ld l, 2
	call .take_off
	call MSim_SubtractPlayerHP
	ld a, MSIM_ENEMY_WINS
	ret c
	xor a
	ret

.take_off
; de >>= l, bc -= de
	srl d
	rr e
	dec l
	jr nz, .take_off
	ld a, c
	sub e
	ld c, a
	ld a, b
	sbc d
	ld b, a
	ret

.trick_room
	; the slower mon moves first for this turn and 4 more
	ld a, [wMSimFieldTurns]
	and ~MSIM_FIELD_TR_MASK
	or 4
	ld [wMSimFieldTurns], a
	call MSim_FlipTurnOrder
	xor a
	ret

.reflect
	ld c, 0 ; physical
	jr .screen
.light_screen
	ld c, 1 ; special
.screen
	; halves the player's hits of that kind for this turn and 4 more (not
	; with Infiltrator)
	push bc
	ld a, [wBattleMonSpecies]
	ld hl, InfiltratorPokemon
	ld d, BANK(InfiltratorPokemon)
	call MSim_IsInFarAbilityList
	pop bc
	jmp c, .none
	call MSim_PlayerHitsSpecial
	cp c
	jmp nz, .none ; (it doesn't stop the player's hits)
	ld hl, wMSimRecoil
	res MSIM_SCREEN_SPECIAL_F, [hl]
	dec c
	jr nz, .got_kind
	set MSIM_SCREEN_SPECIAL_F, [hl]
.got_kind
	ld a, [wMSimFieldTurns]
	and ~MSIM_FIELD_SCREEN_MASK
	or 4 << 3
	ld [wMSimFieldTurns], a
	ld de, 1 << 8 | 2
	call MSim_ScalePlayerHits
	xor a
	ret

MSim_PlayerHitsSpecial:
; a = 1 (nz) if the player's mon's best move is special, else 0 (z).
; Preserves bc, de, hl.
	ld a, [wMSimDrainRates]
	and 1 << MSIM_P_SPECIAL_F
	ret z
	ld a, 1
	ret

MSim_ScalePlayerHits:
; The player's hit words *= d / e.
	ld hl, wMSimPlayerDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerPrioDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerGWDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerHBDmg
	jmp MSim_ScaleWord

MSim_T1FieldCode:
; c = a status move's effect: a = its MSIM_FIELD_* code when MSim_ApplyT1Field
; plays it out (nz), or z.
	ld a, c
	cp EFFECT_REFLECT
	jr z, .reflect
	cp EFFECT_LIGHT_SCREEN
	jr z, .light_screen
	cp EFFECT_SUBSTITUTE
	jr z, .substitute
	cp EFFECT_TRICK_ROOM
	jr z, .trick_room
	ld hl, MSim_StatDropEffects
.drop_loop
	ld a, [hli]
	cp -1
	jr z, .none
	cp c
	jr z, .stat_drop
	inc hl
	jr .drop_loop
.none
	xor a
	ret

.stat_drop
	; lowers one of the player's stats (not against Magic Bounce)
	ld b, [hl] ; stat << 3 | stages
	push bc
	newfarcall AI_MagicBounceBlocksMove
	pop bc
	jr c, .none
	ld a, b
	rrca
	rrca
	rrca
	and 7
	newfarcall AI_StatDropFails ; engine/battle/ai/immune_moves.asm
	jr c, .none
	ld a, b
	or 1 << MSIM_FIELD_F | 1 << MSIM_FIELD_STAT_DROP_F
	ret ; (nz)
.trick_room
	; (not when it's up already: it would end it)
	ld a, [wTrickRoomCount]
	and a
	jr nz, .none
	ld a, MSIM_FIELD_TRICK_ROOM
	and a
	ret
.substitute
	; not behind one already, and more than 1/4 of its HP to pay for it
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .none
	ld a, 2
	call MSim_EnemyMaxShare
	ld a, [wEnemyMonHP + 1]
	sub c
	ld a, [wEnemyMonHP]
	sbc b
	jr c, .none
	ld a, MSIM_FIELD_SUBSTITUTE
	and a
	ret
.reflect
	ld a, [wEnemyScreens]
	bit SCREENS_REFLECT, a
	jr nz, .none
	ld a, MSIM_FIELD_REFLECT
	and a
	ret
.light_screen
	ld a, [wEnemyScreens]
	bit SCREENS_LIGHT_SCREEN, a
	jr nz, .none
	ld a, MSIM_FIELD_LIGHT_SCREEN
	and a
	ret

MSim_FieldTurnEnd:
; (MSim_EndOfTurn) The enemy's new Trick Room and screen wear off after their
; turns.
	ld hl, wMSimFieldTurns
	ld a, [hl]
	and MSIM_FIELD_TR_MASK
	jr z, .screen
	dec [hl]
	ld a, [hl]
	and MSIM_FIELD_TR_MASK
	call z, MSim_FlipTurnOrder
.screen
	ld hl, wMSimFieldTurns
	ld a, [hl]
	and MSIM_FIELD_SCREEN_MASK
	ret z
	ld a, [hl]
	sub 1 << 3
	ld [hl], a
	and MSIM_FIELD_SCREEN_MASK
	ret nz
	ld de, 2 << 8 | 1
	jmp MSim_ScalePlayerHits

MSim_StatDropEffects:
; effect, then the stat (Attack 0, Defense 1, Speed 2, Sp. Atk 3, Sp. Def 4)
; << 3 | the stages it drops
	db EFFECT_ATTACK_DOWN,    0 << 3 | 1
	db EFFECT_ATTACK_DOWN_2,  0 << 3 | 2
	db EFFECT_TICKLE,         0 << 3 | 1 ; (and Defense: not modelled)
	db EFFECT_DEFENSE_DOWN,   1 << 3 | 1
	db EFFECT_DEFENSE_DOWN_2, 1 << 3 | 2
	db EFFECT_SPEED_DOWN,     2 << 3 | 1
	db EFFECT_SPEED_DOWN_2,   2 << 3 | 2
	db EFFECT_SP_ATK_DOWN,    3 << 3 | 1
	db EFFECT_SP_ATK_DOWN_2,  3 << 3 | 2
	db EFFECT_SP_DEF_DOWN,    4 << 3 | 1
	db EFFECT_SP_DEF_DOWN_2,  4 << 3 | 2
	db -1

MSim_ApplyStatDrop:
; a = MSIM_FIELD_STAT_DROP code: the player's stat drops for the rest of the
; run (from its real stage, down to -6). Its hits (Attack / Sp. Atk, the one
; it hits with), the enemy's hits on it (Defense / Sp. Def, the one the enemy
; hits) or the turn order (Speed) change by the stage multipliers. a = 0.
	ld b, a
	and 7
	ld c, a ; stages
	ld a, b
	rrca
	rrca
	rrca
	and 7
	push af ; the stat
	ld e, a
	ld d, 0
	ld hl, wPlayerStatLevels
	add hl, de
	ld a, [hl] ; its stage now
	ld b, a
	sub c
	jr z, .floor
	jr nc, .got_new
.floor
	ld a, 1
.got_new
	ld c, a
	ld a, b ; old
	ld b, c ; new
	call MSim_PlayerBoost.Multipliers ; d / e = m(new) / m(old)
	pop af
	and a
	jr z, .attack
	dec a
	jr z, .defense
	dec a
	jr z, .speed
	dec a
	jr z, .sp_atk
	; Sp. Def: the enemy's special hits get stronger
	call MSim_EnemyHitsSpecial
	and a
	jr z, .done
	jr .enemy_hits
.defense
	call MSim_EnemyHitsSpecial
	and a
	jr nz, .done
.enemy_hits
	ld a, d
	ld d, e
	ld e, a
	call MSim_ScaleEnemyHits
	jr .done
.attack
	call MSim_PlayerHitsSpecial
	and a
	jr nz, .done
	jr .player_hits
.sp_atk
	call MSim_PlayerHitsSpecial
	and a
	jr z, .done
.player_hits
	call MSim_ScalePlayerHits
	jr .done
.speed
	; (Trick Room turns it around: not played out)
	ld a, [wTrickRoomCount]
	and a
	jr nz, .done
	push de
	newfarcall GetBattleSpeeds
	ld a, d
	ld [wCurDamage], a
	ld a, e
	ld [wCurDamage + 1], a
	pop de
	push hl ; the enemy's Speed
	ld hl, wCurDamage
	call MSim_ScaleWord
	pop hl
	; the enemy's mon is faster now
	ld a, [wCurDamage + 1]
	ld c, a
	ld a, [wCurDamage]
	ld b, a
	ld a, l
	sub c
	ld a, h
	sbc b
	jr c, .done
	ld a, l
	cp c
	jr nz, .faster
	ld a, h
	cp b
	jr z, .done ; a tie: the player first
.faster
	ld hl, wMSimFlags
	set MSIM_E_FASTER_F, [hl]
.done
	xor a
	ret

MSim_EnemyHitsSpecial:
; a = 1 (nz) if the enemy's mon's best move is special, else 0 (z).
; Preserves bc, de, hl.
	ld a, [wMSimDrainRates]
	and 1 << MSIM_E_SPECIAL_F
	ret z
	ld a, 1
	ret

MSim_ScaleEnemyHits:
; The enemy's hit words *= d / e.
	ld hl, wMSimEnemyDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyPrioDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyGWDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyHBDmg
	jmp MSim_ScaleWord

MSim_WeatherOfEffect:
; c = a move effect: a = the weather it sets (nz), or z.
	ld a, c
	cp EFFECT_RAIN_DANCE
	ld a, WEATHER_RAIN
	jr z, .found
	ld a, c
	cp EFFECT_SUNNY_DAY
	ld a, WEATHER_SUN
	jr z, .found
	ld a, c
	cp EFFECT_SANDSTORM
	ld a, WEATHER_SANDSTORM
	jr z, .found
	ld a, c
	cp EFFECT_SNOW
	ld a, WEATHER_SNOW
	jr z, .found
	xor a
	ret
.found
	and a
	ret

MSim_BatonPassWins:
; (MSim_EvalSlot, 2nd pass) Baton Pass: carry if its mon has a raised stat
; stage and a teammate that gets those stages wins the 1-on-1 (coming in to
; the player's hit when its mon is faster: the player hasn't moved yet). The
; Baton Pass switch-in pick (AI_MatchupPick with wAIBatonPass) counts the
; stages too, and both count the Substitute, Leech Seed... passed with them.
; Puts the mon that's out and the field back.
	ld hl, wEnemyStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
.raised
	ld a, [hli]
	cp BASE_STAT_LEVEL + 1
	jr nc, .has_boost
	dec c
	jr nz, .raised
	and a
	ret
.has_boost
	ld a, [wMSimDealtIndex]
	ld d, a
	ld a, [wMSimBestDealt]
	ld e, a
	push de
	ld a, [wMSimMode]
	push af
	ld a, 1
	ld [wAIBatonPass], a
	ld a, [wMSimFlags]
	bit MSIM_E_FASTER_F, a
	ld a, 1 << MSIM_MODE_ENTRY_HIT_F
	jr nz, .got_mode
	xor a
.got_mode
	ld [wMSimMode], a
	call MSim_FindBest
	xor a
	ld [wAIBatonPass], a
	pop af
	ld [wMSimMode], a
	call MSim_RestoreEnemy
	call MSim_RestoreField
	pop de
	ld a, d
	ld [wMSimDealtIndex], a
	ld a, e
	ld [wMSimBestDealt], a
	ld a, [wMSimBestIndex]
	cp $ff
	ret z ; (no carry)
	scf
	ret

MSim_SubThenBoost:
; (MSim_EvalSlot: its Substitute, fighting on straight away, lost) Carry if
; "put the Substitute up, then set up behind it" wins (MSim_RunBoost), when
; its mon has a boosting move: the Substitute costs 1/4 of its max HP, and the
; player's hit that turn lands on it if the player's faster, else on the
; Substitute. The run's HP stay.
	ld a, [wMSimT1Effect]
	cp MSIM_FIELD_SUBSTITUTE
	jr nz, .no
	call MSim_FindBoost
	jr nc, .no
	push hl
	call MSim_ResetActive
	ld a, 2
	call MSim_EnemyMaxShare ; bc = the Substitute's HP
	ld a, b
	and a
	jr nz, .no_pop ; (over 255: not in a byte)
	push bc
	call MSim_SubtractEnemyHP
	pop bc
	jr c, .no_pop
	ld a, [wMSimFlags]
	bit MSIM_E_FASTER_F, a
	jr nz, .on_sub
	; slower: the player's hit lands on its mon first
	push bc
	ld a, [wMSimPlayerDmg]
	ld b, a
	ld a, [wMSimPlayerDmg + 1]
	ld c, a
	call MSim_SubtractEnemyHP
	pop bc
	jr c, .no_pop
	jr .got_sub
.on_sub
	; faster: on the Substitute
	ld a, [wMSimPlayerDmg]
	and a
	jr nz, .no_pop
	ld a, [wMSimPlayerDmg + 1]
	ld b, a
	ld a, c
	sub b
	jr c, .no_pop
	jr z, .no_pop
	ld c, a
.got_sub
	; it's up (as if it had been there): MSim_SetupSubstitutes counts its hits
	ld a, [wEnemySubstituteHP]
	ld d, a
	ld a, [wEnemySubStatus4]
	ld e, a
	push de
	ld a, c
	ld [wEnemySubstituteHP], a
	ld hl, wEnemySubStatus4
	set SUBSTATUS_SUBSTITUTE, [hl]
	call MSim_SaveStart
	pop de
	pop hl
	push de
	call MSim_RunBoost
	pop de
	push af
	ld a, d
	ld [wEnemySubstituteHP], a
	ld a, e
	ld [wEnemySubStatus4], a
	call MSim_RestoreEnemyLevels
	pop af
	ret

.no_pop
	pop hl
.no
	and a
	ret

MSim_RestoreEnemyLevels:
; (after MSim_RunBoost) Its stat stages and stats as before. Preserves af.
	push af
	ld hl, wMSimSavedLevels
	ld de, wEnemyStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_FromSaveBank
	ld hl, wMSimSavedStats
	ld de, wEnemyStats
	ld c, NUM_BATTLE_STATS * 2
	call MSim_FromSaveBank
	pop af
	ret

MSim_ApplySubstitute:
; The enemy's mon puts up a Substitute (1/4 of its max HP, fails if that
; would leave nothing). It takes the player's next hits until they add up to
; its HP (at most 3; Infiltrator goes through it). a = 0.
	ld a, 2
	call MSim_EnemyMaxShare
	push bc
	ld hl, wMSimEnemyHP
	inc hl
	ld a, [hld]
	sub c
	ld a, [hl]
	sbc b
	pop bc
	jr c, .done
	jr nz, .pay
	inc hl
	ld a, [hld]
	sub c
	jr z, .done ; (exactly its HP: it fails)
.pay
	push bc
	call MSim_SubtractEnemyHP
	pop bc
	ld a, [wBattleMonSpecies]
	push bc
	ld hl, InfiltratorPokemon
	ld d, BANK(InfiltratorPokemon)
	call MSim_IsInFarAbilityList
	pop bc
	jr c, .done
	ld hl, wMSimPlayerDmg
	call MSim_SubHits
	rrca
	rrca
	ld b, a
	ld a, [wMSimFieldTurns]
	and ~MSIM_SUB_MASK
	or b
	ld [wMSimFieldTurns], a
.done
	xor a
	ret

MSim_SubHits:
; bc = a Substitute's HP, hl = the attacker's hit: a = how many hits it
; takes (1-3; 3 if the hit does nothing).
	ld a, [hli]
	ld d, a
	ld e, [hl]
	or e
	ld a, 3
	ret z
	ld a, 0
.loop
	inc a
	cp 3
	ret nc
	; HP -= hit; done when nothing is left
	push af
	ld a, c
	sub e
	ld c, a
	ld a, b
	sbc d
	ld b, a
	jr c, .broken
	or c
	jr z, .broken
	pop af
	jr .loop
.broken
	pop af
	ret

MSim_SetupSubstitutes:
; (MSim_SetupSides) Substitutes already up in the battle: how many hits each
; takes. (Clears the rest of wMSimFieldTurns.)
	xor a
	ld [wMSimFieldTurns], a
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr z, .player
	ld a, [wBattleMonSpecies]
	ld hl, InfiltratorPokemon
	ld d, BANK(InfiltratorPokemon)
	call MSim_IsInFarAbilityList
	jr c, .player
	ld a, [wEnemySubstituteHP]
	ld c, a
	ld b, 0
	ld hl, wMSimPlayerDmg
	call MSim_SubHits
	rrca
	rrca
	ld [wMSimFieldTurns], a
.player
	ld hl, wMSimTrapTurns
	ld a, [hl]
	and ~MSIM_SUB_MASK
	ld [hl], a
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret z
	ld a, [wEnemyMonSpecies]
	ld hl, InfiltratorPokemon
	ld d, BANK(InfiltratorPokemon)
	call MSim_IsInFarAbilityList
	ret c
	ld a, [wPlayerSubstituteHP]
	ld c, a
	ld b, 0
	ld hl, wMSimEnemyDmg
	call MSim_SubHits
	rrca
	rrca
	ld hl, wMSimTrapTurns
	or [hl]
	ld [hl], a
	ret

MSim_EnemyHitsSubstitute:
; (the enemy's mon is about to hit) Carry if the player's Substitute takes
; this hit instead.
	ld hl, wMSimTrapTurns
	jr MSim_HitsSubstitute

MSim_PlayerHitsSubstitute:
; The same for the player's hit and the enemy's Substitute.
	ld hl, wMSimFieldTurns
	; fallthrough

MSim_HitsSubstitute:
	ld a, [hl]
	and MSIM_SUB_MASK
	ret z ; (no carry)
	; (a status move's turn doesn't hit it)
	ld a, l
	cp LOW(wMSimTrapTurns)
	ld de, wMSimEnemyHit
	jr z, .got_hit
	ld de, wMSimPlayerHit
.got_hit
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	or b
	ret z ; (no carry)
	ld a, [hl]
	sub 1 << 6
	ld [hl], a
	scf
	ret

MSim_FlipTurnOrder:
; Trick Room starts or ends: the other mon is the faster one now.
	ld hl, wMSimFlags
	ld a, [hl]
	xor 1 << MSIM_E_FASTER_F
	ld [hl], a
	ret
