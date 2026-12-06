	base_species GOODRA ; 221

	;   hp  atk  def  spd  sat  sdf ; 600 BST
	db  90, 100,  70,  80, 110, 150
	evs 0, 0, 0, 0, 1, 2

	db DRAGON, DRAGON ; type
	db 45 ; catch rate
	db 255 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/goodra/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_DRAGON, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm
	; end
