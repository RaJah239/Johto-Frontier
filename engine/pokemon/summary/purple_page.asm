DEF PURPLE_PAGE_BUTTON_COLOR EQU palred 14 + palgreen 10 + palblue 24

SummaryScreen_GetMonAbilities:
; Copy [wCurPartySpecies]'s up to 4 abilities into wStringBuffer2 (packed, 0-padded).
; Return a = ability count (0..4).
	ld a, [wCurPartySpecies]
	call GetPokemonIndexFromID
	ld a, h
	cp HIGH(NUM_POKEMON + 1)
	jr c, .in_range
	jr nz, .none
	ld a, l
	cp LOW(NUM_POKEMON + 1)
	jr c, .in_range
.none
	ld hl, wStringBuffer2
	ld bc, MAX_SPECIES_ABILITIES
	xor a
	rst ByteFill
	ret
.in_range
	add hl, hl
	add hl, hl
	add hl, hl ; index * 8
	ld bc, SpeciesAbilities + SPECIES_ABILITY_1
	add hl, bc
	ld de, wStringBuffer2
	ld bc, MAX_SPECIES_ABILITIES
	ld a, BANK(SpeciesAbilities)
	call FarCopyBytes
	ld hl, wStringBuffer2
	lb bc, MAX_SPECIES_ABILITIES, 0
.count
	ld a, [hli]
	and a
	jr z, .done_count
	inc c
	dec b
	jr nz, .count
.done_count
	ld a, c
	ret

SummaryScreen_PurplePage:
; Ability: where and when the mon was met on the right (.PlaceMet), with the
; Hidden Power type ("Core Trait", in Unown letters) under it once every Unown
; is caught; paged 2-row named ability list (up to 4) + 3-line description in
; the bottom panel. Pressing A cycles 1..N when a mon has 2-4 abilities.
	ld a, SUMMARY_TILE_OAM_ABILITY_TITLE
	call SummaryScreen_UpdateTabTitle
	ld a, SUMMARY_TAB_TITLE_Y - SUMMARY_PURPLE_SCROLL
	call SummaryScreen_SetTabTitleY

	call SummaryScreen_GetMonAbilities ; a = count (0..4), wStringBuffer2 = ab0..ab3
	ld b, a ; b = count
	ld hl, wSummaryScreenAbilityIdx
	ld a, [hl]
	cp b
	jr c, .idx_ok
	xor a
	ld [hl], a
.idx_ok
	ld c, a ; c = sel (0..3)
	push bc ; save b = count, c = sel

	; selected ability ID -> a (0 if count == 0)
	ld a, b
	and a
	jr z, .got_sel_id
	ld hl, wStringBuffer2
	ld e, c
	ld d, 0
	add hl, de
	ld a, [hl]
.got_sel_id
	; place 3-line description at rows 15-17, then shift down 1 row into
	; rows 16, 17, and BG row 18 (window buffer row SUMMARY_ROW_18_BUFFER)
	ld hl, AbilityDescPointers
	call .GetAbilityTextPtr ; de = string pointer in BANK(SpeciesAbilities)
	ld a, BANK(SpeciesAbilities)
	hlcoord 1, 15
	call PlaceFarString

	hlcoord 0, 17
	ld de, wSummaryScreenWindowBuffer + SUMMARY_ROW_18_BUFFER * BG_MAP_WIDTH
	ld bc, SCREEN_WIDTH
	rst CopyBytes
	hlcoord 0, 16
	decoord 0, 17
	ld bc, SCREEN_WIDTH
	rst CopyBytes
	hlcoord 0, 15
	decoord 0, 16
	ld bc, SCREEN_WIDTH
	rst CopyBytes

	; row 15: horizontal divider (cols 1..18)
	hlcoord 0, 15
	ld a, " "
	ld [hli], a
	ld bc, SCREEN_WIDTH - 2
	ld a, "─"
	rst ByteFill
	ld a, " "
	ld [hl], a

	pop bc ; b = count, c = sel
	push bc
	ld a, b
	cp 2
	jr c, .draw_names
	; " X/N" at (15, 15) and purple "A: Info" pill on upper box's bottom border
	hlcoord 15, 15
	ld a, " "
	ld [hli], a
	ld a, c
	add "1"
	ld [hli], a
	ld a, "/"
	ld [hli], a
	ld a, b
	add "0"
	ld [hl], a
	ld c, SUMMARY_TILE_OAM_A_INFO
	ld de, PURPLE_PAGE_BUTTON_COLOR
	call SummaryScreen_PlaceAButton
	ld hl, wSummaryScreenOAMSprite21
	ld de, OBJ_SIZE
	ld b, 4
.shift_button
	ld a, [hl]
	sub SUMMARY_PURPLE_SCROLL
	ld [hl], a
	add hl, de
	dec b
	jr nz, .shift_button

.draw_names
	pop bc ; b = count, c = sel
	ld a, b
	and a
	jr nz, .has_abilities
	; 0 abilities: "None"
	xor a
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr
	ld a, BANK(SpeciesAbilities)
	hlcoord 1, 13
	call PlaceFarString
	jr .after_abilities

.has_abilities
	; page base = sel & ~1 (0 for sel 0..1, 2 for sel 2..3)
	push bc
	bit 0, c
	jr nz, .row0_unselected
	ld a, "▶"
	ldcoord_a 1, 13
	hlcoord 1, 13, wAttrmap
	ld bc, SCREEN_WIDTH - 2
	ld a, SUMMARY_PAL_ABILITY_SEL
	rst ByteFill
