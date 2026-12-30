AI_DemoteOtherMoves::
; Add b to the score of every usable move but those in e (bit 0: slot 0). The
; favoured moves get ahead without being lowered: scores can't go below 1, so
; two moves already there would stay tied.
	ld hl, wEnemyAIMoveScores
	ld c, NUM_MOVES
.loop
	srl e
	jr c, .next
	ld a, [hl]
	add b
	jr c, .next
	cp $fe
	jr nc, .next
	ld [hl], a
.next
	inc hl
	dec c
	jr nz, .loop
	ret

AI_LastTurn:
; Farcalled by AIChooseMove after AI_MoveChoiceFinal.
; Its mon is doomed: no move wins, it moves first but can't survive the
; player's next hit (strongest roll; no Focus Sash or Sturdy, no player
; priority move to worry about), and its best attack would take off less than
; AI_SACK_CHIP of the player's max HP. Its last move is then better spent on
; something that outlasts it: entry hazards, a screen, a status or Leech
; Seed get AI_SACK_BONUS (when they would work; the other moves' scores rise).
	ld a, [wMSimMoveWinsVs]
	and a
	ret nz
	ld a, [wEnemyTauntCount]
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

	; e = the slots of such moves
	ld c, NUM_MOVES
	ld e, 0
.bonus
	dec c
	push de
	call .Lasting
	pop de
	rl e
	ld a, c
	and a
	jr nz, .bonus
	ld b, AI_SACK_BONUS
	jr AI_DemoteOtherMoves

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
	farjp MoveData_GetEffect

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
	dbw EFFECT_LEECH_SEED,   .Status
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
	; not up yet, not bounced back, and the player has a mon left to send in
	ld a, [wPlayerScreens]
	and b
	ret nz ; (carry clear)
	farcall AI_PlayerHasMagicBounce
	ccf
	ret nc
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
	; it lands (types, abilities and Substitute included)
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld de, wEnemyMoveStruct
	farcall MSim_LoadMove
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld c, a
	farcall MSim_T1Inflict
	ret z ; (carry clear)
	scf
	ret

AI_FreeLastingMove:
; Farcalled by AIChooseMove after AI_LastTurn. A move wins already: if its mon
; still wins after spending its first action on something that lasts, it does
; that first (the attacks that win lose the tie): entry hazards (the player
; has two or more other healthy mons to send in), a screen (it has another mon
; to pass it to), or a status (the player is likely to switch out: it keeps
; the status). The first such move that works now (AI_LastTurn.Lasting) is
; checked; not against Magic Bounce, or while Taunted.
; The player will likely protect itself (AI_PlayerLikelyProtects): its turn
; is free, so the first hazard or screen worth it goes first, winner or not.
	ld a, [wEnemyTauntCount]
	and a
	ret nz
	farcall AI_PlayerHasMagicBounce
	ret c
	call AI_PlayerLikelyProtects
	jr c, .vs_protect
.no_protect
	ld a, [wMSimMoveWinsVs]
	and a
	ret z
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
	farcall MSim_FreeTurnWins
	pop bc
	ret nc
.pick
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

.vs_protect
	ld c, 0
.protect_find
	call AI_LastTurn.Lasting
	jr nc, .protect_next
	push bc
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	call AI_LastTurn.MoveEffect
	pop bc
	call .IsFieldEffect
	jr nz, .protect_next ; (Protect blocks a status)
	call .Worth
	jr c, .pick
.protect_next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .protect_find
	jr .no_protect

.IsFieldEffect:
; a = effect: z for entry hazards and screens.
	cp EFFECT_SPIKES
	ret z
	cp EFFECT_STEALTH_ROCK
	ret z
	cp EFFECT_TOXIC_SPIKES
	ret z
	cp EFFECT_STICKY_WEB
	ret z
	cp EFFECT_REFLECT
	ret z
	cp EFFECT_LIGHT_SCREEN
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
	; two or more of the player's other mons are healthy (not Ultimate)
	call AI_PlayerHazardVictims
	cp 2
	ccf
	ret

.no
	and a
	ret

AI_PlayerHazardVictims:
; The same, not counting Ultimate mons (entry hazards don't touch them).
; Preserves bc, de.
	push de
	ld e, 1
	jr AI_PlayerHealthyOthers.go

AI_PlayerHealthyOthers:
; a = how many of the player's mons other than the one that's out have HP
; left. Preserves bc, de.
	push de
	ld e, 0
.go
	push bc
	ld hl, wPartyMon1HP
	ld b, 0
	ld c, 0
.loop
	ld a, [wPartyCount]
	cp c
	jr z, .done
	ld a, [wCurBattleMon]
	cp c
	jr z, .next
	ld a, [hli]
	or [hl]
	dec hl
	jr z, .next
	dec e
	inc e
	jr z, .count
	push hl
	push bc
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	call IsUltimateSpecies
	jr c, .next
.count
	inc b
.next
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	inc c
	jr .loop
.done
	ld a, b
	pop bc
	pop de
	ret

AI_EnemyAliveOthers:
; a = how many of the enemy's other mons have HP left. Preserves bc.
	push bc
	farcall FindAliveEnemyMons
	ld a, 0 ; no-optimize a = 0 (flags used)
	jr c, .done
	ld b, c
	ld c, PARTY_LENGTH
.count
	srl b
	adc 0
	dec c
	jr nz, .count
.done
	pop bc
	ret

DEF AI_HAZARDS EQU (1 << SCREENS_SPIKES) | (1 << SCREENS_STEALTH_ROCK) | (1 << SCREENS_TOXIC_SPIKES) | (1 << SCREENS_STICKY_WEB)

AI_HazardRemoval:
; Farcalled by AIChooseMove after AI_FreeLastingMove. Rapid Spin clears the
; entry hazards on its own side (D6), Defog those on both sides (and the
; screens and the weather). Worth it when hazards are on the enemy's side and
; it has other mons to send in (Defog: not while its own screens are up, and
; the player's side has none or fewer of the player's mons would walk into
; them). Then:
; - a move wins anyway and a free first turn still wins: clear them first;
; - no move wins and its best attack takes off less than AI_SACK_CHIP: clear
;   them before it goes down.
	ld a, [wEnemyScreens]
	and AI_HAZARDS
	ret z
	call AI_EnemyAliveOthers
	and a
	ret z
	ld c, 0
.find
	call .Remover
	jr c, .found
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .find
	ret

.found
	ld a, [wMSimMoveWinsVs]
	and a
	jr z, .losing
	push bc
	farcall MSim_FreeTurnWins
	pop bc
	ret nc
.demote_others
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
	jr .use

.losing
	ld a, [wMSimBestDealt]
	cp AI_SACK_CHIP
	jr c, .demote_others
	ret
.use
	ld hl, wEnemyAIMoveScores
	ld b, 0
	add hl, bc
	ld [hl], 1
	ret

.Remover:
; c = slot: carry if it's Rapid Spin or Defog (with PP, not Disabled; Rapid
; Spin: the player's mon isn't immune; Defog: no Reflect,
; Light Screen or Safeguard of its own up). Preserves bc.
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
	call AI_LastTurn.MoveEffect
	cp EFFECT_RAPID_SPIN
	jr z, .spin
	cp EFFECT_DEFOG
	jr nz, .no
	ld a, [wEnemyTauntCount]
	and a
	jr nz, .no
	ld a, [wEnemyScreens]
	and (1 << SCREENS_REFLECT) | (1 << SCREENS_LIGHT_SCREEN) | (1 << SCREENS_SAFEGUARD)
	jr nz, .no
	; it clears the player's side too: not when as many of the player's mons
	; would walk into its hazards
	ld a, [wPlayerScreens]
	and AI_HAZARDS
	jr z, .yes
	call AI_EnemyAliveOthers
	ld b, a
	call AI_PlayerHazardVictims
	cp b
	jr nc, .no
	jr .yes
.spin
	farcall EnemyMoveSlotHasNoEffect ; (into a Ghost: it clears nothing)
	jr c, .no
.yes
	pop bc
	scf
	ret
.no
	pop bc
	and a
	ret
