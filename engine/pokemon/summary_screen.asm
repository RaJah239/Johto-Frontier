; Summary screen graphics and palettes (ported from Polished Crystal)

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

; Each page's BG palettes: the lower window, the side window, then its own
SummaryScreenPinkPals:
INCLUDE "gfx/stats/pink_page.pal"
	assert @ - SummaryScreenPinkPals == 3 palettes
SummaryScreenBluePals:
INCLUDE "gfx/stats/blue_page.pal"
	assert @ - SummaryScreenBluePals == 4 palettes
SummaryScreenGreenPals:
INCLUDE "gfx/stats/green_page.pal"
	assert @ - SummaryScreenGreenPals == 2 palettes
SummaryScreenPurplePals:
INCLUDE "gfx/stats/purple_page.pal"
	assert @ - SummaryScreenPurplePals == 2 palettes
SummaryScreenOrangePals:
INCLUDE "gfx/stats/orange_page.pal"
	assert @ - SummaryScreenOrangePals == 2 palettes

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
