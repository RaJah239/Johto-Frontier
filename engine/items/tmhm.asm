IF DEF(DYNAMIC_MOVES)
; A MOVE_* field of the move behind wTempTMHM (a TM number): see TMHM_WordField.
MACRO tm_field
	ld c, \1
	call TMHM_WordField
ENDM
ENDC

; Show five TM/HM entries (rows 2-11), with move details in the normal
; pack description box starting on row 12.
DEF TMHM_POCKET_ROWS EQU 5

TMHMPocket:
	ld a, $1
	ldh [hInMenu], a
	call TMHM_PocketLoop
	push af
	farcall TMHMMoveIcons_Close
	pop af
	ld a, $0
	ldh [hInMenu], a
	ret nc
	call PlaceHollowCursor
	ld a, [wCurItem]
	dec a
	ld [wCurItemQuantity], a
	ld hl, wTMsHMs
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld [wItemQuantity], a
	call .ConvertItemToTMHMNumber
	scf
	ret

.ConvertItemToTMHMNumber:
	ld a, [wCurItem]
	ld c, a
	callfar GetNumberedTMHM
	ld a, c
	ld [wCurItem], a
	ret

ConvertCurItemIntoCurTMHM:
	ld a, [wCurItem]
	ld c, a
	callfar GetTMHMNumber
	ld a, c
	ld [wTempTMHM], a
	ret

GetTMHMItemMove:
	call ConvertCurItemIntoCurTMHM
	predef GetTMHMMove
	ret

AskTeachTMHM:
	ld hl, wOptions
	ld a, [hl]
	push af
	res NO_TEXT_SCROLL, [hl]
	ld a, [wCurItem]
	cp TM01
	jr c, .NotTMHM
IF DEF(DYNAMIC_MOVES)
	call ConvertCurItemIntoCurTMHM
	farcall GetTMHMWord
	jr c, .refused ; an uninstalled word: nothing is offered or taught
	push hl
	newfarcall GetMoveWordName ; no handle is acquired to show the name
	call CopyName1
; The standard speech box replaces the move details directly.
	ld hl, ContainedMoveText
	call PrintText
	call YesNoBox
	pop hl
	jr c, .NotTMHM
	; Acquire the handle only once the player has accepted. A failure leaves
	; the TM, the party and every move untouched.
	word_to_live_move
	jr c, .refused
	ld [wPutativeTMHMMove], a
	and a
	jr .NotTMHM
.refused
	scf
	jr .NotTMHM
ELSE
	call GetTMHMItemMove
	ld a, [wTempTMHM]
	and a
	jr nz, .known_move
	scf ; a refused (non-static) move: nothing is offered or taught
	jr .NotTMHM
.known_move
	ld [wPutativeTMHMMove], a
	call GetStaticMoveName
	call CopyName1

; The standard speech box replaces the move details directly.
	ld hl, ContainedMoveText
	call PrintText
	call YesNoBox
ENDC
.NotTMHM:
	pop bc
	ld a, b
	ld [wOptions], a
	ret

ChooseMonToLearnTMHM:
	ld hl, wStringBuffer2
	ld de, wTMHMMoveNameBackup
	ld bc, MOVE_NAME_LENGTH - 1
	call CopyBytes
	call ClearBGPalettes
ChooseMonToLearnTMHM_NoRefresh:
	farcall LoadPartyMenuGFX
	farcall InitPartyMenuWithCancel
	farcall InitPartyMenuGFX
	ld a, PARTYMENUACTION_TEACH_TMHM
	ld [wPartyMenuActionText], a
.loopback
	farcall WritePartyMenuTilemap
	farcall PlacePartyMenuText
	call WaitBGMap
	call SetDefaultBGPAndOBP
	call DelayFrame
	farcall PartyMenuSelect
	push af
	ld a, [wCurPartySpecies]
	cp EGG
	pop bc ; now contains the former contents of af
	jr z, .egg
    call IsAPokemon
    ret c
	push bc
	ld hl, wTMHMMoveNameBackup
	ld de, wStringBuffer2
	ld bc, MOVE_NAME_LENGTH - 1
	call CopyBytes
	pop af ; now contains the original contents of af
	ret

.egg
	push hl
	push de
	push bc
	push af
	ld de, SFX_WRONG
	call PlaySFX
	call WaitSFX
	pop af
	pop bc
	pop de
	pop hl
	jr .loopback

