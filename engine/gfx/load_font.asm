INCLUDE "gfx/font.asm"

_LoadStandardFont::
	call _LoadStandardFontKeepVersion
	; fallthrough

_LoadStandardFontKeptSlots::
; The font slots the start menu borrows ("<half>" to "'s", "☎" to "<BOLD_S>").
	ld de, Font + (START_MENU_KEPT2_TILE - $80) * LEN_1BPP_TILE
	ld hl, vTiles1 tile (START_MENU_KEPT2_TILE - $80)
	lb bc, BANK(Font), START_MENU_KEPT2_TILES
	call Get1bppViaHDMA
	ld de, Font + (START_MENU_KEPT_TILE - $80) * LEN_1BPP_TILE
	ld hl, vTiles1 tile (START_MENU_KEPT_TILE - $80)
	lb bc, BANK(Font), START_MENU_KEPT_TILES
	jmp Get1bppViaHDMA

_LoadStartMenuGlyphs::
; The start menu's own glyphs, in font slots it borrows (here, as bank4 has no
; room): "ver. x.x.x" and, in Hard Mode, "Hard Mode" in the small font, "◀",
; and a copy of "<se><le><ct>" for the sort hint. The menu's own font reload
; skips these slots; StartMenu_FadeToMenu restores the glyphs for a submenu,
; so they are drawn again on each return.
; The labels are drawn in wScratchTilemap (16-byte aligned, and the bank the
; GDMA reads while rSVBK stays on it) and sent straight to VRAM.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	ld hl, wScratchTilemap
	ld bc, (START_MENU_VERSION_WIDTH + 2 * START_MENU_HARD_MODE_HALF) tiles
	xor a
	rst ByteFill
	ld hl, wScratchTilemap
	ld de, .VersionString
	ld c, 0
	call PlaceVWFString
	ld de, wScratchTilemap
	ld hl, vTiles1 tile (START_MENU_VERSION_TILE - $80)
	lb bc, BANK(@), START_MENU_VERSION_WIDTH
	call SafeHDMATransfer
	ld a, [wOptions2]
	bit HARD_MODE, a
	jr z, .no_hard_mode
	ld hl, wScratchTilemap + START_MENU_VERSION_WIDTH tiles
	ld de, .HardModeString
	ld c, 2 ; 44 px centred in 48
	call PlaceVWFString
	ld de, wScratchTilemap + START_MENU_VERSION_WIDTH tiles
	ld hl, vTiles1 tile (START_MENU_HARD_MODE_TILE - $80)
	lb bc, BANK(@), START_MENU_HARD_MODE_HALF
	call SafeHDMATransfer
	ld de, wScratchTilemap + START_MENU_VERSION_WIDTH tiles + START_MENU_HARD_MODE_HALF tiles
	ld hl, vTiles1 tile (START_MENU_HARD_MODE_TILE2 - $80)
	lb bc, BANK(@), START_MENU_HARD_MODE_HALF
	call SafeHDMATransfer
.no_hard_mode
	pop af
	ldh [rSVBK], a
	ld de, FontBattleExtra + ("◀" - $60) tiles
	ld hl, vTiles1 tile (START_MENU_LEFT_ARROW_TILE - $80)
	lb bc, BANK(FontBattleExtra), 1
	call Get2bppViaHDMA
	ld de, Font + ("<se>" - $80) * LEN_1BPP_TILE
	ld hl, vTiles1 tile (START_MENU_SELECT_TILE - $80)
	lb bc, BANK(Font), 3
	jmp Get1bppViaHDMA

.VersionString:
	db "ver. {GAME_VERSION}@"

.HardModeString:
	db "Hard Mode@"

_LoadStandardFontKeepVersion::
; The standard font, except the slots the start menu draws its own tiles in
; (its labels, the Dex Tracker box), so they survive the menu's font reload.
	assert START_MENU_KEPT_TILE == $c0 ; the slots right after the frame's
	ld de, Font
	ld hl, vTiles1
	lb bc, BANK(Font), 32 ; "A" to "]"
	call Get1bppViaHDMA
	ld de, Font + 32 * LEN_1BPP_TILE
	ld hl, vTiles1 tile $20
	lb bc, BANK(Font), 26 ; "a" to "z" (skip "┌" to "┘")
	call Get1bppViaHDMA
	ld de, Font + (START_MENU_KEPT_TILE - $80 + START_MENU_KEPT_TILES) * LEN_1BPP_TILE
	ld hl, vTiles1 tile (START_MENU_KEPT_TILE - $80 + START_MENU_KEPT_TILES)
	lb bc, BANK(Font), START_MENU_KEPT2_TILE - START_MENU_KEPT_TILE - START_MENU_KEPT_TILES ; "'t" to "▲"
	call Get1bppViaHDMA
	ld de, Font + (START_MENU_KEPT2_TILE - $80 + START_MENU_KEPT2_TILES) * LEN_1BPP_TILE
	ld hl, vTiles1 tile (START_MENU_KEPT2_TILE - $80 + START_MENU_KEPT2_TILES)
	lb bc, BANK(Font), $e0 - START_MENU_KEPT2_TILE - START_MENU_KEPT2_TILES ; to "←"
	call Get1bppViaHDMA
	ld de, Font + 96 * LEN_1BPP_TILE
	ld hl, vTiles1 tile $60
	lb bc, BANK(Font), 32 ; "'" to "9"
	jmp Get1bppViaHDMA

