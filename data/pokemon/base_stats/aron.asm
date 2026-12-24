	base_species ARON ; 259
	;BST: 330
	db  50,  70, 100,  30,  40,  40 ; 330 BST
	evs 0,  0,  1,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db STEEL, STEEL ; type
	db 180 ; catch rate
	db 96 ; base exp
	db NO_ITEM, METAL_COAT ; items
	db GENDER_F50 ; gender ratio
	db 35 ; step cycles to hatch
	INCBIN "gfx/pokemon/aron/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_MONSTER, EGG_MONSTER ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, BLIZZARD, HYPER_BEAM, RAIN_DANCE, SOLARBEAM, THUNDER, ICE_PUNCH, SANDSTORM, FIRE_BLAST, THUNDERPUNCH, FIRE_PUNCH, SURF, FLAMETHROWER, THUNDERBOLT, ICE_BEAM
	; end