.row0_unselected
	pop bc
	push bc
	ld a, c
	and ~1 ; base
	ld hl, wStringBuffer2
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr
	ld a, BANK(SpeciesAbilities)
	hlcoord 2, 13
	call PlaceFarString

	; row 14: base + 1 (if base + 1 < count)
	pop bc ; b = count, c = sel
	ld a, c
	and ~1
	inc a ; base + 1
	cp b
	jr nc, .after_abilities
	push af ; save base + 1
	bit 0, c
	jr z, .row1_unselected
	ld a, "▶"
	ldcoord_a 1, 14
	hlcoord 1, 14, wAttrmap
	ld bc, SCREEN_WIDTH - 2
	ld a, SUMMARY_PAL_ABILITY_SEL
	rst ByteFill
.row1_unselected
	pop af ; base + 1
	ld hl, wStringBuffer2
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr
	ld a, BANK(SpeciesAbilities)
	hlcoord 2, 14
	call PlaceFarString

.after_abilities
	call .PlaceMet
	ld de, EVENT_CAUGHT_ALL_UNOWN
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	call nz, .Trait
	ld hl, .TraitHeaderPal
	ld de, wSummaryScreenPals palette SUMMARY_PAL_TRAIT_HEADER
	ld bc, 1 palettes
	rst CopyBytes
	ld hl, .AbilitySelPal
	ld de, wSummaryScreenPals palette SUMMARY_PAL_ABILITY_SEL
	ld bc, 1 palettes
	rst CopyBytes
	ld hl, SummaryScreenPurplePals
	jmp SummaryScreen_LoadPanelPals

.GetAbilityTextPtr:
; In: a = ABILITY_*, hl = AbilityNamePointers or AbilityDescPointers.
; Out: de = string address in BANK(SpeciesAbilities).
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, BANK(SpeciesAbilities)
	call GetFarWord
	ld d, h
	ld e, l
	ret

.TraitHeaderPal:
	RGB 30, 29, 31
	RGB 24, 21, 31
	RGB 31, 31, 31
	RGB 14, 10, 24

.AbilitySelPal:
	RGB 14, 10, 24
	RGB 31, 31, 31
	RGB 31, 31, 31
	RGB 31, 31, 31

.PlaceMet:
; rows 0-1: where the mon was met (centered, a row each side of its <BSP>);
; row 2: "<Time> at <LV><Level>" (or "<Time> Hatched"), centered, if known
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
	call .PlaceCenteredLine
	cp "<BSP>"
	jr nz, .location_done
	hlbgcoord 0, 1, wSummaryScreenWindowBuffer
	call .PlaceCenteredLine
.location_done
	ld a, [wTempMonCaughtLevel]
	and a
	ret z

	; build "<Time> at <LV><Level>" or "<Time> Hatched" in wStringBuffer1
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
	ld hl, wStringBuffer1
	call .AppendString

	ld a, [wTempMonCaughtLevel]
	cp CAUGHT_EGG_LEVEL
	jr nz, .level
	ld de, .HatchedString
	call .AppendString
	jr .place_met_row
.level
	ld [wTextDecimalByte], a
	ld de, .AtLevelString
	call .AppendString
	ld de, wTextDecimalByte
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
.place_met_row
	ld [hl], "@"
	ld de, wStringBuffer1
	hlbgcoord 0, 2, wSummaryScreenWindowBuffer
	jr .PlaceCenteredLine

.AppendString:
; Copy "@"-terminated string from de to hl; leave hl pointing at the end.
	ld a, [de]
	inc de
	cp "@"
	ret z
	ld [hli], a
	jr .AppendString

.PlaceCenteredLine:
; Place one line from de centered on 12-tile row hl (stops at "@" or "<BSP>").
; Out: de = byte after terminator, a = terminator.
	push hl
	push de
	ld b, 0
.len_loop
	ld a, [de]
	inc de
	cp "@"
	jr z, .got_len
	cp "<BSP>"
	jr z, .got_len
	inc b
	jr .len_loop
.got_len
	pop de
	pop hl
	ld a, b
	call .CenterOffset
.copy_loop
	ld a, [de]
	inc de
	cp "@"
	ret z
	cp "<BSP>"
	ret z
	ld [hli], a
	jr .copy_loop

.CenterOffset:
; In: a = length, hl = start of 12-tile row. Out: hl += max(0, (12 - a) / 2).
	ld c, a
	ld a, 12
	sub c
	ret c
	srl a
	add l
	ld l, a
	ret nc
	inc h
	ret

.Trait:
; rows 3-4: "── Trait ───" divider and centered Hidden Power type in Unown letters
	ld de, .TraitString
	hlbgcoord 0, 3, wSummaryScreenWindowBuffer
	rst PlaceString
	hlbgcoord 16 + 0, 3, wSummaryScreenWindowBuffer
	ld bc, 12
	ld a, SUMMARY_PAL_TRAIT_HEADER
	rst ByteFill
	ld a, [wTempMonHiddenPowerType]
	ld [wNamedObjectIndex], a
	farcall GetTypeName
	; center the Unown letters in row 4 (up to SUMMARY_UNOWN_TILES)
	ld hl, wStringBuffer1
	ld b, 0
.trait_len
	ld a, [hli]
	cp "@"
	jr z, .got_trait_len
	inc b
	ld a, b
	cp SUMMARY_UNOWN_TILES
	jr c, .trait_len
.got_trait_len
	hlbgcoord 0, 4, wSummaryScreenWindowBuffer
	ld a, b
	call .CenterOffset
	ld d, h
	ld e, l
	; each letter's tile to sScratch, in the order of SUMMARY_TILE_UNOWN's
	ld a, BANK(sScratch)
	call OpenSRAM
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
.HatchedString: db " Hatched@"
.AtLevelString: db " at <LV>@"
.TraitString:   db "── Trait ───@"

.Times:
	db "Morn@"
	db "Day@"
	db "Nite@"
	db "Eve@"
