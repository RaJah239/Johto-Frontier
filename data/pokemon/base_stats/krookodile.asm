	base_species KROOKODILE ; 80

	db  95, 117,  70,  92,  65,  70 ; 509 BST
	evs 0, 3, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db GROUND, DARK ; type
	db 45 ; catch rate
	db 234 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/krookodile/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, HYPER_BEAM, PROTECT, EARTHQUAKE, RETURN, SWAGGER, SLEEP_TALK, SLUDGE_BOMB, SANDSTORM, REST, ATTRACT, DARK_PULSE, FOCUS_BLAST, KNOCK_OFF, ROCK_SLIDE
	; end
