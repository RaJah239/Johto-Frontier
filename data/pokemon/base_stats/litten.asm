	base_species LITTEN ; 279
	;BST: 320
	db  45,  65,  40,  70,  60,  40 ; 320 BST
	evs 0,  0,  0,  0,  0,  1
	;   hp  atk  def  spd  sat  sdf

	db FIRE, FIRE ; type
	db 45 ; catch rate
	db 64 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F25 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/litten/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, HYPER_BEAM, EARTHQUAKE, FIRE_BLAST, SWIFT, DRAIN_PUNCH, THUNDERPUNCH, FIRE_PUNCH, THUNDER_FANG, FLAMETHROWER
	; end
