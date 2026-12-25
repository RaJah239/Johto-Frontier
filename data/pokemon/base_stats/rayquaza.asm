	base_species RAYQUAZA ; 381

	db 105, 150,  90,  95, 150,  90 ; 680 BST
	evs 0,  2,  0,  0,  1,  0
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, FLYING ; type
	db 3 ; catch rate
	db 220 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/rayquaza/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, BLIZZARD, RAIN_DANCE, SOLARBEAM, THUNDER, SANDSTORM, FIRE_BLAST, BULK_UP, ROCK_SLIDE, SURF, FLAMETHROWER, THUNDERBOLT, ICE_BEAM
	; end
