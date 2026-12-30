_2DMenu_::
	ld hl, CopyMenuData
	ld a, [wMenuData_2DMenuItemStringsBank]
	call FarCall_hl

	call Draw2DMenu
	call UpdateSprites
	call ApplyTilemap
	jmp Get2DMenuSelection

CopyBattleMenuData:
	ld hl, CopyMenuData
	ld a, [wMenuData_2DMenuItemStringsBank]
	call FarCall_hl

	ld a, [wMenuDataFlags]
	res 0, a ; Allows quitting the 2DMenu by pressing B.
	ld [wMenuDataFlags], a
	ret

_OpenBattleMenu::
; Draw the battle menu with its cursor, and leave it to VBlank
; (BattleMenuThinkingJoypad) until _ResumeBattleMenu.
	call CopyBattleMenuData
	call Draw2DMenu
	call UpdateSprites
	call Init2DMenuCursorPosition
	call Place2DMenuCursor
	call ApplyTilemap
	di
	xor a
	ld [wBattleMenuPress], a
	ld a, BATTLE_MENU_THINKING
	ld [wBattleMenuThinking], a
	; a button pressed since the last GetJoypad counts, as it does for a menu
	call GetJoypad
	ldh a, [hJoyPressed]
	call BattleMenuThinkingPress
	reti

BattleMenuThinkingJoypad::
; (VBlank, while the AI thinks: nothing here may touch what the AI uses, and
; the AI never reads any of it) Move the menu's cursor. Another button is kept
; for _ResumeBattleMenu, and the cursor stays where it was pressed.
	ldh a, [hJoypadPressed]
BattleMenuThinkingPress:
	ld b, a
	ld a, [wBattleMenuPress]
	and a
	ret nz
	ld a, b
	and A_BUTTON | SELECT | START
	jr nz, .keep
	bit B_BUTTON_F, b
	jr nz, .run
	ld a, b
	and D_PAD
	ret z
	ldh [hJoyLast], a
	xor a
	ldh [hJoyPressed], a
	call _2DMenuInterpretJoypad
.move
	ld a, 1
	ldh [hBGMapMode], a
	jmp Move2DMenuCursor

.run
	; (as in _InterpretBattleMenu)
	ld a, 2
	ld [wMenuCursorX], a
	ld [wMenuCursorY], a
	jr .move

.keep
	cp A_BUTTON
	jr nz, .store
	; Fight: open the move list, if it's prepared (MoveListThinkingJoypad)
	ld a, [wMenuCursorY]
	ld b, a
	ld a, [wMenuCursorX]
	and b
	dec a ; row 1, column 1?
	ld a, [wBattleMenuList]
	jr nz, .store_a
	and a
	jr z, .store_a
	ld hl, wBattleMenuThinking
	set BATTLE_MENU_LIST_F, [hl]
	jmp PlayClickSFX

.store_a
	ld a, A_BUTTON
.store
	ld [wBattleMenuPress], a
	bit A_BUTTON_F, a
	ret z
	; (show that the choice was taken)
	ld a, 1
	ldh [hBGMapMode], a
	jmp PlaceHollowCursor

_ResumeBattleMenu::
	di
	xor a
	ld [wBattleMenuThinking], a
	call GetJoypad ; (VBlank has handled these)
	ei
	ldh [hBGMapMode], a
	; back to no cursor, and its position: Get2DMenuSelection starts from there
	ld hl, wCursorCurrentTile
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wCursorOffCharacter]
	ld [hl], a
	call Get2DMenuSelection.skip2
	jr _InterpretBattleMenu.select

_InterpretBattleMenu::
	call CopyBattleMenuData
.display
	call Draw2DMenu
	call UpdateSprites
	call ApplyTilemap
.select
	call Get2DMenuSelection
	ret nc

	; If we quitted the 2DMenu by pressing B, we place the cursor over the Run option.
	ld a, 2
	ld [wMenuCursorX], a
	ld [wMenuCursorY], a
	ld a, 4
	ld [wMenuCursorPosition], a
	jr .display ; Then we go back to refreshing the menu and reading joypad inputs.

