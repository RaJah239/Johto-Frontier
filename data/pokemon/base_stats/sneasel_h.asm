	base_species SNEASEL_H ; 266

	db  55,  95,  55, 115,  35,  75 ; 430 BST
	evs 0, 0, 0, 1, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db FIGHTING, POISON ; type
	db 190 ; catch rate
	db 132 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/sneasel_h/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm TOXIC, BULK_UP, HIDDEN_POWER, SUNNY_DAY, PROTECT, RAIN_DANCE, RETURN, SHADOW_BALL, REFLECT, SLUDGE_BOMB, SUBSTITUTE, REST, ATTRACT, FOCUS_BLAST, CALM_MIND, NASTY_PLOT, SLEEP_TALK, X_SCISSOR, DARK_PULSE, SWORDS_DANCE, VENOSHOCK, GIGA_IMPACT
	; end
