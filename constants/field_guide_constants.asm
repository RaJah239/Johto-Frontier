; The Field Guide (engine/pokedex/field_guide.asm): its tabs, the ways wild
; Pokemon are met
	const_def
	const GUIDE_GRASS ; grass, caves and the like (all times of day)
	const GUIDE_SURF
	const GUIDE_FISH  ; all three rods
	const GUIDE_TREE  ; Headbutt
	const GUIDE_ROCK  ; Rock Smash
DEF NUM_GUIDE_METHODS EQU const_value

DEF GUIDE_CELLS EQU 15 ; species per method (the grid's 5 x 3)
DEF GUIDE_LCD_FIRST_LINE EQU 32 ; 8 lines above its top row of minis (LCDDexGrid)
