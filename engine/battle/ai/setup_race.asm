AI_SetupRace:
; Farcalled by AIChooseMove after AI_MoveChoiceFinal.
; The 1-on-1 check assumes the player just attacks. A player mon that is
; faster and has its own boosting move can set up too, and its boosts land
; first: the AI's own boosting moves get AI_SETUP_RACE_PENALTY, so it uses an
; attack (a winning one, if it has one) instead. A boosting move that is the
; only winner stays the pick.
	ld a, [wPlayerTauntCount]
	and a
	ret nz
	ld a, [wBattleMonStatus]
	and SLP_MASK | 1 << FRZ
	ret nz

	; the AI has a boosting move
	ld hl, wEnemyMonMoves
	ld b, NUM_MOVES
.find_boost
	ld a, [hli]
	and a
	ret z
	call .MoveEffect
	call AI_IsSelfBoostEffect
	jr c, .has_boost
	dec b
	jr nz, .find_boost
	ret

.has_boost
	; the player has a boosting move with PP left
	ld hl, wBattleMonMoves
	ld de, wBattleMonPP
	ld b, NUM_MOVES
.player_loop
	ld a, [de]
	inc de
	and PP_MASK
	ld a, [hli]
	jr z, .player_next
	and a
	ret z
	call .MoveEffect
	push hl
	push de
	push bc
	ld hl, PlayerSetupRaceEffects
	call IsInByteArray
	pop bc
	pop de
	pop hl
	jr c, .player_boosts
.player_next
	dec b
	jr nz, .player_loop
	ret

.player_boosts
	; and it moves first
	call DoesAIOutSpeedPlayer
	ret c

	ld hl, wEnemyMonMoves
	ld de, wEnemyAIMoveScores
	ld b, NUM_MOVES
.penalize
	ld a, [hli]
	and a
	ret z
	call .MoveEffect
	call AI_IsSelfBoostEffect
	jr nc, .next
	ld a, [de]
	cp $fe - AI_SETUP_RACE_PENALTY
	jr nc, .next
	add AI_SETUP_RACE_PENALTY
	ld [de], a
.next
	inc de
	dec b
	jr nz, .penalize
	ret

.MoveEffect:
; a = move: a = its effect. Preserves bc, de, hl.
	push hl
	push bc
	dec a
	ld hl, Moves + MOVE_EFFECT
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
	pop bc
	pop hl
	ret

PlayerSetupRaceEffects:
; boosting moves that make the player's mon a sweeper
	db EFFECT_ATTACK_UP_2
	db EFFECT_SP_ATK_UP_2
	db EFFECT_CALM_MIND
	db EFFECT_BULK_UP
	db EFFECT_DRAGON_DANCE
	db EFFECT_QUIVER_DANCE
	db EFFECT_MYSTIC_DANCE
	db EFFECT_FURY_DRIVE
	db EFFECT_GROWTH
	db EFFECT_CURSE
	db -1 ; end
