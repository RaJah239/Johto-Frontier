	base_species NINETALES ; 130

	;   hp  atk  def  spd  sat  sdf ; 505 BST
	db  73,  76,  75, 100,  81, 100
	evs 0, 0, 0, 2, 0, 1

	db FIRE, FIRE ; type
	db 75 ; catch rate
	db 177 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/ninetales/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
