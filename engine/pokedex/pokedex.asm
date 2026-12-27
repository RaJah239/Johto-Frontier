; Pokedex_RunJumptable.Jumptable indexes
	const_def
	const DEXSTATE_MAIN_SCR
	const DEXSTATE_UPDATE_MAIN_SCR
	const DEXSTATE_DEX_ENTRY_SCR
	const DEXSTATE_UPDATE_DEX_ENTRY_SCR
	const DEXSTATE_REINIT_DEX_ENTRY_SCR
	const DEXSTATE_SEARCH_SCR
	const DEXSTATE_UPDATE_SEARCH_SCR
	const DEXSTATE_OPTION_SCR
	const DEXSTATE_UPDATE_OPTION_SCR
	const DEXSTATE_SEARCH_RESULTS_SCR
	const DEXSTATE_UPDATE_SEARCH_RESULTS_SCR
	const DEXSTATE_UNOWN_MODE
	const DEXSTATE_UPDATE_UNOWN_MODE
	const DEXSTATE_EXIT

DEF POKEDEX_SCX EQU 5
EXPORT POKEDEX_SCX

DEF DEXSEARCH_SOURCE_TYPE         EQU 0
DEF DEXSEARCH_SOURCE_CURRENT_AREA EQU $ff

Pokedex:
	ldh a, [hWX]
	ld l, a
	ldh a, [hWY]
	ld h, a
	push hl
	ldh a, [hSCX]
	push af
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	ld a, [wStateFlags]
	push af
	xor a
	ld [wStateFlags], a
	ldh a, [hInMenu]
	push af
	ld a, $1
	ldh [hInMenu], a

	xor a
	ldh [hMapAnims], a
	ldh [hDexDirectEntry], a
	call InitPokedex
	call DelayFrame

.main
	call JoyTextDelay
	ld a, [wJumptableIndex]
	bit 7, a
	jr nz, .exit
	call Pokedex_RunJumptable
	call DelayFrame
	jr .main

.exit
	; (no WaitSFX: ReloadTilesetAndPalettes gives the click time to reach its
	; last note, and waiting here kept the screen up for ~16 frames)
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	call ClearSprites
	ld a, [wCurDexMode]
	ld [wLastDexMode], a

	xor a
 	ld [wPokedexShinyToggle], a
	ldh [hDexDirectEntry], a

	pop af
	ldh [hInMenu], a
	pop af
	ld [wStateFlags], a
	pop af
	ld [wOptions], a
	pop af
	ldh [hSCX], a
	pop hl
	ld a, l
	ldh [hWX], a
	ld a, h
	ldh [hWY], a
	ret

Pokedex_DirectEntry::
	ldh a, [hWX]
	ld l, a
	ldh a, [hWY]
	ld h, a
	push hl
	ldh a, [hSCX]
	push af
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	ld a, [wStateFlags]
	push af
	xor a
	ld [wStateFlags], a
	ldh a, [hInMenu]
	push af
	ld a, $1
	ldh [hInMenu], a

	xor a
	ldh [hMapAnims], a
	call ClearPalettes
	call DelayFrame
	call InitPokedex

	ld a, POKEDEX_SCX
    ldh [hSCX], a

	ld a, DEXSTATE_DEX_ENTRY_SCR
	ld [wJumptableIndex], a
	ld a, DEXSTATE_EXIT
	ld [wPrevDexEntryJumptableIndex], a

	xor a
	ld [wDexListingScrollOffset], a
	ld [wDexListingScrollOffset + 1], a
	ld [wDexListingCursor], a

	ld a, [wCurPartySpecies]
	ld [wPrevDexEntry], a
	call Pokedex_InitCursorPosition

	ld a, TRUE
	ldh [hDexDirectEntry], a
	call DelayFrame
	jmp Pokedex.main

InitPokedex:
; The palettes are white from here until the main screen is drawn,
; so there's no need to wait for the cleared tilemap to go out.
	call ClearPalettes
	call ClearSprites
	hlcoord 0, 0
	ld a, " "
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call ByteFill
	call Pokedex_LoadAllGFX

	ld hl, wPokedexDataStart
	ld bc, wPokedexDataEnd - wPokedexDataStart
	xor a
	call ByteFill

	xor a
	ld [wJumptableIndex], a
	ld [wPrevDexEntryJumptableIndex], a
	ld [wPrevDexEntryBackup], a
	ld [wUnusedPokedexByte], a

	call Pokedex_CheckUnlockedUnownMode

	ld a, [wLastDexMode]
	ld [wCurDexMode], a

	call Pokedex_OrderMonsByMode
	call Pokedex_InitCursorPosition
	call Pokedex_GetLandmark
	farcall DrawDexEntryScreenRightEdge
	jmp Pokedex_ResetBGMapMode

Pokedex_CheckUnlockedUnownMode:
	ld a, [wStatusFlags]
	bit STATUSFLAGS_UNOWN_DEX_F, a
	jr nz, .unlocked

	xor a
	ld [wUnlockedUnownMode], a
	ret

.unlocked
	ld a, TRUE
	ld [wUnlockedUnownMode], a
	ret

Pokedex_InitCursorPosition:
; Show species [wPrevDexEntry] in the list, found by its 16-bit index. If the
; list does not hold it, the list stays at its start.
	ld a, [wPrevDexEntry]
	and a
	ret z
	call GetPokemonIndexFromID
	ld d, h
	ld e, l ; de = index to find (EGG's matches no entry)
	ld hl, 0 ; list position
.loop
	call Pokedex_CpListingEnd
	ret nc
	push hl
	add hl, hl
	ld bc, wPokedexOrder
	add hl, bc
	call Pokedex_ReadOrderIndex
	pop hl
	ld a, c
	cp e
	jr nz, .next
	ld a, b
	cp d
	jr z, Pokedex_SetListingPosition
.next
	inc hl
	jr .loop

Pokedex_SetListingPosition::
; Set the scroll offset and cursor of a 7-row listing so that list position hl
; is shown: at the top of the page, or lower on the last page.
	ld b, h
	ld c, l
	ld d, 7
	call Pokedex_GetMaxScroll
	jr c, .one_page
	; hl = the highest scroll offset
	ld a, c
	sub l
	ld a, b
	sbc h
	jr nc, .last_page
	ld h, b
	ld l, c
	call Pokedex_SetScroll
	xor a
	ld [wDexListingCursor], a
	ret

.last_page
	call Pokedex_SetScroll
	ld a, c
	sub l
	ld [wDexListingCursor], a
	ret

.one_page
	ld hl, 0
	call Pokedex_SetScroll
	ld a, c
	ld [wDexListingCursor], a
	ret

Pokedex_GetScroll:
; hl = [wDexListingScrollOffset]. Preserves bc, de.
	ld hl, wDexListingScrollOffset
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

Pokedex_SetScroll:
; [wDexListingScrollOffset] = hl. Preserves bc, de, hl.
	ld a, l
	ld [wDexListingScrollOffset], a
	ld a, h
	ld [wDexListingScrollOffset + 1], a
	ret

Pokedex_GetMaxScroll:
; hl = [wDexListingEnd] - d (the highest scroll offset for d rows), carry if
; negative. Preserves bc, de.
	ld hl, wDexListingEnd
	ld a, [hli]
	ld h, [hl]
	sub d
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	ret

Pokedex_CpListingEnd::
; carry if hl < [wDexListingEnd]. Preserves bc, de, hl.
	push de
	ld a, [wDexListingEnd]
	ld e, a
	ld a, [wDexListingEnd + 1]
	ld d, a
	ld a, l
	sub e
	ld a, h
	sbc d
	pop de
	ret

Pokedex_GetLandmark:
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation

	cp LANDMARK_SPECIAL
	jr nz, .load

	ld a, [wBackupMapGroup]
	ld b, a
	ld a, [wBackupMapNumber]
	ld c, a
	call GetWorldMapLocation

.load
	ld [wDexCurLocation], a
	ret

Pokedex_RunJumptable:
	ld a, [wJumptableIndex]
	ld hl, .Jumptable
	call Pokedex_LoadPointer
	jp hl

.Jumptable:
; entries correspond to DEXSTATE_* constants
	dw Pokedex_InitMainScreen
	dw Pokedex_UpdateMainScreen
	dw Pokedex_InitDexEntryScreen
	dw Pokedex_UpdateDexEntryScreen
	dw Pokedex_ReinitDexEntryScreen
	dw Pokedex_InitSearchScreen
	dw Pokedex_UpdateSearchScreen
	dw Pokedex_InitOptionScreen
	dw Pokedex_UpdateOptionScreen
	dw Pokedex_InitSearchResultsScreen
	dw Pokedex_UpdateSearchResultsScreen
	dw Pokedex_InitUnownMode
	dw Pokedex_UpdateUnownMode
	dw Pokedex_Exit

Pokedex_IncrementDexPointer:
	ld hl, wJumptableIndex
	inc [hl]
	ret

Pokedex_Exit:
	ld hl, wJumptableIndex
	set 7, [hl]
	ret

Pokedex_InitMainScreen:
; Polished Crystal-style grid (engine/pokedex/pokedex_grid.asm)
	farjp Pokedex_InitGridScreen

Pokedex_UpdateMainScreen:
	farjp Pokedex_UpdateGridScreen

Pokedex_InitDexEntryScreen:
	ld a, [wDexGridToEntry]
	and a
	jr nz, Pokedex_InitDexEntryScreenFromGrid
	call LowVolume
	xor a ; page 1
	ld [wPokedexStatus], a ; moves machines index
 	ld [wPokedexEntryPageNum], a
 	ld [wPokedexEntryType], a
 	ld [wPokedexEvoStage2], a
 	ld [wPokedexEvoStage3], a
	ldh [hBGMapMode], a
	call ClearSprites

	ld a, [wCurPartySpecies]
	ld [wPrevDexEntry], a

	call Pokedex_LoadSelectedMonTiles

	call Pokedex_LoadCurrentFootprint
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_InitArrowCursor
	call Pokedex_GetSelectedMon
	ld [wPrevDexEntry], a
	call Pokedex_DrawFootprint
	farcall DisplayDexEntry
	call Pokedex_ColorGenderSymbols
	ld b, 3
	farcall _SafeCopyTilemapAtOnce
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ld a, $a7
	ldh [hWX], a

	ld a, [wCurPartySpecies]
	call PlayMonCry2
	jr Pokedex_IncrementDexPointer

Pokedex_InitDexEntryScreenFromGrid:
; From the grid (engine/pokedex/pokedex_grid.asm): the grid stays up, icons
; and all, while the entry screen is prepared; then its tiles, attributes,
; picture, palettes and scroll go out in one frame.
	xor a
	ld [wDexGridToEntry], a
	call LowVolume
	xor a ; page 1
	ld [wPokedexStatus], a ; moves machines index
	ld [wPokedexEntryPageNum], a
	ld [wPokedexEntryType], a
	ld [wPokedexEvoStage2], a
	ld [wPokedexEvoStage3], a
	ldh [hBGMapMode], a
	ld a, TRUE
	ldh [hOAMUpdate], a ; keep the grid's icons up until the switch
	call ClearSprites

	ld a, [wCurPartySpecies]
	ld [wPrevDexEntry], a
	; the picture goes to SRAM for now: the grid shows these VRAM tiles
	newfarcall DexGrid_PrepareEntryPic ; de = picture
	push de

	call Pokedex_LoadCurrentFootprint
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_InitArrowCursor
	call Pokedex_GetSelectedMon
	ld [wPrevDexEntry], a
	call Pokedex_DrawFootprint
	farcall DisplayDexEntry
	call Pokedex_ColorGenderSymbols

	; attributes and palettes: ApplyAttrmap copies the attributes to the BG
	; map at hBGMapAddress, so point it at the hidden BG map 1 meanwhile
	ldh a, [hBGMapAddress]
	ld e, a
	ldh a, [hBGMapAddress + 1]
	ld d, a
	push de
	xor a
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap1)
	ldh [hBGMapAddress + 1], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	pop de
	ld a, e
	ldh [hBGMapAddress], a
	ld a, d
	ldh [hBGMapAddress + 1], a
	xor a
	ldh [hCGBPalUpdate], a ; (they go out with the tilemap)

	pop de
	newfarcall DexGrid_CommitEntryPic ; while the LCD is below the picture
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	; the grid's minis' palettes: stop setting them first (the tilemap goes
	; out in HBlanks that the LCD interrupt would hold up)
	newfarcall DexGrid_StopLCD
	ld b, 3 | 1 << 2 ; tiles, attributes, palettes, scroll and OAM in one frame
	farcall _SafeCopyTilemapAtOnce
	ldh a, [rLCDC]
	res rLCDC_SPRITE_SIZE, a ; the grid's icons were 8x16
	ldh [rLCDC], a
	ld a, $a7
	ldh [hWX], a

	ld a, [wCurPartySpecies]
	call PlayMonCry2
	jmp Pokedex_IncrementDexPointer

Pokedex_UpdateDexEntryScreen:
	ld de, DexEntryScreen_ArrowCursorData
	call Pokedex_MoveArrowCursor
	ld a, 1
	ldh [hBGMapMode], a
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jr nz, .return_to_prev_screen
	ld a, [hl]
	and A_BUTTON
	jr nz, .do_menu_action
	ld a, [hl] ;
 	and START ;
 	jmp nz, Area_Page_map ; .toCry ;
 	ld a, [hl]
 	and SELECT ;
 	call nz, Pokedex_toggle_shininess_Entry
	call Pokedex_NextOrPreviousDexEntry
	ret nc
	jmp Pokedex_IncrementDexPointer

.do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, DexEntryScreen_MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl

.return_to_prev_screen
	ld a, [wLastVolume]
	and a
	jr z, .max_volume
	ld a, MAX_VOLUME
	ld [wLastVolume], a

.max_volume
	call MaxVolume
	ld a, [wPrevDexEntryJumptableIndex]
	ld [wJumptableIndex], a
	ret

Pokedex_Page:
	call Pokedex_GetSelectedMon
	ld [wPrevDexEntry], a
	farcall DisplayDexEntry
	jmp Pokedex_ColorGenderSymbols
 
 Pokedex_toggle_shininess_Entry:
 	call Pokedex_toggle_shininess1
 ; refresh palettes
 	ld a, SCGB_POKEDEX
 	call Pokedex_GetSGBLayout
 
 	; add or remove shiny icon
 	hlcoord 8, 1
 	ld a, [hl]
 	cp "<DEX_⁂>"
 	jr z, .shinyicon_set
 	ld [hl], "<DEX_⁂>"
	jr Pokedex_toggle_shininess2
 .shinyicon_set
 	ld [hl], " "
 .done	
	jr Pokedex_toggle_shininess2
 
 Pokedex_toggle_shininess_Pics:
 	call Pokedex_toggle_shininess1
 ; refresh palettes
 	ld a, SCGB_POKEDEX_PICS
 	call Pokedex_GetSGBLayout
 
 	; add or remove shiny icon
 	hlcoord 3, 11 ; 1, 9 ; 9, 7 ; 0, 9
 	ld a, [hl]
 	cp "<DEX_⁂>"
 	jr z, .shinyicon_set
 	ld [hl], "<DEX_⁂>"
	jr Pokedex_toggle_shininess2
 .shinyicon_set
 	ld [hl], " "
 .done	
	jr Pokedex_toggle_shininess2
 
 Pokedex_toggle_shininess1:
 ; toggle the current shininess setting
 	ld hl, wPokedexShinyToggle
 	bit 0, [hl]
 	jr z, .set
 	; already set, so clear it
 	res 0, [hl]
 	ret
 	; jr .update_palettes
 .set ; bit is not set, so set it
 	set 0, [hl]
 	ret
 Pokedex_toggle_shininess2:
 ; play sound based on setting
 	ld de, SFX_BUMP
 	ld a, [wPokedexShinyToggle]
 	bit 0, a
 	jr z, .got_sound
 	ld de, SFX_SHINE
 .got_sound
 	call PlaySFX
 	jmp WaitSFX

