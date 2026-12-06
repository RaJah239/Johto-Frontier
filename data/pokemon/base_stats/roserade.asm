	base_species ROSERADE ; 119

	;   hp  atk  def  spd  sat  sdf ; 515 BST
	db  60,  70,  65,  90, 125, 105
	evs 0, 0, 0, 0, 2, 1

	db GRASS, POISON ; type
	db 75 ; catch rate
	db 232 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/roserade/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_FAIRY, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm
	; end
