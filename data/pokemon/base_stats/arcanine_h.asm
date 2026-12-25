	base_species ARCANINE_H ; 312
	;BST: 555
	db  95, 115,  80,  90,  95,  80 ; 555 BST
	evs 0,  2,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db FIRE, ROCK ; type
	db 75 ; catch rate
	db 213 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F25 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/arcanine_h/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, HYPER_BEAM, SANDSTORM, FIRE_BLAST, SWIFT, THUNDER_FANG, ROCK_TOMB, FLAMETHROWER
	; end
