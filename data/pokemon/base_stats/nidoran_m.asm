	base_species NIDORAN_M ; 263
	;BST: 273
	db  46,  57,  40,  50,  40,  40 ; 273 BST
	evs 0,  1,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db POISON, POISON ; type
	db 235 ; catch rate
	db 60 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F0 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/nidoran_m/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, BLIZZARD, HYPER_BEAM, ICY_WIND, RAIN_DANCE, THUNDER, SHADOW_BALL, ICE_PUNCH, SANDSTORM, FIRE_BLAST, THUNDERPUNCH, FIRE_PUNCH, ROCK_SLIDE, SURF, FLAMETHROWER, THUNDERBOLT, ICE_BEAM
	; end
