LoadWildMonData:
	call _GrassWildmonLookup
	jr c, .copy
	ld hl, wMornEncounterRate
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	jr .done_copy

.copy
	inc hl
	inc hl
	ld de, wMornEncounterRate
	ld bc, 3
	rst CopyBytes
	ld a, [wNiteEncounterRate]
	ld [wEveEncounterRate], a
.done_copy
	call _WaterWildmonLookup
	ld a, 0 ; no-optimize a = 0 (flags used)
	jr nc, .no_copy
	inc hl
	inc hl
	ld a, [hl]
.no_copy
	ld [wWaterEncounterRate], a
	ret

GetTimeOfDayNotEve:
	ld a, [wTimeOfDay]
	cp EVE_F
	ret nz

	call Random
	cp 60 percent
	ld a, DAY_F
	ret c            ; if a < 60% chance, return DAY_F

	ld a, NITE_F     ; otherwise (40% chance), return NITE_F
	ret

FindNest:
; Parameters:
; wNamedObjectIndex: species
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	rst ByteFill
	decoord 0, 0
	ld hl, JohtoGrassWildMons
	call .FindGrass
	ld hl, JohtoWaterWildMons
	jr .FindWater

.FindGrass:
	ld a, [hl]
	cp -1
	ret z
	push hl
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	inc hl
	inc hl
	inc hl
	ld a, NUM_GRASSMON * 3
	call .SearchMapForMon
	jr nc, .next_grass
	ld [de], a
	inc de

.next_grass
	pop hl
	ld bc, GRASS_WILDDATA_LENGTH
	add hl, bc
	jr .FindGrass

.FindWater:
	ld a, [hl]
	cp -1
	ret z
	push hl
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	inc hl
	ld a, NUM_WATERMON
	call .SearchMapForMon
	jr nc, .next_water
	ld [de], a
	inc de

.next_water
	pop hl
	ld bc, WATER_WILDDATA_LENGTH
	add hl, bc
	jr .FindWater

.SearchMapForMon:
	inc hl
.ScanMapLoop:
	push af
	ld a, [wNamedObjectIndex]
	call IsSpeciesAtHL
	jr z, .found
	inc hl
	inc hl
	inc hl
	pop af
	dec a
	jr nz, .ScanMapLoop
	and a
	ret

.found
	pop af
	; fallthrough

.AppendNest:
	push de
	call GetWorldMapLocation
	ld c, a
	hlcoord 0, 0
	ld de, SCREEN_WIDTH * SCREEN_HEIGHT
.AppendNestLoop:
	ld a, [hli]
	cp c
	jr z, .found_nest
	dec de
	ld a, e
	or d
	jr nz, .AppendNestLoop
	ld a, c
	pop de
	scf
	ret

.found_nest
	pop de
	and a
	ret

TryWildEncounter::
if DEF(_DEBUG)
	ldh a, [hJoypadDown]
	and A_BUTTON
	cp A_BUTTON
	jr z, .no_battle ; ignore encounters
endc

	; prevent wild encounters with the Nomad Sigil mod
	farcall CheckNomadSigil
	jr nz, .no_battle ; ignore encounters

; Try to trigger a wild encounter.
	call .EncounterRate
	jr nc, .no_battle
	call ChooseWildEncounter
	jr nz, .no_battle
	call CheckRepelEffect
	jr nc, .no_battle
	xor a
	ret

.no_battle
	xor a ; BATTLETYPE_NORMAL
	ld [wTempWildMonSpecies], a
	ld [wBattleType], a
	ld a, 1
	and a
	ret

.EncounterRate:
	call GetMapEncounterRate
	call ApplyMovementEffectOnEncounterRate
	call ApplyMusicEffectOnEncounterRate
	call ApplyCleanseTagEffectOnEncounterRate
	call Random
	cp b
	ret

ApplyMovementEffectOnEncounterRate::
; Cycling and running double encounter rate.
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	jr z, .double

	ld a, [wPlayerRunning]
	and a
	ret z
.double
	sla b
	ret

GetMapEncounterRate:
	ld hl, wMornEncounterRate
	call CheckOnWater
	ld a, wWaterEncounterRate - wMornEncounterRate
	jr z, .ok
	ld a, [wTimeOfDay]
.ok
	ld c, a
	ld b, 0
	add hl, bc
	ld b, [hl]
	ret

