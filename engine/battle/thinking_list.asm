; The move list, opened while the trainer AI thinks.
;
; Before the AI starts, PrepareThinkingMoveList works out everything the list
; shows, for every move, and keeps it in WRAM bank 2 (wMoveListIconTiles...).
; While the AI thinks, VBlank (MoveListThinkingJoypad) only copies from there:
; the AI has the battle structs, the math HRAM and the name buffers. When the AI
; is done, MoveListThinkingDone hands the list over to MoveSelectionScreen.

MACRO send_tilemap_rows
; Send \2 rows of \3 tiles (an even number) of wTilemap, from row \1 on.
; h = the BG map's first page. Clobbers sp: hSPBuffer holds it.
if HIGH((\1) * BG_MAP_WIDTH)
	inc h
endc
	ld l, LOW((\1) * BG_MAP_WIDTH)
	ld sp, wTilemap + (\1) * SCREEN_WIDTH
	ld bc, BG_MAP_WIDTH - (\3)
	ld a, \2
.row\@
rept (\3) / 2
	pop de
	ld [hl], e
	inc l
	ld [hl], d
	inc l
endr
if (\3) < SCREEN_WIDTH
	add sp, SCREEN_WIDTH - (\3)
endc
	add hl, bc
	dec a
	jr nz, .row\@
ENDM

MACRO move_list_saved
; address, length
	dw \1
	db \2
	DEF MOVE_LIST_SAVED_TOTAL += \2
ENDM

PrepareThinkingMoveList::
; No list, so Fight waits for the AI, if MoveSelectionScreen wouldn't just open
; one: Encore, Struggle.
	xor a
	ld [wBattleMenuList], a
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	ret nz
	ld a, [wSwappingMove]
	and a
	ret nz

	; any PP left in a move that isn't disabled? (CheckPlayerHasUsableMoves)
	ld a, [wPlayerDisableCount]
	swap a
	and $f
	ld b, a
	ld hl, wBattleMonPP
	lb de, NUM_MOVES, 0
.pp
	ld a, [hli]
	dec b
	jr z, .next_pp
	or e
	ld e, a
.next_pp
	dec d
	jr nz, .pp
	ld a, e
	and PP_MASK
	ret z

	ld hl, wBattleMonMoves
	ld c, 0
.count
	ld a, [hli]
	and a
	jr z, .counted
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .count
.counted
	ld a, [wCurMoveNum]
	cp c
	ret nc
	ld b, a

	ldh a, [rSVBK]
	push af
	ld a, BANK(wMoveListCount)
	ldh [rSVBK], a
	ld a, c
	ld [wMoveListCount], a
	ld a, b
	ld [wMoveListCursor], a
	pop af
	ldh [rSVBK], a

	xor a
	ldh [hBGMapMode], a
	ld hl, MoveListSave
	call MoveListForSaved
	; the names, as ListMoves places them: "-" for no move
	hlcoord 5, 13
	lb bc, NUM_MOVES, MOVE_LIST_NAME_WIDTH
	call ClearBox
	ld a, "-"
	ldcoord_a 6, 13
	ldcoord_a 6, 14
	ldcoord_a 6, 15
	ldcoord_a 6, 16
	call MoveListPrepareScreen
	ld c, 0
.move
	push bc
	call MoveListPrepareMove
	pop bc
	inc c
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wMoveListCount)
	ldh [rSVBK], a
	ld a, [wMoveListCount]
	ld d, a
	ld a, b
	ldh [rSVBK], a
	ld a, c
	cp d
	jr c, .move
	call MoveListKeepNames

	ld hl, MoveListRestore
	call MoveListForSaved
	call LoadTempTilemapToTilemap
	ld a, 1 << MOVE_LIST_READY_F
	ld [wBattleMenuList], a
	ret

MoveListForSaved:
; Call hl for each entry of .Saved: de = its address, bc = its copy, a = its length.
	ld bc, wMoveListSaved
	push hl
	ld hl, .Saved
.loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .done
	ld a, [hli]
	push hl
	ld hl, sp + 2
	push de
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld h, d
	ld l, e
	pop de
	call _hl_
	pop hl
	jr .loop
.done
	pop hl
	ret

.Saved:
DEF MOVE_LIST_SAVED_TOTAL = 0
	move_list_saved wPlayerMoveStruct, MOVE_LENGTH
	move_list_saved wCurPlayerMove, 1
	move_list_saved wMonType, 1
	move_list_saved wCurSpecies, 1
	move_list_saved wNamedObjectType, 1
	move_list_saved wCurMove, 1
	move_list_saved wCurPartyMon, 1
	move_list_saved wMenuCursorY, 1
	move_list_saved wStringBuffer1, STRING_BUFFER_LENGTH
	move_list_saved wStringBuffer2, STRING_BUFFER_LENGTH
	move_list_saved wBuffer1, 1
	move_list_saved wTypeMatchup, 2
	move_list_saved hBattleTurn, 1
	dw 0
	assert MOVE_LIST_SAVED_TOTAL <= MOVE_LIST_SAVED_SIZE

MoveListSave:
; Copy a bytes from de to bc (the list's WRAM bank).
	ld h, a
.loop
	ld a, [de]
	inc de
	ld l, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMoveListSaved)
	ldh [rSVBK], a
	ld a, l
	ld [bc], a
	pop af
	ldh [rSVBK], a
	inc bc
	dec h
	jr nz, .loop
	ret

MoveListRestore:
; Copy a bytes from bc (the list's WRAM bank) to de.
	ld h, a
.loop
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMoveListSaved)
	ldh [rSVBK], a
	ld a, [bc]
	ld l, a
	pop af
	ldh [rSVBK], a
	ld a, l
	ld [de], a
	inc de
	inc bc
	dec h
	jr nz, .loop
	ret

MoveListKeepNames:
; MoveListPrepareMove has written them in wTilemap.
	hlcoord 5, 13
	ld de, wMoveListNames
	lb bc, NUM_MOVES, MOVE_LIST_NAME_WIDTH
	; fallthrough

MoveListKeepBox:
; Copy b rows of c tiles from hl (in wTilemap) to de (the list's WRAM bank).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMoveListInfo)
	ldh [rSVBK], a
.row
	push bc
	push hl
.tile
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .tile
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .row
	pop af
	ldh [rSVBK], a
	ret

MoveListPrepareScreen:
; What is the same for every move: the weather, the info box's attributes, and
; the contact icon (its OBJ tile is free in battle).
	newfarcall GetBattleTintIndex
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMoveListTint)
	ldh [rSVBK], a
	ld a, c
	ld [wMoveListTint], a
	newfarcall GetWeatherImageGFX
	ld a, $ff
	jr nz, .got_weather
	ld a, b
.got_weather
	ld [wMoveListWeatherPal], a
	jr nz, .no_weather
	ld h, d
	ld l, e
	ld de, wMoveListWeatherTiles
	ld bc, 4 tiles
	ld a, BANK(WeatherImages)
	call FarCopyBytes
.no_weather
	pop af
	ldh [rSVBK], a

	ld a, BANK(vTiles3)
	ldh [rVBK], a
	ld hl, vTiles3 tile CONTACT_ICON_OBJ_TILE
	ld de, ContactIconGFX
	lb bc, BANK(ContactIconGFX), 1
	call Get2bppViaHDMA
	xor a
	ldh [rVBK], a
	ret

