	base_species ROWLET ; 290
	;BST: 320
	db  68,  55,  55,  45,  49,  65 ; 337 BST
	evs 1,  0,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, FLYING ; type
	db 45 ; catch rate
	db 64 ; base exp
	db SILVER_LEAF, GOLD_LEAF ; items
	db GENDER_F12_5 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/rowlet/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, SOLARBEAM, STEEL_WING
	; end
