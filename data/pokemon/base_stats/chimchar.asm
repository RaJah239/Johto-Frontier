	base_species CHIMCHAR ; 295

	db  44,  58,  44,  61,  58,  44 ; 309 BST
	evs 0, 0, 0, 1, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db FIRE, FIRE ; type
	db 45 ; catch rate
	db 65 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/chimchar/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_HUMANSHAPE ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, PROTECT, RETURN, SWAGGER, SLEEP_TALK, FIRE_BLAST, SWIFT, THUNDERPUNCH, REST, ATTRACT, FIRE_PUNCH, FLAMETHROWER, NASTY_PLOT, SWORDS_DANCE, WILL_O_WISP
	; end
