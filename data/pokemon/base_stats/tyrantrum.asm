	base_species TYRANTRUM ; 214

	;   hp  atk  def  spd  sat  sdf ; 521 BST
	db  82, 121, 119,  71,  69,  59
	evs 0, 2, 1, 0, 0, 0

	db ROCK, DRAGON ; type
	db 45 ; catch rate
	db 182 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 30 ; step cycles to hatch
	INCBIN "gfx/pokemon/tyrantrum/front.dimensions"
	db GROWTH_FAST ; growth rate
	dn EGG_MONSTER, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm
	; end
