_InitScrollingMenu::
	xor a
	ld [wMenuJoypad], a
	ldh [hBGMapMode], a
	inc a
	ldh [hInMenu], a
	call InitScrollingMenuCursor
	call ScrollingMenu_InitFlags
	call ScrollingMenu_ValidateSwitchItem
	call ScrollingMenu_InitDisplay
	call ApplyTilemap
	xor a
	ldh [hBGMapMode], a
	ret

_ScrollingMenu::
.loop
	call ScrollingMenuJoyAction
	jr c, .exit
	call z, .zero
	jr .loop

.exit
	call MenuClickSound
	ld [wMenuJoypad], a
	ld a, 0
	ldh [hInMenu], a
	ret

.zero
	call ScrollingMenu_InitDisplay
	xor a
	ldh [hBGMapMode], a
	ret

ScrollingMenu_InitDisplay:
	xor a
	ldh [hBGMapMode], a
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	call ScrollingMenu_UpdateDisplay
	call Move2DMenuCursor
	call ScrollingMenu_PlaceCursor
	call ScrollingMenu_CheckCallFunction3
	pop af
	ld [wOptions], a
	ret

ScrollingMenuJoyAction:
.loop
	call ScrollingMenuJoypad
	ldh a, [hJoyLast]
	and D_PAD
	ld b, a
	ldh a, [hJoyPressed]
	and BUTTONS
	or b
	bit A_BUTTON_F, a
	jr nz, .a_button
	bit B_BUTTON_F, a
	jr nz, .b_button
	bit SELECT_F, a
	jr nz, .select
	bit START_F, a
	jr nz, .start
	bit D_RIGHT_F, a
	jmp nz, .d_right
	bit D_LEFT_F, a
	jr nz, .d_left
	bit D_UP_F, a
	jmp nz, .d_up
	bit D_DOWN_F, a
	jmp nz, .d_down
	jr .loop

.a_button
	ld a, [wMenuCursorY]
	dec a
	call ScrollingMenu_GetListItemCoordAndFunctionArgs
	ld a, [wMenuSelection]
	cp -1
	jr z, .a_select
	ld a, [wMenuFlags]
	and MENU_DISABLE_ITEM_SELECT
	jmp nz, xor_a_dec_a
.a_select
	call PlaceHollowCursor
	ld a, [wMenuSelection]
	ld [wCurItem], a
	ld a, [wMenuSelectionQuantity]
	ld [wItemQuantity], a
	call ScrollingMenu_GetCursorPosition
	dec a
	ld [wScrollingMenuCursorPosition], a
	ld [wCurItemQuantity], a
	ld a, [wMenuSelection]
	cp -1
	jr z, .b_button
	ld a, A_BUTTON
	scf
	ret

.b_button
	ld a, B_BUTTON
	scf
	ret

.select
	ld a, [wMenuDataFlags]
	bit 7, a
	jmp z, xor_a_dec_a
	ld a, [wMenuCursorY]
	dec a
	call ScrollingMenu_GetListItemCoordAndFunctionArgs
	ld a, [wMenuSelection]
	cp -1
	jmp z, xor_a_dec_a
	call ScrollingMenu_GetCursorPosition
	dec a
	ld [wScrollingMenuCursorPosition], a
	ld a, SELECT
	scf
	ret

.start
	ld a, [wMenuDataFlags]
	bit 6, a
	jmp z, xor_a_dec_a
	ld a, START
	scf
	ret

.d_left
	ld hl, w2DMenuFlags2
	bit 7, [hl]
	jmp z, xor_a_dec_a
	ld a, [wMenuDataFlags]
	bit 3, a
	jmp z, xor_a_dec_a
	ld a, D_LEFT
	scf
	ret

.d_right
	ld hl, w2DMenuFlags2
	bit 7, [hl]
	jmp z, xor_a_dec_a
	ld a, [wMenuDataFlags]
	bit 2, a
	jmp z, xor_a_dec_a
	ld a, D_RIGHT
	scf
	ret

