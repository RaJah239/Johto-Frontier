ShadowTagPokemon_AI:
INCLUDE "data/abilities/trapping_abilities/shadow_tag_mons.asm" ; (the battle's list)

ArenaTrapPokemon_AI:
INCLUDE "data/abilities/trapping_abilities/arena_trap_mons.asm" ; (the battle's list)

MagnetPullPokemon_AI:
INCLUDE "data/abilities/trapping_abilities/magnet_pull_mons.asm" ; (the battle's list)

RunAwayPokemon_AI:
INCLUDE "data/abilities/trapping_abilities/run_away_mons.asm" ; (the battle's list)

AI_TryMatchupSwitch:
; At the start of a turn, switch out if the mon that's out loses the 1-on-1
; and another one wins it (AI_MatchupSwitch).

	ld a, [wBattleMode]
	cp WILD_BATTLE
	ret z

	ld a, [wLinkMode]
	and a
	ret nz

	farcall CheckEnemyLockedIn
	ret nz

	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	ret nz

	ld a, [wEnemyWrapCount]
	and a
	ret nz

	; stay in if the mon that's out wins the 1-on-1; otherwise switch to one
	; that wins (AI_MatchupSwitch, engine/battle/ai/matchup.asm)
	call IsEnemyTrapped
	jr c, .stay
	call IsEnemyStayInMon
	jr c, .stay
	farcall AI_MatchupSwitch
	ret nc
	call AI_PivotInsteadOfSwitch
	jmp nc, AI_Switch
.stay
	and a
	ret

AI_TrySwitch:
; switch to wEnemySwitchMonIndex unless trapped, already set up
; (+2 Attack / Sp. Atk / Defense / Sp. Def) or no other mon is alive.
	call IsEnemyTrapped
	ret c
	call IsEnemyStayInMon
	ret c

	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
	ret nc
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	ret nc
	ld a, [wEnemyDefLevel]
	cp BASE_STAT_LEVEL + 2
	ret nc
	ld a, [wEnemySDefLevel]
	cp BASE_STAT_LEVEL + 2
	ret nc

	ld a, [wOTPartyCount]
	ld c, a
	ld hl, wOTPartyMon1HP
	ld d, 0
.SwitchLoop:
	ld a, [hli]
	ld b, a
	ld a, [hld]
	or b
	jr z, .fainted
	inc d
.fainted
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	dec c
	jr nz, .SwitchLoop

	ld a, d
	cp 2
	jr c, .stay
	call AI_PivotInsteadOfSwitch
	jmp nc, AI_Switch
.stay
	and a
	ret

AI_PlanSwitch::
; PlanAISwitch, with the ability flags worked out once for it (engine/battle/ai/ability_flags.asm):
; AI_Think's, or its own when called alone.
	ld a, [wAbilityCacheOn]
	and a
	jr nz, PlanAISwitch
	newfarcall AbilityCacheOn
	call PlanAISwitch
	xor a
	ld [wAbilityCacheOn], a
	ret

PlanAISwitch:
; Before the player's choice is known (AI_Think, right after AIChooseMove; the
; menu may be open already, but nothing here reads it):
; decide now whether the enemy's mon switches out this turn, against the
; player's mon that's out at the start of the turn, so the AI never reacts to
; what the player picks (a move, or a switch of its own). The decision is
; kept in wAITeleportPlan (and wEnemySwitchMonIndex) for TryEnemySwitch:
; - it would switch (AI_Smart_Switch asked for it, or AI_MatchupSwitch finds
;   a mon that does better): a faster U-turn / Volt Switch hits and switches
;   (AI_PivotInsteadOfSwitch); a mon that knows Teleport uses it 90% of the
;   time (it has to be its move before the turn order is set) and switches
;   10%; otherwise it switches;
; - otherwise it stays in.
; Wild and link battles: no plan (TryEnemySwitch decides as before).
	xor a ; AI_TELEPORT_PLAN_NONE
	ld [wAITeleportPlan], a
	ld a, [wBattleMode]
	dec a
	ret z
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wEnemyIsSwitching]
	and a
	jr nz, .smart_switch

	; the start-of-turn switch, as AI_TryMatchupSwitch decides it
	farcall CheckEnemyLockedIn
	jr nz, .use_move ; locked into its move
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jr nz, .stay
	ld a, [wEnemyWrapCount]
	and a
	jr nz, .stay
	call IsEnemyTrapped
	jr c, .stay
	call IsEnemyStayInMon
	jr c, .stay
	farcall AI_MatchupSwitch
	jr nc, .stay
	call AI_SwitchBackLoop
	jr c, .stay
.would_switch
	call AI_PivotInsteadOfSwitch
	jr c, .use_move ; it hits and switches with its pivot move
	call AI_FindTeleportSlot
	jr nc, .switch
	call Random
	cp 10 percent
	jr c, .switch
	call .teleport
.use_move
	ld a, AI_TELEPORT_PLAN_MOVE
	ld [wAITeleportPlan], a
	ret

.switch
	ld a, AI_TELEPORT_PLAN_SWITCH
	ld [wAITeleportPlan], a
	ret

.smart_stay
	xor a
	ld [wEnemyIsSwitching], a
.stay
	ld a, AI_TELEPORT_PLAN_STAY
	ld [wAITeleportPlan], a
	ret

.smart_switch
	; AI_Smart_Switch asked for a switch: only where AI_TrySwitch would make
	; it (not trapped, not set up, another mon left), and not when the move
	; choice found a move that wins against this mon
	ld a, [wMSimMoveWinsVs]
	and a
	jr z, .no_winning_move
	ld hl, wBattleMonSpecies
	cp [hl]
	jr z, .smart_stay
.no_winning_move
	call IsEnemyTrapped
	jr c, .smart_stay
	call IsEnemyStayInMon
	jr c, .smart_stay
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .smart_stay
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .smart_stay
	ld a, [wEnemyDefLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .smart_stay
	ld a, [wEnemySDefLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .smart_stay
	farcall FindAliveEnemyMons
	jr c, .smart_stay
	; which mon: the switch-in picker, against the player's mon now (it takes
	; that mon's hit coming in): one that wins, or that does more than staying
	ld a, [wMSimBestDealt]
	push af
	ld a, 1 ; MSIM_MODE_ENTRY_HIT
	ld [wMSimMode], a
	farcall AI_MatchupPick ; b = the mon, or $ff
	pop af
	ld c, a
	ld a, [wMSimBestIndex]
	inc a
	jr nz, .better
	ld a, c
	ld hl, wMSimBestDealt
	cp [hl]
	jr nc, .smart_stay
.better
	inc b
	jr z, .smart_stay
	ld a, b
	ld [wEnemySwitchMonIndex], a
	call AI_SwitchBackLoop
	jr c, .smart_stay
	xor a
	ld [wEnemyIsSwitching], a ; (AI_Switch sets it again when it switches)
	jmp .would_switch

.teleport
	; Teleport is its move this turn
	call AI_FindTeleportSlot
	ld a, c
	ld [wCurEnemyMoveNum], a
	ldmove TELEPORT
	ld [wCurEnemyMove], a
	ret

AI_SwitchBackLoop:
; Carry if the planned switch (wEnemySwitchMonIndex) sends back the mon that
; the one out replaced by its last switch, against the same player's mon: no
; back-and-forth that gives the player free turns.
	ld a, [wAISwitchedTo]
	ld hl, wCurOTMon
	cp [hl]
	jr nz, .no
	ld a, [wAISwitchedVs]
	ld hl, wBattleMonSpecies
	cp [hl]
	jr nz, .no
	ld a, [wEnemySwitchMonIndex]
	dec a
	ld hl, wAISwitchedFrom
	cp [hl]
	jr nz, .no
	scf
	ret
.no
	and a
	ret

AI_FindTeleportSlot:
; Carry and c = the slot (0-3) if the enemy's mon can use Teleport now: it
; knows it with PP left, it isn't disabled or locked into another move
; (Encore, a Choice item), nothing stops its status moves (Taunt, its Assault
; Vest), and another of its mons can come in.
	ld a, [wEnemyTauntCount]
	and a
	jr nz, .no
	ld a, [wEnemyMonItem]
	cp ASSAULT_VEST
	jr z, .no
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr nz, .no
	ld c, 0
.loop
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	cpmove TELEPORT
	jr z, .found
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
.no
	and a
	ret

.found
	ld a, [wEnemyDisabledMove]
	cpmove TELEPORT
	jr z, .no
	ld hl, wEnemyMonPP
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, .no
	push bc
	farcall FindAliveEnemyMons
	pop bc
	jr c, .no ; nobody to switch to
	scf
	ret

AI_PivotInsteadOfSwitch:
; The enemy is about to switch out. If it's faster than the player's mon and
; can use U-turn or Volt Switch (EFFECT_HIT_AND_SWITCH), it hits and switches
; with that instead: make it the enemy's move this turn and return carry.
; With both, the one that does more damage; never one the player's mon is
; immune to (Volt Switch into a Ground type or Grounded).
; 10% of the time it just switches, so the pivot isn't a sure thing.
; A slower one whose free switch the 1-on-1 check counted on (wAISlowPivot,
; MSim_SlowPivot) always uses it: it goes out after the player's hit.
	ld hl, wAISlowPivot
	ld a, [hl]
	ld [hl], 0
	and a
	jr nz, .slow
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a ; Encore or a Choice item: locked into its move
	jmp nz, .no
	call Random
	cp 10 percent
	jmp c, .no
	call DoesAIOutSpeedPlayer
	ret nc
	; (it would miss a mon in the air or underground, and not switch)
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jmp nz, .no
.slow
	ld hl, wCurDamage
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl ; (the AI's damage calcs overwrite it)
	ld bc, $ff ; b = slot, c = the best slot so far ($ff: none)
	ld de, 0 ; its damage
.loop
	ld hl, wEnemyMonMoves
	ld a, b
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and a
	jr z, .next
	ld hl, wEnemyDisabledMove
	cp [hl]
	jr z, .next
	push af
	ld hl, wEnemyMonPP
	ld a, b
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and PP_MASK
	jr z, .next_pop
	pop af
	push af
	call AIGetEnemyMove
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_HIT_AND_SWITCH
	jr nz, .next_pop
	push bc
	push de
	call AIDamageCalc
	pop de
	pop bc
	; damage 0: the player's type is immune (Electric into Ground) or its
	; ability is
	ld a, [wCurDamage]
	ld h, a
	ld a, [wCurDamage + 1]
	ld l, a
	or h
	jr z, .next_pop
	; more than the best so far (de)?
	ld a, e
	sub l
	ld a, d
	sbc h
	jr nc, .next_pop
	ld d, h
	ld e, l
	ld c, b
.next_pop
	pop af
.next
	inc b
	ld a, b
	cp NUM_MOVES
	jr nz, .loop

	pop hl
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
	ld a, c
	cp $ff
	jr z, .no
	; use it this turn (as ParseEnemyAction does for the AI's move)
	ld [wCurEnemyMoveNum], a
	ld hl, wEnemyMonMoves
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ld [wCurEnemyMove], a
	call SetEnemyTurn
	callfar UpdateMoveData
	xor a
	ld [wEnemyCharging], a
	ld [wEnemyProtectCount], a
	scf
	ret

.no
	and a
	ret

IsEnemyStayInMon:
; carry if the enemy's mon never switches out by choice: its moveset is what
; turns the battle (e.g. Smeargle's hazards and Fury Drive), so it stays in
; and uses it. It's still replaced normally when it faints.
; Also carry for a trainer without AI_BOSS_SWITCH that has already switched
; AI_NONBOSS_SWITCH_CAP times this battle (wAISwitchCount, counted in
; AI_Switch; pivot moves and Teleport don't count).
	ld a, [wAISwitchCount]
	cp AI_NONBOSS_SWITCH_CAP
	jr c, .not_capped
	call AI_IsBossTrainer
	jr c, .not_capped ; a boss: no cap
	scf ; capped: stays in
	ret
.not_capped
	ld a, [wEnemyMonSpecies]
	ld hl, StayInPokemon_AI
	jmp IsInSpeciesList

AI_IsBossTrainer::
; Carry if the trainer's class has AI_BOSS_SWITCH (data/trainers/attributes.asm;
; the Battle Tower uses the first class's attributes, as AIChooseMove does).
	ld hl, TrainerClassAttributes + TRNATTR_AI_MOVE_WEIGHTS
	ld a, [wInBattleTowerBattle]
	bit 0, a
	jr nz, .got_attributes
	ld a, [wTrainerClass]
	dec a
	ld bc, NUM_TRAINER_ATTRIBUTES
	call AddNTimes
.got_attributes
	ld a, BANK(TrainerClassAttributes)
	call GetFarByte
	and AI_BOSS_SWITCH
	ret z ; (carry clear)
	scf
	ret

AI_SwitchStayChance::
; a = the chance AI_MatchupSwitch stays in anyway (every trainer: only the
; switch cap differs).
	ld a, AI_BOSS_STAY_CHANCE
	ret

StayInPokemon_AI:
	dw SMEARGLE
	dw -1 ; end

IsEnemyTrapped:
; carry if the enemy's mon can't switch out: the player used Mean Look or
; Spider Web (the user's SUBSTATUS_CANT_RUN means "my opponent can't leave"),
; the enemy is caught by Wrap / Fire Spin / Sand Tomb / Whirlpool, or the
; player's ability traps it, or its own Aqua Ring roots it. Run Away escapes
; all but the Aqua Ring (as TeleportUserTrapped).
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_AQUA_RING, a
	jr nz, .trapped
	ld a, [wEnemyMonSpecies]
	ld hl, RunAwayPokemon_AI
	call IsInAbilityList
	jr c, .free
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jr nz, .trapped
	ld a, [wEnemyWrapCount]
	and a
	jr z, IsEnemyTrappedByPlayerAbility
.trapped
	scf
	ret
.free
	and a
	ret

IsPlayerRunAway::
; (farcall) carry if the player's mon has Run Away.
	ld a, [wBattleMonSpecies]
	ld hl, RunAwayPokemon_AI
	jmp IsInAbilityList

IsEnemyTrappedByPlayerAbility:
; carry if the player's mon traps the enemy's: Shadow Tag; Arena Trap (unless
; the enemy is Flying or levitates); Magnet Pull (a Steel enemy). Run Away
; escapes all of them.
	ld a, [wEnemyMonSpecies]
	ld hl, RunAwayPokemon_AI
	call IsInAbilityList
	jr c, .not_trapped

	ld a, [wBattleMonSpecies]
	ld hl, ShadowTagPokemon_AI
	call IsInAbilityList
	ret c

	ld a, [wBattleMonSpecies]
	ld hl, ArenaTrapPokemon_AI
	call IsInAbilityList
	jr nc, .magnet_pull
	ld a, [wEnemyMonSpecies]
	ld hl, LevitatePokemon
	call IsInAbilityList
	jr c, .magnet_pull
	ld a, [wEnemyMonType1]
	cp FLYING
	jr z, .magnet_pull
	ld a, [wEnemyMonType2]
	cp FLYING
	jr z, .magnet_pull
	scf
	ret

.magnet_pull
	ld a, [wBattleMonSpecies]
	ld hl, MagnetPullPokemon_AI
	call IsInAbilityList
	jr nc, .not_trapped
	ld a, [wEnemyMonType1]
	cp STEEL
	jr z, .trapped
	ld a, [wEnemyMonType2]
	cp STEEL
	jr z, .trapped
.not_trapped
	and a
	ret

.trapped
	scf
	ret

AI_Switch:
; Switch the enemy's active mon out (wEnemySwitchMonIndex, or the switch-in
; picker's choice). Used by link battles (EnemyMonEntrance); the AI itself
; doesn't switch out by itself.
	ld hl, wAISwitchCount ; (the cap for non-boss trainers: IsEnemyStayInMon)
	inc [hl]
	jr nz, .counted_switch
	dec [hl]

.counted_switch
	ld a, $1
	ld [wEnemyIsSwitching], a
	ld [wEnemyGoesFirst], a
	xor a
	ldh [hBattleTurn], a
	callfar PursuitSwitch

	push af
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Status
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, wEnemyMonStatus
	ld bc, MON_MAXHP - MON_STATUS
	call CopyBytes
	ld a, [wCurOTMon]
	ld [wAISwitchedFrom], a
	pop af

	jr c, .skiptext
	ld hl, EnemyWithdrewText
	call PrintText
	farcall RegeneratorShowEnemy

.skiptext
	ld a, 1
	ld [wBattleHasJustStarted], a
	callfar NewEnemyMonStatus
	callfar ResetEnemyStatLevels
	ld hl, wPlayerSubStatus1
	res SUBSTATUS_IN_LOVE, [hl]
	farcall EnemySwitch
	ld a, [wCurOTMon]
	ld [wAISwitchedTo], a
	ld a, [wBattleMonSpecies]
	ld [wAISwitchedVs], a
	ld a, 1
	ld [wMSimJustSwitched], a ; (AI_MatchupSwitch: next turn it leaves only for a winner)
	farcall ResetBattleParticipants
	xor a
	ld [wBattleHasJustStarted], a
	ld a, [wLinkMode]
	and a
	ret nz
	scf
	ret

EnemyWithdrewText:
	text_far _EnemyWithdrewText
	text_end
