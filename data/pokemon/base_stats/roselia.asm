	base_species ROSELIA ; 118

	;   hp  atk  def  spd  sat  sdf ; 400 BST
	db  50,  60,  45,  65, 100,  80
	evs 0, 0, 0, 0, 2, 1

	db GRASS, POISON ; type
	db 150 ; catch rate
	db 152 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/roselia/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_FAIRY, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm
	; end
