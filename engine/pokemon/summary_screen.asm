; Summary screen (ported from Polished Crystal's, by Emi). Four colored pages,
; each with a panel on the right (drawn on the window, see
; SummaryScreen_SwitchPage) and one at the bottom, beside the mon's pic:
; * Pink:   dex number, names, types, caught ball and OT; exp at the bottom
; * Blue:   HP and stats, nature tints (A: EVs instead, B back); nature and
;           mood at the bottom
; * Green:  (orange) moves on the right, item at the bottom; A shows a move's
;           info
; * Purple: met info and Core Trait on the right; abilities at the bottom
; It uses the Overworld Map union's RAM (see summary_lcd.asm), which it keeps
; in SRAM meanwhile (SummaryScreen_BackUpRAM): callers keep their map blocks,
; link mail or Bill's PC state.

SummaryScreenInit::
; Show wMonType's wCurPartyMon (or the buffer mon), as StatsScreenInit.
	ldh a, [hMapAnims]
	push af
	xor a
	ldh [hMapAnims], a ; disable overworld tile animations
	ld a, [wBoxAlignment] ; whether the pic is mirrored
	push af
	ld a, [wStatsScreenFlags]
	push af
	ldh a, [hWX]
	ld b, a
	ldh a, [hWY]
	ld c, a
	push bc
	ldh a, [hSCX]
	ld b, a
	ldh a, [hSCY]
	ld c, a
	push bc
	ldh a, [rLCDC]
	ld b, a
	ldh a, [rLYC]
	ld c, a
	push bc
	ldh a, [rIE]
	ld b, a
	ldh a, [rSTAT]
	ld c, a
	push bc
	ldh a, [hFunctionInstruction]
	push af
	ldh a, [hFunctionTargetLo]
	ld c, a
	ldh a, [hFunctionTargetHi]
	ld b, a
	push bc

	call SummaryScreen_BackUpRAM
	xor a ; Bill's PC scrolls its BG
	ldh [hSCX], a
	ldh [hSCY], a
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	farcall WipeAttrmap
	; Blank the BG map rows the H-Blank steps can show (SummaryScreen_InitMon
	; draws rows 0-17): row 18 under the bottom panel, which
	; SummaryScreen_LCDCode scrolls up, and the rows past the panels, seen for
	; a frame when a step is skipped or a VBlank missed (rSCY not reset)
	ld hl, .BlankBGMapRows
.blank_rows
	ld a, [hli]
	and a
	jr z, .blanked
	ldh [hBGMapAddress], a
	ld a, [hli]
	ldh [hBGMapAddress + 1], a
	push hl
	farcall HDMATransferTilemapToWRAMBank3
	farcall HDMATransferAttrmapToWRAMBank3
	pop hl
	jr .blank_rows
.blanked
	ld a, LOW(vBGMap0)
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap0)
	ldh [hBGMapAddress + 1], a

	; keep the frame unseen until the first page's palettes are set (the
	; mon's goes out with them)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	ld bc, 8 palettes
	ld a, $ff ; white
	rst ByteFill
	pop af
	ldh [rSVBK], a

	farcall SummaryScreen_LoadFont
	call SummaryScreen_InitTiles

	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, SummaryScreenObjPals
	ld de, wOBPals1
	ld bc, 8 palettes
	rst CopyBytes
	pop af
	ldh [rSVBK], a

	; until the first page, one step at the bottom of the screen
	ld hl, wSummaryScreenInterrupts
	ld a, LY_VBLANK - 1
	ld [hli], a
	ld [hli], a
	ld bc, 2 * 15
	ld a, -1
	rst ByteFill
	call SummaryScreen_InstallLCDCode
	ld a, JP_INSTRUCTION
	ldh [hFunctionInstruction], a
	ld a, 1 << rSTAT_INT_MODE_0
	ldh [rSTAT], a
	ld hl, rIE
	res SERIAL, [hl]

	xor a
	ld [wStatsScreenFlags], a ; SUMMARY_PINK_PAGE
	; no window or H-Blank steps until SummaryScreen_SwitchPage
	ld hl, rLCDC
	res rLCDC_WINDOW_ENABLE, [hl]
	ld hl, rIE
	res LCD_STAT, [hl]
	ld a, LY_VBLANK + 11 ; never
	ldh [rLYC], a
	farcall SummaryScreen_InitAttrmap
	call SummaryScreen_InitMon
	call DelayFrame
	call SummaryScreen_LoadPage
	call SummaryScreenLoop

	call SummaryScreen_Blank
	farcall StatsScreen_StopIdleAnim
	call SummaryScreen_RestoreRAM ; overwrites the LCD code: after LCD_STAT is off
	call ClearSprites
	call ClearBGPalettes
	call ClearTilemap
	xor a
	ldh [rVBK], a

	pop bc
	ld a, c
	ldh [hFunctionTargetLo], a
	ld a, b
	ldh [hFunctionTargetHi], a
	pop af
	ldh [hFunctionInstruction], a
	pop bc
	ld a, c
	ldh [rSTAT], a
	ld a, b
	ldh [rIE], a
	pop bc
	ld a, c
	ldh [rLYC], a
	ld a, b
	ldh [rLCDC], a
	pop bc
	ld a, b
	ldh [hSCX], a
	ld a, c
	ldh [hSCY], a
	pop bc
	ld a, b
	ldh [hWX], a
	ld a, c
	ldh [hWY], a
	pop af
	ld [wStatsScreenFlags], a
	pop af
	ld [wBoxAlignment], a
	pop af
	ldh [hMapAnims], a
	ret

.BlankBGMapRows:
; 18 rows from each (a blank wTilemap and wAttrmap)
	dw vBGMap0 + 1 * BG_MAP_WIDTH ; rows 1-18
	dw vBGMap0 + 19 * BG_MAP_WIDTH ; rows 19-31, and the window's 0-4
	dw vBGMap1 + 10 * BG_MAP_WIDTH ; the window's rows 10-27
	db 0
	assert LOW(vBGMap0 + 1 * BG_MAP_WIDTH) && LOW(vBGMap0 + 19 * BG_MAP_WIDTH) && LOW(vBGMap1 + 10 * BG_MAP_WIDTH)

