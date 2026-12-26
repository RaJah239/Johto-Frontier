; Merits menu: a scrolling checklist with a progress bar (0 extra WRAM/SRAM).
; Definitions live in ROM (data/merits.asm): the table sits with this code,
; its strings in any bank ("Merit Text" sections). Earned state is read from
; existing wEventFlags. Shares the Quests section for Quests_PlaceDecimal,
; Quests_PageList (Left/Right paging) and the far string helpers.

DEF PAL_MERIT_BAR    EQU 1 ; top bar: white text on dark slate
DEF PAL_MERIT_EARNED EQU 2 ; green: earned names, ticks, progress bar
DEF PAL_MERIT_LOCKED EQU 3 ; gray: "Not yet earned."

; gfx/merits/merits.png, loaded to vTiles2 (free in a full-screen menu)
	const_def
	const MERIT_BOX_TILE
	const MERIT_TICK_TILE
	const MERIT_BAR_LEFT_TILE
	const MERIT_BAR_EMPTY_TILE
	const MERIT_BAR_FULL_TILE
	const MERIT_BAR_RIGHT_TILE
DEF NUM_MERIT_TILES EQU const_value

DEF MERIT_BAR_Y     EQU 2
DEF MERIT_BAR_WIDTH EQU 12 ; between the caps at columns 1 and 14

MeritsMenu::
	ld hl, hInMenu
	ld a, [hl]
	push af
	ld [hl], TRUE

	xor a
	ld [wMenuScrollPosition], a
	inc a
	ld [wMenuCursorPosition], a

	call Merits_InitScreen

	; once only: it resets wMenuCursorPosition, which paging sets
	ld hl, MeritsMenuHeader
	call CopyMenuHeader
.menu_loop
	call WaitBGMap2
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .exit
	cp START
	jr z, .exit
	call Quests_PageList
	jr .menu_loop

.exit
	call ClearBGPalettes
	pop af
	ldh [hInMenu], a
	ret

MeritsMenuHeader:
	db MENU_BACKUP_TILES | MENU_DISABLE_ITEM_SELECT ; flags
	menu_coords 1, MERIT_BAR_Y + 1, SCREEN_WIDTH - 2, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db SCROLLINGMENU_ENABLE_START | SCROLLINGMENU_ENABLE_FUNCTION3 | SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT
	db 4, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL
	dba MeritsList
	dba Merits_PlaceName
	dba NULL
	dba Merits_UpdateDescription

Merits_InitScreen:
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call LoadStandardFont
	call LoadFontsExtra
	ld de, MeritsGFX
	ld hl, vTiles2 tile MERIT_BOX_TILE
	lb bc, BANK(MeritsGFX), NUM_MERIT_TILES
	call Get2bpp
	; Fill attrmap with PAL_BG_TEXT
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, PAL_BG_TEXT
	call ByteFill
	; Draw bottom description box
	hlcoord 0, TEXTBOX_Y
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	call Merits_DrawTopBar
	call Merits_DrawProgress
	ld hl, .Palettes
	ld de, wBGPals1 palette PAL_MERIT_BAR
	ld bc, 3 palettes
	call FarCopyColorWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call EnableLCD
	call WaitBGMap2
	jmp SetDefaultBGPAndOBP

.Palettes:
	; PAL_MERIT_BAR: dark slate bg, crisp white ink
	RGB 04, 06, 10
	RGB 31, 25, 04
	RGB 18, 20, 24
	RGB 31, 31, 31
	; PAL_MERIT_EARNED: white bg, emerald green ink
	RGB 31, 31, 31
	RGB 22, 29, 22
	RGB 08, 22, 10
	RGB 02, 17, 06
	; PAL_MERIT_LOCKED: white bg, muted gray ink
	RGB 31, 31, 31
	RGB 24, 24, 24
	RGB 18, 18, 18
	RGB 14, 14, 14

Merits_DrawTopBar:
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, PAL_MERIT_BAR
	call ByteFill
	hlcoord 1, 0
	ld de, .TitleString
	call PlaceString
	; Earned / total counter
	call Merits_CountEarned
	hlcoord 14, 0
	call Quests_PlaceDecimal
	ld a, "/"
	ld [hli], a
	ld a, NUM_MERITS
	jmp Quests_PlaceDecimal

.TitleString:
	db "MERITS@"

Merits_DrawProgress:
; "[############]100%" on row MERIT_BAR_Y: whole tiles filled per earned share.
	hlcoord 1, MERIT_BAR_Y, wAttrmap
	ld bc, SCREEN_WIDTH - 2
	ld a, PAL_MERIT_EARNED
	call ByteFill
	call Merits_CountEarned
	ld b, a
	push bc
	ld a, MERIT_BAR_WIDTH
	call Merits_ScaleEarned
	ld c, a ; filled tiles
	hlcoord 1, MERIT_BAR_Y
	ld a, MERIT_BAR_LEFT_TILE
	ld [hli], a
	ld b, MERIT_BAR_WIDTH
.bar_loop
	ld a, c
	and a
	ld a, MERIT_BAR_EMPTY_TILE
	jr z, .place_segment
	dec c
	ld a, MERIT_BAR_FULL_TILE
