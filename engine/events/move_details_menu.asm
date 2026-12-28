DEF MOVE_DETAILS_PP_TILE EQU $5f
DEF MOVE_DEX_ROWS EQU 5 ; moves on a Move Dex page
DEF MOVE_DEX_LAST_SCROLL EQU NUM_ATTACKS + 1 - MOVE_DEX_ROWS ; the cancel row last

MoveDetailsMenu_SetupScreen:
	call CopyMenuHeader
	xor a
	ld [wMenuCursorPosition], a
	ld [wMenuScrollPosition], a
	ld [wMenuScrollPositionHigh], a

	; build the list frame and reserve space for the title row
	hlcoord 0, 0
	lb bc, 11, 18
	call TextboxBorder
	hlcoord 2, 0
	lb bc, 1, 16
	call ClearBox

	; load the PP glyph without disturbing the menu arrows
	ld de, FontBattleExtra + 14 tiles
	ld hl, vTiles2 tile $6e
	lb bc, BANK(FontBattleExtra), 1
	call Get2bppViaHDMA

	; needed for the level symbol on the party-mon variant
	farcall LoadStatsScreenPageTilesGFX
	ld de, StatsScreenPageTilesGFX + ($3e - $31) tiles
	ld hl, vTiles2 tile MOVE_DETAILS_PP_TILE
	lb bc, BANK(StatsScreenPageTilesGFX), 1
	jmp Get2bppViaHDMA

ChooseMoveToLearn::
	ld hl, MoveDetailsMenuPartyMonHeader
	push hl
	farcall FadeOutToWhite
	jr MoveDetailsMenu_ChooseMove

ChooseMoveToReplace::
; Forgetting a move: the four known moves and the one being learned, all at once.
; No fade: the time-of-day fade tints the party menu or battle screen.
	ld hl, MoveDetailsMenuReplaceHeader
	push hl
	; fallthrough

MoveDetailsMenu_ChooseMove:
	farcall BlankScreen
	pop hl
	call MoveDetailsMenu_SetupScreen

	xor a
	ld [wMonType], a
	ld hl, wPartyMonNicknames
	ld a, [wCurPartyMon]
	call GetNickname
	hlcoord 3, 0
	call PlaceString

	farcall CopyMonToTempMon
	hlcoord 14, 0
	call PrintLevel
	jr MoveDetailsMenu_Run

OpenAllMovesDetailsScreen::
	ld hl, MoveDetailsMenuAllMovesHeader
	call MoveDetailsMenu_SetupScreen
	call .DrawTitle
	ld a, HP_GREEN
	ld [wPlayerHPPal], a
	jr MoveDetailsMenu_Run

.DrawTitle:
	; center the view prompt in the top border
	hlcoord 2, 0
	ld bc, 16
	ld a, "─"
	call ByteFill
	hlcoord 3, 0
	ld de, .ViewText
	jmp PlaceString

.ViewText: db "A Button: View@"

MoveDetailsMenu_Run:
	ld a, [wMenuCursorPosition]
	ld [wMenuCursorY], a
	ld [wMenuScrollPosition], a
.input_loop
	call ScrollingMenu
	ld a, [wMenuCursorY]
	ld [wMenuCursorPosition], a
	ld a, [wMenuJoypad]
	cp D_RIGHT
	jr z, .page_down
	cp D_LEFT
	jmp z, .page_up
	cp B_BUTTON
	jr z, .carry
	ld a, [wMenuJoypad]
	cp A_BUTTON
	jr nz, .choose_move
	ld a, [wMenuDataFlags]
	bit SCROLLINGMENU_ENABLE_LEFT, a
	jr nz, .view_move
.choose_move
	ld a, [wMenuSelection]
	ld [wPutativeTMHMMove], a
	and a
	push af
	call .BlankIfReplacing
	farcall PartyMoveIcons_Close
	pop af
	ret

