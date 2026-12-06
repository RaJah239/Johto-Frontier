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

	; DebugColor_GFX tile IDs
	const_def $6a
	const DEBUGTEST_TICKS_1 ; $6a
	const DEBUGTEST_TICKS_2 ; $6b
	const DEBUGTEST_WHITE   ; $6c
	const DEBUGTEST_LIGHT   ; $6d
	const DEBUGTEST_DARK    ; $6e
	const DEBUGTEST_BLACK   ; $6f
	const DEBUGTEST_0       ; $70
	const DEBUGTEST_1       ; $71
	const DEBUGTEST_2       ; $72
	const DEBUGTEST_3       ; $73
	const DEBUGTEST_4       ; $74
	const DEBUGTEST_5       ; $75
	const DEBUGTEST_6       ; $76
	const DEBUGTEST_7       ; $77
	const DEBUGTEST_8       ; $78
	const DEBUGTEST_9       ; $79
	const DEBUGTEST_A       ; $7a
	const DEBUGTEST_B       ; $7b
	const DEBUGTEST_C       ; $7c
	const DEBUGTEST_D       ; $7d
	const DEBUGTEST_E       ; $7e
	const DEBUGTEST_F       ; $7f

	; Palette editor state indexes
	const_def
	const DEBUGCOLORMAIN_INITSCREEN     ; 0
	const DEBUGCOLORMAIN_UPDATESCREEN   ; 1
	const DEBUGCOLORMAIN_UPDATEPALETTES ; 2
	const DEBUGCOLORMAIN_JOYPAD         ; 3

DebugColor_InitVRAM:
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
	ld de, vTiles2 tile DEBUGTEST_TICKS_1
	ld bc, 22 tiles
	call CopyBytes

	ld hl, DebugColor_UpArrowGFX
	ld de, vTiles0
	ld bc, 1 tiles
	call CopyBytes

; Invert the font colors.
	call LoadStandardFont
	ld hl, vTiles1
	ld bc, $80 tiles
.loop
	ld a, [hl]
	cpl
	ld [hli], a
	dec bc
	ld a, c
	or b
	jr nz, .loop
	ret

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
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, DEBUGTEST_BLACK
	call ByteFill
	hlcoord 1, 3
	lb bc, 7, 18
	ld a, DEBUGTEST_WHITE
	call DebugColor_FillBoxWithByte
	hlcoord 11, 0
	lb bc, 2, 3
	ld a, DEBUGTEST_LIGHT
	call DebugColor_FillBoxWithByte
	hlcoord 16, 0
	lb bc, 2, 3
	ld a, DEBUGTEST_DARK
	call DebugColor_FillBoxWithByte
	call DebugColor_LoadRGBMeter
	call DebugColor_SetRGBMeter
	ld a, [wDebugColorCurMon]
	inc a
	ld [wCurPartySpecies], a
	ld [wTextDecimalByte], a
	hlcoord 0, 1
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
	hlcoord 4, 1
	call PlaceString
	xor a
	ld [wBoxAlignment], a
	hlcoord 12, 3
	call _PrepMonFrontpic
	ld de, vTiles2 tile $31
	predef GetMonBackpic
	ld a, $31
	ldh [hGraphicStartTile], a
	hlcoord 2, 4
	lb bc, 6, 6
	predef PlaceGraphic

	ld a, [wDebugColorIsShiny]
	and a
	jr z, .normal
; shiny
	ld de, .ShinyText
	jr .place_text
.normal
	ld de, .NormalText
.place_text
	hlcoord 7, 17
	call PlaceString
	hlcoord 0, 17
	ld de, .SwitchText
	call PlaceString
	jr .done

.trainer
	ld a, [wTextDecimalByte]
	ld [wTrainerClass], a
	callfar GetTrainerAttributes
	ld de, wStringBuffer1
	hlcoord 4, 1
	call PlaceString
	ld de, vTiles2
	callfar GetTrainerPic
	xor a
	ld [wTempEnemyMonSpecies], a
	ldh [hGraphicStartTile], a
	hlcoord 2, 3
	lb bc, 7, 7
	predef PlaceGraphic

