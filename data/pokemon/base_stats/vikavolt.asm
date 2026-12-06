	base_species VIKAVOLT ; 151

	;   hp  atk  def  spd  sat  sdf ; 500 BST
	db  77,  70,  90,  43, 145,  75
	evs 0, 0, 1, 0, 2, 0

	db BUG, ELECTRIC ; type
	db 45 ; catch rate
	db 225 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/vikavolt/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm
	; end
