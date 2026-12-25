	base_species ROGGENROLA ; 240

	db  55,  75,  85,  15,  25,  25 ; 280 BST
	evs 0, 0, 1, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db ROCK, ROCK ; type
	db 255 ; catch rate
	db 56 ; base exp
	db EVERSTONE, HARD_STONE ; items
	db GENDER_F50 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/roggenrola/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, BULLDOZE, EARTHQUAKE, RETURN, SANDSTORM, ROCK_TOMB, FLASH_CANNON, SUBSTITUTE, ROCK_SLIDE, REST, ATTRACT, SLEEP_TALK
	; end
