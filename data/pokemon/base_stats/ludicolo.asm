	base_species LUDICOLO ; 76

	db  80,  70,  70,  70,  90, 100 ; 480 BST
	evs 0, 0, 0, 0, 0, 3
	;   hp  atk  def  spd  sat  sdf

	db WATER, GRASS ; type
	db 45 ; catch rate
	db 181 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 16 ; step cycles to hatch
	INCBIN "gfx/pokemon/ludicolo/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_1, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, BLIZZARD, HYPER_BEAM, ICY_WIND, PROTECT, RAIN_DANCE, GIGA_DRAIN, SOLARBEAM, RETURN, ICE_PUNCH, SWAGGER, SLEEP_TALK, THUNDERPUNCH, REST, ATTRACT, FIRE_PUNCH, SURF, ICE_BEAM, DRAIN_PUNCH, FOCUS_BLAST, KNOCK_OFF, SCALD, SWORDS_DANCE
	; end
