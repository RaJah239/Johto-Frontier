AI_LooseMoveChoice:
; Farcalled by AIChooseMove just before it picks one of the moves with the
; lowest score. Regular (non-boss) trainers are a little less predictable:
; AI_NONBOSS_LOOSE_CHANCE of the time, the moves one point above the lowest
; score join the random pick. Bosses (AI_BOSS_SWITCH) always take the best.
	call AI_IsBossTrainer
	ret c
	call Random
	cp AI_NONBOSS_LOOSE_CHANCE
	ret nc

	; c = the lowest score
	ld hl, wEnemyMonMoves
	ld de, wEnemyAIMoveScores
	lb bc, NUM_MOVES, $ff
.find_min
	ld a, [hli]
	and a
	jr z, .min_next
	ld a, [de]
	cp c
	jr nc, .min_next
	ld c, a
.min_next
	inc de
	dec b
	jr nz, .find_min

	; the moves at lowest + 1 get the lowest score
	inc c
	ret z
	ld hl, wEnemyMonMoves
	ld de, wEnemyAIMoveScores
	ld b, NUM_MOVES
.join
	ld a, [hli]
	and a
	jr z, .next
	ld a, [de]
	cp c
	jr nz, .next
	dec a
	ld [de], a
.next
	inc de
	dec b
	jr nz, .join
	ret
