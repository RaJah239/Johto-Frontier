AI_AddedEffectTiebreak:
; Farcalled by AIChooseMove after the move choice. Among the attacks tied for
; the best score, the ones whose added effect would work now win the tie, the
; bigger chance first (doubled by Blessing): a status the player's mon can get (not against Magic
; Bounce), a flinch when the AI's mon moves first, or a stat drop (not
; through a Substitute; none of them against Ultimate). Nothing changes when
; no tied attack has one.
	; d = the lowest score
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
	ld d, c

	; e = the best chance among the tied attacks
	ld e, 0
	ld c, 0
.best_loop
	call .TiedChance
	jr nc, .best_next
	cp e
	jr c, .best_next
	ld e, a
.best_next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .best_loop
	ld a, e
	and a
	ret z

	; tied moves with a smaller chance lose the tie
	ld c, 0
.demote_loop
	call .TiedChance
	jr nc, .demote_next
	cp e
	jr nc, .demote_next
	inc [hl]
.demote_next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .demote_loop
	ret

.TiedChance:
; c = slot, d = the lowest score: carry if its move is tied for it, with
; a = the chance its added effect works now (0: none) and hl = its score.
; Preserves bc, de.
	push bc
	push de
	ld b, 0
	ld hl, wEnemyMonMoves
	add hl, bc
	ld a, [hl]
	and a
	jr z, .not_tied
	ld hl, wEnemyAIMoveScores
	add hl, bc
	ld a, [hl]
	cp d
	jr nz, .not_tied
	push hl
	ld hl, wEnemyMonMoves
	add hl, bc
	ld a, [hl]
	call AIGetEnemyMove
	call .Chance
	pop hl
	pop de
	pop bc
	scf
	ret

.not_tied
	pop de
	pop bc
	and a
	ret

.Chance:
; a = the chance the added effect of wEnemyMoveStruct works now (0: none).
; None against an Ultimate player mon.
	ld a, [wBattleMonSpecies]
	call IsUltimateSpecies
	jr c, .zero
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .zero
	ld a, [wEnemyMoveStruct + MOVE_CHANCE]
	and a
	jr z, .zero
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld hl, AI_SecondaryStatusEffects
	ld de, 2
	call IsInArray
	jr nc, .not_status
	inc hl
	ld e, [hl] ; the statuses it can give
	newfarcall AI_PlayerHasMagicBounce
	jr c, .zero ; it would bounce back
	ld d, 1
.status_loop
	ld a, e
	and d
	jr z, .status_next
	ld a, d
	ld b, 0 ; player
	call AI_SideCanGetStatus
	jr c, .works
.status_next
	sla d
	jr nz, .status_loop
	jr .zero

.not_status
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_FLINCH_HIT
	jr z, .flinch
	cp EFFECT_DOUBLE_FLINCH_HIT
	jr z, .flinch
	ld hl, .StatDropHits
	call IsInByteArray
	jr nc, .zero
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .zero
	jr .works

.flinch
	call DoesAIOutSpeedPlayer
	jr nc, .zero
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .zero
.works
	; Blessing doubles the chance
	ld a, [wEnemyMonSpecies]
	ld hl, BlessingPokemon_AI
	call IsInAbilityList
	ld a, [wEnemyMoveStruct + MOVE_CHANCE]
	ret nc
	add a
	ret nc
	ld a, 100 percent
	ret

.zero
	xor a
	ret

.StatDropHits:
	db EFFECT_ATTACK_DOWN_HIT
	db EFFECT_DEFENSE_DOWN_HIT
	db EFFECT_SPEED_DOWN_HIT
	db EFFECT_SP_ATK_DOWN_HIT
	db EFFECT_SP_DEF_DOWN_HIT
	db EFFECT_ACCURACY_DOWN_HIT
	db EFFECT_EVASION_DOWN_HIT
	db -1
