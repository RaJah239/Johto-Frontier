RunMapSetupScript::
	newfarcall InitPartyFollower
	ldh a, [hMapEntryMethod]
	and $f
	dec a
	ld c, a
	ld b, 0
	ld hl, MapSetupScripts
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp ReadMapSetupScript

INCLUDE "data/maps/setup_scripts.asm"

ReadMapSetupScript:
.loop
	ld a, [hli]
	cp -1 ; end?
	ret z

	push hl

	ld c, a
	ld b, 0
	ld hl, MapSetupCommands
	add hl, bc
	add hl, bc
	add hl, bc

	; bank
	ld b, [hl]
	inc hl

	; address
	ld a, [hli]
	ld h, [hl]
	ld l, a

	; Bit 7 of the bank indicates a parameter.
	; This is left unused.
	bit 7, b
	jr z, .go

	pop de
	ld a, [de]
	ld c, a
	inc de
	push de

.go
	ld a, b
	and $7f
	rst FarCall

	pop hl
	jr .loop

INCLUDE "data/maps/setup_script_pointers.asm"

EnableTextAcceleration:
	xor a
	ld [wDisableTextAcceleration], a
	ret

ActivateMapAnims:
	ld a, TRUE
	ldh [hMapAnims], a
	ret

SuspendMapAnims:
	xor a ; FALSE
	ldh [hMapAnims], a
	ret

LoadMapObjects:
	farcall RegrowItemsIfReady ; before the object masks read the tree flags
	call HandleAutoBicycle
	newfarcall ClearWildSpawns
	ld a, MAPCALLBACK_OBJECTS
	call RunMapCallback
	farcall LoadObjectMasks
	newfarcall SpawnWildMons
	farcall InitializeVisibleSprites
	; Map callbacks can override the default weather.
	newfarcall SetCurrentWeather
	newfarcall SelectWeatherObjPalette
	farjp LoadWeatherGraphics

GetTableMapWeather:
; Picks the current map's weather from MapWeatherTable for the time of day,
; every weather in the list being equally likely. Returns it in a with carry
; set, or nc if the map isn't in the table.
	ld hl, MapWeatherTable
.find_map
	ld a, [hli]
	cp -1
	jr z, .not_listed
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [wMapGroup]
	cp b
	jr nz, .next_map
	ld a, [wMapNumber]
	cp c
	jr z, .found
.next_map
	call .SkipList ; morning/day
	call .SkipList ; evening/night
	jr .find_map

.not_listed
	and a
	ret

.found
	ld a, [wTimeOfDay]
	cp NITE_F
	jr c, .pick ; morning/day list first
	call .SkipList
.pick
	push hl
	ld c, 0
.count
	ld a, [hli]
	cp -1
	jr z, .counted
	inc c
	jr .count

.counted
	pop hl
; a single-weather list is fixed and ignores the weather chain
	ld a, c
	dec a
	jr z, .roll
	push hl
	push bc
	call ChainMapWeather
	pop bc
	pop hl
	ret c
.roll
	call Random
.modulo
	sub c
	jr nc, .modulo
	add c
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	scf
	ret

.SkipList:
	ld a, [hli]
	cp -1
	jr nz, .SkipList
	ret

ChainMapWeather:
; Arriving on foot or rerolling in place (wWeatherChain is 1 << 1) from
; any weather: 50% the same weather if the -1-terminated list at hl has it
; (and sun only before evening), otherwise clear. Returns the weather in a
; with carry set, or nc to roll normally.
	ld a, [wWeatherChain]
	cp 1 << 1
	jr nz, .no_chain
	ld a, [wGroupWeather]
	and a ; WEATHER_NONE: roll normally
	ret z
	ld b, a
	call Random
	cp 50 percent
	jr nc, .clear
	ld a, b
	cp WEATHER_SUN
	jr nz, .find
	ld a, [wTimeOfDay]
	cp NITE_F
	jr nc, .clear
.find
	ld a, [hli]
	cp -1
	jr z, .clear
	cp b
	jr nz, .find
	scf
	ret

.clear
	xor a ; WEATHER_NONE
	scf
	ret

.no_chain
	and a
	ret

; weathers the weather chain can keep on maps outside MapWeatherTable
CherrygroveChainWeather:
	db WEATHER_CHERRY_BLOSSOMS
