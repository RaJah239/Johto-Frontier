	base_species SWAMPERT ; 176

	;   hp  atk  def  spd  sat  sdf ; 535 BST
	db 100, 110,  90,  60,  85,  90
	evs 1, 2, 0, 0, 0, 0

	db WATER, GROUND ; type
	db 45 ; catch rate
	db 241 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/swampert/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm
	; end
