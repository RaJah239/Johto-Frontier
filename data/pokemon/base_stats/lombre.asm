	base_species LOMBRE ; 73

	db  60,  50,  50,  50,  60,  70 ; 340 BST
	evs 0, 0, 0, 0, 0, 2
	;   hp  atk  def  spd  sat  sdf

	db WATER, GRASS ; type
	db 120 ; catch rate
	db 141 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 16 ; step cycles to hatch
	INCBIN "gfx/pokemon/lombre/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_1, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, BLIZZARD, ICY_WIND, PROTECT, RAIN_DANCE, GIGA_DRAIN, SOLARBEAM, RETURN, ICE_PUNCH, SWAGGER, SLEEP_TALK, THUNDERPUNCH, REST, ATTRACT, FIRE_PUNCH, SURF, ICE_BEAM, DRAIN_PUNCH, KNOCK_OFF, SCALD, SWORDS_DANCE
	; end
