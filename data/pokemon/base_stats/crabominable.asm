	base_species CRABOMINABLE ; 192

	;   hp  atk  def  spd  sat  sdf ; 478 BST
	db  97, 132,  77,  43,  62,  67
	evs 1, 2, 0, 0, 0, 0

	db FIGHTING, ICE ; type
	db 60 ; catch rate
	db 167 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/crabominable/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_3, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm
	; end