MoveListPrepareMove:
; c = move slot: the inside of its info box, its name and its icons.
	push bc
	ld a, c
	inc a
	ld [wMenuCursorY], a
	hlcoord 1, 8
	lb bc, 4, MOVE_LIST_INFO_WIDTH
	call ClearBox
	farcall _MoveInfoBox.contents
	pop bc
	push bc
	ld a, c
	ld hl, wMoveListInfo
	ld bc, MOVE_LIST_INFO_SIZE
	call AddNTimes
	ld d, h
	ld e, l
	hlcoord 1, 8
	lb bc, 4, MOVE_LIST_INFO_WIDTH
	call MoveListKeepBox
	pop bc

	; UpdateMoveData left the name in wStringBuffer2, but not for "Disabled!",
	; which has no icons either
	ld a, [wPlayerDisableCount]
	swap a
	and $f
	dec a
	cp c
	ld de, wStringBuffer2
	jr nz, .got_name
	push bc
	ld b, 0
	ld hl, wBattleMonMoves
	add hl, bc
	ld a, [hl]
	ld [wNamedObjectIndex], a
	call GetMoveName ; de = wStringBuffer1
	pop bc
	call .Name
	ld d, 0
	jr .got_icons

.got_name
	call .Name

	push bc
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	ld b, a
	push bc
	newfarcall GetMoveIconIndices ; c = type, e = category
	ld b, e
	pop de ; d = move, e = slot
	push de
	push bc
	call .Palette
	pop bc
	pop de
	push de
	call .Tiles
	pop bc
	newfarcall MoveIcons_IsContact ; b = move
	pop bc
	ld d, 1 << MOVE_LIST_ICONS_F
	jr nc, .got_icons
	set MOVE_LIST_CONTACT_F, d
.got_icons
	ld b, 0
	ld hl, wMoveListIcons
	add hl, bc
	ldh a, [rSVBK]
	ld e, a
	ld a, BANK(wMoveListIcons)
	ldh [rSVBK], a
	ld [hl], d
	ld a, e
	ldh [rSVBK], a
	ret

.Name:
; de = the name, c = slot
	push bc
	ld a, c
	hlcoord 6, 13
	ld bc, SCREEN_WIDTH
	call AddNTimes
	call PlaceString
	pop bc
	ret

.Palette:
; b = category, c = type, e = slot. (wMoveIconSavedPalette is only in use while
; the Battle Plaza's move menus are open.)
	push de
	ld e, b
	ld hl, wMoveIconSavedPalette
	newfarcall LoadMoveIconPalette
	pop de
	ld a, e
	add a
	add a
	add a ; * 1 palettes
	ld e, a
	ld d, 0
	ld hl, wMoveListIconPals
	add hl, de
	ld de, wMoveIconSavedPalette
	ldh a, [rSVBK]
	push af
	ld c, 1 palettes
.color
	ld a, BANK(wMoveIconSavedPalette)
	ldh [rSVBK], a
	ld a, [de]
	inc de
	ld b, a
	ld a, BANK(wMoveListIconPals)
	ldh [rSVBK], a
	ld a, b
	ld [hli], a
	dec c
	jr nz, .color
	pop af
	ldh [rSVBK], a
	ret

.Tiles:
; b = category, c = type, e = slot
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMoveListIconTiles)
	ldh [rSVBK], a
	push bc
	ld a, e
	ld hl, wMoveListIconTiles
	ld bc, MOVE_ICON_TILES tiles
	call AddNTimes
	pop bc
	push hl
	push bc
	ld e, b
	newfarcall GetCategoryIconGFX
	ld a, d
	ld b, e
	pop de ; e = type
	pop hl
	push de
	ld d, h
	ld e, l
	ld h, a
	ld l, b
	ld bc, 2 tiles
	ld a, BANK(MoveCategoryIconGFX)
	call FarCopyBytes ; leaves de after them
	pop bc
	push de
	newfarcall GetTypeIconGFX
	ld h, d
	ld l, e
	pop de
	ld bc, 4 * LEN_1BPP_TILE
	ld a, BANK(MoveTypeIconGFX)
	call FarCopyBytesDouble_DoubleBankSwitch
	pop af
	ldh [rSVBK], a
	ret

