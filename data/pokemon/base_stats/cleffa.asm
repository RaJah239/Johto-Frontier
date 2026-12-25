	base_species CLEFFA ; 223
	;BST: 218
	db  50,  25,  28,  15,  45,  55 ; 218 BST
	evs 0,  0,  0,  0,  0,  1
	;   hp  atk  def  spd  sat  sdf

	db FAIRY, FAIRY ; type
	db 150 ; catch rate
	db 37 ; base exp
	db NO_ITEM, MOON_STONE ; items
	db GENDER_F50 ; gender ratio
	db 10 ; step cycles to hatch
	INCBIN "gfx/pokemon/cleffa/front.dimensions"
	db GROWTH_FAST ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, BLIZZARD, HYPER_BEAM, ICY_WIND, RAIN_DANCE, SOLARBEAM, THUNDER, PSYCHIC_M, SHADOW_BALL, ICE_PUNCH, FIRE_BLAST, SWIFT, THUNDERPUNCH, FIRE_PUNCH, FLAMETHROWER, THUNDERBOLT, ICE_BEAM
	; end
