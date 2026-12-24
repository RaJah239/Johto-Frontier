	base_species VOLTORB_H ; 269
	;BST: 330
	db  40,  30,  50, 100,  55,  55 ; 330 BST
	evs 0,  0,  0,  1,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, GRASS ; type
	db 190 ; catch rate
	db 103 ; base exp
	db SILVER_LEAF, MAGNET ; items
	db GENDER_UNKNOWN ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/voltorb_h/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm CURSE, HYPER_BEAM, RAIN_DANCE, SWIFT, THUNDER_WAVE
	; end
