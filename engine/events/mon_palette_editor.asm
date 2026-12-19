; Persistent per-species palette overrides and the editor
;
; The override store lives in WRAM bank 5 (see wMonPalOverride* in
; ram/wram.asm) so the palette loader can read it directly while that
; bank is mapped. It is mirrored into the save file (see ram/sram.asm).
;
; The editor's screen (colour boxes, RGB meters, cursor and the jumptable
; driving them) is the DebugColor_* code below; it used to be the separate
; debug colour picker (engine/debug/color_picker.asm).

; ----------------------------------------------------------------------
; Editor screen (colour boxes, RGB meters, cursor)
; ----------------------------------------------------------------------

	; DebugColor_GFX tile IDs (23 tiles, clear of backpic $31-$54 and space $7f)
	const_def $58
	const PALEDIT_BAR_CAP_L      ; $58
	const PALEDIT_BAR_0          ; $59
	const PALEDIT_BAR_1          ; $5a
	const PALEDIT_BAR_2          ; $5b
	const PALEDIT_BAR_3          ; $5c
	const PALEDIT_BAR_4          ; $5d
	const PALEDIT_BAR_5          ; $5e
	const PALEDIT_BAR_6          ; $5f
	const PALEDIT_BAR_7          ; $60
	const PALEDIT_BAR_8          ; $61
	const PALEDIT_BAR_CAP_R      ; $62
	const PALEDIT_HDR_DIV_TL     ; $63
	const PALEDIT_HDR_DIV_T      ; $64
	const PALEDIT_HDR_DIV_TR     ; $65
	const PALEDIT_FRAME_L        ; $66
	const PALEDIT_FRAME_R        ; $67
	const PALEDIT_FRAME_BL       ; $68
	const PALEDIT_FRAME_B        ; $69
	const PALEDIT_FRAME_BR       ; $6a
	const PALEDIT_SWATCH_LIGHT_L ; $6b
	const PALEDIT_SWATCH_LIGHT_R ; $6c
	const PALEDIT_SWATCH_DARK_L  ; $6d
	const PALEDIT_SWATCH_DARK_R  ; $6e

DEF PALEDIT_NUM_TILES EQU const_value - $58

	; BG palette indexes (see gfx/debug/bg.pal)
DEF PALEDIT_PAL_MON      EQU 0
DEF PALEDIT_PAL_RED      EQU 1
DEF PALEDIT_PAL_GREEN    EQU 2
DEF PALEDIT_PAL_BLUE     EQU 3
DEF PALEDIT_PAL_PAGE     EQU 4
DEF PALEDIT_PAL_BAR      EQU 5
DEF PALEDIT_PAL_TAB_ACT  EQU 6
DEF PALEDIT_PAL_TAB_IDLE EQU 7

	; Palette editor state indexes
	const_def
	const DEBUGCOLORMAIN_INITSCREEN     ; 0
	const DEBUGCOLORMAIN_UPDATESCREEN   ; 1
	const DEBUGCOLORMAIN_UPDATEPALETTES ; 2
	const DEBUGCOLORMAIN_JOYPAD         ; 3

DebugColor_InitVRAM:
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	ldh [rSCX], a
	ldh [rSCY], a
	ld a, $90
	ldh [hWY], a
	ldh [rWY], a

	ld a, $1
	ldh [rVBK], a
	ld hl, STARTOF(VRAM)
	ld bc, SIZEOF(VRAM)
	xor a
	call ByteFill

	ld a, $0
	ldh [rVBK], a
	ld hl, STARTOF(VRAM)
	ld bc, SIZEOF(VRAM)
	xor a
	call ByteFill

	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	call ByteFill

	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT

	xor a
	call ByteFill
	jmp ClearSprites

DebugColor_LoadGFX:
	ld hl, DebugColor_GFX
	ld de, vTiles2 tile PALEDIT_BAR_CAP_L
	ld bc, PALEDIT_NUM_TILES tiles
	call CopyBytes
	jmp LoadStandardFont

DebugColor_InitPalettes:
	ldh a, [hCGB]
	and a
	ret z

	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a

	ld hl, Palette_DebugBG
	ld de, wBGPals2
	ld bc, 16 palettes
	call CopyBytes

	ld a, 1 << rBGPI_AUTO_INCREMENT
	ldh [rBGPI], a
	ld hl, Palette_DebugBG
	ld c, 8 palettes
	xor a