MoveListThinkingDone::
; (interrupts off) The AI is done: take the list back from VBlank. What isn't
; sent yet, MoveSelectionScreen sends. It takes the cursor (from 1) from
; wBattleMenuList: wCurMoveNum stays as it is until a move is chosen.
	xor a
	ld [wBattleMenuThinking], a
	ldh [hBGMapMode], a
	call GetJoypad ; (VBlank has handled these)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMoveListCursor)
	ldh [rSVBK], a
	ld a, [wMoveListCursor]
	ld b, a
	pop af
	ldh [rSVBK], a
	ei
	ld hl, wBattleMenuList
	inc b
	bit MOVE_LIST_DRAWN_F, [hl]
	ld [hl], b
	jmp z, ClearSprites
	ret

MoveListThinkingJoypad::
; (VBlank, while the AI thinks: nothing here may touch what the AI uses, and
; the AI never reads any of it) Open the prepared list and move its cursor.
; Another button is kept for MoveSelectionScreen, and the cursor stays.
; Tiles are drawn in wTilemap in one frame, and sent in the next one, right
; after the sprites that go with them.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMoveListCursor)
	ldh [rSVBK], a
	ld hl, wBattleMenuList
	bit MOVE_LIST_DRAWN_F, [hl]
	jr nz, .send
	call MoveListOpen
	jr .joypad

.send
	; only with most of VBlank left; else in the next frame
	ldh a, [rLY]
	sub LY_VBLANK
	cp 3
	jr nc, .joypad
	bit MOVE_LIST_ATTRS_F, [hl]
	jr z, .no_attrs
	res MOVE_LIST_ATTRS_F, [hl]
	call MoveListSendAttrs
	jr .joypad
.no_attrs
	bit MOVE_LIST_SEND_F, [hl]
	jr z, .joypad
	res MOVE_LIST_SEND_F, [hl]
	call MoveListSend

.joypad
	ld a, [wBattleMenuPress]
	and a
	jr nz, .done
	ld hl, wMoveListCursor
	ldh a, [hJoypadPressed]
	bit D_UP_F, a
	jr nz, .up
	bit D_DOWN_F, a
	jr nz, .down
	and BUTTONS
	jr z, .done
	ld [wBattleMenuPress], a
	cp A_BUTTON
	jr nz, .done
	; (show that the choice was taken)
	call MoveListCursorTile
	ld [hl], "▷"
	ld hl, wBattleMenuList
	set MOVE_LIST_SEND_F, [hl]
	jr .done

.up
	ld a, [hl]
	and a
	jr nz, .got_up
	ld a, [wMoveListCount]
.got_up
	dec a
	jr .move

.down
	ld a, [wMoveListCount]
	ld b, a
	ld a, [hl]
	inc a
	cp b
	jr c, .move
	xor a
.move
	ld b, a
	push bc
	call MoveListCursorTile
	ld [hl], " "
	pop bc
	ld a, b
	ld [wMoveListCursor], a
	call MoveListDrawMove
.done
	pop af
	ldh [rSVBK], a
	ret

MoveListCursorTile:
; hl = the cursor's place in wTilemap
	ld a, [wMoveListCursor]
	hlcoord 5, 13
	ld bc, SCREEN_WIDTH
	jmp AddNTimes

MoveListOpen:
	xor a
	ldh [hBGMapMode], a
	ld a, 1 << MOVE_LIST_READY_F | 1 << MOVE_LIST_DRAWN_F | 1 << MOVE_LIST_FULL_F
	ld [wBattleMenuList], a
	ld a, [wMoveListTint]
	and a
	jr z, .no_attrs
	ld hl, wBattleMenuList
	set MOVE_LIST_ATTRS_F, [hl]
.no_attrs
	call ClearSprites
	call .Weather
	hlcoord 4, 12
	lb bc, NUM_MOVES, MOVE_LIST_NAME_WIDTH
	call TextboxBorder
	ld de, wMoveListNames
	hlcoord 5, 13
	lb bc, NUM_MOVES, MOVE_LIST_NAME_WIDTH
	call MoveListPutBox
	ld a, [wTextboxFlags]
	bit DAMAGE_INFO_F, a
	hlcoord 0, 8
	lb bc, 3, MOVE_LIST_INFO_WIDTH
	jr z, .got_box
	hlcoord 0, 7
	inc b
