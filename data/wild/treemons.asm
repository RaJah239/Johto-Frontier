MACRO treemon
; chance, 16-bit species, level
	db \1
	dw \2
	db \3
ENDM

TreeMons::
; entries correspond to TREEMON_SET_* constants
	table_width 2, TreeMons
	dw TreeMonSet_Grove
	dw TreeMonSet_Forest
	dw TreeMonSet_Meadow
	dw TreeMonSet_City
	dw TreeMonSet_Lake
	dw TreeMonSet_Canyon
	dw TreeMonSet_Highland
	dw TreeMonSet_Summit
	assert_table_length NUM_TREEMON_SETS

RockSmashMons::
; entries correspond to ROCKSMASH_SET_* constants
	table_width 2, RockSmashMons
	dw RockSmashSet_Cave
	dw RockSmashSet_Ruins
	dw RockSmashSet_Coast
	dw RockSmashSet_Mountain
	dw RockSmashSet_Cliff
	dw RockSmashSet_Glacier
	assert_table_length NUM_ROCKSMASH_SETS

; One table per set; every tree in a mapped area can hold a Pokemon.
; Structure:
;	db  %, species, level
; Chances in each set must add up to 100.

TreeMonSet_Grove:
	treemon 30, HOOTHOOT,    6
	treemon 25, PIDGEY,      6
	treemon 20, WURMPLE,     5
	treemon 15, SPINARAK,    6
	treemon 10, VENIPEDE,    7
	db -1

TreeMonSet_Forest:
	treemon 15, WURMPLE,    14
	treemon 10, SILCOON,    15
	treemon 10, CASCOON,    15
	treemon  5, BEAUTIFLY,  18
	treemon  5, DUSTOX,     18
	treemon 15, SPINARAK,   15
	treemon 15, JOLTIK,     15
	treemon 10, VENIPEDE,   15
	treemon 10, HERACROSS,  16
	treemon  5, SCYTHER,    17
	db -1

TreeMonSet_Meadow:
	treemon 20, HOOTHOOT,   17
	treemon 20, PIDGEOTTO,  18
	treemon 20, MANKEY,     17
	treemon 20, TEDDIURSA,  17
	treemon 10, VENIPEDE,   17
	treemon  5, WHIRLIPEDE, 20
	treemon  5, ARIADOS,    20
	db -1

TreeMonSet_City:
	treemon 25, ZUBAT,      19
	treemon 25, FERROSEED,  19
	treemon 20, JOLTIK,     19
	treemon 10, NOCTOWL,    22
	treemon 10, GOLBAT,     22
	treemon 10, HERACROSS,  20
	db -1

TreeMonSet_Lake:
	treemon 20, JOLTIK,     24
	treemon 20, NOCTOWL,    26
	treemon 15, FERROSEED,  24
	treemon 15, WHIRLIPEDE, 25
	treemon 10, GALVANTULA, 28
	treemon 10, SCYTHER,    26
	treemon  5, FERROTHORN, 28
	treemon  5, HERACROSS,  26
	db -1

TreeMonSet_Canyon:
	treemon 25, GLIGAR,     28
	treemon 25, SKORUPI,    28
	treemon 15, LARVESTA,   29
	treemon 15, MANKEY,     28
	treemon 15, PRIMEAPE,   31
	treemon  5, DRAPION,    32
	db -1

TreeMonSet_Highland:
	treemon 20, GOLBAT,     33
	treemon 20, URSARING,   33
	treemon 15, PIDGEOT,    36
	treemon 15, PRIMEAPE,   33
	treemon 10, NOCTOWL,    33
	treemon 10, SCOLIPEDE,  36
	treemon  5, GLISCOR,    35
	treemon  5, SCIZOR,     35
	db -1

TreeMonSet_Summit:
	treemon 25, URSARING,   37
	treemon 15, DRAPION,    37
	treemon 15, GLISCOR,    37
	treemon 10, CROBAT,     38
	treemon 10, FERROTHORN, 37
	treemon 10, GALVANTULA, 37
	treemon  5, VOLCARONA,  40
	treemon  5, ANNIHILAPE, 40
	treemon  3, KLEAVOR,    40
	treemon  2, URSALUNA,   40
	db -1

; Rock Smash sets: same structure; every rock in a mapped area can hold a Pokemon.

RockSmashSet_Cave:
	treemon 25, DRILBUR,    20
	treemon 20, ONIX,       20
	treemon 20, ARON,       20
	treemon 15, DIGLETT_A,  21
	treemon 10, SABLEYE,    22
	treemon 10, SHUCKLE,    22
	db -1

RockSmashSet_Ruins:
	treemon 25, MAGBY,       21
	treemon 25, HOUNDOUR,    21
	treemon 20, DUSKULL,     21
	treemon 10, MISDREAVUS,  22
	treemon 10, SABLEYE,     22
	treemon 10, GROWLITHE_H, 23
	db -1

RockSmashSet_Coast:
	treemon 30, SHUCKLE,    25
	treemon 25, CORSOLA,    25
	treemon 20, MACHOP,     25
	treemon 10, HERACROSS,  27
	treemon 10, OMANYTE,    26
	treemon  5, SKARMORY,   28
	db -1

RockSmashSet_Mountain:
	treemon 25, MACHOP,     25
	treemon 20, ONIX,       26
	treemon 15, PHANPY,     25
	treemon 15, BALTOY,     26
	treemon 10, MACHOKE,    28
	treemon 10, LAIRON,     28
	treemon  5, LARVITAR,   27
	db -1

RockSmashSet_Cliff:
	treemon 25, RHYHORN,    28
	treemon 20, ONIX,       29
	treemon 15, LAIRON,     29
	treemon 15, LILEEP,     28
	treemon 10, OMANYTE,    28
	treemon 10, SHUCKLE,    30
	treemon  5, AERODACTYL, 32
	db -1

RockSmashSet_Glacier:
	treemon 25, SWINUB,       31
	treemon 20, SNORUNT,      31
	treemon 15, SNEASEL,      32
	treemon 15, PILOSWINE,    33
	treemon 10, VULPIX_A,     31
	treemon 10, PUPITAR,      33
	treemon  5, CRABOMINABLE, 34
	db -1
