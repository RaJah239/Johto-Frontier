; Item icons in the Pack (each pocket, incl. TMs/HMs), the Mart buy menu
; and the overworld textbox when an item is found or received.
; Ported from TimKun55's pokecrystal; most icons are from Polished Crystal.

DEF ITEM_ICON_TILE      EQU $60 ; 9 tiles, $60-$68 (free in the Pack and Mart screens)
DEF PACK_ITEM_ICON_PAL  EQU 7
DEF MART_ITEM_ICON_PAL  EQU 6

UpdateItemIconAndDescription::
	farcall UpdateItemDescription
	ld a, [wMenuSelection]
	ld e, PACK_ITEM_ICON_PAL
	jmp LoadItemIcon

UpdatePCItemIconAndDescription::
	farcall UpdateItemDescription
	ld a, [wMenuSelection]
	cp NUM_ITEMS + 1
	jr c, .got_item
	xor a ; NO_ITEM (Cancel)
.got_item
	push af
	call GetItemIconGFX
	ld de, vTiles2 tile PC_ITEM_ICON_TILE
	call DecompressRequest2bpp
	pop af
	call GetItemIconColors
	ld e, PC_ITEM_ICON_PAL
	jmp LoadItemIconPalette

DEF PC_ITEM_ICON_TILE EQU $4b ; 9 tiles, $4b-$53, in the PC item screen's tiles
DEF PC_ITEM_ICON_PAL  EQU 7   ; see _CGB_PCItemStorage

MartUpdateItemIcon::
; Buy menu: the icon sits in the left column (see InitMartLeftColumn).
	ld a, [wMenuSelection]
	ld e, MART_ITEM_ICON_PAL
	jmp LoadItemIcon


DEF ITEM_ICON_FRAME_TILE EQU ITEM_ICON_TILE + 9 ; 5 tiles, $69-$6d
	const_def ITEM_ICON_FRAME_TILE
	const ICON_FRAME_TOP    ; background with its bottom line black
	const ICON_FRAME_BOTTOM ; background with its top line black
	const ICON_FRAME_LEFT   ; background with its right column black
	const ICON_FRAME_RIGHT  ; background with its left column black
	const ICON_FRAME_BACKGROUND ; the Pack's checkered background

LoadItemIconPanelGFX::
; The tiles of the 1-pixel outline around the icon (TimKun55's design);
; with the icons' black corner pixels it makes a rounded frame.
	ld de, ItemIconPanelGFX
	ld hl, vTiles2 tile ITEM_ICON_FRAME_TILE
	lb bc, BANK(ItemIconPanelGFX), 5
	jmp Request2bpp

PlacePackItemIconTiles::
; The icon sits at cols 1-3, rows 7-9, below the bag box (rows 2-5),
; its outline on the checkered rows/cols around it (rows 6-10).
	hlcoord 1, 7
	call PlaceItemIconFrame
	jr PlaceItemIconTiles

PlaceItemIconFrame:
; Place the outline around a 3x3 icon whose top-left tile is at hl.
; Preserves hl.
	push hl
	ld de, -SCREEN_WIDTH
	add hl, de
	ld a, ICON_FRAME_TOP
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld de, SCREEN_WIDTH - 3
	add hl, de
	ld b, 3
.side
	ld a, ICON_FRAME_LEFT
	ld [hli], a
	inc hl
	inc hl
	inc hl
	ld a, ICON_FRAME_RIGHT
	ld [hl], a
	ld de, SCREEN_WIDTH - 4
	add hl, de
	dec b
	jr nz, .side
	inc hl
	ld a, ICON_FRAME_BOTTOM
	ld [hli], a
	ld [hli], a
	ld [hl], a
	pop hl
	ret

PlaceItemIconTiles::
; Place the 3x3 icon tiles at hl.
	ld a, ITEM_ICON_TILE
	jmp PlaceIconTilesFromA

InitMartLeftColumn::
; Buy menu: a checkered column left of the item list (rows 3-11) with the
; item icon in the middle (rows 6-8) in the same outline as in the Pack.
	call LoadItemIconPanelGFX
	hlcoord 0, 3
	ld de, SCREEN_WIDTH - 5
	ld a, ICON_FRAME_BACKGROUND
	ld b, 9
.row
	ld c, 5
.col
	ld [hli], a
	dec c
	jr nz, .col
	add hl, de
	dec b
	jr nz, .row
	hlcoord 1, 6
	call PlaceItemIconFrame
	call PlaceItemIconTiles
	hlcoord 1, 6, wAttrmap
	lb bc, 3, 3
	ld a, MART_ITEM_ICON_PAL
	call FillBoxWithByte
	farjp ApplyAttrmap

LoadTMHMIconGFX::
; Keep the disc cached between moves, but reload after Cancel has replaced
; its tiles. The move-icon cache is zero on entry and while on Cancel.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTMHMDisplayedMove)
	ldh [rSVBK], a
	ld a, [wTMHMDisplayedMove]
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	ret nz
	ld hl, TmHmIcon
	lb bc, BANK(TmHmIcon), 9
	ld de, vTiles2 tile ITEM_ICON_TILE
	jmp DecompressRequest2bpp

