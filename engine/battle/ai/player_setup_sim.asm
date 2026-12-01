; The player setting up in the 1-on-1.
; MSim_Run assumes the player's mon just attacks (or heals). A run the enemy
; wins only counts as a win when the player's mon couldn't turn it around by
; using its boosting move once or twice first (MSIM_PLAYER_MAX_BOOSTS) and
; then attacking. The boosts aren't worked out with the damage formula (too
; slow): the hits are scaled by the stat stage multipliers instead.

DEF MSIM_PLAYER_MAX_BOOSTS EQU 2

MSim_RunVsSetupBoss:
; MSim_RunVsSetup for boss trainers (AI_BOSS_SWITCH), MSim_Run for the rest:
; the switch check plays out many fights, so only bosses pay for it.
	newfarcall AI_IsBossTrainer
	jmp nc, MSim_Run
	; fallthrough

MSim_RunVsSetup:
; MSim_Run, but no win if the player's mon could set up and win instead
; (then a = MSIM_PLAYER_WINS and the HP are those of that run).
	call MSim_PlayerSetupFind
	jmp nc, MSim_Run
	call MSim_PlayerSetupSave
	call MSim_Run
	ret nc
	call MSim_PlayerSetupBeats
	jr c, .beaten
	scf
	ret
.beaten
	ld a, MSIM_PLAYER_WINS
	and a
	ret

MSim_PlayerSetupFind:
; Carry and wMSimBoostPtr = the stat changes of the player's mon's first
; boosting move with PP left (MSim_BoostEffects), if it can set up: not
; Taunted, Encored (or Choice-locked), in a rampage, Rollout or a charging
; move, asleep past this turn, or Contrary; and the enemy's mon doesn't have
; Unaware (it ignores the boosts).
	ld a, [wPlayerTauntCount]
	and a
	jr nz, .no
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr nz, .no
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_CHARGED
	jr nz, .no
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_ROLLOUT, a
	jr nz, .no
	ld a, [wBattleMonStatus]
	and SLP_MASK
	cp 2
	jr nc, .no
	ld a, [wBattleMonSpecies]
	newfarcall IsContrarySpecies
	jr c, .no
	ld a, [wEnemyMonSpecies]
	ld hl, UnawarePokemon
	ld d, BANK(UnawarePokemon)
	call MSim_IsInFarAbilityList
	jr c, .no

	ld hl, wBattleMonMoves
	ld de, wBattleMonPP
	ld b, NUM_MOVES
.loop
	ld a, [hli]
	and a
	jr z, .no
	ld c, a
	ld a, [de]
	inc de
	and PP_MASK
	jr z, .next
	push hl
	push de
	push bc
	ld a, c
	dec a
	ld hl, Moves + MOVE_EFFECT
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
	ld c, a
	ld hl, MSim_BoostEffects
.find
	ld a, [hli]
	cp -1
	jr z, .not_boost
	cp c
	jr z, .found
	ld de, NUM_BATTLE_STATS
	add hl, de
	jr .find
.found
	ld a, l
	ld [wMSimBoostPtr], a
	ld a, h
	ld [wMSimBoostPtr + 1], a
	pop bc
	pop de
	pop hl
	scf
	ret
.not_boost
	pop bc
	pop de
	pop hl
.next
	dec b
	jr nz, .loop
.no
	and a
	ret

