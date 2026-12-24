	base_species INCINEROAR ; 264
	;BST: 530
	db  95, 115,  90,  60,  80,  90 ; 530 BST
	evs 0,  3,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db FIRE, DARK ; type
	db 45 ; catch rate
	db 239 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F25 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/incineroar/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, HYPER_BEAM, EARTHQUAKE, FIRE_BLAST, SWIFT, DRAIN_PUNCH, THUNDERPUNCH, FIRE_PUNCH, THUNDER_FANG, FLAMETHROWER
	; end
