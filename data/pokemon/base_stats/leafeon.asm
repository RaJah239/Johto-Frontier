	base_species LEAFEON ; 016

	;   hp  atk  def  spd  sat  sdf ; 525 BST
	db  65, 110, 130,  95,  60,  65
	evs 0, 1, 2, 0, 0, 0

	db GRASS, GRASS ; type
	db 45 ; catch rate
	db 184 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 35 ; step cycles to hatch
	INCBIN "gfx/pokemon/leafeon/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