Pokedex_ReinitDexEntryScreen:
; Reinitialize the Pokédex entry screen after changing the selected mon.
	call Pokedex_ScreenOff ; (was a black screen while it was redrawn)
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_LoadCurrentFootprint
	call Pokedex_GetSelectedMon
	ld [wPrevDexEntry], a

	ld a, [wPokedexEntryType]
 	cp DEXENTRY_PICS
	jr c, .not_area
 	; find first area entry or none?
 	xor a
 	ld [wPokedexEntryPageNum], a
 	ld a, DEXENTRY_PICS
 	ld [wPokedexEntryType], a
 	call Area_Page
 	jr .cont
.not_area
 	ld a, [wPokedexEntryType]
 	cp DEXENTRY_PICS
 	jr nz, .evo
 	xor a
 	ld [wPokedexEntryPageNum], a
 	call Pics_Page
 	jr .cont	
 .evo
 	ld a, [wPokedexEntryType]
 	cp DEXENTRY_EVO
 	jr nz, .lore
 .evo2
 	xor a
 	ld [wPokedexEntryPageNum], a
 	call Evos_Page
 	jr .cont
 
 .lore
 	cp DEXENTRY_LORE
 	jr nz, .basestats_check
 	xor a
 	ld [wPokedexEntryPageNum], a
	farcall DisplayDexEntry
	jr .cont
 .basestats_check
 	; so we can preserve the place for easy swithing when comparing base stats
 	; since each mon will have the same number and layout of base stats
 	ld a, [wPokedexEntryType]
 	cp DEXENTRY_BASESTATS
 	jr nz, .moves
 	
 	; dec page, since it's auto inc'd after printing
 	ld a, [wPokedexEntryPageNum]
 	dec a
	cp $ff ; were we on the max page? would have page num turned to 0, -1 is $ff	
 	jr nz, .basestats
 	ld a, POKEDEX_STATSPAGE_MAX_PAGE_NUM - 1 ; 3 for vanilla, 4 for EVs.
.basestats
 	ld [wPokedexEntryPageNum], a
 	farcall DisplayDexMonStats
 	jr .cont

 ; if not lore or base stats, it's moves
.moves
 	; for moves, we can have different numbers of pages.
 	; but we can at least keep them on the first move page of the category they were in
 	; roll back category if page is 0
 	; since it auto inc's category and xors page num after printing last page of move category
 	ld a, [wPokedexEntryPageNum]
 	and a
 	jr nz, .moves_done
 ; .rollbackcategory
 	ld a, [wPokedexEntryType]
 	dec a ; make sure the order of the consts is right!!!
 	ld [wPokedexEntryType], a
 	cp DEXENTRY_BASESTATS
 	jr nz, .moves_done
 	; if a is now DEXENTRY_BASESTATS, we know we were in LVLUP moves category
 	; meaning, the last actuall printed category was for the last const, DEXENTRY_MTS 
 	ld a, DEXENTRY_MTS
 	ld [wPokedexEntryType], a
.moves_done
 	xor a
 	ld [wPokedexEntryPageNum], a
 	ld [wPokedexStatus], a ; moves machines index
 	farcall DisplayDexMonMoves
.cont
	call Pokedex_ColorGenderSymbols
	call Pokedex_DrawFootprint
	call Pokedex_LoadSelectedMonTiles
	hlcoord 8, 1
 	ld a, [wPokedexShinyToggle]
 	bit 0, a
 	jr z, .not_shiny
 	ld [hl], "<DEX_⁂>"
 	jr .shiny_done
 .not_shiny
 	ld [hl], " "
 .shiny_done
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	call Pokedex_ScreenOn ; tiles, attributes and palettes at once
	ld a, [wCurPartySpecies]
	call PlayMonCry2
	ld hl, wJumptableIndex
	dec [hl]
	ld a, [wLastDexMode]
 	cp -2
	ret nz
 
 Pokedex_Handle_Reinit_Evo:
 	ld a, [wCurDexMode]
 	ld [wLastDexMode], a
 	jmp Pokedex_IncrementDexPointer
	ret

DexEntryScreen_ArrowCursorData:
	db D_RIGHT | D_LEFT, 6
 	dwcoord 1, 17  ; INFO
 	dwcoord 4, 17  ; STAT
 	dwcoord 7, 17  ; MOVES
 	dwcoord 11, 17 ; AREA
 	dwcoord 14, 17 ; EVO
 	dwcoord 17, 17 ; PICS

DexEntryScreen_MenuActionJumptable:
	dw Pokedex_Page
	dw BaseStat_Page
 	dw Moves_Page
 	dw Area_Page
 	dw Evos_Page
 	dw Pics_Page ; .SpriteAnim

Handle_Button_Banner:
 	hlcoord 2, 0
 	ld a, [hl]
 	cp $41 ; first tile of START > MAP button banner
	ret nz
; overwrite the button banner
 	ld a, $48 ; SELECT 1
 	ld [hli], a
 	inc a ; $49, SELECT 2
 	ld [hli], a
 	inc a ; $4a, SELECT 3
 	ld [hli], a
 	ld a, $61 ; SHINY 1
 	ld [hli], a
 	inc a ; $62, SHINY 2
 	ld [hli], a
 	ld [hl], $63 ; SHINY 2
 	ret
 
BaseStat_Page:
	call Handle_Button_Banner
 	call Pokedex_GetSelectedMon
 	farcall DisplayDexMonStats
	jmp Pokedex_ColorGenderSymbols

Moves_Page:
	call Handle_Button_Banner
 	call Pokedex_GetSelectedMon
 	farcall DisplayDexMonMoves
	call Pokedex_ColorGenderSymbols
 	ld a, [wCurPartySpecies]
 	ld [wCurSpecies], a
 	ld [wTempSpecies], a
 	ld [wTempMonSpecies], a
 	ret
 
Area_Page:
 	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
 	push af
 	call Pokedex_GetSelectedMon
 	xor a
 	ldh [hBGMapMode], a
	; print button banner based on the current category being displayed
 	; only print map banner when you've pressed AREA first
; print map button banner, START > MAP
 	; START > $41, $42, $43
 	; > MAP $5e, $5f, $60
 	hlcoord 2, 0
 	ld a, [hl]
 	cp $48 ; first tile of SELECT > SHINY
 	jr nz, .button_done
 	ld a, $41 ; START #1
 	ld [hli], a
 	inc a ; $42, START #2
 	ld [hli], a
 	inc a ; $43, START #3
 	ld [hli], a
 	ld a, $5e ; MAP #1
 	ld [hli], a
 	inc a ; $5f, MAP #2
 	ld [hli], a
 	ld [hl], $60 ; MAP #3
.button_done
 	farcall Pokedex_DetailedArea
	call Pokedex_ColorGenderSymbols
 	call WaitBGMap
 	pop af
 	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
 	ret
 
Area_Page_map:
	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
	push af
	call LoadTilemapToTempTilemap
	call Pokedex_BlackOutBG
	xor a
	ldh [hSCX], a
	call DelayFrame
	ld a, $7
	ldh [hWX], a
	ld a, $90
	ldh [hWY], a
	call Pokedex_GetSelectedMon
	ld a, [wDexCurLocation]
	ld e, a
	predef Pokedex_GetArea
	call Pokedex_BlackOutBG
	call DelayFrame
	xor a
	ldh [hBGMapMode], a
	ld a, $90
	ldh [hWY], a
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	call DelayFrame
	call Pokedex_RedisplayDexEntry
	call Pokedex_LoadSelectedMonTiles
	call WaitBGMap
	call Pokedex_GetSelectedMon
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	pop af
	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
	ret

Evos_Page:
 	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
 	ld b, a
 	ld a, [wPokedexEntryType]
 	ld c, a
 	ld a, [wPokedexEntryPageNum]
 	ld d, a
 	push bc
 	push de

	xor a
	ld [wStatsScreenFlags], a
 	ld a, [wLastDexMode]
 	cp -1
 	jr z, .handle_recursed
 	cp -2
 	jr z, .skip
 	ld a, [wCurDexMode]
 	ld [wLastDexMode], a
 	jr .skip
 .handle_recursed
 	ld a, -2
 	ld [wLastDexMode], a
 .skip
 	call LoadTilemapToTempTilemap
	call Pokedex_ScreenOff ; (was a black screen while the page was drawn)
 	xor a
 	ldh [hBGMapMode], a
 	ld [wCurDamage], a
 	ld [wCurDamage + 1], a
 	hlcoord 0, 0
 	lb bc, SCREEN_HEIGHT, SCREEN_WIDTH
 	call ClearBox
 	
 	ld a, $1
 	ldh [rVBK], a
 	ld de, Pokedex_ExtraTiles ; tile 19
 	ld hl, vTiles2 tile $62
 	lb bc, BANK(Pokedex_ExtraTiles), 31 ; 30 ; 10
 	call Request2bpp
 
 	call Pokedex_LoadInversedFont
 	ld a, $0
 	ldh [rVBK], a
 	
 	ld a, SCGB_POKEDEX_EVO
 	call Pokedex_GetSGBLayout
 .nextpage_jump
	call Pokedex_ScreenOff ; (already off when entering the page)
 	xor a
 	ldh [hBGMapMode], a
 	call ClearSprites
 	call Pokedex_GetSelectedMon
 	ld [wCurPartySpecies], a
	push af
	farcall DisplayDexMonEvos
	callfar PlaySpriteAnimations ; (the icons' OAM, shown with the page)
	call Pokedex_ScreenOn
	pop af
	ld [wCurPartySpecies], a 
 	ld [wTempSpecies], a
 	ld [wCurSpecies], a
 	ld [wTempMonSpecies], a
 	ld a, DEXENTRY_EVO
 	ld [wPokedexEntryType], a
 .evopage_loop
 	callfar PlaySpriteAnimations
 	call JoyTextDelay
 	ld hl, hJoyPressed
 	ld a, [hl]
 	bit B_BUTTON_F, a
 	jr nz, .evo_exit
 	ld a, [wStatsScreenFlags] ; page/continue evo line flag
 	and a
 	jr z, .no_second_page
 	ld hl, hJoyPressed
 	ld a, [hl]
 	bit A_BUTTON_F, a
 	jmp nz, .right_dpad
 	ld hl, hJoyLast
 	ld a, [hl]
 	and D_RIGHT
 	jmp nz, .right_dpad
 	ld a, [hl]
 .no_second_page
 	ld hl, hJoyLast
 	ld a, [hl]
 	and D_UP
 	jr nz, .up_or_down_pressed
 	ld a, [hl]
 	and D_DOWN
 	jr nz, .up_or_down_pressed
 	call DelayFrame
 	jr .evopage_loop
 .up_or_down_pressed
	call Pokedex_NextOrPreviousDexEntry
	jr nc, .evopage_loop
	; draw the new mon's page straight away (it redrew the entry screen, then
	; this page again, with the LCD off)
	ld a, -2 ; on exit, Pokedex_ReinitDexEntryScreen for the new mon
	ld [wLastDexMode], a
	call Pokedex_ScreenOff
	xor a
	ld [wStatsScreenFlags], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	hlcoord 0, 0
	lb bc, SCREEN_HEIGHT, SCREEN_WIDTH
	call ClearBox
	jmp .nextpage_jump
 .evo_exit
 	call ClearSprites
	call Pokedex_ScreenOff ; (was a black screen while the entry was redrawn)
 	xor a
 	ldh [hBGMapMode], a
 	call Pokedex_LoadCurrentFootprint
 	call Pokedex_DrawFootprint
 	call Pokedex_LoadPageNums
 	ld a, $90
 	ldh [hWY], a
 	ld a, POKEDEX_SCX
 	ldh [hSCX], a
 	farcall DrawDexEntryScreenRightEdge
 	call DelayFrame
	call Pokedex_RedisplayDexEntry
	call Pokedex_LoadSelectedMonTiles
 	call Pokedex_GetSelectedMon
 	ld [wCurPartySpecies], a
 	ld a, SCGB_POKEDEX
 	call Pokedex_GetSGBLayout
 	pop de
 	pop bc
 	ld a, b
 	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
 	ld a, c
 	ld [wPokedexEntryType], a
 	ld a, d
 	ld [wPokedexEntryPageNum], a
 	ld a, [wLastDexMode]
 	cp -2
 	jmp z, Pokedex_ReinitDexEntryScreen
 
 	hlcoord 8, 1
 	ld a, [wPokedexShinyToggle]
 	bit 0, a
 	jr z, .not_shiny
 	ld [hl], "<DEX_⁂>"
 	jr .shiny_done
 .not_shiny
 	ld [hl], " "
 .shiny_done	
	jmp Pokedex_ScreenOn
 
 .right_dpad
 	ld a, [wCurDamage + 1]
 	cp -1
 	jr nz, .inc_evopage; .nextpage_jump
 	xor a
 	ld [wCurDamage], a
 	jmp .nextpage_jump
 .inc_evopage
 	ld a, [wCurDamage]
 	inc a
 	ld [wCurDamage], a
 	jmp .nextpage_jump
 
 ; SpriteAnim:
DEF PICS_PAGE_BACK_TILE EQU $24 ; VRAM 0, right after the backpic ($00-$23)

Pics_Page_BackText:
	db PICS_PAGE_BACK_TILE, PICS_PAGE_BACK_TILE + 1, PICS_PAGE_BACK_TILE + 2, PICS_PAGE_BACK_TILE + 3, "@" ; VRAM 0

 Pics_Page:
 	ld a, [wPrevDexEntryJumptableIndex] ; same ram as wStatsScreenFlags
 	ld b, a
 	ld a, [wPokedexEntryType]
 	ld c, a
 	ld a, [wPokedexEntryPageNum]
 	ld d, a
 	push bc
 	push de
 	ld a, [wLastDexMode]
 	cp -1
 	jr z, .handle_recursed
 	cp -2
 	jr z, .skip
 	ld a, [wCurDexMode]
 	ld [wLastDexMode], a
 	jr .skip
 .handle_recursed
 	ld a, -2
 	ld [wLastDexMode], a
 .skip
 	call LoadTilemapToTempTilemap
 	hlcoord 0, 0
 	lb bc, SCREEN_HEIGHT, SCREEN_WIDTH
 	call ClearBox	
	call ClearSprites
	call Pokedex_ScreenOff ; (was a black screen while the page was drawn)
 	call ClearSprites
 	call DisableSpriteUpdates
 	callfar ClearSpriteAnims2
 	xor a
 	ldh [hBGMapMode], a
 	ldh [hSCX], a
 	ld a, $7
 	ldh [hWX], a
 	ld a, $90
 	ldh [hWY], a