TeachTMHM:
IF DEF(DYNAMIC_MOVES)
	farcall CanLearnTMHMLive
ELSE
	predef CanLearnTMHMMove
ENDC

	push bc
	ld a, [wCurPartyMon]
	ld hl, wPartyMonNicknames
	call GetNickname
	pop bc

	ld a, c
	and a
	jr nz, .compatible
	push de
	ld de, SFX_WRONG
	call PlaySFX
	pop de
	ld hl, TMHMNotCompatibleText
	call PrintText
	jr .nope

.compatible
	callfar KnowsMove
	jr c, .nope

IF !DEF(DYNAMIC_MOVES) ; the dev build acquired the handle in AskTeachTMHM
	acquire_putative_move .nope
ENDC
	predef LearnMove
	ld a, b
	and a
	jr z, .nope

	ld a, [wCurItem]
	call IsHM
	ret c

	ld c, HAPPINESS_LEARNMOVE
	callfar ChangeHappiness
	call ConsumeTM
	jr .learned_move

.nope
	and a
	ret

.learned_move
	scf
	ret

ContainedMoveText:
	text_far _ContainedMoveText
	text_end

TMHMNotCompatibleText:
	text_far _TMHMNotCompatibleText
	text_end

TMHM_PocketLoop:
	xor a
	ldh [hBGMapMode], a
	call TMHM_DisplayPocketItems
	ld a, 2
	ld [w2DMenuCursorInitY], a
	ld a, 7
	ld [w2DMenuCursorInitX], a
	ld a, 1
	ld [w2DMenuNumCols], a
	ld a, TMHM_POCKET_ROWS
	sub d
	inc a
	cp TMHM_POCKET_ROWS + 1
	jr nz, .okay
	dec a
.okay
	ld [w2DMenuNumRows], a
	ld a, $c
	ld [w2DMenuFlags1], a
	xor a
	ld [w2DMenuFlags2], a
	ld a, $20
	ld [w2DMenuCursorOffsets], a
	ld a, A_BUTTON | B_BUTTON | D_UP | D_DOWN | D_LEFT | D_RIGHT
	ld [wMenuJoypadFilter], a
	ld a, [wTMHMPocketCursor]
	inc a
	ld b, a
	ld a, [w2DMenuNumRows]
	cp b
	ld a, b
	jr nc, .cursor
	ld a, 1
.cursor
	ld [wMenuCursorY], a
	ld a, $1
	ld [wMenuCursorX], a
	jr TMHM_ShowTMMoveDescription

TMHM_JoypadLoop:
; The page and cursor are already committed. Poll once each frame instead
; of redrawing the list and waiting for two BG-map halves before input.
	ld hl, w2DMenuFlags2
	res 7, [hl]
.wait
	call DelayFrame
	call UpdateTimeAndPals
	call JoyTextDelay
	call GetMenuJoypad
	ld b, a
	ld a, [wMenuJoypadFilter]
	and b
	jr z, .wait
	push bc
	farcall _2DMenuInterpretJoypad
	pop bc
	ld a, [wMenuCursorY]
	dec a
	ld [wTMHMPocketCursor], a
	xor a
	ldh [hBGMapMode], a
	ld a, [w2DMenuFlags2]
	bit 7, a
	jmp nz, TMHM_ScrollPocket
	ld a, b
	ld [wMenuJoypad], a
	bit A_BUTTON_F, a
	jmp nz, TMHM_ChooseTMorHM
	bit B_BUTTON_F, a
	jmp nz, TMHM_ExitPack
	bit D_RIGHT_F, a
	jmp nz, TMHM_ExitPocket
	bit D_LEFT_F, a
	jmp nz, TMHM_ExitPocket
TMHM_ShowTMMoveDescription:
	call TMHM_CheckHoveringOverCancel
	jmp nc, TMHM_ExitPocket
	; Keep icon sprites and the BG page hidden until the move box is ready.
	ldh a, [hOAMUpdate]
	push af
	ld a, TRUE
	ldh [hOAMUpdate], a
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call TextboxBorder ; preserve the normal pack attribute map
	ld a, [wCurItem]
	cp NUM_TMS + NUM_HMS + 1
	jmp nc, .cancel
	ld [wTempTMHM], a
	predef GetTMHMMove
	ld a, [wTempTMHM]
	ld [wCurSpecies], a ; the icons read a static ID (0 for an extended word)
