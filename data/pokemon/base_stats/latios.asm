	base_species LATIOS ; 378

	db  80,  90,  80, 110, 130, 110 ; 600 BST
	evs 0,  0,  0,  0,  3,  0
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, PSYCHIC_TYPE ; type
	db 3 ; catch rate
	db 211 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F0 ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/latios/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, HYPER_BEAM, RAIN_DANCE, SOLARBEAM, THUNDER, EARTHQUAKE, SANDSTORM, STEEL_WING, LIGHT_SCREEN, REFLECT, SURF, THUNDERBOLT, ICE_BEAM
	; end
