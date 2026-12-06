	base_species MAWILE ; 061

	;   hp  atk  def  spd  sat  sdf ; 380 BST
	db  50,  85,  85,  50,  55,  55
	evs 0, 2, 1, 0, 0, 0

	db STEEL, FAIRY ; type
	db 45 ; catch rate
	db 133 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/mawile/front.dimensions"
	db GROWTH_FAST ; growth rate
	dn EGG_GROUND, EGG_FAIRY ; egg groups

	; tm/hm learnset
	tmhm
	; end