Draw2DMenu:
	xor a
	ldh [hBGMapMode], a
	call MenuBox
	jr Place2DMenuItemStrings

Get2DMenuSelection:
	call Init2DMenuCursorPosition
	call StaticMenuJoypad
	call MenuClickSound
	ld a, [wMenuDataFlags]
	bit 1, a
	jr z, .skip
	call GetMenuJoypad
	bit SELECT_F, a
	jr nz, .quit

.skip
	ld a, [wMenuDataFlags]
	bit 0, a
	jr nz, .skip2
	call GetMenuJoypad
	bit B_BUTTON_F, a
	jr nz, .quit

.skip2
	ld a, [w2DMenuNumCols]
	ld c, a
	ld a, [wMenuCursorY]
	dec a
	call SimpleMultiply
	ld c, a
	ld a, [wMenuCursorX]
	add c
	ld [wMenuCursorPosition], a
	and a
	ret

.quit
	scf
	ret

Get2DMenuNumberOfColumns:
	ld a, [wMenuData_2DMenuDimensions]
	and $f
	ret

Get2DMenuNumberOfRows:
	ld a, [wMenuData_2DMenuDimensions]
	swap a
	and $f
	ret

Place2DMenuItemStrings:
	ld hl, wMenuData_2DMenuItemStringsAddr
	ld e, [hl]
	inc hl
	ld d, [hl]
	call GetMenuTextStartCoord
	call Coord2Tile
	call Get2DMenuNumberOfRows
	ld b, a
.row
	push bc
	push hl
	call Get2DMenuNumberOfColumns
	ld c, a
.col
	push bc
	ld a, [wMenuData_2DMenuItemStringsBank]
	call Place2DMenuItemName
	inc de
	ld a, [wMenuData_2DMenuSpacing]
	ld c, a
	ld b, 0
	add hl, bc
	pop bc
	dec c
	jr nz, .col
	pop hl
	ld bc, 2 * SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .row
	ld hl, wMenuData_2DMenuFunctionAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ret z
	ld a, [wMenuData_2DMenuFunctionBank]
	call FarCall_hl
	ret

Init2DMenuCursorPosition:
	call GetMenuTextStartCoord
	ld a, b
	ld [w2DMenuCursorInitY], a
	dec c
	ld a, c
	ld [w2DMenuCursorInitX], a
	call Get2DMenuNumberOfRows
	ld [w2DMenuNumRows], a
	call Get2DMenuNumberOfColumns
	ld [w2DMenuNumCols], a
	call .InitFlags_a
	call .InitFlags_b
	call .InitFlags_c
	ld a, [w2DMenuNumCols]
	ld e, a
	ld a, [wMenuCursorPosition]
	ld b, a
	xor a
	ld d, 0
.loop
	inc d
	add e
	cp b
	jr c, .loop
	sub e
	ld c, a
	ld a, b
	sub c
	and a
	jr z, .reset1
	cp e
	jr z, .okay1
	jr c, .okay1
.reset1
	ld a, 1
.okay1
	ld [wMenuCursorX], a
	ld a, [w2DMenuNumRows]
	ld e, a
	ld a, d
	and a
	jr z, .reset2
	cp e
	jr z, .okay2
	jr c, .okay2
.reset2
	ld a, 1
.okay2
	ld [wMenuCursorY], a
	xor a
	ld [wCursorOffCharacter], a
	ld [wCursorCurrentTile], a
	ld [wCursorCurrentTile + 1], a
	ret

.InitFlags_a:
	xor a
	ld hl, w2DMenuFlags1
	ld [hli], a
	ld [hld], a
	ld a, [wMenuDataFlags]
	bit 5, a
	ret z
	set 5, [hl]
	set 4, [hl]
	ret

.InitFlags_b:
	ld a, [wMenuData_2DMenuSpacing]
	or $20
	ld [w2DMenuCursorOffsets], a
	ret

.InitFlags_c:
	ld hl, wMenuDataFlags
	ld a, A_BUTTON
	bit 0, [hl]
	jr nz, .skip
	or B_BUTTON
.skip
	bit 1, [hl]
	jr z, .skip2
	or SELECT
.skip2
	ld [wMenuJoypadFilter], a
	ret

