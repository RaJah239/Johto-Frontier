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
	and a
	ret z ; no more moves

	call AIGetEnemyMove

; Ignore this move if its power is 0 or 1.
; Moves such as Seismic Toss, Hidden Power,
; Counter have a base power of 1. Return and Frustration also have a base power
; of 1, but their real power comes from happiness, so they are still discouraged.
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_RETURN
	jr z, .discourage
	cp EFFECT_FRUSTRATION
	jr z, .discourage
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
; critical hits first: they add nothing to a hit that already takes all the HP
	call AI_ExpectedCritDamage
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
	newfarcall AI_EnemyMoveAccuracy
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
	jmp PopBCDEHL

AI_ExpectedCritDamage:
; wCurDamage *= the average gain from critical hits (1.5x), by the move's
; critical stage: +0 1/24 (49/48), +1 1/8 (17/16), +2 1/2 (5/4), +3 or more
; always (3/2). Stages: Focus Energy +2, a high-critical move +1, Scope Lens
; +1, Super Luck +1. None against Crit Guard.
; Slash Crits / Leaf Blade Crits always (AI_CritStage).
	ld a, 1
	ldh [hBattleTurn], a
	newfarcall AI_CritStage
	cp 4
	ret nc ; it can't crit
	ld c, a
	ld hl, .Factors
	ld a, c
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
	ld hl, wCurDamage
	ldh a, [hQuotient + 1]
	and a
	jr nz, .overflow
	ldh a, [hQuotient + 2]
	ld [hli], a
	ldh a, [hQuotient + 3]
	ld [hl], a
	ret

.overflow
	ld a, $ff
	ld [hli], a
	ld [hl], a
	ret

.Factors:
	db 49, 48
	db 17, 16
	db  5,  4
	db  3,  2
