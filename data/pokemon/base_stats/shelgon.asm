	base_species SHELGON ; 350

	db  65,  95, 100,  50,  60,  50 ; 420 BST
	evs 0,  0,  2,  0,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, DRAGON ; type
	db 45 ; catch rate
	db 144 ; base exp
	db DRAGON_FANG, DRAGON_SCALE ; items
	db GENDER_F50 ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/shelgon/front.dimensions"
	db GROWTH_SLOW ; growth rate
	dn EGG_DRAGON, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, RAIN_DANCE, EARTHQUAKE, FIRE_BLAST, STEEL_WING, THUNDER_FANG, ROCK_TOMB, ROCK_SLIDE
	; end
