	base_species TYPHLOSION_H ; 4

	db  73,  84,  78,  95, 119,  85 ; 534 BST
	evs 0, 0, 0, 0, 3, 0
	;   hp  atk  def  spd  sat  sdf

	db FIRE, GHOST ; type
	db 45 ; catch rate
	db 209 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/typhlosion_h/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm HEX, TOXIC, WILD_CHARGE, HIDDEN_POWER, SUNNY_DAY, HYPER_BEAM, PROTECT, BULLDOZE, SOLARBEAM, EARTHQUAKE, RETURN, SHADOW_BALL, FLAMETHROWER, FIRE_BLAST, ROCK_TOMB, SUBSTITUTE, ROCK_SLIDE, REST, ATTRACT, SLEEP_TALK, FOCUS_BLAST, IRON_HEAD, WILL_O_WISP, GIGA_IMPACT, FIRE_FANG, FIRE_PUNCH, THUNDERPUNCH
	; end
