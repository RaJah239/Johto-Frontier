	base_species POLIWHIRL ; 053

	;   hp  atk  def  spd  sat  sdf ; 385 BST
	db  65,  65,  65,  90,  50,  50
	evs 1, 0, 0, 2, 0, 0

	db WATER, WATER ; type
	db 120 ; catch rate
	db 135 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/poliwhirl/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_1, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm
	; end
