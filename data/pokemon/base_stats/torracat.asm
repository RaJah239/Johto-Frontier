	base_species TORRACAT ; 330
	;BST: 420
	db  65,  85,  50,  90,  80,  50 ; 420 BST
	evs 0,  0,  0,  0,  0,  2
	;   hp  atk  def  spd  sat  sdf

	db FIRE, FIRE ; type
	db 45 ; catch rate
	db 147 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F25 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/torracat/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, HYPER_BEAM, EARTHQUAKE, FIRE_BLAST, SWIFT, DRAIN_PUNCH, THUNDERPUNCH, FIRE_PUNCH, THUNDER_FANG, FLAMETHROWER
	; end
