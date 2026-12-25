	base_species PONYTA_G ; 141

	db  50,  85,  55,  90,  65,  65 ; 410 BST
	evs 0, 0, 0, 1, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, PSYCHIC_TYPE ; type
	db 190 ; catch rate
	db 152 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/ponyta_g/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm TOXIC, WILD_CHARGE, HIDDEN_POWER, PROTECT, RETURN, PSYCHIC_M, REFLECT, SUBSTITUTE, REST, ATTRACT, CALM_MIND, SLEEP_TALK
	; end
