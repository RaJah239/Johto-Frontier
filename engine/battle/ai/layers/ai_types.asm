AI_Types:
; Dismiss any move that the player is immune to.
; Encourage super-effective moves.
; Discourage not very effective moves when another damaging move of another
; type hits it at least neutrally.

	ld hl, wEnemyAIMoveScores - 1
	ld de, wEnemyMonMoves
	ld b, NUM_MOVES + 1
.checkmove
	dec b
	ret z

	inc hl
	ld a, [de]
	and a
	ret z

	inc de
	call AIGetEnemyMove

	push hl
	push bc
	push de
	ld a, 1
	ldh [hBattleTurn], a
	callfar BattleCheckTypeMatchup
	pop de
	pop bc
	pop hl

; ignore type effectiveness for 0-damage status moves
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .checkmove

	ld a, [wTypeMatchup]
	and a
	jr z, .immune
	cp EFFECTIVE
	jr z, .checkmove
	jr c, .noteffective

; super effective; doubly so (4x) counts twice; not for fixed damage
	ld c, a
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_SUPER_FANG
	jr z, .checkmove
	cp EFFECT_STATIC_DAMAGE
	jr z, .checkmove
	cp EFFECT_LEVEL_DAMAGE
	jr z, .checkmove
	ld a, c
	dec [hl]
	cp SUPER_EFFECTIVE * 2
	jr c, .checkmove
	dec [hl]
	jr .checkmove

.noteffective
; Discourage this move if there are any moves of a different type that do
; at least neutral damage (and can be used: a score below 80).
	push hl
	push de
	push bc
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld d, a
	ld hl, wEnemyMonMoves
	lb bc, NUM_MOVES + 1, 0
.checkmove2
	dec b
	jr z, .movesdone

	ld a, [hli]
	and a
	jr z, .movesdone

	push af
	push hl
	push de
	ld de, wEnemyAIMoveScores - wEnemyMonMoves - 1
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	cp 80
	jr nc, .unusable
	pop af
	call AIGetEnemyMove
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	cp d
	jr z, .checkmove2
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .checkmove2
	; that only counts if it isn't resisted too
	push hl
	push de
	push bc
	callfar BattleCheckTypeMatchup
	pop bc
	pop de
	pop hl
	ld a, [wTypeMatchup]
	cp EFFECTIVE
	jr c, .checkmove2

	ld c, a
.movesdone
	ld a, c
	pop bc
	pop de
	pop hl
	and a
	jmp z, .checkmove
	inc [hl]
	jmp .checkmove

.unusable
	pop af
	jr .checkmove2

.immune
	call AIDiscourageMove
	jmp .checkmove
