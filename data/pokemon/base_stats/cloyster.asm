	base_species CLOYSTER ; 148

	;   hp  atk  def  spd  sat  sdf ; 525 BST
	db  50,  95, 180,  70,  85,  45
	evs 0, 1, 2, 0, 0, 0

	db WATER, ICE ; type
	db 60 ; catch rate
	db 184 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/cloyster/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_WATER_3, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm
	; end