.bg_loop
	ldh [rBGPD], a
	dec c
	jr nz, .bg_loop

	ld a, 1 << rOBPI_AUTO_INCREMENT
	ldh [rOBPI], a
	ld hl, Palette_DebugOB
	ld c, 8 palettes
.ob_loop
	ld a, [hli]
	ldh [rOBPD], a
	dec c
	jr nz, .ob_loop

	ld a, LOW(palred 20 + palgreen 20 + palblue 20)
	ld [wDebugLightColor + 0], a
	ld a, HIGH(palred 20 + palgreen 20 + palblue 20)
	ld [wDebugLightColor + 1], a
	ld a, LOW(palred 10 + palgreen 10 + palblue 10)
	ld [wDebugDarkColor + 0], a
	ld a, HIGH(palred 10 + palgreen 10 + palblue 10)
	ld [wDebugDarkColor + 1], a

	pop af
	ldh [rSVBK], a
	ret

Palette_DebugBG:
INCLUDE "gfx/debug/bg.pal"

Palette_DebugOB:
INCLUDE "gfx/debug/ob.pal"

DebugColor_InitScreen:
	xor a
	ldh [hBGMapMode], a

	; Fill page with blank spaces on warm cream (BG4)
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, " "
	call ByteFill
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, PALEDIT_PAL_PAGE
	call ByteFill

	; Header (row 0) and footer (row 17) slate-blue bars (BG5)
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, PALEDIT_PAL_BAR
	call ByteFill
	hlcoord 0, 17, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, PALEDIT_PAL_BAR
	call ByteFill

	; Sprite stage (rows 2..8, cols 1..18) in BG0 (white/light/dark/black)
	hlcoord 1, 2, wAttrmap
	lb bc, 7, 18
	ld a, PALEDIT_PAL_MON
	call DebugColor_FillBoxWithByte

	; Header bottom divider + sprite stage border (row 1, cols 0/19, row 9)
	hlcoord 0, 1
	ld a, PALEDIT_HDR_DIV_TL
	ld [hli], a
	ld bc, 18
	ld a, PALEDIT_HDR_DIV_T
	call ByteFill
	ld [hl], PALEDIT_HDR_DIV_TR

	hlcoord 0, 2
	ld b, 7
.frame_sides
	ld [hl], PALEDIT_FRAME_L
	ld de, SCREEN_WIDTH - 1
	add hl, de
	ld [hl], PALEDIT_FRAME_R
	inc hl
	dec b
	jr nz, .frame_sides

	hlcoord 0, 9
	ld a, PALEDIT_FRAME_BL
	ld [hli], a
	ld bc, 18
	ld a, PALEDIT_FRAME_B
	call ByteFill
	ld [hl], PALEDIT_FRAME_BR

	; Swatch tabs (row 10): Light (cols 1..9) and Dark (cols 10..18)
	hlcoord 2, 10
	ld a, PALEDIT_SWATCH_LIGHT_L
	ld [hli], a
	ld a, PALEDIT_SWATCH_LIGHT_R
	ld [hli], a
	inc hl
	ld de, .LightText
	call PlaceString

	hlcoord 11, 10
	ld a, PALEDIT_SWATCH_DARK_L
	ld [hli], a
	ld a, PALEDIT_SWATCH_DARK_R
	ld [hli], a
	inc hl
	ld de, .DarkText
	call PlaceString

	call DebugColor_LoadRGBMeter
	call DebugColor_SetRGBMeter
	call DebugColor_DrawRGBBarsAndNums
	call DebugColor_SetSwatchTabAttrs

	; Header: species number (0..2) and name (4..13)
	ld a, [wDebugColorCurMon]
	inc a
	ld [wCurPartySpecies], a
	ld [wTextDecimalByte], a
	hlcoord 0, 0
	ld de, wTextDecimalByte
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	call PrintNum
	ld a, [wDebugColorIsTrainer]
	and a
	jr nz, .trainer

; mon
	ld a, UNOWN_A
	ld [wUnownLetter], a
	call GetPokemonName
	hlcoord 4, 0
	call PlaceString
	xor a
	ld [wBoxAlignment], a
	hlcoord 12, 2
	call _PrepMonFrontpic
	ld de, vTiles2 tile $31
	predef GetMonBackpic
	ld a, $31
	ldh [hGraphicStartTile], a
	hlcoord 2, 3
	lb bc, 6, 6
	predef PlaceGraphic

	ld a, [wDebugColorIsShiny]
	and a
	jr z, .normal
; shiny
	ld de, .ShinyBadgeText
	hlcoord 14, 0
	call PlaceString
	ld de, .SwapNormalText
	jr .place_footer
