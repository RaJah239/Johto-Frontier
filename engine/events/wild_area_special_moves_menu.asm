DEF MAX_WILD_AREA_SPECIAL_MENU_ENTRIES EQU $34 ; wd002..wd037 = 54 bytes (count + 52 items + -1)

WildAreaSpecialMovesMenu::
; Opens a scrolling menu displaying all entries in WildAreaSpecialMoves:
; landmark in the scrollable list, with species and move in the detail box.
	call LoadStandardMenuHeader
	call ClearSprites
	call .BuildEntryList
	xor a
	ld [wMenuScrollPosition], a
	inc a
	ld [wMenuCursorPosition], a
	ld hl, .MenuHeader
	call LoadMenuHeader
	call .DrawScreenFrame
	call InitScrollingMenu
.input_loop
	call ScrollingMenu
	ld a, [wMenuCursorY]
	ld [wMenuCursorPosition], a
	ld a, [wMenuJoypad]
	cp D_RIGHT
	jr z, .page_down
	cp D_LEFT
	jr z, .page_up
	cp B_BUTTON
	jr z, .exit
	cp A_BUTTON
	jr nz, .input_loop
	ld a, [wMenuSelection]
	cp -1
	jr nz, .input_loop
.exit
	call CloseWindow
	call CloseWindow
	jmp UpdateSprites

.page_down
	ld a, [wMenuData_ScrollingMenuHeight]
	ld c, a
	ld a, [wMenuScrollPosition]
	add c
	ld c, a
	ld a, [wScrollingMenuListSize]
	inc a
	ld d, a
	ld a, [wMenuData_ScrollingMenuHeight]
	ld e, a
	ld a, d
	sub e
	jr nc, .have_max
	xor a
.have_max
	cp c
	jr nc, .use_new
	ld c, a
.use_new
	ld a, c
	ld [wMenuScrollPosition], a
	jr .input_loop

.page_up
	ld a, [wMenuData_ScrollingMenuHeight]
	ld c, a
	ld a, [wMenuScrollPosition]
	sub c
	jr nc, .back_ok
	xor a
.back_ok
	ld [wMenuScrollPosition], a
	jr .input_loop

.BuildEntryList:
; Populate wd002 with [count, 1, 2, ..., count, -1] from WildAreaSpecialMoves.
	ld hl, WildAreaSpecialMoves
	ld de, wd002 + 1
	ld c, 0
.build_loop
	ld a, [hli]
	cp -1
	jr z, .build_done
	inc hl ; dw species, move
	inc hl
	inc hl
	inc hl
	inc c
	ld a, c
	ld [de], a
	inc de
	cp MAX_WILD_AREA_SPECIAL_MENU_ENTRIES
	jr nz, .build_loop
.build_done
	ld a, -1
	ld [de], a
	ld a, c
	ld [wd002], a
	ret

.DrawScreenFrame:
	hlcoord 0, 0
	lb bc, 1, 18
	call Textbox
	hlcoord 1, 1
	ld de, .TitleText
	call PlaceString

	hlcoord 0, 2
	lb bc, 11, 18
	call Textbox

	hlcoord 0, 14
	lb bc, 2, 18
	jmp Textbox

.GetEntryPointer:
; Input: a = 1-based entry index.
; Output: hl = pointer to (landmark, species, move) in WildAreaSpecialMoves.
	dec a
	ld e, a
	ld d, 0
	ld h, d
	ld l, e
	add hl, hl
	add hl, hl
	add hl, de ; 5 bytes an entry
	ld de, WildAreaSpecialMoves
	add hl, de
	ret

.DisplayLandmarkRow:
	push de
	ld a, [wMenuSelection]
	call .GetEntryPointer
	ld e, [hl]
	farcall GetLandmarkName
	pop hl
	ld de, wStringBuffer1
	jmp PlaceString

.DisplayEntryDetails:
	hlcoord 1, 15
	lb bc, 2, 18
	call ClearBox
	ld a, [wMenuSelection]
	cp -1
	ret z
	call .GetEntryPointer
	inc hl
	call GetSpeciesIDFromHL
	ld c, a ; species
	inc hl
	inc hl
	call GetMoveIDFromHL
	ld b, a ; move
	ld a, c
	push bc
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 1, 15
	ld de, wStringBuffer1
	call PlaceString
	hlcoord 1, 16
	ld de, .MoveLabel
	call PlaceString
	pop bc
	ld a, b
	ld [wNamedObjectIndex], a
	call GetMoveName
	hlcoord 7, 16
	ld de, wStringBuffer1
	jmp PlaceString

.MenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 1, 3, SCREEN_WIDTH - 2, 13
	dw .MenuData
	db 1

.MenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT | SCROLLINGMENU_ENABLE_FUNCTION3
	db 5 ; rows
	db 0 ; columns
	db SCROLLINGMENU_ITEMS_NORMAL
	dba wd002
	dba .DisplayLandmarkRow
	dba NULL
	dba .DisplayEntryDetails

.TitleText:
	db "WILD SPECIAL MOVES@"

.MoveLabel:
	db "Move: @"
