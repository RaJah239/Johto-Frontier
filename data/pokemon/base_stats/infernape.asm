	base_species INFERNAPE ; 295

	db  76, 104,  71, 108, 104,  71 ; 534 BST
	evs 0, 1, 0, 1, 1, 0
	;   hp  atk  def  spd  sat  sdf

	db FIRE, FIGHTING ; type
	db 45 ; catch rate
	db 209 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/infernape/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_HUMANSHAPE ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, HYPER_BEAM, PROTECT, SOLARBEAM, EARTHQUAKE, RETURN, SWAGGER, SLEEP_TALK, FIRE_BLAST, SWIFT, THUNDERPUNCH, REST, ATTRACT, FIRE_PUNCH, FLAMETHROWER, CALM_MIND, FOCUS_BLAST, NASTY_PLOT, ROCK_SLIDE, SWORDS_DANCE, WILL_O_WISP
	; end
