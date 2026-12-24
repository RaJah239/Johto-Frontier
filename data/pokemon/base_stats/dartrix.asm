	base_species DARTRIX ; 276
	;BST: 420
	db  78,  75,  75,  52,  70,  70 ; 420 BST
	evs 2,  0,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, FLYING ; type
	db 45 ; catch rate
	db 147 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/dartrix/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, SOLARBEAM, STEEL_WING
	; end
