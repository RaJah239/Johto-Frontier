	base_species MASQUERAIN ; 105

	db  70,  60,  62,  60,  80,  82 ; 414 BST
	evs 0, 0, 0, 0, 1, 1
	;   hp  atk  def  spd  sat  sdf

	db BUG, FLYING ; type
	db 75 ; catch rate
	db 128 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 16 ; step cycles to hatch
	INCBIN "gfx/pokemon/masquerain/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_1, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, BLIZZARD, HYPER_BEAM, ICY_WIND, PROTECT, RAIN_DANCE, GIGA_DRAIN, SOLARBEAM, RETURN, SHADOW_BALL, SWAGGER, SLEEP_TALK, SWIFT, REST, ATTRACT, ICE_BEAM, ROOST, SCALD, SIGNAL_BEAM
	; end
