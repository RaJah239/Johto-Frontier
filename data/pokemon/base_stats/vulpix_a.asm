	base_species VULPIX_A ; 159
	;BST: 360
	db  48,  41,  65,  71,  70,  65 ; 360 BST
	evs 0,  0,  0,  1,  0,  0
	;   hp  atk  def  spd  sat  sdf

	db ICE, FAIRY ; type
	db 190 ; catch rate
	db 63 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/vulpix_a/front.dimensions"
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm CURSE, DARK_PULSE, HYPER_BEAM, SHADOW_BALL, SWIFT, LIGHT_SCREEN, REFLECT
	; end
