	base_species EMPOLEON ; 300

	db  84,  86,  88,  60, 111, 101 ; 530 BST
	evs 0, 0, 0, 0, 3, 0
	;   hp  atk  def  spd  sat  sdf

	db WATER, STEEL ; type
	db 45 ; catch rate
	db 210 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/empoleon/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_1, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, BLIZZARD, HYPER_BEAM, ICY_WIND, PROTECT, RAIN_DANCE, EARTHQUAKE, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, STEEL_WING, SURF, ICE_BEAM, KNOCK_OFF, ROCK_SLIDE, SCALD, SIGNAL_BEAM, SWORDS_DANCE
	; end