_LoadFontsExtra::
	jr LoadFrame

_LoadFontsBattleExtra::
	ld de, FontBattleExtra
	ld hl, vTiles2 tile $60
	lb bc, BANK(FontBattleExtra), 25
	call Get2bppViaHDMA
	; fallthrough

LoadFrame:
	ld a, [wTextboxFrame]
	maskbits NUM_FRAMES
	ld bc, TEXTBOX_FRAME_TILES * LEN_1BPP_TILE
	ld hl, Frames
	rst AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles0 tile "┌" ; $ba
	lb bc, BANK(Frames), TEXTBOX_FRAME_TILES ; "┌" to "┘"
	call Get1bppViaHDMA
	ld hl, vTiles2 tile " " ; $7f
	ld de, TextboxSpaceGFX
	lb bc, BANK(TextboxSpaceGFX), 1
	jmp Get1bppViaHDMA

LoadBattleFontsHPBar:
	ld de, FontBattleExtra
	ld hl, vTiles2 tile $60
	lb bc, BANK(FontBattleExtra), 12
	call Get2bppViaHDMA
	ld hl, vTiles2 tile $70
	ld de, FontBattleExtra + 16 tiles ; "<DO>"
	lb bc, BANK(FontBattleExtra), 3 ; "<DO>" to "『"
	call Get2bppViaHDMA
	call LoadFrame

LoadHPBar:
	call LoadBattleGenderIcons
	call LoadBattleShinyIcon
	call LoadLv100GFX
	ld de, EnemyHPBarBorderGFX
	ld hl, vTiles2 tile $6c
	lb bc, BANK(EnemyHPBarBorderGFX), 4
	call Get1bppViaHDMA
	ld de, HPExpBarBorderGFX
	ld hl, vTiles2 tile $73
	lb bc, BANK(HPExpBarBorderGFX), 6
	call Get1bppViaHDMA
	ld de, ExpBarGFX
	ld hl, vTiles2 tile $55
	lb bc, BANK(ExpBarGFX), 11
	jmp Get2bppViaHDMA

LoadStatsScreenShinyIcon::
; The page tiles' shiny star ("⁂") in color 1 instead
; (the naming screen).
	ld de, ShinyIconsGFX + SHINY_ICON_COLOR1 tiles
	ld hl, vTiles2 tile "⁂"
	lb bc, BANK(ShinyIconsGFX), 1
	jmp Get2bppViaHDMA

SummaryScreen_LoadFont::
; The summary screen's text tiles (its frame and sprites are
; SummaryScreen_InitTiles'): the battle extra font, level, gender, exp bar,
; shiny star, and the type icons for its sprites in VRAM bank 1.
	call _LoadFontsBattleExtra
	call LoadLv100GFX
	ld de, GenderIconsGFX + 2 tiles ; male, in color 1
	ld hl, vTiles2 tile STATS_GENDER_TILE
	lb bc, BANK(GenderIconsGFX), 1
	call Get2bppViaHDMA
	ld de, GenderIconsGFX + 1 tiles ; female, in color 1
	ld hl, vTiles2 tile (STATS_GENDER_TILE + 1)
	lb bc, BANK(GenderIconsGFX), 1
	call Get2bppViaHDMA
	ld de, ExpBarGFX
	ld hl, vTiles2 tile SUMMARY_TILE_EXP_BAR
	lb bc, BANK(ExpBarGFX), 10
	call Get2bppViaHDMA
	ld de, StatsScreenPageTilesGFX + 15 tiles ; the exp bar's end caps
	ld hl, vTiles2 tile SUMMARY_TILE_EXP_LEFT
	lb bc, BANK(StatsScreenPageTilesGFX), 2
	call Get2bppViaHDMA
	ld de, ShinyIconsGFX + SHINY_ICON_COLOR1 tiles
	ld hl, vTiles2 tile SUMMARY_TILE_SHINY
	lb bc, BANK(ShinyIconsGFX), 1
	call Get2bppViaHDMA
	call .LoadPP
	ld a, 1
	ldh [rVBK], a
	ld de, MoveTypeIconGFX
	ld hl, vTiles0 tile SUMMARY_TILE_TYPE_START
	lb bc, BANK(MoveTypeIconGFX), NUM_TYPE_ICONS * 4
	call Get1bpp
	ld de, SummaryScreenCardBorderGFX
	ld hl, vTiles2 tile SUMMARY_TILE_CARD_START
	lb bc, BANK(SummaryScreenCardBorderGFX), SUMMARY_CARD_TILES
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

