; Auto wild battles: the game plays the player's side of a wild battle by
; feeding the real battle menus through the auto input stream (see
; GetJoypad), so every press is shown on screen. Any real button press
; hands control back until the next battle (see GetJoypad).

DEF AUTOWILD_LOOK_FRAMES   EQU 4  ; frames each menu choice stays on screen, minus the press frame
DEF AUTOWILD_SETTLE_FRAMES EQU 11 ; the move menu needs a moment to draw
DEF AUTOWILD_STEP_FRAMES   EQU 3  ; frames after a D-pad press, minus the press frame
DEF AUTOWILD_TEXT_FRAMES   EQU 20 ; frames a battle text stays up before the AI goes on
DEF AUTOWILD_MAX_STEPS    EQU NUM_MOVES - 1 ; most cursor moves in the move menu
DEF AUTOWILD_STRUGGLE      EQU 2 * AUTOWILD_MAX_STEPS + 1 ; stream index

AutoWild_BattleStart::
; Arm the AI for this battle: option on, ordinary wild battle, no link.
	xor a
	ld [wAutoWildActive], a
	ld a, [wOptions5]
	bit AUTO_WILD, a
	ret z
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wBattleType]
	assert BATTLETYPE_NORMAL == 0
	and a
	ret nz
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	ret nz
	inc a
	ld [wAutoWildActive], a
	ret

