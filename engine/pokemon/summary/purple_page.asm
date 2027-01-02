DEF PURPLE_PAGE_BUTTON_COLOR EQU palred 14 + palgreen 10 + palblue 24

SummaryScreen_GetMonAbilities:
; Return [wCurPartySpecies]'s (d = ability1, e = ability2) from SpeciesAbilities.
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
	ld de, 0
	ret
.in_range
	add hl, hl
	add hl, hl
	ld bc, SpeciesAbilities
	add hl, bc
	ld a, BANK(SpeciesAbilities)
	call GetFarWord ; l = ability1, h = ability2
	ld d, l
	ld e, h
	ret

SummaryScreen_PurplePage:
; Ability: where and when the mon was met on the right (.PlaceMet), with the
; Hidden Power type ("Core Trait", in Unown letters) under it once every Unown
; is caught; both named abilities and a 3-line description in the bottom panel.
; Pressing A toggles between Ability 1 and Ability 2 when a mon has two.
; The page's H-Blank steps scroll the background up 8 lines in rows 8 and 10
; (empty but for the side panel's border), so the bottom panel shows BG rows
; 13-18; wTilemap ends at row 17, so line 6 goes to BG row 18 through the
; window buffer's row 9 (see SummaryScreen_LoadPage).
	ld a, SUMMARY_TILE_OAM_ABILITY_TITLE
	call SummaryScreen_UpdateTabTitle
	ld a, SUMMARY_TAB_TITLE_Y - SUMMARY_PURPLE_SCROLL
	call SummaryScreen_SetTabTitleY

	call SummaryScreen_GetMonAbilities ; d = ab1, e = ab2
	; clamp selection to Ability 1 if the mon doesn't have a 2nd ability
	ld a, e
	and a
	jr nz, .have_pair
	ld hl, wStatsScreenFlags
	res SUMMARY_FLAGS_ABILITY_2_F, [hl]
.have_pair
	push de ; save (d = ab1, e = ab2)

	; determine selected ability ID -> c
	ld c, d
	ld a, [wStatsScreenFlags]
	bit SUMMARY_FLAGS_ABILITY_2_F, a
	jr z, .got_selected
	ld c, e
.got_selected

	; place 3-line description of ability c at rows 15-17, then shift down 1 row
	; into rows 16, 17, and BG row 18 (window buffer row SUMMARY_ROW_18_BUFFER)
	ld a, c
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

	; row 15: horizontal divider (cols 1..18), plus "1/2 [A]" / "2/2 [A]" if 2 abilities
	hlcoord 0, 15
	ld a, " "
	ld [hli], a
	ld bc, SCREEN_WIDTH - 2
	ld a, "─"
	rst ByteFill
	ld a, " "
	ld [hl], a

	pop de ; d = ab1, e = ab2
	push de
	ld a, e
	and a
	jr z, .draw_names
	ld de, .Hint1Of2
	ld a, [wStatsScreenFlags]
	bit SUMMARY_FLAGS_ABILITY_2_F, a
	jr z, .place_hint
	ld de, .Hint2Of2
.place_hint
	hlcoord 15, 15
	rst PlaceString
	; place the purple "A: Info" pill on the bottom border of the upper box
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
	pop de ; d = ab1, e = ab2
	push de
	; row 13: Ability 1 (or "None")
	ld a, d
	and a
	jr nz, .has_ab1
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr
	ld a, BANK(SpeciesAbilities)
	hlcoord 1, 13
	call PlaceFarString
	pop de
	jr .after_abilities

.has_ab1
	; cursor on row 13 if Ability 1 is selected (SUMMARY_FLAGS_ABILITY_2_F == 0)
	ld a, [wStatsScreenFlags]
	bit SUMMARY_FLAGS_ABILITY_2_F, a
	jr nz, .ab1_unselected
	ld a, "▶"
	ldcoord_a 1, 13
	hlcoord 1, 13, wAttrmap
	ld bc, SCREEN_WIDTH - 2
	ld a, SUMMARY_PAL_ABILITY_SEL
	rst ByteFill
.ab1_unselected
	pop de
	push de
	ld a, d
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr
	ld a, BANK(SpeciesAbilities)
	hlcoord 2, 13
	call PlaceFarString

	; row 14: Ability 2 (if present)
	pop de
	ld a, e
	and a
	jr z, .after_abilities
	push de
	ld a, [wStatsScreenFlags]
	bit SUMMARY_FLAGS_ABILITY_2_F, a
	jr z, .ab2_unselected
	ld a, "▶"
	ldcoord_a 1, 14
	hlcoord 1, 14, wAttrmap
	ld bc, SCREEN_WIDTH - 2
	ld a, SUMMARY_PAL_ABILITY_SEL
	rst ByteFill
.ab2_unselected
	pop de
	ld a, e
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

.Hint1Of2: db " 1/2@"
.Hint2Of2: db " 2/2@"

.AbilitySelPal:
	RGB 14, 10, 24
	RGB 31, 31, 31
	RGB 31, 31, 31
	RGB 31, 31, 31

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
	rst PlaceString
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
	jmp _PlaceString

.Trait:
; rows 3-4: "Core Trait" and the Hidden Power type, in Unown letters
	ld de, .TraitString
	hlbgcoord 0, 3, wSummaryScreenWindowBuffer
	rst PlaceString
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