DefaultChainWeather:
	db WEATHER_RAIN, WEATHER_SUN, -1

; map specific weather
MapWeatherTable:
; map group, map, then two weather lists: morning/day and evening/night,
; each ended by -1. All of a list's weathers are equally likely.
	db GROUP_BATTLE_PLAZA, MAP_BATTLE_PLAZA
	db WEATHER_NONE, WEATHER_RAIN, WEATHER_SUN, WEATHER_SNOW, WEATHER_SANDSTORM, WEATHER_CHERRY_BLOSSOMS, -1
	db WEATHER_NONE, WEATHER_RAIN, WEATHER_SNOW, WEATHER_SANDSTORM, WEATHER_CHERRY_BLOSSOMS, -1
	db GROUP_NATIONAL_PARK, MAP_NATIONAL_PARK
	db WEATHER_SUN, -1
	db WEATHER_RAIN, WEATHER_NONE, -1
	db GROUP_NATIONAL_PARK_BUG_CONTEST, MAP_NATIONAL_PARK_BUG_CONTEST
	db WEATHER_SUN, -1
	db WEATHER_RAIN, WEATHER_NONE, -1
	db GROUP_ROUTE_5, MAP_ROUTE_5
	db WEATHER_RAIN, -1
	db WEATHER_RAIN, -1
	db GROUP_ROUTE_17, MAP_ROUTE_17
	db WEATHER_RAIN, -1
	db WEATHER_RAIN, -1
	db GROUP_LAKE_OF_RAGE, MAP_LAKE_OF_RAGE
	db WEATHER_RAIN, -1
	db WEATHER_RAIN, -1
	db GROUP_ROUTE_18, MAP_ROUTE_18
	db WEATHER_RAIN, WEATHER_SUN, WEATHER_NONE, WEATHER_SNOW, -1
	db WEATHER_RAIN, WEATHER_NONE, WEATHER_SNOW, -1
	db GROUP_ROUTE_19, MAP_ROUTE_19
	db WEATHER_NONE, WEATHER_RAIN, WEATHER_SUN, WEATHER_SANDSTORM, -1
	db WEATHER_RAIN, WEATHER_SANDSTORM, WEATHER_NONE, -1
	db GROUP_ROUTE_20, MAP_ROUTE_20
	db WEATHER_NONE, WEATHER_RAIN, WEATHER_SUN, WEATHER_SANDSTORM, -1
	db WEATHER_RAIN, WEATHER_SANDSTORM, WEATHER_NONE, -1
	db GROUP_AZALEA_TOWN, MAP_AZALEA_TOWN
	db WEATHER_RAIN, -1
	db WEATHER_RAIN, -1
	db GROUP_SILVER_CAVE_OUTSIDE, MAP_SILVER_CAVE_OUTSIDE
	db WEATHER_SUN, WEATHER_RAIN, WEATHER_SNOW, WEATHER_SANDSTORM, WEATHER_NONE, -1
	db WEATHER_RAIN, WEATHER_SNOW, WEATHER_SANDSTORM, WEATHER_NONE, -1
	db GROUP_SILVER_CAVE_UPPER_MOUNTAINSIDE, MAP_SILVER_CAVE_UPPER_MOUNTAINSIDE
	db WEATHER_SNOW, -1
	db WEATHER_SNOW, -1
	db GROUP_SAFARI_ZONE_AREA_2, MAP_SAFARI_ZONE_AREA_2 ; Desert
	db WEATHER_SANDSTORM, WEATHER_SUN, WEATHER_NONE, -1
	db WEATHER_NONE, WEATHER_SANDSTORM, WEATHER_RAIN, -1
	db GROUP_SAFARI_ZONE_AREA_3, MAP_SAFARI_ZONE_AREA_3 ; Marshland
	db WEATHER_RAIN, -1
	db WEATHER_RAIN, -1
	db -1 ; end

; The weather is re-rolled on a new outdoor map and every ten minutes
; spent in the same area. Building visits retain the outdoor roll.
HandleMapDefaultWeather:
; only walking arrivals (doors, gates, connections) keep the weather chain
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_DOOR
	jr z, .walked
	cp MAPSETUP_CONNECTION
	jr z, .walked
	ld hl, wWeatherChain
	set 0, [hl]
