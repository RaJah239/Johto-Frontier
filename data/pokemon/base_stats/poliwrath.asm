	base_species POLIWRATH ; 054

	;   hp  atk  def  spd  sat  sdf ; 550 BST
	db 100, 130, 100,  97,  63,  60
	evs 1, 2, 0, 0, 0, 0

	db WATER, FIGHTING ; type
	db 45 ; catch rate
	db 230 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/poliwrath/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_1, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm
	; end