IF USING_INCREASED_SPRITE_ANIMATION == FALSE
 	ld a, $1
 	ldh [rVBK], a ; Switch to VRAM 1
 
 ; Load skinny side color border
 	ld de, Pokedex_ExtraTiles tile 37
 	ld hl, vTiles2 tile $7e ; same as EVO page
 	lb bc, BANK(Pokedex_ExtraTiles), 1
 	call Request2bpp
 	ld de, Pokedex_ExtraTiles tile 19
 	ld hl, vTiles2 tile $6e
 	lb bc, BANK(Pokedex_ExtraTiles), 2
 	call Request2bpp	
 
 ; 1x1 inner corner and x1 white + x1 black vertical + horiz line
 	ld de, Pokedex_ExtraTiles tile 21
 	ld hl, vTiles2 tile $70
 	lb bc, BANK(Pokedex_ExtraTiles), 8
 	call Request2bpp
 	
 	ld a, $0
 	ldh [rVBK], a
 ENDC

	; the layout gives the pictures VRAM 1 attributes while the tilemap is
	; still cleared: VRAM 1's space was the dex's black tile (black boxes
	; until the pictures were drawn)
	call Pokedex_LoadTextboxSpaceGFX

 	ld a, [wCurPartySpecies]
 	ld [wCurSpecies], a
 	ld [wTempSpecies], a
 	ld [wTempMonSpecies], a
 	call GetBaseData
 	ld a, SCGB_POKEDEX_PICS
 	call Pokedex_GetSGBLayout
 	call Pokedex_GetSelectedMon
 
 	hlcoord 0, 0
 	lb bc, SCREEN_HEIGHT, SCREEN_WIDTH
 	call ClearBox	
 
 	hlcoord 6, 11 ; 2, 11 ; 1, 9
 	call GetPokemonName
	call PlaceString
 	xor a
 	ld [wStatsScreenFlags], a
 	farcall Pokedex_PlaceAnimatedFrontpic
	farcall Pokedex_PlaceBackPic
	; B > BACK tiles (the ones the evolution page shows at $67-$6a), loaded
	; after the pictures: not in VRAM 1, where the animated frontpic's frames
	; fill $31-$7e and $80 up (Excadrill's reach $fd and garbled them), and
	; after GetAnimatedFrontpic, which also writes VRAM 0 $00-$30.
	ld de, Pokedex_ExtraTiles tile 5 ; (the evolution page loads tile 0 at $62)
	ld hl, vTiles2 tile PICS_PAGE_BACK_TILE
	lb bc, BANK(Pokedex_ExtraTiles), 4
	call Request2bpp
 	farcall Dex_Pics_DrawBorder	
	; B > BACK, as on the evolution page
	hlcoord 15, 16
	ld de, Pics_Page_BackText
	call PlaceTileString
 	farcall Pokedex_place_Mon_Icon
 	callfar PlaySpriteAnimations
	call Pokedex_ScreenOn ; the whole page at once (the icon too)
	; the picture animates (and cries) from the loop below, one step per
	; frame, so B and up/down work right away
	xor a
	ld [wPokedexEntryType], a
 .spritepage_loop
 	callfar PlaySpriteAnimations
 	call JoyTextDelay
	farcall Pokedex_IsPicsAnimRunning
	jr c, .check_b ; (shiny and cry wait for the animation, as before)
 	ld hl, hJoyPressed
 	ld a, [hl]
 	and SELECT ; toggle shininess
 	jmp nz, .toggle_shininess
 	ld a, [hl]
 	and START
 	push hl
 	call nz, .toCry
 	pop hl
 .check_b
	ld hl, hJoyPressed
 	ld a, [hl]
 	bit B_BUTTON_F, a
 	jr nz, .sprite_b
 	ld hl, hJoyLast
 	ld a, [hl]
 	and D_UP
 	jr nz, .up_or_down_pressed
 	ld a, [hl]
 	and D_DOWN
 	jr nz, .up_or_down_pressed
	farcall Pokedex_PicsAnimStep
	jr c, .spritepage_loop ; (an animation step takes the frame)
 	call DelayFrame
 	jr .spritepage_loop
 .up_or_down_pressed
 	call Pokedex_NextOrPreviousDexEntry
	jr nc, .spritepage_loop
 	ld a, -1
 	ld [wLastDexMode], a
 	call Pokedex_GetSelectedMon
 	ld [wCurPartySpecies], a
 	pop de
 	pop bc
 	ld a, b
 	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
 	ld a, c
 	ld [wPokedexEntryType], a
 	ld a, d
 	ld [wPokedexEntryPageNum], a
 	jmp Pics_Page
 .sprite_b
 	call ClearSprites
	call Pokedex_ScreenOff ; (was a black screen while the entry was redrawn)
 	xor a
 	ldh [hBGMapMode], a
 	call Pokedex_LoadCurrentFootprint
 	call Pokedex_DrawFootprint
 	call Pokedex_LoadPageNums
 	ld a, $90
 	ldh [hWY], a
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	farcall DrawDexEntryScreenRightEdge
 	call DelayFrame
 	call Pokedex_RedisplayDexEntry
 	call Pokedex_LoadSelectedMonTiles
 	call Pokedex_GetSelectedMon
 	ld [wCurPartySpecies], a
 	pop de
 	pop bc
 	ld a, b
 	ld [wPrevDexEntryJumptableIndex], a ; same ram as wStatsScreenFlags
 	ld a, c
 	ld [wPokedexEntryType], a
 	ld a, d
 	ld [wPokedexEntryPageNum], a
 	ld a, [wLastDexMode]
 	cp -2
 	jr nz, .sprite_b_same_mon
 	ld a, SCGB_POKEDEX
 	call Pokedex_GetSGBLayout
 	jmp Pokedex_ReinitDexEntryScreen
 .sprite_b_same_mon
 	hlcoord 8, 1
 	ld a, [wPokedexShinyToggle]
 	bit 0, a
 	jr z, .not_shiny
 	ld [hl], "<DEX_⁂>"
 	jr .shiny_done
 .not_shiny
 	ld [hl], " "
 .shiny_done	
	; tiles, attributes and palettes at once
 	ld a, SCGB_POKEDEX
 	call Pokedex_GetSGBLayout
	jmp Pokedex_ScreenOn
 .toggle_shininess:
 	xor a
 	ldh [hBGMapMode], a
 	call Pokedex_toggle_shininess_Pics
 	xor a
 	ldh [hObjectStructIndex], a
 	farcall SetDexMonMiniColor_SpritePage
 	call WaitBGMap
 	jmp .spritepage_loop
 
 .toCry:
 	call Pokedex_GetSelectedMon
 	ld a, [wTempSpecies]
 	call GetCryIndex
 	ld e, c
 	ld d, b
 	jmp PlayCry

Pokedex_RedisplayDexEntry:
	call Pokedex_DrawDexEntryScreenBG
	call Pokedex_GetSelectedMon
	call SafeLoadTempTilemapToTilemap
	jmp Pokedex_DrawFootprint

Pokedex_InitOptionScreen:
	call Pokedex_InitArrowCursor
.keep_cursor
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_DrawOptionScreenBG
	call Pokedex_DisplayModeDescription
	call WaitBGMap
	ld a, SCGB_POKEDEX_SEARCH_OPTION
	call Pokedex_GetSGBLayout
	jmp Pokedex_IncrementDexPointer

Pokedex_UpdateOptionScreen:
	CheckEventFlag EVENT_PLAYER_IS_THE_POKEMON_LEAGUE_CHAMPION ; TODOTEXT change to new event/flag as determined
	ld a, [wUnlockedUnownMode]
	jr z, .no_move_dex
	and a
	jr z, .four_options
	ld de, .FiveOptionsArrowCursorData
	jr .got_cursor_data
.no_move_dex
	and a
	jr nz, .four_options
	ld de, .ThreeOptionsArrowCursorData
	jr .got_cursor_data
.four_options
	ld de, .FourOptionsArrowCursorData
.got_cursor_data
	call Pokedex_MoveArrowCursor
	call c, Pokedex_DisplayModeDescription
	ld hl, hJoyPressed
	ld a, [hl]
	and SELECT | B_BUTTON
	jr nz, .return_to_main_screen
	ld a, [hl]
	and A_BUTTON
	ret z

.do_menu_action
	call Pokedex_GetOptionIndex
	ld hl, .MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl

.return_to_main_screen
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

.ThreeOptionsArrowCursorData:
	db D_UP | D_DOWN, 3
 	dwcoord 2,  3 ; ABC
 	dwcoord 2,  5 ; NEW
 	dwcoord 2,  7 ; OLD

.FourOptionsArrowCursorData:
	db D_UP | D_DOWN, 4
 	dwcoord 2,  3 ; ABC
 	dwcoord 2,  5 ; NEW
 	dwcoord 2,  7 ; OLD
 	dwcoord 2,  9 ; UNOWN or MOVE DEX

.FiveOptionsArrowCursorData:
	db D_UP | D_DOWN, 5
 	dwcoord 2,  3 ; ABC
 	dwcoord 2,  5 ; NEW
 	dwcoord 2,  7 ; OLD
 	dwcoord 2,  9 ; UNOWN
 	dwcoord 2, 11 ; MOVE DEX

.MenuActionJumptable:
; indexes from Pokedex_GetOptionIndex
	dw .MenuAction_ABCMode
	dw .MenuAction_NewMode
	dw .MenuAction_OldMode
	dw .MenuAction_UnownMode
	dw .MenuAction_MoveDex

.MenuAction_MoveDex:
; fade to white as the Move Dex does from the bag
	farcall FadeOutPalettes
	ldh a, [hSCX]
	push af
	ldh a, [hWX]
	push af
	xor a
	ldh [hSCX], a
	ld a, 7 ; as in the bag: the battle animations' window starts here
	ldh [hWX], a
	farcall BlankScreen
	call Pokedex_ClearVRAMForMoveDex
	call LoadStandardFont ; the Pokedex inverts it
	call LoadFontsBattleExtra
	farcall LoadOW_BGPal7
	call FadePalettes
	farcall OpenAllMovesDetailsScreen
	pop af
	ldh [hWX], a
	pop af
	ldh [hSCX], a
; reload the Pokedex graphics and come back to this screen on Move Dex,
; drawing it while the screen is black (as between other Pokedex screens)
	farcall BlankScreen
	call Pokedex_LoadAllGFX
	call Pokedex_BlackOutBG
	farcall DrawDexEntryScreenRightEdge
	ld a, DEXSTATE_OPTION_SCR
	ld [wJumptableIndex], a
	jmp Pokedex_InitOptionScreen.keep_cursor

.MenuAction_NewMode:
	ld b, DEXMODE_NEW
	jr .ChangeMode

.MenuAction_OldMode:
	ld b, DEXMODE_OLD
	jr .ChangeMode

.MenuAction_ABCMode:
	ld b, DEXMODE_ABC

.ChangeMode:
	ld a, [wCurDexMode]
	cp b
	jr z, .skip_changing_mode ; Skip if new mode is same as current.

	ld a, b
	ld [wCurDexMode], a
	call Pokedex_OrderMonsByMode
	call Pokedex_DisplayChangingModesMessage
	xor a
	ld [wDexListingScrollOffset], a
	ld [wDexListingScrollOffset + 1], a
	ld [wDexListingCursor], a
	call Pokedex_InitCursorPosition

.skip_changing_mode
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

.MenuAction_UnownMode:
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_UNOWN_MODE
	ld [wJumptableIndex], a
	ret

Pokedex_InitSearchScreen:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call Pokedex_DrawSearchScreenBG
	call Pokedex_InitArrowCursor
	ld a, NORMAL + 1
	ld [wDexSearchMonType1], a
	xor a
	ld [wDexSearchMonType2], a
	call Pokedex_PlaceSearchScreenTypeStrings
	ld [wDexConvertedMonType], a
	call WaitBGMap
	ld a, SCGB_POKEDEX_SEARCH_OPTION
	call Pokedex_GetSGBLayout
	jmp Pokedex_IncrementDexPointer

Pokedex_UpdateSearchScreen:
	ld de, .ArrowCursorData
	call Pokedex_MoveArrowCursor
	call Pokedex_UpdateSearchMonType
	call c, Pokedex_PlaceSearchScreenTypeStrings
	ld hl, hJoyPressed
	ld a, [hl]
	and START | B_BUTTON
	jr nz, .cancel
	ld a, [hl]
	and A_BUTTON
	ret z

.do_menu_action
	ld a, [wDexArrowCursorPosIndex]
	ld hl, .MenuActionJumptable
	call Pokedex_LoadPointer
	jp hl

.cancel
	xor a
	ld [wDexConvertedMonType], a
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

.ArrowCursorData:
	db D_UP | D_DOWN, 5
	dwcoord 2, 4  ; AREA SEARCH
	dwcoord 2, 7  ; TYPE 1
	dwcoord 2, 9  ; TYPE 2
	dwcoord 2, 12 ; TYPE SEARCH
	dwcoord 2, 14 ; CANCEL

.MenuActionJumptable:
	dw .MenuAction_CurrentAreaSearch
	dw .MenuAction_MonSearchType
	dw .MenuAction_MonSearchType
	dw .MenuAction_BeginSearch
	dw .MenuAction_Cancel

.MenuAction_MonSearchType:
	call Pokedex_NextSearchMonType
	jmp Pokedex_PlaceSearchScreenTypeStrings

.MenuAction_BeginSearch:
	ld a, DEXSEARCH_SOURCE_TYPE
	ld [wDexConvertedMonType], a
	call Pokedex_SearchForMons
	ld hl, wDexSearchResultCount
	ld a, [hli]
	or [hl]
	jr nz, .show_search_results

; No mon with matching types was found.
	call Pokedex_OrderMonsByMode
	call Pokedex_DisplayTypeNotFoundMessage
	xor a
	ldh [hBGMapMode], a
	call Pokedex_DrawSearchScreenBG
	call Pokedex_InitArrowCursor
	call Pokedex_PlaceSearchScreenTypeStrings
	jmp WaitBGMap

.MenuAction_CurrentAreaSearch:
	call Pokedex_SearchCurrentAreaMons
	ld a, DEXSEARCH_SOURCE_CURRENT_AREA
	ld [wDexConvertedMonType], a
	ld hl, wDexSearchResultCount
	ld a, [hli]
	or [hl]
	jr nz, .show_search_results

; No mon in the current area was found.
	call Pokedex_OrderMonsByMode
	call Pokedex_DisplayCurrentAreaNotFoundMessage
	xor a
	ldh [hBGMapMode], a
	call Pokedex_DrawSearchScreenBG
	call Pokedex_InitArrowCursor
	call Pokedex_PlaceSearchScreenTypeStrings
	jmp WaitBGMap

.show_search_results
	; the results are the list; back up the listing position
	ld a, [wDexSearchResultCount]
	ld [wDexListingEnd], a
	ld a, [wDexSearchResultCount + 1]
	ld [wDexListingEnd + 1], a
	call Pokedex_GetScroll
	ld a, l
	ld [wDexListingScrollOffsetBackup], a
	ld a, h
	ld [wDexListingScrollOffsetBackup + 1], a
	ld a, [wDexListingCursor]
	ld [wDexListingCursorBackup], a
	ld a, [wPrevDexEntry]
	ld [wPrevDexEntryBackup], a
	xor a
	ld [wDexListingScrollOffset], a
	ld [wDexListingScrollOffset + 1], a
	ld [wDexListingCursor], a
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_SEARCH_RESULTS_SCR
	ld [wJumptableIndex], a
	ret

.MenuAction_Cancel:
	xor a
	ld [wDexConvertedMonType], a
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_MAIN_SCR
	ld [wJumptableIndex], a
	ret

Pokedex_InitSearchResultsScreen:
	xor a
	ldh [hBGMapMode], a
	xor a
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call ByteFill
	call Pokedex_SetBGMapMode4
	call Pokedex_ResetBGMapMode
	call Pokedex_PrepSearchResultsWindowText
	farcall DrawPokedexSearchResultsWindow
	call Pokedex_PlaceSearchResultsTypeStrings
	ld a, 4
	ld [wDexListingHeight], a
	call Pokedex_PrintListing
	call Pokedex_SetBGMapMode3
	call Pokedex_ResetBGMapMode
	call Pokedex_DrawSearchResultsScreenBG
	ld a, POKEDEX_SCX
	ldh [hSCX], a
	ld a, $4a
	ldh [hWX], a
	xor a
	ldh [hWY], a
	call WaitBGMap
	call Pokedex_ResetBGMapMode
	call Pokedex_PrepSearchResultsWindowText
	farcall DrawPokedexSearchResultsWindow
	call Pokedex_PlaceSearchResultsTypeStrings
	call Pokedex_UpdateSearchResultsCursorOAM
	ld a, -1
	ld [wCurPartySpecies], a
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	jmp Pokedex_IncrementDexPointer

Pokedex_UpdateSearchResultsScreen:
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jr nz, .return_to_search_screen
	ld a, [hl]
	and A_BUTTON
	jr nz, .go_to_dex_entry
	call Pokedex_ListingHandleDPadInput
	ret nc
	call Pokedex_UpdateSearchResultsCursorOAM
	xor a
	ldh [hBGMapMode], a
	call Pokedex_PrintListing
	call Pokedex_SetBGMapMode3
	jmp Pokedex_ResetBGMapMode

.go_to_dex_entry
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	ret z
	ld a, DEXSTATE_DEX_ENTRY_SCR
	ld [wJumptableIndex], a
	ld a, DEXSTATE_SEARCH_RESULTS_SCR
	ld [wPrevDexEntryJumptableIndex], a
	ret

.return_to_search_screen
	ld hl, wDexListingScrollOffsetBackup
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call Pokedex_SetScroll
	ld a, [wDexListingCursorBackup]
	ld [wDexListingCursor], a
	ld a, [wPrevDexEntryBackup]
	ld [wPrevDexEntry], a
	call Pokedex_BlackOutBG
	call ClearSprites
	call Pokedex_OrderMonsByMode
	xor a
	ld [wDexConvertedMonType], a
	ld a, DEXSTATE_SEARCH_SCR
	ld [wJumptableIndex], a
	xor a
	ldh [hSCX], a
	ld a, $a7
	ldh [hWX], a
	ret

Pokedex_InitUnownMode:
	call Pokedex_LoadUnownFont
	call Pokedex_LoadUnownModeDividers
	call Pokedex_DrawUnownModeBG
	xor a
	ld [wDexCurUnownIndex], a
	call Pokedex_LoadUnownFrontpicTiles
	call Pokedex_UnownModePlaceCursor
	farcall PrintUnownWord
	call WaitBGMap
	ld a, SCGB_POKEDEX_UNOWN_MODE
	call Pokedex_GetSGBLayout
	jmp Pokedex_IncrementDexPointer

; wDexCurUnownIndex is an alphabetical index (A = 0), not an index into
; wUnownDex: the Unown mode grid shows every letter in A-Z order.

Pokedex_IsUnownCaught:
INCLUDE "engine/pokedex/is_unown_caught.asm"

Pokedex_UpdateUnownMode:
	ld hl, hJoyPressed
	ld a, [hl]
	and A_BUTTON | B_BUTTON
	jr z, Pokedex_UnownModeHandleDPadInput

.a_b
	call Pokedex_BlackOutBG
	ld a, DEXSTATE_OPTION_SCR
	ld [wJumptableIndex], a
	call DelayFrame
IF USE_COMPRESSED_POKEDEX_GFX == TRUE
	ld hl, PokedexLZ
	ld de, vTiles2 tile $31
	lb bc, BANK(PokedexLZ), 58
	jmp DecompressRequest2bpp
ELSE
	jmp Pokedex_LoadGFX
ENDC

Pokedex_UnownModeHandleDPadInput:
	ld hl, hJoyLast
	ld a, [hl]
	bit D_RIGHT_F, a
	jr nz, .right
	bit D_LEFT_F, a
	jr nz, .left
	bit D_DOWN_F, a
	jr nz, .down
	bit D_UP_F, a
	ret z

; the grid is 5 letters wide (A-E, F-J, ..., U-Y, Z)
.up
	ld hl, wDexCurUnownIndex
	ld a, [hl]
	push af
	sub 5
	jr nc, .apply_cur_unown_index
	xor a
	jr .apply_cur_unown_index

.down
	ld hl, wDexCurUnownIndex
	ld a, [hl]
	push af
	add 5
	cp NUM_UNOWN - 1
	jr c, .apply_cur_unown_index
	ld a, NUM_UNOWN - 1

.apply_cur_unown_index
	ld [hl], a
	pop af ; the old index, for erasing the cursor
	jr .update

.right
	ld hl, wDexCurUnownIndex
	ld a, [hl]
	inc a
	cp NUM_UNOWN
	ret nc
	ld a, [hl]
	inc [hl]
	jr .update

.left
	ld hl, wDexCurUnownIndex
	ld a, [hl]
	and a
	ret z
	ld a, [hl]
	dec [hl]

.update
	push af
	xor a
	ldh [hBGMapMode], a
	pop af
	call Pokedex_UnownModeEraseCursor
	call Pokedex_LoadUnownFrontpicTiles
	call Pokedex_UnownModePlaceCursor
	farcall PrintUnownWord
	ld a, $1
	ldh [hBGMapMode], a
	call DelayFrame
	jmp DelayFrame

Pokedex_UnownModeEraseCursor:
	ld c, " "
	jr Pokedex_UnownModeUpdateCursorGfx

Pokedex_UnownModePlaceCursor:
	ld a, [wDexCurUnownIndex]
	ld c, FIRST_UNOWN_CHAR + NUM_UNOWN ; diamond cursor

Pokedex_UnownModeUpdateCursorGfx:
	ld e, a
	ld d, 0
	ld hl, UnownModeLetterAndCursorCoords + 2
rept 4
	add hl, de
endr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld [hl], c
	ret

Pokedex_NextOrPreviousDexEntry:
	ldh a, [hDexDirectEntry]
	and a
	ret nz ; (nc) opened from the party menu: stay on this entry
	ld a, [wDexListingCursor]
	ld [wBackupDexListingCursor], a
	call Pokedex_GetScroll
	ld a, l
	ld [wBackupDexListingPage], a
	ld a, h
	ld [wBackupDexListingPage + 1], a
	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, .up
	ld a, [hl]
	and D_DOWN
	jr nz, .down
	and a
	ret

.up
	ld a, [wDexListingHeight]
	ld d, a
	call Pokedex_ListingMoveCursorUp
	jr nc, .nope
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	jr nz, .yep
	jr .up

.down
	ld a, [wDexListingHeight]
	ld d, a
	call Pokedex_ListingMoveCursorDown
	jr nc, .nope
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	jr z, .down

.yep
	scf
	ret

.nope
	ld a, [wBackupDexListingCursor]
	ld [wDexListingCursor], a
	ld hl, wBackupDexListingPage
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call Pokedex_SetScroll
	and a
	ret

Pokedex_ListingHandleDPadInput:
; Handles D-pad input for a list of Pokémon (d = its height). The list
; position and length are 16-bit.
	ld a, [wDexListingHeight]
	ld d, a
	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, Pokedex_ListingMoveCursorUp
	ld a, [hl]
	and D_DOWN
	jr nz, Pokedex_ListingMoveCursorDown
	; paging only if the list is longer than a page
	push hl
	call Pokedex_GetMaxScroll
	jr c, .stay
	ld a, h
	or l
.stay
	pop hl
	jr c, Pokedex_ListingPosStayedSame
	jr z, Pokedex_ListingPosStayedSame
	ld a, [hl]
	and D_LEFT
	jr nz, Pokedex_ListingMoveUpOnePage
	ld a, [hl]
	and D_RIGHT
	jr nz, Pokedex_ListingMoveDownOnePage
	jr Pokedex_ListingPosStayedSame

Pokedex_ListingMoveCursorUp:
	ld hl, wDexListingCursor
	ld a, [hl]
	and a
	jr z, .try_scrolling
	dec [hl]
	jr Pokedex_ListingPosChanged
.try_scrolling
	call Pokedex_GetScroll
	ld a, h
	or l
	jr z, Pokedex_ListingPosStayedSame
	dec hl
	call Pokedex_SetScroll
	jr Pokedex_ListingPosChanged

Pokedex_ListingMoveCursorDown:
; stays if the next position is past the list's end
	call Pokedex_GetScroll
	ld a, [wDexListingCursor]
	inc a
	ld c, a
	ld b, 0
	add hl, bc
	call Pokedex_CpListingEnd
	jr nc, Pokedex_ListingPosStayedSame
	ld a, c
	cp d
	jr nc, .try_scrolling
	ld [wDexListingCursor], a
	jr Pokedex_ListingPosChanged
.try_scrolling
	call Pokedex_GetScroll
	inc hl
	call Pokedex_SetScroll
	jr Pokedex_ListingPosChanged

Pokedex_ListingMoveUpOnePage:
	call Pokedex_GetScroll
	ld a, h
	or l
	jr z, Pokedex_ListingPosStayedSame
; If we're already less than page away from the top, go to the top.
	ld a, l
	sub d
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	jr nc, .set
	ld hl, 0
.set
	call Pokedex_SetScroll
	jr Pokedex_ListingPosChanged

Pokedex_ListingMoveDownOnePage:
; When moving down a page, the return value always report a change in position.
	call Pokedex_GetScroll
	ld c, d
	ld b, 0
	add hl, bc
	push hl
	add hl, bc
	call Pokedex_CpListingEnd
	pop hl
	jr c, .set ; not near the bottom: one page down
; near the bottom: the last page
	call Pokedex_GetMaxScroll
.set
	call Pokedex_SetScroll
	jr Pokedex_ListingPosChanged

Pokedex_ListingPosStayedSame:
	and a
	ret

Pokedex_ListingPosChanged:
	scf
	ret
Pokedex_FillColumn:
; Fills a column starting at hl, going downwards.
; b is the height of the column, and a is the tile it's filled with.
	push de
	ld de, SCREEN_WIDTH
.loop
	ld [hl], a
	add hl, de
	dec b
	jr nz, .loop
	pop de
	ret

String_UNOWN:
	db "UNOWN", -1
String_OutOf26:
	db "/26", -1
Pokedex_DrawDexEntryScreenBG:
	hlcoord 0, 0
	lb bc, 15, 18
	call Pokedex_PlaceBorder
	hlcoord 19, 0
	ld [hl], $34
	hlcoord 19, 1
	ld a, " "
	ld b, 15
	call Pokedex_FillColumn
	ld [hl], $39

; SELECT > SHINY, START > MAP
 
 	; SELECT > $48, $49, $4a
 	; > SHINY $61-63
 	hlcoord	1, 0
 	ld [hl], $57 ; new curved text border, left
 	inc hl
 
 	ld a, $48 ; SELECT 1
 	ld [hli], a
 	inc a ; $49, SELECT 2
 	ld [hli], a
 	inc a ; $4a, SELECT 3
 	ld [hli], a
 	ld a, $61 ; SHINY 1
 	ld [hli], a
 	inc a ; $62, SHINY 2
 	ld [hli], a
 	inc a ; $63, SHINY 2
 	ld [hli], a
 	ld [hl], $58 ; new curved text border, right
 
 ; clear the row for bottom menu
	hlcoord 1, 17
	ld bc, SCREEN_WIDTH - 2
	ld a, " "
	call ByteFill
	ld c, 4
 	call DelayFrames
; erase the bottom half of screen where info will go
 	lb bc, 8, SCREEN_WIDTH - 1 ; 8 tiles high, 19 tiles wide
 	hlcoord 1, 8 
 	call ClearBox
; horizonal skinny line ending in the page num tab
 	hlcoord 1, 8
 	ld bc, 19
 	ld a, $55
 	call ByteFill
; plain horizontal line
 	hlcoord 8, 5
 	ld a, $4e ; VRAM 1
 	ld bc, 12
 	call ByteFill
; place species name
 	ld a, [wTempSpecies]
 	ld [wCurSpecies], a
 	farcall DisplayDexMonType_CustomGFX
 	call GetPokemonName
	hlcoord 9, 2 ; (where the grid shows it)
 	call PlaceString ; mon species	
 ; .print_dex_num ; Print dex number: the 16-bit index, not the 8-bit ID
 	ld a, [wTempSpecies]
 	call GetPokemonIndexFromID
 	ld a, h
 	ld [wDexListingNumber], a
 	ld a, l
 	ld [wDexListingNumber + 1], a
 	hlcoord 10, 1
 	ld a, $5c ; No
 	ld [hli], a
 	ld a, $e8 ; .
 	ld [hli], a
 	ld de, wDexListingNumber
 	lb bc, PRINTNUM_LEADINGZEROS | 2, 3
 	call PrintNum
 ; up/down arrow indicators (none when opened from the party menu)
 	ldh a, [hDexDirectEntry]
 	and a
 	jr nz, .no_updown_arrows
 	hlcoord 19, 0
 	ld [hl], $3f
 	hlcoord 19, 16
 	ld [hl], $40
 
.no_updown_arrows
 ; place bottom row menu
	hlcoord 0, 17
	ld de, .MenuItems
	call Pokedex_PlaceString
	call Pokedex_PlaceFrontpicTopLeftCorner
; Check to see if we caught it.  Get out of here if we haven't.
 	ld a, [wTempSpecies]
 	call CheckCaughtMon
 	ret z
 ; place Caught ball icon
 	hlcoord 16, 1
 	ld [hl], $4f ; pokeball icon
	ret

.MenuItems:
	db $3b, " ", $79, $7a, " ", \ ; INFO
 		$71, $72, " ", \ ; STATS
 		$74, $75, $76, " ", \ ; MOVES
 		$77, $78, " ", \ ; AREA
 		$7d, $7e, \ ; EVO
 		$31, $7b, $7c, -1 ; PICS
 
 Pokedex_LoadTextboxSpaceGFX:
 	nop
 	push hl
 	push de
 	push bc
 	push af
 	call DelayFrame
 	ldh a, [rVBK]
 	push af
 	ld a, $1
 	ldh [rVBK], a
 	ld de, TextboxSpaceGFX
 	lb bc, BANK(TextboxSpaceGFX), 1
 	ld hl, vTiles2 tile " "
 	call Get2bpp
 	pop af
 	ldh [rVBK], a
 	pop af
 	pop bc
 	pop de
 	pop hl
 	ret

Pokedex_DrawOptionScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 2
	lb bc, 9, 18
	call Pokedex_PlaceBorder
	call Pokedex_PlaceOptionDescriptionBorder
	hlcoord 0, 1
	ld de, .Title
	call Pokedex_PlaceString
	hlcoord 3, 3
	ld de, .AtoZMode
 	call PlaceString
 	hlcoord 3, 5
	ld de, .NewMode
 	call PlaceString
 	hlcoord 3, 7
	ld de, .OldMode
	call PlaceString
	ld a, [wUnlockedUnownMode]
	and a
	hlcoord 3, 9
	jr z, .move_dex
	ld de, .UnownMode
	call PlaceString
	hlcoord 3, 11
.move_dex
	push hl
	CheckEventFlag EVENT_PLAYER_IS_THE_POKEMON_LEAGUE_CHAMPION
	pop hl
	ret z
	ld de, .MoveDex
	jmp PlaceString

.Title:
	db $3b, " Option ", $3c, -1

.MoveDex:
	db "Move Dex@"

.NewMode:
 	db "New #dex Mode@"
 
.OldMode:
 	db "Old #dex Mode@"
 
.AtoZMode:
 	db "A to Z Mode@"
.UnownMode:
	db "Unown Mode@"

Pokedex_DrawSearchScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 2
	lb bc, 14, 18
	call Pokedex_PlaceBorder
	hlcoord 0, 1
	ld de, .Title
	call Pokedex_PlaceString
	hlcoord 8, 7
	ld de, .TypeLeftRightArrows
	call Pokedex_PlaceString
	hlcoord 8, 9
	ld de, .TypeLeftRightArrows
	call Pokedex_PlaceString
	hlcoord 3, 7
	ld de, .Types
	call PlaceString
	hlcoord 3, 4
	ld de, .AreaSearch
	call PlaceString
	hlcoord 3, 12
	ld de, .TypeSearch
	call PlaceString
	hlcoord 3, 14
	ld de, .Cancel
	jmp PlaceString

.Title:
	db $3b, " Search ", $3c, -1

.TypeLeftRightArrows:
	db $3d, "        ", $3e, -1

.Types:
	db   "Type1"
	next "Type2"
	db   "@"

.AreaSearch:
	db "Area Search@"

.TypeSearch:
	db "Type Search@"

.Cancel:
	db "Cancel@"

Pokedex_DrawSearchResultsScreenBG:
	call Pokedex_FillBackgroundColor2
	hlcoord 0, 0
	lb bc, 7, 7
	call Pokedex_PlaceBorder
	hlcoord 0, 11
	lb bc, 5, 18
	call Pokedex_PlaceBorder
	hlcoord 1, 12
	ld de, .BottomWindowText
	call PlaceString
	ld a, [wDexConvertedMonType]
	cp DEXSEARCH_SOURCE_CURRENT_AREA
	jr nz, .print_count
	call Pokedex_GetLandmark
	ld a, [wDexCurLocation]
	ld e, a
	farcall GetLandmarkName
	hlcoord 1, 12
	ld bc, 18
	ld a, " "
	call ByteFill
	hlcoord 1, 12
	ld de, wStringBuffer1
	call PlaceString
	hlcoord 1, 13
	ld bc, 18
	ld a, " "
	call ByteFill
	hlcoord 1, 14
	ld de, .AreaTimeLabel
	call PlaceString
.print_count
	ld a, [wDexSearchResultCount + 1]
	ld [wDexListingNumber], a
	ld a, [wDexSearchResultCount]
	ld [wDexListingNumber + 1], a
	ld de, wDexListingNumber
	hlcoord 1, 16
	lb bc, 2, 3
	call PrintNum
	hlcoord 8, 0
	ld [hl], $59
	hlcoord 8, 1
	ld b, 7
	ld a, $5a
	call Pokedex_FillColumn
	hlcoord 8, 8
	ld [hl], $53
	hlcoord 8, 9
	ld [hl], $69
	hlcoord 8, 10
	ld [hl], $6a
	jmp Pokedex_PlaceFrontpicTopLeftCorner

.BottomWindowText:
	db   "Search Results"
	next "  Type"
	next "    Found"
	db   "@"

.AreaTimeLabel:
	db "  Time@"

Pokedex_SearchResultsTime_Morn:
	db "Morn@"

Pokedex_SearchResultsTime_Day:
	db "Day@"

Pokedex_SearchResultsTime_Night:
	db "Night@"

Pokedex_PlaceSearchResultsTypeStrings:
	hlcoord 0, 14
	lb bc, 2, 9
	call ClearBox
	ld a, [wDexConvertedMonType]
	cp DEXSEARCH_SOURCE_CURRENT_AREA
	jr nz, .type_search
	call Pokedex_SearchCurrentArea_GetGrassTimeOfDayIndex
	hlcoord 1, 14
	and a
	ld de, Pokedex_SearchResultsTime_Morn
	jr z, .place_area_time
	cp DAY_F
	ld de, Pokedex_SearchResultsTime_Day
	jr z, .place_area_time
	ld de, Pokedex_SearchResultsTime_Night
.place_area_time
	jmp PlaceString

.type_search
	ld a, [wDexSearchMonType1]
	hlcoord 0, 14
	call Pokedex_PlaceTypeString
	ld a, [wDexSearchMonType1]
	ld b, a
	ld a, [wDexSearchMonType2]
	and a
	ret z
	cp b
	ret z
	hlcoord 2, 15
	call Pokedex_PlaceTypeString
	hlcoord 1, 15
	ld [hl], "/"
.done
	ret

Pokedex_DrawUnownModeBG:
; Ported from sour: the picture at the top left, an "UNOWN nn/26" box
; under it and every letter in a 5-wide A-Z grid on the right ("-" for
; letters not caught yet). The Unown font covers tiles $40-$5a, so the
; divider pieces come from Pokedex_LoadUnownModeDividers at $62-$65
; ($64 top junction, $65 vertical, $62 / $63 side junctions); $5b is
; the bottom junction.
	call Pokedex_FillBackgroundColor2
	hlcoord 8, 1
	lb bc, 11, 10
	call Pokedex_PlaceBorder
	hlcoord 0, 1
	lb bc, 7, 7
	call Pokedex_PlaceBorder
	hlcoord 2, 14
	lb bc, 1, 13
	call Pokedex_PlaceBorder
	hlcoord 0, 10
	lb bc, 2, 7
	call Pokedex_PlaceBorder
	hlcoord 8, 2
	ld b, 7
	ld a, $65
	call Pokedex_FillColumn
	hlcoord 8, 1
	ld [hl], $64
	hlcoord 8, 9
	ld [hl], $62
	hlcoord 2, 15
	ld [hl], $3d
	hlcoord 16, 15
	ld [hl], $3e
	hlcoord 8, 10
	ld [hl], $63
	hlcoord 8, 13
	ld [hl], $5b
	hlcoord 8, 11
	ld b, 2
	ld a, $65
	call Pokedex_FillColumn
	hlcoord 1, 11
	ld de, String_UNOWN
	call Pokedex_PlaceString
	hlcoord 5, 12
	ld de, String_OutOf26
	call Pokedex_PlaceString
	call PrintUnownCaught
	hlcoord 1, 2
	call PlaceFrontpicAtHL
; a dash for every letter...
	ld c, NUM_UNOWN
	ld hl, UnownModeLetterAndCursorCoords
.loop_dashes
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld [hl], "-"
	pop hl
rept 4
	inc hl
endr
	dec c
	jr nz, .loop_dashes
; ...then the caught ones over them
	lb bc, 0, NUM_UNOWN ; b = count, c = loop bound
	ld hl, wUnownDex
.loop
	ld a, [hli]
	and a
	jr z, .done
	dec a
	ld e, a
	ld d, 0
	push hl
	push af
	ld hl, UnownModeLetterAndCursorCoords
rept 4
	add hl, de
endr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	add FIRST_UNOWN_CHAR ; Unown A
	ld [hl], a
	pop hl
	inc b
	dec c
	jr nz, .loop
.done
	ld a, b
	ld [wDexUnownCount], a
	ret

PrintUnownCaught:
; "nn" of "UNOWN nn/26"
	ld hl, wUnownDex
	ld b, 0
.loop
	ld a, [hli]
	and a
	jr z, .print
	inc b
	ld a, b
	cp NUM_UNOWN
	jr c, .loop
.print
	hlcoord 3, 12
	ld de, wStringBuffer2
	ld a, b
	ld [de], a
	lb bc, 1, 2
	jmp PrintNum

UnownModeLetterAndCursorCoords:
; entries correspond to Unown forms
;           letter, cursor
	dwcoord  10, 2,   9, 2 ; A
	dwcoord  12, 2,  11, 2 ; B
	dwcoord  14, 2,  13, 2 ; C
	dwcoord  16, 2,  15, 2 ; D
	dwcoord  18, 2,  17, 2 ; E
	dwcoord  10, 4,   9, 4 ; F
	dwcoord  12, 4,  11, 4 ; G
	dwcoord  14, 4,  13, 4 ; H
	dwcoord  16, 4,  15, 4 ; I
	dwcoord  18, 4,  17, 4 ; J
	dwcoord  10, 6,   9, 6 ; K
	dwcoord  12, 6,  11, 6 ; L
	dwcoord  14, 6,  13, 6 ; M
	dwcoord  16, 6,  15, 6 ; N
	dwcoord  18, 6,  17, 6 ; O
	dwcoord  10, 8,   9, 8 ; P
	dwcoord  12, 8,  11, 8 ; Q
	dwcoord  14, 8,  13, 8 ; R
	dwcoord  16, 8,  15, 8 ; S
	dwcoord  18, 8,  17, 8 ; T
	dwcoord  10,10,   9,10 ; U
	dwcoord  12,10,  11,10 ; V
	dwcoord  14,10,  13,10 ; W
	dwcoord  16,10,  15,10 ; X
	dwcoord  18,10,  17,10 ; Y
	dwcoord  10,12,   9,12 ; Z

Pokedex_FillBackgroundColor2:
	hlcoord 0, 0
	ld a, $32
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	jmp ByteFill

Pokedex_PlaceFrontpicTopLeftCorner:
	hlcoord 1, 1
PlaceFrontpicAtHL:
	xor a
	ld b, $7
.row
	ld c, $7
	push af
	push hl
.col
	ld [hli], a
	add $7
	dec c
	jr nz, .col
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	pop af
	inc a
	dec b
	jr nz, .row
	ret

Pokedex_PlaceString:
.loop
	ld a, [de]
	cp -1
	ret z
	inc de
	ld [hli], a
	jr .loop

Pokedex_PlaceBorder:
	push hl
	ld a, $33
	ld [hli], a
	ld d, $34
	call .FillRow
	ld a, $35
	ld [hl], a
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
.loop
	push hl
	ld a, $36
	ld [hli], a
	ld d, $7f
	call .FillRow
	ld a, $37
	ld [hl], a
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .loop
	ld a, $38
	ld [hli], a
	ld d, $39
	call .FillRow
	ld a, $3a
	ld [hl], a
	ret

.FillRow:
	ld e, c
.row_loop
	ld a, e
	and a
	ret z
	ld a, d
	ld [hli], a
	dec e
	jr .row_loop

Pokedex_PrintListing:
; Prints the list of Pokémon on the main Pokédex screen.
	ld c, 11
; Clear (2 * [wDexListingHeight] + 1) by 11 box starting at 0,1
	hlcoord 0, 1
	ld a, [wDexListingHeight]
	add a
	inc a
	ld b, a
	ld a, " "
	call Pokedex_FillBox

; Load de with wPokedexOrder + 2 * [wDexListingScrollOffset]
	call Pokedex_GetScroll
	add hl, hl
	ld de, wPokedexOrder
	add hl, de
	ld e, l
	ld d, h
	hlcoord 0, 2
	ld a, [wDexListingHeight]
.loop
	push af
	push hl
	ld h, d
	ld l, e
	call Pokedex_ReadOrderIndex
	pop hl
	push de
	push hl
	call nz, .PrintEntry
	pop hl
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	pop de
	inc de
	inc de
	pop af
	dec a
	jr nz, .loop
	jmp Pokedex_LoadSelectedMonTiles

.PrintEntry:
; Prints entry bc (a 16-bit species index) of the list on the main Pokédex
; screen. Works on the index alone: no species ID is allocated.
	call Pokedex_PrintNumberIfOldMode
	call Pokedex_PlaceDefaultStringIfNotSeen
	ret c
	call Pokedex_PlaceCaughtSymbolIfCaught
	push hl
	call Pokedex_GetIndexName
	pop hl
	jmp PlaceString

Pokedex_GetIndexName:
; de = wStringBuffer1 = the name of species index bc. Preserves bc.
	push bc
	ld h, b
	ld l, c
	ld de, PokemonNames
	ld bc, MON_NAME_LENGTH - 1
	call GetIndexedTableEntry
	ld de, wStringBuffer1
	ld a, BANK(PokemonNames)
	call FarCopyBytes
	ld a, "@"
	ld [wStringBuffer1 + MON_NAME_LENGTH - 1], a
	ld de, wStringBuffer1
	pop bc
	ret

Pokedex_PrintNumberIfOldMode:
; the number of species index bc. Preserves bc, hl.
	ld a, [wCurDexMode]
	cp DEXMODE_OLD
	ret nz

.printnum
	ld a, b
	ld [wDexListingNumber], a
	ld a, c
	ld [wDexListingNumber + 1], a
	push bc
	push hl
	ld de, -SCREEN_WIDTH
	add hl, de
	ld de, wDexListingNumber
	lb bc, PRINTNUM_LEADINGZEROS | 2, 3
	call PrintNum
	pop hl
	pop bc
	ret

Pokedex_PlaceCaughtSymbolIfCaught:
	call Pokedex_IndexCaught
	jr nz, .place_caught_symbol
	inc hl
	ret

.place_caught_symbol
	ld a, $4f
	ld [hli], a
	ret

Pokedex_PlaceDefaultStringIfNotSeen:
	call Pokedex_IndexSeen
	ret nz
	ld a, [wDexConvertedMonType]
	cp DEXSEARCH_SOURCE_CURRENT_AREA
	jr nz, .not_seen
	ld a, [wJumptableIndex]
	cp DEXSTATE_SEARCH_RESULTS_SCR
	jr z, .allow_name
	cp DEXSTATE_UPDATE_SEARCH_RESULTS_SCR
	jr z, .allow_name
.not_seen
	inc hl
	ld de, .NameNotSeen
	call PlaceString
	scf
	ret

.allow_name
	and a
	ret

.NameNotSeen:
	db "-----@"

Pokedex_DrawFootprint:
; (rows 3-4: the name is on row 2, like on the grid)
	hlcoord 18, 3
	ld a, $6d ; $62
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord 18, 4
	ld a, $6f ; $64
	ld [hli], a
	inc a
	ld [hl], a
	ret

Pokedex_GetSelectedMon:
; Gets the species of the currently selected Pokémon. This corresponds to the
; position of the cursor in the main listing, but this function can be used
; on all Pokédex screens.
	call Pokedex_GetScroll
	ld a, [wDexListingCursor]
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	add hl, hl
	ld de, wPokedexOrder
	add hl, de
	call Pokedex_ReadOrderEntry
	ld [wTempSpecies], a
	ret

Pokedex_ReadOrderEntry::
; hl = an entry of wPokedexOrder (WRAM bank 3): a = its species ID, 0 if empty.
; Preserves bc, de, hl.
	push hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexOrder)
	ldh [rSVBK], a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	ldh [rSVBK], a
	ld a, h
	or l
	call nz, GetPokemonIDFromIndex
	pop hl
	ret

