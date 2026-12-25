	base_species NIDOQUEEN ; 306
	;BST: 505
	db  90,  92,  87,  76,  75,  85 ; 505 BST
	evs 3,  0,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db POISON, GROUND ; type
	db 45 ; catch rate
	db 194 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F100 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/nidoqueen/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, BLIZZARD, HYPER_BEAM, ICY_WIND, RAIN_DANCE, THUNDER, SHADOW_BALL, ICE_PUNCH, SANDSTORM, FIRE_BLAST, THUNDERPUNCH, FIRE_PUNCH, CALM_MIND, ROCK_SLIDE, SURF, FLAMETHROWER, THUNDERBOLT, ICE_BEAM
	; end
