	base_species VOLCANION ; 236

	;   hp  atk  def  spd  sat  sdf ; 600 BST
	db  80, 110, 120,  70, 130,  90
	evs 0, 0, 1, 0, 2, 0

	db FIRE, WATER ; type
	db 3 ; catch rate
	db 255 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/volcanion/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm
	; end
