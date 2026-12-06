	base_species IVYSAUR ; 132

	;   hp  atk  def  spd  sat  sdf ; 405 BST
	db  60,  62,  63,  60,  80,  80
	evs 0, 0, 0, 0, 2, 1

	db GRASS, POISON ; type
	db 45 ; catch rate
	db 142 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/ivysaur/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm
	; end
