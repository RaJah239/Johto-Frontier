AssignRegisteredItem:
; Register [wCurItem] to slot e (0-3: Up, Right, Down, Left). The item already
; there moves to [wCurItem]'s old slot, or is unregistered if it had none.
; Choosing [wCurItem]'s own slot unregisters it instead: returns carry.
	ld a, e
	call GetRegisteredItemSlotAddress
	push hl
	ld a, [wCurItem]
	ld c, a
	call FindRegisteredItemSlot ; hl = its current slot
	pop de ; de = chosen slot
	jr nc, .store
	ld a, l
	cp e
	jr nz, .swap
	ld a, h
	cp d
	jr z, .remove
.swap
	ld a, [de]
	ld [hl], a
.store
	ld a, c
	ld [de], a
	and a
	ret

.remove
	xor a
	ld [hl], a
	scf
	ret

PackRegisterItemWheel:
; The Pack's SEL option: register [wCurItem] to the direction picked on the
; Select wheel (see AssignRegisteredItem), then put the Pack back behind a
; white screen. Returns carry if B was pressed, else z if registered, nz if
; unregistered.
	call LoadTilemapToTempTilemap
	call ChooseRegisteredItemSlot
	push de
	push af
	call ClearBGPalettes
	call LoadTempTilemapToTilemap
	call CopyTilemapAtOnce
	farcall TMHM_MoveIcons_Init ; the wheel used its badge tiles in VRAM bank 1
	farcall Pack_InitColors
	farcall LoadPackItemIconPalette ; the layout reset its palette
	pop af
	pop de
	ret c
	call AssignRegisteredItem
	sbc a ; carry (unregistered) -> nz
	and a
	ret

ChooseRegisteredItemSlot:
; Show the Select wheel over the Pack and pick the direction to register
; [wCurItem] to. Returns e = slot (0-3), or carry if B was pressed.
	ld a, [wCurItem] ; the wheel's TM/HM icons overwrite it
	push af
	call ValidateRegisteredItems
	xor a
	ldh [hBGMapMode], a
	call SelectWheel_DimOverworld
	call SelectWheel_LoadGFX
	; Clear the Pack's description box (rows 12-14 show around the Down slot):
	; the Pack's background left of the list, blank below it.
	hlcoord 0, 12
	ld bc, 3 * SCREEN_WIDTH
	ld a, " "
	call ByteFill
	hlcoord 0, 12
	lb bc, 3, 5
	ld a, $24 ; see ReInitBG_PackPocket
	call FillBoxWithByte
	call SelectWheel_DrawAllSlots
	hlcoord 0, 15
	lb bc, 1, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 0, 15, wAttrmap
	lb bc, 3, SCREEN_WIDTH
	ld a, PAL_BG_TEXT
	call FillBoxWithByte
	hlcoord 1, 16
	ld de, .PromptText
	call PlaceString
	call CopyTilemapAtOnce
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	pop af
	ld [wCurItem], a
	call DelayFrame
	call ClearJoypad
.loop
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	ld c, a
	bit B_BUTTON_F, c
	jr nz, .cancel
	call SelectWheel_GetPressedSlot
	jr c, .loop
	ret

.cancel
	call MenuClickSound
	scf
	ret

.PromptText:
	db "Which direction?@"

DEF SELECT_WHEEL_ICON_TILE      EQU $80 ; 36 tiles in vTiles4 ($80-$a3), 9 per slot
DEF SELECT_WHEEL_GFX_TILE       EQU $a4 ; 9 tiles in vTiles4 ($a4-$ac)
	const_def SELECT_WHEEL_GFX_TILE
	const SELECT_WHEEL_BORDER_TL
	const SELECT_WHEEL_BORDER_T
	const SELECT_WHEEL_BORDER_L
	const SELECT_WHEEL_BORDER_T_ARROW
	const SELECT_WHEEL_BORDER_L_ARROW
	const SELECT_WHEEL_BLANK_TILE
	const SELECT_WHEEL_SELECT_1 ; SELECT button icon, 3 tiles
	const SELECT_WHEEL_SELECT_2
	const SELECT_WHEEL_SELECT_3
DEF SELECT_WHEEL_NUM_GFX_TILES EQU const_value - SELECT_WHEEL_GFX_TILE

; SelectWheel_InputLoop results with carry set (stored in wScriptVar)
DEF SELECT_WHEEL_CANCEL   EQU 1
DEF SELECT_WHEEL_POKEGEAR EQU 2