.view_move
	ld a, [wMenuSelection]
	and a
	jr z, .input_loop
	; the list position to come back to (wMenuSelection is a move ID, not
	; its place in the list)
	ld a, [wMenuScrollPosition]
	ld b, a
	ld a, [wMenuScrollPositionHigh]
	ld c, a
	push bc
	ld a, [wMenuCursorY]
	push af
	ld a, [wMenuSelection]
	push af
	; Keep the visible Move Dex icons until the preview replaces the BG map.
	call MoveDetailsMenu_PreviewMove
	ld hl, MoveDetailsMenuAllMovesHeader
	call MoveDetailsMenu_SetupScreen
	call OpenAllMovesDetailsScreen.DrawTitle
	pop af
	ld [wMenuSelection], a
	pop af
	ld [wMenuCursorPosition], a
	ld [wMenuCursorY], a
	pop bc
	ld a, b
	ld [wMenuScrollPosition], a
	ld a, c
	ld [wMenuScrollPositionHigh], a
	ld a, HP_GREEN
	ld [wPlayerHPPal], a
	jr .input_loop

.carry
	scf
	push af
	call .BlankIfReplacing
	farcall PartyMoveIcons_Close
	pop af
	ret

.page_down
; Left and Right page through the Move Dex (the only list with them), wrapping
; by the number of scroll positions
	call .GetScroll
	ld bc, MOVE_DEX_ROWS
	add hl, bc
	ld a, l
	sub LOW(MOVE_DEX_LAST_SCROLL + 1)
	ld c, a
	ld a, h
	sbc HIGH(MOVE_DEX_LAST_SCROLL + 1)
	jr c, .store_scroll
	ld h, a
	ld l, c
	jr .store_scroll

.page_up
	call .GetScroll
	ld a, l
	sub MOVE_DEX_ROWS
	ld c, a
	ld a, h
	sbc 0
	jr c, .wrap_up
	ld h, a
	ld l, c
	jr .store_scroll

.wrap_up
	ld bc, MOVE_DEX_LAST_SCROLL + 1 - MOVE_DEX_ROWS
	add hl, bc
.store_scroll
	ld a, l
	ld [wMenuScrollPosition], a
	ld a, h
	ld [wMenuScrollPositionHigh], a
	jmp .input_loop

.GetScroll:
	ld a, [wMenuScrollPosition]
	ld l, a
	ld a, [wMenuScrollPositionHigh]
	ld h, a
	ret

.BlankIfReplacing:
; The replace screen hands back to a battle or party screen rebuilt from
; scratch: go white first, so its icons and tilemap are not seen clearing.
	ld a, [wMenuDataFlags]
	cp SCROLLINGMENU_ENABLE_FUNCTION3 ; MoveDetailsMenuReplaceData's flags alone
	ret nz
	call ClearPalettes
	jmp DelayFrame ; white is applied at VBlank

MoveDetailsMenuPartyMonHeader:
	db MENU_BACKUP_TILES
	menu_coords 1, 1, SCREEN_WIDTH - 2, 9
	dw MoveDetailsMenuPartyMonData
	db 1

MoveDetailsMenuPartyMonData:
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_FUNCTION3
	db 4, SCREEN_WIDTH + 2
	db SCROLLINGMENU_ITEMS_NORMAL
	dba wd002
	dba MoveDetailsMenu_PrintMoveName
	dba MoveDetailsMenu_PrintPP
	dba MoveDetailsMenu_PrintMoveDetails

MoveDetailsMenuReplaceHeader:
	db MENU_BACKUP_TILES
	menu_coords 1, 1, SCREEN_WIDTH - 2, 11 ; 5 moves, 2 rows each: nothing to scroll
	dw MoveDetailsMenuReplaceData
	db 1

MoveDetailsMenuReplaceData:
	db SCROLLINGMENU_ENABLE_FUNCTION3
	db 5, SCREEN_WIDTH + 2
	db SCROLLINGMENU_ITEMS_NORMAL
	dba wd002
	dba MoveDetailsMenu_PrintMoveName
	dba MoveDetailsMenu_PrintPP
	dba MoveDetailsMenu_PrintMoveDetails

MoveDetailsMenuAllMovesHeader:
	db MENU_BACKUP_TILES
	menu_coords 1, 1, SCREEN_WIDTH - 2, 11 ; 5 moves, 2 rows each (the box has room down to row 11)
	dw MoveDetailsMenuAllMovesData
	db 1

MoveDetailsMenuAllMovesData:
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT | SCROLLINGMENU_ENABLE_FUNCTION3
	db MOVE_DEX_ROWS, SCREEN_WIDTH + 2
	db SCROLLINGMENU_ITEMS_MOVE_INDEX
	dba MoveDetailsMenuAllMovesList
	dba MoveDetailsMenu_PrintMoveName
	dba MoveDetailsMenu_PrintPP
	dba MoveDetailsMenu_PrintMoveDetails