.walked
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetMapEnvironment
	cp ROUTE
	jr z, .outdoor
	cp TOWN
	jr z, .outdoor
; buildings are clear; the outdoor weather is remembered for
; when you head back outside.
	cp CAVE
	ld a, WEATHER_NONE
	jr nz, .indoor_done
	ld hl, wWeatherChain
	set 0, [hl]
; every floor of Ice Path is misty
	assert GROUP_ICE_PATH_B1F == GROUP_ICE_PATH_1F && \
		GROUP_ICE_PATH_B2F_MAHOGANY_SIDE == GROUP_ICE_PATH_1F && \
		GROUP_ICE_PATH_B2F_BLACKTHORN_SIDE == GROUP_ICE_PATH_1F && \
		GROUP_ICE_PATH_B3F == GROUP_ICE_PATH_1F
	assert MAP_ICE_PATH_B1F == MAP_ICE_PATH_1F + 1 && \
		MAP_ICE_PATH_B2F_MAHOGANY_SIDE == MAP_ICE_PATH_1F + 2 && \
		MAP_ICE_PATH_B2F_BLACKTHORN_SIDE == MAP_ICE_PATH_1F + 3 && \
		MAP_ICE_PATH_B3F == MAP_ICE_PATH_1F + 4
	ld a, [wMapGroup]
	cp GROUP_ICE_PATH_1F
	jr nz, .no_cave_weather
	ld a, [wMapNumber]
	sub MAP_ICE_PATH_1F
	cp MAP_ICE_PATH_B3F - MAP_ICE_PATH_1F + 1
	ld a, WEATHER_MIST
	jr c, .indoor_done
.no_cave_weather
	xor a ; WEATHER_NONE
.indoor_done
	jmp .done_weather

.outdoor
; re-roll only when this is a different outdoor map than the
; last one, so the weather is stable across a building visit.
	ld a, [wMapGroup]
	ld hl, wLastWeatherMapGroup
	cp [hl]
	jr nz, .roll_weather
	ld a, [wMapNumber]
	ld hl, wLastWeatherMapNumber
	cp [hl]
	jmp z, .same_map_weather
.roll_weather
	ld a, [wMapGroup]
	ld [wLastWeatherMapGroup], a
	ld a, [wMapNumber]
	ld [wLastWeatherMapNumber], a
	ld hl, wWeatherChain
	set 1, [hl]
	call .RollMapWeather
	xor a ; a fresh roll restarts the chain
	ld [wWeatherChain], a
	ld a, WEATHER_REROLL_SECONDS & $ff
	ld [wWeatherRerollSeconds], a
	ld a, WEATHER_REROLL_SECONDS >> 8
	ld [wWeatherRerollSeconds + 1], a
	jr .same_map_weather

.RollMapWeather:
; Tin Tower Roof is always sunny before evening.
	ld a, [wMapGroup]
	cp GROUP_TIN_TOWER_ROOF
	jr nz, .cherrygrove
	ld a, [wMapNumber]
	cp MAP_TIN_TOWER_ROOF
	jr nz, .cherrygrove
	ld a, [wTimeOfDay]
	cp NITE_F
	jr nc, .normal_roll
	ld a, WEATHER_SUN
	jr .save_group

.cherrygrove
; Cherrygrove City: 25% each of rain, sun, clear and cherry blossoms.
	ld a, [wMapGroup]
	cp GROUP_CHERRYGROVE_CITY
	jr nz, .normal_roll
	ld a, [wMapNumber]
	cp MAP_CHERRYGROVE_CITY
	jr nz, .normal_roll
	ld hl, CherrygroveChainWeather
	call ChainMapWeather
	jr c, .save_group
	call Random
	and %11
	jr z, .rain
	dec a
	jr z, .sun
	dec a
	jr z, .none
	ld a, WEATHER_CHERRY_BLOSSOMS
	jr .save_group

.normal_roll
; maps in MapWeatherTable pick from their own weather lists
	call GetTableMapWeather
	jr c, .save_group
	ld hl, DefaultChainWeather
	call ChainMapWeather
	jr c, .save_group
; other outdoor maps: 35% rain, 35% sun, 30% clear.
	call Random
	cp 35 percent ; 35% for rain
	jr c, .rain
	cp 70 percent ; 35% for sun
	jr c, .sun