_StaticMenuJoypad::
	call Place2DMenuCursor
_ScrollingMenuJoypad::
	ld hl, w2DMenuFlags2
	res 7, [hl]
	ldh a, [hBGMapMode]
	push af
	call MenuJoypadLoop
	pop af
	ldh [hBGMapMode], a
	ret

_NoYesBox::
	ld hl, .NoYesMenuHeader
	call CopyMenuHeader
	lb bc, SCREEN_WIDTH - 6, 7
	ld a, b
	ld [wMenuBorderLeftCoord], a
	add 5
	ld [wMenuBorderRightCoord], a
	ld a, c
	ld [wMenuBorderTopCoord], a
	add 4
	ld [wMenuBorderBottomCoord], a
	call PushWindow
	call VerticalMenu
	push af
	ld c, 16
	call DelayFrames
	call CloseWindow
	pop af
	ret c
	ld a, [wMenuCursorY]
	cp 2
	ret

.NoYesMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 10, 5, 15, 9
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING ; flags
	db 2 ; items
	db "No@"
	db "Yes@"

MenuJoypadLoop:
.loop
	call Move2DMenuCursor
	call .BGMap_OAM
	call Do2DMenuRTCJoypad
	ret nc
	call _2DMenuInterpretJoypad
	ret c
	ld a, [w2DMenuFlags1]
	bit 7, a
	jr nz, ClearEnemyTypes
	call GetMenuJoypad
	ld b, a
	call ClearEnemyTypes

; Start on the main battle menu jumps straight to <PKMN>, exactly as if
; the player had moved the cursor onto it and pressed A: park the cursor
; on row 2, column 1 and quit, so Get2DMenuSelection reports position 3
; and BattleMenu dispatches to BattleMenu_PKMN. Gated the same way as
; DisplayEnemyTypes so no other menu is affected.
	ld a, b
	bit START_F, a
	jr z, .filter
	ld a, [wBattleMode]
	and a
	jr z, .filter
	ld a, [wCurrentBattleWindow]
	and a
	jr nz, .filter
; UP + START together open the type chart; START alone still jumps
; straight to <PKMN>. UP can land a frame or two after START, so give
; the chord a few frames to complete before falling back.
	ld c, 6
.chord_wait
	ldh a, [hJoyDown]
	bit D_UP_F, a
	jr nz, .type_chart
	call JoyTextDelay
	call DelayFrame
	dec c
	jr nz, .chord_wait
	ld a, 2
	ld [wMenuCursorY], a
	ld a, 1
	ld [wMenuCursorX], a
	ret
.type_chart
	call ShowBattleTypeChart
	jr .loop

.filter
	ld a, [wMenuJoypadFilter]
	and b
	jr z, .loop
	ret

.BGMap_OAM:
	ldh a, [hOAMUpdate]
	push af
	ld a, $1
	ldh [hOAMUpdate], a
