	base_species ELEKID ; 209
	;BST: 360
	db  45,  63,  37,  95,  65,  55 ; 360 BST
	evs 0,  0,  0,  1,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, ELECTRIC ; type
	db 45 ; catch rate
	db 106 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/elekid/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm CURSE, HYPER_BEAM, RAIN_DANCE, EARTHQUAKE, PSYCHIC_M, ICE_PUNCH, SWIFT, DRAIN_PUNCH, FIRE_PUNCH, BULK_UP, FLAMETHROWER, THUNDER_WAVE
	; end
