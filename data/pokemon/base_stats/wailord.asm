	base_species WAILORD ; 119

	db 170,  90,  46,  60,  90,  45 ; 501 BST
	evs 2, 0, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 60 ; catch rate
	db 206 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 41 ; step cycles to hatch
	INCBIN "gfx/pokemon/wailord/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_GROUND, EGG_WATER_2 ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, BLIZZARD, HYPER_BEAM, ICY_WIND, PROTECT, RAIN_DANCE, EARTHQUAKE, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, SURF, ICE_BEAM, IRON_HEAD, SCALD
	; end
