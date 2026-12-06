	base_species DUSKNOIR ; 154

	;   hp  atk  def  spd  sat  sdf ; 525 BST
	db  45, 100, 135,  45,  65, 135
	evs 0, 0, 2, 0, 0, 1

	db GHOST, GHOST ; type
	db 45 ; catch rate
	db 255 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/dusknoir/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm
	; end