.d_up
	ld hl, w2DMenuFlags2
	bit 7, [hl]
	jmp z, xor_a
	call ScrollingMenu_IsWordList
	jr z, .word_up
	ld hl, wMenuScrollPosition
	ld a, [hl]
	and a
	jr nz, .scroll_up
	; On the first item: loop around to the bottom of the list.
	call ScrollingMenu_CanWrap
	jmp nc, xor_a_dec_a
	ld a, [wScrollingMenuListSize]
	ld hl, wMenuData_ScrollingMenuHeight
	sub [hl]
	inc a
	jr nc, .wrap_up_scroll
	xor a ; list is shorter than the window: stay at the top
.wrap_up_scroll
	ld [wMenuScrollPosition], a
.wrapped_up
	ld a, [w2DMenuNumRows]
	ld [wMenuCursorY], a
	jmp xor_a

.scroll_up
	dec [hl]
	jmp xor_a

.word_up
	ld hl, wMenuScrollPosition
	ld a, [hli]
	or [hl]
	jr z, .word_wrap_up
	dec hl
	ld a, [hl]
	sub 1 ; no-optimize a++|a-- (flags used)
	ld [hli], a
	jmp nc, xor_a
	dec [hl]
	jmp xor_a

.word_wrap_up
	call ScrollingMenu_CanWrap
	jmp nc, xor_a_dec_a
	call ScrollingMenu_GetLastWordScroll
	ld a, l
	ld [wMenuScrollPosition], a
	ld a, h
	ld [wMenuScrollPositionHigh], a
	jr .wrapped_up

.d_down
	ld hl, w2DMenuFlags2
	bit 7, [hl]
	jmp z, xor_a
	call ScrollingMenu_IsWordList
	jr z, .word_down
	ld hl, wMenuScrollPosition
	ld a, [wMenuData_ScrollingMenuHeight]
	add [hl]
	ld b, a
	ld a, [wScrollingMenuListSize]
	cp b
	jr nc, .scroll_down
.wrap_down
	; On the last row: loop around to the first item.
	call ScrollingMenu_CanWrap
	jmp nc, xor_a_dec_a
	xor a
	ld [wMenuScrollPosition], a
	ld [wMenuScrollPositionHigh], a
	inc a
	ld [wMenuCursorY], a
	jmp xor_a

.scroll_down
	inc [hl]
	jmp xor_a

.word_down
	; scroll down while the scroll position is below the last one
	call ScrollingMenu_GetLastWordScroll
	call ScrollingMenu_GetWordScroll
	ld a, e
	sub l
	ld a, d
	sbc h
	jr nc, .wrap_down
	inc de
	ld a, e
	ld [wMenuScrollPosition], a
	ld a, d
	ld [wMenuScrollPositionHigh], a
	jmp xor_a

ScrollingMenu_IsWordList:
; z if the list holds words: a word count, then word entries (SCROLLINGMENU_ITEMS_MOVE_INDEX).
; Its scroll position is a word too (wMenuScrollPositionHigh).
	ld a, [wMenuData_ScrollingMenuItemFormat]
	cp SCROLLINGMENU_ITEMS_MOVE_INDEX
	ret

ScrollingMenu_GetWordScroll:
; de = the word list's scroll position
	ld a, [wMenuScrollPosition]
	ld e, a
	ld a, [wMenuScrollPositionHigh]
	ld d, a
	ret

ScrollingMenu_GetWordListSize:
; hl = the word list's size
	ld hl, wMenuData_ItemsPointerAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wMenuData_ItemsPointerBank]
	jmp GetFarWord

ScrollingMenu_GetLastWordScroll:
; hl = the word list's last scroll position: size + 1 (the cancel row) - height, or 0
	call ScrollingMenu_GetWordListSize
	inc hl
	ld a, [wMenuData_ScrollingMenuHeight]
	ld c, a
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	ret nc
	ld hl, 0
	ret

