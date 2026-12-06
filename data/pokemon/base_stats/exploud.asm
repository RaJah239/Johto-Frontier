	base_species EXPLOUD ; 212

	;   hp  atk  def  spd  sat  sdf ; 490 BST
	db 104,  91,  63,  68,  91,  73
	evs 2, 1, 0, 0, 0, 0

	db NORMAL, NORMAL ; type
	db 45 ; catch rate
	db 245 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/exploud/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
