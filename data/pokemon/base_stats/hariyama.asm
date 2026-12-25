	base_species HARIYAMA ; 126

	db 144, 120,  60,  50,  40,  60 ; 474 BST
	evs 2, 0, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db FIGHTING, FIGHTING ; type
	db 200 ; catch rate
	db 184 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F25 ; gender ratio
	db 21 ; step cycles to hatch
	INCBIN "gfx/pokemon/hariyama/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_HUMANSHAPE, EGG_HUMANSHAPE ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, HYPER_BEAM, PROTECT, RAIN_DANCE, EARTHQUAKE, RETURN, ICE_PUNCH, SWAGGER, SLEEP_TALK, THUNDERPUNCH, REST, ATTRACT, FIRE_PUNCH, SURF, FOCUS_BLAST, IRON_HEAD, KNOCK_OFF, ROCK_SLIDE
	; end
