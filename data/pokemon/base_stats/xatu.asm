	base_species XATU ; 234

	db  85,  75,  70,  95,  95,  70 ; 490 BST
	evs 0, 0, 0, 1, 1, 0
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, FLYING ; type
	db 75 ; catch rate
	db 171 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/xatu/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_FLYING, EGG_FLYING ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, HYPER_BEAM, LIGHT_SCREEN, PROTECT, RAIN_DANCE, GIGA_DRAIN, SOLARBEAM, RETURN, PSYCHIC_M, SHADOW_BALL, REFLECT, SUBSTITUTE, REST, ATTRACT, STEEL_WING, ROOST, CALM_MIND, SLEEP_TALK, DARK_PULSE, GIGA_IMPACT, U_TURN
	; end
