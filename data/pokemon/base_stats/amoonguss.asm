	base_species AMOONGUSS ; 101

	;   hp  atk  def  spd  sat  sdf ; 464 BST
	db 114,  85,  70,  30,  85,  80
	evs 2, 1, 0, 0, 0, 0

	db GRASS, POISON ; type
	db 75 ; catch rate
	db 162 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/amoonguss/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_PLANT, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm
	; end
