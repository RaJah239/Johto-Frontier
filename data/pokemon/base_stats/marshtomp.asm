	base_species MARSHTOMP ; 175

	;   hp  atk  def  spd  sat  sdf ; 405 BST
	db  70,  85,  70,  50,  60,  70
	evs 1, 2, 0, 0, 0, 0

	db WATER, GROUND ; type
	db 45 ; catch rate
	db 143 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/marshtomp/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm
	; end