LoadTMHMIconPalette::
; wCurSpecies = the hovered move; only its disc colors need updating.
	ld a, [wCurSpecies]
	call GetMoveTypeIconColors
	ld e, PACK_ITEM_ICON_PAL
	jr LoadItemIconPalette

ClearTMHMIcon::
; Cancel in the TM/HM pocket.
	xor a ; NO_ITEM
	ld e, PACK_ITEM_ICON_PAL
	; fallthrough

ShowModsListIcon::
; The mod list's icon (where the Pack shows an item's): mod a, or no item for
; Cancel (-1).
	ld e, PACK_ITEM_ICON_PAL
	cp -1
	jr z, LoadItemIcon
	ld d, ITEM_ICON_TILE
	; fallthrough

LoadModIcon::
; The icon of mod a (MOD_*) in its colors (ModIcons): 9 tiles from vTiles2
; tile d, colors 1 and 2 of BG palette e (both palette buffers). With
; MOD_ICON_NO_CORNERS in e, without the black corner pixels that round off the
; Pack's frame (for an icon with no frame around it).
	call GetModIconEntry
	ld a, [hli] ; its graphics: bank
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	push hl ; its colors
	ld h, a
	ld l, c
	ld c, 9
	push de
	bit MOD_ICON_NO_CORNERS_F, e
	push af
	push hl
	ld l, d
	ld h, 0
rept 4
	add hl, hl
endr
	ld de, vTiles2
	add hl, de
	ld d, h
	ld e, l
	pop hl
	pop af
	jr z, .corners
	call DecompressItemIconNoCorners
	jr .got_tiles
.corners
	call DecompressRequest2bpp
.got_tiles
	pop de
	res MOD_ICON_NO_CORNERS_F, e
	pop hl
	jr LoadItemIconPalette

GetModIconEntry:
; a = MOD_* -> hl = entry in ModIcons (bank, gfx ptr, 2 colors). Preserves de.
	ld l, a
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
	add hl, hl
	add hl, bc
	assert MOD_ICON_ENTRY_LENGTH == 7
	ld bc, ModIcons
	add hl, bc
	ret

LoadItemIcon:
; a = item id (anything above NUM_ITEMS, like -1 for Cancel, shows the
; "no item" icon), e = BG palette to color it with
	cp NUM_ITEMS + 1
	jr c, .got_item
	xor a ; NO_ITEM
.got_item
	push de
	push af
	call GetItemIconGFX
	ld de, vTiles2 tile ITEM_ICON_TILE
	call DecompressRequest2bpp
	pop af
	call GetItemIconColors
	pop de
	; fallthrough

LoadSummaryItemIcon::
; a = item: its icon to vTiles2 SUMMARY_TILE_ITEM, its colors to
; wSummaryScreenPals palette SUMMARY_PAL_ITEM.
	cp NUM_ITEMS + 1
	jr c, .got_item
	xor a ; NO_ITEM
.got_item
	push af
	call GetItemIconGFX
	ld de, vTiles2 tile SUMMARY_TILE_ITEM
	call DecompressRequest2bpp
	pop af
	call GetItemIconColors
	ld d, h
	ld e, l
	ld hl, wSummaryScreenPals palette SUMMARY_PAL_ITEM
	jr LoadItemIconPalette.Copy

LoadItemIconPalette:
; hl = icon colors 1 and 2 (in this bank), e = BG palette.
; Color 0 is white and color 3 black. Written to both palette buffers
; so it shows right away.
	ld a, e
	add a
	add a
	add a
	ld c, a
	ld b, 0
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld d, h
	ld e, l
	push bc
	ld hl, wBGPals1
	add hl, bc
	call .Copy
	pop bc
	ld hl, wBGPals2
	add hl, bc
	call .Copy
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.Copy:
	push de
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	ld c, 2 * 2
.loop
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .loop
	xor a
	ld [hli], a
	ld [hl], a
	pop de
	ret

