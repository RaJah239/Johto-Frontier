SummaryScreen_OrangePage:
; Met: on the right, the Hidden Power type ("Core Trait", in Unown letters)
; once every Unown is caught, and the EVs once EVENT_UNLOCK_STAT_SCREEN_EFFORT_
; VALUES is set; where and when the mon was met at the bottom.
	ld a, SUMMARY_TILE_OAM_MET_TITLE
	call SummaryScreen_UpdateTabTitle
	ld hl, SummaryScreenOrangePals
	call SummaryScreen_LoadPanelPals

	; location
	ld de, .MetString
	hlcoord 1, 13
	call PlaceString
	ld de, .TradeString
	ld a, [wTempMonCaughtLocation]
	and CAUGHT_LOCATION_MASK
	jr z, .place_location
	cp LANDMARK_EVENT
	jr z, .place_location
	cp LANDMARK_GIFT
	jr z, .place_location
	ld e, a
	farcall GetLandmarkName
	ld de, wStringBuffer1
.place_location
	hlcoord 6, 13
	call PlaceString

	; level (or hatched) and time of day; nothing if unknown
	ld a, [wTempMonCaughtLevel]
	and a
	jr z, .core_trait
	cp CAUGHT_EGG_LEVEL
	jr nz, .level
	ld de, .HatchedString
	hlcoord 1, 15
	call PlaceString
	hlcoord 9, 15
	jr .time
.level
	ld [wTextDecimalByte], a
	hlcoord 1, 15
	ld [hl], "<LV>"
	inc hl
	ld de, wTextDecimalByte
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	hlcoord 6, 15
.time
	push hl
	ld a, [wTempMonCaughtTime]
	and CAUGHT_TIME_MASK
	rlca
	rlca
	dec a
	maskbits NUM_DAYTIMES
	ld hl, .Times
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	call PlaceString

.core_trait
	ld de, EVENT_CAUGHT_ALL_UNOWN
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	call nz, .CoreTrait

	ld de, EVENT_UNLOCK_STAT_SCREEN_EFFORT_VALUES
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ret z
	; fallthrough

.EVs:
; rows 2-5: three labels, then their values, twice
	ld de, .EVLabels1
	hlbgcoord 0, 2, wSummaryScreenWindowBuffer
	call PlaceString
	ld de, .EVLabels2
	hlbgcoord 0, 4, wSummaryScreenWindowBuffer
	call PlaceString
	ld a, [wTempMonHPEV]
	hlbgcoord 0, 3, wSummaryScreenWindowBuffer
	call .PrintEV
	ld a, [wTempMonAtkEV]
	hlbgcoord 4, 3, wSummaryScreenWindowBuffer
	call .PrintEV
	ld a, [wTempMonDefEV]
	hlbgcoord 8, 3, wSummaryScreenWindowBuffer
	call .PrintEV
	ld a, [wTempMonSpdEV]
	hlbgcoord 0, 5, wSummaryScreenWindowBuffer
	call .PrintEV
	ld a, [wTempMonSpclAtkEV]
	hlbgcoord 4, 5, wSummaryScreenWindowBuffer
	call .PrintEV
	ld a, [wTempMonSpclDefEV]
	hlbgcoord 8, 5, wSummaryScreenWindowBuffer
	; fallthrough

.PrintEV:
; a at hl, or three stars at MAX_EV
	cp MAX_EV
	jr z, .max_ev
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, 1, 3
	jmp PrintNum

.max_ev
	ld de, .MaxEVString
	jmp PlaceString

.CoreTrait:
; rows 0-1: the Hidden Power type, in Unown letters
	ld de, .CoreTraitString
	hlbgcoord 0, 0, wSummaryScreenWindowBuffer
	call PlaceString
	ld a, [wTempMonHiddenPowerType]
	ld [wNamedObjectIndex], a
	farcall GetTypeName
	; each letter's tile to sScratch, in the order of SUMMARY_TILE_UNOWN's
	ld a, BANK(sScratch)
	call OpenSRAM
	ld hl, wStringBuffer1
	hlbgcoord 1, 1, wSummaryScreenWindowBuffer
	ld d, h
	ld e, l
	ld hl, wStringBuffer1
	ld c, 0
.letter
	ld a, [hli]
	cp "@"
	jr z, .load_letters
	push hl
	push de
	push bc
	and %11011111 ; uppercase
	sub "A"
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, UnownFont
	add hl, de
	push hl
	ld l, c
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, sScratch
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld bc, 1 tiles
	ld a, BANK(UnownFont)
	call FarCopyBytes
	pop bc
	pop de
	ld a, c
	call .UnownTile
	ld [de], a
	inc de
	pop hl
	inc c
	ld a, c
	cp SUMMARY_UNOWN_TILES
	jr c, .letter

.load_letters
	; c letters: the first SUMMARY_UNOWN_TILES_1 to SUMMARY_TILE_UNOWN, the
	; rest to SUMMARY_TILE_UNOWN_2 (in VRAM bank 0: SwitchPage leaves 1)
	xor a
	ldh [rVBK], a
	ld a, c
	sub SUMMARY_UNOWN_TILES_1
	push af
	jr c, .got_count
	ld c, SUMMARY_UNOWN_TILES_1
.got_count
	ld de, sScratch
	ld hl, vTiles2 tile SUMMARY_TILE_UNOWN
	ld b, BANK(@) ; from SRAM: any
	call Request2bpp
	pop af
	jr c, .done_letters
	jr z, .done_letters
	ld c, a
	ld de, sScratch + SUMMARY_UNOWN_TILES_1 tiles
	ld hl, vTiles2 tile SUMMARY_TILE_UNOWN_2
	ld b, BANK(@)
	call Request2bpp
.done_letters
	jmp CloseSRAM

.UnownTile:
; a = letter's index: its tile
	cp SUMMARY_UNOWN_TILES_1
	jr nc, .second_run
	add SUMMARY_TILE_UNOWN
	ret
.second_run
	add SUMMARY_TILE_UNOWN_2 - SUMMARY_UNOWN_TILES_1
	ret
.MetString:       db "Met:@"
.TradeString:     db "Trade@"
.HatchedString:   db "Hatched@"
.CoreTraitString: db "Core Trait/@"
.EVLabels1:       db "HP  Atk Def@"
.EVLabels2:       db "Spe SpA SpD@"
.MaxEVString:     db "<star><star><star>@"

.Times:
	db "Morn@"
	db "Day@"
	db "Nite@"
	db "Eve@"
