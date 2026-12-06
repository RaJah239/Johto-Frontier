	base_species SCEPTILE ; 181

	;   hp  atk  def  spd  sat  sdf ; 530 BST
	db  70,  85,  65, 120, 105,  85
	evs 0, 0, 0, 2, 1, 0

	db GRASS, GRASS ; type
	db 45 ; catch rate
	db 239 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/sceptile/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm
	; end