GetItemIconGFX:
; a = item id; returns hl = its icon, b = the icon's bank, c = 9 tiles.
	ld l, a
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
	ld bc, ItemIconPointers
	add hl, bc
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld c, 9
	ret

GetItemIconColors:
; a = item id; returns hl = its icon colors 1 and 2.
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, ItemIconPalettes
	add hl, bc
	ret

GetMoveTypeIconColors:
; a = move; returns hl = the TM/HM disc colors of its type.
	newfarcall MoveData_GetType
	and TYPE_MASK
	cp TYPES_END
	jr c, .got_type
	xor a ; NORMAL
.got_type
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, TMHMTypeIconPalettes
	add hl, bc
	ret


; The item icon in the overworld textbox (from Polished Crystal): when an
; item or TM/HM is found or received, its icon sits at the right end of the
; textbox's first line (cols 16-18, rows 13-15). "special ShowItemIcon"
; right after the "found"/"got" text shows it for wCurItem.
; The icon borrows 9 font tiles that overworld text never uses (the battle
; symbols "<half>" to "<dmg2>"); CloseText reloads the font over them.
; While a textbox is open the font and the frame only use colors 0 and 3 of
; PAL_BG_TEXT, so the icon's colors go in colors 1 and 2, and CloseText puts
; the old ones back (RestoreTextboxItemIconPal).

DEF TEXTBOX_ICON_TILE EQU "<half>" ; 9 tiles, "<half>" to "<dmg2>"
	assert "<dmg2>" == TEXTBOX_ICON_TILE + 8
	assert BANK(wTextboxIconSavedPals) == BANK(wBGPals1)

ShowItemIcon::
	ld a, [wCurItem]
	call LoadTextboxItemIcon
	ret c
	jr ShowTextboxIcon

LoadTextboxItemIcon:
; a = item id: load its 3x3 icon (without corner pixels) into TEXTBOX_ICON_TILE
; and its colors into PAL_BG_TEXT. Returns carry if invalid; CloseText restores
; the font tiles and PAL_BG_TEXT.
	cp TM01
	jr nc, .tmhm
	cp NUM_ITEMS + 1
	jr nc, .invalid
	push af
	call GetItemIconGFX
	call DecompressTextboxItemIcon
	pop af
	call GetItemIconColors
	jr .got_colors

.tmhm
	ld [wCurItem], a
	farcall GetTMHMItemMove ; wTempTMHM = its move
	ld hl, TmHmIcon
	lb bc, BANK(TmHmIcon), 9
	call DecompressTextboxItemIcon
	ld a, [wTempTMHM]
	call GetMoveTypeIconColors
.got_colors
	call SetTextboxIconColors
	and a
	ret

.invalid
	scf
	ret

SetReceivedEggName::
; "special SetReceivedEggName": wStringBuffer4 = "Egg", or "Shiny Egg" if the
; Egg just added to the party is shiny (for ReceivedItemText).
	call CheckLastPartyMonShiny
	ld hl, .Egg
	jr nc, .got_name
	ld hl, .ShinyEgg
.got_name
	ld de, wStringBuffer4
	ld bc, STRING_BUFFER_LENGTH
	jmp CopyBytes

.Egg:
	db "Egg@"
.ShinyEgg:
	db "Shiny Egg@"

ShowEggIcon::
; "special ShowEggIcon" after the "received the Egg" text: the Egg icon in the
; textbox, in gold if the Egg just added to the party is shiny.
	ld hl, EggTextboxIcon
	lb bc, BANK(EggTextboxIcon), 9
	call DecompressTextboxItemIcon
	call CheckLastPartyMonShiny
	ld hl, EggIconColors
	jr nc, .got_colors
	ld hl, ShinyEggIconColors
.got_colors
	call SetTextboxIconColors
ShowTextboxIcon:
	hlcoord 16, 13
	call PlaceTextboxItemIconTiles
	jmp WaitBGMap

ShowModIcon::
; "special ShowModIcon" after a "received/found" mod text: show the icon of
; mod [wScriptVar] (MOD_*) in the textbox, like ShowItemIcon.
	ld a, [wScriptVar]
	cp NUM_MODS
	ret nc
	call GetModIconEntry
	ld a, [hli] ; its graphics: bank
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	push hl ; its colors
	ld h, a
	ld l, c
	ld c, 9
	call DecompressTextboxItemIcon
	pop hl
	call SetTextboxIconColors
	jr ShowTextboxIcon