DEF SELECT_WHEEL_BOX_ATTR       EQU VRAM_BANK_1 | PAL_BG_TEXT

SelectRegisteredItem:
	call ValidateRegisteredItems
	jr c, .no_registered
	ld a, [wStringBuffer2]
	cp 1
	jr z, .single_item
	call ReanchorMap
	ldh a, [hMapAnims]
	push af
	xor a
	ldh [hBGMapMode], a
	ldh [hMapAnims], a
	call SelectWheel_DimOverworld
	call SelectWheel_LoadGFX
	call SelectWheel_DrawAllSlots
	call SelectWheel_HasPokegear
	call nz, SelectWheel_DrawPokegearHint
	call SelectWheel_HideOtherSprites
	call CopyTilemapAtOnce
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame
	call ClearJoypad
	call SelectWheel_InputLoop
	pop de ; d = saved hMapAnims
	push af ; save carry & selected item id
	jr nc, .restore
	cp SELECT_WHEEL_POKEGEAR
	jr nz, .restore
	; Fade the wheel itself out, so the overworld is restored behind a white
	; screen instead of flashing up before the Pokégear's fade.
	push de
	farcall FadeOutPalettes
	pop de
.restore
	ld a, d
	ldh [hMapAnims], a
	call SelectWheel_RestorePalettes
	call CloseText
	pop af
	jr c, .canceled
	call RegisteredItemIsInBag
	jr nc, .no_registered
	xor a
	ld [wScriptVar], a
	and a
	ret

.single_item
; Use the only registered item, whichever direction it is on.
	ld hl, wStringBuffer2 + 1
.find_single
	ld a, [hli]
	and a
	jr z, .find_single
	call RegisteredItemIsInBag
	jr nc, .no_registered
	xor a
	ld [wScriptVar], a
	ret

.canceled
	ld [wScriptVar], a ; SELECT_WHEEL_CANCEL or SELECT_WHEEL_POKEGEAR
	scf
	ret

.no_registered
	xor a
	ld [wScriptVar], a
	scf
	ret

SelectWheel_DimOverworld:
; Remap every overworld BG tile to palette 0 (keeping VRAM bank, flips, priority)
; and load a dimmed slate ramp into wBGPals2 palette 0, leaving wBGPals1 intact.
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
.attr_loop
	ld a, [hl]
	and ~PALETTE_MASK
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .attr_loop

	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	ld hl, .DimmedPal
	ld de, wBGPals2 palette 0
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

.DimmedPal:
	RGB 14, 14, 16
	RGB 10, 10, 12
	RGB 06, 06, 08
	RGB 02, 02, 03

SelectWheel_HideOtherSprites:
; Hide non-player OAM sprites (followers/NPCs) so they never cover the 4 boxes.
; CloseText calls SafeUpdateSprites to restore them on exit.
	ld hl, wShadowOAM
	ld b, NUM_SPRITE_OAM_STRUCTS
.loop
	ld a, [hli] ; y
	cp 72
	jr c, .hide
	cp 92
	jr nc, .hide
	ld a, [hl] ; x
	cp 68
	jr c, .hide
	cp 88
	jr c, .next
.hide
	dec hl
	xor a
	ld [hli], a ; y = 0 (off-screen)
.next
	inc hl
	inc hl
	inc hl
	dec b
	jr nz, .loop
	ret

SelectWheel_RestorePalettes:
; Restore wBGPals2 from untouched wBGPals1.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

SelectWheel_LoadGFX:
	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles4)
	ldh [rVBK], a
	ld hl, vTiles4 tile (SELECT_WHEEL_GFX_TILE - $80)
	ld de, SelectWheelGFX
	lb bc, BANK(SelectWheelGFX), SELECT_WHEEL_NUM_GFX_TILES
	call SafeHDMATransfer
	pop af
	ldh [rVBK], a
	ret

SelectWheel_HasPokegear:
; Return nz if the player has the Pokégear.
	ld de, ENGINE_POKEGEAR
	ld b, CHECK_FLAG
	farcall EngineFlagAction
	ld a, c
	and a
	ret