.LoadPP:
; "PP" over 3 tiles, as Polished Crystal's: two of the font's "<PP>" P's, the
; first half a tile in. Drawn in wSummaryScreenWindowBuffer, free until the
; first page.
	DEF SUMMARY_PP_DRAW EQUS "wSummaryScreenWindowBuffer"
	ld hl, Font + ("<PP>" - $80) * LEN_1BPP_TILE
	ld de, SUMMARY_PP_DRAW + LEN_1BPP_TILE
	ld bc, LEN_1BPP_TILE
	rst CopyBytes
	ld hl, SUMMARY_PP_DRAW + LEN_1BPP_TILE
	ld c, LEN_1BPP_TILE
.pp_row
	ld a, [hl]
	swap a ; the middle tile: the first P's right half, the second's left
	ld [hl], a
	ld b, a
	push hl
	ld de, -LEN_1BPP_TILE
	add hl, de
	and $0f ; the first P's left half, on the right
	ld [hl], a
	ld de, 2 * LEN_1BPP_TILE
	add hl, de
	ld a, b
	and $f0 ; the second P's right half, on the left
	ld [hl], a
	pop hl
	inc hl
	dec c
	jr nz, .pp_row
	ld de, SUMMARY_PP_DRAW
	ld hl, vTiles2 tile SUMMARY_TILE_PP
	lb bc, BANK(@), 1
	call Get1bpp
	ld de, SUMMARY_PP_DRAW + LEN_1BPP_TILE
	ld hl, vTiles2 tile SUMMARY_TILE_PP_2
	lb bc, BANK(@), 2
	assert SUMMARY_TILE_PP_3 == SUMMARY_TILE_PP_2 + 1
	jmp Get1bpp
	PURGE SUMMARY_PP_DRAW

SummaryScreenCardBorderGFX:
; 5 rounded split-card border tiles (VRAM bank 1, SUMMARY_PAL_SIDE_WINDOW:
; color 0 = pale card fill, color 1 = cyan panel bg, color 3 = black border).
; $70: top-left corner (X_FLIP/Y_FLIP for other corners)
	db $ff, $00, $ff, $00, $ff, $00, $ff, $00
	db $ff, $03, $fc, $04, $fc, $04, $fc, $04
; $71: top edge (Y_FLIP for bottom)
	db $ff, $00, $ff, $00, $ff, $00, $ff, $00
	db $ff, $ff, $00, $00, $00, $00, $00, $00
; $72: left edge (X_FLIP for right)
	rept 8
	db $fc, $04
	endr
; $73: middle split top corners (Y_FLIP for bottom)
	db $ff, $00, $ff, $00, $ff, $00, $ff, $00
	db $ff, $81, $7e, $42, $7e, $42, $7e, $42
; $74: middle split vertical edges
	rept 8
	db $7e, $42
	endr
	assert @ - SummaryScreenCardBorderGFX == SUMMARY_CARD_TILES tiles

LoadStatsScreenPageTilesGFX:
	ld de, StatsScreenPageTilesGFX
	ld hl, vTiles2 tile $31
	lb bc, BANK(StatsScreenPageTilesGFX), 17
	jmp Get2bppViaHDMA

LoadBattleShinyIcon::
; The shiny star ("<⁂>") in color 1: the battle icon palette's orange-yellow.
	ld de, ShinyIconsGFX + SHINY_ICON_COLOR1 tiles
	; fallthrough

LoadShinyIconOverFont:
; Shiny star de over the font's "<⁂>".
	ld hl, vTiles1 tile ("<⁂>" - $80)
	lb bc, BANK(ShinyIconsGFX), 1
	jmp Get2bppViaHDMA

LoadPartyMenuShinyIcon::
; The shiny star in color 2: palette 6's (_CGB_PartyMenuPals).
	ld de, ShinyIconsGFX + SHINY_ICON_COLOR2 tiles
	jr LoadShinyIconOverFont

LoadBattleGenderIcons::
; The battle's male and female icons.
	ld hl, vTiles2 tile BATTLE_GENDER_TILE
	ld de, GenderIconsGFX
	lb bc, BANK(GenderIconsGFX), 2
	jmp Get2bppViaHDMA

LoadLv100GFX::
; Condensed 3-tile ":L100" graphic in vTiles1 ($dc-$de), used by battle HUDs,
; the party menu, and the stats screen.
	ld de, BattleLv100GFX
	ld hl, vTiles1 tile (BATTLE_LV100_TILE - $80)
	lb bc, BANK(BattleLv100GFX), 3
	jmp Get1bppViaHDMA