.place_segment
	ld [hli], a
	dec b
	jr nz, .bar_loop
	ld [hl], MERIT_BAR_RIGHT_TILE
	; right-aligned percentage ending at column 18
	pop bc
	ld a, 100
	call Merits_ScaleEarned
	hlcoord 15, MERIT_BAR_Y
	cp 100
	jr nc, .place_percent
	inc hl
	cp 10
	jr nc, .place_percent
	inc hl
.place_percent
	call Quests_PlaceDecimal
	ld [hl], "<%>"
	ret

Merits_ScaleEarned:
; Input: a = scale, b = earned count. Output: a = b * scale / NUM_MERITS
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand], a
	ldh [hMultiplicand + 1], a
	ld a, b
	ldh [hMultiplicand + 2], a
	call Multiply
	ld a, NUM_MERITS
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	ret

Merits_CountEarned:
; Output: a = number of earned merits
	ld b, 0 ; count
	ld c, 0 ; merit ID
.loop
	push bc
	ld a, c
	call Merits_IsEarned
	pop bc
	jr z, .next
	inc b
.next
	inc c
	ld a, c
	cp NUM_MERITS
	jr c, .loop
	ld a, b
	ret

Merits_PlaceName:
; ScrollingMenu Function1: de = tilemap position (col 2, row 4 + 2*i).
; Checkbox (or green tick once earned), a space, then the name.
	push de
	ld a, [wMenuSelection]
	call Merits_IsEarned
	ld a, MERIT_BOX_TILE
	jr z, .got_box
	ld a, MERIT_TICK_TILE
.got_box
	pop hl
	push hl
	ld [hli], a
	inc hl
	push hl
	ld a, [wMenuSelection]
	call Merits_GetEntry
	inc hl ; skip earn_event -> name (dba)
	inc hl
	call Quests_ReadFarPointer
	pop hl
	call FarPlaceString
	ld a, [wMenuSelection]
	call Merits_IsEarned
	ld a, PAL_BG_TEXT
	jr z, .got_pal
	ld a, PAL_MERIT_EARNED
.got_pal
	pop hl
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld bc, 16
	jmp ByteFill

Merits_UpdateDescription:
; ScrollingMenu Function3: updates the bottom description box and flushes attrmap.
	hlcoord 0, TEXTBOX_Y
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wMenuSelection]
	cp -1
	jr z, .cancel
	call Merits_GetEntry
	ld bc, 5 ; skip earn_event (2), name (3) -> desc (dba)
	add hl, bc
	call Quests_ReadFarPointer
	hlcoord 1, TEXTBOX_Y + 1
	call FarPlaceString
	ld a, [wMenuSelection]
	call Merits_IsEarned
	ld de, .LockedString
	ld a, PAL_MERIT_LOCKED
	jr z, .place_status
	ld de, .EarnedString
	ld a, PAL_MERIT_EARNED
.place_status
	push de
	call .FillStatusPal
	pop de
	hlcoord 1, TEXTBOX_Y + 4
	call PlaceString
	jmp WaitBGMap2

.cancel
	ld a, PAL_BG_TEXT
	call .FillStatusPal
	hlcoord 1, TEXTBOX_Y + 1
	ld de, .CancelDesc
	call PlaceString
	jmp WaitBGMap2

.FillStatusPal:
	hlcoord 1, TEXTBOX_Y + 4, wAttrmap
	ld bc, SCREEN_WIDTH - 2
	jmp ByteFill

.EarnedString:
	db "EARNED!@"
.LockedString:
	db "Not yet earned.@"
.CancelDesc:
	db "Close Merits.@"

Merits_GetEntry:
; Input: a = merit ID; output: hl = MeritTable entry; preserves de
	ld l, a
	ld h, 0
	add hl, hl ; * 2
	add hl, hl ; * 4
	add hl, hl ; * 8
	assert MERIT_ENTRY_SIZE == 8
	ld bc, MeritTable
	add hl, bc
	ret

Merits_IsEarned::
; Input: a = merit ID; output: nz if earned, z if not
	call Merits_GetEntry
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ret

OnMeritEventFlagSet::
; Called from OnQuestEventFlagSet when event flag de transitions 0 -> 1 and
; no quest claimed it. If de is a merit's earn_event, queue the overworld
; toast (wQuestNotifyID = $ff - merit ID).
	ld c, 0 ; merit ID
.loop
	push bc
	ld a, c
	call Merits_GetEntry
	pop bc
	ld a, [hli]
	cp e
	jr nz, .next
	ld a, [hl]
	cp d
	jr nz, .next
	ld a, c
	cpl ; $ff - ID
	ld [wQuestNotifyID], a
	ret

.next
	inc c
	ld a, c
	cp NUM_MERITS
	jr c, .loop
	ret

Merits_CopyNameToBuffer::
; Input: e = merit ID. Copies its name string into wStringBuffer1.
	ld a, e
	call Merits_GetEntry
	inc hl ; skip earn_event -> name (dba)
	inc hl
	jmp Quests_CopyFarStringToBuffer

MeritsGFX:
INCBIN "gfx/merits/merits.2bpp"
	assert @ - MeritsGFX == NUM_MERIT_TILES tiles
