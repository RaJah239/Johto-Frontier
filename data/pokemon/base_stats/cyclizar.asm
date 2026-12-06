	base_species CYCLIZAR ; 194

	;   hp  atk  def  spd  sat  sdf ; 501 BST
	db  70,  95,  65, 121,  85,  65
	evs 0, 1, 0, 2, 0, 0

	db DRAGON, NORMAL ; type
	db 190 ; catch rate
	db 175 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/cyclizar/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_DRAGON, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm
	; end