.none ; 30% no weather
	ld a, WEATHER_NONE
	jr .save_group

.rain
	ld a, WEATHER_RAIN
	jr .save_group

.sun
	ld a, [wTimeOfDay]
	cp NITE_F
	jr nc, .RollMapWeather
	ld a, WEATHER_SUN
.save_group
	ld [wGroupWeather], a
	ret

.same_map_weather
; Apply the map's weather; sun clears in the evening and at night.
	call .GetGroupWeather
	jr .done_weather

.GetGroupWeather:
	ld a, [wGroupWeather]
	cp WEATHER_SUN
	ret nz
; Stored sun clears in the evening and at night, including after building
; visits, so the weather never jumps straight from sun to another weather.
	ld a, [wTimeOfDay]
	cp NITE_F
	ld a, WEATHER_SUN
	ret c
	xor a ; WEATHER_NONE
	ld [wGroupWeather], a
	ret

.done_weather
	ld [wFieldWeather], a

; Music player: track outdoor map changes so the overworld
; music stays the same unless changing routes/cities.
; Persistent battle music is cleared on outdoor map change.
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetMapEnvironment
	cp ROUTE
	jr z, .outdoor_music
	cp TOWN
	ret nz

.outdoor_music
; Check if this is a different outdoor map than last time.
	ld a, [wMapGroup]
	ld hl, wLastMusicMapGroup
	cp [hl]
	jr nz, .new_outdoor_map
	ld a, [wMapNumber]
	ld hl, wLastMusicMapNumber
	cp [hl]
	ret z

.new_outdoor_map
; New outdoor map: update tracking, get its default music,
; clear persistent battle music, and set wMapMusic.
	ld a, [wMapGroup]
	ld [wLastMusicMapGroup], a
	ld a, [wMapNumber]
	ld [wLastMusicMapNumber], a

	call GetMapMusic_MaybeSpecial
	ld a, e
	ld [wMapMusicForGroup], a

	xor a
	ld [wPersistentBattleMusicOverride], a
	ld [wPersistentBattleMusicOverride + 1], a
.same_outdoor_map
	ret

RerollMapWeather::
; the ten-minute reroll keeps the weather chain: the weather stays or clears
	ld a, 1 << 1
	ld [wWeatherChain], a
	call HandleMapDefaultWeather.RollMapWeather
	xor a
	ld [wWeatherChain], a
	call HandleMapDefaultWeather.GetGroupWeather
	ld b, a
	ld a, [wFieldWeather]
	cp b
	jr z, .restart
	ld a, b
	push af
	farcall SaveWeatherFadeSource
	pop af
	ld [wFieldWeather], a
	farcall SetCurrentWeather
	farcall SelectWeatherObjPalette
	farcall LoadMapPals
	farcall MapConnWeatherFade
.restart
	ld a, WEATHER_REROLL_SECONDS & $ff
	ld [wWeatherRerollSeconds], a
	ld a, WEATHER_REROLL_SECONDS >> 8
	ld [wWeatherRerollSeconds + 1], a
	ret

HandleAutoBicycle:
	; check if Auto Bicycle is turned on
	ld a, [wOptions2]
	bit AUTO_BICYCLE, a
	ret z

	; check if we own the Bicycle
	ld a, BICYCLE
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	ret nc

	; don't use the bike on water tiles
	; ensure we aren't on a water tile like between
	; newbark town and route 27
	; or between route 40, 41 and cianwood city
	call IsOnWaterTile
	ret c

	; get on the bike in every environment except indoors
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetMapEnvironment
	cp ROUTE
	jr z, .HopOnBike
	cp TOWN
	jr z, .HopOnBike
	cp CAVE
	jr z, .HopOnBike
	cp GATE
	jr z, .HopOnBike
	cp DUNGEON
	jr z, .HopOnBike
	ret nc
.HopOnBike
	push bc
	ld a, PLAYER_BIKE
	ld [wPlayerState], a
	call UpdatePlayerSprite ; UpdateSprites
	pop bc
	ret

IsOnWaterTile::
	ld a, [wPlayerTileCollision]
	and $f0
	cp HI_NYBBLE_CURRENT
	jr z, .water
	cp HI_NYBBLE_WALK
	jr z, .not_water
	cp HI_NYBBLE_WALK_ALT
	jr z, .not_water
	cp HI_NYBBLE_WARPS
	jr z, .not_water