MoveDetailsMenuAllMovesList:
; every move index (SCROLLINGMENU_ITEMS_MOVE_INDEX: a word count, word indexes, -1)
	dw NUM_ATTACKS
for x, 1, NUM_ATTACKS + 1
	dw x
endr
	dw -1

MoveDetailsMenu_PrintMoveName:
	push de
	ld a, [wMenuSelection]
	ld [wNamedObjectIndex], a
	call GetMoveName
	pop hl
	jmp PlaceString

MoveDetailsMenu_PrintPP:
	ld hl, wStringBuffer1
	ld bc, wStringBuffer2 - wStringBuffer1
	ld a, " "
	call ByteFill
	ld a, [wMenuSelection]
	inc a
	ret z
	dec a
	push de

	ld a, [wMenuSelection]
	newfarcall MoveData_GetPP
	ld [wBuffer1], a
	ld hl, wStringBuffer1 + 9
	ld de, wBuffer1
	lb bc, 1, 2
	call PrintNum
	ld hl, wStringBuffer1 + 14
	ld [hl], "@"

	pop hl
	ld de, wStringBuffer1
	call PlaceString

	ld bc, 6
	add hl, bc
	ld a, MOVE_DETAILS_PP_TILE
	ld [hli], a
	ld [hl], a
	ret

DEF MOVE_DETAILS_ICON_PAL EQU 6 ; the screen only uses palette 7
DEF MOVE_DETAILS_CONTACT_PAL EQU 4

MoveDetailsMenu_PrintMoveDetails:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call TextboxBorder

	ld a, [wMenuSelection]
	cp -1
	jr nz, .move
	farcall PartyMoveIcons_Close
	farjp MoveIcons_CommitPage
.move

	push de
	ld a, [wMenuSelection]
	inc a
	pop de
	ret z
	dec a
	ld [wCurSpecies], a
	hlcoord 1, 15
	predef PrintMoveDescription

	ld a, [wCurSpecies]
	ld b, a
	ld c, MOVE_DETAILS_ICON_PAL
	lb de, 13, 10
	farcall MoveIcons_Stage

	ld d, 13
	ld e, 1
	ld c, 5 ; palette 5 is free on this screen
	farcall MoveStatBadges_Stage
	ld c, MOVE_DETAILS_CONTACT_PAL
	farcall MoveStatBadges_ContactPalette

	ld a, [wMenuSelection]
	newfarcall MoveData_GetChance
	cp 1
	jr c, .print_null_chance
	call ConvertPercentages
	ld [wBuffer1], a
	ld de, wBuffer1
	lb bc, 1, 3
	hlcoord 14, 14
	call PrintNum
	ld [hl], "<%>"
	jr .print_accuracy

.print_null_chance
	ld de, MoveDetailsMenuNullValueString
	ld bc, 3
	hlcoord 14, 14
	call PlaceString

.print_accuracy
	; Only the party-mon variants have a species; the Move Dex is generic.
	ld a, [wMenuDataFlags]
	bit SCROLLINGMENU_ENABLE_LEFT, a
	jr nz, .base_accuracy
	ld a, [wTempMonSpecies]
	newfarcall SpeciesHasNoGuard
	jr c, .print_null_accuracy
	ld a, [wMenuSelection]
	ld b, a
	ld a, [wTempMonSpecies]
	newfarcall SpeciesHasSureHitAbility
	jr c, .print_null_accuracy
.base_accuracy
	ld a, [wMenuSelection]
	newfarcall MoveData_GetEffect
	cp EFFECT_THUNDER
	jr z, .rainsunaccuracy
	cp EFFECT_HURRICANE
	jr nz, .check_perfect_accuracy
.rainsunaccuracy
	ld a, [wBattleMode]
	and a
	jr z, .check_perfect_accuracy
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	ld b, 100
	jr z, .weather_accuracy
	cp WEATHER_SUN
	jr nz, .check_perfect_accuracy
	ld b, 50
.weather_accuracy
	ld a, b
	jr .print_accuracy_value

.check_perfect_accuracy
	ld a, [wMenuSelection]
	newfarcall MoveData_GetEffect

	ld hl, PerfectAccuracyEffects
	call IsInByteArray
	jr c, .print_null_accuracy

	ld a, [wMenuSelection]
	newfarcall MoveData_GetAccuracy
	call ConvertPercentages
