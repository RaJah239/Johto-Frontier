	base_species NIDOKING ; 248
	;BST: 505
	db  81, 102,  77,  85,  85,  75 ; 505 BST
	evs 0,  3,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db POISON, GROUND ; type
	db 45 ; catch rate
	db 195 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F0 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/nidoking/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, BLIZZARD, HYPER_BEAM, ICY_WIND, RAIN_DANCE, THUNDER, SHADOW_BALL, ICE_PUNCH, SANDSTORM, FIRE_BLAST, THUNDERPUNCH, FIRE_PUNCH, ROCK_SLIDE, SURF, FLAMETHROWER, THUNDERBOLT, ICE_BEAM
	; end