AutoWild_TakeOver::
; Called by GetJoypad while the AI's stream runs. Return carry if a real
; button is down: the AI stops for the rest of the battle and the press is
; swallowed (the mirror input is made to match, so it isn't a new press).
	ldh a, [hJoypadDown]
	and a
	ret z
	xor a
	ld [wAutoWildActive], a
	call StopAutoInput
	ldh a, [hJoypadDown]
	ldh [hJoyDown], a
	xor a
	ldh [hJoyPressed], a
	ldh [hJoyReleased], a
	scf
	ret

AutoWild_PromptWait::
; Called by PromptButton before it waits for A or B. While the AI plays, keep
; the text up for a moment, then go on by itself (carry). A real button press
; hands the battle back and is left for PromptButton to use. Out of battle the
; AI is switched off. Otherwise this only starts the tutorial's automatic A.
	ld a, [wAutoWildActive]
	and a
	jr nz, .auto
	ld a, [wInputType]
	and a
	ret z
	farjp _DudeAutoInput_A

.auto
	ld a, [wBattleMode]
	and a
	jr nz, .wait
	ld [wAutoWildActive], a
	ret

.wait
	ld c, AUTOWILD_TEXT_FRAMES
.loop
	ldh a, [hJoypadDown]
	and a
	jr nz, .take_over
	ld a, 1
	ldh [hBGMapMode], a
	push bc
	call DelayFrame
	pop bc
	dec c
	jr nz, .loop
	scf
	ret

.take_over
	xor a
	ld [wAutoWildActive], a
	jmp StopAutoInput ; no carry

AutoWild_StartMenu::
; Called each time the FIGHT/PACK menu is about to be shown. While the AI
; is active, queue the presses that fight with its chosen move.
	ld a, [wAutoWildActive]
	and a
	ret z
	ld a, [wInputType]
	and a
	ret nz
	call AutoWild_ChooseMove
	ld c, a
	ld a, 1 ; FIGHT
	ld [wBattleMenuCursorPosition], a
	ld a, c
	inc a
	ld a, AUTOWILD_STRUGGLE
	jr z, .got_stream ; no usable move: Struggle skips the move menu
	ld a, [wCurMoveNum]
	ld b, a
	ld a, c
	sub b
	add AUTOWILD_MAX_STEPS
.got_stream
	ld c, a
	ld b, 0
	ld hl, AutoWild_StreamPointers
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, BANK(AutoWild_Streams)
	jmp StartAutoInput

AutoWild_Streams:
; used only for BANK(AutoWild_Streams)

MACRO autowild_stream
; Look at FIGHT, press it, wait for the move menu, press the D-pad button
; \1 \2 times, look at the chosen move, press it. -1 ends the stream.
	db NO_INPUT, AUTOWILD_LOOK_FRAMES
	db A_BUTTON, 0
	db NO_INPUT, AUTOWILD_SETTLE_FRAMES
	rept \2
		db \1, 0
		db NO_INPUT, AUTOWILD_STEP_FRAMES
	endr
	db NO_INPUT, AUTOWILD_LOOK_FRAMES
	db A_BUTTON, 0
	db -1
ENDM

.Up3:     autowild_stream D_UP, 3
.Up2:     autowild_stream D_UP, 2
.Up1:     autowild_stream D_UP, 1
.Stay:    autowild_stream D_UP, 0
.Down1:   autowild_stream D_DOWN, 1
.Down2:   autowild_stream D_DOWN, 2
.Down3:   autowild_stream D_DOWN, 3
.Struggle:
	db NO_INPUT, AUTOWILD_LOOK_FRAMES
	db A_BUTTON, 0
	db -1

AutoWild_StreamPointers:
	; indexed by (target slot - cursor slot) + AUTOWILD_MAX_STEPS
	dw AutoWild_Streams.Up3, AutoWild_Streams.Up2, AutoWild_Streams.Up1
	dw AutoWild_Streams.Stay
	dw AutoWild_Streams.Down1, AutoWild_Streams.Down2, AutoWild_Streams.Down3
	dw AutoWild_Streams.Struggle

AutoWild_ChooseMove:
; Return in a the slot of the usable move that can deal the most damage to
; the foe, or -1 if no move is usable. Loop state lives in b (best slot),
; c (slot) and the stack (best damage): the damage routines use all the
; scratch WRAM there is.
	ldh a, [hBattleTurn]
	push af
	ld a, [wCurPlayerMove]
	push af
	call SetPlayerTurn
	ld de, 0
	push de ; best damage
	lb bc, -1, 0
.loop
	ld e, c
	ld d, 0
	ld hl, wBattleMonMoves
	add hl, de
	ld a, [hl]
	and a
	jr z, .done
	ld d, a
	ld hl, wBattleMonPP
	ld a, e
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and PP_MASK
	jr z, .next
	ld a, [wPlayerDisableCount]
	swap a
	and $f
	dec a
	cp c
	jr z, .next ; disabled
	ld a, [wPlayerTauntCount]
	and a
	ld a, d
	jr z, .score
	push bc
	newfarcall GetMovePower
	pop bc
	and a
	jr z, .next ; taunted: no 0 power moves
.score
	ld a, d
	ld [wCurPlayerMove], a
	push bc
	call AutoWild_ScoreMove
	pop bc
	ld a, b
	inc a
	jr z, .take ; the first usable move
	ld hl, sp + 0
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, l
	sub e
	ld a, h
	sbc d
	jr nc, .next ; not better than the best so far
.take
	ld hl, sp + 0
	ld [hl], e
	inc hl
	ld [hl], d
	ld b, c
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
.done
	pop de
	pop af
	ld [wCurPlayerMove], a
	pop af
	ldh [hBattleTurn], a
	ld a, b
	ret

AutoWild_ScoreMove:
; Return in de the highest damage wCurPlayerMove can deal to the foe, 0 if it
; deals none. Everything the damage routines touch is saved and restored,
; as PrintMoveDamagePreview does.
	farcall UpdateMoveData
	ld a, [wCurDamage]
	push af
	ld a, [wCurDamage + 1]
	push af
	ld a, [wTypeModifier]
	push af
	ld a, [wTypeMatchup]
	push af
	ld a, [wCurType]
	push af
	ld a, [wAttackMissed]
	push af
	ld a, [wCriticalHit]
	push af
	ld a, [wHalfDamage]
	push af
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	push af
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	push af

	xor a
	ld [wTypeModifier], a
	ld [wAttackMissed], a
	ld [wCriticalHit], a
	ld [wHalfDamage], a
	call DamagePreview_Compute
	ld de, 0
	jr c, .restore
	ld a, [wCurDamage]
	ld d, a
	ld a, [wCurDamage + 1]
	ld e, a

.restore
	pop af
	ld [wPlayerMoveStruct + MOVE_TYPE], a
	pop af
	ld [wPlayerMoveStruct + MOVE_POWER], a
	pop af
	ld [wHalfDamage], a
	pop af
	ld [wCriticalHit], a
	pop af
	ld [wAttackMissed], a
	pop af
	ld [wCurType], a
	pop af
	ld [wTypeMatchup], a
	pop af
	ld [wTypeModifier], a
	pop af
	ld [wCurDamage + 1], a
	pop af
	ld [wCurDamage], a
	ret