SelectWheel_DrawPokegearHint:
; Textbox on rows 15-17 below the wheel: "[SELECT]▶#Gear".
; ReanchorMap already loaded the standard font and frame.
	hlcoord 0, 15
	lb bc, 1, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 1, 16
	ld a, SELECT_WHEEL_SELECT_1
	ld b, SELECT_WHEEL_BOX_ATTR
	call SelectWheel_DrawBoxFrame.put
	inc a ; SELECT_WHEEL_SELECT_2
	call SelectWheel_DrawBoxFrame.put
	inc a ; SELECT_WHEEL_SELECT_3
	call SelectWheel_DrawBoxFrame.put
	ld de, .HintText
	jmp PlaceString

.HintText:
	db "▶#Gear@"

SelectWheel_DrawAllSlots:
	ld e, 0
.loop
	push de
	call SelectWheel_DrawSlot
	pop de
	inc e
	ld a, e
	cp NUM_REGISTERED_ITEMS
	jr nz, .loop
	ret

SelectWheel_DrawSlot:
; e = slot index (0=Top, 1=Right, 2=Down, 3=Left)
	push de
	ld l, e
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl
	add hl, hl
	add hl, bc ; e * 5
	ld bc, SelectWheelSlotTable
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a ; bc = box top-left in wTilemap
	ld a, [hli]
	push af ; arrow offset
	ld a, [hli]
	ld d, a ; arrow tile
	ld e, [hl] ; arrow attr
	push de
	push bc
	ld h, b
	ld l, c
	call SelectWheel_DrawBoxFrame
	pop hl ; box top-left in wTilemap
	pop de ; d = arrow tile, e = arrow attr
	pop af ; arrow offset
	push hl
	ld c, a
	ld b, 0
	add hl, bc
	ld [hl], d
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld [hl], e
	pop hl ; box top-left in wTilemap
	ld bc, SCREEN_WIDTH + 1
	add hl, bc ; 3x3 interior top-left in wTilemap
	pop de ; e = slot index
	push hl
	ld hl, wStringBuffer2 + 1
	ld d, 0
	add hl, de
	ld a, [hl]
	pop hl
	and a
	jr z, .blank

	; Slot is occupied: load icon into vTiles4 & wBGPals2 palette (1 + e)
	push hl
	push de
	ld d, a ; d = item id, e = slot index (0..3)
	farcall LoadSelectWheelItemIcon
	pop de
	pop hl

	; Compute first tile = SELECT_WHEEL_ICON_TILE + e * 9
	ld a, e
	add a
	add a
	add a
	add e ; e * 9
	add SELECT_WHEEL_ICON_TILE
	ld c, a
	; Compute icon attr = (1 + e) | VRAM_BANK_1
	ld a, e
	inc a
	or VRAM_BANK_1
	ld b, a
	jr SelectWheel_FillInteriorIcon

.blank
	ld c, SELECT_WHEEL_BLANK_TILE
	ld b, SELECT_WHEEL_BOX_ATTR
	; fallthrough

SelectWheel_FillInteriorBlank:
; Fill 3x3 at hl (wTilemap) with tile c and attr b.
	ld d, 3
.row
	ld e, 3
.col
	ld [hl], c
	push hl
	push bc
	ld bc, wAttrmap - wTilemap
	add hl, bc
	pop bc
	ld [hl], b
	pop hl
	inc hl
	dec e
	jr nz, .col
	push bc
	ld bc, SCREEN_WIDTH - 3
	add hl, bc
	pop bc
	dec d
	jr nz, .row
	ret

SelectWheel_FillInteriorIcon:
; Fill 3x3 at hl (wTilemap) with tiles c, c+1, ..., c+8 and attr b.
	ld d, 3
.row
	ld e, 3
.col
	ld [hl], c
	inc c
	push hl
	push bc
	ld bc, wAttrmap - wTilemap
	add hl, bc
	pop bc
	ld [hl], b
	pop hl
	inc hl
	dec e
	jr nz, .col
	push bc
	ld bc, SCREEN_WIDTH - 3
	add hl, bc
	pop bc
	dec d
	jr nz, .row
	ret

SelectWheel_DrawBoxFrame:
; Draw 5x5 1px-bordered white box perimeter at hl (wTilemap) and matching wAttrmap.
	; Row 0: TL, T, T, T, TR
	ld a, SELECT_WHEEL_BORDER_TL
	ld b, SELECT_WHEEL_BOX_ATTR
	call .put
	ld a, SELECT_WHEEL_BORDER_T
	call .put
	call .put
	call .put
	ld a, SELECT_WHEEL_BORDER_TL
	ld b, SELECT_WHEEL_BOX_ATTR | X_FLIP
	call .put
	ld de, SCREEN_WIDTH - 5
	add hl, de

	; Rows 1..3: L, (skip 3), R
	ld c, 3
