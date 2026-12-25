	base_species RAPIDASH_G ; 133

	db  65, 100,  70, 105,  80,  80 ; 500 BST
	evs 0, 0, 0, 2, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, FAIRY ; type
	db 60 ; catch rate
	db 192 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/rapidash_g/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm TOXIC, WILD_CHARGE, HIDDEN_POWER, HYPER_BEAM, PROTECT, RETURN, PSYCHIC_M, REFLECT, SUBSTITUTE, REST, ATTRACT, CALM_MIND, SLEEP_TALK, SWORDS_DANCE, GIGA_IMPACT
	; end
