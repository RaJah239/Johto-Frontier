	base_species ELECTRODE_H ; 286
	;BST: 490
	db  60,  50,  70, 150,  80,  80 ; 490 BST
	evs 0,  0,  0,  2,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, GRASS ; type
	db 60 ; catch rate
	db 150 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/electrode_h/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm CURSE, HYPER_BEAM, RAIN_DANCE, SWIFT, THUNDER_WAVE
	; end
