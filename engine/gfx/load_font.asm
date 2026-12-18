INCLUDE "gfx/font.asm"

_LoadStandardFont::
	call _LoadStandardFontKeepVersion
	; fallthrough

_LoadStandardFontKeptSlots::
; The font slots the start menu borrows ("<half>" to "<quarter>").
	ld de, Font + (START_MENU_KEPT_TILE - $80) * LEN_1BPP_TILE
	ld hl, vTiles1 tile (START_MENU_KEPT_TILE - $80)
	lb bc, BANK(Font), START_MENU_KEPT_TILES
	jmp Get1bppViaHDMA

_LoadStandardFontKeepVersion::
; The standard font, except the slots the start menu draws its own tiles in
; (its version label, the Dex Tracker box), so they survive the menu's font
; reload.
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
	lb bc, BANK(Font), $e0 - START_MENU_KEPT_TILE - START_MENU_KEPT_TILES ; to "←"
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
	call AddNTimes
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

StatsScreen_LoadFont:
	call _LoadFontsBattleExtra
	call LoadLv100GFX
	; the gender icons, both in color 1 (male, then female)
	ld de, GenderIconsGFX + 2 tiles
	ld hl, vTiles2 tile STATS_GENDER_TILE
	lb bc, BANK(GenderIconsGFX), 1
	call Get2bppViaHDMA
	ld de, GenderIconsGFX + 1 tiles
	ld hl, vTiles2 tile (STATS_GENDER_TILE + 1)
	lb bc, BANK(GenderIconsGFX), 1
	call Get2bppViaHDMA
	ld de, EnemyHPBarBorderGFX
	ld hl, vTiles2 tile $6c
	lb bc, BANK(EnemyHPBarBorderGFX), 4
	call Get1bppViaHDMA
	ld de, HPExpBarBorderGFX
	ld hl, vTiles2 tile $78
	lb bc, BANK(HPExpBarBorderGFX), 1
	call Get1bppViaHDMA
	ld de, HPExpBarBorderGFX + 3 * LEN_1BPP_TILE
	ld hl, vTiles2 tile $76
	lb bc, BANK(HPExpBarBorderGFX), 2
	call Get1bppViaHDMA
	ld de, ExpBarGFX
	ld hl, vTiles2 tile $55
	lb bc, BANK(ExpBarGFX), 10
	call Get2bppViaHDMA
	call LoadStatsScreenPageTilesGFX
	; fallthrough

LoadStatsScreenShinyIcon::
; The page tiles' shiny star ("⁂") in color 1 instead
; (_CGB_StatsScreenHPPals, the naming screen).
	ld de, ShinyIconsGFX + SHINY_ICON_COLOR1 tiles
	ld hl, vTiles2 tile "⁂"
	lb bc, BANK(ShinyIconsGFX), 1
	jmp Get2bppViaHDMA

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
