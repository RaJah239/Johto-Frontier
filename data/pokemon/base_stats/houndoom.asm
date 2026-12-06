	base_species HOUNDOOM ; 078

	db  75,  70,  70, 101, 110,  80 ; 506 BST
	evs  1,   2,   0,   2,   2,   1
	;   hp  atk  def  spd  sat  sdf

	db DARK, FIRE ; type
	db 45 ; catch rate
	db 205 ; base exp
	db MINT_BERRY, BLACKGLASSES ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/houndoom/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm
	; end