SummaryScreen_BackUpRAM:
	ld hl, wSummaryScreenWindowBuffer
	ld de, sSummaryScreenRAMBackup
	jr SummaryScreen_CopyRAMBackup

SummaryScreen_RestoreRAM:
	ld hl, sSummaryScreenRAMBackup
	ld de, wSummaryScreenWindowBuffer
SummaryScreen_CopyRAMBackup:
	ld a, BANK(sSummaryScreenRAMBackup)
	call OpenSRAM
	ld bc, wSummaryScreenEnd - wSummaryScreenWindowBuffer
	rst CopyBytes
	jmp CloseSRAM

SummaryScreen_InitTiles:
; Load the panel frame tiles (BG) and the page square, tab title and arrow
; sprites (OBJ).
	ld de, SummaryScreenFrameGFX
	ld hl, vTiles2 tile SUMMARY_TILE_START
	lb bc, BANK(SummaryScreenFrameGFX), SUMMARY_FRAME_TILES
	call Get2bpp
	ld de, SummaryScreenSpritesGFX
	ld hl, vTiles0 tile SUMMARY_TILE_OAM_START
	lb bc, BANK(SummaryScreenSpritesGFX), SUMMARY_SPRITE_TILES
	jmp Get2bpp

SummaryScreenLoop:
	call SummaryScreen_DoAnim
	call .Joypad
	jr SummaryScreenLoop

.b_button
	; back from the blue page's EVs, else quit
	ld a, c
	cp SUMMARY_BLUE_PAGE
	jr nz, .quit
	ld hl, wStatsScreenFlags
	bit SUMMARY_FLAGS_SHOW_EVS_F, [hl]
	jr z, .quit
	res SUMMARY_FLAGS_SHOW_EVS_F, [hl]
	jmp SummaryScreen_LoadPage

.quit
	pop af ; return from SummaryScreenLoop
	ret

.Joypad:
	ld a, [wStatsScreenFlags]
	and SUMMARY_FLAGS_PAGE_MASK
	ld c, a ; page
	ld a, [wCurPartySpecies]
	cp EGG
	ld b, D_PAD | A_BUTTON | B_BUTTON
	jr nz, .got_mask
	ld b, D_DOWN | D_UP | B_BUTTON
.got_mask
	call GetJoypad
	ldh a, [hJoyPressed]
	and b
	bit B_BUTTON_F, a
	jr nz, .b_button
	bit A_BUTTON_F, a
	jr nz, .a_button
	bit D_LEFT_F, a
	jmp nz, .d_left
	bit D_RIGHT_F, a
	jr nz, .d_right
	bit D_UP_F, a
	jr nz, .d_up
	bit D_DOWN_F, a
	ret z
	; fallthrough

.d_down
	ld a, [wMonType]
	cp BUFFERMON
	jr z, .next_storage
	cp BOXMON
	ret nc
	and a
	ld a, [wPartyCount]
	jr z, .next_mon
	ld a, [wOTPartyCount]
.next_mon
	ld b, a
	ld a, [wCurPartyMon]
	inc a
	cp b
	ret z
	jr .set_mon

.d_up
	ld a, [wMonType]
	cp BUFFERMON
	jr z, .prev_storage
	ld a, [wCurPartyMon]
	and a
	ret z
	dec a
.set_mon
	ld [wCurPartyMon], a
	ld b, a
	ld a, [wMonType]
	and a
	jr nz, .load_mon
	ld a, b
	inc a
	ld [wPartyMenuCursor], a
	jr .load_mon

.prev_storage
	farcall PrevStorageBoxMon
	ret z
	jr .load_storage_mon

.next_storage
	farcall NextStorageBoxMon
	ret z
.load_storage_mon
	ld a, [wBufferMonAltSpecies]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
.load_mon
	jmp SummaryScreen_SwitchMon

.a_button
	ld a, c
	cp SUMMARY_BLUE_PAGE
	jr z, .show_evs
	cp SUMMARY_PURPLE_PAGE
	jr z, .toggle_ability
	cp SUMMARY_GREEN_PAGE
	ret nz
	ld a, [wSummaryScreenMoveCount]
	and a
	ret z
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	jmp SummaryScreen_MoveInfoLoop

.d_right
	inc c
	ld a, NUM_SUMMARY_PAGES - 1
	cp c
	jr nc, .set_page
	ld c, SUMMARY_PINK_PAGE
	jr .set_page

.d_left
	ld a, c
	dec c
	and a ; SUMMARY_PINK_PAGE?
	jr nz, .set_page
	ld c, NUM_SUMMARY_PAGES - 1
	; fallthrough

.set_page
	xor a
	ld [wSummaryScreenAbilityIdx], a
	ld hl, wStatsScreenFlags
	ld a, [hl]
	and ~(SUMMARY_FLAGS_PAGE_MASK | 1 << SUMMARY_FLAGS_SHOW_EVS_F)
	or c
	ld [hl], a
	jmp SummaryScreen_LoadPage

.show_evs
	ld hl, wStatsScreenFlags
	bit SUMMARY_FLAGS_SHOW_EVS_F, [hl]
	ret nz
	set SUMMARY_FLAGS_SHOW_EVS_F, [hl]
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	jmp SummaryScreen_LoadPage

.toggle_ability
	call SummaryScreen_GetMonAbilities ; a = count (0..4)
	cp 2
	ret c
	ld b, a
	ld hl, wSummaryScreenAbilityIdx
	ld a, [hl]
	inc a
	cp b
	jr c, .store_ab_idx
	xor a
.store_ab_idx
	ld [hl], a
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	jmp SummaryScreen_LoadPage

