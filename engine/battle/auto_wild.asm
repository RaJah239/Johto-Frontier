; Auto wild battles: the game plays the player's side of a wild battle by
; feeding the real battle menus through the auto input stream (see
; GetJoypad), so every press is shown on screen. Any real button press
; hands control back until the next battle (see GetJoypad).

DEF AUTOWILD_LOOK_FRAMES   EQU 4  ; frames each menu choice stays on screen, minus the press frame
DEF AUTOWILD_SETTLE_FRAMES EQU 11 ; the move menu needs a moment to draw
DEF AUTOWILD_STEP_FRAMES   EQU 3  ; frames after a D-pad press, minus the press frame
DEF AUTOWILD_TEXT_FRAMES   EQU 20 ; frames a battle text stays up before the AI goes on
DEF AUTOWILD_MAX_STEPS    EQU NUM_MOVES - 1 ; most cursor moves in the move menu
DEF AUTOWILD_MAX_ROWS     EQU PARTY_LENGTH - 1 ; most party menu rows to move
DEF AUTOWILD_NET_EVEN     EQU 4 ; AutoWild_Net's value for an even matchup
DEF AUTOWILD_PARTY_FRAMES  EQU 30 ; the party menu needs a while to load
DEF AUTOWILD_SUBMENU_FRAMES EQU 12 ; the Switch/Stats menu needs a moment
DEF AUTOWILD_YESNO_FRAMES  EQU 12 ; the Yes/No box needs a moment
DEF AUTOWILD_STRUGGLE      EQU 2 * AUTOWILD_MAX_STEPS + 1 ; stream index
DEF AUTOWILD_RUN_FRAMES    EQU 1 ; with the menu loop's own frames, 5 frames on RUN before it is pressed

DEF AUTOWILD_INACTIVE      EQU 0
DEF AUTOWILD_FIGHT         EQU 1
DEF AUTOWILD_RUN           EQU 2

AutoWild_BattleStart::
; Arm the AI for this battle: ordinary, headbutt tree or fishing wild battle,
; no link. Dex Lock overrides the Wild Encounters option: auto-KO the last wild
; species KO'd, else auto-run. Otherwise follow AUTO_WILD / wAutoWildRun.
	xor a
	ld [wAutoWildActive], a
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wBattleType]
	assert BATTLETYPE_NORMAL == 0
	and a
	jr z, .wild_type
	cp BATTLETYPE_TREE
	jr z, .wild_type
	cp BATTLETYPE_FISH
	ret nz
.wild_type
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	ret nz
	ld a, MOD_DEX_LOCK
	newfarcall CheckMod
	jr z, .check_option
	ld hl, wLastKOWildSpecies
	ld a, [hli]
	or [hl]
	jr z, .arm_run
	dec hl
	ld a, [wTempEnemyMonSpecies]
	newfarcall CompareSpeciesIndex
	jr z, .arm_fight
.arm_run
	ld a, AUTOWILD_RUN
	jr .arm

.check_option
	ld a, [wOptions5]
	bit AUTO_WILD, a
	ret z
	ld a, [wAutoWildRun]
	and a
	jr nz, .arm_run
.arm_fight
	ld a, AUTOWILD_FIGHT
.arm
	ld [wAutoWildActive], a
	xor a
	ldh [hJoypadSum], a ; any press from here on hands the battle back
	ret

