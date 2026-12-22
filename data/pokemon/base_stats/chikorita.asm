	base_species CHIKORITA ; 6

	db  45,  49,  65,  45,  49,  65 ; 318 BST
	evs  0,   0,   0,   0,   0,   1
	;   hp  atk  def  spd  sat  sdf

	db GRASS, GRASS ; type
	db 45 ; catch rate
	db 64 ; base exp
	db NO_ITEM, BERRY ; items
	db GENDER_F12_5 ; gender ratio
	db 2 ; step cycles to hatch
	INCBIN "gfx/pokemon/chikorita/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, GIGA_DRAIN, SOLARBEAM, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, SUNNY_DAY
	; end
