	base_species GROVYLE ; 180

	;   hp  atk  def  spd  sat  sdf ; 405 BST
	db  50,  65,  45,  95,  85,  65
	evs 0, 0, 0, 2, 1, 0

	db GRASS, GRASS ; type
	db 45 ; catch rate
	db 142 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/grovyle/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm
	; end
