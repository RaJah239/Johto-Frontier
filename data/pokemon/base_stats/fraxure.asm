	base_species FRAXURE ; 317

	db  66, 117,  70,  67,  40,  50 ; 410 BST
	evs 0, 2, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, DRAGON ; type
	db 60 ; catch rate
	db 144 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/fraxure/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_MONSTER, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, SUNNY_DAY, PROTECT, RAIN_DANCE, RETURN, ROCK_TOMB, SUBSTITUTE, REST, ATTRACT, SLEEP_TALK, X_SCISSOR, SWORDS_DANCE, GIGA_IMPACT, FIRE_FANG, THUNDER_FANG, ICE_FANG
	; end