ScrollingMenu_CanWrap:
; Carry set if this menu should loop its list.
; Bit 5 of the flags is STATICMENU_WRAP to a static menu but
; SCROLLINGMENU_ENABLE_FUNCTION3 to a scrolling one, so on its own it says
; nothing: the mart and the move-details pages set it only to update their
; description. A looping menu also sets one of the scrolling flags that
; only a looping caller provides:
;   - the ENABLE_LEFT / ENABLE_RIGHT pair (bits 2/3), which
;     ScrollingMenuJoyAction hands back as D_LEFT/D_RIGHT: the bag's pocket
;     menus and the fast travel warp menu switch on them, while the TM
;     trader, the map list and the notebook just ignore them;
;   - SCROLLINGMENU_ENABLE_START (bit 6): the PC item list, whose caller
;     uses START to sort and ignores any left/right, so it declares no pair.
	ld a, [wScrollingMenuListSize]
	and a
	jr z, .no ; nothing to loop over
	ld a, [wMenuDataFlags]
	bit 5, a ; STATICMENU_WRAP / SCROLLINGMENU_ENABLE_FUNCTION3
	jr z, .no
	and STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | SCROLLINGMENU_ENABLE_START
	jr z, .no
	scf
	ret

.no
	and a ; clear carry
	ret

ScrollingMenu_GetCursorPosition:
	ld a, [wMenuScrollPosition]
	ld c, a
	ld a, [wMenuCursorY]
	add c
	ld c, a
	ret

ScrollingMenu_ClearLeftColumn:
	call MenuBoxCoord2Tile
	ld de, SCREEN_WIDTH
	add hl, de
	ld de, 2 * SCREEN_WIDTH
	ld a, [wMenuData_ScrollingMenuHeight]
.loop
	ld [hl], " "
	add hl, de
	dec a
	jr nz, .loop
	ret

InitScrollingMenuCursor:
	call ScrollingMenu_IsWordList
	jr z, .word_list
	ld hl, wMenuData_ItemsPointerAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wMenuData_ItemsPointerBank]
	call GetFarByte
	ld [wScrollingMenuListSize], a
	ld a, [wMenuData_ScrollingMenuHeight]
	ld c, a
	ld a, [wMenuScrollPosition]
	add c
	ld c, a
	ld a, [wScrollingMenuListSize]
	inc a
	cp c
	jr nc, .skip
	ld a, [wMenuData_ScrollingMenuHeight]
	ld c, a
	ld a, [wScrollingMenuListSize]
	inc a
	sub c
	jr nc, .store
	xor a

.store
	ld [wMenuScrollPosition], a

.skip
	ld a, [wMenuScrollPosition]
	ld c, a
	ld a, [wMenuCursorPosition]
	add c
	ld b, a
	ld a, [wScrollingMenuListSize]
	inc a
	cp b
	jr c, .wrap
	ret nc

.wrap
	xor a
	ld [wMenuScrollPosition], a
	ld a, $1
	ld [wMenuCursorPosition], a
	ret

.word_list
	; the byte size, capped at 255, is enough for the row count and the wrap check
	call ScrollingMenu_GetWordListSize
	ld a, h
	and a
	ld a, l
	jr z, .got_size
	ld a, $ff
.got_size
	ld [wScrollingMenuListSize], a
	; no scrolling past the last position
	call ScrollingMenu_GetLastWordScroll
	call ScrollingMenu_GetWordScroll
	ld a, l
	sub e
	ld a, h
	sbc d
	ret nc
	ld a, l
	ld [wMenuScrollPosition], a
	ld a, h
	ld [wMenuScrollPositionHigh], a
	ret

ScrollingMenu_InitFlags:
	ld a, [wMenuDataFlags]
	ld c, a
	ld a, [wScrollingMenuListSize]
	ld b, a
	ld a, [wMenuBorderTopCoord]
	inc a
	ld [w2DMenuCursorInitY], a
	ld a, [wMenuBorderLeftCoord]
	add 0
	ld [w2DMenuCursorInitX], a
	ld a, [wMenuData_ScrollingMenuHeight]
	cp b
	jr c, .no_extra_row
	jr z, .no_extra_row
	ld a, b
	inc a