.side_loop
	ld a, SELECT_WHEEL_BORDER_L
	ld b, SELECT_WHEEL_BOX_ATTR
	call .put
	inc hl
	inc hl
	inc hl
	ld a, SELECT_WHEEL_BORDER_L
	ld b, SELECT_WHEEL_BOX_ATTR | X_FLIP
	call .put
	ld de, SCREEN_WIDTH - 5
	add hl, de
	dec c
	jr nz, .side_loop

	; Row 4: BL, B, B, B, BR
	ld a, SELECT_WHEEL_BORDER_TL
	ld b, SELECT_WHEEL_BOX_ATTR | Y_FLIP
	call .put
	ld a, SELECT_WHEEL_BORDER_T
	call .put
	call .put
	call .put
	ld a, SELECT_WHEEL_BORDER_TL
	ld b, SELECT_WHEEL_BOX_ATTR | X_FLIP | Y_FLIP
	; fallthrough

.put
; Write tile a at hl (wTilemap) and attr b at corresponding wAttrmap, then inc hl.
	ld [hl], a
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], b
	pop hl
	inc hl
	ret

SelectWheel_InputLoop:
; Instant-tap input:
;   Up/Right/Down/Left -> use slot 0/1/2/3 if occupied (SFX_WRONG if blank)
;   B                  -> cancel (carry set, a = SELECT_WHEEL_CANCEL)
;   Select             -> open the Pokégear (carry set, a = SELECT_WHEEL_POKEGEAR),
;                         or cancel if the player has no Pokégear
.loop
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	ld c, a
	bit B_BUTTON_F, c
	jr nz, .cancel
	bit SELECT_F, c
	jr nz, .select
	call SelectWheel_GetPressedSlot
	jr c, .loop
	ld d, 0
	ld hl, wStringBuffer2 + 1
	add hl, de
	ld a, [hl]
	and a
	jr z, .empty_slot
	push af
	call MenuClickSound
	pop af
	and a
	ret

.empty_slot
	ld de, SFX_WRONG
	call PlaySFX
	jr .loop

.select
	call SelectWheel_HasPokegear
	jr z, .cancel
	call MenuClickSound
	ld a, SELECT_WHEEL_POKEGEAR
	scf
	ret

.cancel
	call MenuClickSound
	ld a, SELECT_WHEEL_CANCEL
	scf
	ret

SelectWheel_GetPressedSlot:
; c = buttons pressed. Returns e = the slot of the direction pressed
; (0-3: Up, Right, Down, Left), or carry if none.
	and a
	ld e, 0
	bit D_UP_F, c
	ret nz
	inc e
	bit D_RIGHT_F, c
	ret nz
	inc e
	bit D_DOWN_F, c
	ret nz
	inc e
	bit D_LEFT_F, c
	ret nz
	scf
	ret

SelectWheelSlotTable:
; tilemap top-left, arrow offset from top-left, arrow tile, arrow attr
	dwcoord 7, 3
	db 2, SELECT_WHEEL_BORDER_T_ARROW, SELECT_WHEEL_BOX_ATTR
	dwcoord 12, 6
	db 2 * SCREEN_WIDTH + 4, SELECT_WHEEL_BORDER_L_ARROW, SELECT_WHEEL_BOX_ATTR | X_FLIP
	dwcoord 7, 10
	db 4 * SCREEN_WIDTH + 2, SELECT_WHEEL_BORDER_T_ARROW, SELECT_WHEEL_BOX_ATTR | Y_FLIP
	dwcoord 2, 6
	db 2 * SCREEN_WIDTH + 0, SELECT_WHEEL_BORDER_L_ARROW, SELECT_WHEEL_BOX_ATTR

; SafeHDMATransfer uses GDMA, which requires a 16-byte aligned source address.
	ALIGN 4
SelectWheelGFX:
; SELECT_WHEEL_BORDER_TL (1px rounded top-left corner, black on white)
	db %01111111, %01111111
	rept 7
	db %10000000, %10000000
	endr
; SELECT_WHEEL_BORDER_T (1px top edge)
	db %11111111, %11111111
	rept 7
	db %00000000, %00000000
	endr
; SELECT_WHEEL_BORDER_L (1px left edge)
	rept 8
	db %10000000, %10000000
	endr
