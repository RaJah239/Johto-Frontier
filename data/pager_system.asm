; PPS (pager) card: one row per Call, listed in the order of these tables.
; PagerRowFlags maps a row to its engine flag (wPagerFlags bits 0-7, then
; wPokegearFlags bits 5 and 6), as an offset from ENGINE_PAGER_CUT.

PagerCardNames:
	db "Pidgeot Call@"
	db "Roselia Call@"
	db "Scyther Call@"
	db "Lanturn Call@"
	db "Donphan Call@"
	db "BellsproutCall@"
	db "Kingdra Call@"
	db "Milotic Call@"
	db "Gallade Call@"
	db "Tauros Call@"

PagerMissingName:
	db "----------@"

PagerCardIconSpecies: ; 16-bit species indexes
	dw PIDGEOT
	dw ROSELIA
	dw SCYTHER
	dw LANTURN
	dw DONPHAN
	dw BELLSPROUT
	dw KINGDRA
	dw MILOTIC
	dw GALLADE
	dw TAUROS

PagerCallEffects:
	dw PidgeotCallEffect
	dw TangelaCallEffect
	dw ScytherCallEffect
	dw LanturnCallEffect
	dw DonphanCallEffect
	dw BellsproutCallEffect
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

; what the text box shows for each row's Call
PagerCallDescriptions:
	dw .Pidgeot
	dw .Tangela
	dw .Scyther
	dw .Lanturn
	dw .Donphan
	dw .Bellsprout
	dw .Kingdra
	dw .Milotic
	dw .Gallade
	dw .Tauros

.Pidgeot:
	db   "Soar to any town"
	next "you have visited.@"
.Tangela:
	db   "Lures wild #mon"
	next "using sweet scent.@"
.Scyther:
	db   "Slashes down thin"
	next "trees in your way.@"
.Lanturn:
	db   "Ride across water"
	next "on Lanturn.@"
.Donphan:
	db   "Pushes heavy"
	next "boulders aside.@"
.Bellsprout:
	db   "Lights up dark"
	next "caves with a glow.@"
.Kingdra:
	db   "Calms swirling"
	next "whirlpools.@"
.Milotic:
	db   "Climbs waterfalls"
	next "with Milotic.@"
.Gallade:
	db   "Smashes cracked"
	next "rocks in your way.@"
.Tauros:
	db   "Headbutts trees"
	next "for wild #mon.@"

	assert ENGINE_PAGER_SWEET_SCENT - ENGINE_PAGER_CUT + 1 == NUM_PAGER_ROWS
