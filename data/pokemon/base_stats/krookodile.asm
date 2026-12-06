	base_species KROOKODILE ; 195

	;   hp  atk  def  spd  sat  sdf ; 519 BST
	db  95, 117,  80,  92,  65,  70
	evs 1, 2, 0, 0, 0, 0

	db GROUND, DARK ; type
	db 45 ; catch rate
	db 234 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/krookodile/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
