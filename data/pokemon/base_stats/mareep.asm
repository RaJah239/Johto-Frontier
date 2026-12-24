	base_species MAREEP ; 58

	db  55,  40,  40,  35,  65,  45 ; 280 BST
	evs  0,   0,   0,   0,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, ELECTRIC ; type
	db 235 ; catch rate
	db 59 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 2 ; step cycles to hatch
	INCBIN "gfx/pokemon/mareep/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, THUNDER, RETURN, SWAGGER, SLEEP_TALK, SWIFT, REST, ATTRACT, THUNDERBOLT, SIGNAL_BEAM, RAIN_DANCE
	; end
