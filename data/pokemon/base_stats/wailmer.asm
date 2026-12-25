	base_species WAILMER ; 119

	db 130,  70,  35,  60,  70,  35 ; 400 BST
	evs 1, 0, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 125 ; catch rate
	db 137 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 41 ; step cycles to hatch
	INCBIN "gfx/pokemon/wailmer/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_GROUND, EGG_WATER_2 ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, BLIZZARD, ICY_WIND, PROTECT, RAIN_DANCE, EARTHQUAKE, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, SURF, ICE_BEAM, SCALD
	; end