; WaitBGMap keeps waiting until both halves of the BG map are out, so a
; frame spent uploading palettes (e.g. an item icon's) can't leave part
; of the screen stale until the next button press.
	call WaitBGMap
	pop af
	ldh [hOAMUpdate], a
	xor a
	ldh [hBGMapMode], a
	ret

ClearEnemyTypes:
	ld a, [wBattleMode]
	and a
	ret z
	ld a, [wCurrentBattleWindow]
	and a
	ret nz ; Only do this on the main menu of a battle
	ldh a, [hJoyPressed]
	cp SELECT
	ret z ; no need to refresh if the button pushed was SELECT
	ld hl, wEnemyTypeDisplayActive
	ld a, [hl]
	ld [hl], 0
	push af
	farcall UpdateEnemyHUD
	pop af
	and a
	ret z
; The type box left the textbox palette in wAttrmap over the HUD: rebuild
; the battle attributes, or the next ApplyAttrmap (the move menu's) shows it.
	push bc ; MenuJoypadLoop reads the joypad from b afterwards
	farcall ResetBattleScreenAttrs
	pop bc
	ret

ShowBattleTypeChart:
; Open the type chart over the main battle menu, then rebuild
; everything it overwrites: fonts and HP bars, both mon pics, the
; saved battle tilemap, the time-of-day icon, the battle palettes
; and attrmap (GetMemSGBLayout reapplies wDefaultSGBLayout, which
; regenerates the attrmap and pushes it), and the menu box itself.
	farcall _TypeChart
	call ClearSprites
	farcall _LoadBattleFontsHPBar
	farcall GetBattleMonBackpic
	farcall GetEnemyMonFrontpic
	call LoadTempTilemapToTilemap
	farcall GetTimeOfDayImage
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	call Draw2DMenu
	call UpdateSprites
	jmp ApplyTilemap

Do2DMenuRTCJoypad:
.loopRTC
	call UpdateTimeAndPals
	call Menu_WasButtonPressed
	ret c
	ld a, [w2DMenuFlags1]
	bit 7, a
	jr z, .loopRTC
	and a
	ret

Menu_WasButtonPressed:
	ld a, [w2DMenuFlags1]
	bit 6, a
	jr z, .skip_to_joypad
	farcall PlaySpriteAnimationsAndDelayFrame

.skip_to_joypad
; Without a frame wait this loop spins, and the auto wild AI's input stream
; counts GetJoypad calls, not frames: give it one frame per call.
	farcall AutoWild_MenuFrame
; hJoyPressed is not a live input: it is a delta that only GetJoypad
; recomputes, so reading it before JoyTextDelay can pick up a press from
; long before this menu opened. The clearest case is selecting Roselia
; Call with Select: that press is still sitting in hJoyPressed when the
; battle menu first runs, which drew the enemy type box over the HUD the
; instant a wild mon appeared. Refresh first, then test.
	call JoyTextDelay
; the button pressed in the battle menu while the AI was thinking
	ld hl, wBattleMenuPress
	ld a, [hl]
	and a
	jr z, .live
	ld [hl], 0
	ldh [hJoyPressed], a
	ldh [hJoyLast], a
.live
	ld a, [wOWTurboAYesNo]
	and a
	call nz, OWTurboA_YesNoFrame
	ldh a, [hJoyPressed]
	cp SELECT
	call z, DisplayEnemyTypes
	call GetMenuJoypad
	and a
	ret z
	scf
	ret

OWTurboA_YesNoFrame:
; OW Turbo A in a script yes/no box (armed by ArmOWTurboAYesNo): wait a
; frame per pass, and after OW_TURBO_A_FRAMES frames with no button held,
; press A. Any button but A hands the box, and the rest of the script's
; text, back to the player.
	call DelayFrame
	ld hl, wOWTurboAYesNo
	ldh a, [hJoyDown]
	and a
	jr z, .idle
	and ~A_BUTTON
	ret z ; a real A picks the answer itself
	ld [hl], 0
	ld [wOWTurboAManual], a
	ret

.idle
	inc [hl]
	ld a, [hl]
	cp $80 + OW_TURBO_A_FRAMES
	ret c
	ld [hl], $80
	ld a, A_BUTTON
	ldh [hJoyPressed], a
	ldh [hJoyLast], a
	ret

_2DMenuInterpretJoypad:
	call GetMenuJoypad
	bit A_BUTTON_F, a
	jmp nz, .finish
	bit B_BUTTON_F, a
	jmp nz, .finish
	bit SELECT_F, a
	jmp nz, .finish
	bit START_F, a
	jmp nz, .finish
	bit D_RIGHT_F, a
	jr nz, .d_right
	bit D_LEFT_F, a
	jr nz, .d_left
	bit D_UP_F, a
	jr nz, .d_up
	bit D_DOWN_F, a
	jr nz, .d_down
	and a
	ret

.set_bit_7
	ld hl, w2DMenuFlags2
	set 7, [hl]
	scf
	ret

.d_down
	ld hl, wMenuCursorY
	ld a, [w2DMenuNumRows]
	cp [hl]
	jr z, .check_wrap_around_down
	inc [hl]
	jr .finish

.check_wrap_around_down
	ld a, [w2DMenuFlags1]
	bit 5, a
	jr nz, .wrap_around_down
	bit 3, a
	jr nz, .set_bit_7
	jr .finish

.wrap_around_down
	ld [hl], $1
	jr .finish

.d_up
	ld hl, wMenuCursorY
	ld a, [hl]
	dec a
	jr z, .check_wrap_around_up
	ld [hl], a
	jr .finish

.check_wrap_around_up
	ld a, [w2DMenuFlags1]
	bit 5, a
	jr nz, .wrap_around_up
	bit 2, a
	jr nz, .set_bit_7
	jr .finish

.wrap_around_up
	ld a, [w2DMenuNumRows]
	ld [hl], a
	jr .finish

.d_left
	ld hl, wMenuCursorX
	ld a, [hl]
	dec a
	jr z, .check_wrap_around_left
	ld [hl], a
	jr .finish

.check_wrap_around_left
	ld a, [w2DMenuFlags1]
	bit 4, a
	jr nz, .wrap_around_left
	bit 1, a
	jr nz, .set_bit_7
	jr .finish

.wrap_around_left
	ld a, [w2DMenuNumCols]
	ld [hl], a
	jr .finish

.d_right
	ld hl, wMenuCursorX
	ld a, [w2DMenuNumCols]
	cp [hl]
	jr z, .check_wrap_around_right
	inc [hl]
	jr .finish

.check_wrap_around_right
	ld a, [w2DMenuFlags1]
	bit 4, a
	jr nz, .wrap_around_right
	bit 0, a
	jr nz, .set_bit_7
	jr .finish

.wrap_around_right
	ld [hl], $1
.finish
	xor a
	ret

Move2DMenuCursor:
	ld hl, wCursorCurrentTile
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hl]
	cp "▶"
	jr nz, Place2DMenuCursor
	ld a, [wCursorOffCharacter]
	ld [hl], a
Place2DMenuCursor::
	ld a, [w2DMenuCursorInitY]
	ld b, a
	ld a, [w2DMenuCursorInitX]
	ld c, a
	call Coord2Tile
	ld a, [w2DMenuCursorOffsets]
	swap a
	and $f
	ld c, a
	ld a, [wMenuCursorY]
	ld b, a
	xor a
	dec b
	jr z, .got_row
.row_loop
	add c
	dec b
	jr nz, .row_loop

.got_row
	ld c, SCREEN_WIDTH
	rst AddNTimes
	ld a, [w2DMenuCursorOffsets]
	and $f
	ld c, a
	ld a, [wMenuCursorX]
	ld b, a
	xor a
	dec b
	jr z, .got_col
.col_loop
	add c
	dec b
	jr nz, .col_loop

.got_col
	ld c, a
	add hl, bc
	ld a, [hl]
	cp "▶"
	jr z, .cursor_on
	ld [wCursorOffCharacter], a
	ld [hl], "▶"

.cursor_on
	ld a, l
	ld [wCursorCurrentTile], a
	ld a, h
	ld [wCursorCurrentTile + 1], a
	ret

_PushWindow::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wWindowStack)
	ldh [rSVBK], a

	ld hl, wWindowStackPointer
	ld e, [hl]
	inc hl
	ld d, [hl]
	push de

	ld b, wMenuHeaderEnd - wMenuHeader
	ld hl, wMenuHeader