.normal
	ld de, .NormalBadgeText
	hlcoord 14, 0
	call PlaceString
	ld de, .SwapShinyText
.place_footer
	hlcoord 1, 17
	call PlaceString
	hlcoord 13, 17
	ld de, .DoneText
	call PlaceString
	jr .done

.trainer
	ld a, [wTextDecimalByte]
	ld [wTrainerClass], a
	callfar GetTrainerAttributes
	ld de, wStringBuffer1
	hlcoord 4, 0
	call PlaceString
	ld de, vTiles2
	callfar GetTrainerPic
	xor a
	ld [wTempEnemyMonSpecies], a
	ldh [hGraphicStartTile], a
	hlcoord 2, 2
	lb bc, 7, 7
	predef PlaceGraphic

.done
	ld a, DEBUGCOLORMAIN_UPDATESCREEN
	ld [wJumptableIndex], a
	ret

.LightText:
	db "Light@"

.DarkText:
	db "Dark@"

.NormalBadgeText:
	db "Normal@"

.ShinyBadgeText:
	db " Shiny@"

.SwapShinyText:
	db "A:Shiny@"

.SwapNormalText:
	db "A:Normal@"

.DoneText:
	db "B:Done@"

DebugColor_SetSwatchTabAttrs:
	ld a, [wDebugColorCurColor]
	and a
	jr nz, .dark_active
	lb de, PALEDIT_PAL_TAB_ACT, PALEDIT_PAL_TAB_IDLE
	jr .apply
.dark_active
	lb de, PALEDIT_PAL_TAB_IDLE, PALEDIT_PAL_TAB_ACT
.apply
	hlcoord 1, 10, wAttrmap
	ld bc, 9
	ld a, d
	call ByteFill
	hlcoord 10, 10, wAttrmap
	ld bc, 9
	ld a, e
	call ByteFill
	; Keep both 2-tile swatch interiors in BG0
	ld a, PALEDIT_PAL_MON
	hlcoord 2, 10, wAttrmap
	ld [hli], a
	ld [hl], a
	hlcoord 11, 10, wAttrmap
	ld [hli], a
	ld [hl], a
	ret

DebugColor_LoadRGBMeter:
	hlcoord 2, 12
	decoord 2, 12, wAttrmap
	lb bc, "R", PALEDIT_PAL_RED
	call .load_meter
	hlcoord 2, 14
	decoord 2, 14, wAttrmap
	lb bc, "G", PALEDIT_PAL_GREEN
	call .load_meter
	hlcoord 2, 16
	decoord 2, 16, wAttrmap
	lb bc, "B", PALEDIT_PAL_BLUE
.load_meter:
	ld [hl], b
	inc hl
	ld a, PALEDIT_BAR_CAP_L
	ld [hli], a
	ld a, PALEDIT_BAR_0
	push bc
	ld bc, 12
	call ByteFill
	ld [hl], PALEDIT_BAR_CAP_R
	pop bc
	ld l, e
	ld h, d
	ld a, c
	ld bc, 15 ; label + left cap + 12 bar tiles + right cap
	jmp ByteFill

DebugColor_SetRGBMeter:
	ld a, [wDebugColorCurMon]
	inc a
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, wDebugOriginalColors
	add hl, de
	ld de, wDebugMiddleColors
	ld bc, 4
	call CopyBytes
	xor a
	ld [wDebugColorRGBJumptableIndex], a
	ld [wDebugColorCurColor], a
	ld de, wDebugLightColor
	jmp DebugColor_CalculateRGB

DebugColor_UpdateScreen:
	ld a, 2
	ldh [hBGMapMode], a
	call DelayFrame
	call DelayFrame
	call DelayFrame
	call WaitBGMap

	ld a, DEBUGCOLORMAIN_UPDATEPALETTES
	ld [wJumptableIndex], a
	ret

DebugColor_UpdatePalettes:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a

	ld hl, wBGPals2
	ld de, wDebugMiddleColors
	ld c, 1
	call DebugColor_LoadPalettes_White_Col1_Col2_Black

	call DebugColor_DrawRGBBarsAndNums

	ld a, TRUE
	ldh [hCGBPalUpdate], a

	ld a, DEBUGCOLORMAIN_JOYPAD
	ld [wJumptableIndex], a

	pop af
	ldh [rSVBK], a
	ret

