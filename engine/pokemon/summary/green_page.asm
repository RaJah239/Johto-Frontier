SummaryScreen_GreenPage:
; Moves and their PP on the right, each with its type icon; the held item's
; icon over the level, its name and description at the bottom. A shows a
; move's info (SummaryScreen_MoveInfoLoop).
	ld a, SUMMARY_TILE_OAM_ITEM_TITLE
	call SummaryScreen_UpdateTabTitle
	ld hl, SummaryScreenGreenPals
	call SummaryScreen_LoadPanelPals
	call .PlaceItemText
	call .ReplaceLevelGenderWithItemIcon
	call .PrintMoves
	; fallthrough

.PlaceAInfo:
; "A: Info" sprites on the bottom panel's frame
	ld hl, wSummaryScreenOAMSprite21
	lb bc, 132, SUMMARY_TILE_OAM_A_INFO
.a_info_loop
	ld a, SUMMARY_TAB_TITLE_Y
	ld [hli], a
	ld a, b
	ld [hli], a
	add 8
	ld b, a
	ld a, c
	ld [hli], a
	inc c
	ld a, SUMMARY_PAL_A_INFO
	ld [hli], a
	ld a, c
	cp SUMMARY_TILE_OAM_A_INFO + 4
	jr nz, .a_info_loop
	ret

.ReplaceLevelGenderWithItemIcon:
	ld a, [wTempMonItem]
	and a
	ret z
	hlcoord 2, 8
	ld de, SCREEN_WIDTH - 3
	lb bc, 3, 3
	ld a, SUMMARY_TILE_ITEM
.item_icon_loop
	ld [hli], a
	inc a
	dec c
	jr nz, .item_icon_loop
	ld c, 3
	add hl, de
	dec b
	jr nz, .item_icon_loop
	ld a, " "
	ldcoord_a 1, 9
	ldcoord_a 5, 9
	ret

.PlaceItemText:
	hlcoord 0, 13
	lb bc, 5, SCREEN_WIDTH
	call ClearBox
	ld de, .NoHeldItemString
	ld a, [wTempMonItem]
	and a
	jr z, .place_item_name
	ld [wNamedObjectIndex], a
	call GetItemName
.place_item_name
	hlcoord 1, 13
	call PlaceString
	ld a, [wTempMonItem]
	and a
	ret z
	ld [wCurSpecies], a
	decoord 1, 15
	farcall PrintItemDescription
	jmp SummaryScreen_FixDescriptionLine2

.PrintMoves:
; names in rows 0, 2, 4 and 6, PP below each
	ld hl, wTempMonMoves
	ld de, wListMoves_MoveIndicesBuffer
	ld bc, NUM_MOVES
	call CopyBytes
	hlbgcoord 0, 0, wSummaryScreenWindowBuffer
	ld a, BG_MAP_WIDTH * 2
	ld [wListMovesLineSpacing], a
	predef ListMoves
	hlbgcoord 4, 1, wSummaryScreenWindowBuffer
	ld a, BG_MAP_WIDTH * 2
	ld [wListMovesLineSpacing], a
	predef ListMovePP
	; ListMovePP's PP glyph ($3e twice) is the old stats screen's: use the
	; 3-tile "PP" (SummaryScreen_LoadFont), before each move's numbers
	hlbgcoord 4, 1, wSummaryScreenWindowBuffer
	ld de, BG_MAP_WIDTH * 2 - 2
	ld b, NUM_MOVES
.pp_glyphs
	ld a, [hl]
	cp SUMMARY_TILE_ARROW
	jr nz, .no_pp_glyph
	ld a, SUMMARY_TILE_PP
	ld [hli], a
	ld a, SUMMARY_TILE_PP_2
	ld [hli], a
	inc a
	ld [hl], a
	jr .next_pp_glyph
.no_pp_glyph
	inc hl
	inc hl
.next_pp_glyph
	add hl, de
	dec b
	jr nz, .pp_glyphs

	; type icons: sprites over a BG tab beside each PP
for n, NUM_MOVES
	ld a, [wSummaryScreenMoveCount]
	cp n + 1
	ret c
	ld a, [wSummaryScreenTypes + 2 + n]
	ld d, VRAM_BANK_1 | (2 + n)
	lb bc, 8 + 8 * 8, SUMMARY_MOVE_TYPE_Y + n * 20
	ld hl, wSummaryScreenOAMSprite{02d:NUM_SUMMARY_PAGES} + n * 4 * OBJ_SIZE
	call SummaryScreen_PlaceTypeOBJ
	debgcoord 0, 1 + n * 2, wSummaryScreenWindowBuffer
	call SummaryScreen_PlaceTypeBG
