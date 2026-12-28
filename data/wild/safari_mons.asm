; Wild Pokemon of the Safari Zone's areas during a Safari Game
; (ChooseWildEncounter_Safari in engine/events/safari_zone/wild.asm), apart
; from the Bug-Catching Contest's.
;
; Each area has a list for the morning, the day (and evening) and the night,
; and one each for surfing and for the Old, Good and Super Rods (0 for an
; area with no water). A list may have any number of entries:
;	safari_mon chance (%), SPECIES, min level, max level
; and ends with end_safari_mons, which checks that its chances add up to 100.
; An area that is not listed has no Safari Game encounters. A rod still bites
; as often as the map's fish group says.

MACRO safari_mon
	db \1 ; chance
	dw \2 ; species
	db \3, \4 ; min, max level
	assert \3 <= \4, "safari_mon \2: min level above max level"
	DEF SAFARI_MONS_CHANCE += \1
ENDM

MACRO end_safari_mons
	assert SAFARI_MONS_CHANCE == 100, "a Safari Zone list's chances add up to {d:SAFARI_MONS_CHANCE}, not 100"
	DEF SAFARI_MONS_CHANCE = 0
ENDM

DEF SAFARI_MONS_CHANCE = 0
DEF SAFARI_MON_LENGTH EQU 5
DEF SAFARI_SURF_RATE EQU 8 percent ; per step while surfing

; an area's lists, in order
	const_def
	const SAFARI_LIST_MORN
	const SAFARI_LIST_DAY
	const SAFARI_LIST_NITE
	const SAFARI_LIST_SURF
	const SAFARI_LIST_OLD_ROD
	const SAFARI_LIST_GOOD_ROD
	const SAFARI_LIST_SUPER_ROD
DEF NUM_SAFARI_LISTS EQU const_value

MACRO safari_area
; map, morning, day, night, surf, Old Rod, Good Rod, Super Rod lists
	map_id \1
	dw \2, \3, \4, \5, \6, \7, \8
ENDM

SafariZoneMons:
	safari_area SAFARI_ZONE_AREA_1, .Area1Morn, .Area1Day, .Area1Nite, .Area1Surf, .Area1OldRod, .Area1GoodRod, .Area1SuperRod
	safari_area SAFARI_ZONE_AREA_2, .Area2Morn, .Area2Day, .Area2Nite, 0, 0, 0, 0
	safari_area SAFARI_ZONE_AREA_3, .Area3Morn, .Area3Day, .Area3Nite, .Area3Surf, .Area3OldRod, .Area3GoodRod, .Area3SuperRod
	safari_area SAFARI_ZONE_AREA_4, .Area4Morn, .Area4Day, .Area4Nite, .Area4Surf, .Area4OldRod, .Area4GoodRod, .Area4SuperRod
	db -1 ; end

; Area 1 - Plains
.Area1Morn:
	safari_mon 20, BUNEARY,    19, 19
	safari_mon 20, SKITTY,     21, 21
	safari_mon 15, PIKACHU,    17, 17
	safari_mon 10, TAUROS,     20, 20
	safari_mon 10, SKITTY,     23, 23
	safari_mon 10, DODUO,      18, 18
	safari_mon  5, LOPUNNY,    21, 21
	safari_mon  5, SMEARGLE,   20, 20
	safari_mon  4, MR__MIME,   22, 22
	safari_mon  1, CHANSEY,    24, 24
	end_safari_mons

.Area1Day:
	safari_mon 20, BUNEARY,    19, 19
	safari_mon 20, SKITTY,     21, 21
	safari_mon 15, PIKACHU,    17, 17
	safari_mon 10, TAUROS,     20, 20
	safari_mon 10, HOPPIP,     23, 23
	safari_mon 10, DODUO,      18, 18
	safari_mon  5, LOPUNNY,    21, 21
	safari_mon  5, SMEARGLE,   20, 20
	safari_mon  4, MR__MIME,   22, 22
	safari_mon  1, CHANSEY,    24, 24
	end_safari_mons

.Area1Nite:
	safari_mon 20, SLOWPOKE,   19, 19
	safari_mon 20, MURKROW,    21, 21
	safari_mon 15, PIKACHU,    17, 17
	safari_mon 10, MILTANK,    20, 20
	safari_mon 10, DROWZEE,    23, 23
	safari_mon 10, CLEFAIRY,   18, 18
	safari_mon  5, SLOWBRO,    21, 21
	safari_mon  5, TAUROS,     20, 20
	safari_mon  4, MR__MIME,   22, 22
	safari_mon  1, CHANSEY,    24, 24
	end_safari_mons

.Area1Surf:
	safari_mon 40, MARILL,     20, 22
	safari_mon 30, POLIWAG,    20, 22
	safari_mon 20, SLOWPOKE,   21, 23
	safari_mon  9, POLIWHIRL,  23, 24
	safari_mon  1, AZUMARILL,  24, 24
	end_safari_mons

.Area1OldRod:
	safari_mon 70, MAGIKARP,   15, 18
	safari_mon 30, POLIWAG,    15, 18
	end_safari_mons

.Area1GoodRod:
	safari_mon 40, POLIWAG,    20, 23
	safari_mon 30, MAGIKARP,   20, 23
	safari_mon 20, AZURILL,    20, 23
	safari_mon 10, MARILL,     20, 23
	end_safari_mons

.Area1SuperRod:
	safari_mon 40, POLIWHIRL,  25, 28
	safari_mon 30, AZUMARILL,  25, 28
	safari_mon 20, SLOWBRO,    25, 28
	safari_mon 10, GYARADOS,   25, 28
	end_safari_mons