CheckLastPartyMonShiny:
; Return carry if the last party Pokémon is shiny.
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1DVs
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld b, h
	ld c, l
	newfarcall CheckShininess
	ret

EggIconColors:
	RGB 31, 29, 22
	RGB 26, 10, 10
ShinyEggIconColors:
	RGB 31, 27, 08
	RGB 31, 14, 02

DecompressTextboxItemIcon:
; Like DecompressRequest2bpp to the textbox icon tiles, but without the icon's
; black corner pixels: in the Pack they round off the outline around the
; icon, which the textbox doesn't have.
	ld de, vTiles0 tile TEXTBOX_ICON_TILE
	; fallthrough

DecompressItemIconNoCorners:
; Like DecompressRequest2bpp (b:hl to de, c tiles), without the icon's black
; corner pixels.
	push de
	push bc
	call DecompressItemIconNoCornersToScratch
	pop bc
	pop hl
	ld de, sScratch
	call Request2bpp
	jmp CloseSRAM

DecompressItemIconNoCornersToScratch:
; Decompress b:hl into sScratch and clear the 4 outer corner pixels.
; Leaves SRAM open at BANK(sScratch).
	ld a, BANK(sScratch)
	call OpenSRAM
	ld de, sScratch
	ld a, b
	call FarDecompress
	ld hl, sScratch + 0 * LEN_2BPP_TILE ; top left: row 0, leftmost pixel
	ld a, %01111111
	call .clear
	ld hl, sScratch + 2 * LEN_2BPP_TILE ; top right: row 0, rightmost pixel
	ld a, %11111110
	call .clear
	ld hl, sScratch + 6 * LEN_2BPP_TILE + 7 * 2 ; bottom left: row 7
	ld a, %01111111
	call .clear
	ld hl, sScratch + 8 * LEN_2BPP_TILE + 7 * 2 ; bottom right: row 7
	ld a, %11111110
	; fallthrough

.clear
; clear the pixel a doesn't keep in both bit planes of the row at hl
	ld b, a
	and [hl]
	ld [hli], a
	ld a, b
	and [hl]
	ld [hl], a
	ret

LoadSelectWheelItemIcon::
; d = item id, e = wheel slot (0..3: Top, Right, Down, Left).
; Load its 3x3 icon (without corner pixels) into vTiles4 at slot * 9 tiles
; and write its colors into wBGPals2 palette (1 + slot), leaving wBGPals1 intact.
	ld a, d
	push de
	push af
	cp TM01
	jr nc, .tmhm_gfx
	call GetItemIconGFX
	jr .decompress
.tmhm_gfx
	ld hl, TmHmIcon
	lb bc, BANK(TmHmIcon), 9
.decompress
	call DecompressItemIconNoCornersToScratch
	pop af
	pop de
	push de
	push af
	ld hl, vTiles4
	ld bc, 9 tiles
	ld a, e
	call AddNTimes
	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles4)
	ldh [rVBK], a
	ld de, sScratch
	lb bc, BANK(@), 9
	call SafeHDMATransfer
	pop af
	ldh [rVBK], a
	call CloseSRAM
	pop af
	cp TM01
	jr nc, .tmhm_colors
	call GetItemIconColors
	jr .got_colors
.tmhm_colors
	ld [wCurItem], a
	farcall GetTMHMItemMove
	ld a, [wTempTMHM]
	call GetMoveTypeIconColors
.got_colors
	pop de
	inc e ; BG palettes 1..4
	ld a, e
	add a
	add a
	add a
	ld c, a
	ld b, 0
	ld d, h
	ld e, l
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	ld hl, wBGPals2
	add hl, bc
	call LoadItemIconPalette.Copy
	pop af
	ldh [rSVBK], a
	ret

PlaceTextboxItemIconTiles:
; Place the 3x3 textbox icon tiles at hl.
	ld a, TEXTBOX_ICON_TILE
	; fallthrough

PlaceIconTilesFromA:
; Place the 3x3 tiles a, a+1, ... a+8 at hl.
	ld de, SCREEN_WIDTH - 3
	ld b, 3
.row
	ld c, 3
.col
	ld [hli], a
	inc a
	dec c
	jr nz, .col
	add hl, de
	dec b
	jr nz, .row
	ret