DebugColor_DrawRGBBarsAndNums:
	ld a, [wDebugRedChannel]
	hlcoord 4, 12
	call .draw_row
	ld a, [wDebugGreenChannel]
	hlcoord 4, 14
	call .draw_row
	ld a, [wDebugBlueChannel]
	hlcoord 4, 16
.draw_row:
	push af
	push hl
	ld e, a
	ld d, 0
	ld hl, .BarFillPixels
	add hl, de
	ld c, [hl] ; 0..96 filled pixels
	pop hl
	ld b, 12 ; 12 bar tiles (96 px)
.tile_loop
	ld a, c
	cp 8
	jr c, .partial
	ld a, PALEDIT_BAR_8
	ld [hli], a
	ld a, c
	sub 8
	ld c, a
	jr .next_tile
.partial
	add PALEDIT_BAR_0
	ld [hli], a
	ld c, 0
.next_tile
	dec b
	jr nz, .tile_loop

	; Skip right endcap at col 16, print decimal 00-31 at cols 17-18
	inc hl
	pop af
	ld b, "0"
.tens
	cp 10
	jr c, .ones
	sub 10
	inc b
	jr .tens
.ones
	ld [hl], b
	inc hl
	add "0"
	ld [hl], a
	ret

.BarFillPixels:
	; round(v * 96 / 31) for v = 0..31
	db  0,  3,  6,  9, 12, 15, 19, 22
	db 25, 28, 31, 34, 37, 40, 43, 46
	db 50, 53, 56, 59, 62, 65, 68, 71
	db 74, 77, 81, 84, 87, 90, 93, 96

DebugColor_SelectColorBox:
	ld hl, hJoyLast
	ld a, [hl]
	and D_DOWN
	jmp nz, DebugColor_NextRGBColor
	ld a, [hl]
	and D_LEFT
	jr nz, .light
	ld a, [hl]
	and D_RIGHT
	jr nz, .dark
	ret

.light
	ld a, [wDebugColorCurColor]
	and a
	ret z
	xor a ; FALSE
	ld [wDebugColorCurColor], a
	ld de, wDebugLightColor
	jr .switch

.dark
	ld a, [wDebugColorCurColor]
	and a
	ret nz
	ld a, TRUE
	ld [wDebugColorCurColor], a
	ld de, wDebugDarkColor
.switch
	call DebugColor_CalculateRGB
	call DebugColor_SetSwatchTabAttrs
	call DebugColor_DrawRGBBarsAndNums
	call DebugColor_PlaceCursor
	jmp WaitBGMap2

DebugColor_ChangeRedValue:
	ld hl, hJoyLast
	ld a, [hl]
	and D_DOWN
	jr nz, DebugColor_NextRGBColor
	ld a, [hl]
	and D_UP
	jr nz, DebugColor_PreviousRGBColor
	ld hl, wDebugRedChannel
	jr DebugColor_UpdateRGBColor

DebugColor_ChangeGreenValue:
	ld hl, hJoyLast
	ld a, [hl]
	and D_DOWN
	jr nz, DebugColor_NextRGBColor
	ld a, [hl]
	and D_UP
	jr nz, DebugColor_PreviousRGBColor
	ld hl, wDebugGreenChannel
	jr DebugColor_UpdateRGBColor

DebugColor_ChangeBlueValue:
	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, DebugColor_PreviousRGBColor
	ld hl, wDebugBlueChannel
	; fallthrough

DebugColor_UpdateRGBColor:
	ldh a, [hJoyLast]
	and D_RIGHT
	jr nz, .increment
	ldh a, [hJoyLast]
	and D_LEFT
	jr nz, .decrement
	ret

.increment
	ld a, [hl]
	cp 31
	ret nc
	inc [hl]
	jr .done

.decrement
	ld a, [hl]
	and a
	ret z
	dec [hl]

.done
	call DebugColor_CalculatePalette
	ld a, DEBUGCOLORMAIN_UPDATEPALETTES
	ld [wJumptableIndex], a
	ret

DebugColor_PreviousRGBColor:
	ld hl, wDebugColorRGBJumptableIndex
	dec [hl]
	ret

DebugColor_NextRGBColor:
	ld hl, wDebugColorRGBJumptableIndex
	inc [hl]
	ret

DebugColor_CalculatePalette:
	ld a, [wDebugRedChannel]
	and %00011111
	ld e, a
	ld a, [wDebugGreenChannel]
	and %00000111
	add a
	swap a
	or e
	ld e, a
	ld a, [wDebugGreenChannel]
	and %00011000
	add a
	swap a
	ld d, a
	ld a, [wDebugBlueChannel]
	and %00011111
	add a
	add a
	or d
	ld d, a
	ld a, [wDebugColorCurColor]
	and a
	jr z, .light

