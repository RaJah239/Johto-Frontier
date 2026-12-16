DEF TILE_WIDTH EQU 8 ; pixels
DEF LEN_1BPP_TILE EQU 1 * TILE_WIDTH ; bytes
DEF LEN_2BPP_TILE EQU 2 * TILE_WIDTH ; bytes

DEF NUM_PAL_COLORS EQU 4
DEF PAL_COLOR_SIZE EQU 2
DEF PALETTE_SIZE EQU NUM_PAL_COLORS * PAL_COLOR_SIZE

DEF PALRGB_WHITE EQU palred 31 + palgreen 31 + palblue 31 ; $7fff
; battle background tints, each about as strong as the night one
DEF PALRGB_NIGHT     EQU palred 25 + palgreen 25 + palblue 31
DEF PALRGB_RAIN      EQU palred 23 + palgreen 27 + palblue 31
DEF PALRGB_SUN       EQU palred 31 + palgreen 28 + palblue 22
DEF PALRGB_SANDSTORM EQU palred 29 + palgreen 26 + palblue 20
DEF PALRGB_SNOW      EQU palred 25 + palgreen 29 + palblue 31

DEF SCREEN_WIDTH  EQU 20 ; tiles
DEF SCREEN_HEIGHT EQU 18 ; tiles
DEF SCREEN_WIDTH_PX  EQU SCREEN_WIDTH  * TILE_WIDTH ; pixels
DEF SCREEN_HEIGHT_PX EQU SCREEN_HEIGHT * TILE_WIDTH ; pixels

DEF BG_MAP_WIDTH  EQU 32 ; tiles
DEF BG_MAP_HEIGHT EQU 32 ; tiles

DEF METATILE_WIDTH EQU 4 ; tiles
DEF SCREEN_META_WIDTH EQU 6 ; metatiles
DEF SCREEN_META_HEIGHT EQU 5 ; metatiles
DEF SURROUNDING_WIDTH  EQU SCREEN_META_WIDTH * METATILE_WIDTH ; tiles
DEF SURROUNDING_HEIGHT EQU SCREEN_META_HEIGHT * METATILE_WIDTH ; tiles
DEF MAP_CONNECTION_PADDING_WIDTH EQU 3 ; metatiles

DEF HP_BAR_LENGTH  EQU 6 ; tiles
DEF EXP_BAR_LENGTH EQU 8 ; tiles
DEF HP_BAR_LENGTH_PX  EQU HP_BAR_LENGTH  * TILE_WIDTH ; pixels
DEF EXP_BAR_LENGTH_PX EQU EXP_BAR_LENGTH * TILE_WIDTH ; pixels

; GetHPPal return values (see home/tilemap.asm)
DEF HP_GREEN  EQU 0
DEF HP_YELLOW EQU 1
DEF HP_RED    EQU 2

; sprite_oam_struct members (see macros/ram.asm)
rsreset
DEF SPRITEOAMSTRUCT_YCOORD     rb ; 0
DEF SPRITEOAMSTRUCT_XCOORD     rb ; 1
DEF SPRITEOAMSTRUCT_TILE_ID    rb ; 2
DEF SPRITEOAMSTRUCT_ATTRIBUTES rb ; 3
DEF SPRITEOAMSTRUCT_LENGTH EQU _RS
DEF NUM_SPRITE_OAM_STRUCTS EQU 40 ; see wShadowOAM

DEF OBJ_SIZE   EQU SPRITEOAMSTRUCT_LENGTH ; bytes per OAM entry
DEF OAM_COUNT  EQU NUM_SPRITE_OAM_STRUCTS
DEF OAM_SIZE   EQU OBJ_SIZE * OAM_COUNT

DEF PAL_SIZE EQU PALETTE_SIZE ; bytes per palette

DEF OAM_YCOORD_HIDDEN EQU 160 ; hides an OAM entry offscreen

DEF SPRITE_GFX_LIST_CAPACITY EQU 32 ; see wUsedSprites

; PokeAnims indexes (see engine/gfx/pic_animation.asm)
	const_def
	const ANIM_MON_SLOW
	const ANIM_MON_NORMAL
	const ANIM_MON_MENU
	const ANIM_MON_TRADE
	const ANIM_MON_EVOLVE
	const ANIM_MON_HATCH
	const ANIM_MON_HOF
	const ANIM_MON_EGG1
	const ANIM_MON_EGG2
	const ANIM_MON_SLOW_NOCRY
	const ANIM_MON_NORMAL_NOCRY
	const ANIM_MON_DEX_PICS
	const ANIM_MON_IDLE
DEF ANIM_MON_IDLE_FINISH_SCENE EQU 5 ; scene index of Finish in PokeAnims .Idle

DEF PACK_FRAME_WIDTH   EQU 5
DEF PACK_FRAME_HEIGHT  EQU 4
DEF PACK_FRAME_TILE_1  EQU $50
DEF PACK_FRAME_TILES_1 EQU 15 ; $50-$5e
DEF PACK_FRAME_TILE_2  EQU $6e ; the other 5 tiles, $6e-$72

DEF BATTLE_GENDER_TILE EQU $7d
DEF STATS_GENDER_TILE  EQU $4e
DEF PC_GENDER_TILE     EQU $41 ; outlined, for the theme-coloured panel
DEF SHINY_ICON_COLOR1 EQU 0 ; ShinyIconsGFX tiles
DEF SHINY_ICON_COLOR2 EQU 1

; grid Pokedex minis (engine/pokedex/pokedex_grid.asm): each row has its own
; OBJ palettes 0-4: the top row's set in VBlank by DexGrid_VBlankHook, the
; others one per HBlank by LCDDexGrid (home/lcd.asm)
DEF DEXGRID_LCD_COLS       EQU 5
DEF DEXGRID_LCD_ROWS       EQU 3
DEF DEXGRID_LCD_CELLS      EQU DEXGRID_LCD_COLS * DEXGRID_LCD_ROWS
DEF DEXGRID_LCD_FIRST_LINE EQU 64 ; 8 lines above the top row of minis (y 72)
DEF DEXGRID_LCD_ROW_H      EQU 24 ; lines between rows of minis
DEF DEXGRID_LCD_SLACK      EQU 4  ; lines a late palette may still be set on
DEF DEXGRID_LCD_IDLE_LINE  EQU 200 ; after the bottom row, until VBlank