Pokedex_ReadOrderIndex::
; hl = an entry of wPokedexOrder (WRAM bank 3): bc = its 16-bit index (0 if
; empty), and z if it is 0. Preserves de, hl.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexOrder)
	ldh [rSVBK], a
	ld a, [hli]
	ld c, a
	ld a, [hld]
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	or c
	ret

Pokedex_WriteOrderIndex:
; Store 16-bit index bc (0 to clear) at hl in wPokedexOrder, then hl += 2.
; Preserves bc, de.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexOrder)
	ldh [rSVBK], a
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	pop af
	ldh [rSVBK], a
	ret

Pokedex_IndexCaught:
; nz if species index bc is caught. Preserves bc, de, hl.
	push hl
	push de
	ld hl, wPokedexCaught
	ld d, CHECK_FLAG
	jr Pokedex_IndexFlag

Pokedex_IndexSeen:
; nz if species index bc is seen. Preserves bc, de, hl.
	push hl
	push de
	ld hl, wPokedexSeen
	ld d, CHECK_FLAG
Pokedex_IndexFlag:
	push bc
	call PokedexFlagAction
	jmp PopBCDEHL

Pokedex_ClearOrder:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexOrder)
	ldh [rSVBK], a
	ld hl, wPokedexOrder
	ld bc, wPokedexOrderEnd - wPokedexOrder
	xor a
	call ByteFill
	pop af
	ldh [rSVBK], a
	ret