SummaryScreen_DoAnim:
	ld hl, wStatsScreenFlags
	bit SUMMARY_FLAGS_DO_ANIM_F, [hl]
	jr nz, .try_anim
	bit SUMMARY_FLAGS_FINISH_ANIM_F, [hl]
	jr nz, .finish
	jmp DelayFrame

.try_anim
	farcall SetUpPokeAnim
	ld hl, wStatsScreenFlags
	jr nc, .finish
	res SUMMARY_FLAGS_DO_ANIM_F, [hl]
.finish
	res SUMMARY_FLAGS_FINISH_ANIM_F, [hl]
	farjp HDMATransferTilemapToWRAMBank3

SummaryScreen_SwitchMon:
; The page's layout (its H-Blank steps) stays meanwhile, its panels blank:
; turning the steps off showed the frame's own for a few frames.
; At once, the old mon gone: its pic, sprites and bottom panel too. Its
; animation needs no ending: the next mon's starts afresh.
	ld hl, wStatsScreenFlags
	res SUMMARY_FLAGS_DO_ANIM_F, [hl]
	res SUMMARY_FLAGS_SHOW_EVS_F, [hl] ; each mon opens on its stats
	xor a
	ld [wSummaryScreenAbilityIdx], a
	call SummaryScreen_BlankWindowBuffer
	ld hl, wSummaryScreenOAMSprite{02d:NUM_SUMMARY_PAGES}
	ld bc, wSummaryScreenOAMEnd - wSummaryScreenOAMSprite{02d:NUM_SUMMARY_PAGES}
	xor a
	rst ByteFill
	hlcoord 0, 1
	lb bc, 10, 7
	call ClearBox
	hlcoord 0, 13
	lb bc, 5, SCREEN_WIDTH
	call ClearBox
	call SummaryScreen_SwitchPage
	call SummaryScreen_InitMon
	jmp SummaryScreen_LoadPage

SummaryScreen_InitMon:
; (the pic, sprites and bottom panel are blank: SummaryScreenInit,
; SummaryScreen_SwitchMon)
	farcall StatsScreen_CopyToTempMon
	call SummaryScreen_InitLayout
	xor a
	ldh [rVBK], a ; the tiles below are sent in VBlank, to the bank selected then
	farcall LoadSummaryItemIcon
	farcall LoadSummaryCaughtBall
	farcall SummaryScreen_ApplyMonPals

	ld hl, wStatsScreenFlags
	set SUMMARY_FLAGS_PLACE_FRONTPIC_F, [hl]
	ret

SummaryScreen_InitLayout:
	call .SetHPPal

	ld hl, .PageSprites
	ld de, wSummaryScreenOAMSprite00
	ld bc, NUM_SUMMARY_PAGES * OBJ_SIZE
	rst CopyBytes
	ld hl, .TabTitleSprites
	ld de, wSummaryScreenOAMSprite36
	ld bc, 4 * OBJ_SIZE
	rst CopyBytes

	; right panel's frame
	hlcoord 7, 1
	ld a, SUMMARY_TILE_SIDE_WINDOW_TL
	ld [hli], a
	ld bc, SCREEN_WIDTH - 8
	ld a, SUMMARY_TILE_SIDE_WINDOW_T
	rst ByteFill
	hlcoord 7, 2
	ld a, SUMMARY_TILE_SIDE_WINDOW_L
	lb bc, 9, 1
	call FillBoxWithByte
	hlcoord 7, 11
	ld a, SUMMARY_TILE_SIDE_WINDOW_BL
	ld [hli], a
	ld bc, SCREEN_WIDTH - 8
	ld a, SUMMARY_TILE_SIDE_WINDOW_B
	rst ByteFill

	; bottom panel's frame, with its title's tab
	hlcoord 0, 12
	ld bc, SCREEN_WIDTH
	ld a, SUMMARY_TILE_BOTTOM_WINDOW_T
	rst ByteFill
	hlcoord 1, 11
	ld a, SUMMARY_TILE_BOTTOM_WINDOW_CORNER
	ld [hli], a
	ld a, SUMMARY_TILE_BOTTOM_WINDOW_B
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], SUMMARY_TILE_BOTTOM_WINDOW_CORNER
	hlcoord 1, 12
	ld a, SUMMARY_TILE_BOTTOM_WINDOW_INNER_CORNER
	ld [hli], a
	ld a, " "
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], SUMMARY_TILE_BOTTOM_WINDOW_INNER_CORNER

	; page arrows on either side of the page squares
	ld a, SUMMARY_TILE_ARROW
	ldcoord_a 19 - NUM_SUMMARY_PAGES * 2, 0
	ldcoord_a 19, 0

	; the types' icons, in color 3 of OBJ palettes 0 and 1
	ld a, [wBaseType1]
	ld b, a
	ld de, wOBPals1 palette 0 color 3
	farcall SummaryScreen_GetTypeIcon
	ld a, c
	ld [wSummaryScreenTypes], a
	ld a, [wBaseType2]
	ld b, a
	ld de, wOBPals1 palette 1 color 3
	farcall SummaryScreen_GetTypeIcon
	ld a, c
	ld [wSummaryScreenTypes + 1], a
	jr SummaryScreen_GetMoveTypes

.SetHPPal:
	ld hl, wTempMonHP
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld hl, wTempMonMaxHP
	ld a, [hli]
	ld d, a
	ld e, [hl]
	farcall ComputeHPBarPixels
	ld hl, wCurHPPal
	jmp SetHPPal

.PageSprites:
; y, x, tile, attributes (each page's square in its color)
	table_width OBJ_SIZE, SummaryScreen_InitLayout.PageSprites
	db 17, 104, SUMMARY_TILE_OAM_PAGE, 0 ; pink
	db 17, 120, SUMMARY_TILE_OAM_PAGE, 1 ; blue
	db 17, 136, SUMMARY_TILE_OAM_PAGE, 2 ; green (orange)
	db 17, 152, SUMMARY_TILE_OAM_PAGE, SUMMARY_PAL_PURPLE_PAGE
	assert_table_length NUM_SUMMARY_PAGES

.TabTitleSprites:
	db SUMMARY_TAB_TITLE_Y, 20, SUMMARY_TILE_OAM_TITLES + 0, 0
	db SUMMARY_TAB_TITLE_Y, 28, SUMMARY_TILE_OAM_TITLES + 1, 0
	db SUMMARY_TAB_TITLE_Y, 36, SUMMARY_TILE_OAM_TITLES + 2, 0
	db SUMMARY_TAB_TITLE_Y, 44, SUMMARY_TILE_OAM_TITLES + 3, 0

SummaryScreen_GetMoveTypes:
; The moves' count and type icons, with their colors in color 3 of OBJ
; palettes 2-5.
	xor a
	ld [wSummaryScreenMoveCount], a
	ld hl, wTempMonMoves
	ld de, wOBPals1 palette 2 + 3 colors
.loop
	ld a, [hli]
	and a
	ret z
	push hl
	push de
	ld b, a
	farcall SummaryScreen_GetMoveIcon
	ld hl, wSummaryScreenMoveCount
	ld a, [hl]
	inc [hl]
	ld e, a
	ld d, 0
	ld hl, wSummaryScreenTypes + 2
	add hl, de
	ld [hl], c
	pop hl
	ld de, 1 palettes
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld a, [wSummaryScreenMoveCount]
	cp NUM_MOVES
	jr c, .loop
	ret

SummaryScreen_LoadPage:
	xor a
	ldh [hBGMapMode], a
	ldh [hCGBPalUpdate], a
	hlcoord 0, 13
	lb bc, 5, SCREEN_WIDTH
	call ClearBox
	hlcoord 0, SUMMARY_ATTR_ROW, wAttrmap
	ld bc, SUMMARY_ATTR_ROWS * SCREEN_WIDTH
	ld a, SUMMARY_PAL_LOWER_WINDOW
	rst ByteFill
	call .PlaceLevelAndGender

	call SummaryScreen_BlankWindowBuffer

	; clear the page's sprites (not the page squares or tab title)
	ld hl, wSummaryScreenOAMSprite{02d:NUM_SUMMARY_PAGES}
	ld bc, wSummaryScreenOAMSprite36 - wSummaryScreenOAMSprite{02d:NUM_SUMMARY_PAGES}
	xor a
	rst ByteFill

	ld a, SUMMARY_TAB_TITLE_Y
	call SummaryScreen_SetTabTitleY
	ld a, [wCurPartySpecies]
	cp EGG
	call nz, .PageTilemap
	ld a, [wCurPartySpecies]
	cp EGG
	jr nz, .frontpic
	call SummaryScreen_EggPage
	jr .switch
.frontpic
	ld hl, wStatsScreenFlags
	bit SUMMARY_FLAGS_PLACE_FRONTPIC_F, [hl]
	call nz, SummaryScreen_PlaceFrontpic
.switch
	; the pic once per mon: a later load (another page, the EVs, back from the
	; move info) placed it again, with its cry and a stall
	ld hl, wStatsScreenFlags
	res SUMMARY_FLAGS_PLACE_FRONTPIC_F, [hl]
	call SummaryScreen_SwitchPage ; (with the BG map)
	ld a, SUMMARY_WINDOW_X
	ldh [hWX], a
	ld a, SUMMARY_WINDOW_Y
	ldh [hWY], a

	; keep wBGPals1 as SummaryScreen_SwitchPage left the hardware's
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wSummaryScreenPals
	ld de, wBGPals1
	ld bc, 8 palettes
	rst CopyBytes
	pop af
	ldh [rSVBK], a
	ret

.PlaceLevelAndGender:
	hlcoord 2, 8
	lb bc, 3, 3
	call ClearBox
	ld a, [wCurPartySpecies]
	cp EGG
	ret z
	hlcoord 1, 9
	call PrintCondensedLevel
	farcall GetGender
	ret c
	ld a, STATS_GENDER_TILE
	jr nz, .got_gender
	inc a ; female
.got_gender
	ldcoord_a 5, 9
	ret

.PageTilemap:
	ld a, [wStatsScreenFlags]
	and SUMMARY_FLAGS_PAGE_MASK
	ld hl, .Jumptable
	jmp JumpTable

.Jumptable:
	table_width 2, SummaryScreen_LoadPage.Jumptable
	dw SummaryScreen_PinkPage
	dw SummaryScreen_BluePage
	dw SummaryScreen_GreenPage
	dw SummaryScreen_PurplePage
	assert_table_length NUM_SUMMARY_PAGES



SummaryScreen_StageTilemap:
; wTilemap's rows, then BG row 18 (the purple page's, from the window buffer),
; 32 tiles each in wScratchTilemap, and wAttrmap's rows 13-14 (the move info's)
; in wScratchAttrmap: for SummaryScreen_SendInVBlank
	DEF SUMMARY_BG_ROWS EQU SCREEN_HEIGHT + 1
	DEF SUMMARY_ATTR_ROW EQU 13
	DEF SUMMARY_ATTR_ROWS EQU 5
	ldh a, [rSVBK]
	push af
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	hlcoord 0, 0
	ld de, wScratchTilemap
	ld c, SCREEN_HEIGHT
	call .Rows
	ld hl, wSummaryScreenWindowBuffer + SUMMARY_ROW_18_BUFFER * BG_MAP_WIDTH
	ld bc, BG_MAP_WIDTH
	rst CopyBytes
	hlcoord 0, SUMMARY_ATTR_ROW, wAttrmap
	ld de, wScratchAttrmap + SUMMARY_ATTR_ROW * BG_MAP_WIDTH
	ld c, SUMMARY_ATTR_ROWS
	call .Rows
	pop af
	ldh [rSVBK], a
	ret

.Rows:
; c rows of 20 from hl to de, 32 apart
	ld b, SCREEN_WIDTH
.tile
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .tile
	ld a, e
	add BG_MAP_WIDTH - SCREEN_WIDTH ; (columns never shown)
	ld e, a
	adc d
	sub e
	ld d, a
	dec c
	jr nz, .Rows
	ret

SummaryScreen_WaitVBlank:
; Return in a VBlank with time left, with interrupts off. They stay on until
; the screen's last line, past the last H-Blank step.
	ldh a, [rLY]
	cp LY_VBLANK - 1
	jr c, SummaryScreen_WaitVBlank
	di
.vblank
	ldh a, [rLY]
	cp LY_VBLANK
	jr c, .vblank
	cp LY_VBLANK + 2
	ret c
	ei ; too late in this one
.next
	ldh a, [rLY]
	cp LY_VBLANK - 1
	jr nc, .next
	jr SummaryScreen_WaitVBlank

SummaryScreen_SendInVBlank:
; In a VBlank, interrupts off (SummaryScreen_WaitVBlank): the staged BG map and
; attributes (SummaryScreen_StageTilemap), the move info's staged tiles
; (SUMMARY_STAGED_TILES) and the OBJ palettes, all at once. Leaves rVBK 0 and
; interrupts on, and cancels a palette update due in VBlank (another frame).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	xor a
	ldh [rVBK], a
	ld de, wScratchTilemap
	ld hl, vBGMap0
	ld c, SUMMARY_BG_ROWS * BG_MAP_WIDTH / 16
	call .GDMA
	ld a, 1
	ldh [rVBK], a
	ld de, wScratchAttrmap + SUMMARY_ATTR_ROW * BG_MAP_WIDTH
	ld hl, vBGMap0 + SUMMARY_ATTR_ROW * BG_MAP_WIDTH
	ld c, SUMMARY_ATTR_ROWS * BG_MAP_WIDTH / 16
	call .GDMA
	xor a
	ldh [rVBK], a
	ld hl, wSummaryScreenStagedTiles
	ld a, [hl]
	ld [hl], 0
	push af
	bit SUMMARY_STAGED_CATEGORY_F, a
	ld de, SUMMARY_STAGED_TILES
	ld hl, vTiles2 tile SUMMARY_TILE_CATEGORY
	ld c, 2
	call nz, .GDMA
	pop af
	bit SUMMARY_STAGED_BADGES_F, a
	ld de, SUMMARY_STAGED_TILES + 2 tiles
	ld hl, vTiles2 tile SUMMARY_TILE_BADGES
	ld c, MOVE_STAT_BG_TILES
	call nz, .GDMA

	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld a, 1 << rOBPI_AUTO_INCREMENT
	ldh [rOBPI], a
	ld hl, wOBPals1
	lb bc, 8 palettes / 4, LOW(rOBPD)
.obj_pals
rept 4
	ld a, [hli]
	ldh [c], a
endr
	dec b
	jr nz, .obj_pals
	pop af
	ldh [rSVBK], a
	xor a
	ldh [hCGBPalUpdate], a
	reti

.GDMA:
; c blocks of 16 bytes from de to hl, at once
	ld a, d
	ldh [rHDMA1], a
	ld a, e
	ldh [rHDMA2], a
	ld a, h
	ldh [rHDMA3], a
	ld a, l
	ldh [rHDMA4], a
	ld a, c
	dec a
	ldh [rHDMA5], a
	ret

SummaryScreen_Blank:
; At once: the screen white, without the window, H-Blank steps or sprites (the
; clean-up after takes frames).
	call ClearSprites
	call SummaryScreen_WaitVBlank
	ld hl, rIE
	res LCD_STAT, [hl]
	ld hl, rLCDC
	res rLCDC_WINDOW_ENABLE, [hl]
	ld a, 1 << rBGPI_AUTO_INCREMENT
	ldh [rBGPI], a
	ldh [rOBPI], a
	ld b, 8 palettes
	ld a, $ff ; white
.white
	ldh [rBGPD], a
	ldh [rOBPD], a
	dec b
	jr nz, .white
	call hTransferShadowOAM
	reti

SummaryScreen_BlankWindowBuffer:
; blank the panel: each row is 16 tiles, then their 16 attributes; and BG
; row 18's buffer
	ld hl, wSummaryScreenWindowBuffer
	ld e, 10
.loop
	ld bc, 16
	ld a, " "
	rst ByteFill
	ld bc, 16
	ld a, SUMMARY_PAL_SIDE_WINDOW
	rst ByteFill
	dec e
	jr nz, .loop
	ld hl, wSummaryScreenWindowBuffer + SUMMARY_ROW_18_BUFFER * BG_MAP_WIDTH
	ld bc, BG_MAP_WIDTH
	ld a, " "
	jmp _ByteFill

SummaryScreen_LoadPanelPals:
; hl = a page's lower window, then side window palette
	ld de, wSummaryScreenPals palette SUMMARY_PAL_LOWER_WINDOW
	ld bc, 1 palettes
	rst CopyBytes
	ld de, wSummaryScreenPals palette SUMMARY_PAL_SIDE_WINDOW
	ld bc, 1 palettes
	jmp _CopyBytes

INCLUDE "engine/pokemon/summary/pink_page.asm"
INCLUDE "engine/pokemon/summary/blue_page.asm"
INCLUDE "engine/pokemon/summary/green_page.asm"
INCLUDE "engine/pokemon/summary/purple_page.asm"
INCLUDE "engine/pokemon/summary/egg_page.asm"

; The semi-precisely timed routine that updates the graphics on a page
; change, in H-Blanks over 2 frames (Polished Crystal's notes):
;
; From rLY == 84, an HDMA copies 19 blocks of 16 tiles from
; wSummaryScreenWindowBuffer to the window tilemap over the next 19
; H-Blanks: 9.5 rows of tiles, of which only the leftmost 12 of 32 are ever
; visible. By the H-Blank at rLY == 91, the lowest pixels of the window will
; have been drawn, just before the HDMA copies the tiles there on all pages.
; It ends around rLY == 102.
;
; From around rLY == 103, an HDMA copies the same 19 blocks, from the 16th
; byte on, to the window attribute map.
;
; wSummaryScreenWindowBuffer is staggered: 32 bytes per row, 16 tiles then
; 16 attributes. Garbage is written to the window's invisible parts:
; tilemap row:   TTTT_TTTT_TTTT_TTTT_AAAA_AAAA_AAAA_AAAA
; attribute row: AAAA_AAAA_AAAA_AAAA_TTTT_TTTT_TTTT_TTTT
;                             ^ last visible one
;
; At rLY == 128, the H-Blank steps that show and hide the window and scroll
; the background are set up (summary_lcd.asm).
SummaryScreen_SwitchPage:
	call SummaryScreen_StageTilemap
	xor a
	ldh [rVBK], a
	ld a, HIGH(wSummaryScreenWindowBuffer)
	ldh [rHDMA1], a
	ld a, LOW(wSummaryScreenWindowBuffer)
	ldh [rHDMA2], a
	ld a, HIGH(vBGMap1)
	ldh [rHDMA3], a
	ld a, LOW(vBGMap1)
	ldh [rHDMA4], a

.lineWait
	ldh a, [rLY]
	cp 84
	jr nz, .lineWait
	ld a, $80 | 18
	ldh [rHDMA5], a ; 19 blocks of tiles in H-Blanks

	; the page squares, with this page's selected
	ld a, SUMMARY_TILE_OAM_PAGE
	ld hl, wSummaryScreenOAMSprite00TileID
	ld de, OBJ_SIZE
	ld b, NUM_SUMMARY_PAGES
.squares
	ld [hl], a
	add hl, de
	dec b
	jr nz, .squares
	ld a, [wStatsScreenFlags]
	and SUMMARY_FLAGS_PAGE_MASK
	add a
	add a
	ld e, a
	ld hl, wSummaryScreenOAMSprite00TileID
	add hl, de
	ld [hl], SUMMARY_TILE_OAM_SELECTED_PAGE
	ld hl, wSummaryScreenOAM
	ld de, wShadowOAM
	ld bc, wShadowOAMEnd - wShadowOAM
	rst CopyBytes

.copyWait
	ldh a, [rHDMA5]
	inc a
	jr nz, .copyWait
	inc a ; 1
	ldh [rVBK], a
	ld a, HIGH(wSummaryScreenWindowBuffer + $10)
	ldh [rHDMA1], a
	ld a, LOW(wSummaryScreenWindowBuffer + $10)
	ldh [rHDMA2], a
	ld a, HIGH(vBGMap1)
	ldh [rHDMA3], a
	ld a, LOW(vBGMap1)
	ldh [rHDMA4], a
	call .WaitUntilHBlank
	ld a, $80 | 18
	ldh [rHDMA5], a ; 19 blocks of attributes in H-Blanks

.l128
	ldh a, [rLY]
	cp 128
	jr nz, .l128

	ld a, 10 - 1 ; (the line before the step's)
	ldh [rLYC], a
	ld a, 2
	ld [wSummaryScreenStep], a
	ld a, LOW(SUMMARY_LCD SummaryScreen_LCDCode.ShowWindow)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(SUMMARY_LCD SummaryScreen_LCDCode.ShowWindow)
	ldh [hFunctionTargetHi], a

	ld hl, rLCDC
	set rLCDC_WINDOW_ENABLE, [hl]
	ld hl, rIE
	set LCD_STAT, [hl]

	ld hl, .EggInterrupts
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .got_interrupts
	ld hl, .InterruptTable
	ld a, [wStatsScreenFlags]
	and SUMMARY_FLAGS_PAGE_MASK
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
.got_interrupts
	ld de, wSummaryScreenInterrupts
	ld bc, 16 * 2
	rst CopyBytes

	xor a
	ldh [hCGBPalUpdate], a

	; the page's palettes 4-7 (one half per H-Blank from line 128), palettes 1-3
	; (mon, item, side window — also used by the blue page's bottom inset card)
	; in the VBlank, then (once those lines are drawn) 0
	ld c, 4 * 2
	ld hl, wSummaryScreenPals palette 4
	di ; (see .CopyPalettes)
	call .WaitUntilHBlank
	ld a, (1 << rBGPI_AUTO_INCREMENT) | (4 palettes)
	ldh [rBGPI], a
	call .CopyPalettes

	; the BG map, in the VBlank before the frame that shows the new window
	; and palettes, so the whole page changes at once
	call SummaryScreen_WaitVBlank
	ld a, (1 << rBGPI_AUTO_INCREMENT) | (SUMMARY_PAL_POKEMON palettes)
	ldh [rBGPI], a
	ld hl, wSummaryScreenPals palette SUMMARY_PAL_POKEMON
	lb bc, 3 palettes, LOW(rBGPD)
.mon_pal
	ld a, [hli]
	ldh [c], a
	dec b
	jr nz, .mon_pal
	call SummaryScreen_SendInVBlank

.l60
	ldh a, [rLY]
	cp 62
	jr nc, .l60

	ld c, 1 * 2
	ld hl, wSummaryScreenPals
	di
	call .WaitUntilHBlank
	ld a, 1 << rBGPI_AUTO_INCREMENT
	ldh [rBGPI], a
	; fallthrough

.CopyPalettes:
; c half palettes, in H-Blanks (from one, interrupts off). Each H-Blank's
; writes go with interrupts off from its wait: an H-Blank step (one waits up
; to a line) let in between held them into mode 3, which drops them, and the
; colours mixed with the last page's.
rept 4
	ld a, [hli]
	ldh [rBGPD], a
endr
	ei
	dec c
	ret z
	di
	call .WaitUntilHBlank
	jr .CopyPalettes

.WaitUntilHBlank:
	ldh a, [rSTAT]
	and rSTAT_MODE_MASK ; wait until mode 1-3
	jr z, .WaitUntilHBlank
.mode0
	ldh a, [rSTAT]
	and rSTAT_MODE_MASK ; wait until mode 0
	ret z
	jr .mode0

.InterruptTable:
	table_width 2, SummaryScreen_SwitchPage.InterruptTable
	dw .PinkInterrupts
	dw .BlueInterrupts
	dw .GreenInterrupts
	dw .PurpleInterrupts
	assert_table_length NUM_SUMMARY_PAGES

; line, step: each window row shows as its own band of lines
.PinkInterrupts:
	db 22,  SUMMARY_LCD_SHOW_WINDOW
	db 23,  SUMMARY_LCD_HIDE_WINDOW
	db 31,  SUMMARY_LCD_SHOW_WINDOW
	db 39,  SUMMARY_LCD_HIDE_WINDOW
	db 43,  SUMMARY_LCD_SHOW_WINDOW
	db 51,  SUMMARY_LCD_HIDE_WINDOW
	db 59,  SUMMARY_LCD_SHOW_WINDOW
	db 67,  SUMMARY_LCD_HIDE_WINDOW
	db 71,  SUMMARY_LCD_SHOW_WINDOW
	db 79,  SUMMARY_LCD_HIDE_WINDOW
	db 83,  SUMMARY_LCD_SHOW_WINDOW
	db 91,  SUMMARY_LCD_HIDE_WINDOW
	db 127, SUMMARY_LCD_SCROLL_BACKGROUND
	db -1
.BlueInterrupts:
	db 22,  SUMMARY_LCD_SHOW_WINDOW
	db 31,  SUMMARY_LCD_HIDE_WINDOW
	db 35,  SUMMARY_LCD_SHOW_WINDOW
	db 43,  SUMMARY_LCD_HIDE_WINDOW
	db 47,  SUMMARY_LCD_SHOW_WINDOW
	db 55,  SUMMARY_LCD_HIDE_WINDOW
	db 59,  SUMMARY_LCD_SHOW_WINDOW
	db 67,  SUMMARY_LCD_HIDE_WINDOW
	db 71,  SUMMARY_LCD_SHOW_WINDOW
	db 79,  SUMMARY_LCD_HIDE_WINDOW
	db 83,  SUMMARY_LCD_SHOW_WINDOW
	db 91,  SUMMARY_LCD_HIDE_WINDOW
	db -1
.GreenInterrupts:
	db 22,  SUMMARY_LCD_SHOW_WINDOW
	db 31,  SUMMARY_LCD_HIDE_WINDOW
	db 35,  SUMMARY_LCD_SHOW_WINDOW
	db 51,  SUMMARY_LCD_HIDE_WINDOW
	db 55,  SUMMARY_LCD_SHOW_WINDOW
	db 71,  SUMMARY_LCD_HIDE_WINDOW
	db 75,  SUMMARY_LCD_SHOW_WINDOW
	db 91,  SUMMARY_LCD_HIDE_WINDOW
	db 127, SUMMARY_LCD_SCROLL_BACKGROUND
	db -1
.PurpleInterrupts:
; window rows 0-4, 8 lines each, grouped as Met (rows 0-2: 3 then 5 apart) and
; Trait (7 before row 3, 4 before row 4, whole by line 74), and the BG 4 lines
; up in rows 8 and 10 each (its frame's bottom then at line 80)
	db 22,  SUMMARY_LCD_SHOW_WINDOW
	db 23,  SUMMARY_LCD_HIDE_WINDOW
	db 26,  SUMMARY_LCD_SHOW_WINDOW
	db 34,  SUMMARY_LCD_HIDE_WINDOW
	db 39,  SUMMARY_LCD_SHOW_WINDOW
	db 47,  SUMMARY_LCD_HIDE_WINDOW
	db 54,  SUMMARY_LCD_SHOW_WINDOW
	db 62,  SUMMARY_LCD_HIDE_WINDOW
	db 8 * 8 - 1,  SUMMARY_LCD_SCROLL_BACKGROUND
	db 66,  SUMMARY_LCD_SHOW_WINDOW
	db 74,  SUMMARY_LCD_HIDE_WINDOW
	db 10 * 8 - 1, SUMMARY_LCD_SCROLL_BACKGROUND
	db -1
	assert SUMMARY_PURPLE_SCROLL == 2 * 4
.EggInterrupts:
; as pink, with the bottom panel's three lines closer together
	db 22,  SUMMARY_LCD_SHOW_WINDOW
	db 23,  SUMMARY_LCD_HIDE_WINDOW
	db 31,  SUMMARY_LCD_SHOW_WINDOW
	db 39,  SUMMARY_LCD_HIDE_WINDOW
	db 43,  SUMMARY_LCD_SHOW_WINDOW
	db 51,  SUMMARY_LCD_HIDE_WINDOW
	db 59,  SUMMARY_LCD_SHOW_WINDOW
	db 67,  SUMMARY_LCD_HIDE_WINDOW
	db 71,  SUMMARY_LCD_SHOW_WINDOW
	db 79,  SUMMARY_LCD_HIDE_WINDOW
	db 83,  SUMMARY_LCD_SHOW_WINDOW
	db 91,  SUMMARY_LCD_HIDE_WINDOW
	db 111, SUMMARY_LCD_SCROLL_BACKGROUND
	db 123, SUMMARY_LCD_SCROLL_BACKGROUND
	db -1

; Animated pic (as StatsScreen_PlaceFrontpic, one row lower)

SummaryScreen_PlaceFrontpic:
	ld hl, wTempMonDVs
	farcall GetUnownLetter
	call .GetAnimationParam
	jr c, .animate
	and a
	jr z, .no_cry
	call SetDefaultBGPAndOBP
	call .StillPic
	ld a, [wCurPartySpecies]
	jmp PlayMonCry2

.animate
	call .Animate ; (ANIM_MON_MENU: cries, then loops)
	jmp SetDefaultBGPAndOBP

.no_cry
	call .StillPic
	jmp SetDefaultBGPAndOBP

.StillPic:
	ld hl, wStatsScreenFlags
	set SUMMARY_FLAGS_FINISH_ANIM_F, [hl]
	ld a, [wCurPartySpecies]
	call IsUnown
	jr z, .unown
	hlcoord 0, 1
	jmp PrepMonFrontpic

.unown
	xor a
	ld [wBoxAlignment], a
	hlcoord 0, 1
	jmp _PrepMonFrontpic

.Animate:
	ld a, [wCurPartySpecies]
	call IsUnown
	ld a, TRUE
	jr nz, .got_align
	xor a
.got_align
	ld [wBoxAlignment], a
	ld a, [wCurPartySpecies]
	call IsAPokemon
	ret c
	farcall StatsScreen_LoadTextboxSpaceGFX
	ld de, vTiles2 tile $00
	farcall GetAnimatedFrontpic
	hlcoord 0, 1
	lb de, $0, ANIM_MON_MENU
	farcall LoadMonAnimation
	ld hl, wStatsScreenFlags
	set SUMMARY_FLAGS_DO_ANIM_F, [hl]
	ret

.GetAnimationParam:
; carry: animate it (an egg, or a mon neither fainted nor asleep, as the old
; stats screen did); else a = 0 if it is fainted or asleep (still, no cry),
; or 1 if it is wild (still, with a cry)
	ld a, [wMonType]
	cp WILDMON
	jr z, .wild
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .is_egg
	ld bc, wTempMonSpecies
	ld hl, MON_HP
	add hl, bc
	ld a, [hli]
	or [hl]
	ret z ; fainted
	ld hl, MON_STATUS
	add hl, bc
	ld a, [hl]
	and SLP_MASK
	ld a, 0 ; no-optimize a = 0 (flags used)
	ret nz ; asleep
	scf
	ret

.wild
	ld a, 1
	and a
	ret

.is_egg
	scf
	ret

; Other utilities

SummaryScreen_UpdateTabTitle:
; a = the title's first tile
	ld [wSummaryScreenOAMSprite36TileID], a
	inc a
	ld [wSummaryScreenOAMSprite37TileID], a
	inc a
	ld [wSummaryScreenOAMSprite38TileID], a
	inc a
	ld [wSummaryScreenOAMSprite39TileID], a
	ret

SummaryScreen_SetTabTitleY:
; a = the title sprites' y
	ld [wSummaryScreenOAMSprite36YCoord], a
	ld [wSummaryScreenOAMSprite37YCoord], a
	ld [wSummaryScreenOAMSprite38YCoord], a
	ld [wSummaryScreenOAMSprite39YCoord], a
	ret

SummaryScreen_PlaceAButton:
; "A: Info", "A: EVs" or "B: Back" sprites (four from tile c) on the bottom
; panel's frame, in OBJ palette SUMMARY_PAL_A_INFO with color 1 de (the
; page's): sprites 21-24, or hl's (SummaryScreen_PlaceButtonAt)
	ld hl, wSummaryScreenOAMSprite21
SummaryScreen_PlaceButtonAt:
	push hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, wOBPals1 palette SUMMARY_PAL_A_INFO color 1
	ld a, e
	ld [hli], a
	ld [hl], d
	pop af
	ldh [rSVBK], a
	pop hl
	ld b, 132
	ld a, c
	add 4
	ld e, a
.loop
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
	cp e
	jr nz, .loop
	ret

SummaryScreen_PlaceTypeOBJ:
; a = type icon, b = x, c = y, d = attributes, hl = 4 sprites
	add a
	add a
	add SUMMARY_TILE_TYPE_START
	ld e, a
rept 4
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	add 8
	ld b, a
	ld a, e
	inc e
	ld [hli], a
	ld a, d
	ld [hli], a
endr
	ret

SummaryScreen_PlaceTypeBG:
; de = destination
	ld hl, .TypeBG
	ld bc, 4
	jmp _CopyBytes

.TypeBG:
	db SUMMARY_TILE_TYPE_BG_LEFT
	db SUMMARY_TILE_TYPE_BG_MIDDLE
	db SUMMARY_TILE_TYPE_BG_MIDDLE
	db SUMMARY_TILE_TYPE_BG_RIGHT

SummaryScreen_CopyNickname:
; hl = a name: its copy in wStringBuffer1 to de
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	push de
	rst CopyBytes
	pop de
	ret

SummaryScreen_GetNicknamePointer:
; hl = a table of name lists by wMonType: hl = the mon's name
	ld a, [wMonType]
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wMonType]
	cp BUFFERMON
	ret z
	ld a, [wCurPartyMon]
	jmp SkipNames

; Graphics and palettes

; Each page's BG palettes: the lower window, the side window, then its own
SummaryScreenPinkPals:
INCLUDE "gfx/stats/pink_page.pal"
	assert @ - SummaryScreenPinkPals == 3 palettes
SummaryScreenBluePals:
INCLUDE "gfx/stats/blue_page.pal"
	assert @ - SummaryScreenBluePals == 4 palettes
SummaryScreenGreenPals: ; (orange)
INCLUDE "gfx/stats/green_page.pal"
	assert @ - SummaryScreenGreenPals == 2 palettes
SummaryScreenPurplePals:
INCLUDE "gfx/stats/purple_page.pal"
	assert @ - SummaryScreenPurplePals == 2 palettes

SummaryScreenEggPals:
INCLUDE "gfx/stats/egg_page.pal"
	assert @ - SummaryScreenEggPals == 3 palettes

SummaryScreenHPBarPals: ; green, yellow, red (wCurHPPal)
INCLUDE "gfx/stats/summary_hp_bars.pal"
	assert @ - SummaryScreenHPBarPals == 3 palettes

SummaryScreenObjPals:
INCLUDE "gfx/stats/summary_sprites.pal"
	assert @ - SummaryScreenObjPals == 8 palettes

SummaryScreenFrameGFX:
INCBIN "gfx/stats/summary.2bpp"
	assert @ - SummaryScreenFrameGFX == SUMMARY_FRAME_TILES tiles

SummaryScreenSpritesGFX:
INCBIN "gfx/stats/summary_sprites.2bpp"
	assert @ - SummaryScreenSpritesGFX == SUMMARY_SPRITE_TILES tiles
