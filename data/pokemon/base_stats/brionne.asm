	base_species BRIONNE ; 312
	;bst 420
	db  60,  69,  69,  50,  91,  81 ; 420 BST
	evs 0,  0,  0,  0,  0,  2
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 45 ; catch rate
	db 147 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/brionne/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_1, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm HYPER_BEAM, PSYCHIC_M, SCALD, LIGHT_SCREEN, SURF
	; end