.no_extra_row
	ld [w2DMenuNumRows], a
	ld a, 1
	ld [w2DMenuNumCols], a
	ld a, $8c
	bit 2, c
	jr z, .skip_set_0
	set 0, a

.skip_set_0
	bit 3, c
	jr z, .skip_set_1
	set 1, a

.skip_set_1
	ld [w2DMenuFlags1], a
	xor a
	ld [w2DMenuFlags2], a
	ld a, $20
	ld [w2DMenuCursorOffsets], a
	ld a, A_BUTTON | B_BUTTON | D_UP | D_DOWN
	bit 7, c
	jr z, .disallow_select
	add SELECT

.disallow_select
	bit 6, c
	jr z, .disallow_start
	add START

.disallow_start
	ld [wMenuJoypadFilter], a
	ld a, [w2DMenuNumRows]
	ld b, a
	ld a, [wMenuCursorPosition]
	and a
	jr z, .reset_cursor
	cp b
	jr z, .cursor_okay
	jr c, .cursor_okay

.reset_cursor
	ld a, 1

.cursor_okay
	ld [wMenuCursorY], a
	ld a, 1
	ld [wMenuCursorX], a
	xor a
	ld [wCursorCurrentTile], a
	ld [wCursorCurrentTile + 1], a
	ld [wCursorOffCharacter], a
	ret

ScrollingMenu_ValidateSwitchItem:
	ld a, [wScrollingMenuListSize]
	ld c, a
	ld a, [wSwitchItem]
	and a
	ret z
	dec a
	cp c
	ret c
	xor a
	ld [wSwitchItem], a
	ret

ScrollingMenu_UpdateDisplay:
	call ClearWholeMenuBox
	ld a, [wMenuDataFlags]
	bit 4, a ; place arrows
	jr z, .okay
	ld a, [wMenuScrollPosition]
	and a
	jr nz, .up_arrow
	call ScrollingMenu_IsWordList
	jr nz, .okay
	ld a, [wMenuScrollPositionHigh]
	and a
	jr z, .okay
.up_arrow
	ld a, [wMenuBorderTopCoord]
	ld b, a
	ld a, [wMenuBorderRightCoord]
	ld c, a
	call Coord2Tile
	ld [hl], "▲"

.okay
	call MenuBoxCoord2Tile
	ld bc, SCREEN_WIDTH + 1
	add hl, bc
	ld a, [wMenuData_ScrollingMenuHeight]
	ld b, a
	ld c, $0
.loop
	ld a, [wMenuScrollPosition]
	add c
	ld [wScrollingMenuCursorPosition], a
	ld a, c
	call ScrollingMenu_GetListItemCoordAndFunctionArgs
	ld a, [wMenuSelection]
	cp -1
	jr z, .cancel
	push bc
	push hl
	call ScrollingMenu_CallFunctions1and2
	pop hl
	ld bc, 2 * SCREEN_WIDTH
	add hl, bc
	pop bc
	inc c
	ld a, c
	cp b
	jr nz, .loop
	ld a, [wMenuDataFlags]
	bit 4, a ; place arrows
	ret z

; Hide the down arrow when there is nothing below the last visible row
	ld a, [wMenuSelection]
	push af
	ld a, [wCurItem]
	push af

	ld a, [wMenuData_ScrollingMenuHeight]
	call ScrollingMenu_GetListItemCoordAndFunctionArgs

	ld a, [wMenuSelection]
	and a
	jr z, .restore

	ld a, [wMenuBorderBottomCoord]
	ld b, a
	ld a, [wMenuBorderRightCoord]
	ld c, a
	call Coord2Tile
	ld [hl], "▼"

.restore
	pop af
	ld [wCurItem], a
	pop af
	ld [wMenuSelection], a
	ret

