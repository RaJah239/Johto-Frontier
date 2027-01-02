; Summary screen (Polished Crystal's): see engine/pokemon/summary_screen.asm

	const_def
	const SUMMARY_PINK_PAGE   ; 0: info, exp
	const SUMMARY_BLUE_PAGE   ; 1: stats, nature
	const SUMMARY_GREEN_PAGE  ; 2: moves, item (in orange)
	const SUMMARY_PURPLE_PAGE ; 3: dex entry, met
DEF NUM_SUMMARY_PAGES EQU const_value

; wStatsScreenFlags while the summary screen is open
DEF SUMMARY_FLAGS_PAGE_MASK EQU %00000111
	assert NUM_SUMMARY_PAGES <= SUMMARY_FLAGS_PAGE_MASK + 1
DEF SUMMARY_FLAGS_SHOW_EVS_F       EQU 3 ; blue page: EVs in place of stats
DEF SUMMARY_FLAGS_PLACE_FRONTPIC_F EQU 4
DEF SUMMARY_FLAGS_FINISH_ANIM_F    EQU 5
DEF SUMMARY_FLAGS_DO_ANIM_F        EQU 6

; window and scroll positions (the right-hand panel is on the window)
DEF SUMMARY_WINDOW_X EQU 7 + 8 * 8
DEF SUMMARY_WINDOW_Y EQU 2 * 8
DEF SUMMARY_TAB_TITLE_Y EQU 16 + 92 ; the bottom panel's title sprites
; green page sprites: move n's type icon at y + n * 20, its arrow at x, y + n * 20
DEF SUMMARY_MOVE_TYPE_Y EQU 41
DEF SUMMARY_MOVE_ARROW_X EQU 58
DEF SUMMARY_MOVE_ARROW_Y EQU 31
DEF SUMMARY_PURPLE_SCROLL EQU 2 * 4 ; lines the purple page scrolls the BG up
; the window buffer row (never shown) holding BG row 18, under the bottom panel
DEF SUMMARY_ROW_18_BUFFER EQU 9

; H-Blank steps in wSummaryScreenInterrupts (line, step) pairs
DEF SUMMARY_LCD_HIDE_WINDOW       EQU 0
DEF SUMMARY_LCD_SHOW_WINDOW       EQU 1
DEF SUMMARY_LCD_SCROLL_BACKGROUND EQU 2

; size of the H-Blank handlers copied to wSummaryScreenLCDCode
DEF SUMMARY_LCD_CODE_SIZE EQU 127

; vTiles0 (gfx/stats/summary_sprites.png, then the caught ball)
DEF SUMMARY_TILE_OAM_START         EQU $3c
DEF SUMMARY_TILE_OAM_PAGE          EQU $3c
DEF SUMMARY_TILE_OAM_SELECTED_PAGE EQU $3d
DEF SUMMARY_TILE_OAM_BALL_TOP_BORDER EQU $3e
DEF SUMMARY_TILE_OAM_A_INFO        EQU $40
DEF SUMMARY_TILE_OAM_TITLES        EQU $44
DEF SUMMARY_TILE_OAM_EXP_TITLE     EQU $44
DEF SUMMARY_TILE_OAM_ABILITY_TITLE EQU $48
DEF SUMMARY_TILE_OAM_ITEM_TITLE    EQU $4c
DEF SUMMARY_TILE_OAM_MOVE_TITLE    EQU $50
DEF SUMMARY_TILE_OAM_B_BACK        EQU $54
DEF SUMMARY_TILE_OAM_EGG_TITLE     EQU $58
DEF SUMMARY_TILE_OAM_ARROW         EQU $5c
DEF SUMMARY_TILE_OAM_SWAP_ARROW    EQU $60
DEF SUMMARY_TILE_OAM_STATS_TITLE   EQU $64
DEF SUMMARY_TILE_OAM_A_EVS         EQU $68
DEF SUMMARY_TILE_OAM_A_NEXT        EQU $6c
DEF SUMMARY_SPRITE_TILES           EQU $70 - SUMMARY_TILE_OAM_START
DEF SUMMARY_TILE_OAM_BALL          EQU $70 ; 2x2 caught ball (LoadSummaryCaughtBall)

; vTiles2 (gfx/stats/summary.png)
DEF SUMMARY_TILE_START                      EQU $31
DEF SUMMARY_TILE_SIDE_WINDOW_TL             EQU $31
DEF SUMMARY_TILE_SIDE_WINDOW_L              EQU $32
DEF SUMMARY_TILE_SIDE_WINDOW_BL             EQU $33
DEF SUMMARY_TILE_SIDE_WINDOW_T              EQU $34
DEF SUMMARY_TILE_SIDE_WINDOW_B              EQU $35
DEF SUMMARY_TILE_BOTTOM_WINDOW_CORNER       EQU $36
DEF SUMMARY_TILE_BOTTOM_WINDOW_INNER_CORNER EQU $37
DEF SUMMARY_TILE_BOTTOM_WINDOW_T            EQU $38
DEF SUMMARY_TILE_BOTTOM_WINDOW_B            EQU SUMMARY_TILE_SIDE_WINDOW_B
DEF SUMMARY_TILE_BALL_SIDE_BORDER           EQU $39
DEF SUMMARY_TILE_TYPE_BG_LEFT               EQU $3a
DEF SUMMARY_TILE_TYPE_BG_MIDDLE             EQU $3b
DEF SUMMARY_TILE_TYPE_BG_RIGHT              EQU $3c
DEF SUMMARY_TILE_HYPER_TRAINING             EQU $3d
DEF SUMMARY_TILE_ARROW                      EQU $3e
DEF SUMMARY_TILE_POKERUS                    EQU $3f
DEF SUMMARY_TILE_POKERUS_CURED              EQU $40
DEF SUMMARY_FRAME_TILES                     EQU $41 - SUMMARY_TILE_START
; in battle, vTiles2 $00-$41 (the enemy's pic and the HUD tiles after it) is
; kept in SRAM meanwhile; the rest is reloaded on the way back
DEF BATTLE_SUMMARY_TILES                    EQU $42
; vTiles2, loaded by SummaryScreen_LoadFont (and the battle extra font, $60+)
DEF SUMMARY_TILE_EXP_LEFT                   EQU $41
DEF SUMMARY_TILE_EXP_RIGHT                  EQU $42
DEF SUMMARY_TILE_SHINY                      EQU $43
DEF SUMMARY_TILE_ITEM                       EQU $44 ; 3x3 (LoadSummaryItemIcon)
DEF SUMMARY_TILE_CATEGORY                   EQU $50 ; 2 (SummaryScreen_LoadCategoryIcon)
DEF SUMMARY_TILE_PP                         EQU $4d ; "PP": its left third
DEF SUMMARY_TILE_PP_2                       EQU $53 ; and the rest (after the Unown letters)
DEF SUMMARY_TILE_PP_3                       EQU $54
; STATS_GENDER_TILE ($4e-$4f): male, female
; purple page: the Core Trait's Unown letters (up to 8), the first 6 at
; SUMMARY_TILE_UNOWN (after the battle extra font, before " "), the rest at
; SUMMARY_TILE_UNOWN_2 (after SUMMARY_TILE_CATEGORY)
DEF SUMMARY_TILE_UNOWN   EQU $79
DEF SUMMARY_UNOWN_TILES_1 EQU 6
DEF SUMMARY_TILE_UNOWN_2 EQU $51
DEF SUMMARY_UNOWN_TILES  EQU 8
assert SUMMARY_TILE_UNOWN + SUMMARY_UNOWN_TILES_1 == " "
assert SUMMARY_TILE_UNOWN_2 + SUMMARY_UNOWN_TILES - SUMMARY_UNOWN_TILES_1 <= SUMMARY_TILE_PP_2
DEF SUMMARY_TILE_EXP_BAR                    EQU $55 ; 10 tiles
; move info: the POW/ACC/EFF badges (3 tiles each), then the contact icon,
; over the exp bar (SummaryScreen_LoadMoveInfoGFX; put back on leaving)
DEF SUMMARY_TILE_BADGES                     EQU SUMMARY_TILE_EXP_BAR
DEF SUMMARY_TILE_CONTACT                    EQU SUMMARY_TILE_BADGES + 9

; VRAM bank 1 vTiles0: the type icons (gfx/battle/types.png) for sprites
DEF SUMMARY_TILE_TYPE_START EQU $04
DEF NUM_TYPE_ICONS          EQU 19
; VRAM bank 1 vTiles2: split-card rounded border tiles (blue page bottom panel)
DEF SUMMARY_TILE_CARD_START   EQU $70
DEF SUMMARY_TILE_CARD_CORNER  EQU $70 ; TL (+ X_FLIP=TR, Y_FLIP=BL, X|Y=BR)
DEF SUMMARY_TILE_CARD_H       EQU $71 ; top (+ Y_FLIP=bottom)
DEF SUMMARY_TILE_CARD_V       EQU $72 ; left (+ X_FLIP=right)
DEF SUMMARY_TILE_CARD_SPLIT_T EQU $73 ; middle top (+ Y_FLIP=bottom)
DEF SUMMARY_TILE_CARD_SPLIT_V EQU $74 ; middle vertical
DEF SUMMARY_CARD_TILES        EQU 5

; bg palettes
DEF SUMMARY_PAL_LOWER_WINDOW  EQU 0
DEF SUMMARY_PAL_POKEMON       EQU 1
DEF SUMMARY_PAL_ITEM          EQU 2
DEF SUMMARY_PAL_SIDE_WINDOW   EQU 3
DEF SUMMARY_PAL_SHINY_POKERUS EQU 4
DEF SUMMARY_PAL_NATURE_UP     EQU 4
DEF SUMMARY_PAL_HP_BAR        EQU 5
DEF SUMMARY_PAL_GENDER_MARKER EQU 6
DEF SUMMARY_PAL_NATURE_DOWN   EQU 7
; move info (the pages that use these palettes load them)
DEF SUMMARY_PAL_BADGES        EQU 4
DEF SUMMARY_PAL_MOVE_ICONS    EQU 5
DEF SUMMARY_PAL_EFF_BADGE     EQU 7 ; (the blue page reloads its own)
DEF SUMMARY_PAL_TRAIT_HEADER  EQU 4 ; purple page: "── Trait ───" divider row
DEF SUMMARY_PAL_ABILITY_SEL   EQU 7 ; purple page: highlighted ability name row
DEF SUMMARY_CONTACT_X         EQU 16
; move info tiles staged for SummaryScreen_SendInVBlank (wSummaryScreenStagedTiles):
; the category's 2, then the badges and contact icon
DEF SUMMARY_STAGED_TILES EQUS "(wScratchTilemap + (SCREEN_HEIGHT + 1) * BG_MAP_WIDTH)"
	const_def
	const SUMMARY_STAGED_CATEGORY_F
	const SUMMARY_STAGED_BADGES_F

; obj palettes (gfx/stats/summary_sprites.pal)
DEF SUMMARY_PAL_A_INFO       EQU 4
DEF SUMMARY_PAL_PURPLE_PAGE  EQU 5
DEF SUMMARY_PAL_TOP_ARROW    EQU 6
DEF SUMMARY_PAL_BOTTOM_ARROW EQU 7
DEF SUMMARY_PAL_OAM_BALL     EQU 7 ; the pink page has no arrows
