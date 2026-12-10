MoveTutor::
	call FadeToMenu
	call ClearBGPalettes
	call ClearScreen
	call DelayFrame
	ld b, SCGB_PACKPALS
	call GetSGBLayout
	xor a
	ld [wItemAttributeValue], a
	call .GetMoveTutorMove
IF DEF(DYNAMIC_MOVES)
	ld l, a
	ld h, 0
	jmp MoveTutorWord.Start
ELSE
	ld [wNamedObjectIndex], a
	ld [wPutativeTMHMMove], a

.Continue: ; ref'd by MoveTutor2
	call GetStaticMoveName
	call CopyName1
ENDC
IF DEF(DYNAMIC_MOVES)
.Continue
ENDC
	farcall ChooseMonToLearnTMHM
	jr c, .cancel
	jr .enter_loop

.loop
	farcall ChooseMonToLearnTMHM_NoRefresh
	jr c, .cancel
.enter_loop
	call CheckCanLearnMoveTutorMove
	jr nc, .loop
	xor a ; FALSE
	ld [wScriptVar], a
	jr .quit

.cancel
	ld a, -1
	ld [wScriptVar], a
.quit
	jmp CloseSubmenu

.GetMoveTutorMove:
	ld a, [wScriptVar]
	ret

CheckCanLearnMoveTutorMove:
	ld hl, .MenuHeader
	call LoadMenuHeader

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
	jr nz, .can_learn
	push de
	ld de, SFX_WRONG
	call PlaySFX
	pop de
	ld a, BANK(TMHMNotCompatibleText)
	ld hl, TMHMNotCompatibleText
	call FarPrintText

.didnt_learn
	call ExitMenu
	and a
	ret

.can_learn
	callfar KnowsMove
	jr c, .didnt_learn

IF !DEF(DYNAMIC_MOVES) ; the dev build acquired the handle when the tutor began
	acquire_putative_move .didnt_learn
ENDC
	predef LearnMove
	ld a, b
	and a
	jr z, .didnt_learn

	ld c, HAPPINESS_LEARNMOVE
	callfar ChangeHappiness
	call ExitMenu
	scf
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 12, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1

; duplicate; the difference is that instead of taking a predetermined
; set of moves, it can take *any move* provided you store it in
; wNamedObjectIndex and is listed in the tutor move list under
; constants/item_constants.asm
MoveTutor2:
	call FadeToMenu
	call ClearBGPalettes
	call ClearScreen
	call DelayFrame
	ld b, SCGB_PACKPALS
	call GetSGBLayout
	xor a
	ld [wItemAttributeValue], a
IF DEF(DYNAMIC_MOVES)
	ld a, [wNamedObjectIndex]
	ld l, a
	ld h, 0
	jr MoveTutorWord.Start
ELSE
	ld a, [wNamedObjectIndex]
	ld [wPutativeTMHMMove], a
	jmp MoveTutor.Continue
ENDC

IF DEF(DYNAMIC_MOVES)
MoveTutorWord::
; The development build's tutor entry: HL = the tutor move's stable word (a
; script value is a static byte, widened by the callers above). The word must be
; installed and a handle must be available, or the tutor is cancelled before
; anything changes.
	push hl
	call FadeToMenu
	call ClearBGPalettes
	call ClearScreen
	call DelayFrame
	ld b, SCGB_PACKPALS
	call GetSGBLayout
	xor a
	ld [wItemAttributeValue], a
	pop hl
.Start
	newfarcall GetMoveWordInstalled
	jr c, .refused
	word_to_live_move
	jr c, .refused
	ld [wPutativeTMHMMove], a
	ld [wNamedObjectIndex], a
	call GetMoveName
	call CopyName1
	jmp MoveTutor.Continue

.refused
	ld a, -1
	ld [wScriptVar], a
	jmp CloseSubmenu
ENDC