Pokedex_CheckCaught:
	push de
	push hl
	ld a, [wTempSpecies]
	call CheckCaughtMon
	pop hl
	pop de
	ret

Pokedex_CheckSeen:
	push de
	push hl
	ld a, [wTempSpecies]
	call CheckSeenMon
	; ld a, 1 ; DEBUG, to unlock all unseen mon
 	; and a ; DEBUG, to unlock all unseen mon
	pop hl
	pop de
	ret

Pokedex_OrderMonsByMode:
	call Pokedex_ClearOrder
	ld a, [wCurDexMode]
	ld hl, .Jumptable
	call Pokedex_LoadPointer
	jp hl

.Jumptable:
	dw .NewMode
	dw .OldMode
	dw Pokedex_ABCMode

; The orders hold 16-bit indexes and are built from them: no species ID is
; allocated for the list.
.NewMode:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexOrder)
	ldh [rSVBK], a
	ld hl, NewPokedexOrder
	ld de, wPokedexOrder
	ld bc, 2 * NUM_POKEMON
	call CopyBytes
	pop af
	ldh [rSVBK], a
	jr .FindLastSeen

.OldMode:
	ld hl, wPokedexOrder
	ld bc, 1
.loopold
	call Pokedex_WriteOrderIndex
	inc bc
	ld a, c
	cp LOW(NUM_POKEMON + 1)
	jr nz, .loopold
	ld a, b
	cp HIGH(NUM_POKEMON + 1)
	jr nz, .loopold
	; fallthrough

