	base_species LOTAD ; 70

	db  40,  30,  30,  30,  40,  50 ; 220 BST
	evs 0, 0, 0, 0, 0, 1
	;   hp  atk  def  spd  sat  sdf

	db WATER, GRASS ; type
	db 255 ; catch rate
	db 74 ; base exp
	db NO_ITEM, LEAF_STONE ; items
	db GENDER_F50 ; gender ratio
	db 16 ; step cycles to hatch
	INCBIN "gfx/pokemon/lotad/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_PLANT, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, BLIZZARD, ICY_WIND, PROTECT, RAIN_DANCE, GIGA_DRAIN, SOLARBEAM, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, SURF, ICE_BEAM, SCALD, SWORDS_DANCE
	; end