.done
	ld a, DEBUGCOLORMAIN_UPDATESCREEN
	ld [wJumptableIndex], a
	ret

.ShinyText:
	db "Shiny", DEBUGTEST_BLACK, DEBUGTEST_BLACK, "@" ; Rare (shiny)

.NormalText:
	db "Normal@" ; Normal

.SwitchText:
	db DEBUGTEST_A, "Swap▶@" ; (A) Switches

DebugColor_LoadRGBMeter:
	decoord 0, 11, wAttrmap
	hlcoord 2, 11
	ld a, 1
	call .load_meter
	decoord 0, 13, wAttrmap
	hlcoord 2, 13
	ld a, 2
	call .load_meter
	decoord 0, 15, wAttrmap
	hlcoord 2, 15
	ld a, 3
.load_meter:
	push af
	ld a, DEBUGTEST_TICKS_1
	ld [hli], a
	ld bc, 15
	ld a, DEBUGTEST_TICKS_2
	call ByteFill
	ld l, e
	ld h, d
	pop af
	ld bc, 20 * 2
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

	hlcoord 10, 2
	ld de, wDebugLightColor
	call DebugColor_PrintHexColor
	hlcoord 15, 2
	ld de, wDebugDarkColor
	call DebugColor_PrintHexColor

	ld a, TRUE
	ldh [hCGBPalUpdate], a

	ld a, DEBUGCOLORMAIN_JOYPAD
	ld [wJumptableIndex], a

	pop af
	ldh [rSVBK], a
	ret

DebugColor_PrintHexColor:
	inc hl
	inc hl
	inc hl
	ld a, [de]
	call .place_tile
	ld a, [de]
	swap a
	call .place_tile
	inc de
	ld a, [de]
	call .place_tile
	ld a, [de]
	swap a
.place_tile:
	and $f
	add DEBUGTEST_0
	ld [hld], a
	ret

DebugColor_SelectColorBox:
	ld hl, hJoyLast
	ld a, [hl]
	and D_DOWN
	jr nz, DebugColor_NextRGBColor
	ld a, [hl]
	and D_LEFT
	jr nz, .light
	ld a, [hl]
	and D_RIGHT
	jr nz, .dark
	ret

.light
	xor a ; FALSE
	ld [wDebugColorCurColor], a
	ld de, wDebugLightColor
	jmp DebugColor_CalculateRGB

.dark
	ld a, TRUE
	ld [wDebugColorCurColor], a
	ld de, wDebugDarkColor
	jmp DebugColor_CalculateRGB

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
	ld a, DEBUGTEST_BLACK
	hlcoord 10, 0
	ld [hl], a
	hlcoord 15, 0
	ld [hl], a
	hlcoord 1, 11
	ld [hl], a
	hlcoord 1, 13
	ld [hl], a
	hlcoord 1, 15
	ld [hl], a

	ld a, [wJumptableIndex]
	cp DEBUGCOLORMAIN_JOYPAD
	jmp nz, ClearSprites

	ld a, [wDebugColorRGBJumptableIndex]
	and a
	jr z, .place_cursor
	dec a
	hlcoord 1, 11
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	ld [hl], "▶"

.place_cursor
	ld a, [wDebugColorCurColor]
	and a
	jr z, .light
; dark
	hlcoord 15, 0
	jr .place
.light
	hlcoord 10, 0
.place
	ld [hl], "▶"

	ld b, $70 ; initial tile id
	ld c, 5 ; initial palette
	ld hl, wShadowOAM
	ld de, wDebugRedChannel
	call .placesprite
	ld de, wDebugGreenChannel
	call .placesprite
	ld de, wDebugBlueChannel
	; fallthrough