IF DEF(DYNAMIC_MOVES)
	ld a, [wCurItem]
	ld [wTempTMHM], a ; the TM number: the field readers below resolve its word
ENDC

; Print move effect chance
IF DEF(DYNAMIC_MOVES)
	tm_field MOVE_CHANCE
ELSE
	ld a, [wCurSpecies]
	static_move_field_1 MOVE_CHANCE
ENDC
	cp 1
	jr c, .if_null_chance
	call ConvertPercentages
	ld [wBuffer1], a
	ld de, wBuffer1
	lb bc, 1, 3
	hlcoord 14, 14
	call PrintNum
	ld [hl], "<%>" ; displays percent symbol
	hlcoord 8, 8
	jr .skip_null_chance

.if_null_chance
	ld de, EmptyStr
	ld bc, 3
	hlcoord 14, 14
	call PlaceString

.skip_null_chance
; Print move accuracy
IF DEF(DYNAMIC_MOVES)
	tm_field MOVE_EFFECT
ELSE
	ld a, [wCurSpecies]
	static_move_field_1 MOVE_EFFECT
ENDC

	ld hl, PerfectAccuracyEffects
	call IsInByteArray
	jr nc, .imperfect

	ld de, EmptyStr
	ld bc, 3
	hlcoord 5, 14
	call PlaceString
	jr .done_accuracy

.imperfect
IF DEF(DYNAMIC_MOVES)
	tm_field MOVE_ACC
ELSE
	ld a, [wCurSpecies]
	static_move_field_1 MOVE_ACC
ENDC

	Call ConvertPercentages
	ld [wBuffer1], a
	ld de, wBuffer1
	lb bc, 1, 3
	hlcoord 5, 14
	call PrintNum
	ld [hl], "<%>" ; displays percent symbol
	hlcoord 7, 8

.done_accuracy:
; Cancel replaces the disc artwork. Restore it before caching this move.
	farcall LoadTMHMIconGFX
; Show the move's category and type icons
	farcall TMHMMoveIcons_Show
	farcall TMHM_MoveStatBadges_Show

; Print move power
IF DEF(DYNAMIC_MOVES)
	tm_field MOVE_POWER
ELSE
	ld a, [wCurSpecies]
	dec a
	static_move_field MOVE_POWER
ENDC
	hlcoord 5, 13
	cp 2
	jr c, .no_power
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, 1, 3
	call PrintNum
	jr .description

.no_power
	ld de, EmptyStr
	call PlaceString

; Print move description
.description
	hlcoord 1, 15
IF DEF(DYNAMIC_MOVES)
	ld a, [wCurItem]
	ld [wTempTMHM], a ; printing the power reused this byte as its number buffer
	call TMHM_PlaceWordDescription
ELSE
	predef_static_move_desc
ENDC
	farcall LoadTMHMIconPalette
	jr .commit

.cancel
	farcall TMHMMoveIcons_Close
	farcall ClearTMHMIcon
.commit
	farcall Move2DMenuCursor
	ld b, 1 << 3 | 3 ; normal tile-only pack commit, including sprites/palettes
	farcall SafeCopyTilemapAtOnce
	pop af
	ldh [hOAMUpdate], a
	jmp TMHM_JoypadLoop

; UI elements
EmptyStr:  db "---@"

TMHM_ChooseTMorHM:
	call TMHM_PlaySFX_ReadText2
	call CountTMsHMs ; This stores the count to wTempTMHM.
	ld a, [wMenuCursorY]
	dec a
	ld b, a
	ld a, [wTMHMPocketScrollPosition]
	add b
	ld b, a
	ld a, [wTempTMHM]
	cp b
	jr z, _TMHM_ExitPack ; our cursor was hovering over CANCEL
TMHM_CheckHoveringOverCancel:
	call TMHM_CountPocketItems
	and a
	jr nz, .owned
	ld a, NUM_TMS + NUM_HMS + 1
	ld [wCurItem], a
	scf
	ret
.owned
	call TMHM_GetCurrentPocketPosition
	ld a, [wMenuCursorY]
	ld b, a
.loop
	inc c
	ld a, c
	cp NUM_TMS + NUM_HMS + 1
	jr nc, .okay
	ld a, [hli]
	and a
	jr z, .loop
	dec b
	jr nz, .loop
	ld a, c
