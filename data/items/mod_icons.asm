; Each mod's icon: an item's icon (data/items/icon_pointers.asm) and the two
; colours it is drawn in (colours 1 and 2; 0 is white and 3 black), as in
; gfx/items/items.pal. Entries correspond to MOD_* constants.

MACRO mod_icon
; item whose icon it uses, colour 1 (red, green, blue), colour 2 (red, green, blue)
	db \1
	RGB \2, \3, \4
	RGB \5, \6, \7
ENDM

ModIcons:
	table_width MOD_ICON_ENTRY_LENGTH
	mod_icon POTION, 20, 25, 23,  16, 12, 21 ; MOD_HEALER_CHARM
	mod_icon ITEM_88, 30, 26, 08,  26, 06, 10 ; MOD_SHINY_CHARM: the old Shiny Charm item's icon
	assert_table_length NUM_MODS
