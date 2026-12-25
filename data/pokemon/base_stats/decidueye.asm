	base_species DECIDUEYE ; 327
	;BST: 530
	db  78, 107,  75,  70, 100, 100 ; 530 BST
	evs 0,  3,  0,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, GHOST ; type
	db 45 ; catch rate
	db 239 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/decidueye/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, SOLARBEAM, STEEL_WING
	; end
