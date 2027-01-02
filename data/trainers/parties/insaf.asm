SECTION "Insaf Parties", ROMX

InsafGroup:
	; Insaf (1)
	db "Insaf@", TRAINERTYPE_NICKNAME | TRAINERTYPE_DVS | TRAINERTYPE_ITEM_MOVES | TRAINERTYPE_SHINY
	trmon 50, FERALIGATR
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Feraligatr@"		; Nickname
		db $FF, $FF ; dvs - atk|def dv, spd|spc dv
		db FOCUS_SASH	; ITEM/ NO_ITEM is a thing
		dw FURY_DRIVE, WATERFALL, ROCK_SLIDE, EARTHQUAKE ; Moveset - NO_MOVE is a thing
	trmon 50, TAUROS
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Tauros@"		; Nickname
		db $FF, $FF		; DVs - atk|def dv, spd|spc dv
		db GOLD_BERRY	; ITEM/ NO_ITEM is a thing
		dw THRASH, EARTHQUAKE, IRON_HEAD, EXTREMESPEED ; Moveset - NO_MOVE is a thing
	trmon 50, ZAPDOS
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Zapdos@"		; Nickname
		db $FF, $FF		; DVs - atk|def dv, spd|spc dv
		db LEFTOVERS	; ITEM/ NO_ITEM is a thing
		dw THUNDERBOLT, SKY_ATTACK, ROOST, TOXIC ; Moveset - NO_MOVE is a thing
	trmon 50, ENTEI
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Entei@"		; Nickname
		db $FF, $FF		; DVs - atk|def dv, spd|spc dv
		db LIFE_ORB	; ITEM/ NO_ITEM is a thing
		dw EARTHQUAKE, ROCK_SLIDE, FLARE_BLITZ, EXTREMESPEED ; Moveset - NO_MOVE is a thing
	trmon 50, CELEBI
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Celebi@"		; Nickname
		db $FF, $FF		; DVs - atk|def dv, spd|spc dv
		db LEFTOVERS	; ITEM/ NO_ITEM is a thing
		dw RECOVER, LEECH_SEED, CALM_MIND, GIGA_DRAIN ; Moveset - NO_MOVE is a thing
	trmon 50, MEW
		db SHINY_MASK, RANDOM_NATURE ; traits: shiny, random Hidden Power, random nature
		db "Mew@"		; Nickname
		db $FF, $FF		; DVs - atk|def dv, spd|spc dv
		db LEFTOVERS	; ITEM/ NO_ITEM is a thing
		dw BULK_UP, ZEN_HEADBUTT, RECOVER, DRAIN_PUNCH ; Moveset - NO_MOVE is a thing
	db -1 ; end
