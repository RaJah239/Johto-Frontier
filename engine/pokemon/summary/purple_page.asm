SummaryScreen_PurplePage:
; Ability: where and when the mon was met on the right (.PlaceMet), with the
; Hidden Power type ("Core Trait", in Unown letters) under it once every Unown
; is caught; the dex text (up to 6 lines of 18) in the bottom panel.
; The page's H-Blank steps scroll the
; background up 8 lines in rows 8 and 10 (empty but for the side panel's
; border), so the bottom panel shows BG rows 13-18; wTilemap ends at row 17,
; so line 6 goes to BG row 18 through the window buffer's row 9 (see
; SummaryScreen_LoadPage).
	ld a, SUMMARY_TILE_OAM_ABILITY_TITLE
	call SummaryScreen_UpdateTabTitle
	ld a, SUMMARY_TAB_TITLE_Y - SUMMARY_PURPLE_SCROLL
	call SummaryScreen_SetTabTitleY

	ld a, [wBaseDexNo]
	ld b, a
	farcall GetDexEntryPointer
	; the text: past the category, its "@", the height and the weight
	ld h, d
	ld l, e
.skip_category
	ld a, b
	call GetFarByte
	inc hl
	cp "@"
	jr nz, .skip_category
	ld de, 2 + 2
	add hl, de
	push hl
	push bc ; b = its bank

	; the text: placed from row 12 (whose frame is kept in the window
	; buffer's unused row 8), then line 6 to row 9 and lines 1-5 a row down
	hlcoord 0, 12
	ld de, wSummaryScreenWindowBuffer + 8 * BG_MAP_WIDTH
	ld bc, SCREEN_WIDTH
	call CopyBytes
	hlcoord 0, 12
	ld bc, SCREEN_WIDTH
	ld a, " "
	call ByteFill
	pop bc
	pop de
	ld a, b
	hlcoord 1, 12
	call PlaceFarString
	hlcoord 0, 17
	ld de, wSummaryScreenWindowBuffer + SUMMARY_ROW_18_BUFFER * BG_MAP_WIDTH
	ld bc, SCREEN_WIDTH
	call CopyBytes
for row, 16, 11, -1
	hlcoord 0, row
	decoord 0, row + 1
	ld bc, SCREEN_WIDTH
	call CopyBytes
endr
	ld hl, wSummaryScreenWindowBuffer + 8 * BG_MAP_WIDTH
	decoord 0, 12
	ld bc, SCREEN_WIDTH
	call CopyBytes

	call .PlaceMet
	ld de, EVENT_CAUGHT_ALL_UNOWN
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	call nz, .Trait
	ld hl, SummaryScreenPurplePals
	jmp SummaryScreen_LoadPanelPals

.PlaceMet:
; rows 0-1: where the mon was met (a row each side of its name's <BSP>);
; row 2: the level (or hatched) and time of day, if known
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
	hlbgcoord 0, 0, wSummaryScreenWindowBuffer
	push hl ; the row
.location_loop
	ld a, [de]
	inc de
	cp "@"
	jr z, .location_done
	cp "<BSP>"
	jr z, .next_row
	ld [hli], a
	jr .location_loop
.next_row
	pop hl
	ld bc, BG_MAP_WIDTH
	add hl, bc
	push hl
	jr .location_loop
.location_done
	pop hl
	hlbgcoord 0, 2, wSummaryScreenWindowBuffer

	ld a, [wTempMonCaughtLevel]
	and a
	ret z
	cp CAUGHT_EGG_LEVEL
	jr nz, .level
	push hl
	ld de, .HatchedString
	call PlaceString
	pop hl
	ld bc, 8
	add hl, bc
	jr .time
.level
	ld [wTextDecimalByte], a
	ld [hl], "<LV>"
	inc hl
	push hl
	ld de, wTextDecimalByte
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	pop hl
	ld bc, 4
	add hl, bc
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
	jmp PlaceString

.Trait:
; rows 3-4: "Core Trait" and the Hidden Power type, in Unown letters
	ld de, .TraitString
	hlbgcoord 0, 3, wSummaryScreenWindowBuffer
	call PlaceString
	ld a, [wTempMonHiddenPowerType]
	ld [wNamedObjectIndex], a
	farcall GetTypeName
	; each letter's tile to sScratch, in the order of SUMMARY_TILE_UNOWN's
	ld a, BANK(sScratch)
	call OpenSRAM
	debgcoord 0, 4, wSummaryScreenWindowBuffer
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
	; rest to SUMMARY_TILE_UNOWN_2 (in VRAM bank 0)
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

.TradeString:   db "Trade@"
.HatchedString: db "Hatched@"
.TraitString:   db "Core Trait@"

.Times:
	db "Morn@"
	db "Day@"
	db "Nite@"
	db "Eve@"
