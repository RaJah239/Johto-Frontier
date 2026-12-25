	base_species DELCATTY ; 183

	db  70,  65,  65,  70,  55,  55 ; 380 BST
	evs 1, 0, 0, 1, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db NORMAL, NORMAL ; type
	db 60 ; catch rate
	db 138 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F75 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/delcatty/front.dimensions"
	db GROWTH_FAST ; growth rate
	dn EGG_GROUND, EGG_FAIRY ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, BLIZZARD, HYPER_BEAM, ICY_WIND, PROTECT, RAIN_DANCE, SOLARBEAM, THUNDER, RETURN, SHADOW_BALL, SWAGGER, SLEEP_TALK, SWIFT, REST, ATTRACT, THUNDERBOLT, ICE_BEAM, CALM_MIND, NASTY_PLOT, THUNDER_WAVE
	; end
