	base_species DHELMISE ; 166

	;   hp  atk  def  spd  sat  sdf ; 517 BST
	db  70, 131, 100,  40,  86,  90
	evs 0, 2, 1, 0, 0, 0

	db GHOST, GRASS ; type
	db 25 ; catch rate
	db 181 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/dhelmise/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm
	; end