; SELECT_WHEEL_BORDER_T_ARROW (1px top edge + centered up chevron)
	db %11111111, %11111111
	db %00000000, %00000000
	db %00011000, %00011000
	db %00100100, %00100100
	db %01000010, %01000010
	rept 3
	db %00000000, %00000000
	endr
; SELECT_WHEEL_BORDER_L_ARROW (1px left edge + centered left chevron)
	db %10000000, %10000000
	db %10001000, %10001000
	db %10010000, %10010000
	db %10100000, %10100000
	db %10100000, %10100000
	db %10010000, %10010000
	db %10001000, %10001000
	db %10000000, %10000000
; SELECT_WHEEL_BLANK_TILE (solid white interior)
	rept 8
	db %00000000, %00000000
	endr
; SELECT_WHEEL_SELECT_1-3 (rounded black SELECT button, white letters)
	db %01111111, %01111111
	db %11001001, %11001001
	db %11011011, %11011011
	db %11001001, %11001001
	db %11101011, %11101011
	db %11101011, %11101011
	db %11001001, %11001001
	db %01111111, %01111111

	db %11111111, %11111111
	db %01100100, %01100100
	db %01101101, %01101101
	db %01100101, %01100101
	db %01101101, %01101101
	db %01101101, %01101101
	db %00100100, %00100100
	db %11111111, %11111111

	db %11110000, %11110000
	db %10001100, %10001100
	rept 5
	db %11011100, %11011100
	endr
	db %11110000, %11110000

ValidateRegisteredItems:
; Clear the registered slots whose item left the bag (or repeats an earlier
; slot's), then fill wStringBuffer2 with the number of registered items and
; the four slots' items (0 if empty). Returns carry if none are registered.
	xor a
	ld [wStringBuffer2], a
	ld b, a
.loop
	push bc
	ld a, b
	call GetRegisteredItemSlotAddress
	ld a, [hl]
	and a
	jr z, .store
	push hl
	call RegisteredItemIsInBag
	pop hl
	jr nc, .clear
	pop bc
	push bc
	ld a, [wCurItem]
	ld c, a
	ld de, wStringBuffer2 + 1
	inc b
	jr .next_earlier
.check_earlier
	ld a, [de]
	inc de
	cp c
	jr z, .clear
.next_earlier
	dec b
	jr nz, .check_earlier
	ld a, [wStringBuffer2]
	inc a
	ld [wStringBuffer2], a
	ld a, c
	jr .store

.clear
	xor a
	ld [hl], a
.store
	pop bc
	ld e, b
	ld d, 0
	ld hl, wStringBuffer2 + 1
	add hl, de
	ld [hl], a
	inc b
	ld a, b
	cp NUM_REGISTERED_ITEMS
	jr nz, .loop
	ld a, [wStringBuffer2]
	and a
	ret nz
	scf
	ret

FindRegisteredItemSlot:
	ld b, 0
.loop
	ld a, b
	cp NUM_REGISTERED_ITEMS
	jr z, .not_found
	call GetRegisteredItemSlotAddress
	ld a, [hl]
	cp c
	jr z, .found
	inc b
	jr .loop

.found
	scf
	ret

.not_found
	and a
	ret

RegisteredItemIsInBag:
	and a
	jr z, .not_found
	ld [wCurItem], a

	ld hl, wItems
	ld de, 2
	call IsInArray
	jr c, .found

	ld a, [wCurItem]
	ld hl, wKeyItems
	ld de, 1
	call IsInArray
	jr c, .found

	ld a, [wCurItem]
	ld hl, wBalls
	ld de, 2
	call IsInArray
	jr c, .found

	ld a, [wCurItem]
	ld hl, wFruits
	ld de, 2
	call IsInArray
	jr c, .found

	ld a, [wCurItem]
	ld hl, wBattles
	ld de, 2
	call IsInArray
	jr c, .found

.not_found
	and a
	ret

.found
	push bc
	farcall CheckSelectableItem
	ld a, [wItemAttributeValue]
	and a
	pop bc
	jr nz, .not_found
	ld a, b
	ld [wCurItemQuantity], a
	scf
	ret

GetRegisteredItemSlotAddress:
	ld e, a
	ld d, 0
	ld hl, .SlotAddresses
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

.SlotAddresses:
	dw wRegisteredItemSlot1
	dw wRegisteredItemSlot2
	dw wRegisteredItemSlot3
	dw wRegisteredItemSlot4
