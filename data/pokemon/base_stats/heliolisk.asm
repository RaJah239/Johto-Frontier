	base_species HELIOLISK ; 39

	db  62,  55,  52, 109, 109,  94 ; 481 BST
	evs 0, 0, 0, 1, 1, 0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, NORMAL ; type
	db 75 ; catch rate
	db 168 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/heliolisk/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MONSTER, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, HYPER_BEAM, PROTECT, RAIN_DANCE, SOLARBEAM, THUNDER, RETURN, SWAGGER, SLEEP_TALK, SANDSTORM, SWIFT, THUNDERPUNCH, REST, ATTRACT, FIRE_PUNCH, SURF, THUNDERBOLT, DARK_PULSE, FOCUS_BLAST, ROCK_SLIDE, SIGNAL_BEAM, THUNDER_WAVE
	; end
