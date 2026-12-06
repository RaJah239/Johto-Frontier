	base_species RHYPERIOR ; 197

	;   hp  atk  def  spd  sat  sdf ; 535 BST
	db 115, 140, 130,  40,  55,  55
	evs 0, 2, 1, 0, 0, 0

	db GROUND, ROCK ; type
	db 30 ; catch rate
	db 241 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/rhyperior/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_MONSTER, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