MSim_PlayerSetupSave:
; Save the start of the run (HP, recharge state, damages, per-side flags and
; the enemy's forced first move) for MSim_PlayerSetupBeats. Uses the save
; space of the enemy's set-up plans (MSim_RunBoostPlans), which never run at
; the same time.
	call MSim_SaveStart
	ld a, [wMSimT1Kind]
	ld [wMSimBoostFirstHeal], a
	ld hl, wMSimEnemyDmg
	ld de, wMSimSavedBoostDmg
	ld c, 8
	call MSim_ToSaveBank
	ld hl, wMSimFlags
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wMSimDrainRates
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wMSimEnemyGWDmg
	ld c, 4
	call MSim_ToSaveBank
	ld hl, wMSimEnemyHBDmg
	ld c, 4
	jmp MSim_ToSaveBank

MSim_PlayerSetupRestore:
	ld hl, wMSimSavedBoostDmg
	ld de, wMSimEnemyDmg
	ld c, 8
	call MSim_FromSaveBank
	ld de, wMSimFlags
	ld c, 1
	call MSim_FromSaveBank
	ld de, wMSimDrainRates
	ld c, 1
	call MSim_FromSaveBank
	ld de, wMSimEnemyGWDmg
	ld c, 4
	call MSim_FromSaveBank
	ld de, wMSimEnemyHBDmg
	ld c, 4
	call MSim_FromSaveBank
	call MSim_SetupSides
	ld hl, wMSimStartHP
	ld de, wMSimEnemyHP
	ld bc, 4
	call CopyBytes
	ld a, [wMSimStartRecharge]
	ld [wMSimRecharge], a
	ld a, [wMSimBoostFirstHeal]
	ld [wMSimT1Kind], a
	ret

MSim_PlayerSetupBeats:
; (after MSim_PlayerSetupSave and a run the enemy won) Carry if the player's
; mon wins (or the enemy no longer wins) when it boosts N times first, for
; N = 1 .. MSIM_PLAYER_MAX_BOOSTS. On each setup turn it boosts instead of
; attacking, unless its hit would KO now (then it just fights), or it heals,
; sleeps or recharges (a plain turn). The enemy's mon hits it every turn,
; before the boost if it moves first.
	ld a, 1
	ld [wMSimBoostsPlanned], a
.plan
	call MSim_PlayerSetupRestore
	ld a, [wMSimBoostsPlanned]
	ld [wMSimBoostsLeft], a
	ld a, MSIM_MAX_TURNS
	ld [wMSimTurns], a
.setup_turn
	call MSim_ChooseActions
	; its hit KOs now: it fights
	ld hl, wMSimPlayerHit
	ld de, wMSimEnemyHP
	call MSim_WordGE
	jr c, .fight
	; it heals, or can't act: a plain turn
	ld a, [wMSimFlags3]
	bit MSIM_P_HEALS_F, a
	jr nz, .plain_turn
	ld a, [wMSimPlayerSleep]
	and a
	jr nz, .plain_turn
	ld a, [wMSimRecharge]
	bit MSIM_P_RECHARGING_F, a
	jr nz, .plain_turn
	; the enemy moves first (priority, or faster): it hits, then the boost
	ld a, [wMSimFlags]
	bit MSIM_E_PRIO_THIS_F, a
	jr nz, .enemy_first
	bit MSIM_E_FASTER_F, a
	jr nz, .enemy_first
	; the boost first: then the enemy hits the boosted mon
	call MSim_PlayerBoost
	call MSim_ChooseActions
	call MSim_EnemyActs
	and a
	jr nz, .turn_result
	jr .residual

.enemy_first
	call MSim_EnemyActs
	and a
	jr nz, .turn_result
	; put to sleep this turn: no boost
	ld a, [wMSimPlayerSleep]
	and a
	jr z, .boost
	call MSim_PlayerActs
	and a
	jr nz, .turn_result
	jr .end_of_turn
.boost
	call MSim_PlayerBoost
.residual
	call MSim_PlayerResidual
	and a
	jr nz, .turn_result
.end_of_turn
	call MSim_EndOfTurn
	and a
	jr nz, .turn_result
	ld a, [wMSimBoostsLeft]
	and a
	jr nz, .next_turn
	xor a
	ld [wMSimT1Kind], a
.fight
	call MSim_Run
	jr c, .bigger_plan
	scf ; the enemy doesn't win any more
	ret

.plain_turn
	call MSim_PlayTurn
	and a
	jr nz, .turn_result
.next_turn
	xor a
	ld [wMSimT1Kind], a ; (the forced move is only for the first turn)
	ld hl, wMSimTurns
	dec [hl]
	jr nz, .setup_turn
	; out of turns while setting up: the enemy doesn't win
	scf
	ret

.turn_result
	cp MSIM_ENEMY_WINS
	jr z, .bigger_plan
	scf ; the player's mon wins
	ret

.bigger_plan
	ld hl, wMSimBoostsPlanned
	ld a, [hl]
	cp MSIM_PLAYER_MAX_BOOSTS
	jr nc, .holds
	inc [hl]
	jmp .plan
.holds
	and a
	ret

MSim_PlayerBoost:
; The player's mon uses its boosting move (wMSimBoostPtr). Its stages are
; worked out from the real ones (up to +6); its hits, the enemy's hits on it
; and the turn order change by the stat stage multipliers.
	ld a, [wMSimBoostsPlanned]
	ld hl, wMSimBoostsLeft
	sub [hl]
	ld c, a ; boosts used before this one
	dec [hl]
	ld hl, wMSimBoostPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a

	; its hits: Attack for a physical attacker, else Sp. Atk
	push hl
	push bc
	ld a, [wBattleMonSpclAtk]
	ld d, a
	ld a, [wBattleMonSpclAtk + 1]
	ld e, a
	ld a, [wBattleMonAttack + 1]
	sub e
	ld a, [wBattleMonAttack]
	sbc d
	ld a, [hl] ; Attack
	ld de, wPlayerAtkLevel
	jr nc, .got_offense
	inc hl
	inc hl
	inc hl
	ld a, [hl] ; Sp. Atk
	ld de, wPlayerSAtkLevel
.got_offense
	ld b, a
	ld a, [de]
	call .Ratio
	ld hl, wMSimPlayerDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerPrioDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerGWDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerHBDmg
	call MSim_ScaleWord
	pop bc
	pop hl

	; the enemy's hits on it: Defense against a physical attacker, else Sp. Def
	push hl
	push bc
	ld a, [wEnemyMonSpclAtk]
	ld d, a
	ld a, [wEnemyMonSpclAtk + 1]
	ld e, a
	ld a, [wEnemyMonAttack + 1]
	sub e
	ld a, [wEnemyMonAttack]
	sbc d
	inc hl
	ld a, [hl] ; Defense
	ld de, wPlayerDefLevel
	jr nc, .got_defense
	inc hl
	inc hl
	inc hl
	ld a, [hl] ; Sp. Def
	ld de, wPlayerSDefLevel
.got_defense
	ld b, a
	ld a, [de]
	call .Ratio
	; (inverse: the higher its defense, the less it takes)
	ld a, d
	ld d, e
	ld e, a
	ld hl, wMSimEnemyDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyPrioDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyGWDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyHBDmg
	call MSim_ScaleWord
	pop bc
	pop hl

	; Speed (Trick Room turns it around: not played out)
	ld a, [wTrickRoomCount]
	and a
	ret nz
	inc hl
	inc hl
	ld a, [hl]
	and a
	ret z
	; its Speed from its real stage to the new one
	ld b, a
	inc c
	ld a, [wPlayerSpdLevel]
	ld e, a
	call .Level
	ld b, a ; new stage
	ld a, e ; real stage
	call .Multipliers
	; (wMSimBoostPlayerLeft: free outside the enemy's set-up plans)
	ld a, [wBattleMonSpeed]
	ld [wMSimBoostPlayerLeft], a
	ld a, [wBattleMonSpeed + 1]
	ld [wMSimBoostPlayerLeft + 1], a
	ld hl, wMSimBoostPlayerLeft
	call MSim_ScaleWord
	; as fast as the enemy's mon or faster: it moves first now
	ld a, [wEnemyMonSpeed + 1]
	ld c, a
	ld a, [wEnemyMonSpeed]
	ld b, a
	ld a, [wMSimBoostPlayerLeft + 1]
	sub c
	ld a, [wMSimBoostPlayerLeft]
	sbc b
	ret c
	ld hl, wMSimFlags
	res MSIM_E_FASTER_F, [hl]
	ret

.Ratio:
; a = the real stage, b = the change per boost, c = boosts used before:
; d / e = the multiplier of the new stage over the one before.
	ld e, a
	ld a, b
	and a
	jr z, .unchanged
	call .Level
	push af ; the stage before this boost
	inc c
	call .Level
	dec c
	ld b, a ; the stage after it
	pop af
	; fallthrough

.Multipliers:
; a = old stage, b = new stage: d / e = multiplier(new) / multiplier(old).
	cp b
	jr z, .unchanged
	push bc
	call .Multiplier ; d / e = multiplier(old)
	pop bc
	push de
	ld a, b
	call .Multiplier ; d / e = multiplier(new)
	pop bc ; b / c = multiplier(old)
	; (d * c) / (e * b)
	ld a, d
	call .Times ; a = a * c
	ld d, a
	ld a, e
	ld c, b
	call .Times
	ld e, a
	ret

.unchanged
	ld de, $0101
	ret

.Level:
; e = the real stage, b = the change per boost, c = boosts: a = the stage
; after them (at most MAX_STAT_LEVEL). Preserves bc, de.
	push bc
	ld a, e
	inc c
.level_loop
	dec c
	jr z, .level_done
	add b
	cp MAX_STAT_LEVEL + 1
	jr c, .level_loop
	ld a, MAX_STAT_LEVEL
.level_done
	pop bc
	ret

.Multiplier:
; a = stage: d / e = its multiplier (+n: (2 + n) / 2; -n: 2 / (2 + n)).
	cp BASE_STAT_LEVEL
	jr c, .lowered
	sub BASE_STAT_LEVEL - 2
	ld d, a
	ld e, 2
	ret
.lowered
	ld d, a
	ld a, BASE_STAT_LEVEL + 2
	sub d
	ld e, a
	ld d, 2
	ret

.Times:
; a = a * c (small numbers). Preserves bc, de.
	push bc
	ld b, a
	xor a
.times_loop
	add b
	dec c
	jr nz, .times_loop
	pop bc
	ret

MSim_ScaleWord:
; The big-endian word at hl *= d / e (at most $ffff). Preserves bc, de, hl.
	ld a, d
	cp e
	ret z
	push hl
	push de
	push bc
	xor a
	ldh [hMultiplicand], a
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hld]
	ldh [hMultiplicand + 2], a
	ld a, d
	ldh [hMultiplier], a
	call Multiply
	pop bc
	pop de
	push de
	push bc
	ld a, e
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 1]
	and a
	jr nz, .max
	ldh a, [hQuotient + 2]
	ld [hli], a
	ldh a, [hQuotient + 3]
	ld [hl], a
	jr .done
.max
	ld a, $ff
	ld [hli], a
	ld [hl], a
.done
	pop bc
	pop de
	pop hl
	ret
