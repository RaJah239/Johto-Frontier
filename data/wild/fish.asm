MACRO fish_entry
	db \1 ; cumulative chance
	dw \2 ; global species, zero selects time table
	db \3 ; level or time-table index
ENDM
MACRO time_fish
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
	fishgroup 75 percent + 1, .Shore_Old,            .Shore_Good,            .Shore_Super
	fishgroup 75 percent + 1, .Ocean_Old,            .Ocean_Good,            .Ocean_Super
	fishgroup 75 percent + 1, .Lake_Old,             .Lake_Good,             .Lake_Super
	fishgroup 75 percent + 1, .Pond_Old,             .Pond_Good,             .Pond_Super
	fishgroup 75 percent + 1, .FEEBAS_Old,           .FEEBAS_Good,           .FEEBAS_Super
	fishgroup 75 percent + 1, .FEEBAS_Swarm_Old,     .Feebas_Swarm_Good,     .Feebas_Swarm_Super
	fishgroup 75 percent + 1, .Remoraid_Swarm_Old,   .Remoraid_Swarm_Good,   .Remoraid_Swarm_Super
	fishgroup 75 percent + 1, .Gyarados_Old,         .Gyarados_Good,         .Gyarados_Super
	fishgroup 75 percent + 1, .FEEBAS_2_Old,         .FEEBAS_2_Good,         .FEEBAS_2_Super
	fishgroup 75 percent + 1, .WhirlIslands_Old,     .WhirlIslands_Good,     .WhirlIslands_Super
	fishgroup 75 percent + 1, .FEEBAS_Old,           .Feebas_Good,           .Feebas_Super
	fishgroup 75 percent + 1, .Remoraid_Old,         .Remoraid_Good,         .Remoraid_Super
	fishgroup 75 percent + 1, .FEEBAS_NoSwarm_Old,   .Feebas_NoSwarm_Good,   .Feebas_NoSwarm_Super
	assert_table_length NUM_FISHGROUPS

.Shore_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, FEEBAS, 10
.Shore_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, FEEBAS, 20
	fish_entry 90 percent + 1, FEEBAS, 20
	fish_entry 100 percent, 0, 0
.Shore_Super:
	fish_entry 40 percent, FEEBAS, 40
	fish_entry 70 percent, 0, 1
	fish_entry 90 percent + 1, FEEBAS, 40
	fish_entry 100 percent, MAGIKARP, 40

.Ocean_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, TENTACOOL, 10
.Ocean_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, TENTACOOL, 20
	fish_entry 90 percent + 1, CHINCHOU, 20
	fish_entry 100 percent, 0, 2
.Ocean_Super:
	fish_entry 40 percent, CHINCHOU, 40
	fish_entry 70 percent, 0, 3
	fish_entry 90 percent + 1, TENTACRUEL, 40
	fish_entry 100 percent, LANTURN, 40

.Lake_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, FEEBAS, 10
.Lake_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, FEEBAS, 20
	fish_entry 90 percent + 1, FEEBAS, 20
	fish_entry 100 percent, 0, 4
.Lake_Super:
	fish_entry 40 percent, FEEBAS, 40
	fish_entry 70 percent, 0, 5
	fish_entry 90 percent + 1, MAGIKARP, 40
	fish_entry 100 percent, FEEBAS, 40

.Pond_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, FEEBAS, 10
.Pond_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, FEEBAS, 20
	fish_entry 90 percent + 1, FEEBAS, 20
	fish_entry 100 percent, 0, 6
.Pond_Super:
	fish_entry 40 percent, FEEBAS, 40
	fish_entry 70 percent, 0, 7
	fish_entry 90 percent + 1, MAGIKARP, 40
	fish_entry 100 percent, FEEBAS, 40

.FEEBAS_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, MAGIKARP, 10
.FEEBAS_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, MAGIKARP, 20
	fish_entry 90 percent + 1, MAGIKARP, 20
	fish_entry 100 percent, 0, 8
.FEEBAS_Super:
	fish_entry 40 percent, MAGIKARP, 40
	fish_entry 70 percent, 0, 9
	fish_entry 90 percent + 1, MAGIKARP, 40
	fish_entry 100 percent, FEEBAS, 40

.FEEBAS_Swarm_Old:
	fish_entry 70 percent + 1, MAGIKARP, 5
	fish_entry 85 percent + 1, MAGIKARP, 5
	fish_entry 100 percent, FEEBAS, 5
.Feebas_Swarm_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, FEEBAS, 20
	fish_entry 90 percent + 1, FEEBAS, 20
	fish_entry 100 percent, 0, 10
.Feebas_Swarm_Super:
	fish_entry 40 percent, FEEBAS, 40
	fish_entry 70 percent, 0, 11
	fish_entry 90 percent + 1, FEEBAS, 40
	fish_entry 100 percent, FEEBAS, 40

