	base_species RALTS ; 26
	;BST: 198
	db  28,  25,  25,  40,  45,  35 ; 198 BST
	evs 0,  0,  0,  0,  1,  0
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, FAIRY ; type
	db 235 ; catch rate
	db 70 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/ralts/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_HUMANSHAPE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, HYPER_BEAM, RAIN_DANCE, SHADOW_BALL, THUNDERBOLT
	; end
