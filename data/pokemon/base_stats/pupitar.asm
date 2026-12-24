	base_species PUPITAR ; 286

	db  70,  84,  70,  51,  65,  70 ; 410 BST
	evs  0,   2,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ROCK, GROUND ; type
	db 45 ; catch rate
	db 144 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 4 ; step cycles to hatch
	INCBIN "gfx/pokemon/pupitar/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_MONSTER, EGG_MONSTER ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, HYPER_BEAM, PROTECT, ROCK_TOMB, EARTHQUAKE, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, BULLDOZE, DARK_PULSE, GIGA_IMPACT, SUNNY_DAY, RAIN_DANCE, SANDSTORM
	; end
