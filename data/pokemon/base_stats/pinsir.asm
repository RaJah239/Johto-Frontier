	base_species PINSIR ; 174

	db  65, 125, 100,  85,  55,  70 ; 500 BST
	evs 0, 2, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db BUG, BUG ; type
	db 45 ; catch rate
	db 200 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 2 ; step cycles to hatch
	INCBIN "gfx/pokemon/pinsir/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, HYPER_BEAM, PROTECT, ROCK_TOMB, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, BULLDOZE, X_SCISSOR, FOCUS_BLAST, ROCK_TOMB, GIGA_IMPACT, FALSE_SWIPE, SUNNY_DAY
	; end