.water
	scf         ; set carry flag = TRUE (on water)
	ret
.not_water
	xor a
	ret         ; carry clear = FALSE (not on water)

ResetPlayerObjectAction:
	ld hl, wPlayerSpriteSetupFlags
	set PLAYERSPRITESETUP_RESET_ACTION_F, [hl]
	ret

SkipUpdateMapSprites:
	ld hl, wPlayerSpriteSetupFlags
	set PLAYERSPRITESETUP_SKIP_RELOAD_GFX_F, [hl]
	ret

CheckUpdatePlayerSprite:
	call .CheckForcedBiking
	jmp c, UpdatePlayerSprite
	call .CheckSurfing
	jmp c, UpdatePlayerSprite
	call .ResetSurfingOrBikingState
	jmp c, UpdatePlayerSprite
	ret

.CheckForcedBiking:
	and a
	ld hl, wBikeFlags
	bit BIKEFLAGS_ALWAYS_ON_BIKE_F, [hl]
	ret z
	ld a, PLAYER_BIKE
	ld [wPlayerState], a
	scf
	ret

.ResetSurfingOrBikingState:
	ld a, [wPlayerState]
	cp PLAYER_NORMAL
	jr z, .nope
	cp PLAYER_SKATE
	jr z, .nope
	cp PLAYER_SURF
	jr z, .surfing
	cp PLAYER_SURF_PIKA
	jr z, .surfing
	call GetMapEnvironment
	cp INDOOR
	jr z, .no_biking
	cp ENVIRONMENT_5
	jr z, .no_biking
	cp DUNGEON
	jr nz, .nope
.no_biking
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	jr nz, .nope
.surfing
	ld a, PLAYER_NORMAL
	ld [wPlayerState], a
	scf
	ret

.nope
	and a
	ret

.CheckSurfing:
	call CheckOnWater
	jr nz, .nope2
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .is_surfing
	cp PLAYER_SURF_PIKA
	jr z, .is_surfing
	ld a, PLAYER_SURF
	ld [wPlayerState], a
.is_surfing
	scf
	ret

.nope2
	and a
	ret

FadeOutMapMusic:
	ld a, 6
	jmp SkipMusic

ApplyMapPalettes:
	farjp _UpdateTimePals

FadeMapMusicAndPalettes:
	xor a
	ld [wMusicFadeID], a
	ld [wMusicFadeID + 1], a
	ld a, $4
	ld [wMusicFade], a
	farjp FadeOutPalettes

ForceMapMusic:
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	jr nz, .notbiking
	call MinVolume
	ld a, $88
	ld [wMusicFade], a
.notbiking
	jmp TryRestartMapMusic

DecompressMetatiles:
; Load the current tileset's metatile and attribute tables into WRAM, so
; _LoadOverworldTilemap can draw the screen directly from them. Both tables
; only depend on the tileset, so this is done once: entering a map that uses
; the tileset already in WRAM (route to route, or reloading after a battle)
; skips the work, which keeps connections seamless.
	ldh a, [hDecompressedTileset]
	ld hl, wMapTileset
	cp [hl]
	ret z

	ld a, [hl]
	ldh [hDecompressedTileset], a
	ld hl, wTilesetBlocksBank
	ld c, BANK(wDecompressedMetatiles)
	ld de, wDecompressedMetatiles
	call .Load

	ld hl, wTilesetAttributesBank
	ld c, BANK(wDecompressedAttributes)
	ld de, wDecompressedAttributes

.Load:
; hl: the table's bank and address in the tileset struct. de: where it goes,
; in WRAM bank c. The table starts with its own length, so this is a copy.
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a

	ldh a, [rSVBK]
	push af
	ld a, c
	ldh [rSVBK], a
	ld a, b
	call FarCopyTable
	pop af
	ldh [rSVBK], a
	ret

	ldh a, [rSVBK]
	push af
	ld a, c
	ldh [rSVBK], a
	ldh a, [hROMBank]
	push af
	ld a, b
	rst Bankswitch

	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a ; bc = the table's length, always a multiple of 16
	call CopyBytesInBlocksOfEight

	pop af
	rst Bankswitch
	pop af
	ldh [rSVBK], a
	ret
