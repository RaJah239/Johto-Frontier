; PPS (pager) card: one row per Call, in the order of the PAGER_* flags
; (wPagerFlags bits 0-7, then wPokegearFlags bits 5 and 6). Row r is
; ENGINE_PAGER_CUT + r.

PagerCardNames:
	db "SCYTHER CALL@"
	db "PIDGEOT CALL@"
	db "LANTURN CALL@"
	db "DONPHAN CALL@"
	db "MAREEP CALL@"
	db "KINGDRA CALL@"
	db "MILOTIC CALL@"
	db "GALLADE CALL@"
	db "TAUROS CALL@"
	db "TANGELA CALL@"

PagerMissingName:
	db "----------@"

PagerCardIconSpecies:
	db SCYTHER
	db PIDGEOT
	db LANTURN
	db DONPHAN
	db MAREEP
	db KINGDRA
	db MILOTIC
	db GALLADE
	db TAUROS
	db TANGELA

PagerCallEffects:
	dw ScytherCallEffect
	dw PidgeotCallEffect
	dw LanturnCallEffect
	dw DonphanCallEffect
	dw MareepCallEffect
	dw KingdraCallEffect
	dw MiloticCallEffect
	dw GalladeCallEffect
	dw TaurosCallEffect
	dw TangelaCallEffect

	assert ENGINE_PAGER_SWEET_SCENT - ENGINE_PAGER_CUT + 1 == NUM_PAGER_ROWS
