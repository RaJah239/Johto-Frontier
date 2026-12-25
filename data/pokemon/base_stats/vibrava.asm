	base_species VIBRAVA ; 130

	db  50,  70,  50,  70,  50,  50 ; 340 BST
	evs 0, 1, 0, 1, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db GROUND, DRAGON ; type
	db 120 ; catch rate
	db 126 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/vibrava/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_BUG, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, HYPER_BEAM, PROTECT, GIGA_DRAIN, SOLARBEAM, EARTHQUAKE, RETURN, SWAGGER, SLEEP_TALK, SANDSTORM, SWIFT, REST, ATTRACT, STEEL_WING, ROCK_SLIDE, ROOST, SIGNAL_BEAM
	; end
