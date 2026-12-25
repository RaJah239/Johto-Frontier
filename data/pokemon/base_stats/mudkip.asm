	base_species MUDKIP ; 249

	db  50,  70,  50,  40,  50,  50 ; 310 BST
	evs 0,  1,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 45 ; catch rate
	db 65 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/mudkip/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm BLIZZARD, HYPER_BEAM, ICY_WIND, EARTHQUAKE, ICE_PUNCH, SANDSTORM, ROCK_TOMB, SCALD, SURF, ICE_BEAM
	; end
