	base_species TREECKO ; 224

	db  40,  45,  35,  70,  65,  55 ; 310 BST
	evs 0,  0,  0,  1,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, GRASS ; type
	db 45 ; catch rate
	db 65 ; base exp
	db SILVER_LEAF, GOLD_LEAF ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/treecko/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm HYPER_BEAM, EARTHQUAKE, THUNDERPUNCH, ROCK_SLIDE
	; end
