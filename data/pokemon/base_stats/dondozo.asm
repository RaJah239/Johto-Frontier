	base_species DONDOZO ; 193

	;   hp  atk  def  spd  sat  sdf ; 530 BST
	db 150, 100, 115,  35,  65,  65
	evs 2, 0, 1, 0, 0, 0

	db WATER, WATER ; type
	db 25 ; catch rate
	db 255 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/dondozo/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_WATER_2, EGG_WATER_2 ; egg groups

	; tm/hm learnset
	tmhm
	; end