endr
	ret

.NoHeldItemString:
	db "No held item@"

SummaryScreen_ShowMove:
; The arrow on move [wSummaryScreenPage] (and the swap arrow on
; [wSummaryMoveSwap] unless -1), and its info at the bottom.
	call SummaryScreen_ClearSwapArrow
	ld a, [wSummaryMoveSwap]
	cp -1
	jr z, .no_swap_arrow
	call .ArrowY
	ld b, SUMMARY_MOVE_ARROW_X
	call SummaryScreen_PlaceSwapArrow
.no_swap_arrow
	ld a, [wSummaryScreenPage]
	call .ArrowY
	ld b, SUMMARY_MOVE_ARROW_X
	call SummaryScreen_PlaceArrow

	hlcoord 0, 13
	lb bc, 5, SCREEN_WIDTH
	call ClearBox
	ld a, [wSummaryScreenPage]
	ld e, a
	ld d, 0
	ld hl, wTempMonMoves
	add hl, de
	ld a, [hl]
	ld [wCurSpecies], a
	ld b, a
	farcall SummaryScreen_LoadCategoryIcon
	hlcoord 1, 13
	ld a, SUMMARY_TILE_CATEGORY
	ld [hli], a
	inc a
	ld [hl], a
	ld de, .PowString
	hlcoord 4, 13
	call PlaceString
	ld de, .AccString
	hlcoord 12, 13
	call PlaceString

	ld a, [wCurSpecies]
	newfarcall MoveData_GetPower
	hlcoord 8, 13
	cp 2
	jr c, .no_power
	call .PrintByte
	jr .accuracy
.no_power
	call .PlaceDashes
.accuracy
	; as the move details screen outside battle: --- for sure hits
	ld a, [wTempMonSpecies]
	newfarcall SpeciesHasNoGuard
	jr c, .no_accuracy
	ld a, [wCurSpecies]
	ld b, a
	ld a, [wTempMonSpecies]
	newfarcall SpeciesHasSureHitAbility
	jr c, .no_accuracy
	ld a, [wCurSpecies]
	newfarcall MoveData_GetEffect
	ld hl, PerfectAccuracyEffects
	call IsInByteArray
	jr c, .no_accuracy
	ld a, [wCurSpecies]
	newfarcall MoveData_GetAccuracy
	call ConvertPercentages
	hlcoord 15, 13
	call .PrintByte
	ld [hl], "<%>"
	jr .description
.no_accuracy
	hlcoord 15, 13
	call .PlaceDashes
.description
	call .Eff
	hlcoord 1, 15
	predef PrintMoveDescription
	jr SummaryScreen_FixDescriptionLine2

.Eff:
; the effect chance in the Eff tab (SummaryScreen_EffTab)
	ld de, .EffString
	hlcoord SUMMARY_EFF_TAB_X + 1, 12
	call PlaceString
	ld a, [wCurSpecies]
	newfarcall MoveData_GetChance
	and a
	jr z, .no_chance
	call ConvertPercentages
	hlcoord SUMMARY_EFF_TAB_X + 5, 12
	call .PrintByte
	ld [hl], "<%>"
	ret
.no_chance
	hlcoord SUMMARY_EFF_TAB_X + 5, 12
	call .PlaceDashes
	ldcoord_a " ", SUMMARY_EFF_TAB_X + 8, 12
	ret

.ArrowY:
; a = move: c = its arrow's y
	ld c, a
	add a
	add a
	add c ; * 5
	add a
	add a ; * 20
	add SUMMARY_MOVE_ARROW_Y
	ld c, a
	ret

.PrintByte:
; a at hl, 3 digits
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, 1, 3
	jmp PrintNum

.PlaceDashes:
	ld de, .Dashes
	jmp PlaceString

.Dashes:    db "---@"
.PowString: db "Pow@"
.AccString: db "Acc@"
.EffString: db "Eff@"

SummaryScreen_FixDescriptionLine2:
; Move descriptions break with "<LINE>", to row 16, which the bottom panel
; shows only half of (see SummaryScreen_SwitchPage): move it to row 17.
	hlcoord 1, 16
	ld a, [hl]
	cp " "
	ret z
	decoord 1, 17
	ld bc, SCREEN_WIDTH - 2
	call CopyBytes
	hlcoord 1, 16
	ld bc, SCREEN_WIDTH - 2
	ld a, " "
	jmp ByteFill

