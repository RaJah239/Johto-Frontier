; name lengths
DEF NAME_LENGTH               EQU 11
DEF PLAYER_NAME_LENGTH        EQU 8
DEF BOX_NAME_LENGTH           EQU 9
DEF MON_NAME_LENGTH           EQU 11
DEF MOVE_NAME_LENGTH          EQU 13
DEF ITEM_NAME_LENGTH          EQU 13
DEF TRAINER_CLASS_NAME_LENGTH EQU 13
DEF NAME_LENGTH_JAPANESE      EQU 6

; GetName types (see home/names.asm)
	const_def 1
	const MON_NAME              ; 1
	const MOVE_NAME             ; 2
	const DUMMY_NAME            ; 3
	const ITEM_NAME             ; 4
	const PARTY_OT_NAME         ; 5
	const ENEMY_OT_NAME         ; 6
	const TRAINER_NAME          ; 7
	const MOVE_DESC_NAME_BROKEN ; 8

; see home/text.asm
DEF BORDER_WIDTH   EQU 2
DEF TEXTBOX_WIDTH  EQU SCREEN_WIDTH
DEF TEXTBOX_INNERW EQU TEXTBOX_WIDTH - BORDER_WIDTH
DEF TEXTBOX_HEIGHT EQU 6
DEF TEXTBOX_INNERH EQU TEXTBOX_HEIGHT - BORDER_WIDTH
DEF TEXTBOX_X      EQU 0
DEF TEXTBOX_INNERX EQU TEXTBOX_X + 1
DEF TEXTBOX_Y      EQU SCREEN_HEIGHT - TEXTBOX_HEIGHT
DEF TEXTBOX_INNERY EQU TEXTBOX_Y + 2

; see gfx/frames/*.png
DEF TEXTBOX_FRAME_TILES EQU 6

; PrintNum bit flags
	const_def 5
	const PRINTNUM_MONEY_F        ; 5
	const PRINTNUM_LEFTALIGN_F    ; 6
	const PRINTNUM_LEADINGZEROS_F ; 7

; PrintNum arguments (see engine/math/print_num.asm)
DEF PRINTNUM_MONEY        EQU 1 << PRINTNUM_MONEY_F
DEF PRINTNUM_LEFTALIGN    EQU 1 << PRINTNUM_LEFTALIGN_F
DEF PRINTNUM_LEADINGZEROS EQU 1 << PRINTNUM_LEADINGZEROS_F

; character sets (see charmap.asm)
DEF FIRST_REGULAR_TEXT_CHAR EQU $7f
DEF FIRST_HIRAGANA_DAKUTEN_CHAR EQU $20

; gfx/font/unown_font.png
DEF FIRST_UNOWN_CHAR EQU $40

; gfx/font/vwf.png
DEF FIRST_VWF_CHAR    EQU " " ; first printable character
DEF LAST_VWF_CHAR     EQU "9" ; last printable character
DEF FAILSAFE_VWF_CHAR EQU "."

; the start menu's version label: 40 px of VWF text in 5 font slots
; ("<physical>" to "<⁂>"), which its font reload skips
DEF START_MENU_VERSION_TILE  EQU $c6
DEF START_MENU_VERSION_WIDTH EQU 5
; the font slots the start menu draws its own tiles in ("<half>" to
; "'s": the version label, the Dex Tracker box, the SELECT hint and the
; Hard Mode label's first half; "☎" to "<BOLD_S>": its second half)
DEF START_MENU_KEPT_TILE   EQU $c0
DEF START_MENU_KEPT_TILES  EQU 21
DEF START_MENU_KEPT2_TILE  EQU $d9
DEF START_MENU_KEPT2_TILES EQU 3
assert START_MENU_KEPT2_TILE >= START_MENU_KEPT_TILE + START_MENU_KEPT_TILES
assert START_MENU_KEPT2_TILE + START_MENU_KEPT2_TILES <= $e0 ; up to "←"
assert START_MENU_VERSION_TILE >= START_MENU_KEPT_TILE
assert START_MENU_VERSION_TILE + START_MENU_VERSION_WIDTH <= START_MENU_KEPT_TILE + START_MENU_KEPT_TILES
; a copy of "<se><le><ct>" for the start menu's sort hint ("″" to "'l"),
; since the menu draws over the originals
DEF START_MENU_SELECT_TILE EQU $cf
assert START_MENU_SELECT_TILE >= START_MENU_KEPT_TILE
assert START_MENU_SELECT_TILE + 3 <= START_MENU_KEPT_TILE + START_MENU_KEPT_TILES
; the start menu's Hard Mode label: 44 px of VWF text centred in 6 tiles on
; its box's top border, in two runs of 3 slots ("'m" to "'s", "☎" to
; "<BOLD_S>"). They skip "'t" (the save prompts' "can't"), "■" (the warp's
; black fill), "▲" (the carrying hint) and "<COLON>" (the save box's time),
; which show while the menu's glyphs are loaded.
DEF START_MENU_HARD_MODE_TILE  EQU START_MENU_SELECT_TILE + 3
DEF START_MENU_HARD_MODE_TILE2 EQU START_MENU_KEPT2_TILE
DEF START_MENU_HARD_MODE_HALF  EQU 3
assert START_MENU_HARD_MODE_TILE + START_MENU_HARD_MODE_HALF == START_MENU_KEPT_TILE + START_MENU_KEPT_TILES
assert START_MENU_HARD_MODE_HALF == START_MENU_KEPT2_TILES
