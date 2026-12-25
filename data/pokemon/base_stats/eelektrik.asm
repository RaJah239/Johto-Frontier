	base_species EELEKTRIK ; 231

	db  65,  85,  70,  40,  75,  70 ; 405 BST
	evs 0, 2, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, ELECTRIC ; type
	db 60 ; catch rate
	db 142 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/eelektrik/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, RAIN_DANCE, GIGA_DRAIN, THUNDER, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, THUNDERBOLT, KNOCK_OFF, SIGNAL_BEAM, THUNDER_WAVE
	; end
