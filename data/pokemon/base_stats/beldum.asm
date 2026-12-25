	base_species BELDUM ; 354

	db  40,  55,  80,  30,  35,  60 ; 300 BST
	evs 0,  0,  1,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db STEEL, PSYCHIC_TYPE ; type
	db 3 ; catch rate
	db 103 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/beldum/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, RAIN_DANCE, EARTHQUAKE, SHADOW_BALL, SANDSTORM, ROCK_TOMB, LIGHT_SCREEN, ROCK_SLIDE
	; end
