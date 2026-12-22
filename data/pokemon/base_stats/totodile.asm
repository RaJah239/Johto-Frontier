	base_species TOTODILE ; 4

	db  50,  65,  64,  43,  44,  48 ; 314 BST
	evs  0,   1,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 45 ; catch rate
	db 66 ; base exp
	db NO_ITEM, BERRY ; items
	db GENDER_F12_5 ; gender ratio
	db 2 ; step cycles to hatch
	INCBIN "gfx/pokemon/totodile/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, BLIZZARD, ICY_WIND, PROTECT, SCALD, ROCK_TOMB, RETURN, ICE_PUNCH, SWAGGER, SLEEP_TALK, REST, ATTRACT, SNOW, SURF, ICE_BEAM, RAIN_DANCE
	; end
