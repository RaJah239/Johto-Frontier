MACRO fishmon
; chance, 16-bit species (0: TimeFishGroups), level (or TimeFishGroups index)
	db \1
	dw \2
	db \3
ENDM

MACRO fishtimegroup
; chance, TimeFishGroups index (species 0)
	db \1
	dw 0
	db \2
ENDM

MACRO timefishgroup
; day species, level, nite species, level
	dw \1
	db \2
	dw \3
	db \4
ENDM

MACRO fishgroup
; chance, old rod, good rod, super rod
	db \1
	dw \2, \3, \4
ENDM

FishGroups:
; entries correspond to FISHGROUP_* constants
	table_width FISHGROUP_DATA_LENGTH, FishGroups
	fishgroup 50 percent + 1, .Shore_Old,            .Shore_Good,            .Shore_Super
	fishgroup 50 percent + 1, .Ocean_Old,            .Ocean_Good,            .Ocean_Super
	fishgroup 50 percent + 1, .Lake_Old,             .Lake_Good,             .Lake_Super
	fishgroup 50 percent + 1, .Pond_Old,             .Pond_Good,             .Pond_Super
	fishgroup 50 percent + 1, .FEEBAS_Old,           .FEEBAS_Good,           .FEEBAS_Super
	fishgroup 50 percent + 1, .FEEBAS_Swarm_Old,     .Feebas_Swarm_Good,     .Feebas_Swarm_Super
	fishgroup 50 percent + 1, .Remoraid_Swarm_Old,   .Remoraid_Swarm_Good,   .Remoraid_Swarm_Super
	fishgroup 50 percent + 1, .Gyarados_Old,         .Gyarados_Good,         .Gyarados_Super
	fishgroup 50 percent + 1, .FEEBAS_2_Old,         .FEEBAS_2_Good,         .FEEBAS_2_Super
	fishgroup 50 percent + 1, .WhirlIslands_Old,     .WhirlIslands_Good,     .WhirlIslands_Super
	fishgroup 50 percent + 1, .FEEBAS_Old,           .Feebas_Good,           .Feebas_Super
	fishgroup 50 percent + 1, .Remoraid_Old,         .Remoraid_Good,         .Remoraid_Super
	fishgroup 50 percent + 1, .FEEBAS_NoSwarm_Old,   .Feebas_NoSwarm_Good,   .Feebas_NoSwarm_Super
	assert_table_length NUM_FISHGROUPS

.Shore_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     FEEBAS,     10
.Shore_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     FEEBAS,     20
	fishmon  90 percent + 1, FEEBAS,     20
	fishtimegroup 100 percent,     0
.Shore_Super:
	fishmon  40 percent,     FEEBAS,     40
	fishtimegroup  70 percent,     1
	fishmon  90 percent + 1, FEEBAS,     40
	fishmon 100 percent,     MAGIKARP,   40

.Ocean_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     TENTACOOL,  10
.Ocean_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     TENTACOOL,  20
	fishmon  90 percent + 1, CHINCHOU,   20
	fishtimegroup 100 percent,     2
.Ocean_Super:
	fishmon  40 percent,     CHINCHOU,   40
	fishtimegroup  70 percent,     3
	fishmon  90 percent + 1, TENTACRUEL, 40
	fishmon 100 percent,     LANTURN,    40

.Lake_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     FEEBAS,    10
.Lake_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     FEEBAS,    20
	fishmon  90 percent + 1, FEEBAS,    20
	fishtimegroup 100 percent,     4
.Lake_Super:
	fishmon  40 percent,     FEEBAS,    40
	fishtimegroup  70 percent,     5
	fishmon  90 percent + 1, MAGIKARP,   40
	fishmon 100 percent,     FEEBAS,    40

.Pond_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     FEEBAS,    10
.Pond_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     FEEBAS,    20
	fishmon  90 percent + 1, FEEBAS,    20
	fishtimegroup 100 percent,     6
.Pond_Super:
	fishmon  40 percent,     FEEBAS,    40
	fishtimegroup  70 percent,     7
	fishmon  90 percent + 1, MAGIKARP,   40
	fishmon 100 percent,     FEEBAS,    40

.FEEBAS_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     MAGIKARP,   10
.FEEBAS_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     MAGIKARP,   20
	fishmon  90 percent + 1, MAGIKARP,   20
	fishtimegroup 100 percent,     8
