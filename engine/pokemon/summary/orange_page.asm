SummaryScreen_OrangePage:
; Met: where and when the mon was met at the bottom.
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
	ret z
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
	jmp PlaceString

.MetString:       db "Met:@"
.TradeString:     db "Trade@"
.HatchedString:   db "Hatched@"

.Times:
	db "Morn@"
	db "Day@"
	db "Nite@"
	db "Eve@"
