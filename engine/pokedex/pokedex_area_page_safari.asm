;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; SAFARI ZONE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; The Safari Game's SafariZoneMons (data/wild/safari_mons.asm), three rows per
; area (DexSafariRow): its land list by time of day, its surf list and its rods.
; wPokedexStatus is the page's first row.

Dex_Check_safari:
; a = 0 if [wCurSpecies] is in a Safari Zone list, else 1
	xor a
	call Dex_SafariFindRow
	ld a, 0 ; no-optimize a = 0 (flags used)
	adc a
	ret

Dex_SafariFindRow:
; the first row from row a with [wCurSpecies] in it: carry if none, else a =
; the row, with the rest as DexSafariRow returns it
.loop
	push af
	farcall DexSafariRow
	jr c, .none
	jr nz, .found
	pop af
	inc a
	jr .loop

.none
	pop af
	scf
	ret

.found
	pop af
	and a ; no carry
	ret

Pokedex_DetailedArea_safari:
	ld a, [wPokedexStatus]
	call Dex_SafariFindRow
	jmp c, Pokedex_Skip_Empty_Area_Category

	ld de, .safari_text
	ld hl, .zone_text
	call Print_Category_text

	xor a
	ld [wPokedexEvoStage2], a ; lines printed
	ld a, [wPokedexStatus]
.loop
	call Dex_SafariFindRow
	jr c, .reached_end
	ld [wPokedexStatus], a
	ld a, [wPokedexEvoStage2]
	cp MAX_LINES_PRINTED_PER_PAGE
	jr z, .next_page ; the next page starts at this row
	call Dex_PrintSafariRow
	ld hl, wPokedexEvoStage2
	inc [hl]
	inc [hl]
	ld a, [wPokedexStatus]
	inc a
	jr .loop

.next_page
	call DexEntry_IncPageNum
	xor a
	ret

.reached_end
	ld a, [wPokedexEntryType]
	inc a
	call DexEntry_NextCategory
	xor a
	ret

.safari_text:
	db "Safari    @"
.zone_text:
	db " Zone    @"

Dex_PrintSafariRow:
; At line [wPokedexEvoStage2]: the area's name (map_id hl), then the chances
; b, e and d of row kind c (DexSafariRow): by time of day, surfing or by rod.
	push bc
	push de
	ld d, h
	ld e, l
	farcall GetMapGroupNum_Name ; de = the name
	call .Line
	ld a, BANK(MapGroupNum_Names)
	call PlaceFarString
	call .Line
	ld bc, SCREEN_WIDTH
	add hl, bc ; column 2 of the next line
	pop de
	pop bc
	ld a, c
	assert DEX_SAFARI_ROW_LAND == 0 && DEX_SAFARI_ROW_SURF == 1 && DEX_SAFARI_ROW_RODS == 2
	dec a
	jr z, .surf
	push de ; e = the second chance, d = the third
	ld de, .TimeIcons
	inc a
	jr z, .got_icons
	ld de, .RodIcons
.got_icons
	ld a, [de]
	inc de
	push de
	call .Slot ; b
	pop de
	pop bc
	push bc
	ld b, c
	ld a, [de]
	inc de
	push de
	call .Slot ; e
	pop de
	pop bc ; b = the third chance
	ld a, [de]
	jr .Slot ; d

.surf
	push de
	push hl
	ld de, .surfing_text
	rst PlaceString
	pop hl
	ld bc, 7
	add hl, bc ; under the day's chance
	pop bc
	ld b, c
	jr .Chance

.Slot:
; tile a, then chance b (%), at hl; hl moves on 6 tiles
	ld [hli], a
	; fallthrough
.Chance:
; chance b (%) at hl: three digits, then "%"; hl moves on 5 tiles
	push hl
	ld a, b
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, 1, 3
	call PrintNum
	pop hl
	inc hl
	inc hl
	inc hl
	ld [hl], "<%>"
	inc hl
	inc hl
	ret

.Line:
; hl = column 2 of line [wPokedexEvoStage2]
	push bc
	ld a, [wPokedexEvoStage2]
	ld c, a
	hlcoord 2, 9
	call DexEntry_adjusthlcoord
	pop bc
	ret

.TimeIcons:
	db AREA_MORN_ICON, AREA_DAY_ICON, AREA_NITE_ICON
.RodIcons:
	db "O", "G", "S" ; Old, Good, Super Rod
.surfing_text:
	db "Surfing@"
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; SAFARI ZONE END ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
