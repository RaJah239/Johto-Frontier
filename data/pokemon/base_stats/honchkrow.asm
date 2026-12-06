	base_species HONCHKROW ; 174

	;   hp  atk  def  spd  sat  sdf ; 505 BST
	db 100, 125,  52,  71, 105,  52
	evs 0, 2, 0, 0, 1, 0

	db DARK, FLYING ; type
	db 30 ; catch rate
	db 177 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/honchkrow/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_FLYING, EGG_FLYING ; egg groups

	; tm/hm learnset
	tmhm
	; end