AutoWild_TakeOver::
; Called by GetJoypad while the AI's stream runs. Return carry if any button
; was pressed since the battle began (hJoypadSum, cleared by AutoWild_BattleStart
; and fed by every frame's presses, so a tap between menus counts): the AI
; stops for the rest of the battle and the press is swallowed (the mirror input
; is made to match, so it isn't a new press).
	ld a, [wAutoWildActive]
	and a
	ret z
	ldh a, [hJoypadSum]
	and a
	ret z
	call AutoWild_Release
	ldh a, [hJoypadDown]
	ldh [hJoyDown], a
	xor a
	ldh [hJoyPressed], a
	ldh [hJoyReleased], a
	scf
	ret

AutoWild_MenuFrame::
; Called by the 2D menu loop on each pass. While the AI's stream plays, wait
; a frame, so that the stream's durations are frames.
	ld a, [wAutoWildActive]
	and a
	ret z
	ld a, [wInputType]
	cp AUTO_INPUT
	ret nz
	jmp DelayFrame

AutoWild_PromptWait::
; Called by PromptButton before it waits for A or B. While the AI plays, keep
; the text up for a moment, then go on by itself (carry). A button press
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
	ldh a, [hJoypadSum]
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
	call AutoWild_Release
	and a ; no carry
	ret
AutoWild_Release::
; Give the rest of the battle back to the player.
	xor a
	ld [wAutoWildActive], a
	jmp StopAutoInput
AutoWild_StartMenu::
; Called each time the FIGHT/PACK menu is about to be shown. While the AI
; is active, queue the presses that switch to a better mon, or else fight
; with its chosen move.
	ld a, [wAutoWildActive]
	and a
	ret z
	ldh a, [hJoypadSum]
	and a
	jr nz, AutoWild_Release
	; the last stream's end marker may still be waiting to be read
	call StopAutoInput
	ld a, [wAutoWildActive]
	cp AUTOWILD_RUN
	jr nz, .not_run
	ld a, 4 ; RUN: the cursor starts on it
	ld [wBattleMenuCursorPosition], a
	ld hl, AutoWild_RunStream
	ld a, BANK(AutoWild_Streams)
	jmp StartAutoInput

.not_run
	call AutoWild_ChooseMove ; a = move slot, de = its damage
	ld c, a
	ld a, 1 ; FIGHT
	ld [wBattleMenuCursorPosition], a
	push bc
	call AutoWild_ChooseSwitch
	pop bc
	inc a
	jr z, .fight
	call AutoWild_SwitchIndex
	ld c, a
	ld hl, AutoWild_SwitchPointers
	jr AutoWild_StartStream

.fight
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
	ld hl, AutoWild_StreamPointers
	; fallthrough

AutoWild_StartStream:
; Start the stream whose pointer is entry c of the table at hl.
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, BANK(AutoWild_Streams)
	jmp StartAutoInput

AutoWild_StartFaint::
; Called when a wild battle asks "Use next #MON?": answer yes and pick the
; replacement with the best matchup.
	ld a, [wAutoWildActive]
	and a
	ret z
	ldh a, [hJoypadSum]
	and a
	jr nz, AutoWild_Release
	; the fight stream's end marker may still be waiting to be read
	call StopAutoInput
	call AutoWild_BestMon
	inc a
	ret z
	call AutoWild_SwitchIndex
	ld c, a
	ld hl, AutoWild_FaintPointers
	jr AutoWild_StartStream

AutoWild_SwitchIndex:
; In a = the party menu row to pick. Return in a the stream index for the
; presses from the row the cursor starts on (see InitPartyMenuWithCancel).
	ld b, a
	ld a, [wPartyMenuCursor]
	and a
	jr z, .first_row
	ld c, a
	ld a, [wPartyCount]
	cp c
	ld a, c
	jr nc, .got_row
.first_row
	ld a, 1
.got_row
	ld c, a
	ld a, b
	sub c
	add AUTOWILD_MAX_ROWS
	ret

AutoWild_ChooseSwitch:
; In de = the most damage a move of the mon out can deal. Return in a the
; party index to switch to, or -1. Switch only when the foe can't be knocked
; out this turn, the mon out has no type edge, a bench mon is at least a full
; step (x2) better, and the mon isn't trapped.
	ld a, [wEnemyMonHP]
	cp d
	jr c, .stay
	jr nz, .can_survive
	ld a, [wEnemyMonHP + 1]
	cp e
	jr c, .stay
	jr z, .stay
.can_survive
	call SetPlayerTurn
	newfarcall TeleportUserTrapped
	jr c, .stay
	call AutoWild_BestMon
	inc a
	jr z, .stay
	dec a
	push af ; party index
	push bc ; b = its net matchup
	ld hl, wBattleMonMoves
	ld de, wBattleMonPP
	ld bc, wBattleMonType1
	call AutoWild_Net
	pop bc
	cp AUTOWILD_NET_EVEN + 1
	jr nc, .stay_pop ; the mon out already has the edge
	add 2
	cp b
	jr c, .go
	jr z, .go
.stay_pop
	pop af
.stay
	ld a, -1
	ret

.go
	pop af
	ret

AutoWild_BestMon:
; Return in a the party index of the fit mon (not the one out) with the best
; matchup against the foe, or -1; b = its net matchup.
	ld de, $ff00 ; best index, best net
	push de
	ld c, 0
.loop
	ld a, [wCurBattleMon]
	cp c
	jr z, .next
	push bc
	call AutoWild_PartyNet
	pop bc
	jr c, .next
	ld b, a
	ld hl, sp + 0
	ld a, [hli]
	cp b
	jr nc, .not_better
	jr .take
.not_better
	ld a, [hl]
	inc a
	jr nz, .next ; already have one at least this good
.take
	ld hl, sp + 0
	ld [hl], b
	inc hl
	ld [hl], c
.next
	inc c
	ld a, [wPartyCount]
	cp c
	jr nz, .loop
	pop de
	ld b, e
	ld a, d
	ret

AutoWild_PartyNet:
; In c = party index. Return carry if the mon can't fight (fainted or an
; Egg), else a = its net matchup against the foe (see AutoWild_Net).
	push bc
	ld hl, wPartyMon1HP
	ld a, c
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	pop bc
	jr z, .unfit
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	cp EGG
	jr z, .unfit
	ld [wCurSpecies], a
	push bc
	call GetBaseData
	pop bc
	ld hl, wPartyMon1Moves
	ld a, c
	call GetPartyLocation
	push hl
	ld bc, MON_PP - MON_MOVES
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld bc, wBaseType1
	call AutoWild_Net
	and a
	ret

.unfit
	scf
	ret

AutoWild_Net:
; In hl = a mon's four moves, de = their PP, bc = its two types. Return in
; a how it fares against the foe: the best tier of its damaging moves'
; effectiveness on the foe, minus the best tier of the foe's types' STAB
; effectiveness on it, plus AUTOWILD_NET_EVEN (so it never goes below 0).
; Tiers: 0 no effect, 1 not very, 2 normal, 3 super, 4 double super.
	ld a, [wTypeMatchup]
	push af
	push bc ; its types
	ld b, 0 ; best offence tier
	ld c, NUM_MOVES
.move_loop
	ld a, [de]
	inc de
	and PP_MASK
	ld a, [hli]
	jr z, .next_move ; empty or out of PP
	push de
	push hl
	push bc
	call AutoWild_MoveTier
	pop bc
	pop hl
	pop de
	cp -1
	jr z, .next_move
	cp b
	jr c, .next_move
	ld b, a
.next_move
	dec c
	jr nz, .move_loop
	pop hl ; its types
	ld c, 0 ; worst defence tier
	ld a, [wEnemyMonType1]
	call .defence
	ld a, [wEnemyMonType2]
	call .defence
	ld a, b
	sub c
	add AUTOWILD_NET_EVEN
	ld c, a
	pop af
	ld [wTypeMatchup], a
	ld a, c
	ret

.defence
	newfarcall CheckTypeMatchup ; preserves bc, de, hl
	ld a, [wTypeMatchup]
	call AutoWild_Tier
	cp c
	ret c
	ld c, a
	ret

AutoWild_MoveTier:
; In a = a move. Return its effectiveness tier on the foe, or -1 if it
; doesn't deal damage.
	ld c, a
	newfarcall MoveData_GetPower
	cp 2
	ld a, -1
	ret c
	ld a, c
	newfarcall MoveData_GetType
	and TYPE_MASK
	ld hl, wEnemyMonType1
	newfarcall CheckTypeMatchup
	ld a, [wTypeMatchup]
	; fallthrough

AutoWild_Tier:
; In a = a type multiplier. Return its tier.
	and a
	ret z
	cp EFFECTIVE
	jr c, .not_very
	jr z, .normal
	cp SUPER_EFFECTIVE + 1
	jr c, .super
	ld a, 4
	ret

.not_very
	ld a, 1
	ret

.normal
	ld a, 2
	ret

.super
	ld a, 3
	ret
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

AutoWild_RunStream:
	; the cursor starts on RUN: press it
	db NO_INPUT, AUTOWILD_RUN_FRAMES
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
	newfarcall MoveData_GetPower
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

MACRO autowild_party_tail
; In the party menu: press the D-pad button \1 \2 times, look at the mon,
; pick it, and choose Switch. -1 ends the stream.
	rept \2
		db \1, 0
		db NO_INPUT, AUTOWILD_STEP_FRAMES
	endr
	db NO_INPUT, AUTOWILD_LOOK_FRAMES
	db A_BUTTON, 0
	db NO_INPUT, AUTOWILD_SUBMENU_FRAMES
	db A_BUTTON, 0
	db -1
ENDM

MACRO autowild_switch_stream
; Look at FIGHT, move down to PKMN, press it, wait for the party menu.
	db NO_INPUT, AUTOWILD_LOOK_FRAMES
	db D_DOWN, 0
	db NO_INPUT, AUTOWILD_STEP_FRAMES
	db A_BUTTON, 0
	db NO_INPUT, AUTOWILD_PARTY_FRAMES
	autowild_party_tail \1, \2
ENDM

MACRO autowild_faint_stream
; Answer Yes to "Use next #MON?" and wait for the party menu.
	db NO_INPUT, AUTOWILD_YESNO_FRAMES
	db A_BUTTON, 0
	db NO_INPUT, AUTOWILD_PARTY_FRAMES
	autowild_party_tail \1, \2
ENDM

AutoWild_SwitchStreams:
.Up5:   autowild_switch_stream D_UP, 5
.Up4:   autowild_switch_stream D_UP, 4
.Up3:   autowild_switch_stream D_UP, 3
.Up2:   autowild_switch_stream D_UP, 2
.Up1:   autowild_switch_stream D_UP, 1
.Stay:  autowild_switch_stream D_UP, 0
.Down1: autowild_switch_stream D_DOWN, 1
.Down2: autowild_switch_stream D_DOWN, 2
.Down3: autowild_switch_stream D_DOWN, 3
.Down4: autowild_switch_stream D_DOWN, 4
.Down5: autowild_switch_stream D_DOWN, 5

AutoWild_SwitchPointers:
	; indexed by (target row - cursor row) + AUTOWILD_MAX_ROWS
	dw AutoWild_SwitchStreams.Up5, AutoWild_SwitchStreams.Up4
	dw AutoWild_SwitchStreams.Up3, AutoWild_SwitchStreams.Up2
	dw AutoWild_SwitchStreams.Up1, AutoWild_SwitchStreams.Stay
	dw AutoWild_SwitchStreams.Down1, AutoWild_SwitchStreams.Down2
	dw AutoWild_SwitchStreams.Down3, AutoWild_SwitchStreams.Down4
	dw AutoWild_SwitchStreams.Down5

AutoWild_FaintStreams:
.Up5:   autowild_faint_stream D_UP, 5
.Up4:   autowild_faint_stream D_UP, 4
.Up3:   autowild_faint_stream D_UP, 3
.Up2:   autowild_faint_stream D_UP, 2
.Up1:   autowild_faint_stream D_UP, 1
.Stay:  autowild_faint_stream D_UP, 0
.Down1: autowild_faint_stream D_DOWN, 1
.Down2: autowild_faint_stream D_DOWN, 2
.Down3: autowild_faint_stream D_DOWN, 3
.Down4: autowild_faint_stream D_DOWN, 4
.Down5: autowild_faint_stream D_DOWN, 5

AutoWild_FaintPointers:
	dw AutoWild_FaintStreams.Up5, AutoWild_FaintStreams.Up4
	dw AutoWild_FaintStreams.Up3, AutoWild_FaintStreams.Up2
	dw AutoWild_FaintStreams.Up1, AutoWild_FaintStreams.Stay
	dw AutoWild_FaintStreams.Down1, AutoWild_FaintStreams.Down2
	dw AutoWild_FaintStreams.Down3, AutoWild_FaintStreams.Down4
	dw AutoWild_FaintStreams.Down5