.okay
	ld [wCurItem], a
	cp -1
	ret

TMHM_ExitPack:
	call TMHM_PlaySFX_ReadText2
_TMHM_ExitPack:
	ld a, B_BUTTON
	ld [wMenuJoypad], a
	and a
	ret

TMHM_ExitPocket:
	and a
	ret

TMHM_ScrollPocket:
	ld a, b
	bit 7, a
	jr nz, .skip
	ld hl, wTMHMPocketScrollPosition
	ld a, [hl]
	and a
	jr nz, .scroll_up
	; On the first row: loop around to the bottom of the list. The list is
	; the TMs plus a trailing Cancel row, just like every other pocket, so
	; its last page - TMHM_POCKET_ROWS rows with Cancel at the bottom -
	; starts count - (TMHM_POCKET_ROWS - 1) in.
	call TMHM_CountPocketItems
	and a
	jmp z, TMHM_JoypadLoop ; empty pocket: no Cancel row to land on
	cp TMHM_POCKET_ROWS ; Cancel included, the whole list already fits on screen
	jr c, .wrap_up_cursor ; short list: only the cursor has to move
	sub TMHM_POCKET_ROWS - 1
	ld [wTMHMPocketScrollPosition], a
.wrap_up_cursor
	ld a, [w2DMenuNumRows]
	ld [wMenuCursorY], a
	dec a
	ld [wTMHMPocketCursor], a
	call TMHM_DisplayPocketItems
	jmp TMHM_ShowTMMoveDescription

.scroll_up
	dec [hl]
	call TMHM_DisplayPocketItems
	jmp TMHM_ShowTMMoveDescription

.skip
	; TMHM_GetCurrentPocketPosition scans for a set quantity and has no
	; end check, so keep an empty pocket well away from it.
	call TMHM_CountPocketItems
	and a
	jmp z, TMHM_JoypadLoop
	cp TMHM_POCKET_ROWS ; Cancel included, the whole list fits on screen
	jr c, .wrap_down
	call TMHM_GetCurrentPocketPosition
	ld b, TMHM_POCKET_ROWS
.loop
	inc c
	ld a, c
	cp NUM_TMS + NUM_HMS + 1
	jr nc, .wrap_down
	ld a, [hli]
	and a
	jr z, .loop
	dec b
	jr nz, .loop
	ld hl, wTMHMPocketScrollPosition
	inc [hl]
	call TMHM_DisplayPocketItems
	jmp TMHM_ShowTMMoveDescription

.wrap_down
	; On the last row: loop around to the first row. A short list never
	; scrolls, so there is nothing to rewind here and this is purely a
	; cursor wrap back up to the first item.
	xor a
	ld [wTMHMPocketScrollPosition], a
	ld [wTMHMPocketCursor], a
	inc a
	ld [wMenuCursorY], a
	call TMHM_DisplayPocketItems
	jmp TMHM_ShowTMMoveDescription

; Returns in a how many TMs/HMs the player actually owns.
TMHM_CountPocketItems:
	ld hl, wTMsHMs
	lb bc, 0, NUM_TMS + NUM_HMS
.loop
	ld a, [hli]
	and a
	jr z, .next
	inc b
.next
	dec c
	jr nz, .loop
	ld a, b
	ret

TMHM_DisplayPocketItems:
	ld a, [wBattleType]
	cp BATTLETYPE_TUTORIAL
	jmp z, Tutorial_TMHMPocket

	hlcoord 5, 2
	lb bc, 10, 15
	ld a, " "
	call ClearBox
	call TMHM_CountPocketItems
	and a
	ld d, TMHM_POCKET_ROWS
	jmp z, .NotTMHM
	call TMHM_GetCurrentPocketPosition
	ld d, TMHM_POCKET_ROWS
.loop2
	inc c
	ld a, c
	cp NUM_TMS + NUM_HMS + 1
	jr nc, .NotTMHM
	ld a, [hli]
	and a
	jr z, .loop2
	ld b, a
	ld a, c
	ld [wTempTMHM], a
	push hl
	push de
	push bc
	call TMHMPocket_GetCurrentLineCoord
	push hl
	ld a, [wTempTMHM]
	cp NUM_TMS + 1
	jr nc, .HM
	ld de, wTempTMHM
	lb bc, PRINTNUM_LEADINGZEROS | 1, 2
	call PrintNum
	jr .okay