.FindLastSeen:
; the list ends after its last seen mon
	ld hl, wPokedexOrder + 2 * (NUM_POKEMON - 1)
	ld de, NUM_POKEMON
.loopfindend
	call Pokedex_ReadOrderIndex
	dec hl
	dec hl
	call Pokedex_IndexSeen
	jr nz, .foundend
	dec de
	ld a, d
	or e
	jr nz, .loopfindend
.foundend
	ld a, e
	ld [wDexListingEnd], a
	ld a, d
	ld [wDexListingEnd + 1], a
	ret

Pokedex_ABCMode:
; seen mons only, in alphabetical order (the rest stays cleared)
	ld hl, wPokedexOrder
	ld de, AlphabeticalPokedexOrder
.loop1abc
	ld a, [de]
	inc de
	ld c, a
	ld a, [de]
	inc de
	ld b, a
	call Pokedex_IndexSeen
	call nz, Pokedex_WriteOrderIndex
	ld a, e
	cp LOW(AlphabeticalPokedexOrder + 2 * NUM_POKEMON)
	jr nz, .loop1abc
	ld a, d
	cp HIGH(AlphabeticalPokedexOrder + 2 * NUM_POKEMON)
	jr nz, .loop1abc
	; (hl - wPokedexOrder) / 2 entries
	ld de, $10000 - wPokedexOrder
	add hl, de
	srl h
	rr l
	ld a, l
	ld [wDexListingEnd], a
	ld a, h
	ld [wDexListingEnd + 1], a
	ret

INCLUDE "data/pokemon/dex_order_alpha.asm"

INCLUDE "data/pokemon/dex_order_new.asm"

Pokedex_GetOptionIndex:
; a = the option screen entry under the cursor (Move Dex is always 4)
	ld a, [wUnlockedUnownMode]
	and a
	ld a, [wDexArrowCursorPosIndex]
	ret nz
	cp 3
	ret c
	inc a
	ret

Pokedex_PlaceOptionDescriptionBorder:
	hlcoord 0, 13
	lb bc, 3, 18
	jmp Pokedex_PlaceBorder

Pokedex_DisplayModeDescription:
	xor a
	ldh [hBGMapMode], a
	call Pokedex_PlaceOptionDescriptionBorder
	call Pokedex_GetOptionIndex
	ld hl, .Modes
	call Pokedex_LoadPointer
	ld e, l
	ld d, h
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ret

.Modes:
	dw .ABCMode
	dw .NewMode
	dw .OldMode
	dw .UnownMode
	dw .MoveDex

.MoveDex:
	db   "Browse every move"
	next "and its details.@"

.NewMode:
	db   "<PK><MN> are listed by"
 	next "evolution type.@"	

.OldMode:
	db   "<PK><MN> are listed by"
 	next "official type.@"

.ABCMode:
	db   "<PK><MN> are listed"
 	next "alphabetically.@"
 
.UnownMode:
	db   "UNOWN are listed"
 	next "by forms.@"

Pokedex_DisplayChangingModesMessage:
	xor a
	ldh [hBGMapMode], a
	call Pokedex_PlaceOptionDescriptionBorder
	ld de, String_ChangingModesPleaseWait
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ld c, 64
	call DelayFrames
	ld de, SFX_CHANGE_DEX_MODE
	call PlaySFX
	ld c, 64
	jmp DelayFrames

String_ChangingModesPleaseWait:
	db   "Changing modes."
	next "Please wait.@"

Pokedex_UpdateSearchMonType:
	ld a, [wDexArrowCursorPosIndex]
	cp 1
	jr c, .no_change
	cp 3
	jr nc, .no_change
	ld hl, hJoyLast
	ld a, [hl]
	and D_LEFT
	jr nz, Pokedex_PrevSearchMonType
	ld a, [hl]
	and D_RIGHT
	jr nz, Pokedex_NextSearchMonType
.no_change
	and a
	ret

Pokedex_PrevSearchMonType:
	ld a, [wDexArrowCursorPosIndex]
	cp 1
	jr nz, .type2

	ld hl, wDexSearchMonType1
	ld a, [hl]
	cp 1
	jr z, .wrap_around
	dec [hl]
	jr .done

.type2
	ld hl, wDexSearchMonType2
	ld a, [hl]
	and a
	jr z, .wrap_around
	dec [hl]
	jr .done

.wrap_around
	ld [hl], NUM_TYPES - 1

.done
	scf
	ret

Pokedex_NextSearchMonType:
	ld a, [wDexArrowCursorPosIndex]
	cp 1
	jr nz, .type2

	ld hl, wDexSearchMonType1
	ld a, [hl]
	cp NUM_TYPES - 1
	jr nc, .type1_wrap_around
	inc [hl]
	jr .done
.type1_wrap_around
	ld [hl], 1
	jr .done

.type2
	ld hl, wDexSearchMonType2
	ld a, [hl]
	cp NUM_TYPES - 1
	jr nc, .type2_wrap_around
	inc [hl]
	jr .done
.type2_wrap_around
	ld [hl], 0

.done
	scf
	ret

Pokedex_PlaceSearchScreenTypeStrings:
	xor a
	ldh [hBGMapMode], a
	hlcoord 9, 6
	lb bc, 4, 8
	ld a, " "
	call Pokedex_FillBox
	ld a, [wDexSearchMonType1]
	hlcoord 9, 7
	call Pokedex_PlaceTypeString
	ld a, [wDexSearchMonType2]
	hlcoord 9, 9
	call Pokedex_PlaceTypeString
	ld a, $1
	ldh [hBGMapMode], a
	ret

Pokedex_PlaceTypeString:
	push hl
	ld e, a
	ld d, 0
	ld hl, PokedexTypeSearchStrings
rept POKEDEX_TYPE_STRING_LENGTH
	add hl, de
endr
	ld e, l
	ld d, h
	pop hl
	jmp PlaceString

INCLUDE "data/types/search_strings.asm"

Pokedex_PrepSearchResultsWindowText:
	ld a, [wDexConvertedMonType]
	cp DEXSEARCH_SOURCE_CURRENT_AREA
	jr z, .area_search
	ld hl, .ResultsSuffix
	ld de, wStringBuffer3
	jr .copy_suffix

.area_search
	call Pokedex_GetLandmark
	ld a, [wDexCurLocation]
	ld e, a
	farcall GetLandmarkName
	ld hl, wStringBuffer1
	ld b, 8
.skip_visible_prefix
	ld a, [hli]
	cp "@"
	jr z, .empty_suffix
	dec b
	jr nz, .skip_visible_prefix
	ld de, wStringBuffer3
.copy_suffix
	ld a, [hli]
	ld [de], a
	inc de
	cp "@"
	ret z
	jr .copy_suffix

.empty_suffix
	ld a, "@"
	ld [wStringBuffer3], a
	ret

.ResultsSuffix
	db "esults@"

Pokedex_SearchForMons:
	ld a, [wDexSearchMonType2]
	and a
	call nz, .Search
	ld a, [wDexSearchMonType1]
	and a
	ret z
	; fallthrough

.Search:
	dec a
	ld e, a
	ld d, 0
	ld hl, PokedexTypeSearchConversionTable
	add hl, de
	ld a, [hl]
	ld [wDexConvertedMonType], a
; Keep the seen mons of that type, by index (no species ID is allocated).
	xor a
	ld [wDexSearchResultCount], a
	ld [wDexSearchResultCount + 1], a
	ld hl, wPokedexOrder
	ld de, wPokedexOrder
.loop
	call Pokedex_ReadOrderIndex
	jr z, .next_mon
	call Pokedex_IndexSeen
	jr z, .next_mon
	call Pokedex_IndexHasSearchType
	jr nz, .next_mon
	push hl
	ld h, d
	ld l, e
	call Pokedex_WriteOrderIndex
	ld d, h
	ld e, l
	pop hl
	call Pokedex_IncSearchResultCount

.next_mon
	inc hl
	inc hl
	ld a, l
	cp LOW(wPokedexOrder + 2 * NUM_POKEMON)
	jr nz, .loop
	ld a, h
	cp HIGH(wPokedexOrder + 2 * NUM_POKEMON)
	jr nz, .loop
	; fallthrough

Pokedex_ClearRemainingSearchResults:
	call Pokedex_GetSearchResultsEnd
	ld bc, 0
.zero_remaining_mons
	ld a, l
	cp LOW(wPokedexOrder + 2 * NUM_POKEMON)
	jr nz, .zero
	ld a, h
	cp HIGH(wPokedexOrder + 2 * NUM_POKEMON)
	ret z
.zero
	call Pokedex_WriteOrderIndex
	jr .zero_remaining_mons

Pokedex_GetSearchResultsEnd:
; hl = wPokedexOrder + 2 * [wDexSearchResultCount] (past the last result)
	ld hl, wDexSearchResultCount
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, hl
	ld bc, wPokedexOrder
	add hl, bc
	ret

Pokedex_IncSearchResultCount:
; Preserves bc, de, hl.
	push hl
	ld hl, wDexSearchResultCount
	inc [hl]
	jr nz, .done
	inc hl
	inc [hl]
.done
	pop hl
	ret

Pokedex_IndexHasSearchType:
; z if species index bc has type [wDexConvertedMonType], read from its base
; data. Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld h, b
	ld l, c
	ld de, BaseData + BASE_TYPES
	ld bc, BASE_DATA_SIZE
	call GetIndexedTableEntry
	ld a, BANK(BaseData)
	call GetFarWord ; l = type 1, h = type 2
	ld a, [wDexConvertedMonType]
	cp l
	jr z, .done
	cp h
.done
	jmp PopBCDEHL

Pokedex_SearchCurrentAreaMons:
	xor a
	ld [wDexSearchResultCount], a
	ld [wDexSearchResultCount + 1], a
	call Pokedex_SearchCurrentArea_GetSectionFlags
	bit 0, a
	call nz, .AddGrassMons
	call Pokedex_SearchCurrentArea_GetSectionFlags
	bit 1, a
	call nz, .AddSurfMons
	jr Pokedex_ClearRemainingSearchResults

.AddGrassMons
	call Pokedex_SearchCurrentArea_GetGrassPointer
	ret nc
	ld bc, 5
	add hl, bc
	call Pokedex_SearchCurrentArea_GetGrassTimeOfDayIndex
	and a
	jr z, .grass_loop
	ld bc, NUM_GRASSMON * AREA_ENTRY_SIZE_BYTES
	cp 1
	jr z, .apply_grass_offset
	add hl, bc
.apply_grass_offset
	add hl, bc
.grass_loop
	ld b, NUM_GRASSMON
.next_grass_mon
	inc hl ; skip level
	ld a, BANK(JohtoGrassWildMons)
	push hl
	push bc
	call GetFarWord
	ld b, h
	ld c, l
	call Pokedex_AddSearchResult
	pop bc
	pop hl
	inc hl
	inc hl
	dec b
	jr nz, .next_grass_mon
	ret

.AddSurfMons
	call Pokedex_SearchCurrentArea_GetSurfPointer
	ret nc
	ld bc, 3
	add hl, bc
	ld b, NUM_WATERMON
.next_surf_mon
	inc hl ; skip level
	ld a, BANK(JohtoWaterWildMons)
	push hl
	push bc
	call GetFarWord
	ld b, h
	ld c, l
	call Pokedex_AddSearchResult
	pop bc
	pop hl
	inc hl
	inc hl
	dec b
	jr nz, .next_surf_mon
	ret

Pokedex_AddSearchResult:
; Append species index bc to the results unless they already hold it.
	ld d, b
	ld e, c
	push de
	call Pokedex_GetSearchResultsEnd
	pop de
.loop
	ld a, l
	cp LOW(wPokedexOrder)
	jr nz, .check
	ld a, h
	cp HIGH(wPokedexOrder)
	jr z, .append
.check
	dec hl
	dec hl
	call Pokedex_ReadOrderIndex
	ld a, c
	cp e
	jr nz, .loop
	ld a, b
	cp d
	jr nz, .loop
	ret

