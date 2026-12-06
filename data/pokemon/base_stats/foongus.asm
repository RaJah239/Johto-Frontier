	base_species FOONGUS ; 100

	;   hp  atk  def  spd  sat  sdf ; 294 BST
	db  69,  55,  45,  15,  55,  55
	evs 2, 1, 0, 0, 0, 0

	db GRASS, POISON ; type
	db 190 ; catch rate
	db 59 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/foongus/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_PLANT, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm
	; end
