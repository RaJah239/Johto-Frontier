	base_species HYDRAPPLE ; 114

	;   hp  atk  def  spd  sat  sdf ; 540 BST
	db 106,  80, 110,  44, 120,  80
	evs 0, 0, 1, 0, 2, 0

	db GRASS, DRAGON ; type
	db 45 ; catch rate
	db 255 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/hydrapple/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_DRAGON, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm
	; end
