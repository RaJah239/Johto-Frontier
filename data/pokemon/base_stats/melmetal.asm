	base_species MELMETAL ; 238

	;   hp  atk  def  spd  sat  sdf ; 600 BST
	db 135, 143, 143,  34,  80,  65
	evs 0, 2, 1, 0, 0, 0

	db STEEL, STEEL ; type
	db 3 ; catch rate
	db 255 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/melmetal/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm
	; end