.got_box
	call TextboxBorder
	jr MoveListDrawMove

.Weather:
; (as GetWeatherImage)
	ld a, [wMoveListWeatherPal]
	cp $ff
	ret z
	ld c, a
	ld hl, wShadowOAMSprite00
	ld de, .WeatherSprites
.sprite
	ld a, [de]
	inc de
	ld [hli], a
	ld a, [de]
	inc de
	ld [hli], a
	ld a, [de]
	inc de
	ld [hli], a
	ld [hl], c
	inc hl
	and a ; tile 0 is the last one
	jr nz, .sprite
	ret

.WeatherSprites: ; y, x, tile
	db $88, $1c, 3
	db $88, $14, 2
	db $80, $1c, 1
	db $80, $14, 0

MoveListDrawMove:
; The cursor, info box and icons of the move under the cursor.
	call MoveListCursorTile
	ld [hl], "▶"

	ld a, [wMoveListCursor]
	ld hl, wMoveListInfo
	ld bc, MOVE_LIST_INFO_SIZE
	call AddNTimes
	ld d, h
	ld e, l
	hlcoord 1, 8
	lb bc, 4, MOVE_LIST_INFO_WIDTH
	ld a, [wTextboxFlags]
	bit DAMAGE_INFO_F, a
	jr nz, .got_rows
	ld a, e
	add MOVE_LIST_INFO_WIDTH
	ld e, a
	adc d
	sub e
	ld d, a
	hlcoord 1, 9
	dec b
.got_rows
	call MoveListPutBox

	call MoveListIconFlags
	ld d, a
	ld hl, wShadowOAMSprite00 + MOVE_ICON_FIRST_OAM * OBJ_SIZE
	lb bc, (BATTLE_MOVE_ICON_X + 1) * TILE_WIDTH, MOVE_ICON_OBJ_TILE
.icon
	bit MOVE_LIST_ICONS_F, d
	call .Sprite
	ld a, c
	cp MOVE_ICON_OBJ_TILE + MOVE_ICON_TILES
	jr nz, .icon
	ld hl, wShadowOAMSprite00 + CONTACT_ICON_OAM * OBJ_SIZE
	lb bc, (BATTLE_CONTACT_ICON_X + 1) * TILE_WIDTH, CONTACT_ICON_OBJ_TILE
	bit MOVE_LIST_CONTACT_F, d
	call .Sprite

	ld hl, wBattleMenuList
	set MOVE_LIST_SEND_F, [hl]
	ret

.Sprite:
; Tile c at x = b, hidden if z.
	ld a, 0
	jr z, .got_y
	ld a, (BATTLE_MOVE_ICON_Y + 2) * TILE_WIDTH
.got_y
	ld [hli], a
	ld a, b
	ld [hli], a
	add TILE_WIDTH
	ld b, a
	ld a, c
	ld [hli], a
	inc c
	ld a, PAL_BATTLE_OB_GRAY | VRAM_BANK_1
	ld [hli], a
	ret

MoveListIconFlags:
	ld a, [wMoveListCursor]
	ld c, a
	ld b, 0
	ld hl, wMoveListIcons
	add hl, bc
	ld a, [hl]
	ret

MoveListPutBox:
; Copy b rows of c tiles from de to hl (in wTilemap).
.row
	push bc
	push hl
.tile
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .tile
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .row
	ret

MoveListSendAttrs:
; The info box gets the textbox palette, not the HUD's (SetBattleMoveBoxPal).
	ld a, 1
	ldh [rVBK], a
	ldh a, [hBGMapAddress + 1]
	ld h, a
	ld a, [wTextboxFlags]
	bit DAMAGE_INFO_F, a
	ld c, 5
	ld l, LOW(8 * BG_MAP_WIDTH)
	jr z, .got_box
	inc c
	ld l, LOW(7 * BG_MAP_WIDTH)
	jr .got_page
