	base_species BAXCALIBUR ; 223

	;   hp  atk  def  spd  sat  sdf ; 600 BST
	db 115, 145,  92,  87,  75,  86
	evs 1, 2, 0, 0, 0, 0

	db DRAGON, ICE ; type
	db 10 ; catch rate
	db 255 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/baxcalibur/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_DRAGON, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm
	; end
