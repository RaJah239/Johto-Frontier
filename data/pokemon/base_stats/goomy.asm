	base_species GOOMY ; 365

	db  45,  50,  35,  40,  55,  75 ; 300 BST
	evs 0, 0, 0, 0, 0, 1
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, DRAGON ; type
	db 45 ; catch rate
	db 60 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 41 ; step cycles to hatch
	INCBIN "gfx/pokemon/goomy/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_DRAGON, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, PROTECT, RAIN_DANCE, RETURN, SWAGGER, SLEEP_TALK, SLUDGE_BOMB, REST, ATTRACT, THUNDERBOLT, ROCK_SLIDE
	; end
