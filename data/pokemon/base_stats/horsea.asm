	base_species HORSEA ; 210

	db  30,  40,  70,  60,  70,  25 ; 295 BST
	evs  0,   0,   0,   0,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 225 ; catch rate
	db 83 ; base exp
	db NO_ITEM, DRAGON_SCALE ; items
	db GENDER_F50 ; gender ratio
	db 2 ; step cycles to hatch
	INCBIN "gfx/pokemon/horsea/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_1, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, BLIZZARD, ICY_WIND, PROTECT, SCALD, RETURN, SWAGGER, SLEEP_TALK, SWIFT, REST, ATTRACT, SNOW, SURF, ICE_BEAM, SIGNAL_BEAM, RAIN_DANCE
	; end