SetTextboxIconColors:
; hl = icon colors 1 and 2 (in this bank): write them to colors 1 and 2 of
; PAL_BG_TEXT in both palette buffers, saving the old ones the first time.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, [wTextboxIconPalsSaved]
	and a
	jr nz, .saved
	push hl
	ld hl, wBGPals1 palette PAL_BG_TEXT color 1
	ld de, wTextboxIconSavedPals
	ld bc, 2 * 2
	call CopyBytes
	ld hl, wBGPals2 palette PAL_BG_TEXT color 1
	ld bc, 2 * 2
	call CopyBytes
	ld a, TRUE
	ld [wTextboxIconPalsSaved], a
	pop hl
.saved
	push hl
	ld de, wBGPals1 palette PAL_BG_TEXT color 1
	ld bc, 2 * 2
	call CopyBytes
	pop hl
	ld de, wBGPals2 palette PAL_BG_TEXT color 1
	ld bc, 2 * 2
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

RestoreTextboxItemIconPal::
; CloseText: put back the PAL_BG_TEXT colors ShowItemIcon replaced.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTextboxIconPalsSaved)
	ldh [rSVBK], a
	ld hl, wTextboxIconPalsSaved
	ld a, [hl]
	and a
	jr z, .done
	xor a
	ld [hl], a
	ld hl, wTextboxIconSavedPals
	ld de, wBGPals1 palette PAL_BG_TEXT color 1
	ld bc, 2 * 2
	call CopyBytes
	ld de, wBGPals2 palette PAL_BG_TEXT color 1
	ld bc, 2 * 2
	call CopyBytes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
.done
	pop af
	ldh [rSVBK], a
	ret

; The ball a Pokémon was caught in (MON_CAUGHTBALL)
; the ball as it's thrown in battle (gfx/battle_anims), 2x2 tiles, in the
; ball's Bag icon colors

DEF STATS_BALL_TILE EQU $50 ; 4 tiles, $50-$53, free on the status screen
DEF STATS_BALL_PAL  EQU 7   ; see _CGB_StatsScreenHPPals
	assert wPartyMon1CaughtBall - wPartyMon1 == MON_CAUGHTBALL

LoadSummaryCaughtBall::
; The summary screen's caught ball, drawn with sprites: its 2x2 tiles to
; vTiles0 at SUMMARY_TILE_OAM_BALL and its colors to OBJ palette
; SUMMARY_PAL_OAM_BALL in wOBPals1.
	ld hl, vTiles0 tile SUMMARY_TILE_OAM_BALL
	call LoadCaughtBallTiles
	newfarcall CaughtBallNumberToItem
	call GetItemIconColors
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld de, wOBPals1 palette SUMMARY_PAL_OAM_BALL
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
	ld c, 2 * PAL_COLOR_SIZE
.color
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .color
	xor a
	ld [de], a
	inc de
	ld [de], a
	pop af
	ldh [rSVBK], a
	ret

LoadCaughtBallTiles:
; wTempMonCaughtBall's 4 tiles to hl; returns a = its ball number
; (CAUGHT_BALL_DEFAULT if it is none or invalid).
	push hl
	ld a, [wTempMonCaughtBall]
	and CAUGHT_BALL_MASK
	jr z, .default
	cp NUM_CAUGHT_BALLS
	jr c, .valid
.default
	ld a, CAUGHT_BALL_DEFAULT
.valid
	push af
	dec a ; CAUGHT_POKE_BALL (1) -> tile group 0 in CaughtBallsGFX
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl ; * 4 tiles
	ld de, CaughtBallsGFX
	add hl, de
	ld d, h
	ld e, l
	pop af
	pop hl
	push af
	lb bc, BANK(CaughtBallsGFX), 4
	call Request2bpp
	pop af
	ret

LoadStatsScreenCaughtBall::
	ld hl, vTiles2 tile STATS_BALL_TILE
	call LoadCaughtBallTiles
	push af
	hlcoord 8, 5
	ld a, STATS_BALL_TILE
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord 8, 6
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	pop af
	newfarcall CaughtBallNumberToItem
	call GetItemIconColors
	ld e, STATS_BALL_PAL
	jmp LoadItemIconPalette

CaughtBallsGFX:
INCBIN "gfx/stats/caught_balls.2bpp"

INCLUDE "data/items/icon_pointers.asm"

ItemIconPalettes:
	table_width 2 * 2
INCLUDE "gfx/items/items.pal"
	assert_table_length NUM_ITEMS + 1

TMHMTypeIconPalettes:
	table_width 2 * 2
INCLUDE "gfx/items/tm_hm_types.pal"
	assert_table_length TYPES_END

INCLUDE "data/items/mod_icons.asm"
