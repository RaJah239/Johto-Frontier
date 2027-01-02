SECTION "Green Parties", ROMX

GreenGroup:
	; GREEN (1)
	db "Green@", TRAINERTYPE_NICKNAME | TRAINERTYPE_DVS | TRAINERTYPE_ITEM_MOVES | TRAINERTYPE_SHINY
	trmon 50, TORTERRA
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Torterra@"		; Nickname
		db $FF, $FF ; dvs - atk|def dv, spd|spc dv
		db LEFTOVERS	; ITEM/ NO_ITEM is a thing
		dw EARTHQUAKE, ROCK_SLIDE, WOOD_BASH, HEALING_LIGHT ; Moveset - NO_MOVE is a thing
	trmon 50, GYARADOS
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Tauros@"		; Nickname
		db $FF, $FF		; DVs - atk|def dv, spd|spc dv
		db FOCUS_SASH	; ITEM/ NO_ITEM is a thing
		dw DRAGON_DANCE, EARTHQUAKE, DIVE_BOMB, WATERFALL ; Moveset - NO_MOVE is a thing
	trmon 50, ARTICUNO
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Articuno@"		; Nickname
		db $FF, $FF		; DVs - atk|def dv, spd|spc dv
		db LEFTOVERS	; ITEM/ NO_ITEM is a thing
		dw ICE_BEAM, SKY_ATTACK, ROOST, TOXIC ; Moveset - NO_MOVE is a thing
	trmon 50, BRONZONG
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Celebi@"		; Nickname
		db $FF, $FF		; DVs - atk|def dv, spd|spc dv
		db TRICK_STICK	; ITEM/ NO_ITEM is a thing
		dw TRICK_ROOM, ZEN_HEADBUTT, IRON_BASH, EARTHQUAKE ; Moveset - NO_MOVE is a thing
	trmon 50, MEW
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Mew@"		; Nickname
		db $FF, $FF		; DVs - atk|def dv, spd|spc dv
		db LEFTOVERS	; ITEM/ NO_ITEM is a thing
		dw BULK_UP, ZEN_HEADBUTT, RECOVER, DRAIN_PUNCH ; Moveset - NO_MOVE is a thing
	db -1 ; end