.append
	push de
	call Pokedex_GetSearchResultsEnd
	pop bc
	call Pokedex_WriteOrderIndex
	jmp Pokedex_IncSearchResultCount

Pokedex_SearchCurrentArea_GetSectionFlags:
; bit 0 = grass, bit 1 = surf
	xor a
	push af
	call Pokedex_SearchCurrentArea_GetGrassPointer
	pop bc
	ld a, b
	jr nc, .no_grass
	or 1
.no_grass
	push af
	call Pokedex_SearchCurrentArea_GetSurfPointer
	pop bc
	ld a, b
	ret nc
	or 2
.no_surf
	ret

Pokedex_SearchCurrentArea_GetGrassTimeOfDayIndex:
	ld a, [wTimeOfDay]
	cp EVE_F
	ret nz
	ld a, DAY_F
	ret

Pokedex_SearchCurrentArea_CheckGrassSwarm:
	ld hl, wSwarmFlags
	bit SWARMFLAGS_ALT_SWARM_F, [hl]
	jr nz, .alt_swarm
	farcall IsSwarmActive
	jr nc, .not_found
	ld hl, SwarmGrassWildMons
	jr .check_map

.alt_swarm
	ld hl, SwarmGrassWildMonsAlt
.check_map
	call Pokedex_SearchCurrentArea_CopyCurrMapDE
	ld a, [wSwarmMapGroup]
	cp d
	jr nz, .not_found
	ld a, [wSwarmMapNumber]
	cp e
	jr z, Pokedex_SearchCurrentArea_LookUpGrassWildmonsForMapDE

.not_found
	and a
	ret

Pokedex_SearchCurrentArea_CheckWaterSwarm:
	ld hl, SwarmWaterWildMons
	call Pokedex_SearchCurrentArea_CopyCurrMapDE
	ld a, [wSwarmMapGroup]
	cp d
	jr nz, .not_found
	ld a, [wSwarmMapNumber]
	cp e
	jr z, Pokedex_SearchCurrentArea_LookUpWaterWildmonsForMapDE

.not_found
	and a
	ret

Pokedex_SearchCurrentArea_CopyCurrMapDE:
	ld a, [wMapGroup]
	ld d, a
	ld a, [wMapNumber]
	ld e, a
	ret

Pokedex_SearchCurrentArea_GetGrassPointer:
	call Pokedex_SearchCurrentArea_CheckGrassSwarm
	ret c

	ld hl, JohtoGrassWildMons
	call Pokedex_SearchCurrentArea_CopyCurrMapDE
	; fallthrough

Pokedex_SearchCurrentArea_LookUpGrassWildmonsForMapDE:
	ld bc, GRASS_WILDDATA_LENGTH

.loop
	push hl
	ld a, BANK(JohtoGrassWildMons)
	call GetFarByte
	inc a
	jr z, .no_match
	dec a
	cp d
	jr nz, .next
	inc hl
	ld a, BANK(JohtoGrassWildMons)
	call GetFarByte
	cp e
	jr z, .found
	; fallthrough

.next
	pop hl
	add hl, bc
	jr .loop

.no_match
	pop hl
	and a
	ret

.found
	pop hl
	scf
	ret

Pokedex_SearchCurrentArea_GetSurfPointer:
	call Pokedex_SearchCurrentArea_CheckWaterSwarm
	ret c

	ld hl, JohtoWaterWildMons
	call Pokedex_SearchCurrentArea_CopyCurrMapDE
	; fallthrough

Pokedex_SearchCurrentArea_LookUpWaterWildmonsForMapDE:
	ld bc, WATER_WILDDATA_LENGTH

.loop
	push hl
	ld a, BANK(JohtoWaterWildMons)
	call GetFarByte
	inc a
	jr z, .no_match
	dec a
	cp d
	jr nz, .next
	inc hl
	ld a, BANK(JohtoWaterWildMons)
	call GetFarByte
	cp e
	jr z, .found

.next
	pop hl
	add hl, bc
	jr .loop

.no_match
	pop hl
	and a
	ret

.found
	pop hl
	scf
	ret

INCLUDE "data/types/search_types.asm"

Pokedex_DisplayTypeNotFoundMessage:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	ld de, .TypeNotFound
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ld c, $80
	jmp DelayFrames

.TypeNotFound:
	db   "The specified type"
	next "was not found.@"

Pokedex_DisplayCurrentAreaNotFoundMessage:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Pokedex_PlaceBorder
	ld de, .CurrentAreaNotFound
	hlcoord 1, 14
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ld c, $80
	jmp DelayFrames

.CurrentAreaNotFound:
	db   "No wild encounters"
	next "are here now.@"

Pokedex_PutOldModeCursorOAM:
	ld hl, .CursorOAM
	ld a, [wDexListingCursor]
	or a
	jr nz, .okay
	ld hl, .CursorAtTopOAM
.okay
	jmp Pokedex_LoadCursorOAM

.CursorOAM:
	dbsprite  9,  3, -1,  0, $30, 7
	dbsprite  9,  2, -1,  0, $31, 7
	dbsprite 10,  2, -1,  0, $32, 7
	dbsprite 11,  2, -1,  0, $32, 7
	dbsprite 12,  2, -1,  0, $32, 7
	dbsprite 13,  2, -1,  0, $33, 7
	dbsprite 16,  2, -2,  0, $33, 7 | X_FLIP
	dbsprite 17,  2, -2,  0, $32, 7 | X_FLIP
	dbsprite 18,  2, -2,  0, $32, 7 | X_FLIP
	dbsprite 19,  2, -2,  0, $32, 7 | X_FLIP
	dbsprite 20,  2, -2,  0, $31, 7 | X_FLIP
	dbsprite 20,  3, -2,  0, $30, 7 | X_FLIP
	dbsprite  9,  4, -1,  0, $30, 7 | Y_FLIP
	dbsprite  9,  5, -1,  0, $31, 7 | Y_FLIP
	dbsprite 10,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 11,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 12,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 13,  5, -1,  0, $33, 7 | Y_FLIP
	dbsprite 16,  5, -2,  0, $33, 7 | X_FLIP | Y_FLIP
	dbsprite 17,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 18,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 19,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  5, -2,  0, $31, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  4, -2,  0, $30, 7 | X_FLIP | Y_FLIP
	db -1

.CursorAtTopOAM:
; OAM data for when the cursor is at the top of the list. The tiles at the top
; are cut off so they don't show up outside the list area.
	dbsprite  9,  3, -1,  0, $30, 7
	dbsprite  9,  2, -1,  0, $34, 7
	dbsprite 10,  2, -1,  0, $35, 7
	dbsprite 11,  2, -1,  0, $35, 7
	dbsprite 12,  2, -1,  0, $35, 7
	dbsprite 13,  2, -1,  0, $36, 7
	dbsprite 16,  2, -2,  0, $36, 7 | X_FLIP
	dbsprite 17,  2, -2,  0, $35, 7 | X_FLIP
	dbsprite 18,  2, -2,  0, $35, 7 | X_FLIP
	dbsprite 19,  2, -2,  0, $35, 7 | X_FLIP
	dbsprite 20,  2, -2,  0, $34, 7 | X_FLIP
	dbsprite 20,  3, -2,  0, $30, 7 | X_FLIP
	dbsprite  9,  4, -1,  0, $30, 7 | Y_FLIP
	dbsprite  9,  5, -1,  0, $31, 7 | Y_FLIP
	dbsprite 10,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 11,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 12,  5, -1,  0, $32, 7 | Y_FLIP
	dbsprite 13,  5, -1,  0, $33, 7 | Y_FLIP
	dbsprite 16,  5, -2,  0, $33, 7 | X_FLIP | Y_FLIP
	dbsprite 17,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 18,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 19,  5, -2,  0, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  5, -2,  0, $31, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  4, -2,  0, $30, 7 | X_FLIP | Y_FLIP
	db -1

Pokedex_UpdateSearchResultsCursorOAM:
	ld a, [wCurDexMode]
	cp DEXMODE_OLD
	jmp z, Pokedex_PutOldModeCursorOAM
	ld hl, .CursorOAM
	jr Pokedex_LoadCursorOAM

.CursorOAM:
	dbsprite  9,  3, -1,  3, $30, 7
	dbsprite  9,  2, -1,  3, $31, 7
	dbsprite 10,  2, -1,  3, $32, 7
	dbsprite 11,  2, -1,  3, $32, 7
	dbsprite 12,  2, -1,  3, $32, 7
	dbsprite 13,  2, -1,  3, $33, 7
	dbsprite 16,  2, -2,  3, $33, 7 | X_FLIP
	dbsprite 17,  2, -2,  3, $32, 7 | X_FLIP
	dbsprite 18,  2, -2,  3, $32, 7 | X_FLIP
	dbsprite 19,  2, -2,  3, $32, 7 | X_FLIP
	dbsprite 20,  2, -2,  3, $31, 7 | X_FLIP
	dbsprite 20,  3, -2,  3, $30, 7 | X_FLIP
	dbsprite  9,  4, -1,  3, $30, 7 | Y_FLIP
	dbsprite  9,  5, -1,  3, $31, 7 | Y_FLIP
	dbsprite 10,  5, -1,  3, $32, 7 | Y_FLIP
	dbsprite 11,  5, -1,  3, $32, 7 | Y_FLIP
	dbsprite 12,  5, -1,  3, $32, 7 | Y_FLIP
	dbsprite 13,  5, -1,  3, $33, 7 | Y_FLIP
	dbsprite 16,  5, -2,  3, $33, 7 | X_FLIP | Y_FLIP
	dbsprite 17,  5, -2,  3, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 18,  5, -2,  3, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 19,  5, -2,  3, $32, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  5, -2,  3, $31, 7 | X_FLIP | Y_FLIP
	dbsprite 20,  4, -2,  3, $30, 7 | X_FLIP | Y_FLIP
	db -1

Pokedex_LoadCursorOAM:
	ld de, wShadowOAMSprite00
.loop
	ld a, [hl]
	cp -1
	ret z
	ld a, [wDexListingCursor]
	and $7
	swap a
	add [hl] ; y
	inc hl
	ld [de], a
	inc de
	ld a, [hli] ; x
	ld [de], a
	inc de
	ld a, [hli] ; tile id
	ld [de], a
	inc de
	ld a, [hli] ; attributes
	ld [de], a
	inc de
	jr .loop

Pokedex_InitArrowCursor:
	xor a
	ld [wDexArrowCursorPosIndex], a
	ld [wDexArrowCursorDelayCounter], a
	ld [wDexArrowCursorBlinkCounter], a
	ret

Pokedex_MoveArrowCursor:
; bc = [de] - 1
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	dec a
	ld c, a
	inc de
	call Pokedex_BlinkArrowCursor

	ld hl, hJoyPressed
	ld a, [hl]
	and D_LEFT | D_UP
	and b
	jr nz, .pressed_left_or_up
	ld a, [hl]
	and D_RIGHT | D_DOWN
	and b
	jr nz, .pressed_right_or_down
	ld a, [hl]
	and SELECT
	and b
	jr nz, .select
	call Pokedex_ArrowCursorDelay
	jr c, .no_action
	ld hl, hJoyLast
	ld a, [hl]
	and D_LEFT | D_UP
	and b
	jr nz, .move_left_or_up
	ld a, [hl]
	and D_RIGHT | D_DOWN
	and b
	jr nz, .move_right_or_down
	jr .no_action

