	base_species PRIMARINA ; 211

	;   hp  atk  def  spd  sat  sdf ; 530 BST
	db  80,  74,  74,  60, 126, 116
	evs 0, 0, 0, 0, 2, 1

	db WATER, FAIRY ; type
	db 45 ; catch rate
	db 239 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/primarina/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_1, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
