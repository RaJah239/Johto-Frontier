	base_species DRAKLOAK ; 346

	db  68,  80,  50, 102,  60,  50 ; 410 BST
	evs 0, 0, 0, 2, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, GHOST ; type
	db 45 ; catch rate
	db 144 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 45 ; step cycles to hatch
	INCBIN "gfx/pokemon/drakloak/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_INDETERMINATE, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm CURSE, HEX, TOXIC, HIDDEN_POWER, SUNNY_DAY, LIGHT_SCREEN, PROTECT, THUNDERBOLT, THUNDER, RETURN, SHADOW_BALL, REFLECT, FLAMETHROWER, SLUDGE_BOMB, FIRE_BLAST, SUBSTITUTE, REST, ATTRACT, SURF, SLEEP_TALK, DARK_PULSE, WILL_O_WISP, U_TURN
	; end