.Remoraid_Swarm_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, FEEBAS, 10
.Remoraid_Swarm_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, FEEBAS, 20
	fish_entry 90 percent + 1, FEEBAS, 20
	fish_entry 100 percent, 0, 12
.Remoraid_Swarm_Super:
	fish_entry 40 percent, FEEBAS, 40
	fish_entry 70 percent, 0, 13
	fish_entry 90 percent + 1, FEEBAS, 40
	fish_entry 100 percent, FEEBAS, 40

.Gyarados_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, MAGIKARP, 10
.Gyarados_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, MAGIKARP, 20
	fish_entry 90 percent + 1, MAGIKARP, 20
	fish_entry 100 percent, 0, 14
.Gyarados_Super:
	fish_entry 40 percent, MAGIKARP, 40
	fish_entry 70 percent, 0, 15
	fish_entry 90 percent + 1, MAGIKARP, 40
	fish_entry 100 percent, MAGIKARP, 40

.FEEBAS_2_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, MAGIKARP, 10
.FEEBAS_2_Good:
	fish_entry 35 percent, MAGIKARP, 10
	fish_entry 70 percent, MAGIKARP, 10
	fish_entry 90 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, 0, 16
.FEEBAS_2_Super:
	fish_entry 40 percent, MAGIKARP, 10
	fish_entry 70 percent, 0, 17
	fish_entry 90 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, FEEBAS, 10

.WhirlIslands_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, FEEBAS, 10
.WhirlIslands_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, FEEBAS, 20
	fish_entry 90 percent + 1, FEEBAS, 20
	fish_entry 100 percent, 0, 18
.WhirlIslands_Super:
	fish_entry 40 percent, FEEBAS, 40
	fish_entry 70 percent, 0, 19
	fish_entry 90 percent + 1, MAGIKARP, 40
	fish_entry 100 percent, SEADRA, 40

.FEEBAS_NoSwarm_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, TENTACOOL, 10
.Feebas_NoSwarm_Good:
.Feebas_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, TENTACOOL, 20
	fish_entry 90 percent + 1, TENTACOOL, 20
	fish_entry 100 percent, 0, 20
.Feebas_NoSwarm_Super:
.Feebas_Super:
	fish_entry 40 percent, TENTACOOL, 40
	fish_entry 70 percent, 0, 21
	fish_entry 90 percent + 1, MAGIKARP, 40
	fish_entry 100 percent, FEEBAS, 40

.Remoraid_Old:
	fish_entry 70 percent + 1, MAGIKARP, 10
	fish_entry 85 percent + 1, MAGIKARP, 10
	fish_entry 100 percent, FEEBAS, 10
.Remoraid_Good:
	fish_entry 35 percent, MAGIKARP, 20
	fish_entry 70 percent, FEEBAS, 20
	fish_entry 90 percent + 1, FEEBAS, 20
	fish_entry 100 percent, 0, 6
.Remoraid_Super:
	fish_entry 40 percent, FEEBAS, 40
	fish_entry 70 percent, 0, 7
	fish_entry 90 percent + 1, MAGIKARP, 40
	fish_entry 100 percent, FEEBAS, 40

TimeFishGroups:
	;  day              nite
	time_fish CORSOLA,    20,  STARYU,     20 ; 0
	time_fish CORSOLA,    40,  STARYU,     40 ; 1
	time_fish FEEBAS,    20,  FEEBAS,    20 ; 2
	time_fish FEEBAS,    40,  FEEBAS,    40 ; 3
	time_fish FEEBAS,    20,  FEEBAS,    20 ; 4
	time_fish FEEBAS,    40,  FEEBAS,    40 ; 5
	time_fish FEEBAS,     20,   FEEBAS,    20 ; 6
	time_fish FEEBAS,     40,   FEEBAS,    40 ; 7
	time_fish FEEBAS,    20,  FEEBAS,    20 ; 8
	time_fish FEEBAS,    40,  FEEBAS,    40 ; 9
	time_fish FEEBAS,     20,  FEEBAS,     20 ; 10
	time_fish FEEBAS,     40,  FEEBAS,     40 ; 11
	time_fish FEEBAS,   20,  FEEBAS,   20 ; 12
	time_fish FEEBAS,   40,  FEEBAS,   40 ; 13
	time_fish GYARADOS,   20,  GYARADOS,   20 ; 14
	time_fish GYARADOS,   40,  GYARADOS,   40 ; 15
	time_fish FEEBAS,    10,  FEEBAS,    10 ; 16
	time_fish FEEBAS,    10,  FEEBAS,    10 ; 17
	time_fish STARYU,     20,  STARYU,     20 ; 18
	time_fish STARYU,     40,  STARYU,     40 ; 19
	time_fish TENTACOOL,  20,  TENTACOOL,  20 ; 20
	time_fish TENTACOOL,  40,  TENTACOOL,  40 ; 21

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
