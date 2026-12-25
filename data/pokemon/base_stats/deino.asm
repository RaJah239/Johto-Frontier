	base_species DEINO ; 344

	db  52,  65,  50,  38,  45,  50 ; 300 BST
	evs 0, 1, 0, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db DARK, DRAGON ; type
	db 45 ; catch rate
	db 60 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/deino/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_DRAGON, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, WILD_CHARGE, HIDDEN_POWER, SUNNY_DAY, PROTECT, RAIN_DANCE, RETURN, FLAMETHROWER, SUBSTITUTE, REST, ATTRACT, NASTY_PLOT, SLEEP_TALK, DARK_PULSE, IRON_HEAD, FIRE_FANG, THUNDER_FANG, ICE_FANG
	; end
