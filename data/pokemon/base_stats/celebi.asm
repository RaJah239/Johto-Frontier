	base_species CELEBI ; 250

	db 100, 100, 100, 100, 100, 100 ; 600 BST
	evs  2,   2,   2,   2,   2,   2
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, GRASS ; type
	db 3 ; catch rate
	db 240 ; base exp
	db TWISTEDSPOON, MIRACLE_SEED ; items
	db GENDER_UNKNOWN ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/celebi/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm
	; end
