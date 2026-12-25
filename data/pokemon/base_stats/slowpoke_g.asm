	base_species SLOWPOKE_G ; 129

	db  90,  65,  65,  15,  40,  40 ; 315 BST
	evs 1, 0, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, PSYCHIC_TYPE ; type
	db 190 ; catch rate
	db 99 ; base exp
	db NO_ITEM, KINGS_ROCK ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/slowpoke_g/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MONSTER, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm TOXIC, HIDDEN_POWER, SUNNY_DAY, ICE_BEAM, BLIZZARD, LIGHT_SCREEN, PROTECT, RAIN_DANCE, BULLDOZE, EARTHQUAKE, RETURN, PSYCHIC_M, SHADOW_BALL, FLAMETHROWER, FIRE_BLAST, SUBSTITUTE, REST, ATTRACT, SURF, CALM_MIND, THUNDER_WAVE, SLEEP_TALK, ICY_WIND
	; end