ApplyMusicEffectOnEncounterRate::
; Pokemon March and Ruins of Alph signal double encounter rate.
; Pokemon Lullaby halves encounter rate.
	ld a, [wMapMusic]
	cp MUSIC_POKEMON_MARCH
	jr z, .double
	cp MUSIC_RUINS_OF_ALPH_RADIO
	jr z, .double
	cp MUSIC_POKEMON_LULLABY
	ret nz
	srl b
	ret

.double
	sla b
	ret

ApplyCleanseTagEffectOnEncounterRate::
; Cleanse Tag halves encounter rate.
	ld hl, wPartyMon1Item
	ld de, PARTYMON_STRUCT_LENGTH
	ld a, [wPartyCount]
	ld c, a
.loop
	ld a, [hl]
	cp CLEANSE_TAG
	jr z, .cleansetag
	add hl, de
	dec c
	jr nz, .loop
	ret

.cleansetag
	srl b
	ret

ChooseWildSpawnMon::
; ChooseWildEncounter for the wandering wild Pokémon in map object bc
; (engine/overworld/wild_spawns.asm), whatever the player stands on: from the
; map's water table for one on water (SPRITEMOVEDATA_WILDSPAWN_SWIM), else
; from its land table; in the Bug-Catching Contest, from ContestMons, and in
; a Safari Game, from the area's SafariZoneMons lists. nz if none.
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	jr z, .not_contest
	farjp ChooseWildEncounter_BugContest

.not_contest
	ld hl, MAPOBJECT_MOVEMENT
	add hl, bc
	bit STATUSFLAGS2_SAFARI_GAME_F, a
	ld a, [hl]
	jr z, .not_safari
	farjp ChooseWildSpawnMon_Safari

.not_safari
	cp SPRITEMOVEDATA_WILDSPAWN_SWIM
	jr z, .water
	call _GrassWildmonLookup
	jr nc, ChooseWildEncounter.nowildbattle
	inc hl
	inc hl
	inc hl
	jr ChooseWildEncounter.grass

.water
	call _WaterWildmonLookup
	jr nc, ChooseWildEncounter.nowildbattle
	inc hl
	inc hl
	inc hl
	ld de, WaterMonProbTable
	jr ChooseWildEncounter.watermon

ChooseWildEncounter:
	call LoadWildMonDataPointer
	jr nc, .nowildbattle

	inc hl
	inc hl
	inc hl
	call CheckOnWater
	ld de, WaterMonProbTable
	jr z, .watermon
.grass
	inc hl
	inc hl
	call GetTimeOfDayNotEve
	ld bc, NUM_GRASSMON * WILDMON_SIZE
	rst AddNTimes
	ld de, GrassMonProbTable

.watermon
; hl contains the pointer to the wild mon data, let's save that to the stack
	push hl
.randomloop
	call Random
	cp 100
	jr nc, .randomloop
	inc a ; 1 <= a <= 100
	ld b, a
	ld h, d
	ld l, e
; This next loop chooses which mon to load up.
.prob_bracket_loop
	ld a, [hli]
	cp b
	jr nc, .got_it
	inc hl
	jr .prob_bracket_loop

.got_it
	ld c, [hl]
	ld b, 0
	pop hl
	add hl, bc ; this selects our mon
	ld a, [hli]
	ld b, a

; Check if we buff the wild mon, and by how much (0-3 level variance).
	call Random
	cp 25 percent ; +0: 25% chance
	jr c, .ok
	inc b
	cp 50 percent ; +1: 25%
	jr c, .ok
	inc b
	cp 75 percent ; +2: 25%
	jr c, .ok
	inc b ; +3: 25%
; Store the level
.ok
	ld a, b
	ld [wCurPartyLevel], a
	call GetSpeciesIDFromHL
	ld b, a
	call ValidateTempWildMonSpecies
	jr c, .nowildbattle

	ld a, b
	call IsUnown
	jr nz, .loadwildmon

	ld a, [wUnlockedUnowns]
	and a
	jr z, .nowildbattle

.done
	jr .loadwildmon

.nowildbattle
	ld a, 1
	and a
	ret

.loadwildmon
	ld a, b
	ld [wTempWildMonSpecies], a

.startwildbattle
	xor a
	ret

