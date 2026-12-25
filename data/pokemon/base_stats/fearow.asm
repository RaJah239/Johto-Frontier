	base_species FEAROW ; 121

	db  65,  90,  65, 100,  61,  61 ; 442 BST
	evs 0, 0, 0, 2, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db NORMAL, FLYING ; type
	db 90 ; catch rate
	db 162 ; base exp
	db NO_ITEM, SHARP_BEAK ; items
	db GENDER_F50 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/fearow/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_FLYING, EGG_FLYING ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, HYPER_BEAM, PROTECT, RETURN, SWAGGER, SLEEP_TALK, SWIFT, REST, ATTRACT, STEEL_WING, GIGA_IMPACT, SUNNY_DAY, FALSE_SWIPE, RAIN_DANCE
	; end
