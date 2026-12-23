AI_PredictSwitchIn:
; Farcalled by AIChooseMove after AI_MoveChoiceFinal.
; When the player's mon is losing (the move choice found a winning move) and
; the player has switched out before this battle (wAIPlayerSwitchCount) or
; is stuck with a move that does little (AI_PlayerLockedIntoWeakMove), it
; may switch. Among the moves tied for the best score, the attacks that do
; less damage to its likely switch-in than the best one lose the tie
; (MSim_SwitchInDamages). The likely switch-in is the healthy benched mon
; it has seen that the tied attacks hit worst (by type).
	ld a, [wAIPlayerSwitchCount]
	and a
	jr nz, .may_switch
	farcall AI_PlayerLockedIntoWeakMove
	ret nc
.may_switch
	ld a, [wMSimMoveWinsVs]
	and a
	ret z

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

	; b = how many moves share it, e = those that do damage (bit = slot)
	ld bc, 0
	ld e, b
.tie_loop
	call .SlotMove
	jr z, .tie_next
	ld a, [hl]
	cp d
	jr nz, .tie_next
	inc b
	push bc
	push de
	call .SlotMove
	newfarcall MoveData_GetPower
	pop de
	pop bc
	and a
	jr z, .tie_next
	call .SlotBit
	or e
	ld e, a
.tie_next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .tie_loop
	ld a, b
	cp 2
	ret c
	ld a, e
	and a
	ret z
	ld [wAIPredictMoves], a

	ldh a, [hBattleTurn]
	push af
	ld a, 1 ; the enemy's moves hit the player's side
	ldh [hBattleTurn], a

	call AI_FindSwitchIn
	ld a, e
	cp $ff
	jr z, .done
	; e = the tied attacks that hit that mon for less than the best one
	; (played out: its stats, abilities and types)
	ld c, a
	newfarcall MSim_SwitchInDamages
	ld a, e
	and a
	jr z, .done
	ld c, 0
.demote
	srl e
	jr nc, .demote_next
	ld hl, wEnemyAIMoveScores
	ld b, 0
	add hl, bc
	inc [hl]
.demote_next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .demote
.done
	pop af
	ldh [hBattleTurn], a
	ret

.SlotMove:
; c = slot: a = its move, hl = its score; z if the slot is empty.
	push bc
	ld b, 0
	ld hl, wEnemyMonMoves
	add hl, bc
	ld a, [hl]
	ld hl, wEnemyAIMoveScores
	add hl, bc
	pop bc
	and a
	ret

.SlotBit:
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

.LoadTypes:
; a = species: wAIPredictTypes = its types.
	ld de, BaseData + BASE_TYPES
	ld bc, BASE_DATA_SIZE
	call GetSpeciesTableEntry
	ld de, wAIPredictTypes
	ld bc, 2
	ld a, BANK(BaseData)
	jmp FarCopyBytes

.Matchups:
; The moves in wAIPredictMoves against the types in wAIPredictTypes:
; b = the best effectiveness, e = the moves it resists (bit = slot).
	ld a, [wAIPredictMoves]
	ld d, a
	lb bc, 0, 0
	ld e, b
.matchup_loop
	srl d
	jr nc, .matchup_next
	push bc
	push de
	call .SlotMove
	newfarcall MoveData_GetType
	and TYPE_MASK
	ld hl, wAIPredictTypes
	newfarcall CheckTypeMatchup
	pop de
	pop bc
	ld a, [wTypeMatchup]
	cp b
	jr c, .not_best
	ld b, a
.not_best
	cp EFFECTIVE
	jr nc, .matchup_next
	call .SlotBit
	or e
	ld e, a
.matchup_next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .matchup_loop
	ret

AI_FindSwitchIn:
; (hBattleTurn = 1) e = the player's healthy benched mon that the moves in
; wAIPredictMoves hit worst by type ($ff: none), d = the best matchup of
; those moves against it (lower is better for the player). Only mons the
; player has sent out this battle count (wAIPlayerSeenMons): the AI doesn't
; know the rest of the team. Nor do those at 1/8 of their max HP or less.
	ld de, $ffff
	ld c, 0
.loop
	ld a, [wPartyCount]
	cp c
	ret z
	ld a, [wCurBattleMon]
	cp c
	jr z, .next
	ld a, [wAIPlayerSeenMons]
	ld b, c
	inc b
.seen_loop
	rrca
	dec b
	jr nz, .seen_loop
	jr nc, .next ; (bit c)
	ld hl, wPartySpecies
	ld b, 0
	add hl, bc
	ld a, [hl]
	cp EGG
	jr z, .next
	push bc
	push de
	push af
	ld hl, wPartyMon1HP
	ld a, c
	call GetPartyLocation
	call .IsWornDown
	pop bc ; b = species
	jr nc, .worn_down
	ld a, b
	call AI_PredictSwitchIn.LoadTypes
	call AI_PredictSwitchIn.Matchups
	ld a, b
	pop de
	pop bc
	cp d
	jr nc, .next
	ld d, a
	ld e, c
	jr .next

.worn_down
	pop de
	pop bc
.next
	inc c
	jr .loop

.IsWornDown:
; hl = a party mon's HP: no carry if they're 1/8 of its max HP or less.
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld l, [hl]
	ld h, a
rept 3
	srl h
	rr l
endr
	ld a, l
	sub e
	ld a, h
	sbc d
	ret


AI_WallingSwitchIn::
; Carry and c = the player's healthy benched mon that resists (or is immune
; to) every attack of the enemy's mon (by type); the one they hit worst.
	ld bc, 0
	ld e, b
.moves
	call AI_PredictSwitchIn.SlotMove
	jr z, .next_move
	push bc
	push de
	newfarcall MoveData_GetPower
	pop de
	pop bc
	and a
	jr z, .next_move
	call AI_PredictSwitchIn.SlotBit
	or e
	ld e, a
.next_move
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .moves
	ld a, e
	and a
	ret z ; (no carry) no attacks
	ld [wAIPredictMoves], a
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	call AI_FindSwitchIn
	pop af
	ldh [hBattleTurn], a
	ld a, e
	cp $ff
	ret z ; (no carry)
	ld c, a
	ld a, d
	cp EFFECTIVE
	ret ; carry: every attack is resisted