INCLUDE "data/wild/probabilities.asm"

CheckRepelEffect::
; If there is no active Repel, there's no need to be here.
	ld a, [wRepelEffect]
	and a
	jr z, .encounter
; Get the first Pokemon in your party that isn't fainted.
	ld hl, wPartyMon1HP
	ld bc, PARTYMON_STRUCT_LENGTH - 1
.loop
	ld a, [hli]
	or [hl]
	jr nz, .ok
	add hl, bc
	jr .loop

.ok
; to PartyMonLevel
rept 4
	dec hl
endr

	ld a, [wCurPartyLevel]
	cp [hl]
	jr nc, .encounter
	and a
	ret

.encounter
	scf
	ret

LoadWildMonDataPointer:
	call CheckOnWater
	jr z, _WaterWildmonLookup

HasLandWildMons::
; carry if the map has land wild Pokémon (a swarm's too); hl = their entry
_GrassWildmonLookup:
	ld hl, wSwarmFlags ; check if the alt flag is set
	bit SWARMFLAGS_ALT_SWARM_F, [hl]
	jr z, .check_normal_flag ; if not, then check for the normal swarm flag too
	ld hl, SwarmGrassWildMonsAlt
	jr .cont 
.check_normal_flag
	farcall IsSwarmActive ; skip generating a swarm if the cooldown is over
	jr nc, .no_swarm
	ld hl, SwarmGrassWildMons
.cont
	ld bc, GRASS_WILDDATA_LENGTH
	call _SwarmWildmonCheck
	ret c
.no_swarm
	ld hl, JohtoGrassWildMons
	ld bc, GRASS_WILDDATA_LENGTH
	jr _NormalWildmonOK

HasWaterWildMons::
; carry if the map has water wild Pokémon (a swarm's too); hl = their entry
_WaterWildmonLookup:
	ld hl, SwarmWaterWildMons
	ld bc, WATER_WILDDATA_LENGTH
	call _SwarmWildmonCheck
	ret c
	ld hl, JohtoWaterWildMons
	ld bc, WATER_WILDDATA_LENGTH
	jr _NormalWildmonOK

GrassWildmonsForGuide::
; The Field Guide: carry and hl = the map's JohtoGrassWildMons entry (no swarm)
	ld hl, JohtoGrassWildMons
	ld bc, GRASS_WILDDATA_LENGTH
	jr _NormalWildmonOK

WaterWildmonsForGuide::
; The Field Guide: carry and hl = the map's JohtoWaterWildMons entry (no swarm)
	ld hl, JohtoWaterWildMons
	ld bc, WATER_WILDDATA_LENGTH
	jr _NormalWildmonOK

_SwarmWildmonCheck:
	call CopyCurrMapDE
	ld a, [wSwarmMapGroup]
	cp d
	jr nz, _NoSwarmWildmon
	ld a, [wSwarmMapNumber]
	cp e
	jr nz, _NoSwarmWildmon
	call LookUpWildmonsForMapDE
	jr nc, _NoSwarmWildmon
	scf
	ret

_NoSwarmWildmon:
	and a
	ret

_NormalWildmonOK:
	call CopyCurrMapDE
	jr LookUpWildmonsForMapDE

CopyCurrMapDE:
	ld a, [wMapGroup]
	ld d, a
	ld a, [wMapNumber]
	ld e, a
	ret

LookUpWildmonsForMapDE:
.loop
	push hl
	ld a, [hl]
	inc a
	jr z, .nope
	ld a, d
	cp [hl]
	jr nz, .next
	inc hl
	ld a, e
	cp [hl]
	jr z, .yup

.next
	pop hl
	add hl, bc
	jr .loop

.nope
	pop hl
	and a
	ret

.yup
	pop hl
	scf
	ret

ValidateTempWildMonSpecies:
; a = the wild mon's species ID
	and a
	jr z, .nowildmon ; = 0
	cp MAX_SPECIES_ID + 1
	jr nc, .nowildmon
	and a
	ret

.nowildmon
	scf
	ret

INCLUDE "data/wild/johto_grass.asm"
INCLUDE "data/wild/johto_water.asm"
INCLUDE "data/wild/swarm_grass.asm"
INCLUDE "data/wild/swarm_grass_alt.asm"
INCLUDE "data/wild/swarm_water.asm"