.placesprite:
	ld a, b
	ld [hli], a ; y
	ld a, [de]
	add a
	add a
	add 3 * TILE_WIDTH
	ld [hli], a ; x
	xor a
	ld [hli], a ; tile id
	ld a, c
	ld [hli], a ; attributes
	ld a, 2 * TILE_WIDTH
	add b
	ld b, a
	inc c
	ret

DebugColor_UpArrowGFX:
INCBIN "gfx/debug/up_arrow.2bpp"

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

; Rebuild stable word keys from unchanged static save keys. Requires SVBK =
; BANK(wMonPalOverrideCount).
MonPalOverrides_RebuildSlots:
	xor a
	ld hl, wMonPalOverrideSlots
	ld bc, NUM_POKEMON + 1
	call ByteFill
	ld a, [wMonPalOverrideCount]
	and a
	ret z
	cp MAX_MON_PAL_OVERRIDES + 1
	ret nc
	ld b, a
	ld hl, wMonPalOverrideEntries
	ld de, wMonPalOverrideIndexKeys
.loop
	ld a, [hl] ; unchanged persistent static key, NOT a runtime handle
	ld [de], a
	inc de
	xor a
	ld [de], a
	inc de
	push de
	ld de, MON_PAL_OVERRIDE_SIZE
	add hl, de
	pop de
	dec b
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

; Static gameplay adapter; BC (including editor variant) is preserved.
MonPalEdit_EntryPtr:
	push bc
	ld c, a
	ld b, 0
	call MonPalEdit_IndexEntryPtr
	pop bc
	ret

; BC = stable global key. Bank 5 selected. Never allocate or resolve handles.
; Carry if absent; otherwise HL = unchanged ten-byte entry. BC preserved.
MonPalEdit_IndexEntryPtr::
	ld a, b
	or c
	jr z, .none
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jr nc, .none
.ordinary
	ld a, [wMonPalOverrideCount]
	and a
	jr z, .none
	cp MAX_MON_PAL_OVERRIDES + 1
	jr nc, .none
	ld e, a
	ld d, 0
	ld hl, wMonPalOverrideIndexKeys
.loop
	ld a, [hli]
	cp c
	jr nz, .skip_high
	ld a, [hli]
	cp b
	jr z, .found
	jr .next
.skip_high
	inc hl
.next
	inc d
	dec e
	jr nz, .loop
.none
	scf
	ret
.found
	ld l, d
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

; BC (editor picture ID and variant) preserved; the key itself is global.
MonPalEdit_CurrentEntryPtr:
	push bc
	ld_word bc, wMonPalEditSpeciesIndex
	call MonPalEdit_IndexEntryPtr
	pop bc
	ret

; Create an entry for wCurPartySpecies if it does not have one. Returns
; carry if the store is full and the species is new.
MonPalEdit_EnsureEntry:
	ldh a, [rSVBK]
	push af
	ld a, [wCurPartySpecies]
	and a
	jr z, .full
	cp NUM_POKEMON + 1
	jr nc, .full
	ld b, a
	ld a, BANK(wMonPalOverrideSlots)
	ldh [rSVBK], a
	ld a, b
	ld [wMonPalEditSpeciesIndex], a
	xor a
	ld [wMonPalEditSpeciesIndex + 1], a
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
	ld c, b
	ld b, 0
	newfarcall GetSpeciesPalettePointer
	jr c, .bad_palette
	ld bc, 2 * PAL_COLOR_SIZE * 2
	call FarCopyBytes
	pop bc
	; Stable word key sidecar; persistent entry bytes retain their format.
	ld e, c
	ld d, 0
	ld hl, wMonPalOverrideIndexKeys
	add hl, de
	add hl, de
	ld [hl], b
	inc hl
	ld [hl], 0
.done
	pop af
	ldh [rSVBK], a
	and a
	ret

.bad_palette
	pop bc
	ld hl, wMonPalOverrideCount
	dec [hl]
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
	call MonPalEdit_CurrentEntryPtr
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
	call MonPalEdit_CurrentEntryPtr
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
