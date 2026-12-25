	base_species GROUDON ; 360

	db 100, 150, 140,  90, 100,  90 ; 670 BST
	evs 0,  3,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db GROUND, GROUND ; type
	db 3 ; catch rate
	db 218 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/groudon/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm HYPER_BEAM, THUNDER, SANDSTORM, FIRE_FANG, ROCK_TOMB, ROCK_SLIDE, FLAMETHROWER, THUNDERBOLT
	; end
