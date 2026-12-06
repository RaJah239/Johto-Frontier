	base_species SLOWKING ; 097

	;   hp  atk  def  spd  sat  sdf ; 490 BST
	db  95,  75,  80,  30, 100, 110
	evs 0, 0, 0, 0, 1, 2

	db WATER, PSYCHIC_TYPE ; type
	db 70 ; catch rate
	db 172 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/slowking/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MONSTER, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm
	; end
