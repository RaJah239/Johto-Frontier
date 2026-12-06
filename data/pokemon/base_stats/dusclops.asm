	base_species DUSCLOPS ; 153

	;   hp  atk  def  spd  sat  sdf ; 455 BST
	db  40,  70, 130,  25,  60, 130
	evs 0, 0, 2, 0, 0, 1

	db GHOST, GHOST ; type
	db 90 ; catch rate
	db 159 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/dusclops/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm
	; end
