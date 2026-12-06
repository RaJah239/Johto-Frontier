	base_species JUMPLUFF ; 177

	;   hp  atk  def  spd  sat  sdf ; 460 BST
	db  75,  55,  70, 110,  55,  95
	evs 0, 0, 0, 2, 0, 1

	db GRASS, FLYING ; type
	db 45 ; catch rate
	db 207 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/jumpluff/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_FAIRY, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm
	; end
