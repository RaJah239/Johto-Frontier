AI_Aggressive:
; Use whatever does the most damage.

; Discourage all damaging moves but the one that does the most damage.
; If no damaging move deals damage to the player (immune),
; no move will be discouraged

; Figure out which attack does the most damage and put it in c.
	ld hl, wEnemyMonMoves
	ld bc, 0
	ld de, 0
.checkmove
	inc b
	ld a, b
	cp NUM_MOVES + 1
	jr z, .gotstrongestmove

	ld a, [hli]
	and a
	jr z, .gotstrongestmove

	push hl
	push de
	push bc
	call AIGetEnemyMove
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .nodamage
	call AIDamageCalc
	pop bc
	pop de
	pop hl

; don't encourage explosion
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_EXPLOSION
	jr z, .checkmove

; Don't count moves the player's ability makes it immune to
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	push hl
	push de
	push bc
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	pop bc
	pop de
	pop hl
	jr c, .checkmove

.continue
	call AI_ExpectedDamage

; Update current move if damage is highest so far
	ld a, [wCurDamage + 1]
	cp e
	ld a, [wCurDamage]
	sbc d
	jr c, .checkmove

	ld a, [wCurDamage + 1]
	ld e, a
	ld a, [wCurDamage]
	ld d, a
	ld c, b
	jr .checkmove

.nodamage
	pop bc
	pop de
	pop hl
	jr .checkmove

.gotstrongestmove
; Nothing we can do if no attacks did damage.
	ld a, c
	and a
	ret z

; Discourage moves that do less damage unless they're reckless too.
	ld hl, wEnemyAIMoveScores - 1
	ld de, wEnemyMonMoves
	ld b, 0
.checkmove2
	inc b
	ld a, b
	cp NUM_MOVES + 1
	ret z

; Ignore this move if it is the highest damaging one.
	cp c
	ld a, [de]
	inc de
	inc hl
	jr z, .checkmove2

	call AIGetEnemyMove

; Ignore this move if its power is 0 or 1.
; Moves such as Seismic Toss, Hidden Power,
; Counter have a base power of 1.
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	cp 2
	jr c, .checkmove2

; If we made it this far, discourage this move.
.discourage
	inc [hl]
	jr .checkmove2

AI_ExpectedDamage:
; wCurDamage = what the hit can actually take off the player (at most its
; HP), times the move's accuracy: a sure 90 beats a 70% accurate 120, and an
; overkill hit counts no more than the HP it takes. Pursuit counts double
; when the player will likely switch out. Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_PURSUIT
	jr nz, .not_pursuit
	call AI_PlayerLikelySwitches
	jr nc, .not_pursuit
	ld hl, wCurDamage + 1
	sla [hl]
	dec hl
	rl [hl]
	jr nc, .not_pursuit
	ld a, $ff
	ld [hli], a
	ld [hl], a
.not_pursuit
	ld a, [wBattleMonHP + 1]
	ld c, a
	ld a, [wBattleMonHP]
	ld b, a
	ld a, [wCurDamage + 1]
	sub c
	ld a, [wCurDamage]
	sbc b
	jr c, .capped
	ld a, b
	ld [wCurDamage], a
	ld a, c
	ld [wCurDamage + 1], a
.capped
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_ALWAYS_HIT
	jr z, .done
	ld a, [wEnemyMoveStruct + MOVE_ACC]
	inc a
	jr z, .done ; 100%
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand], a
	ld a, [wCurDamage]
	ldh [hMultiplicand + 1], a
	ld a, [wCurDamage + 1]
	ldh [hMultiplicand + 2], a
	call Multiply
	; / 256
	ldh a, [hProduct + 1]
	ld [wCurDamage], a
	ldh a, [hProduct + 2]
	ld [wCurDamage + 1], a
.done
	call AI_ExpectedCritDamage
	jmp PopBCDEHL

AI_ExpectedCritDamage:
; wCurDamage *= the average gain from critical hits (1.5x), by the move's
; critical stage: +0 1/24 (49/48), +1 1/8 (17/16), +2 1/2 (5/4), +3 or more
; always (3/2). Stages: Focus Energy +2, a high-critical move +1, Scope Lens
; +1, Super Luck +1. None against Crit Guard.
	ld a, [wBattleMonSpecies]
	ld hl, CritGuardPokemon
	ld d, BANK(CritGuardPokemon)
	call AI_CritList
	ret c
	ld c, 0
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_FOCUS_ENERGY, a
	jr z, .no_focus
	inc c
	inc c
.no_focus
	push bc
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld hl, CriticalHitMoves
	ld d, BANK(CriticalHitMoves)
	call IsInFarByteList
	pop bc
	jr nc, .no_high
	inc c
.no_high
	push bc
	ld a, [wEnemyMonItem]
	ld [wNamedObjectIndex], a
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	pop bc
	cp HELD_CRITICAL_UP
	jr nz, .no_lens
	inc c
.no_lens
	push bc
	ld a, [wEnemyMonSpecies]
	ld hl, SuperLuckPokemon
	ld d, BANK(SuperLuckPokemon)
	call AI_CritList
	pop bc
	jr nc, .no_luck
	inc c
.no_luck
	ld hl, .Factors
	ld a, c
	cp 3
	jr c, .got_stage
	ld a, 3
.got_stage
	add a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hli]
	ldh [hMultiplier], a
	ld b, [hl]
	xor a
	ldh [hMultiplicand], a
	ld a, [wCurDamage]
	ldh [hMultiplicand + 1], a
	ld a, [wCurDamage + 1]
	ldh [hMultiplicand + 2], a
	call Multiply
	ld a, b
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld [wCurDamage], a
	ldh a, [hQuotient + 3]
	ld [wCurDamage + 1], a
	ret

.Factors:
	db 49, 48
	db 17, 16
	db  5,  4
	db  3,  2

AI_CritList:
; a = species, d:hl = an ability's species list: carry if it's in it (and
; Neutralizing Gas doesn't suppress it).
	call IsSpeciesSuppressed
	ccf
	ret nc
	jmp IsInFarByteList
