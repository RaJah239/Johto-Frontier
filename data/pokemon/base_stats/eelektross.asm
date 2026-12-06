	base_species EELEKTROSS ; 157

	;   hp  atk  def  spd  sat  sdf ; 515 BST
	db  85, 115,  80,  50, 105,  80
	evs 0, 2, 0, 0, 1, 0

	db ELECTRIC, ELECTRIC ; type
	db 30 ; catch rate
	db 232 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/eelektross/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm
	; end
