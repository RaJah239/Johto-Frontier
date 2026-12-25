	base_species DUSKULL ; 220

	db  20,  40,  90,  25,  30,  90 ; 295 BST
	evs 0,  0,  0,  0,  0,  1
	;   hp  atk  def  spd  sat  sdf

	db GHOST, GHOST ; type
	db 190 ; catch rate
	db 97 ; base exp
	db NO_ITEM, CLEANSE_TAG ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/duskull/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, BLIZZARD, HYPER_BEAM, RAIN_DANCE, EARTHQUAKE, PSYCHIC_M, DRAIN_PUNCH, ROCK_TOMB, ICE_BEAM
	; end
