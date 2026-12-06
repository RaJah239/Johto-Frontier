	base_species DUGTRIO_A ; 202

	;   hp  atk  def  spd  sat  sdf ; 425 BST
	db  35, 100,  60, 110,  50,  70
	evs 0, 1, 0, 2, 0, 0

	db GROUND, STEEL ; type
	db 50 ; catch rate
	db 149 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/dugtrio_a/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
