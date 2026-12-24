	base_species SWINUB ; 224

	db  50,  50,  40,  50,  30,  30 ; 250 BST
	evs  0,   1,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ICE, GROUND ; type
	db 225 ; catch rate
	db 78 ; base exp
	db NO_ITEM, ICE_BERRY ; items
	db GENDER_F50 ; gender ratio
	db 2 ; step cycles to hatch
	INCBIN "gfx/pokemon/swinub/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, BLIZZARD, ICY_WIND, PROTECT, ROCK_TOMB, EARTHQUAKE, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, BULLDOZE, SNOW, ICE_BEAM, RAIN_DANCE
	; end
