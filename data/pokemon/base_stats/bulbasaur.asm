	base_species BULBASAUR ; 172

	db  45,  49,  49,  45,  65,  65 ; 318 BST
	evs  0,   0,   0,   0,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, POISON ; type
	db 45 ; catch rate
	db 64 ; base exp
	db NO_ITEM, BERRY ; items
	db GENDER_F12_5 ; gender ratio
	db 2 ; step cycles to hatch
	INCBIN "gfx/pokemon/bulbasaur/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, GIGA_DRAIN, SOLARBEAM, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, FALSE_SWIPE, SUNNY_DAY
	; end
