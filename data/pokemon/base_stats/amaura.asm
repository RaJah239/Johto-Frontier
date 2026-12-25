	base_species AMAURA ; 379

	db  77,  59,  50,  46,  67,  63 ; 362 BST
	evs 1, 0, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db ROCK, ICE ; type
	db 45 ; catch rate
	db 72 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 30 ; step cycles to hatch
	INCBIN "gfx/pokemon/amaura/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MONSTER, EGG_MONSTER ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, BLIZZARD, HYPER_BEAM, ICY_WIND, PROTECT, RAIN_DANCE, RETURN, SWAGGER, SLEEP_TALK, SANDSTORM, REST, ATTRACT, THUNDERBOLT, ICE_BEAM, CALM_MIND, DARK_PULSE, IRON_HEAD, ROCK_SLIDE, THUNDER_WAVE
	; end
