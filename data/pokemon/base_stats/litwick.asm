	base_species LITWICK ; 260

	db  50,  30,  55,  20,  65,  55 ; 275 BST
	evs 0, 0, 0, 0, 1, 0
	;   hp  atk  def  spd  sat  sdf

	db GHOST, FIRE ; type
	db 190 ; catch rate
	db 55 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/litwick/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm CURSE, HEX, TOXIC, HIDDEN_POWER, SUNNY_DAY, PROTECT, SOLARBEAM, RETURN, PSYCHIC_M, SHADOW_BALL, FLAMETHROWER, FIRE_BLAST, SUBSTITUTE, FLASH_CANNON, REST, ATTRACT, CALM_MIND, NASTY_PLOT, SLEEP_TALK, DARK_PULSE, WILL_O_WISP
	; end
