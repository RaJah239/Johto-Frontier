	base_species BUDEW ; 175

	db  40,  30,  35,  55,  50,  70 ; 280 BST
	evs 0, 0, 0, 0, 1, 0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, POISON ; type
	db 255 ; catch rate
	db 68 ; base exp
	db POISON_BARB, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/budew/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm TOXIC, HIDDEN_POWER, SUNNY_DAY, LIGHT_SCREEN, PROTECT, RAIN_DANCE, GIGA_DRAIN, SOLARBEAM, RETURN, SHADOW_BALL, REFLECT, SLUDGE_BOMB, SUBSTITUTE, REST, ATTRACT, SLEEP_TALK, SWORDS_DANCE, VENOSHOCK
	; end