.loop
	ld a, [hli]
	ld [de], a
	dec de
	dec b
	jr nz, .loop

; If bit 6 or 7 of the menu flags is set, set bit 0 of the address
; at 7:[wWindowStackPointer], and draw the menu using the coordinates from the header.
; Otherwise, reset bit 0 of 7:[wWindowStackPointer].
	ld a, [wMenuFlags]
	bit 6, a
	jr nz, .bit_6
	bit 7, a
	jr z, .not_bit_7

.bit_6
	ld hl, wWindowStackPointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
	set 0, [hl]
	call MenuBoxCoord2Tile
	call .copy
	call MenuBoxCoord2Attr
	call .copy
	jr .done

.not_bit_7
	pop hl ; last-pushed register was de
	push hl
	ld a, [hld]
	ld l, [hl]
	ld h, a
	res 0, [hl]

.done
	pop hl
	ld a, h
	ld [de], a
	dec de
	ld a, l
	ld [de], a
	dec de
	ld hl, wWindowStackPointer
	ld [hl], e
	inc hl
	ld [hl], d

	pop af
	ldh [rSVBK], a
	ld hl, wWindowStackSize
	inc [hl]
	ret

.copy
	call GetMenuBoxDims
	inc b
	inc c

.row
	push bc
	push hl