.FEEBAS_Super:
	fishmon  40 percent,     MAGIKARP,   40
	fishtimegroup  70 percent,     9
	fishmon  90 percent + 1, MAGIKARP,   40
	fishmon 100 percent,     FEEBAS,  40

.FEEBAS_Swarm_Old:
	fishmon  70 percent + 1, MAGIKARP,   5
	fishmon  85 percent + 1, MAGIKARP,   5
	fishmon 100 percent,     FEEBAS,     5
.Feebas_Swarm_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     FEEBAS,     20
	fishmon  90 percent + 1, FEEBAS,     20
	fishtimegroup 100 percent,     10
.Feebas_Swarm_Super:
	fishmon  40 percent,     FEEBAS,     40
	fishtimegroup  70 percent,     11
	fishmon  90 percent + 1, FEEBAS,     40
	fishmon 100 percent,     FEEBAS,     40

.Remoraid_Swarm_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     FEEBAS,   10
.Remoraid_Swarm_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     FEEBAS,   20
	fishmon  90 percent + 1, FEEBAS,   20
	fishtimegroup 100 percent,     12
.Remoraid_Swarm_Super:
	fishmon  40 percent,     FEEBAS,   40
	fishtimegroup  70 percent,     13
	fishmon  90 percent + 1, FEEBAS,   40
	fishmon 100 percent,     FEEBAS,   40

.Gyarados_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     MAGIKARP,   10
.Gyarados_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     MAGIKARP,   20
	fishmon  90 percent + 1, MAGIKARP,   20
	fishtimegroup 100 percent,     14
.Gyarados_Super:
	fishmon  40 percent,     MAGIKARP,   40
	fishtimegroup  70 percent,     15
	fishmon  90 percent + 1, MAGIKARP,   40
	fishmon 100 percent,     MAGIKARP,   40

.FEEBAS_2_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     MAGIKARP,   10
.FEEBAS_2_Good:
	fishmon  35 percent,     MAGIKARP,   10
	fishmon  70 percent,     MAGIKARP,   10
	fishmon  90 percent + 1, MAGIKARP,   10
	fishtimegroup 100 percent,     16
.FEEBAS_2_Super:
	fishmon  40 percent,     MAGIKARP,   10
	fishtimegroup  70 percent,     17
	fishmon  90 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     FEEBAS,  10

.WhirlIslands_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     FEEBAS,     10
.WhirlIslands_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     FEEBAS,     20
	fishmon  90 percent + 1, FEEBAS,     20
	fishtimegroup 100 percent,     18
.WhirlIslands_Super:
	fishmon  40 percent,     FEEBAS,     40
	fishtimegroup  70 percent,     19
	fishmon  90 percent + 1, MAGIKARP,   40
	fishmon 100 percent,     SEADRA,     40

.FEEBAS_NoSwarm_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     TENTACOOL,  10
.Feebas_NoSwarm_Good:
.Feebas_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     TENTACOOL,  20
	fishmon  90 percent + 1, TENTACOOL,  20
	fishtimegroup 100 percent,     20
.Feebas_NoSwarm_Super:
.Feebas_Super:
	fishmon  40 percent,     TENTACOOL,  40
	fishtimegroup  70 percent,     21
	fishmon  90 percent + 1, MAGIKARP,   40
	fishmon 100 percent,     FEEBAS,     40

.Remoraid_Old:
	fishmon  70 percent + 1, MAGIKARP,   10
	fishmon  85 percent + 1, MAGIKARP,   10
	fishmon 100 percent,     FEEBAS,    10
.Remoraid_Good:
	fishmon  35 percent,     MAGIKARP,   20
	fishmon  70 percent,     FEEBAS,    20
	fishmon  90 percent + 1, FEEBAS,    20
	fishtimegroup 100 percent,     6
.Remoraid_Super:
	fishmon  40 percent,     FEEBAS,    40
	fishtimegroup  70 percent,     7
	fishmon  90 percent + 1, MAGIKARP,   40
	fishmon 100 percent,     FEEBAS,   40