.got_box
	inc h ; row 8 is $100 tiles in
.got_page
	ld de, BG_MAP_WIDTH - (MOVE_LIST_INFO_WIDTH + 2)
	ld a, PAL_BATTLE_BG_TEXT
.row
rept MOVE_LIST_INFO_WIDTH + 2
	ld [hli], a
endr
	add hl, de
	ld a, PAL_BATTLE_BG_TEXT
	dec c
	jr nz, .row
	xor a
	ldh [rVBK], a
	ret

MoveListSend:
; Send the move's icons and what changed in wTilemap, all in this VBlank: about
; 1200 cycles for the whole list, half that for another move.
	ld a, [wBattleMenuList]
	bit MOVE_LIST_FULL_F, a
	jr z, .no_weather
	ld c, LOW(rHDMA1)
	ld a, HIGH(wMoveListWeatherTiles)
	ldh [c], a
	inc c
	ld a, LOW(wMoveListWeatherTiles)
	ldh [c], a
	inc c
	ld a, HIGH(vTiles0)
	ldh [c], a
	inc c
	xor a ; LOW(vTiles0)
	ldh [c], a
	inc c
	ld a, 4 - 1
	ldh [c], a
.no_weather

	call MoveListIconFlags
	bit MOVE_LIST_ICONS_F, a
	jr z, .no_icons
	ld a, [wMoveListCursor]
	ld hl, wMoveListIconTiles
	ld bc, MOVE_ICON_TILES tiles
	call AddNTimes
	ld a, BANK(vTiles3)
	ldh [rVBK], a
	ld c, LOW(rHDMA1)
	ld a, h
	ldh [c], a
	inc c
	ld a, l
	ldh [c], a
	inc c
	ld a, HIGH(vTiles3 tile MOVE_ICON_OBJ_TILE)
	ldh [c], a
	inc c
	ld a, LOW(vTiles3 tile MOVE_ICON_OBJ_TILE)
	ldh [c], a
	inc c
	ld a, MOVE_ICON_TILES - 1
	ldh [c], a
	xor a
	ldh [rVBK], a

	ld a, [wMoveListCursor]
	add a
	add a
	add a ; * 1 palettes
	ld c, a
	ld b, 0
	ld hl, wMoveListIconPals
	add hl, bc
	ld a, 1 << rOBPI_AUTO_INCREMENT | PAL_BATTLE_OB_GRAY palettes
	ldh [rOBPI], a
	ld c, LOW(rOBPD)
rept 1 palettes
	ld a, [hli]
	ldh [c], a
endr

.no_icons
	ld [hSPBuffer], sp
	ldh a, [hBGMapAddress + 1]
	ld h, a
	ld a, [wBattleMenuList]
	bit MOVE_LIST_FULL_F, a
	jr nz, .full
	; the inside of the info box, and the cursor's column
	send_tilemap_rows 8, 4, 10
	ld l, LOW(13 * BG_MAP_WIDTH + 4)
	ld sp, wTilemap + 13 * SCREEN_WIDTH + 4
	ld c, BG_MAP_WIDTH - 1
	ld a, NUM_MOVES
.cursor
	pop de
	ld [hl], e
	inc l
	ld [hl], d
	add sp, SCREEN_WIDTH - 2
	add hl, bc
	dec a
	jr nz, .cursor
	jr .sent

.full
	res MOVE_LIST_FULL_F, a
	ld [wBattleMenuList], a
	; the info box, then the list
	send_tilemap_rows 7, 5, 12
	ldh a, [hBGMapAddress + 1]
	ld h, a
	send_tilemap_rows 12, 6, SCREEN_WIDTH
.sent
	ldh a, [hSPBuffer]
	ld l, a
	ldh a, [hSPBuffer + 1]
	ld h, a
	ld sp, hl
	ret