.pressed_left_or_up
; a new press loops around in left/right menus (the dex entry's tab bar);
; holding the D-pad still stops at the ends
	ld a, [wDexArrowCursorPosIndex]
	and a
	jr nz, .move_left_or_up
	ld a, b
	and D_LEFT
	jr z, .no_action
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	ld a, c
	ld [wDexArrowCursorPosIndex], a
	jr .update_cursor_pos

.pressed_right_or_down
	ld a, [wDexArrowCursorPosIndex]
	cp c
	jr c, .move_right_or_down
	ld a, b
	and D_RIGHT
	jr z, .no_action
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	xor a
	ld [wDexArrowCursorPosIndex], a
	jr .update_cursor_pos

.move_left_or_up
	ld a, [wDexArrowCursorPosIndex]
	and a
	jr z, .no_action
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	ld hl, wDexArrowCursorPosIndex
	dec [hl]
	jr .update_cursor_pos

.move_right_or_down
	ld a, [wDexArrowCursorPosIndex]
	cp c
	jr nc, .no_action
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	ld hl, wDexArrowCursorPosIndex
	inc [hl]

.update_cursor_pos
	call Pokedex_GetArrowCursorPos
	ld [hl], "▶"
	ld a, 12
	ld [wDexArrowCursorDelayCounter], a
	xor a
	ld [wDexArrowCursorBlinkCounter], a
	scf
	ret

.no_action
	and a
	ret

.select
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	ld a, [wDexArrowCursorPosIndex]
	cp c
	jr c, .update
	ld a, -1
.update
	inc a
	ld [wDexArrowCursorPosIndex], a
	jr .update_cursor_pos

Pokedex_GetArrowCursorPos:
	ld a, [wDexArrowCursorPosIndex]
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

Pokedex_BlinkArrowCursor:
	ld hl, wDexArrowCursorBlinkCounter
	ld a, [hl]
	inc [hl]
	and $8
	jr z, .blink_on
	call Pokedex_GetArrowCursorPos
	ld [hl], " "
	ret

.blink_on
	call Pokedex_GetArrowCursorPos
	ld [hl], "▶"
	ret

Pokedex_ArrowCursorDelay:
; Updates the delay counter set when moving the arrow cursor.
; Returns whether the delay is active in carry.
	ld hl, wDexArrowCursorDelayCounter
	ld a, [hl]
	and a
	ret z

	dec [hl]
	scf
	ret

Pokedex_FillBox:
	jmp FillBoxWithByte

Pokedex_ScreenOff:
; Switch screens without a black screen: the LCD goes off (blank white on the
; CGB) at the next VBlank, the new screen is built with no frame waits (tiles
; are copied at once with the LCD off), and Pokedex_ScreenOn shows it whole.
	xor a
	ldh [hBGMapMode], a
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	ret z ; already off
	call Pokedex_StartLCDOffMusic ; (VBlank is off from its wait for LY 145)
	jmp DisableLCD

DEF LCD_OFF_MUSIC_RATE EQU 68 ; timer ticks (4096 Hz) a frame: 60 Hz

Pokedex_StartLCDOffMusic:
; No VBlank comes while the LCD is off, so the music would stop: until
; Pokedex_StopLCDOffMusic (Pokedex_ScreenOn), the timer interrupt plays it
; at about 60 Hz instead (TimerMusic; the interrupt is on: IE_DEFAULT).
; Preserves bc, de and hl.
	ldh a, [rKEY1]
	rlca ; carry: double speed (the timer runs at 8192 Hz)
	ld a, -LCD_OFF_MUSIC_RATE
	jr nc, .got_rate
	ld a, -LCD_OFF_MUSIC_RATE * 2
.got_rate
	ldh [rTMA], a
	ldh [rTIMA], a
	ldh a, [rIF]
	res TIMER, a
	ldh [rIF], a
	ret

Pokedex_StopLCDOffMusic:
	xor a
	ldh [rTMA], a ; (as Init set it: TimerMusic plays nothing)
	ret

Pokedex_ColorGenderSymbols:
; The gender symbols in blue (male) and red (female): the area page's
; traded-for gender at (7, 14) and the stats page's gender ratio on row 15.
; They take BG palettes 2 and 3 (_CGB_Pokedex: the interface palette with
; the text colour changed); anything else in those cells gets palette 0 back.
; Pushes the maps if a cell changed. Preserves all registers.
	push af
	push bc
	push de
	push hl
	ld e, 0 ; cells changed
	hlcoord 7, 14
	call .Cell
	hlcoord 4, 15
	ld d, 7 ; "1♂:1♀" and the like
.loop
	call .Cell
	inc hl
	dec d
	jr nz, .loop
	; the area page's shiny stars at the start of its lines
	hlcoord 1, 10
	ld d, 7
.star_loop
	call .Cell
	ld bc, SCREEN_WIDTH
	add hl, bc
	dec d
	jr nz, .star_loop
	ld a, e
	and a
	jr z, .done
	ld b, 3 ; tiles and attributes together
	farcall _SafeCopyTilemapAtOnce
.done
	pop hl
	pop de
	pop bc
	pop af
	ret

.Cell:
; Tile at hl. Only a cell with the entry pages' plain attributes (VRAM bank
; 0, palette 0, 2, 3 or 4: not the evolution or pictures pages' graphics)
; gets palette 2 for "♂", 3 for "♀", 4 for "<DEX_⁂>", or 0 otherwise. e += 1 if it changed.
; Preserves hl and d.
	push hl
	ld a, [hl]
	push af
	ld bc, wAttrmap - wTilemap
	add hl, bc
	pop bc ; b = tile
	ld a, [hl]
	cp 1
	jr z, .cell_done
	cp 5
	jr nc, .cell_done ; another palette, bank 1 or flipped
	ld c, 2
	ld a, b
	cp "♂"
	jr z, .set
	inc c
	cp "♀"
	jr z, .set
	inc c
	cp "<DEX_⁂>"
	jr z, .set ; (palette 4: gold)
	ld c, 0
.set
	ld a, c
	cp [hl]
	jr z, .cell_done
	ld [hl], a
	inc e
.cell_done
	pop hl
	ret

Pokedex_ScreenOn:
; Tiles, attributes, palettes, OAM and scroll straight to the hardware, then
; the LCD back on (the screen is built in wTilemap, wAttrmap, wBGPals2 etc.).
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	ret nz
	xor a
	ldh [hBGMapMode], a
	ld b, 3 ; tiles and attributes (LCD off: copied at once)
	farcall _SafeCopyTilemapAtOnce
	call ForceUpdateCGBPals
	xor a
	ldh [hCGBPalUpdate], a
	ld hl, wShadowOAM
	ld de, $fe00 ; OAM (writable while the LCD is off)
	ld bc, 40 * 4
	call CopyBytes
	ldh a, [hSCX]
	ldh [rSCX], a
	ldh a, [hSCY]
	ldh [rSCY], a
	ldh a, [hWX]
	ldh [rWX], a
	ldh a, [hWY]
	ldh [rWY], a
	call EnableLCD
	; the timer plays the music until the first VBlank, a frame later
.wait_vblank
	ldh a, [rLY]
	cp LY_VBLANK
	jr c, .wait_vblank
	jmp Pokedex_StopLCDOffMusic

Pokedex_BlackOutBG:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	ld bc, 8 palettes
	xor a
	call ByteFill
	pop af
	ldh [rSVBK], a
	; fallthrough to apply the black palette
	ld a, $ff
	call DmgToCgbBGPals
	jmp DelayFrame

Pokedex_GetSGBLayout:
	ld b, a
	call GetSGBLayout

Pokedex_ApplyUsualPals:
; This applies the palettes used for most Pokédex screens.
	ld a, $e4
	jmp DmgToCgbBGPals

Pokedex_LoadPointer:
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

Pokedex_LoadSelectedMonTiles:
; Loads the tiles of the currently selected Pokémon.
	call Pokedex_GetSelectedMon
	call Pokedex_CheckSeen
	jr z, .QuestionMark
	ld a, [wFirstUnownSeen]
	ld [wUnownLetter], a
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	call GetBaseData
	ld de, vTiles2
	predef GetMonFrontpic
	ret

.QuestionMark:
	ld a, BANK(sScratch)
	call OpenSRAM
	farcall LoadQuestionMarkPic
	ld hl, vTiles2
	ld de, sScratch
	ld c, 7 * 7
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	jmp CloseSRAM

Pokedex_LoadCurrentFootprint:
	call Pokedex_GetSelectedMon

Pokedex_LoadAnyFootprint:
	ld a, [wTempSpecies]
	ld de, Footprints
	ld bc, LEN_1BPP_TILE * 4
	call GetSpeciesTableEntry ; by its 16-bit index

	ld e, l
	ld d, h
	ld hl, vTiles2 tile $6d ; $62 is vanilla location for footprints
	lb bc, BANK(Footprints), 4
	jmp Request1bpp

Pokedex_ClearVRAMForMoveDex:
; The Move Dex previews shake and scroll the whole BG map and use the window,
; so blank both maps (tiles and attributes) and the Pokedex's tiles $00-$30.
	call DisableLCD
	ld hl, vBGMap0
	ld bc, vBGMap1 + BG_MAP_WIDTH * BG_MAP_HEIGHT - vBGMap0
	ld a, " "
	call ByteFill
	ld a, 1
	ldh [rVBK], a
	ld hl, vBGMap0
	ld bc, vBGMap1 + BG_MAP_WIDTH * BG_MAP_HEIGHT - vBGMap0
	ld a, PAL_BG_TEXT
	call ByteFill
	xor a
	ldh [rVBK], a
	ld hl, vTiles2
	ld bc, $31 tiles
	call ByteFill
	jmp EnableLCD

Pokedex_LoadAllGFX:
	call DisableLCD
	ld hl, vTiles2
	ld bc, $31 tiles
	ld a, $7f
	call ByteFill

	call Pokedex_LoadPageNums
	call Pokedex_LoadInvertedFont
	call LoadFontsExtra
	ld hl, vTiles2 tile $60
	ld bc, $20 tiles
	call Pokedex_InvertTiles

	call Pokedex_LoadGFX
 	call Pokedex_LoadSlowpokeGFX

; copy cursor from Slowpoke GFX
 	call DisableLCD
 	ld hl, vTiles0 tile $3f
 	ld de, vTiles0 tile 15
 	lb bc, BANK(vTiles0), 1 ; tile
 	call Get2bpp
	; fallthrough

Pokedex_Enable_LCD:
	ld a, 6
	call SkipMusic
	jmp EnableLCD

Pokedex_LoadGFX:
IF USE_COMPRESSED_POKEDEX_GFX == FALSE
	; (Get2bpp copies them at once if the LCD is off, or over the next frames)
 	ld de, PokedexGFX
 	ld hl, vTiles2 tile $31
 	lb bc, BANK(PokedexGFX), $4f
	call Get2bpp
ELSE
; IF USE_COMPRESSED_POKEDEX_GFX == TRUE
 	call DisableLCD
 	ld a, BANK(PokedexLZ)
 	ld hl, PokedexLZ
 	ld de, vTiles2 tile $31
 	call FarDecompress
 	call Pokedex_Enable_LCD
ENDC
 	ret
 
Pokedex_LoadSlowpokeGFX:
IF USE_COMPRESSED_POKEDEX_GFX == FALSE
 	ld de, PokedexSlowpokeGFX
 	ld hl, vTiles0
 	lb bc, BANK(PokedexSlowpokeGFX), $38
	call Get2bpp
ELSE
; IF USE_COMPRESSED_POKEDEX_GFX == TRUE
 	call DisableLCD
 	ld a, BANK(PokedexSlowpokeLZ)
 	ld hl, PokedexSlowpokeLZ
 	ld de, vTiles0
 	call FarDecompress
 	call Pokedex_Enable_LCD
ENDC
 	ret

Pokedex_LoadPageNums:
; load pagenum tiles to vram1
; (Get2bpp copies them at once if the LCD is off, or over the next frames)
	ld a, $1
	ldh [rVBK], a
	ld de, Pokedex_PageNumTiles tile 0
	ld hl, vTiles2 tile $60
	lb bc, BANK(Pokedex_PageNumTiles), 14
	call Get2bpp
; plain line
	ld de, Pokedex_PageNumTiles tile 13
	ld hl, vTiles2 tile $4e
	lb bc, BANK(Pokedex_PageNumTiles), 1
	call Get2bpp
; single black tile at vram1 $7f
	ld de, Pokedex_ExtraTiles tile 31
	ld hl, vTiles2 tile $7f
	lb bc, BANK(Pokedex_ExtraTiles), 1
	call Get2bpp
	ld de, Pokedex_ExtraTiles tile 38
	ld hl, vTiles2 tile $70
	lb bc, BANK(Pokedex_ExtraTiles), 7
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

 Pokedex_LoadInversedFont:
 	ld a, 1
 	ldh [rVBK], a

 	ld hl, vTiles1
 	lb bc, BANK(FontInversed), 128 ; $80 tiles
 	ld de, FontInversed
 	ld a, BANK(FontInversed)
 	call Get1bpp

	ld hl, vTiles0 tile $bb
 	lb bc, BANK(Pokedex_MathTiles), 5 ; 5 tiles
 	ld de, Pokedex_MathTiles
 	ld a, BANK(Pokedex_MathTiles)
 	call Get1bpp

 	ld hl, vTiles0 tile $ce
 	lb bc, BANK(Pokedex_Imperial_Tiles), 2 ; 4 tiles
 	ld de, Pokedex_Imperial_Tiles
 	ld a, BANK(Pokedex_Imperial_Tiles)
 	call Get1bpp

 	ld hl, vTiles0 tile $eb
 	lb bc, BANK(Pokedex_RightArrow_Tile), 1 ; 1 tiles
 	ld de, Pokedex_RightArrow_Tile
 	ld a, BANK(Pokedex_RightArrow_Tile)
 	call Get1bpp

 	ld a, $0
 	ldh [rVBK], a
 	ret

Pokedex_LoadInvertedFont:
	call LoadStandardFont
	ld hl, vTiles1
	ld bc, $80 tiles

Pokedex_InvertTiles:
.loop
	ld a, [hl]
	cpl
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .loop

	ld hl, vTiles0 tile $bb
 	lb bc, BANK(Pokedex_MathTiles), 5 ; 5 tiles
 	ld de, Pokedex_MathTiles
 	ld a, BANK(Pokedex_MathTiles)
 	call Get1bpp

 	ld hl, vTiles0 tile $ce
 	lb bc, BANK(Pokedex_Imperial_Tiles), 2 ; 2 tiles
 	ld de, Pokedex_Imperial_Tiles
 	ld a, BANK(Pokedex_Imperial_Tiles)
 	jmp Get1bpp

Pokedex_LoadUnownModeDividers:
; The Unown font (tiles $40-$5a) covers the divider pieces the main
; screen uses ($53, $54, $59, $5a), so Unown mode gets copies at
; $62-$65. Leaving Unown mode reloads the Pokedex tiles there.
	ld de, UnownModeDividerGFX
	ld hl, vTiles2 tile $62
	lb bc, BANK(UnownModeDividerGFX), 4
	jmp Request2bpp

UnownModeDividerGFX:
; tiles $53-$54 and $59-$5a of the Pokedex sheet (loaded at $31)
INCBIN "gfx/pokedex/pokedex.2bpp", ($53 - $31) * LEN_2BPP_TILE, 2 * LEN_2BPP_TILE
INCBIN "gfx/pokedex/pokedex.2bpp", ($59 - $31) * LEN_2BPP_TILE, 2 * LEN_2BPP_TILE

Pokedex_LoadUnownFont:
	ld a, BANK(sScratch)
	call OpenSRAM
	ld hl, UnownFont
	; sScratch + $188 was the address of sDecompressBuffer in pokegold
	ld de, sScratch + $188
	ld bc, 39 tiles
	ld a, BANK(UnownFont)
	call FarCopyBytes
	ld hl, sScratch + $188
	ld bc, (NUM_UNOWN + 1) tiles
	call Pokedex_InvertTiles
	ld de, sScratch + $188
	ld hl, vTiles2 tile FIRST_UNOWN_CHAR
	lb bc, BANK(Pokedex_LoadUnownFont), NUM_UNOWN + 1
	call Request2bpp
	jmp CloseSRAM

Pokedex_LoadUnownFrontpicTiles:
	ld a, [wUnownLetter]
	push af
	ld a, [wDexCurUnownIndex]
	ld b, a
	call Pokedex_IsUnownCaught
	jr nc, .no_show ; not caught yet: question mark
	ld a, b
	inc a
	ld [wUnownLetter], a
	ldspecies UNOWN
	ld [wCurPartySpecies], a
	call GetBaseData
	ld de, vTiles2 tile $00
	predef GetMonFrontpic
	jr .done
.no_show
	call Pokedex_LoadSelectedMonTiles.QuestionMark
.done
	pop af
	ld [wUnownLetter], a
	ret

_NewPokedexEntry:
	xor a
	ldh [hBGMapMode], a
	farcall DrawDexEntryScreenRightEdge
	call Pokedex_ResetBGMapMode
	call DisableLCD
	call LoadStandardFont
	call LoadFontsExtra
	call Pokedex_LoadAllGFX
	call Pokedex_LoadAnyFootprint
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	call Pokedex_DrawDexEntryScreenBG

	; Restore the border corners instead of showing page arrows
	hlcoord 19, 0
	ld [hl], $34
	hlcoord 19, 16
	ld [hl], $39

	call Pokedex_DrawFootprint
	hlcoord 0, 17
	ld [hl], $3b
	inc hl
	ld bc, 19
	ld a, " "
	call ByteFill
	farcall DisplayDexEntry
	call Pokedex_ColorGenderSymbols
	call EnableLCD
	call WaitBGMap
	call GetBaseData
	ld de, vTiles2
	predef GetMonFrontpic
	ld a, SCGB_POKEDEX
	call Pokedex_GetSGBLayout
	ld a, [wCurPartySpecies]
	jmp PlayMonCry2

Pokedex_SetBGMapMode3:
; Copy the tilemap to vBGMap1 (the list window) in one go
; instead of over 4 frames.
	ld b, 1 << 3 | 3 ; tiles only, keep any pending palette update
	jr Pokedex_CopyTilemapToBGMap1

Pokedex_SetBGMapMode4:
Pokedex_SetBGMapMode_3ifDMG_4ifCGB:
; Copy the attrmap and tilemap to vBGMap1 in one go
; instead of over 4 + 4 frames.
	ld b, 3 ; keep any pending palette update
	; fallthrough

Pokedex_CopyTilemapToBGMap1:
	ldh a, [hBGMapAddress]
	ld e, a
	ldh a, [hBGMapAddress + 1]
	ld d, a
	push de
	xor a
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap1)
	ldh [hBGMapAddress + 1], a
	farcall _SafeCopyTilemapAtOnce
	pop de
	ld a, e
	ldh [hBGMapAddress], a
	ld a, d
	ldh [hBGMapAddress + 1], a
	ret

Pokedex_ResetBGMapMode:
	xor a
	ldh [hBGMapMode], a
	ret