TimeFishGroups:
	;  day              nite
	timefishgroup CORSOLA,    20,  STARYU,     20 ; 0
	timefishgroup CORSOLA,    40,  STARYU,     40 ; 1
	timefishgroup FEEBAS,    20,  FEEBAS,    20 ; 2
	timefishgroup FEEBAS,    40,  FEEBAS,    40 ; 3
	timefishgroup FEEBAS,    20,  FEEBAS,    20 ; 4
	timefishgroup FEEBAS,    40,  FEEBAS,    40 ; 5
	timefishgroup FEEBAS,     20,   FEEBAS,    20 ; 6
	timefishgroup FEEBAS,     40,   FEEBAS,    40 ; 7
	timefishgroup FEEBAS,    20,  FEEBAS,    20 ; 8
	timefishgroup FEEBAS,    40,  FEEBAS,    40 ; 9
	timefishgroup FEEBAS,     20,  FEEBAS,     20 ; 10
	timefishgroup FEEBAS,     40,  FEEBAS,     40 ; 11
	timefishgroup FEEBAS,   20,  FEEBAS,   20 ; 12
	timefishgroup FEEBAS,   40,  FEEBAS,   40 ; 13
	timefishgroup GYARADOS,   20,  GYARADOS,   20 ; 14
	timefishgroup GYARADOS,   40,  GYARADOS,   40 ; 15
	timefishgroup FEEBAS,    10,  FEEBAS,    10 ; 16
	timefishgroup FEEBAS,    10,  FEEBAS,    10 ; 17
	timefishgroup STARYU,     20,  STARYU,     20 ; 18
	timefishgroup STARYU,     40,  STARYU,     40 ; 19
	timefishgroup TENTACOOL,  20,  TENTACOOL,  20 ; 20
	timefishgroup TENTACOOL,  40,  TENTACOOL,  40 ; 21

FishGroups_Names::
 	table_width 2, FishGroups_Names
 	dw Group1_Name
 	dw Group2_Name
 	dw Group3_Name
 	dw Group4_Name
 	dw Group5_Name
 	dw Group6_Name
 	dw Group7_Name
 	dw Group8_Name
 	dw Group9_Name
 	dw Group10_Name
 	dw Group11_Name
 	dw Group12_Name
 	dw Group13_Name
 	assert_table_length NUM_FISHGROUPS ; (13, NONE is not included in the count)
 
 Group1_Name:  db " Shore@"
 Group2_Name:  db " Ocean@"
 Group3_Name:  db " Lake@"
 Group4_Name:  db " Pond@"
 Group5_Name:  db " Feebas@"
 Group6_Name:  db " Swarm 1@"
 Group7_Name:  db " Swarm 2@"
 Group8_Name:  db " Gyarados@"
 Group9_Name:  db " Route 17@"
 Group10_Name: db " Whirl@"
 Group11_Name: db " Feebas@"
 Group12_Name: db " Swarm@"
 Group13_Name: db " Route 15@"
 
 GetFishGroupName:
 ; given fishing group num in 'a'
 ; return str ptr in 'de'
 	dec a
 	add a ; doubles the index since ptrs are 2 bytes
 	ld hl, FishGroups_Names
 	ld d, 0
 	ld e, a
 	add hl, de
 	ld e, [hl]
 	inc hl
 	ld d, [hl]
 	ret
 
 GetMapsFishGroup::
 	dec d ; map num
 	dec e ; map group
 	push de
 	ld d, 0
 	; 'e' is the map group
 	ld hl, MapGroupPointers
 	add hl, de ; since ptrs are 2 bytes, double the index
 	add hl, de
 	ld a, BANK(MapGroupPointers)
 	call GetFarWord
 	pop de
 	ld a, d ; map num becomes the index, do the same as map group
 	ld bc, MAP_LENGTH
 	; hl is pointing to map group ptr
 	call AddNTimes ;  Add bc * a to hl.
 	; fish group is the very last byte in the entry
 	ld bc, MAP_LENGTH - 1
 	add hl, bc
 	ld a, BANK(MapGroupPointers)
 	call GetFarByte
 	; ld a, [hl] ; fishing group
 	cp FISHGROUP_NONE
	jr nz, GetFishGroupName
 	; ptr to fishgroup name is in de
 .fishgroup_none
 	xor a
 	ld d, a
 	ld e, a
 	ret
 
 ; GetNextMapName_FishGroup:
 ; given: Fish group
 ; given: page number + num already printed
 ; calculate the map number of next map entry with that fishing group
 ; get map name based on map index
 ; return: map name ptr in 'de'