.print_accuracy_value
	ld [wBuffer1], a
	ld de, wBuffer1
	lb bc, 1, 3
	hlcoord 5, 14
	call PrintNum
	ld [hl], "<%>"
	jr .print_power

.print_null_accuracy
	ld de, MoveDetailsMenuNullValueString
	ld bc, 3
	hlcoord 5, 14
	call PlaceString

.print_power
	ld a, [wMenuSelection]
	newfarcall MoveData_GetPower
	cp 2
	jr c, .print_null_power
	ld [wBuffer1], a
	ld de, wBuffer1
	lb bc, 1, 3
	hlcoord 5, 13
	call PrintNum
	jr .commit

.print_null_power
	hlcoord 5, 13
	ld de, MoveDetailsMenuNullValueString
	ld bc, 3
	call PlaceString
.commit
	farjp MoveIcons_CommitPage

MoveDetailsMenuNullValueString: db "---@"

MoveDetailsMenu_PreviewMove:
	farcall SaveMusic
	ld e, MUSIC_NONE
	call PlayMusic
	ld a, [wBattleMode]
	push af
	ld a, [wBattleMonSpecies]
	push af
	ld a, [wEnemyMonSpecies]
	push af
	ld a, [wTempBattleMonSpecies]
	push af
	ld a, [wTempEnemyMonSpecies]
	push af
	ld a, [wPlayerSubStatus3]
	push af
	ld a, [wEnemySubStatus3]
	push af
	ld a, [wPlayerSubStatus5]
	push af
	ld a, [wEnemySubStatus5]
	push af
	ldh a, [hBattleTurn]
	push af
	ld a, [wMenuSelection]
	push af

	call DisableSpriteUpdates
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	hlcoord 0, 0
	ld bc, wTilemapEnd - wTilemap
	ld a, " "
	call ByteFill
	hlcoord 0, 0, wAttrmap
	ld bc, wAttrmapEnd - wAttrmap
	ld a, 7
	call ByteFill
	xor a
	ldh [rVBK], a
	ld [wPlayerSubStatus3], a
	ld [wEnemySubStatus3], a
	ld [wPlayerSubStatus5], a
	ld [wEnemySubStatus5], a
	ld [wBattleMonUnownForm], a ; not shiny
	ld [wBattleMonDVs], a
	ld [wBattleMonDVs + 1], a
	ld [wEnemyMonUnownForm], a
	ld [wEnemyMonDVs], a
	ld [wEnemyMonDVs + 1], a
	call LoadStandardFont
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	ld a, WILD_BATTLE
	ld [wBattleMode], a
	ldspecies SMEARGLE
	ld [wBattleMonSpecies], a
	ld [wEnemyMonSpecies], a
	ld [wTempBattleMonSpecies], a
	ld [wTempEnemyMonSpecies], a
	ld [wCurPartySpecies], a
	ld de, vTiles2
	predef GetMonFrontpic
	ld de, vTiles2 tile $31
	predef GetMonBackpic
	xor a
	ldh [hGraphicStartTile], a
	lb bc, 7, 7
	hlcoord 12, 0
	predef PlaceGraphic
	ld a, $31
	ldh [hGraphicStartTile], a
	lb bc, 6, 6
	hlcoord 2, 6
	predef PlaceGraphic
	ld a, [wMenuSelection]
	ld [wNamedObjectIndex], a
	call GetMoveName
	hlcoord 1, 13
	call PlaceString
	ld a, [wMenuSelection]
	ld [wCurSpecies], a
	hlcoord 1, 15
	predef PrintMoveDescription
	hlcoord 9, 17
	ld de, .CancelHint
	call PlaceString
	ldh a, [hCGB]
	and a
	jr z, .copy_preview
	ld de, wBGPals1
	farcall SetBattlePal_Player
	farcall SetBattlePal_Enemy
	farcall ApplyPals
	call SetDefaultBGPAndOBP
	hlcoord 12, 0, wAttrmap
	lb bc, 7, 7
	ld a, PAL_BATTLE_BG_ENEMY
	call FillBoxWithByte
	hlcoord 2, 6, wAttrmap
	lb bc, 6, 6
	ld a, PAL_BATTLE_BG_PLAYER
	call FillBoxWithByte
.copy_preview
	call CopyTilemapAtOnce
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	call .ClearBouncePadding
	xor a
	ldh [hBattleTurn], a
	call .PlayOneSide
	jr c, .cancelled ; B skips the rest of the preview
	ld a, 1
	ldh [hBattleTurn], a
	call .PlayOneSide
.cancelled
	pop af ; selected move

	pop af
	ldh [hBattleTurn], a
	pop af
	ld [wEnemySubStatus5], a
	pop af
	ld [wPlayerSubStatus5], a
	pop af
	ld [wEnemySubStatus3], a
	pop af
	ld [wPlayerSubStatus3], a
	pop af
	ld [wTempEnemyMonSpecies], a
	pop af
	ld [wTempBattleMonSpecies], a
	pop af
	ld [wEnemyMonSpecies], a
	pop af
	ld [wBattleMonSpecies], a
	pop af
	ld [wBattleMode], a
	farcall RestoreMusic
	farcall BlankScreen
	; The blank map has detached the borrowed badge tiles.
	farcall MoveStatBadges_Hide
	call LoadFontsBattleExtra
	farcall LoadOW_BGPal7
	jmp FadePalettes

.CancelHint: db "B: Cancel@"

.PlayOneSide:
; Returns carry if B cancelled the preview.
	ld a, [wMenuSelection]
	cpmove FLY
	jr z, .first_phase
	cpmove EXPLOSION
	jr z, .first_phase
	cpmove SELFDESTRUCT
	jr z, .first_phase
	cpmove SOLARBEAM
	jr z, .first_phase
	cpmove DIVE
	jr z, .first_phase
	cpmove DIG
	jr nz, .hit
.first_phase
	ld a, 1
	ld [wBattleAnimParam], a
	call .Animate
	ret c
.hit
	xor a
	ld [wBattleAnimParam], a
	call .Animate
	ret c
	ld a, [wMenuSelection]
	cpmove IRON_DUKES
	jr nz, .not_double
	; Second hit uses the alternate animation.
	ld a, 1
	ld [wBattleAnimParam], a
	jr .Animate
.not_double
	cpmove EXPLOSION
	jr z, .appear_user
	cpmove SELFDESTRUCT
	jr z, .appear_user
	and a
	ret

.appear_user
	; The opening blast hides the user. Restore it for the opposite side.
	farcall AppearUser
	and a
	ret

.Animate
	xor a
	ld [wNumHits], a
	ld [wBattleAnimFlags], a
	ld a, [wMenuSelection]
	call GetMoveIndexFromID ; the animation is the move's 16-bit index
	ld a, l
	ld [wFXAnimID], a
	ld a, h
	ld [wFXAnimID + 1], a
	farjp PlayMoveDexBattleAnim

.ClearBouncePadding:
; Bounce Down and shakes scroll the hidden rows and columns of the BG map into view.
	ld d, " "
	call .FillBouncePadding
	ld a, BANK(vBGMap2)
	ldh [rVBK], a
	ld d, PAL_BATTLE_BG_PLAYER
	call .FillBouncePadding
	xor a
	ldh [rVBK], a
	ret

.FillBouncePadding:
; Columns 20-31 of rows 0-17 (horizontal shakes), then all of rows 18-31
; (Bounce Down and upward shakes).
	ldh a, [hBGMapAddress + 1]
	ld h, a
	ld l, SCREEN_WIDTH
	ld b, SCREEN_HEIGHT
.row
	ld c, BG_MAP_WIDTH - SCREEN_WIDTH
	call .FillTiles
	ld a, SCREEN_WIDTH
	add l
	ld l, a
	jr nc, .next_row
	inc h
.next_row
	dec b
	jr nz, .row
	; hl is now row 18, column 20: back up to column 0.
	ld a, l
	sub SCREEN_WIDTH
	ld l, a
	jr nc, .bottom
	dec h
.bottom
	ld b, (BG_MAP_HEIGHT - SCREEN_HEIGHT) / 2
.bottom_rows
	ld c, BG_MAP_WIDTH * 2
	call .FillTiles
	dec b
	jr nz, .bottom_rows
	ret

.FillTiles:
	di
	ldh a, [rSTAT]
	and rSTAT_MODE_2
	jr nz, .FillTiles
	ld a, d
	ld [hli], a
	ei
	dec c
	jr nz, .FillTiles
	ret
