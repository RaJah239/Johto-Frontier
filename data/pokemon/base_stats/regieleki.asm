	base_species REGIELEKI ; 347

	db  80, 100,  50, 200, 100,  50 ; 580 BST
	evs 0, 0, 0, 3, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, ELECTRIC ; type
	db 3 ; catch rate
	db 216 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 80 ; step cycles to hatch
	INCBIN "gfx/pokemon/regieleki/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm TOXIC, WILD_CHARGE, HIDDEN_POWER, HYPER_BEAM, LIGHT_SCREEN, PROTECT, RAIN_DANCE, BULLDOZE, THUNDERBOLT, THUNDER, RETURN, REFLECT, SUBSTITUTE, FLASH_CANNON, REST, FOCUS_BLAST, THUNDER_WAVE, SLEEP_TALK, GIGA_IMPACT
	; end