; dark
	ld a, e
	ld [wDebugDarkColor + 0], a
	ld a, d
	ld [wDebugDarkColor + 1], a
	ret

.light
	ld a, e
	ld [wDebugLightColor + 0], a
	ld a, d
	ld [wDebugLightColor + 1], a
	ret

DebugColor_CalculateRGB:
	ld a, [de]
	and %00011111
	ld [wDebugRedChannel], a
	ld a, [de]
	and %11100000
	swap a
	srl a
	ld b, a
	inc de
	ld a, [de]
	and %00000011
	swap a
	srl a
	or b
	ld [wDebugGreenChannel], a
	ld a, [de]
	and %01111100
	srl a
	srl a
	ld [wDebugBlueChannel], a
	ret

DebugColor_LoadPalettes_White_Col1_Col2_Black:
.loop
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
rept 4
	ld a, [de]
	inc de
	ld [hli], a
endr
	xor a
	ld [hli], a
	ld [hli], a
	dec c
	jr nz, .loop
	ret

DebugColor_FillBoxWithByte:
; (same code as FillBoxWithByte)
	jmp FillBoxWithByte
DebugColor_PlaceCursor:
	ld a, " "
	hlcoord 1, 10
	ld [hl], a
	hlcoord 10, 10
	ld [hl], a
	hlcoord 1, 12
	ld [hl], a
	hlcoord 1, 14
	ld [hl], a
	hlcoord 1, 16
	ld [hl], a

	ld a, [wJumptableIndex]
	cp DEBUGCOLORMAIN_UPDATEPALETTES
	ret c

	ld a, [wDebugColorRGBJumptableIndex]
	and a
	jr z, .place_cursor
	dec a
	hlcoord 1, 12
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	ld [hl], "▶"

.place_cursor
	ld a, [wDebugColorCurColor]
	and a
	jr z, .light
; dark
	hlcoord 10, 10
	jr .place
.light
	hlcoord 1, 10
.place
	ld [hl], "▶"
	ret

DebugColor_GFX:
INCBIN "gfx/debug/color_test.2bpp"

; ----------------------------------------------------------------------
; Save/load
; ----------------------------------------------------------------------

; Copy the runtime store to the main save slot. The caller must have the
; "Save" SRAM bank open.
SaveMonPalOverridesToSRAM::
	ld hl, sMonPalOverrides
	jr _SaveMonPalOverrides

; Copy the runtime store to the backup save slot. The caller must have
; the "Backup Save" SRAM bank open.
SaveBackupMonPalOverridesToSRAM::
	ld hl, sBackupMonPalOverrides
	; fallthrough

_SaveMonPalOverrides:
; hl = destination struct (count, check, entries)
	ld d, h
	ld e, l
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMonPalOverrideCount)
	ldh [rSVBK], a
	ld a, [wMonPalOverrideCount]
	ld [de], a
	inc de
	ld a, SAVE_CHECK_VALUE_1
	ld [de], a
	inc de
	ld hl, wMonPalOverrideEntries
	ld bc, MAX_MON_PAL_OVERRIDES * MON_PAL_OVERRIDE_SIZE
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

; Restore the runtime store from the main save slot.
LoadMonPalOverridesFromSRAM::
	ld hl, sMonPalOverrides
	jr _LoadMonPalOverrides

; Restore the runtime store from the backup save slot.
LoadBackupMonPalOverridesFromSRAM::
	ld hl, sBackupMonPalOverrides
	; fallthrough

_LoadMonPalOverrides:
; hl = source struct (count, check, entries)
	ld d, h
	ld e, l
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMonPalOverrideCount)
	ldh [rSVBK], a
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	cp SAVE_CHECK_VALUE_1
	jr nz, .invalid
	inc de
	ld a, b
	cp MAX_MON_PAL_OVERRIDES + 1
	jr c, .count_ok
	ld a, MAX_MON_PAL_OVERRIDES
.count_ok
	ld [wMonPalOverrideCount], a
	; CopyBytes goes hl -> de, so the SRAM cursor (currently in de,
	; already advanced past count and check) must be the source and the
	; WRAM store the destination. de covers both the main and backup
	; slots, since they share this routine.
	ld h, d
	ld l, e
	ld de, wMonPalOverrideEntries
	ld bc, MAX_MON_PAL_OVERRIDES * MON_PAL_OVERRIDE_SIZE
	call CopyBytes
	call MonPalOverrides_RebuildSlots
	pop af
	ldh [rSVBK], a
	ret
