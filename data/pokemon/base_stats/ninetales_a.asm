	base_species NINETALES_A ; 131

	;   hp  atk  def  spd  sat  sdf ; 505 BST
	db  73,  67,  75, 109,  81, 100
	evs 0, 0, 0, 2, 0, 1

	db ICE, FAIRY ; type
	db 75 ; catch rate
	db 177 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/ninetales_a/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
