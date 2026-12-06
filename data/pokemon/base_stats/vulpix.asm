	base_species VULPIX ; 129

	;   hp  atk  def  spd  sat  sdf ; 299 BST
	db  38,  41,  40,  65,  50,  65
	evs 0, 0, 0, 2, 0, 1

	db FIRE, FIRE ; type
	db 190 ; catch rate
	db 60 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/vulpix/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