.invalid
	call MonPalOverrides_Clear
	pop af
	ldh [rSVBK], a
	ret

; Clear the runtime store. Requires SVBK = BANK(wMonPalOverrideCount).
MonPalOverrides_Clear:
	xor a
	ld [wMonPalOverrideCount], a
	ld hl, wMonPalOverrideSlots
	ld bc, NUM_POKEMON + 1
	jmp ByteFill

; Rebuild the species -> entry lookup from the entries. Requires SVBK =
; BANK(wMonPalOverrideCount).
MonPalOverrides_RebuildSlots:
	xor a
	ld hl, wMonPalOverrideSlots
	ld bc, NUM_POKEMON + 1
	call ByteFill
	ld a, [wMonPalOverrideCount]
	and a
	ret z
	ld c, a
	ld b, 0
	ld hl, wMonPalOverrideEntries
.loop
	push bc
	ld a, [hl]
	ld e, a
	ld d, 0
	push hl
	ld hl, wMonPalOverrideSlots
	add hl, de
	ld a, b
	inc a
	ld [hl], a
	pop hl
	ld de, MON_PAL_OVERRIDE_SIZE
	add hl, de
	pop bc
	inc b
	dec c
	jr nz, .loop
	ret

; Drop every entry whose species byte is 0. Callers mark an entry for
; removal by zeroing that byte, since species 0 never occurs in a real
; entry. Compacts the array, updates the count and rebuilds the lookup.
; Requires SVBK = BANK(wMonPalOverrideEntries).
MonPalOverrides_RemoveMarked:
	ld a, [wMonPalOverrideCount]
	ld b, a
	ld c, 0
	ld hl, wMonPalOverrideEntries
	ld de, wMonPalOverrideEntries
.loop
	ld a, b
	and a
	jr z, .done
	ld a, [hl]
	and a
	jr z, .drop
	; keep this entry: copy it down to the write position
	push bc
	ld c, MON_PAL_OVERRIDE_SIZE
.keep
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .keep
	pop bc
	inc c
	jr .next

.drop
	; marked for removal: just step over it
	push bc
	ld c, MON_PAL_OVERRIDE_SIZE
.skip
	inc hl
	dec c
	jr nz, .skip
	pop bc
.next
	dec b
	jr .loop

.done
	ld a, c
	ld [wMonPalOverrideCount], a
	jr MonPalOverrides_RebuildSlots

; ----------------------------------------------------------------------
; Runtime store access
; ----------------------------------------------------------------------

; Input: a = species. Requires SVBK = BANK(wMonPalOverrideSlots).
; Output: carry set and no valid hl if the species has no entry, else
; hl = pointer to its entry.
MonPalEdit_EntryPtr:
	cp NUM_POKEMON + 1
	jr nc, .none
	ld e, a
	ld d, 0
	ld hl, wMonPalOverrideSlots
	add hl, de
	ld a, [hl]
	and a
	jr z, .none
	dec a
	ld l, a
	ld h, 0
	add hl, hl
	ld d, h
	ld e, l
	add hl, hl
	add hl, hl
	add hl, de
	ld de, wMonPalOverrideEntries
	add hl, de
	and a
	ret

.none
	scf
	ret

; Create an entry for wCurPartySpecies if it does not have one. Returns
; carry if the store is full and the species is new.
MonPalEdit_EnsureEntry:
	ldh a, [rSVBK]
	push af
	ld a, [wCurPartySpecies]
	ld b, a
	ld a, BANK(wMonPalOverrideSlots)
	ldh [rSVBK], a
	ld a, b
	call MonPalEdit_EntryPtr
	jr nc, .done
	ld a, [wMonPalOverrideCount]
	cp MAX_MON_PAL_OVERRIDES
	jr nc, .full
	ld c, a
	inc a
	ld [wMonPalOverrideCount], a
	; hl = wMonPalOverrideEntries + c * MON_PAL_OVERRIDE_SIZE
	ld a, c
	ld l, a
	ld h, 0
	add hl, hl
	ld d, h
	ld e, l
	add hl, hl
	add hl, hl
	add hl, de
	ld de, wMonPalOverrideEntries
	add hl, de
	; species and flags
	ld a, b
	ld [hli], a
	xor a
	ld [hli], a
	; start from the default ROM palettes
	ld d, h
	ld e, l
	push bc
	ld a, b
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, PokemonPalettes
	add hl, bc
	ld b, 2 * PAL_COLOR_SIZE * 2 ; normal and shiny
