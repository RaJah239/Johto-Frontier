MACRO contestmon
; chance, 16-bit species, min level, max level
	db \1
	dw \2
	db \3, \4
ENDM

ContestMons::
; TODOTEXT update min and max levels when evo levels are finalised

	;   %, species,   min, max
	contestmon  7, WURMPLE,    7, 18 
	contestmon  6, SILCOON,    7, 18
	contestmon  5, BEAUTIFLY,  7, 18
	contestmon  6, CASCOON,    7, 18
	contestmon  5, DUSTOX,     7, 18
	contestmon  5, YANMA,      7, 18
	contestmon  1, YANMEGA,    7, 18
	contestmon  7, YANMA,     7, 18
	contestmon  2, YANMEGA,   7, 18
	contestmon  7, SPINARAK,   7, 18
	contestmon  2, ARIADOS,    7, 18
	contestmon  7, VENIPEDE,   7, 18
	contestmon  5, WHIRLIPEDE, 7, 18
	contestmon  2, SCOLIPEDE,  7, 18
	contestmon  7, JOLTIK,     7, 18
	contestmon  3, GALVANTULA, 7, 18
	contestmon  7, LARVESTA,   7, 18
	contestmon  1, VOLCARONA,  7, 18
	contestmon  5, SCYTHER,    7, 18
	contestmon  5, SCIZOR,     7, 18
	contestmon  5, KLEAVOR,    7, 18
	contestmon -1, KLEAVOR,    1, 10
