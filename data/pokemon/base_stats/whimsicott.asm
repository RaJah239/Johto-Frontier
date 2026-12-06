	base_species WHIMSICOTT ; 068

	;   hp  atk  def  spd  sat  sdf ; 480 BST
	db  60,  67,  85, 116,  77,  75
	evs 0, 0, 1, 2, 0, 0

	db GRASS, FAIRY ; type
	db 75 ; catch rate
	db 168 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/whimsicott/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_FAIRY, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm
	; end
