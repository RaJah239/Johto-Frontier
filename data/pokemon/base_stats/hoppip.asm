	base_species HOPPIP ; 233

	db  35,  35,  40,  50,  35,  55 ; 250 BST
	evs 0, 0, 0, 0, 0, 1
	;   hp  atk  def  spd  sat  sdf

	db GRASS, FLYING ; type
	db 255 ; catch rate
	db 74 ; base exp
	db NO_ITEM, MIRACLE_SEED ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/hoppip/front.dimensions"
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_FAIRY, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, TOXIC, HIDDEN_POWER, PROTECT, GIGA_DRAIN, SOLARBEAM, RETURN, SWAGGER, SLEEP_TALK, REST, ATTRACT, SUNNY_DAY
	; end
