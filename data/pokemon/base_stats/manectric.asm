	base_species MANECTRIC ; 64

	db  70,  75,  60, 105, 105,  60 ; 475 BST
	evs 0, 0, 0, 2, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, ELECTRIC ; type
	db 45 ; catch rate
	db 168 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/manectric/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, HYPER_BEAM, PROTECT, RAIN_DANCE, THUNDER, RETURN, SWAGGER, SLEEP_TALK, SWIFT, REST, ATTRACT, FLAMETHROWER, THUNDERBOLT, SIGNAL_BEAM, THUNDER_WAVE
	; end
