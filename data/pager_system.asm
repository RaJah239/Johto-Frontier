; PPS (pager) card: one row per Call, listed in the order of these tables.
; PagerRowFlags maps a row to its engine flag (wPagerFlags bits 0-7, then
; wPokegearFlags bits 5 and 6), as an offset from ENGINE_PAGER_CUT.

PagerCardNames:
	db "Pidgeot Call@"
	db "Tangela Call@"
	db "Scyther Call@"
	db "Lanturn Call@"
	db "Donphan Call@"
	db "Mareep Call@"
	db "Kingdra Call@"
	db "Milotic Call@"
	db "Gallade Call@"
	db "Tauros Call@"

PagerMissingName:
	db "----------@"

PagerCardIconSpecies:
	db PIDGEOT
	db TANGELA
	db SCYTHER
	db LANTURN
	db DONPHAN
	db MAREEP
	db KINGDRA
	db MILOTIC
	db GALLADE
	db TAUROS

PagerCallEffects:
	dw PidgeotCallEffect
	dw TangelaCallEffect
	dw ScytherCallEffect
	dw LanturnCallEffect
	dw DonphanCallEffect
	dw MareepCallEffect
	dw KingdraCallEffect
	dw MiloticCallEffect
	dw GalladeCallEffect
	dw TaurosCallEffect

; the engine flag (offset from ENGINE_PAGER_CUT) of each row
PagerRowFlags:
	db ENGINE_PAGER_FLY - ENGINE_PAGER_CUT
	db ENGINE_PAGER_SWEET_SCENT - ENGINE_PAGER_CUT
	db ENGINE_PAGER_CUT - ENGINE_PAGER_CUT
	db ENGINE_PAGER_SURF - ENGINE_PAGER_CUT
	db ENGINE_PAGER_STRENGTH - ENGINE_PAGER_CUT
	db ENGINE_PAGER_FLASH - ENGINE_PAGER_CUT
	db ENGINE_PAGER_WHIRLPOOL - ENGINE_PAGER_CUT
	db ENGINE_PAGER_WATERFALL - ENGINE_PAGER_CUT
	db ENGINE_PAGER_ROCK_SMASH - ENGINE_PAGER_CUT
	db ENGINE_PAGER_HEADBUTT - ENGINE_PAGER_CUT

	assert ENGINE_PAGER_SWEET_SCENT - ENGINE_PAGER_CUT + 1 == NUM_PAGER_ROWS
