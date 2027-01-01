; Each mod's icon: its graphics (gfx/mod_icons.asm) and the two colours it is
; drawn in (colours 1 and 2; 0 is white and 3 black), as in
; gfx/items/items.pal. Entries correspond to MOD_* constants.

MACRO mod_icon
; icon graphics, colour 1 (red, green, blue), colour 2 (red, green, blue)
	dba \1
	RGB \2, \3, \4
	RGB \5, \6, \7
ENDM

ModIcons:
	table_width MOD_ICON_ENTRY_LENGTH
	mod_icon HealerCharmModIcon, 20, 25, 23,  16, 12, 21 ; MOD_HEALER_CHARM
	mod_icon ShinyCharmModIcon,  30, 26, 08,  26, 06, 10 ; MOD_SHINY_CHARM
	mod_icon DexTrackerModIcon,  14, 28, 16,  04, 14, 08 ; MOD_DEX_TRACKER
	mod_icon AmbrosiaModIcon,    31, 26, 10,  26, 16, 02 ; MOD_AMBROSIA
	mod_icon NomadSigilModIcon,  28, 20, 08,  14, 08, 24 ; MOD_NOMAD_SIGIL
	mod_icon SmokeBallModIcon,   24, 18, 26,  18, 12, 20 ; MOD_SMOKE_BALL
	mod_icon PowerBeltModIcon,   31, 18, 06,  22, 06, 06 ; MOD_POWER_BELT
	mod_icon AnglerProModIcon,   14, 24, 30,  28, 06, 06 ; MOD_ANGLER_PRO
	mod_icon PickupLootModIcon,  30, 24, 10,  20, 12, 04 ; MOD_PICKUP_LOOT
	mod_icon DexLockModIcon,     28, 24, 14,  26, 06, 08 ; MOD_DEX_LOCK
	mod_icon TreeShakerModIcon,  12, 26, 08,  20, 12, 04 ; MOD_TREE_SHAKER
	mod_icon RockBreakerModIcon, 22, 20, 16,  12, 10, 08 ; MOD_ROCK_BREAKER
	mod_icon AmuletCoinModIcon,  31, 30, 06,  30, 22, 06 ; MOD_AMULET_COIN
	mod_icon FrenzyMuskModIcon,  31, 20, 08,  24, 04, 08 ; MOD_FRENZY_MUSK
	assert_table_length NUM_MODS
