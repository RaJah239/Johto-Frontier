	base_species ELECTIVIRE ; 189
	;BST: 540
	db  75, 123,  67,  95,  95,  85 ; 540 BST
	evs 0,  0,  0,  2,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, FIGHTING ; type
	db 45 ; catch rate
	db 156 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/electivire/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_HUMANSHAPE, EGG_HUMANSHAPE ; egg groups

	; tm/hm learnset
	tmhm CURSE, HYPER_BEAM, RAIN_DANCE, EARTHQUAKE, PSYCHIC_M, ICE_PUNCH, SWIFT, DRAIN_PUNCH, FIRE_PUNCH, BULK_UP, FLAMETHROWER, THUNDER_WAVE
	; end
