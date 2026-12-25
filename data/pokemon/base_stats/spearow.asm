	base_species SPEAROW ; 117

	db  40,  60,  30,  70,  31,  31 ; 262 BST
	evs 0, 0, 0, 1, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db NORMAL, FLYING ; type
	db 255 ; catch rate
	db 58 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/spearow/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_FLYING, EGG_FLYING ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, RETURN, SWAGGER, SLEEP_TALK, SWIFT, REST, ATTRACT, STEEL_WING, SUNNY_DAY, FALSE_SWIPE, RAIN_DANCE
	; end
