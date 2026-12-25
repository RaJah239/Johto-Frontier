	base_species HELIOPTILE ; 39

	db  44,  38,  33,  70,  61,  43 ; 289 BST
	evs 0, 0, 0, 1, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, NORMAL ; type
	db 190 ; catch rate
	db 58 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/helioptile/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MONSTER, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, RAIN_DANCE, THUNDER, RETURN, SWAGGER, SLEEP_TALK, SANDSTORM, SWIFT, REST, ATTRACT, SURF, THUNDERBOLT, DARK_PULSE, ROCK_SLIDE, SIGNAL_BEAM, THUNDER_WAVE
	; end
