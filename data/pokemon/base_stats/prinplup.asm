	base_species PRINPLUP ; 295

	db  64,  66,  68,  50,  81,  76 ; 405 BST
	evs 0, 0, 0, 0, 2, 0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 45 ; catch rate
	db 143 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/prinplup/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_1, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, BLIZZARD, ICY_WIND, PROTECT, RAIN_DANCE, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, SURF, ICE_BEAM, SCALD, SIGNAL_BEAM
	; end
