	base_species MAREANIE ; 213

	db  50,  53,  62,  45,  43,  52 ; 305 BST
	evs 0, 0, 1, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db POISON, WATER ; type
	db 190 ; catch rate
	db 61 ; base exp
	db POISON_BARB, POISON_BARB ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/mareanie/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_1, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, ICE_BEAM, BLIZZARD, PROTECT, RAIN_DANCE, RETURN, SLUDGE_BOMB, SUBSTITUTE, REST, ATTRACT, SURF, SLEEP_TALK, ICY_WIND, VENOSHOCK
	; end
