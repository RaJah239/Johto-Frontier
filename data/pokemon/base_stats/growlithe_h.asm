	base_species GROWLITHE_H ; 267
	;BST: 350
	db  60,  75,  45,  55,  65,  50 ; 350 BST
	evs 0,  1,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db FIRE, ROCK ; type
	db 190 ; catch rate
	db 91 ; base exp
	db NO_ITEM, CHARCOAL ; items
	db GENDER_F25 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/growlithe_h/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, HYPER_BEAM, SANDSTORM, FIRE_BLAST, SWIFT, THUNDER_FANG, ROCK_TOMB, FLAMETHROWER
	; end
