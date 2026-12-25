	base_species TORCHIC ; 198

	db  45,  60,  40,  45,  70,  50 ; 310 BST
	evs 0,  0,  0,  0,  1,  0
	;   hp  atk  def  spd  sat  sdf

	db FIRE, FIRE ; type
	db 45 ; catch rate
	db 65 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/torchic/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm HYPER_BEAM, EARTHQUAKE, FIRE_BLAST, DRAIN_PUNCH, THUNDERPUNCH, FIRE_PUNCH, ROCK_TOMB, ROCK_SLIDE
	; end
