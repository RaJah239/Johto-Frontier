	base_species SLIGGOO ; 365

	db  68,  75,  53,  60,  83, 113 ; 452 BST
	evs 0, 0, 0, 0, 0, 2
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, DRAGON ; type
	db 45 ; catch rate
	db 158 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 41 ; step cycles to hatch
	INCBIN "gfx/pokemon/sliggoo/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_DRAGON, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, BLIZZARD, PROTECT, RAIN_DANCE, RETURN, SWAGGER, SLEEP_TALK, SLUDGE_BOMB, REST, ATTRACT, THUNDERBOLT, ICE_BEAM, ROCK_SLIDE
	; end
