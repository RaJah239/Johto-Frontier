	base_species SLOWBRO_G ; 143

	db  95, 100,  95,  30, 100,  70 ; 490 BST
	evs 0, 2, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db POISON, PSYCHIC_TYPE ; type
	db 75 ; catch rate
	db 164 ; base exp
	db NO_ITEM, KINGS_ROCK ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/slowbro_g/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MONSTER, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm TOXIC, HIDDEN_POWER, SUNNY_DAY, ICE_BEAM, BLIZZARD, HYPER_BEAM, LIGHT_SCREEN, PROTECT, RAIN_DANCE, BULLDOZE, EARTHQUAKE, RETURN, PSYCHIC_M, SHADOW_BALL, SLUDGE_BOMB, SANDSTORM, FLAMETHROWER, FIRE_BLAST, SUBSTITUTE, REST, ATTRACT, SURF, FOCUS_BLAST, CALM_MIND, NASTY_PLOT, THUNDER_WAVE, SLEEP_TALK, ICY_WIND, VENOSHOCK, GIGA_IMPACT, ICE_PUNCH, DRAIN_PUNCH
	; end