.col
	ld a, [hli]
	ld [de], a
	dec de
	dec c
	jr nz, .col

	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .row
	ret

_ExitMenu::
	xor a
	ldh [hBGMapMode], a

	ldh a, [rSVBK]
	push af
	ld a, BANK(wWindowStack)
	ldh [rSVBK], a

	call GetWindowStackTop
	ld a, l
	or h
	jr z, Error_Cant_ExitMenu
	ld a, l
	ld [wWindowStackPointer], a
	ld a, h
	ld [wWindowStackPointer + 1], a
	call PopWindow
	ld a, [wMenuFlags]
	bit 0, a
	jr z, .loop
	ld d, h
	ld e, l
	call RestoreTileBackup

.loop
	call GetWindowStackTop
	ld a, h
	or l
	call nz, PopWindow

.done
	pop af
	ldh [rSVBK], a
	ld hl, wWindowStackSize
	dec [hl]
	ret

Error_Cant_ExitMenu:
	ld hl, .WindowPoppingErrorText
	call PrintText
	call WaitBGMap
.infinite_loop
	jr .infinite_loop

.WindowPoppingErrorText:
	text_far _WindowPoppingErrorText
	text_end

_InitVerticalMenuCursor::
	ld a, [wMenuDataFlags]
	ld b, a
	ld hl, w2DMenuCursorInitY
	ld a, [wMenuBorderTopCoord]
	inc a
	bit 6, b
	jr nz, .skip_offset
	inc a
.skip_offset
	ld [hli], a
; w2DMenuCursorInitX
	ld a, [wMenuBorderLeftCoord]
	inc a
	ld [hli], a
; w2DMenuNumRows
	ld a, [wMenuDataItems]
	ld [hli], a
; w2DMenuNumCols
	ld a, 1
	ld [hli], a
; w2DMenuFlags1
	ld [hl], $0
	bit 5, b
	jr z, .skip_bit_5
	set 5, [hl]
.skip_bit_5
	ld a, [wMenuFlags]
	bit 4, a
	jr z, .skip_bit_6
	set 6, [hl]
.skip_bit_6
	inc hl
; w2DMenuFlags2
	xor a
	ld [hli], a
; w2DMenuCursorOffsets
	ln a, 2, 0
	ld [hli], a
; wMenuJoypadFilter
	ld a, A_BUTTON
	bit 0, b
	jr nz, .skip_bit_1
	add B_BUTTON
.skip_bit_1
	ld [hli], a
; wMenuCursorY
	ld a, [wMenuCursorPosition]
	and a
	jr z, .load_at_the_top
	ld c, a
	ld a, [wMenuDataItems]
	cp c
	jr nc, .load_position
.load_at_the_top
	ld c, 1
.load_position
	ld [hl], c
	inc hl
; wMenuCursorX
	ld a, 1
	ld [hli], a
; wCursorOffCharacter, wCursorCurrentTile
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ret

DisplayEnemyTypes:
	ld a, [wBattleMode]
	and a
	ret z
	ld a, [wCurrentBattleWindow]
	and a
	ret nz ; Only do this on the main menu of a battle
	ld a, [wEnemyTypeDisplayActive]
	cp 1
	ret nc ; no need to refresh if the display is active

	; play sound effect
	ld de, SFX_MENU
	call PlaySFX

	; place white box
	hlcoord 1, 0
	lb bc, 4, 9
	call ClearBox

	; text box
	hlcoord 1, 0
	lb bc, 2, 9
	call Textbox

	; coordinates of types
	hlcoord 2, 1 
	predef PrintEnemyMonTypes
	ld a, 1
	ld [wEnemyTypeDisplayActive], a
	call ApplyTilemap
; Textbox gave the box the textbox palette in wAttrmap, but ApplyTilemap
; doesn't send attributes in battle: send them, so the box is white now
; (ClearEnemyTypes rebuilds them when the box goes away).
	farjp ApplyAttrmap
