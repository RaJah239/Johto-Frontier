AI_LastTurn:
; Farcalled by AIChooseMove after AI_MoveChoiceFinal.
; Its mon is doomed: no move wins, it moves first but can't survive the
; player's next hit (strongest roll; no Focus Sash or Sturdy, no player
; priority move to worry about), and its best attack would take off less than
; AI_SACK_CHIP of the player's max HP. Its last move is then better spent on
; something that outlasts it: entry hazards, a screen, a status or Leech
; Seed get AI_SACK_BONUS (when they would work).
	ld a, [wMSimMoveWinsVs]
	and a
	ret nz
	ld a, [wMSimBestDealt]
	cp AI_SACK_CHIP
	ret nc

	; it has such a move (cheap checks first)
	ld c, 0
.find
	call .Lasting
	jr c, .found
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .find
	ret

.found
	call DoesAIOutSpeedPlayer
	ret nc
	call PlayerHasPriorityMove
	ret c
	call DoesEnemyHaveIntactFocusSashOrSturdy
	ret c
	call CanPlayerKO
	ret nc

	ld c, 0
.bonus
	call .Lasting
	jr nc, .next
	ld a, [hl]
	sub AI_SACK_BONUS
	jr c, .floor
	jr nz, .store
.floor
	ld a, 1
.store
	ld [hl], a
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .bonus
	ret

.Lasting:
; c = slot: carry if its move outlasts its user and would work now; hl = its
; score. Preserves bc.
	push bc
	ld b, 0
	ld hl, wEnemyMonPP
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, .no
	ld hl, wEnemyMonMoves
	add hl, bc
	ld a, [hl]
	and a
	jr z, .no
	ld b, a
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, .no
	ld a, b
	call .MoveEffect
	ld hl, .Effects
.effect_loop
	ld b, a
	ld a, [hli]
	cp -1
	jr z, .no
	cp b
	ld a, b
	jr z, .got_effect
	inc hl
	inc hl
	jr .effect_loop

.got_effect
	ld a, [hli]
	ld h, [hl]
	ld l, a
	and a ; carry only from the check
	call _hl_
	jr nc, .no
	pop bc
	push bc
	ld hl, wEnemyAIMoveScores
	ld b, 0
	add hl, bc
	pop bc
	scf
	ret

.no
	pop bc
	and a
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

.Effects:
	dbw EFFECT_SPIKES,       .Spikes
	dbw EFFECT_STEALTH_ROCK, .StealthRock
	dbw EFFECT_TOXIC_SPIKES, .ToxicSpikes
	dbw EFFECT_STICKY_WEB,   .StickyWeb
	dbw EFFECT_REFLECT,      .Reflect
	dbw EFFECT_LIGHT_SCREEN, .LightScreen
	dbw EFFECT_SLEEP,        .Status
	dbw EFFECT_TOXIC,        .Status
	dbw EFFECT_POISON,       .Status
	dbw EFFECT_PARALYZE,     .Status
	dbw EFFECT_BURN,         .Status
	dbw EFFECT_LEECH_SEED,   .LeechSeed
	db -1 ; end

; Each: carry if it would work.
.Spikes:
	ld b, 1 << SCREENS_SPIKES
	jr .Hazard
.StealthRock:
	ld b, 1 << SCREENS_STEALTH_ROCK
	jr .Hazard
.ToxicSpikes:
	ld b, 1 << SCREENS_TOXIC_SPIKES
	jr .Hazard
.StickyWeb:
	ld b, 1 << SCREENS_STICKY_WEB
.Hazard:
	; not up yet, and the player has a mon left to send in
	ld a, [wPlayerScreens]
	and b
	ret nz ; (carry clear)
	call AICheckLastPlayerMon
	jr z, .last_mon
	scf
	ret
.last_mon
	and a
	ret

.Reflect:
	ld b, 1 << SCREENS_REFLECT
	jr .Screen
.LightScreen:
	ld b, 1 << SCREENS_LIGHT_SCREEN
.Screen:
	ld a, [wEnemyScreens]
	and b
	ret nz
	scf
	ret

.Status:
	ld a, [wBattleMonStatus]
	and a
	ret nz
	ld a, [wPlayerScreens]
	bit SCREENS_SAFEGUARD, a
	ret nz
	; fallthrough
.NoSubstitute:
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	scf
	ret

.LeechSeed:
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	ret nz
	jr .NoSubstitute