; Area 2 - Desert
.Area2Morn:
.Area2Day:
	safari_mon 20, NIDORAN_M,  19, 19
	safari_mon 20, NIDORAN_F,  19, 19
	safari_mon 15, PONYTA,     17, 17
	safari_mon 10, DRILBUR,    20, 20
	safari_mon 10, SANDILE,    20, 20
	safari_mon 10, MAGBY,      23, 23
	safari_mon  5, KROKOROK,   22, 22
	safari_mon  5, NATU,       20, 20
	safari_mon  4, ONIX,       23, 23
	safari_mon  1, RAPIDASH,   24, 24
	end_safari_mons

.Area2Nite:
	safari_mon 20, NIDORINO,   19, 19
	safari_mon 20, NIDORINA,   19, 19
	safari_mon 15, HOUNDOUR,   17, 17
	safari_mon 10, DRILBUR,    20, 20
	safari_mon 10, NOCTOWL,    20, 20
	safari_mon 10, MAGBY,      23, 23
	safari_mon  5, KROKOROK,   22, 22
	safari_mon  5, NATU,       20, 20
	safari_mon  4, SANDILE,    23, 23
	safari_mon  1, HOUNDOOM,   24, 24
	end_safari_mons

; Area 3 - Marshland
.Area3Morn:
.Area3Day:
	safari_mon 20, CROAGUNK,   18, 18
	safari_mon 20, BELLSPROUT, 21, 21
	safari_mon 15, MARILL,     17, 17
	safari_mon 10, GRIMER,     21, 21
	safari_mon 10, YANMA,      19, 19
	safari_mon 10, TANGELA,    20, 20
	safari_mon  5, TOXICROAK,  22, 22
	safari_mon  5, WEEPINBELL, 23, 23
	safari_mon  4, SURSKIT,    22, 22
	safari_mon  1, MUK,        25, 25
	end_safari_mons

.Area3Nite:
	safari_mon 20, WOOPER,     18, 18
	safari_mon 20, LOTAD,      21, 21
	safari_mon 15, MARILL,     17, 17
	safari_mon 10, GRIMER,     21, 21
	safari_mon 10, YANMA,      19, 19
	safari_mon 10, MISDREAVUS, 20, 20
	safari_mon  5, QUAGSIRE,   22, 22
	safari_mon  5, LOMBRE,     23, 23
	safari_mon  4, HAUNTER,    22, 22
	safari_mon  1, MUK,        25, 25
	end_safari_mons

.Area3Surf:
	safari_mon 40, WOOPER,     20, 22
	safari_mon 30, LOTAD,      20, 22
	safari_mon 20, QUAGSIRE,   22, 24
	safari_mon  9, LOMBRE,     23, 24
	safari_mon  1, LUDICOLO,   25, 25
	end_safari_mons

.Area3OldRod:
	safari_mon 60, MAGIKARP,   15, 18
	safari_mon 40, WOOPER,     15, 18
	end_safari_mons

.Area3GoodRod:
	safari_mon 40, WOOPER,     20, 23
	safari_mon 30, LOTAD,      20, 23
	safari_mon 20, TYNAMO,     20, 23
	safari_mon 10, MAGIKARP,   20, 23
	end_safari_mons

.Area3SuperRod:
	safari_mon 40, QUAGSIRE,   25, 28
	safari_mon 30, EELEKTRIK,  25, 28
	safari_mon 20, LOMBRE,     25, 28
	safari_mon 10, GYARADOS,   25, 28
	end_safari_mons

; Area 4 - Peaks
.Area4Morn:
.Area4Day:
	safari_mon 20, MACHOP,     19, 19
	safari_mon 20, FOONGUS,    18, 18
	safari_mon 15, ELECTRIKE,  21, 21
	safari_mon 10, GLIGAR,     18, 18
	safari_mon 10, RHYHORN,    19, 19
	safari_mon 10, MACHOKE,    24, 24
	safari_mon  5, AMOONGUSS,  21, 21
	safari_mon  5, MUNCHLAX,   20, 20
	safari_mon  4, URSARING,   22, 22
	safari_mon  1, LARVITAR,   17, 17
	end_safari_mons

.Area4Nite:
	safari_mon 20, MAGNEMITE,  19, 19
	safari_mon 20, FOONGUS,    18, 18
	safari_mon 15, ELECTRIKE,  21, 21
	safari_mon 10, GLIGAR,     18, 18
	safari_mon 10, RHYHORN,    19, 19
	safari_mon 10, MAGNETON,   24, 24
	safari_mon  5, AMOONGUSS,  21, 21
	safari_mon  5, SABLEYE,    20, 20
	safari_mon  4, URSARING,   22, 22
	safari_mon  1, LARVITAR,   17, 17
	end_safari_mons

.Area4Surf:
	safari_mon 40, TENTACOOL,  20, 22
	safari_mon 30, SHELLDER,   20, 22
	safari_mon 20, STARYU,     21, 23
	safari_mon  9, TENTACRUEL, 23, 24
	safari_mon  1, LAPRAS,     25, 25
	end_safari_mons

.Area4OldRod:
	safari_mon 60, MAGIKARP,   15, 18
	safari_mon 40, TENTACOOL,  15, 18
	end_safari_mons

.Area4GoodRod:
	safari_mon 30, SHELLDER,   20, 23
	safari_mon 30, CHINCHOU,   20, 23
	safari_mon 30, HORSEA,     20, 23
	safari_mon 10, CORSOLA,    20, 23
	end_safari_mons

.Area4SuperRod:
	safari_mon 30, LANTURN,    25, 28
	safari_mon 30, SEADRA,     25, 28
	safari_mon 20, CLAUNCHER,  25, 28
	safari_mon 10, CORSOLA,    25, 28
	safari_mon 10, GYARADOS,   25, 28
	end_safari_mons
