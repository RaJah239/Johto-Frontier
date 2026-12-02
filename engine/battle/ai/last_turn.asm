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

AI_FreeLastingMove:
; Farcalled by AIChooseMove after AI_LastTurn. A move wins already: if its mon
; still wins after spending its first action on something that lasts, it does
; that first (the attacks that win lose the tie): entry hazards (the player
; has two or more other healthy mons to send in), a screen (it has another mon
; to pass it to), or a status (the player is likely to switch out: it keeps
; the status). The first such move that works now (AI_LastTurn.Lasting) is
; checked; not against Magic Bounce, or while Taunted.
	ld a, [wMSimMoveWinsVs]
	and a
	ret z
	ld a, [wEnemyTauntCount]
	and a
	ret nz
	newfarcall AI_PlayerHasMagicBounce
	ret c
	ld c, 0
.find
	call AI_LastTurn.Lasting
	jr nc, .next
	call .Worth
	jr c, .check
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .find
	ret

.check
	; (a free first turn is the same for each of them)
	push bc
	newfarcall MSim_FreeTurnWins
	pop bc
	ret nc
	ld hl, wEnemyAIMoveScores
	ld b, NUM_MOVES
.demote
	ld a, [hl]
	cp 1
	jr nz, .demote_next
	inc [hl]
.demote_next
	inc hl
	dec b
	jr nz, .demote
	ld hl, wEnemyAIMoveScores
	ld b, 0
	add hl, bc
	ld [hl], 1
	ret

.Worth:
; c = slot (a lasting move that works now): carry if it pays off later.
; Preserves bc.
	push bc
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	call AI_LastTurn.MoveEffect
	pop bc
	cp EFFECT_SPIKES
	jr z, .hazard
	cp EFFECT_STEALTH_ROCK
	jr z, .hazard
	cp EFFECT_TOXIC_SPIKES
	jr z, .hazard
	cp EFFECT_STICKY_WEB
	jr z, .hazard
	cp EFFECT_REFLECT
	jr z, .screen
	cp EFFECT_LIGHT_SCREEN
	jr z, .screen
	cp EFFECT_LEECH_SEED
	jr z, .no ; (it ends when the player switches)
	; a status
	push bc
	farcall AI_PlayerLikelySwitches
	pop bc
	ret

.screen
	push bc
	farcall FindAliveEnemyMons
	pop bc
	ccf
	ret

.hazard
	; two or more of the player's other mons are healthy
	push bc
	ld hl, wPartyMon1HP
	ld b, 0 ; healthy others
	ld c, 0
.party_loop
	ld a, [wPartyCount]
	cp c
	jr z, .counted
	ld a, [wCurBattleMon]
	cp c
	jr z, .party_next
	ld a, [hli]
	or [hl]
	dec hl
	jr z, .party_next
	inc b
.party_next
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	inc c
	jr .party_loop
.counted
	ld a, b
	pop bc
	cp 2
	ccf
	ret

.no
	and a
	ret