.HM:
	push af
	sub NUM_TMS
	ld [wTempTMHM], a
	ld [hl], "H"
	inc hl
	ld de, wTempTMHM
	lb bc, PRINTNUM_LEFTALIGN | 1, 2
	call PrintNum
	pop af
	ld [wTempTMHM], a
.okay
IF DEF(DYNAMIC_MOVES)
	farcall GetTMHMWord
	ld de, TMHM_UnknownMoveString
	jr c, .have_name
	newfarcall GetMoveWordName ; the name only: no handle is acquired to list a TM
	ld de, wStringBuffer1
.have_name
ELSE
	predef GetTMHMMove
	ld a, [wNamedObjectIndex]
	ld [wPutativeTMHMMove], a
	call GetStaticMoveName
ENDC
	pop hl
	ld bc, 3
	add hl, bc
	push hl
	call PlaceString
	pop hl
	pop bc
	ld a, c
	push bc
	cp NUM_TMS + 1
	jr nc, .hm2
	ld bc, SCREEN_WIDTH + 9
	add hl, bc
	ld [hl], "×"
	inc hl
	ld a, "0" ; why are we doing this?
	pop bc
	push bc
	ld a, b
	ld [wTempTMHM], a
	ld de, wTempTMHM
	lb bc, 1, 2
	call PrintNum
.hm2
	pop bc
	pop de
	pop hl
	dec d
	jr nz, .loop2
	ret

.NotTMHM:
	call TMHMPocket_GetCurrentLineCoord
	inc hl
	inc hl
	inc hl
	push de
	ld de, TMHM_CancelString
	call PlaceString
	pop de
.done
	ret

TMHMPocket_GetCurrentLineCoord:
	hlcoord 5, 0
	ld bc, 2 * SCREEN_WIDTH
	ld a, TMHM_POCKET_ROWS + 1
	sub d
	ld e, a
	; AddNTimes
.loop
	add hl, bc
	dec e
	jr nz, .loop
	ret

TMHM_CancelString:
	db "Cancel@"

TMHM_GetCurrentPocketPosition:
	ld hl, wTMsHMs
	ld a, [wTMHMPocketScrollPosition]
	ld b, a
	inc b
	ld c, 0
.loop
	inc c
	ld a, [hli]
	and a
	jr z, .loop
	dec b
	jr nz, .loop
	dec hl
	dec c
	ret

Tutorial_TMHMPocket:
	hlcoord 9, 3
	push de
	ld de, TMHM_CancelString
	call PlaceString
	pop de
	ret

TMHM_PlaySFX_ReadText2:
	push de
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	pop de
	ret

ConsumeTM:
	call ConvertCurItemIntoCurTMHM
	ld a, [wTempTMHM]
	dec a
	ld hl, wTMsHMs
	ld b, 0
	ld c, a
	add hl, bc
	ld a, [hl]
	and a
	ret z
	dec a
	ld [hl], a
	ret nz
	ld a, [wTMHMPocketScrollPosition]
	and a
	ret z
	dec a
	ld [wTMHMPocketScrollPosition], a
	ret

CountTMsHMs:
	lb bc, 0, NUM_TMS + NUM_HMS
	ld hl, wTMsHMs
.loop
	ld a, [hli]
	and a
	jr z, .skip
	inc b
.skip
	dec c
	jr nz, .loop
	ld a, b
	ld [wTempTMHM], a
	ret

IF DEF(DYNAMIC_MOVES)
TMHM_UnknownMoveString: db "?????@"

TMHM_WordField:
; wTempTMHM = a TM/HM/tutor number, C = MOVE_* field -> A (0 when unresolved).
; Clobbers BC, DE, HL.
	push bc
	farcall GetTMHMWord
	pop bc
	jr c, .none
	newfarcall GetMoveWordField
	ret nc
.none
	xor a
	ret

TMHM_PlaceWordDescription:
; wTempTMHM = a TM/HM/tutor number, HL = destination: its move's description.
	push hl
	farcall GetTMHMWord
	jr c, .none
	newfarcall GetMoveWordDescription
	pop hl
	ld a, b
	jmp PlaceFarString
.none
	pop hl
	ret
ENDC
