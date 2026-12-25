	base_species SMOOCHUM ; 256
	;BST: 305
	db  45,  30,  15,  65,  85,  65 ; 305 BST
	evs 0,  0,  0,  0,  1,  0
	;   hp  atk  def  spd  sat  sdf

	db ICE, PSYCHIC_TYPE ; type
	db 45 ; catch rate
	db 87 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F100 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/smoochum/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm CURSE, HYPER_BEAM, ICY_WIND, RAIN_DANCE, SHADOW_BALL, LIGHT_SCREEN, REFLECT
	; end