.rom_loop
	ld a, BANK(PokemonPalettes)
	call GetFarByte
	ld [de], a
	inc hl
	inc de
	dec b
	jr nz, .rom_loop
	pop bc
	; point the lookup at the new entry
	ld e, b
	ld d, 0
	ld hl, wMonPalOverrideSlots
	add hl, de
	ld a, c
	inc a
	ld [hl], a
.done
	pop af
	ldh [rSVBK], a
	and a
	ret

.full
	pop af
	ldh [rSVBK], a
	scf
	ret

; Copy the entry for the current variant into wDebugOriginalColors so the
; shared colour picker helpers can read it.
MonPalEdit_LoadVariant:
	ldh a, [rSVBK]
	push af
	ld a, [wCurPartySpecies]
	ld b, a
	ld a, [wDebugColorIsShiny]
	ld c, a
	ld a, BANK(wMonPalOverrideSlots)
	ldh [rSVBK], a
	ld a, b
	call MonPalEdit_EntryPtr
	jr c, .done
	; hl = entry; add 2 (species, flags) + variant
	ld a, c
	ld e, a
	ld d, 0
	inc hl
	inc hl
	add hl, de
	push hl
	ld a, b
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, wDebugOriginalColors
	add hl, de
	ld e, l
	ld d, h
	pop hl
	ld b, PAL_COLOR_SIZE * 2
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copy
.done
	pop af
	ldh [rSVBK], a
	ret

; Write the live palette (wDebugMiddleColors) into the entry for the
; current variant.
MonPalEdit_Commit:
	ldh a, [rSVBK]
	push af
	ld a, [wCurPartySpecies]
	ld b, a
	ld a, [wDebugColorIsShiny]
	ld c, a
	ld a, BANK(wMonPalOverrideSlots)
	ldh [rSVBK], a
	ld a, b
	call MonPalEdit_EntryPtr
	jr c, .done
	; set the flag for the current variant
	inc hl
	ld a, c
	and a
	jr nz, .shiny
	set MON_PAL_FLAG_NORMAL, [hl]
	jr .flagged

.shiny
	set MON_PAL_FLAG_SHINY, [hl]
.flagged
	; hl = entry + 1; colours start at entry + 2 + variant
	ld a, c
	ld e, a
	ld d, 0
	inc hl
	add hl, de
	ld de, wDebugMiddleColors
	ld b, PAL_COLOR_SIZE * 2
.copy
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .copy
.done
	pop af
	ldh [rSVBK], a
	ret

; ----------------------------------------------------------------------
; Editor
; ----------------------------------------------------------------------

; Special called by a map script. Selects a party Pokemon, then runs the
; palette editor.
;
; wScriptVar: 0 = the selection was cancelled (or not a CGB),
;             1 = the editor was used,
;             2 = the override store is full,
;             3 = the selected Pokemon is an Egg.
MonPaletteEditor::
	xor a
	ld [wScriptVar], a
	ldh a, [hCGB]
	and a
	ret z
	farcall SelectMonFromPartyNoMap
	jr nc, .selected
	xor a
	ld [wScriptVar], a
	ret

.selected
	ld a, [wCurPartySpecies]
	cp EGG
	jr nz, .not_egg
	; Eggs cannot be recoloured. Put the map and speech textbox back so
	; the script can explain why.
	call ReturnToMapWithSpeechTextbox
	ld a, 3
	ld [wScriptVar], a
	ret

.not_egg
	call MonPalEdit_EnsureEntry
	jr c, .full
	farcall FadeOutPalettes
	call ClearSprites
	call DelayFrame
	call EnableSpriteUpdates

	; The editor owns the screen, so stop overworld tile animations from
	; drawing into it. Restored below, after the map has been rebuilt.
	ldh a, [hMapAnims]
	push af
	xor a
	ldh [hMapAnims], a

	ldh a, [hInMenu]
	push af
	ld a, TRUE
	ldh [hInMenu], a

	call DisableLCD
	call DebugColor_InitVRAM
	call DebugColor_LoadGFX
	call DebugColor_InitPalettes
	call MonPalEdit_Begin
	call EnableLCD

	xor a
	ld [wJumptableIndex], a
.loop
	ld a, [wJumptableIndex]
	bit 7, a
	jr nz, .exit
	call MonPalEditMain
	call DebugColor_PlaceCursor
	call DelayFrame
	jr .loop

