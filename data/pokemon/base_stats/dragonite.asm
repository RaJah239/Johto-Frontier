	base_species DRAGONITE ; 216

	;   hp  atk  def  spd  sat  sdf ; 600 BST
	db  91, 134,  95,  80, 100, 100
	evs 0, 2, 0, 0, 1, 0

	db DRAGON, FLYING ; type
	db 45 ; catch rate
	db 255 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/dragonite/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_WATER_1, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm
	; end
