	base_species SHELLDER ; 147

	;   hp  atk  def  spd  sat  sdf ; 305 BST
	db  30,  65, 100,  40,  45,  25
	evs 0, 1, 2, 0, 0, 0

	db WATER, WATER ; type
	db 190 ; catch rate
	db 61 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/shellder/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_WATER_3, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm
	; end
