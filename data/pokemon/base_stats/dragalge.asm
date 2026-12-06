	base_species DRAGALGE ; 167

	;   hp  atk  def  spd  sat  sdf ; 494 BST
	db  65,  75,  90,  44,  97, 123
	evs 0, 0, 0, 0, 1, 2

	db POISON, DRAGON ; type
	db 55 ; catch rate
	db 173 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/dragalge/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_1, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm
	; end