SummaryScreen_MoveInfoLoop:
; Up/down pick a move, A or Select swap two (party mons outside battle),
; B cancels a swap or goes back to the page.
	ld a, SUMMARY_TILE_OAM_MOVE_TITLE
	call SummaryScreen_UpdateTabTitle
	ld a, -1
	ld [wSummaryMoveSwap], a
	xor a
	ld [wSummaryScreenPage], a
	; OBJ palette 7 holds the arrows' bottom halves (the caught ball's
	; colors on the pink page)
	call SummaryScreen_LoadArrowPal
	call SummaryScreen_EffTab
	call SummaryScreen_ShowMove
	call SummaryScreen_UpdateGFX
.loop
	call SummaryScreen_DoAnim
	call .Joypad
	jr .loop

.Joypad:
	call GetJoypad
	ldh a, [hJoyPressed]
	bit B_BUTTON_F, a
	jr nz, .b_button
	and A_BUTTON | SELECT
	jr nz, .swap
	ldh a, [hJoyPressed]
	bit D_UP_F, a
	jr nz, .d_up
	bit D_DOWN_F, a
	ret z
	ld a, [wSummaryScreenPage]
	inc a
	ld hl, wSummaryScreenMoveCount
	cp [hl]
	jr c, .set_move
	xor a
	jr .set_move

.d_up
	ld a, [wSummaryScreenPage]
	dec a
	bit 7, a
	jr z, .set_move
	ld a, [wSummaryScreenMoveCount]
	dec a
.set_move
	ld [wSummaryScreenPage], a
	call SummaryScreen_ShowMove
	jmp SummaryScreen_UpdateGFX

.b_button
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ld a, [wSummaryMoveSwap]
	inc a
	jr z, .quit
	ld a, -1
	ld [wSummaryMoveSwap], a
	call SummaryScreen_ClearSwapArrow
	jmp SummaryScreen_UpdateGFX

.quit
	pop af ; leave SummaryScreen_MoveInfoLoop
	call SummaryScreen_ClearEffTab
	farcall LoadSummaryCaughtBall
	farcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	jmp SummaryScreen_LoadPage

.swap
	ld a, [wBattleMode]
	ld b, a
	ld a, [wLinkMode]
	or b
	ret nz
	ld a, [wMonType]
	and a ; PARTYMON
	ret nz
	ld a, [wSummaryMoveSwap]
	inc a
	jr nz, .do_swap
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ld a, [wSummaryScreenPage]
	ld [wSummaryMoveSwap], a
	call SummaryScreen_ShowMove
	jr SummaryScreen_UpdateGFX