.cancel
	ld a, [wMenuDataFlags]
	bit 0, a ; call function on cancel
	jr nz, .call_function
	ld de, .CancelString
	jmp _PlaceString

.CancelString db "Cancel@"

.call_function
	ld d, h
	ld e, l
	ld hl, wMenuData_ScrollingMenuFunction1
	jmp CallPointerAt

ScrollingMenu_CallFunctions1and2:
	push hl
	ld d, h
	ld e, l
	ld hl, wMenuData_ScrollingMenuFunction1
	call CallPointerAt
	pop hl
	ld a, [wMenuData_ScrollingMenuWidth]
	and a
	ret z
	ld e, a
	ld d, 0
	add hl, de
	ld d, h
	ld e, l
	ld hl, wMenuData_ScrollingMenuFunction2
	jmp CallPointerAt

ScrollingMenu_PlaceCursor:
	ld a, [wSwitchItem]
	and a
	ret z
	ld b, a
	ld a, [wMenuScrollPosition]
	cp b
	ret nc
	ld c, a
	ld a, [wMenuData_ScrollingMenuHeight]
	add c
	cp b
	ret c
	ld a, b
	sub c
	dec a
	add a
	inc a
	ld c, a
	ld a, [wMenuBorderTopCoord]
	add c
	ld b, a
	ld a, [wMenuBorderLeftCoord]
	add $0
	ld c, a
	call Coord2Tile
	ld [hl], "▷"
	ret

ScrollingMenu_CheckCallFunction3:
	ld a, [wMenuDataFlags]
	bit 5, a ; call function 3
	ret z
	bit 1, a ; call function 3 if not switching items
	jr z, .call
	ld a, [wSwitchItem]
	and a
	ret nz

.call
	ld a, [wMenuCursorY]
	dec a
	call ScrollingMenu_GetListItemCoordAndFunctionArgs
	ld hl, wMenuData_ScrollingMenuFunction3
	jmp CallPointerAt

ScrollingMenu_GetListItemCoordAndFunctionArgs:
	push de
	push hl
	ld e, a
	call ScrollingMenu_IsWordList
	jr z, .word_list
	ld a, [wMenuScrollPosition]
	add e
	ld e, a
	ld d, 0
	ld hl, wMenuData_ItemsPointerAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl ; items
	ld a, [wMenuData_ScrollingMenuItemFormat]
	cp SCROLLINGMENU_ITEMS_QUANTITY
	jr nz, .got_spacing
	add hl, de
.got_spacing
	add hl, de
	ld a, [wMenuData_ItemsPointerBank]
	call GetFarByte
	ld [wMenuSelection], a
	ld [wCurItem], a
	inc hl
	ld a, [wMenuData_ItemsPointerBank]
	call GetFarByte
	ld [wMenuSelectionQuantity], a
	pop hl
	pop de
	ret

.word_list
; Entries are move indexes: wMenuSelection (and wCurItem) gets the move's ID.
; 0 and -1 (no move, cancel) stay, and so does 0 past the -1.
	ld d, 0
	ld a, [wMenuScrollPosition]
	add e
	ld e, a
	ld a, [wMenuScrollPositionHigh]
	adc d
	ld d, a ; de = the entry's position
	call ScrollingMenu_GetWordListSize
	ld a, l
	sub e
	ld a, h
	sbc d
	ld a, 0 ; no-optimize a = 0 (flags used)
	jr c, .got_id ; past the list's -1
	ld hl, wMenuData_ItemsPointerAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	inc hl ; entries
	add hl, de
	add hl, de
	ld a, [wMenuData_ItemsPointerBank]
	call GetFarWord
	ld a, h
	and l
	inc a
	ld a, -1
	jr z, .got_id ; cancel
	ld a, h
	or l
	call nz, GetMoveIDFromIndex
.got_id
	ld [wMenuSelection], a
	ld [wCurItem], a
	ld [wMenuSelectionQuantity], a
	pop hl
	pop de
	ret
