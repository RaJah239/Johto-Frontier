BadEgg:
; Failsafe if there is a checksum error; species and moves in the stored form,
; decoded with the Alt species byte like a newbox entry
	stored_mon_ids DITTO, NO_ITEM, TACKLE, NO_MOVE, NO_MOVE, NO_MOVE
	def_stored_index_high BAD_EGG_INDEX_HIGH, DITTO, TACKLE, NO_MOVE, NO_MOVE, NO_MOVE
	dw 0 ; OT ID
	db 0, 0, 0 ; Exp
	; Stat exp
	bigdw 0
	bigdw 0
	bigdw 0
	bigdw 0
	bigdw 0
	dn 0, 0, 0, 0 ; DVs
	db 0, 0, 0, 0 ; PP
	db 255 ; Step cycles to hatch
	db 0, 0, 0 ; Pokérus, Caught data
	db EGG_LEVEL ; Level
	db 0 ; Status
	bigdw 0 ; HP
	bigdw 11 ; Max HP
	bigdw 5 ; Atk
	bigdw 5 ; Def
	bigdw 5 ; Spd
	bigdw 5 ; SAtk
	bigdw 5 ; SDef
	db (1 << SAVEMON_EGG_F) | BAD_EGG_INDEX_HIGH ; Alt species: Egg + high bits
	db "BAD EGG@@@@" ; Nickname
	db "?@@@@@@@@@@" ; OT name
BadEggEnd:
