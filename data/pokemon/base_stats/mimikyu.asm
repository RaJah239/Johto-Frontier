	base_species MIMIKYU ; 201

	;   hp  atk  def  spd  sat  sdf ; 476 BST
	db  55,  90,  80,  96,  50, 105
	evs 0, 0, 0, 1, 0, 2

	db GHOST, FAIRY ; type
	db 45 ; catch rate
	db 167 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/mimikyu/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm
	; end
