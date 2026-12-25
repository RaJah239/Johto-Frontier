	base_species KYOGRE ; 397

	db 100, 100,  90,  90, 150, 140 ; 670 BST
	evs 0,  0,  0,  0,  3,  0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 3 ; catch rate
	db 218 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/kyogre/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm HYPER_BEAM, ICY_WIND, EARTHQUAKE, ROCK_TOMB, SURF, THUNDERBOLT
	; end
