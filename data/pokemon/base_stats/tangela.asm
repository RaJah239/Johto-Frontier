	base_species TANGELA ; 123

	db  65,  55, 115,  60, 100,  40 ; 435 BST
	evs 0, 0, 1, 0, 0, 0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, GRASS ; type
	db 45 ; catch rate
	db 166 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/tangela/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_PLANT, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, GIGA_DRAIN, SOLARBEAM, RETURN, SWAGGER, SLEEP_TALK, SLUDGE_BOMB, REST, ATTRACT, SUNNY_DAY
	; end
