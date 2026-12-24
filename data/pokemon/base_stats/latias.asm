	base_species LATIAS ; 339

	db  80,  80,  90, 110, 110, 130 ; 600 BST
	evs 0,  0,  0,  0,  0,  3
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, PSYCHIC_TYPE ; type
	db 3 ; catch rate
	db 211 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F100 ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/latias/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, HYPER_BEAM, ICY_WIND, RAIN_DANCE, SOLARBEAM, THUNDER, EARTHQUAKE, SHADOW_BALL, SANDSTORM, STEEL_WING, SURF, THUNDERBOLT, ICE_BEAM
	; end
