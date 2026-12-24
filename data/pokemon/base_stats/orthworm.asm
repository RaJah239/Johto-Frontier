	base_species ORTHWORM ; 69

	db  70,  85, 145,  75,  60,  65 ; 500 BST
	evs 0, 0, 2, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db STEEL, STEEL ; type
	db 25 ; catch rate
	db 220 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 35 ; step cycles to hatch
	INCBIN "gfx/pokemon/orthworm/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, BULK_UP, WILD_CHARGE, HIDDEN_POWER, HYPER_BEAM, PROTECT, BULLDOZE, EARTHQUAKE, RETURN, SANDSTORM, ROCK_TOMB, SUBSTITUTE, FLASH_CANNON, ROCK_SLIDE, REST, ATTRACT, SLEEP_TALK, IRON_HEAD, GIGA_IMPACT
	; end