.do_swap
	dec a
	ld b, a
	ld a, [wSummaryScreenPage]
	ld c, a
	cp b
	jr z, .end_swap
	push bc
	ld hl, wTempMonMoves
	call .SwapBytes
	pop bc
	push bc
	ld hl, wTempMonPP
	call .SwapBytes
	pop bc
	push bc
	ld a, MON_MOVES
	call GetPartyParamLocation
	pop bc
	push bc
	call .SwapBytes
	ld a, MON_PP
	call GetPartyParamLocation
	pop bc
	call .SwapBytes
	; redraw only the moves, their type colors and the window (reloading the
	; page would show the item's for a few frames)
	call SummaryScreen_GetMoveTypes
	call SummaryScreen_LoadArrowPal
	ld hl, wSummaryScreenWindowBuffer
	ld e, 2 * NUM_MOVES
.blank_moves
	ld bc, 16
	ld a, " "
	call ByteFill ; the row's tiles
	ld bc, 16
	add hl, bc ; (not its attributes)
	dec e
	jr nz, .blank_moves
	call SummaryScreen_GreenPage.PrintMoves
	; SwitchPage sends palette 0 from wSummaryScreenPals: with the category's
	; colors (leaving the move info reloads the page's)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 + 1 colors
	ld de, wSummaryScreenPals + 1 colors
	ld bc, 2 colors
	call CopyBytes
	pop af
	ldh [rSVBK], a
	call SummaryScreen_SwitchPage
	ld de, SFX_SWITCH_POKEMON
	call PlaySFX
.end_swap
	ld a, -1
	ld [wSummaryMoveSwap], a
	call SummaryScreen_ShowMove
	; fallthrough

SummaryScreen_UpdateGFX:
	ld hl, wSummaryScreenOAM
	ld de, wShadowOAM
	ld bc, wShadowOAMEnd - wShadowOAM
	call CopyBytes
	farjp HDMATransferTilemapToWRAMBank3

SummaryScreen_MoveInfoLoop.SwapBytes:
; swap bytes hl + b and hl + c
	ld d, h
	ld e, l
	ld a, l
	add b
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, e
	add c
	ld e, a
	adc d
	sub e
	ld d, a
	ld b, [hl]
	ld a, [de]
	ld [hl], a
	ld a, b
	ld [de], a
	ret

DEF SUMMARY_EFF_TAB_X     EQU 9
DEF SUMMARY_EFF_TAB_WIDTH EQU 10 ; "Eff 100%" between its corners

SummaryScreen_EffTab:
; The move info's Eff tab, set into the bottom panel's top line as the title's
; tab is (SummaryScreen_InitLayout). Only that line: the side window covers
; the top of the row above.
	hlcoord SUMMARY_EFF_TAB_X + 1, 12
	ld bc, SUMMARY_EFF_TAB_WIDTH - 2
	ld a, " "
	call ByteFill
	hlcoord SUMMARY_EFF_TAB_X + 1, 12, wAttrmap
	ld bc, SUMMARY_EFF_TAB_WIDTH - 2
	xor a ; SUMMARY_PAL_LOWER_WINDOW
	call ByteFill
	ld a, SUMMARY_TILE_BOTTOM_WINDOW_INNER_CORNER
	ldcoord_a SUMMARY_EFF_TAB_X, 12
	ldcoord_a SUMMARY_EFF_TAB_X + SUMMARY_EFF_TAB_WIDTH - 1, 12
	ld a, X_FLIP | SUMMARY_PAL_SIDE_WINDOW
	ldcoord_a SUMMARY_EFF_TAB_X + SUMMARY_EFF_TAB_WIDTH - 1, 12, wAttrmap
	assert SUMMARY_PAL_SIDE_WINDOW != 0 ; (its left corner's is already)
	farjp HDMATransferAttrmapToWRAMBank3

SummaryScreen_ClearEffTab:
; the panel's top line back
	hlcoord SUMMARY_EFF_TAB_X, 12
	ld bc, SUMMARY_EFF_TAB_WIDTH
	ld a, SUMMARY_TILE_BOTTOM_WINDOW_T
	call ByteFill
	hlcoord SUMMARY_EFF_TAB_X, 12, wAttrmap
	ld bc, SUMMARY_EFF_TAB_WIDTH
	ld a, SUMMARY_PAL_SIDE_WINDOW
	call ByteFill
	farjp HDMATransferAttrmapToWRAMBank3

SummaryScreen_LoadArrowPal:
; OBJ palette 7 back to the arrows' (and every OBJ palette to the hardware)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, SummaryScreenObjPals palette SUMMARY_PAL_BOTTOM_ARROW
	ld de, wOBPals1 palette SUMMARY_PAL_BOTTOM_ARROW
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	farcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

SummaryScreen_ClearSwapArrow:
	ld hl, wSummaryScreenOAMSprite25
	ld bc, 4 * OBJ_SIZE
	xor a
	jmp ByteFill

SummaryScreen_PlaceArrow:
; b = x, c = y: the 2x2 arrow, its halves in OBJ palettes 6 and 7
	ld hl, wSummaryScreenOAMSprite21
	lb de, SUMMARY_TILE_OAM_ARROW, SUMMARY_PAL_TOP_ARROW
	jr SummaryScreen_Place2x2Arrow

SummaryScreen_PlaceSwapArrow:
; b = x, c = y
	ld hl, wSummaryScreenOAMSprite25
	lb de, SUMMARY_TILE_OAM_SWAP_ARROW, SUMMARY_PAL_BOTTOM_ARROW
	; fallthrough

SummaryScreen_Place2x2Arrow:
; hl = 4 sprites, d = first tile, e = top half's palette (the bottom's is
; e + 1, or e if that is the last palette)
	push bc
	call .Row
	pop bc
	ld a, c
	add 8
	ld c, a
	ld a, e
	cp SUMMARY_PAL_BOTTOM_ARROW
	jr z, .Row
	inc e
.Row:
rept 2
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	add 8
	ld b, a
	ld a, d
	ld [hli], a
	inc d
	ld a, e
	ld [hli], a
endr
	ret
