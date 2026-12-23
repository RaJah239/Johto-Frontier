	base_species ZUBAT ; 45

	db  40,  45,  35,  55,  30,  40 ; 245 BST
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db POISON, FLYING ; type
	db 255 ; catch rate
	db 54 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 1 ; step cycles to hatch
	INCBIN "gfx/pokemon/zubat/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_FLYING, EGG_FLYING ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, GIGA_DRAIN, RETURN, SWAGGER, SLEEP_TALK, SWIFT, REST, ATTRACT, STEEL_WING, ZEN_HEADBUTT, SUNNY_DAY
	; end