.exit
	call MonPalEdit_Commit
	call MonPalEdit_SaveToSRAM

	pop af
	ldh [hInMenu], a

	; DebugColor_InitVRAM/LoadGFX overwrote the tileset graphics and the
	; tilemap in VRAM, so the overworld has to be rebuilt before we hand
	; control back to the script (which then closes the speech textbox).
	call ReturnToMapWithSpeechTextbox

	pop af
	ldh [hMapAnims], a

	ld a, 1
	ld [wScriptVar], a
	ret
.full
	; The editor never took over the screen, so the party menu is still
	; up. Rebuild the map and the speech textbox for the script's message.
	call ReturnToMapWithSpeechTextbox
	ld a, 2
	ld [wScriptVar], a
	ret

; Point the shared picker at the chosen species and load its normal
; palette as the starting point.
MonPalEdit_Begin:
	ld a, [wCurPartySpecies]
	dec a
	ld [wDebugColorCurMon], a
	xor a
	ld [wDebugColorIsTrainer], a
	ld [wDebugColorIsShiny], a
	ld [wDebugColorCurColor], a
	ld [wDebugColorRGBJumptableIndex], a
	jmp MonPalEdit_LoadVariant

MonPalEditMain:
	call JoyTextDelay
	; Start and Select are deliberately ignored here. B leaves the
	; editor; a Pokemon is returned to its default colours from the
	; NPC's menu instead.
	jumptable .Jumptable, wJumptableIndex

.Jumptable:
	dw DebugColor_InitScreen
	dw DebugColor_UpdateScreen
	dw DebugColor_UpdatePalettes
	dw MonPalEdit_Joypad

.exit
	ld a, $80
	ld [wJumptableIndex], a
	ret

MonPalEdit_Joypad:
	ldh a, [hJoyLast]
	and B_BUTTON
	jr nz, MonPalEditMain.exit
	ldh a, [hJoyLast]
	and A_BUTTON
	jr nz, MonPalEdit_ToggleShiny
	ld a, [wDebugColorRGBJumptableIndex]
	maskbits 4
	ld e, a
	ld d, 0
	ld hl, .PointerTable
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl
.PointerTable:
	dw DebugColor_SelectColorBox
	dw DebugColor_ChangeRedValue
	dw DebugColor_ChangeGreenValue
	dw DebugColor_ChangeBlueValue

MonPalEdit_ToggleShiny:
	call MonPalEdit_Commit
	ld a, [wDebugColorIsShiny]
	xor %00000100
	ld [wDebugColorIsShiny], a
	call MonPalEdit_LoadVariant
	call DebugColor_SetRGBMeter
	ld a, DEBUGCOLORMAIN_INITSCREEN
	ld [wJumptableIndex], a
	ret

MonPalEdit_SaveToSRAM:
	ld a, BANK(sMonPalOverrides)
	call OpenSRAM
	call SaveMonPalOverridesToSRAM
	jmp CloseSRAM

; ----------------------------------------------------------------------
; Reset to default
; ----------------------------------------------------------------------

; Special: pick a party Pokemon and discard its palette override, so
; both its normal and shiny palettes come from the ROM again. This also
; frees the slot the species was occupying in the override store.
;
; wScriptVar: 0 = selection cancelled (or not a CGB), 1 = the override
; was dropped, 2 = the Pokemon had no override to drop, 3 = the selected
; Pokemon is an Egg.
MonPaletteReset::
	xor a
	ld [wScriptVar], a
	ldh a, [hCGB]
	and a
	ret z
	farcall SelectMonFromParty
	ret c                      ; carry set = cancelled (wScriptVar stays 0)
	ld a, [wCurPartySpecies]
	cp EGG
	jr nz, .not_egg
	; Eggs have no editable colours to reset.
	ld a, 3
	ld [wScriptVar], a
	ret

.not_egg
	; Capture state before touching SVBK.
	ld a, [wCurPartySpecies]
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMonPalOverrideSlots)
	ldh [rSVBK], a
	ld a, b
	call MonPalEdit_EntryPtr
	jr c, .at_default
	; Mark the entry for removal and compact the store.
	xor a
	ld [hl], a
	call MonPalOverrides_RemoveMarked
	pop af
	ldh [rSVBK], a
	call MonPalEdit_SaveToSRAM
	ld a, 1
	ld [wScriptVar], a
	ret

.at_default
	pop af
	ldh [rSVBK], a
	ld a, 2
	ld [wScriptVar], a
	ret
