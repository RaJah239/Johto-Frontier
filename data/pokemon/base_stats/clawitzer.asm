	base_species CLAWITZER ; 245

	db  71,  73,  88,  59, 120,  89 ; 500 BST
	evs 0, 0, 0, 0, 2, 0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 55 ; catch rate
	db 100 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 16 ; step cycles to hatch
	INCBIN "gfx/pokemon/clawitzer/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_WATER_1, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, HYPER_BEAM, ICY_WIND, PROTECT, RAIN_DANCE, RETURN, SHADOW_BALL, SWAGGER, SLEEP_TALK, SLUDGE_BOMB, REST, ATTRACT, SURF, ICE_BEAM, DARK_PULSE, FOCUS_BLAST, ROCK_SLIDE, SCALD, SWORDS_DANCE
	; end
