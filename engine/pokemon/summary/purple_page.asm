SummaryScreen_PurplePage:
; Ability: the dex entry's category on the right, and its text (up to 6
; lines of 18) in the bottom panel. The page's H-Blank steps scroll the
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
	ld a, b
	push af
	hlbgcoord 0, 0, wSummaryScreenWindowBuffer
	call PlaceFarString ; de = its "@"
	push de
	ld de, .MonString
	hlbgcoord 0, 1, wSummaryScreenWindowBuffer
	call PlaceString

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
	pop hl
	ld de, 1 + 2 + 2 ; "@", height, weight
	add hl, de
	ld d, h
	ld e, l
	pop af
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

	ld hl, SummaryScreenPurplePals
	jmp SummaryScreen_LoadPanelPals

.MonString:
	db "#mon@"
