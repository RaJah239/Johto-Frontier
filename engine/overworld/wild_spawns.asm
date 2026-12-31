; Wild Pokémon that wander on the map. On every map load, maps with land wild
; Pokémon get up to MAX_WILD_SPAWNS of them in free map object slots: on routes
; and in towns on tall grass, in caves and dungeons on any floor the player can
; reach (fewer where NPCs fill the objects near the player: CheckWildSpawnRoom).
; More come in from outside the screen as the player walks, and while the map is full one is now and then taken away
; (off screen, or with a puff on screen) to make room for a new one. Shiny
; ones stay until the player leaves. Random grass encounters still happen as
; before.
; Walking into one, pressing A on it or being walked into by it starts a
; single wild battle with it; it's removed afterwards. Each species has two
; behaviors and some modifiers (data/pokemon/overworld_behaviors.asm), which
; drive WildSpawnBrain.
; A spawn's map object keeps its species (16-bit index, bit 15 for a shiny),
; level, behavior and modifiers (MAPOBJECT_SPAWN_*). Its shininess is rolled
; when it appears (RollWildShininess: the Shiny Charm and Dex Tracker mods
; count), and the battle uses it (wPokepicWild*). Spawns with the same species
; and shininess share a sprite slot (SPRITE_SPAWN_1 and up), each with its own
; palette (PAL_OW_SPAWN_1 and up). A shiny spawn sparkles the first time it's
; on screen.

; The spawns' state, in the player object struct's spare bytes (WRAM bank 1
; has no room left). The player's struct is kept across a connection and a
; battle, and SpawnWildMons resets it after a warp.
DEF wWildSpawnSteps  EQUS "(wPlayerStruct + OBJECT_SPAWN_DY + 1)" ; steps counted (bits 0-5); WILD_SPAWN_*_F
DEF wWildSpawnEvent  EQUS "(wPlayerStruct + OBJECT_SPAWN_DY + 2)" ; map object bits 0-4, WILDSPAWN_EVENT_* bits 5-6
DEF wSpawnEmote      EQUS "(wPlayerStruct + OBJECT_SPAWN_DY + 3)" ; map object bits 0-4, SPAWN_EMOTE_* bits 5-6; bit 7 clear: asked for; set: shown (bits 5-6 kept only for a puff)
DEF wSpawnEmoteTimer EQUS "(wPlayerStruct + OBJECT_SPAWN_DY + 4)"
	assert OBJECT_SPAWN_DY + 5 <= OBJECT_LENGTH

DEF MAX_WILD_SPAWNS EQU 5
DEF FIRST_SPAWN_OBJECT EQU 1
DEF LAST_SPAWN_OBJECT EQU NUM_OBJECTS - 1
DEF SPAWN_SPECIES_TRIES EQU 8 ; table rolls to find a species for a sprite slot
DEF SPAWN_ROLL_SPOTS EQU 6 ; a roll takes about as long as this many spots tried
DEF WILD_SPAWN_TRIES EQU 48 ; random spots tried per spawn
DEF WILD_SPAWN_FRAME_TRIES EQU 16 ; of them, per frame while walking (WildSpawnFrame)
	assert WILD_SPAWN_TRIES % WILD_SPAWN_FRAME_TRIES == 0
	assert WILD_SPAWN_TRIES / WILD_SPAWN_FRAME_TRIES <= %11
DEF SPAWN_AREA_SIZE EQU 32 ; tiles across: the area around the player for spots
DEF WILD_SPAWN_MIN_DISTANCE EQU 3 ; from the player, in steps
DEF WILD_SPAWN_OFFSCREEN_DISTANCE EQU 6 ; a respawn appears outside the screen
DEF WILD_SPAWN_TOPUP_STEPS EQU 16 ; steps between respawns while the map has room
DEF WILD_SPAWN_RETRY_STEPS EQU 4 ; steps between tries after a respawn found no spot
DEF WILD_SPAWN_ROTATE_STEPS EQU 32 ; steps between take-aways while the map is full
DEF WILD_SPAWN_POOF_CHANCE EQU %11 ; Random & this == 0: the take-away is a puff on screen (1 in 4)
DEF WILD_SPAWN_POOF_FRAMES EQU 24
DEF WILD_SPAWN_RADIUS EQU $22 ; wander radius: 2 steps each way
DEF WILD_SPAWN_SWAP_STEPS EQU 36 ; steps since the last battle between swaps (WildSpawnSwapStep)
; wWildSpawnBattleSteps: steps counted (bits 0-6), then
DEF WILD_SPAWN_SWAP_ADD_F EQU 7 ; a swap's new spawn waits for room
	assert WILD_SPAWN_SWAP_STEPS < 1 << WILD_SPAWN_SWAP_ADD_F
; wWildSpawnSteps
DEF WILD_SPAWN_STEPS_MASK EQU %111111
DEF WILD_SPAWN_ARRIVING_F EQU 6 ; entered by a connection: one spawn per step until full
DEF WILD_SPAWN_RETRY_F EQU 7 ; the last respawn found no spot
	assert WILD_SPAWN_ROTATE_STEPS <= WILD_SPAWN_STEPS_MASK + 1
	assert WILD_SPAWN_ROTATE_STEPS % WILD_SPAWN_TOPUP_STEPS == 0
	assert WILD_SPAWN_TOPUP_STEPS % WILD_SPAWN_RETRY_STEPS == 0

; WildSpawnBrain ranges, in steps from the player (Bold: +2, Timid: -1)
DEF WILD_SPAWN_NOTICE_RANGE EQU 3 ; skittish
DEF WILD_SPAWN_NOTICE_RANGE_FAST EQU 5 ; skittish, when the player runs or bikes
DEF WILD_SPAWN_SIGHT_RANGE EQU 4 ; aggressive: in front of it
DEF WILD_SPAWN_CURIOUS_RANGE EQU 4 ; curious
DEF WILD_SPAWN_TERRITORY EQU 2 ; territorial: from its home
DEF WILD_SPAWN_MIMIC_RANGE EQU 4 ; mimic
DEF WILD_SPAWN_DASH_RANGE EQU 3 ; hit and run
DEF WILD_SPAWN_HIDE_RANGE EQU 2 ; hider
DEF WILD_SPAWN_TELEPORT_RANGE EQU 3 ; teleporter
DEF WILD_SPAWN_BURROW_RANGE EQU 2 ; burrower
; fixed ranges
DEF WILD_SPAWN_GIVE_UP_RANGE EQU 6 ; a chase ends past this
DEF WILD_SPAWN_LEASH EQU 3 ; territorial: goes home when the player is past this from it
DEF WILD_SPAWN_PACE EQU 2 ; pacer: steps each way from its spot
DEF WILD_SPAWN_BURROW_DISTANCE EQU 5 ; burrower: comes up at most this far away
DEF WILD_SPAWN_BURROW_TRIES EQU 16
DEF WILD_SPAWN_ZZZ_RANGE EQU 4 ; sleepy: shows its "Zzz" once
DEF WILD_SPAWN_EMOTE_FRAMES EQU 90
	assert WILD_SPAWN_EMOTE_FRAMES < $100

; how far from the player a spawn can be for its sparkle: the screen around
; the player, one row less at the top for the sparkle above it
DEF SPARKLE_SCREEN_LEFT  EQU 4 ; columns left of the player
DEF SPARKLE_SCREEN_RIGHT EQU 5 ; columns right of the player
DEF SPARKLE_SCREEN_ABOVE EQU 3 ; rows above the player
DEF SPARKLE_SCREEN_BELOW EQU 4 ; rows below the player
DEF SPAWN_EMOTE_TILE EQU $f8 ; (see data/sprites/emotes.asm)

; LoadSpawnSprite decompresses a follower sprite and its mask here, as
; LoadPartyFollower does (engine/overworld/party_follower.asm)
DEF SPAWN_BUFFER EQUS "(wDecompressScratch + 2 * BG_MAP_WIDTH * BG_MAP_HEIGHT)"
DEF SPAWN_MASK_BUFFER EQUS "(SPAWN_BUFFER + 24 tiles)"

	assert MAPOBJECT_OBJECT_STRUCT_ID == 0
	assert MAPOBJECT_SPRITE == 1
	assert MAPOBJECT_Y_COORD == 2
	assert MAPOBJECT_X_COORD == 3
	assert MAPOBJECT_MOVEMENT == 4
	assert MAPOBJECT_RADIUS == 5
	assert MAPOBJECT_PALETTE == 6
	assert MAPOBJECT_TIMEOFDAY == 7
	assert MAPOBJECT_TYPE == 8
	assert OBJECT_SPAWN_DY == OBJECT_SPAWN_DX + 1
	assert SHINY_MASK != 0

ClearWildSpawns::
; LoadMapObjects, after the new map's objects are read: the slots past them
; keep the previous map's types, with no sprite. Reset the spawns' ones.
	ld a, FIRST_SPAWN_OBJECT
.loop
	push af
	call GetMapObject
	ld hl, MAPOBJECT_TYPE
	add hl, bc
	ld a, [hl]
	and MAPOBJECT_TYPE_MASK
	cp OBJECTTYPE_WILDSPAWN
	jr nz, .next
	ld [hl], OBJECTTYPE_SCRIPT
.next
	pop af
	inc a
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	xor a
	ld [wWildSpawnEvent], a
	ld [wSpawnEmote], a
	ld [wSpawnEmoteTimer], a
	ret

SpawnWildMons::
; LoadMapObjects, before InitializeVisibleSprites: fill the map with spawns.
; After a connection, they come in one per step outside the screen instead
; (WildSpawnStep), so the map loads sooner.
	xor a
	ld [wWildSpawnSteps], a
	ld [wWildSpawnStepPending], a ; not the last map's step
	call CheckWildSpawnsAllowed
	ret c
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jr nz, .loop
	ld hl, wWildSpawnSteps
	set WILD_SPAWN_ARRIVING_F, [hl]
	ret

.loop
	call CheckWildSpawnRoom
	ret c
	; time doesn't count here: enough for every roll and all the spots
	lb de, WILD_SPAWN_TRIES + (SPAWN_SPECIES_TRIES - 1) * SPAWN_ROLL_SPOTS, WILD_SPAWN_MIN_DISTANCE
	call AddWildSpawn
	jr nc, .loop
	ret

CheckWildSpawnsAllowed:
; carry if this map can't have spawns now
	ld a, [wStatusFlags]
	bit STATUSFLAGS_NO_WILD_ENCOUNTERS_F, a
	jr nz, .no
	ld a, [wStatusFlags2]
	and (1 << STATUSFLAGS2_BUG_CONTEST_TIMER_F) | (1 << STATUSFLAGS2_SAFARI_GAME_F)
	jr nz, .no ; not during the Bug-Catching Contest or the Safari Game
	farcall CheckNomadSigil
	jr nz, .no ; the Nomad Sigil mod: no wild battles
	ld a, [wEnvironment]
	cp TOWN
	jr z, .ok
	cp ROUTE
	jr z, .ok
	cp CAVE
	jr z, .ok
	cp DUNGEON
	jr z, .ok
.no
	scf
	ret

.ok
	and a
	ret

CheckWildSpawnRoomForRespawn:
; CheckWildSpawnRoom, with a swap's new spawn still to come (WildSpawnFrame)
; counted as one near the player
	ld a, [wWildSpawnStepPending]
	and 1 << WILD_SPAWN_PENDING_SWAP_F
	jr z, CheckWildSpawnRoom
	ld de, $101
	jr CheckWildSpawnRoom.got_count

CheckWildSpawnRoom:
; carry if the map has its cap of spawns, or if one more object near the
; player (within SPAWN_AREA_SIZE / 2 tiles) could leave a visible object, or
; an emote, without an object struct
	ld de, 0 ; d: shown objects near the player, e: spawns
.got_count
	ld a, FIRST_SPAWN_OBJECT
.count
	push af
	call GetMapObject
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	and a
	jr z, .next
	ld hl, MAPOBJECT_TYPE
	add hl, bc
	ld a, [hl]
	and MAPOBJECT_TYPE_MASK
	cp OBJECTTYPE_WILDSPAWN
	jr nz, .not_spawn
	inc e
.not_spawn
; near the player?
	ld hl, MAPOBJECT_X_COORD
	add hl, bc
	ld a, [wXCoord]
	add 4 - SPAWN_AREA_SIZE / 2
	cpl
	inc a
	add [hl]
	cp SPAWN_AREA_SIZE
	jr nc, .next
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	ld a, [wYCoord]
	add 4 - SPAWN_AREA_SIZE / 2
	cpl
	inc a
	add [hl]
	cp SPAWN_AREA_SIZE
	jr nc, .next
	pop af
	push af
	ld hl, wObjectMasks
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and a
	jr nz, .next ; hidden
	inc d
.next
	pop af
	inc a
	cp LAST_SPAWN_OBJECT + 1
	jr c, .count
	ld a, d
	cp NUM_OBJECT_STRUCTS - 2 ; the player's, and one for an emote
	ccf
	ret c
	ld a, e
	cp MAX_WILD_SPAWNS
	ccf
	ret

AddWildSpawn:
; Add one spawn at least e steps from the player (on either axis), with time
; for d random spots for it (ChooseSpawnMon's rolls past the first use some,
; and at most WILD_SPAWN_TRIES are tried). Carry if there's no room, no wild
; Pokémon or no spot.
	push de ; the tries and distance
	call FindFreeSpawnSlot
	jr c, .fail
	push af ; the map object
	call GetMapObject
	call ChooseSpawnMon
	jr c, .fail2
	pop hl ; h = the map object
	ld l, d ; the spots left to try
	pop de ; e = the distance
	ld d, l
	push hl
	push af ; the sprite slot
	push bc
	call FindSpawnSpot
	pop bc
	pop hl ; h = the sprite slot
	jr c, .fail
	ld a, h
	call PlaceWildSpawn
; visible
	pop af
	ld e, a
	ld d, 0
	ld hl, wObjectMasks
	add hl, de
	ld [hl], 0
	and a
	ret

.fail2
	pop af
.fail
	pop af
	scf
	ret

FindFreeSpawnSlot:
; Returns a = a free map object slot (no sprite), or carry if there's none.
	ld a, FIRST_SPAWN_OBJECT
.loop
	push af
	call GetMapObject
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	and a
	jr z, .found
	pop af
	inc a
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	scf
	ret

.found
	pop af
	and a
	ret

ChooseSpawnMon:
; Roll the map's land wild Pokémon for the spawn in map object bc (free, with
; no sprite yet): write its species and level there, and return a = its
; sprite slot, a free one if a few rolls find a species not shown yet, else
; one showing the same species and shininess. Carry if none. Preserves bc.
; d = the spots AddWildSpawn has time for: each roll past the first takes as
; long as SPAWN_ROLL_SPOTS of them (a frame's share in WildSpawnFrame fits
; then), and none is rolled that would leave none. Returns d = the spots left
; to try, at most WILD_SPAWN_TRIES.
	ld e, 1 ; the rolls
	ld a, d
.count
	sub SPAWN_ROLL_SPOTS ; what one more would leave
	jr c, .counted
	jr z, .counted
	inc e
	ld h, a
	ld a, e
	cp SPAWN_SPECIES_TRIES
	ld a, h
	jr c, .count
.counted
	push de ; d = the spots, e = the rolls
	ld a, e
.try
	push af
	push bc
	farcall ChooseWildSpawnMon
	pop bc
	jr nz, .none
	ld a, [wTempWildMonSpecies]
	call IsUnown
	jr z, .next ; Unown letters aren't spawned
	push bc
	ld a, [wTempWildMonSpecies]
	farcall RollWildShininess
	push af
	ld a, [wTempWildMonSpecies]
	call GetPokemonIndexFromID
	pop af
	pop bc
	and a
	jr z, .got_key
	set SPAWN_SHINY_F, h
.got_key
	ld d, h
	ld e, l
	ld hl, MAPOBJECT_SPAWN_SPECIES
	add hl, bc
	ld [hl], e
	inc hl
	ld [hl], d
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	ld a, [wCurPartyLevel]
	ld [hl], a
	call FindSpawnSlotWithKey
	jr c, .not_shown
; shown already: share its slot on the last roll, or if no slot is free
	ld e, a
	pop af
	push af
	dec a
	jr z, .shared
	call FindUnusedSpawnSprite
	jr nc, .next
.shared
	pop af
	ld l, e ; the sprite slot
	jr .done

.not_shown
	call FindUnusedSpawnSprite
	jr c, .next
	ld e, a
	call ResetSpawnSlotPal
	pop af
	ld l, e ; the sprite slot
.done
; a = the rolls left: the ones made past the first take their spots
	pop de
	ld h, a
	ld a, e
	sub h
	ld h, a
	ld a, d
	jr z, .cap
.cost
	sub SPAWN_ROLL_SPOTS
	dec h
	jr nz, .cost
.cap
	cp WILD_SPAWN_TRIES + 1
	jr c, .got_spots
	ld a, WILD_SPAWN_TRIES
.got_spots
	ld d, a
	ld a, l
	and a
	ret

.next
	pop af
	dec a
	jr nz, .try
	pop de
	scf
	ret

.none
	pop af
	pop de
	scf
	ret

ResetSpawnSlotPal:
; sprite slot a's palette may still hold another species' colors
; Preserves bc and de.
	add PAL_OW_SPAWN_1
	ld hl, wLoadedObjPal0
	ld d, NUM_OVERWORLD_OBJ_PALETTES
.pals
	cp [hl]
	jr nz, .next_pal
	ld [hl], -1
.next_pal
	inc hl
	dec d
	jr nz, .pals
	ret

GetSpawnSlotSpecies::
; hl = the species key (16-bit index, bit 15 for a shiny) of sprite slot a
; (SPRITE_SPAWN_1 + a), or 0 if no spawn uses it. Preserves bc and de. Any
; WRAM bank.
	ld l, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMapObjects)
	ldh [rSVBK], a
	ld a, l
	call _GetSpawnSlotSpecies
	pop af
	ldh [rSVBK], a
	ret

_GetSpawnSlotSpecies:
; GetSpawnSlotSpecies with WRAM bank 1 mapped
	push bc
	push de
	add SPRITE_SPAWN_1
	ld d, a
	ld e, LAST_SPAWN_OBJECT - FIRST_SPAWN_OBJECT + 1
	ld hl, wMapObjects + FIRST_SPAWN_OBJECT * MAPOBJECT_LENGTH
	ld bc, MAPOBJECT_LENGTH
.loop
	push hl
	inc hl ; MAPOBJECT_SPRITE
	ld a, [hl]
	cp d
	jr nz, .next
	ld a, MAPOBJECT_TYPE - MAPOBJECT_SPRITE
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and MAPOBJECT_TYPE_MASK
	cp OBJECTTYPE_WILDSPAWN
	jr z, .found
.next
	pop hl
	add hl, bc
	dec e
	jr nz, .loop
	ld hl, 0
	jr .done

.found
	pop hl
	ld bc, MAPOBJECT_SPAWN_SPECIES
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
.done
	pop de
	pop bc
	ret

FindSpawnSlotWithKey:
; a = the sprite slot whose spawns have species key de, or carry.
; Preserves bc and de.
	xor a
.loop
	push af
	call _GetSpawnSlotSpecies
	pop af
	push af
	ld a, h
	cp d
	jr nz, .next
	ld a, l
	cp e
	jr z, .found
.next
	pop af
	inc a
	cp NUM_SPAWN_SPRITE_SLOTS
	jr c, .loop
	scf
	ret

.found
	pop af
	and a
	ret

FindUnusedSpawnSprite:
; a = a sprite slot no spawn uses, or carry. Preserves bc and de.
	xor a
.loop
	push af
	call _GetSpawnSlotSpecies
	ld a, h
	or l
	jr z, .found
	pop af
	inc a
	cp NUM_SPAWN_SPRITE_SLOTS
	jr c, .loop
	scf
	ret

.found
	pop af
	and a
	ret

FindSpawnSpot:
; Returns d, e = a free spot (map object coordinates) for a spawn at least e
; steps from the player on either axis, or carry after d tries.
	ld c, e
	ld b, d
.loop
	push bc
	call Random
	and SPAWN_AREA_SIZE - 1
	ld d, a
	ld a, [wXCoord]
	add 4 - SPAWN_AREA_SIZE / 2
	add d
	ld d, a
	call Random
	and SPAWN_AREA_SIZE - 1
	ld e, a
	ld a, [wYCoord]
	add 4 - SPAWN_AREA_SIZE / 2
	add e
	ld e, a
	call CheckSpawnSpot
	pop bc
	ret nc
	dec b
	jr nz, .loop
	scf
	ret

CheckSpawnSpot:
; d, e = a spot (map object coordinates): carry unless it's spawn ground in
; the map at least c steps from the player on either axis, with no object on
; it. Preserves de.
; in the map
	ld a, [wMapWidth]
	add a
	ld b, a
	ld a, d
	sub 4
	cp b
	ccf
	ret c
	ld a, [wMapHeight]
	add a
	ld b, a
	ld a, e
	sub 4
	cp b
	ccf
	ret c
; not next to the player
	ld a, [wXCoord]
	add 4
	sub d
	call SpawnAbs
	cp c
	jr nc, .far_enough
	ld a, [wYCoord]
	add 4
	sub e
	call SpawnAbs
	cp c
	ret c
.far_enough
; the ground
	push de
	call GetCoordTileCollision
	pop de
	call IsSpawnGround
	scf
	ret nz
; no other object there: its spot, or where it is now
	ld a, 1
.objects
	push af
	call GetMapObject
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hli]
	and a
	jr z, .next_object
	ld a, [hli] ; MAPOBJECT_Y_COORD
	cp e
	jr nz, .next_object
	ld a, [hl] ; MAPOBJECT_X_COORD
	cp d
	jr z, .taken
.next_object
	pop af
	inc a
	cp NUM_OBJECTS
	jr c, .objects
	ldh a, [hObjectStructIndex]
	push af
	push de
	farcall IsNPCAtCoord
	pop de
	pop hl
	ld a, h
	ldh [hObjectStructIndex], a
	ret ; carry if an object struct is there

.taken
	pop af
	scf
	ret

IsSpawnGround:
; z if collision a at spot d, e is ground a spawn can be placed on: tall
; grass, or plain land in a cave or dungeon; there, only where the player can
; go (CheckCaveSpawnMask), not on the rock the walls cut off. Preserves de.
	ld b, a
	ld a, [wEnvironment]
	cp CAVE
	jr z, .cave
	cp DUNGEON
	jr z, .cave
	ld a, b
	cp COLL_TALL_GRASS
	ret z
	cp COLL_LONG_GRASS
	ret

.cave
	ld a, b
	cp COLL_TALL_GRASS
	jr z, .reachable
	cp COLL_LONG_GRASS
	jr z, .reachable
	cp COLL_WALL
	jr nc, .no ; also -1 (no block)
	call GetTilePermission
	and a ; LAND_TILE
	ret nz
.reachable
	farjp CheckCaveSpawnMask

.no
	or 1
	ret

SpawnAbs:
	bit 7, a
	ret z
	cpl
	inc a
	ret

PlaceWildSpawn:
; Write the spawn whose species and level ChooseSpawnMon put in map object bc
; at d, e, with sprite slot a.
	add SPRITE_SPAWN_1
	ld h, b
	ld l, c
	ld [hl], -1 ; MAPOBJECT_OBJECT_STRUCT_ID
	inc hl
	ld [hli], a ; MAPOBJECT_SPRITE
	ld [hl], e ; MAPOBJECT_Y_COORD
	inc hl
	ld [hl], d ; MAPOBJECT_X_COORD
	inc hl
	ld [hl], SPRITEMOVEDATA_WILDSPAWN ; MAPOBJECT_MOVEMENT
	inc hl
	ld [hl], WILD_SPAWN_RADIUS ; MAPOBJECT_RADIUS
	inc hl
	ld [hl], 0 ; MAPOBJECT_PALETTE (the species' colors)
	inc hl
	ld [hl], -1 ; MAPOBJECT_TIMEOFDAY (always)
	inc hl
	ld [hl], OBJECTTYPE_WILDSPAWN ; MAPOBJECT_TYPE
	ld hl, MAPOBJECT_EVENT_FLAG
	add hl, bc
	ld a, -1 ; always visible
	ld [hli], a
	ld [hl], a
	; fallthrough

SetSpawnBehavior:
; Give the spawn in map object bc one of its species' two behaviors (at
; random) and its modifiers. Nocturnal ones are sleepy in the morning and day,
; diurnal ones in the evening and at night.
	ld hl, MAPOBJECT_SPAWN_SPECIES
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	res SPAWN_SHINY_F, h
	push bc
	ld de, OverworldBehaviors
	ld bc, 2
	call GetIndexedTableEntry
	pop bc
	ld a, BANK(OverworldBehaviors)
	call GetFarWord ; l = behaviors, h = modifiers
	ld d, h
	call Random
	rrca
	ld a, l
	jr nc, .first
	swap a
.first
	and WILDSPAWN_BEHAVIOR_MASK
	ld e, a
	ld a, [wTimeOfDay]
	cp NITE_F
	ld a, OW_NOCTURNAL
	jr c, .got_asleep ; morning or day
	ld a, OW_DIURNAL
.got_asleep
	and d
	jr z, .awake
	ld e, OW_SLEEPY
.awake
	ld hl, MAPOBJECT_SPAWN_STATE
	add hl, bc
	ld [hl], e
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	ld [hl], d
	ret

RemoveWildSpawn:
; a = map object: delete its object struct and free the slot.
	push af
	call DeleteObjectStruct
	pop af
	call GetMapObject
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld [hl], 0
	ld hl, MAPOBJECT_TYPE
	add hl, bc
	ld [hl], OBJECTTYPE_SCRIPT
	ret

IsWildSpawn:
; z if map object bc is a spawn
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	and a
	jr z, .no
	ld hl, MAPOBJECT_TYPE
	add hl, bc
	ld a, [hl]
	and MAPOBJECT_TYPE_MASK
	cp OBJECTTYPE_WILDSPAWN
	ret

.no
	or 1
	ret

WildSpawnStep::
; CountStep: while the map has room, a new spawn comes in from outside the
; screen every WILD_SPAWN_TOPUP_STEPS steps (every WILD_SPAWN_RETRY_STEPS
; steps after one found no spot). While it's full, every
; WILD_SPAWN_ROTATE_STEPS steps one is taken away (RotateWildSpawn), so a new
; one comes in at the next respawn. Also swaps one every
; WILD_SPAWN_SWAP_STEPS steps since the last battle (WildSpawnSwapStep).
	call WildSpawnSwapStep
	ld hl, wWildSpawnSteps
	bit WILD_SPAWN_ARRIVING_F, [hl]
	jr nz, .arrival
	ld a, [hl]
	ld b, a
	inc a
	and WILD_SPAWN_STEPS_MASK
	ld c, a
	ld a, b
	and ~WILD_SPAWN_STEPS_MASK
	or c
	ld [hl], a
	ld b, WILD_SPAWN_TOPUP_STEPS - 1
	bit WILD_SPAWN_RETRY_F, a
	jr z, .got_period
	ld b, WILD_SPAWN_RETRY_STEPS - 1
.got_period
	ld a, c
	and b
	ret nz
	call CheckWildSpawnsAllowed
	ret c
	call CheckWildSpawnRoomForRespawn
	jr c, .full
	jr .respawn

.full
	ld hl, wWildSpawnSteps
	res WILD_SPAWN_RETRY_F, [hl]
	ld a, [hl]
	and WILD_SPAWN_ROTATE_STEPS - 1
	ret nz
	jmp RotateWildSpawn

.arrival
; the spawns of a map entered by a connection: one per step until it's full
	call CheckWildSpawnsAllowed
	jr c, .arrival_end
	call CheckWildSpawnRoomForRespawn
	jr c, .arrival_end
.respawn
; its spot is searched for on the next frames (WildSpawnFrame)
	ld hl, wWildSpawnStepPending
	set WILD_SPAWN_PENDING_RESPAWN_F, [hl]
	ret

.arrival_end
	ld hl, wWildSpawnSteps
	res WILD_SPAWN_ARRIVING_F, [hl]
	ret

WildSpawnFrame::
; HandleMap, on each overworld frame with work pending: the step CountStep
; counted (WildSpawnStep), or a frame's share of the search for a new
; spawn's spot. Not on the frame a step ends: that frame also loads the map
; for the next step.
	ld a, [wPlayerStepFlags]
	bit PLAYERSTEP_STOP_F, a
	ret nz
	ld hl, wWildSpawnStepPending
	bit WILD_SPAWN_PENDING_STEP_F, [hl]
	jr z, .add
	res WILD_SPAWN_PENDING_STEP_F, [hl]
	jr WildSpawnStep

.add
; a swap's new spawn first, then a respawn
	ld e, WILD_SPAWN_MIN_DISTANCE
	bit WILD_SPAWN_PENDING_SWAP_F, [hl]
	jr nz, .search
	bit WILD_SPAWN_PENDING_RESPAWN_F, [hl]
	ret z
	ld e, WILD_SPAWN_OFFSCREEN_DISTANCE
.search
	push de
	call CheckWildSpawnsAllowed
	jr c, .not_now
	call CheckWildSpawnRoom
	jr c, .not_now
	pop de
	ld d, WILD_SPAWN_FRAME_TRIES
	call AddWildSpawn
	ld hl, wWildSpawnStepPending
	jr nc, .added
; no spot yet: search again on the next frame, up to WILD_SPAWN_TRIES in all
	ld a, [hl]
	add WILD_SPAWN_PENDING_ROUND
	ld [hl], a
	and %11 * WILD_SPAWN_PENDING_ROUND
	cp WILD_SPAWN_TRIES / WILD_SPAWN_FRAME_TRIES * WILD_SPAWN_PENDING_ROUND
	ret c
	ld a, [hl]
	and ~(%11 * WILD_SPAWN_PENDING_ROUND)
	ld [hl], a
	bit WILD_SPAWN_PENDING_SWAP_F, a
	jr nz, .swap_done ; no spot: the swap's add tries again next step
	res WILD_SPAWN_PENDING_RESPAWN_F, [hl]
	ld hl, wWildSpawnSteps
	bit WILD_SPAWN_ARRIVING_F, [hl]
	jr nz, WildSpawnStep.arrival_end
	set WILD_SPAWN_RETRY_F, [hl]
	ret

.not_now
; no longer allowed, or full: as if it was found so at the step
	pop de
	ld hl, wWildSpawnStepPending
	ld a, [hl]
	and ~(%11 * WILD_SPAWN_PENDING_ROUND)
	ld [hl], a
	bit WILD_SPAWN_PENDING_SWAP_F, a
	jr nz, .swap_done ; next step
	res WILD_SPAWN_PENDING_RESPAWN_F, [hl]
	ld hl, wWildSpawnSteps
	bit WILD_SPAWN_ARRIVING_F, [hl]
	jr nz, WildSpawnStep.arrival_end
	res WILD_SPAWN_RETRY_F, [hl]
	ret

.added
	ld a, [hl]
	and ~(%11 * WILD_SPAWN_PENDING_ROUND)
	ld [hl], a
	bit WILD_SPAWN_PENDING_SWAP_F, a
	jr z, .respawned
	res WILD_SPAWN_PENDING_SWAP_F, [hl]
	ld hl, wWildSpawnBattleSteps
	res WILD_SPAWN_SWAP_ADD_F, [hl]
	ret

.respawned
	res WILD_SPAWN_PENDING_RESPAWN_F, [hl]
	ld hl, wWildSpawnSteps
	bit WILD_SPAWN_ARRIVING_F, [hl]
	ret nz ; one per step until full
	res WILD_SPAWN_RETRY_F, [hl]
	ret

.swap_done
	res WILD_SPAWN_PENDING_SWAP_F, [hl]
	ret

RotateWildSpawn:
; Take a spawn away, never a shiny one: 1 in 4 times one on screen goes with
; a puff (ShowSpawnPoof), else (or with none on screen, or an emote up) one
; off screen goes at once.
	call Random
	and WILD_SPAWN_POOF_CHANCE
	jr nz, .off_screen
	ld a, [wSpawnEmote]
	and a
	jr nz, .off_screen
	ld c, TRUE
	call .Find
	jr c, .off_screen
	or SPAWN_EMOTE_POOF
	ld [wSpawnEmote], a
	ret

.off_screen
	ld c, FALSE
	call .Find
	ret c
	jmp RemoveWildSpawn

.Find:
; a = a random spawn that isn't shiny: on screen (SpawnStructOnScreen) if c
; is TRUE, else off screen (no object struct). Carry if there's none.
	call Random
	and %1111
	add FIRST_SPAWN_OBJECT
	ld e, a
	ld d, LAST_SPAWN_OBJECT - FIRST_SPAWN_OBJECT + 1
	assert LAST_SPAWN_OBJECT - FIRST_SPAWN_OBJECT + 1 >= 16
.find_loop
	push de
	push bc
	ld a, e
	call .Candidate
	pop bc
	pop de
	ld a, e
	jr c, .found
	inc e
	ld a, e
	cp LAST_SPAWN_OBJECT + 1
	jr c, .next
	ld e, FIRST_SPAWN_OBJECT
.next
	dec d
	jr nz, .find_loop
	scf
	ret

.found
	and a
	ret

.Candidate:
; carry if map object a is a spawn to take away (as .Find)
	push bc
	call GetMapObject
	call IsWildSpawn
	pop de ; e = TRUE: on screen; SPAWN_FIND_ANY: either
	jr nz, .no
	ld hl, MAPOBJECT_SPAWN_SPECIES + 1
	add hl, bc
	bit SPAWN_SHINY_F, [hl]
	jr nz, .no
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .off
	dec e
	jr z, SpawnStructOnScreen
	dec e
	jr z, .yes
.no
	and a
	ret

.off
	dec e
	jr z, .no
.yes
	scf
	ret

DEF SPAWN_FIND_ANY EQU TRUE + 1
	assert FALSE == 0 && TRUE == 1

WildSpawnSwapStep:
; Every WILD_SPAWN_SWAP_STEPS steps since the last battle, take a spawn away
; (SwapOutWildSpawn) and bring a new one in WILD_SPAWN_MIN_DISTANCE steps from
; the player, as soon as there's room for it (after a puff, once it's gone).
	ld hl, wWildSpawnBattleSteps
	inc [hl]
	ld a, [hl]
	and ~(1 << WILD_SPAWN_SWAP_ADD_F)
	cp WILD_SPAWN_SWAP_STEPS
	jr c, .add
	ld a, [hl]
	and 1 << WILD_SPAWN_SWAP_ADD_F
	ld [hl], a ; count again from 0
	call CheckWildSpawnsAllowed
	ret c
	call SwapOutWildSpawn
	ld hl, wWildSpawnBattleSteps
	set WILD_SPAWN_SWAP_ADD_F, [hl]
.add
	bit WILD_SPAWN_SWAP_ADD_F, [hl]
	ret z
	call CheckWildSpawnsAllowed
	ret c
	call CheckWildSpawnRoom
	ret c ; full (a puff is still up): next step
	ld hl, wWildSpawnStepPending ; its spot: on the next frames (WildSpawnFrame)
	set WILD_SPAWN_PENDING_SWAP_F, [hl]
	ret

SwapOutWildSpawn:
; Take a random spawn away, never a shiny one: with a puff (ShowSpawnPoof) if
; it's on screen, at once if it's off screen. One that may be in view but
; can't have a puff (top row, or an emote is up) gives way to one off screen.
	ld c, SPAWN_FIND_ANY
	call RotateWildSpawn.Find
	ret c
	push af
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .at_once
	call SpawnStructOnScreen
	jr nc, .off_screen
	ld a, [wSpawnEmote]
	and a
	jr nz, .off_screen
	pop af
	or SPAWN_EMOTE_POOF
	ld [wSpawnEmote], a
	ret

.off_screen
	pop af
	jmp RotateWildSpawn.off_screen

.at_once
	pop af
	jmp RemoveWildSpawn

SpawnStructOnScreen:
; carry if object struct a is visible and on screen, with room above it for
; an emote
	call GetObjectStruct
	ld hl, OBJECT_FLAGS1
	add hl, bc
	bit INVISIBLE_F, [hl]
	jr nz, .no
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [wPlayerMapX]
	sub [hl]
	add SPARKLE_SCREEN_RIGHT
	cp SPARKLE_SCREEN_RIGHT + SPARKLE_SCREEN_LEFT + 1
	ret nc
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, [wPlayerMapY]
	sub [hl]
	add SPARKLE_SCREEN_BELOW
	cp SPARKLE_SCREEN_BELOW + SPARKLE_SCREEN_ABOVE + 1
	ret

.no
	and a
	ret

IsSpawnPoofing:
; z if map object a is under its puff (ShowSpawnPoof)
	or SPAWN_EMOTE_POOF | 1 << SPAWN_EMOTE_SHOWN_F
	ld hl, wSpawnEmote
	cp [hl]
	ret

SetWildSpawnEvent:
; Ask PlayerEvents (CheckWildSpawnEvent) for event a (WILDSPAWN_EVENT_*) of
; map object e, unless one of the same or a higher priority waits.
; Preserves bc and de.
	push hl
	ld l, a
	ld a, [wWildSpawnEvent]
	and WILDSPAWN_EVENT_KIND_MASK
	cp l
	jr nc, .done
	ld a, e
	or l
	ld [wWildSpawnEvent], a
.done
	pop hl
	ret

WildSpawnBumpCheck::
; The player bumped into object struct bc: if it's a spawn, start the battle.
	ld hl, OBJECT_MAP_OBJECT_INDEX
	add hl, bc
	ld a, [hl]
	push af
	call GetMapObject
	call IsWildSpawn
	pop de ; d = map object
	ret nz
	ld e, d
	ld a, WILDSPAWN_EVENT_TOUCH
	jr SetWildSpawnEvent

CheckWildSpawnEvent::
; PlayerEvents: start the battle with a spawn the player walked into (or that
; walked into the player), show the "!" of one that spotted the player, or
; move a teleporter or burrower to a new spot. Returns carry and
; a = PLAYEREVENT_MAPSCRIPT if it does. Also shows or takes away a spawn's
; emote.
	call WildSpawnEmote
	ld hl, wWildSpawnEvent
	ld a, [hl]
	and a
	ret z ; nc
	ld [hl], 0
	ld d, a
	and WILDSPAWN_EVENT_OBJECT_MASK
	ldh [hLastTalked], a
	call IsSpawnPoofing
	ret z ; (going away under its puff; nc)
	ldh a, [hLastTalked]
	push de
	call GetMapObject
	call IsWildSpawn
	pop de
	ret nz ; (taken away meanwhile; nc)
	ld a, d
	and WILDSPAWN_EVENT_KIND_MASK
	ld hl, WildSpawnScript
	cp WILDSPAWN_EVENT_TOUCH
	jr z, .call
	ld hl, WildSpawnSpottedScript
	cp WILDSPAWN_EVENT_SPOTTED
	jr z, .call
	ld hl, WildSpawnMoveScript
.call
	ld a, BANK(WildSpawnScript)
	jmp CallScript

WildSpawnSpottedScript:
	showemote EMOTE_SHOCK, LAST_TALKED, 7
	end

WildSpawnMoveScript:
	disappear LAST_TALKED
	callasm WildSpawnNewSpot
	appear LAST_TALKED
	end

WildSpawnNewSpot:
; Move spawn hLastTalked to a new spot: anywhere for a teleporter, nearby for
; a burrower (or nowhere, if there's no free spot).
	ldh a, [hLastTalked]
	call GetMapObject
	ld hl, MAPOBJECT_SPAWN_STATE
	add hl, bc
	ld a, [hl]
	and WILDSPAWN_BEHAVIOR_MASK
	cp OW_BURROWER
	jr z, .burrow
	ld de, SFX_WARP_TO
	call PlaySFX
	push bc
	lb de, WILD_SPAWN_TRIES, WILD_SPAWN_MIN_DISTANCE
	call FindSpawnSpot
	pop bc
	ret c
	jr .write

.burrow
	ld de, SFX_SANDSTORM
	call PlaySFX
	ld a, WILD_SPAWN_BURROW_TRIES
.try
	push af
	push bc
	lb de, WILD_SPAWN_TRIES, WILD_SPAWN_MIN_DISTANCE
	call FindSpawnSpot
	pop bc
	jr c, .next
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	ld a, [hli]
	sub e
	call .Near
	jr nc, .next
	ld a, [hl] ; MAPOBJECT_X_COORD
	sub d
	call .Near
	jr c, .found
.next
	pop af
	dec a
	jr nz, .try
	ret

.found
	pop af
.write
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	ld [hl], e
	inc hl
	ld [hl], d ; MAPOBJECT_X_COORD
	ret

.Near:
; c if |a| <= WILD_SPAWN_BURROW_DISTANCE
	call SpawnAbs
	cp WILD_SPAWN_BURROW_DISTANCE + 1
	ret

WildSpawnScript::
	faceplayer
	callasm WildSpawnLoadBattle
	startbattle
	callasm WildSpawnRemoveLastTalked
	reloadmapafterbattle
	end

WildSpawnLoadBattle:
; Set up a single wild battle with the spawn hLastTalked: its species, level
; and shininess, with new DVs (as PrerollWildPokepic does).
	ldh a, [hLastTalked]
	call GetMapObject
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	ld a, [hl]
	ld [wCurPartyLevel], a
	ld hl, MAPOBJECT_SPAWN_SPECIES
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	xor a
	bit SPAWN_SHINY_F, h
	jr z, .got_form
	ld a, SHINY_MASK
.got_form
	ld [wPokepicWildForm], a
	res SPAWN_SHINY_F, h
	ld a, l
	ld [wPokepicWildSpecies], a
	ld a, h
	ld [wPokepicWildSpecies + 1], a
	call GetPokemonIDFromIndex
	ld [wTempWildMonSpecies], a
	ld a, 1 << 7 ; as loadwildmon
	ld [wBattleScriptFlags], a
	ld a, BATTLETYPE_NORMAL
	ld [wBattleType], a
	farcall RollWildDVs
	ld a, b
	ld [wPokepicWildDVs], a
	ld a, c
	ld [wPokepicWildDVs + 1], a
	ld a, [wTempWildMonSpecies]
	jmp PlayMonCry2 ; (the battle transition starts while it plays)

WildSpawnRemoveLastTalked:
	ldh a, [hLastTalked]
	jmp RemoveWildSpawn

WildSpawnEmote:
; Show a shiny spawn's sparkle or the emote a spawn asked for, or take one
; away when its time is up (and the spawn under a puff with it). While the
; map name sign is up, a shown emote goes away and a request waits.
	ld a, [wLandmarkSignTimer]
	and a
	jr z, .no_sign
	ld a, [wSpawnEmote]
	bit SPAWN_EMOTE_SHOWN_F, a
	ret z
	jr .remove

.no_sign
	ld a, [wSpawnEmote]
	bit SPAWN_EMOTE_SHOWN_F, a
	jr z, WildSpawnEmoteRequest
	and WILDSPAWN_EVENT_KIND_MASK
	cp SPAWN_EMOTE_POOF
	call z, ShowPoofEmote
	ld hl, wSpawnEmoteTimer
	dec [hl]
	ret nz
.remove
	ld hl, wSpawnEmote
	ld a, [hl]
	ld [hl], 0
	push af
	call DeleteSpawnEmote
	pop af
	ld b, a
	and WILDSPAWN_EVENT_KIND_MASK
	cp SPAWN_EMOTE_POOF
	ret nz
	ld a, b
	and WILDSPAWN_EVENT_OBJECT_MASK
	push af
	call GetMapObject
	call IsWildSpawn
	pop bc ; b = map object
	ret nz
	ld a, b
	jmp RemoveWildSpawn

DeleteSpawnEmote:
; delete the emote objects (SPRITEMOVEDATA_EMOTE)
	ld de, wObjectStructs
	ld a, NUM_OBJECT_STRUCTS
.loop
	push af
	ld hl, OBJECT_SPRITE
	add hl, de
	ld a, [hl]
	and a
	jr z, .next
	ld hl, OBJECT_MOVEMENT_TYPE
	add hl, de
	ld a, [hl]
	cp SPRITEMOVEDATA_EMOTE
	jr nz, .next
	ld h, d
	ld l, e
	push de
	xor a
	ld bc, OBJECT_LENGTH
	rst ByteFill
	pop de
.next
	ld hl, OBJECT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	pop af
	dec a
	jr nz, .loop
	ret

WildSpawnEmoteRequest:
; With no spawn emote shown: show the sparkle of a shiny spawn on screen, or
; the emote a spawn asked for over it.
	call WildSpawnSparkle
	ret c
	ld hl, wSpawnEmote
	ld a, [hl]
	and a
	ret z
	ld [hl], 0
	ld e, a
	and WILDSPAWN_EVENT_OBJECT_MASK
	push de
	call GetMapObject
	call IsWildSpawn
	pop de
	ret nz
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z ; off screen
	ld d, a
	ld a, e
	and ~WILDSPAWN_EVENT_OBJECT_MASK
	cp SPAWN_EMOTE_POOF
	jr z, ShowSpawnPoof
	cp SPAWN_EMOTE_SLEEP
	ld c, EMOTE_SLEEP
	jr z, .got_emote
	ld c, EMOTE_QUESTION
.got_emote
	push de
	farcall LoadEmote
	pop de
	ld a, e
	and WILDSPAWN_EVENT_OBJECT_MASK
	push af
	ld a, d
	ld c, 0 ; the emote's own palette
	call SpawnEmoteObject
	pop af
	jr ShowSpawnEmote

SpawnEmoteObject:
; an emote object over object struct a, with palette c (0: the emote's own)
	ld h, a
	ldh a, [hMapObjectIndex]
	push af
	ld a, h
	ldh [hMapObjectIndex], a ; the emote tracks this object struct
	push bc
	call GetObjectStruct
	ld de, SpawnEmote.EmoteObject
	farcall CopyTempObjectData
	pop bc
	ld a, c
	and a
	jr z, .got_palette
	ld [wTempObjectCopyPalette], a
.got_palette
	farcall InitTempObject
	farcall CheckForUsedObjPals
	pop af
	ldh [hMapObjectIndex], a
	ret

ShowSpawnEmote:
; map object a shows an emote for WILD_SPAWN_EMOTE_FRAMES frames
	ld c, WILD_SPAWN_EMOTE_FRAMES
_ShowSpawnEmote:
; ... for c frames
	or 1 << SPAWN_EMOTE_SHOWN_F
	ld [wSpawnEmote], a
	ld a, c
	ld [wSpawnEmoteTimer], a
	ret

ShowSpawnPoof:
; Spawn e (map object, with SPAWN_EMOTE_POOF) with object struct d goes
; invisible under a puff (PuffEmoteGFX, with SFX_BALL_POOF) for
; WILD_SPAWN_POOF_FRAMES frames, then WildSpawnEmote takes it away. The puff
; starts invisible: ShowPoofEmote shows it.
	push de
	ld a, d
	call GetObjectStruct
	ld hl, OBJECT_FLAGS1
	add hl, bc
	set INVISIBLE_F, [hl]
	ld de, PuffEmoteGFX
	call LoadSpawnEmoteGFX
	pop de
	push de
	ld a, d
	ld c, PAL_OW_EMOTE_GRAY
	call SpawnEmoteObject
	call FindSpawnEmote
	jr c, .no_puff
	ld hl, OBJECT_FLAGS1
	add hl, de
	set INVISIBLE_F, [hl]
.no_puff
	ld de, SFX_BALL_POOF
	call PlaySFX
	pop de
	ld a, e
	ld c, WILD_SPAWN_POOF_FRAMES
	jr _ShowSpawnEmote

ShowPoofEmote:
; Once the puff object has moved (MovementFunction_Emote put it above the
; spawn), show it over the spawn instead.
	call FindSpawnEmote
	ret c
	ld hl, OBJECT_FLAGS1
	add hl, de
	bit INVISIBLE_F, [hl]
	ret z
	res INVISIBLE_F, [hl]
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, de
	ld [hl], 0
	ret

FindSpawnEmote:
; de = the emote object's struct (SPRITEMOVEDATA_EMOTE), or carry
	ld de, wObjectStructs
	ld b, NUM_OBJECT_STRUCTS
.loop
	assert OBJECT_SPRITE == 0
	ld a, [de]
	and a
	jr z, .next
	ld hl, OBJECT_MOVEMENT_TYPE
	add hl, de
	ld a, [hl]
	cp SPRITEMOVEDATA_EMOTE
	ret z ; nc
.next
	ld hl, OBJECT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	dec b
	jr nz, .loop
	scf
	ret

LoadSpawnEmoteGFX:
; 4 tiles at de (in this bank) for the spawn emote, in VRAM bank 1
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles0 tile SPAWN_EMOTE_TILE
	lb bc, BANK(@), 4
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

WildSpawnSparkle:
; Show the sparkle (SparkleEmoteGFX, with SFX_SHINE) over the first shiny
; spawn that is visible on screen and hasn't sparkled since it appeared
; (OW_SPARKLED_F in its MAPOBJECT_SPAWN_MODS). Carry if one is shown.
	ld e, FIRST_SPAWN_OBJECT
.loop
	push de
	ld a, e
	call .Check
	pop de
	jr c, .show
	inc e
	ld a, e
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	and a
	ret

.show
; e = map object, a = its object struct
	push de
	push af
	ld de, SparkleEmoteGFX
	call LoadSpawnEmoteGFX
	pop af
	ld c, PAL_OW_EMOTE_ORANGE
	call SpawnEmoteObject
	pop de
	ld a, e
	call ShowSpawnEmote
	ld de, SFX_SHINE
	call PlaySFX
	scf
	ret

.Check:
; Carry if map object a is a shiny spawn to sparkle now: then a = its object
; struct, and OW_SPARKLED_F is set.
	call GetMapObject
	call IsWildSpawn
	jr nz, .no
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	bit OW_SPARKLED_F, [hl]
	jr nz, .no
	ld hl, MAPOBJECT_SPAWN_SPECIES + 1
	add hl, bc
	bit SPAWN_SHINY_F, [hl]
	jr z, .no
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .no
	push bc
	push af
	call SpawnStructOnScreen
	pop de ; d = the object struct
	pop hl ; the map object
	jr nc, .no
	ld bc, MAPOBJECT_SPAWN_MODS
	add hl, bc
	set OW_SPARKLED_F, [hl]
	ld a, d
	scf
	ret

.no
	and a
	ret

LoadSpawnSprite::
; GetUsedSprite for SPRITE_SPAWN_1 and up: the species' follower sprite (with
; its white made colour 1, as the sprite has one layer), its standing frames
; at tile hUsedSpriteTile and, unless wSpriteFlags bit 5 is set, its walking
; frames at the same tile in vTiles1 (as for a walking sprite).
	ldh a, [hUsedSpriteIndex]
	sub SPRITE_SPAWN_1
	call _GetSpawnSlotSpecies
	ld a, h
	or l
	ret z
	res SPAWN_SHINY_F, h
	ld de, FollowerGraphics
	ld bc, 3
	call GetIndexedTableEntry
	ld a, BANK(FollowerGraphics)
	call GetFarByte
	ld b, a
	inc hl
	ld a, BANK(FollowerGraphics)
	call GetFarWord
	ld a, [wSpriteFlags]
	ld c, a ; bit 5: VRAM bank 0, no walking frames
	ldh a, [rVBK]
	push af
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	push bc
	ld a, b
	ld de, SPAWN_BUFFER ; the mask follows in SPAWN_MASK_BUFFER
	call FarDecompress
	call .ApplyMask
	call .Reorder
	pop bc
	ld a, 1
	bit 5, c
	jr z, .got_vbk
	xor a
.got_vbk
	ldh [rVBK], a
	ldh a, [hUsedSpriteTile]
	and $7f
	ld l, a
	ld h, 0
rept 4
	add hl, hl
endr
	ld de, vTiles0
	add hl, de
	push bc
	push hl
	ld de, SPAWN_MASK_BUFFER
	lb bc, BANK(LoadSpawnSprite), 12
	call Get2bpp
	pop hl
	pop bc
	bit 5, c
	jr nz, .done
	ld a, h
	add HIGH(vTiles1 - vTiles0)
	ld h, a
	ld de, SPAWN_MASK_BUFFER + 12 tiles
	lb bc, BANK(LoadSpawnSprite), 12
	call Get2bpp
.done
	pop af
	ldh [rSVBK], a
	pop af
	ldh [rVBK], a
	ret

.ApplyMask:
; the mask (colour 3 where white is inside the outline) turns those clear
; pixels into colour 1
	ld hl, SPAWN_BUFFER
	ld de, SPAWN_MASK_BUFFER
	ld c, 24 tiles / 2
.mask_loop
	ld a, [de]
	inc de
	ld b, a
	ld a, [de]
	inc de
	or b
	ld b, a ; the mask
	inc hl
	ld a, [hld] ; high plane
	cpl
	and b
	or [hl] ; low plane
	ld [hli], a
	inc hl
	dec c
	jr nz, .mask_loop
	ret

.Reorder:
; the follower frames (down, down 2, up, up 2, side, side 2) into
; SPAWN_MASK_BUFFER as a walking sprite: down, up, side, then the walking
; frames down 2, up 2, side 2
	ld de, SPAWN_MASK_BUFFER
	ld hl, SPAWN_BUFFER
	call .Three
	ld hl, SPAWN_BUFFER + 4 tiles
.Three:
	ld a, 3
.three_loop
	push af
	push hl
	ld bc, 4 tiles
	rst CopyBytes
	pop hl
	ld bc, 8 tiles
	add hl, bc
	pop af
	dec a
	jr nz, .three_loop
	ret

WildSpawnBrain::
; Object struct bc, a spawn, decides its next move by its behavior and
; modifiers. Returns a = a direction to step (DOWN, UP, LEFT, RIGHT: 0-3) plus
; its speed (STEP_* << 2), and WILDSPAWN_NO_DETOUR_F to not try sideways; or
; WILDSPAWN_WAIT_SLOW or WILDSPAWN_WAIT_FAST. Walking into the player starts
; the battle (WILDSPAWN_EVENT_TOUCH).
	push bc
	call .Think
	pop bc
	ret

.Think:
	ld hl, OBJECT_MAP_OBJECT_INDEX
	add hl, bc
	ld a, [hl]
	push af
	call IsSpawnPoofing
	pop hl
	ld a, WILDSPAWN_WAIT_SLOW
	ret z ; still under its puff
	ld d, b
	ld e, c ; de = object struct
	ld a, h
	call GetMapObject ; bc = map object
	call .Stuck
; the map object keeps its position, so it comes back there when it scrolls
; into view again; the player's offset from it goes in the struct
	ld hl, OBJECT_MAP_X
	add hl, de
	ld a, [hli]
	push af
	ld a, [hl] ; OBJECT_MAP_Y
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	ld [hli], a
	ld h, a
	ld a, [wPlayerMapY]
	sub h
	ld hl, OBJECT_SPAWN_DY
	add hl, de
	ld [hld], a
	pop af
	push hl
	ld hl, MAPOBJECT_X_COORD
	add hl, bc
	ld [hl], a
	ld h, a
	ld a, [wPlayerMapX]
	sub h
	pop hl
	ld [hl], a ; OBJECT_SPAWN_DX
	call .Behave
	cp WILDSPAWN_WAIT_SLOW
	ret nc
; Speedy: one speed faster; Sluggish: half its steps are pauses instead
	ld l, a
	call .Mods
	bit OW_SPEEDY_F, a
	jr z, .not_speedy
	ld a, l
	and %1100
	cp STEP_BIKE << 2
	ld a, l
	ret z
	add 1 << 2
	ret

.not_speedy
	bit OW_SLUGGISH_F, a
	ld a, l
	ret z
	call Random
	rrca
	ld a, l
	ret nc
	and %1100
	ld a, WILDSPAWN_WAIT_SLOW
	ret z
	inc a ; WILDSPAWN_WAIT_FAST
	ret

.Behave:
	call .State
	ld a, [hl]
	and WILDSPAWN_BEHAVIOR_MASK
	cp NUM_OW_BEHAVIORS
	jr c, .known
	xor a ; OW_WANDERER
.known
	ld hl, .Behaviors
	jmp JumpTable

.Behaviors:
	table_width 2, WildSpawnBrain.Behaviors
	dw .wander      ; OW_WANDERER
	dw .skittish    ; OW_SKITTISH
	dw .aggressive  ; OW_AGGRESSIVE
	dw .sleepy      ; OW_SLEEPY
	dw .curious     ; OW_CURIOUS
	dw .territorial ; OW_TERRITORIAL
	dw .pacer       ; OW_PACER
	dw .lazy        ; OW_LAZY
	dw .mimic       ; OW_MIMIC
	dw .hit_and_run ; OW_HIT_AND_RUN
	dw .hider       ; OW_HIDER
	dw .teleporter  ; OW_TELEPORTER
	dw .burrower    ; OW_BURROWER
	assert_table_length NUM_OW_BEHAVIORS

.wander:
; a random step
	call Random
	and %11
.StepOrTouch:
; a step in direction a; one into the player starts the battle
	ld l, a
	call .Adjacent
	ld a, l
	ret nz
	call .ExactDirectionToPlayer
	cp l
	ld a, l
	ret nz
	jmp .Touch

.sleepy:
; still until the player is next to it, then a wanderer; once, its "Zzz"
; when the player comes near
	call .State
	bit WILDSPAWN_ACTIVE_F, [hl]
	jr nz, .wander
	call .Distance
	cp 2
	jr c, .wake
	cp WILD_SPAWN_ZZZ_RANGE + 1
	jr nc, .doze
	bit WILDSPAWN_ONCE_F, [hl]
	jr nz, .doze
	ld a, [wSpawnEmote]
	and a
	jr nz, .doze
	set WILDSPAWN_ONCE_F, [hl]
	ld a, SPAWN_EMOTE_SLEEP
	call .Emote
.doze
	ld a, WILDSPAWN_WAIT_SLOW
	ret

.wake
	set WILDSPAWN_ACTIVE_F, [hl]
; its "Zzz" goes away
	call .Object
	or 1 << SPAWN_EMOTE_SHOWN_F
	ld hl, wSpawnEmote
	cp [hl]
	jr nz, .Watch
	ld a, 1
	ld [wSpawnEmoteTimer], a
.Watch:
; face the player and wait a moment
	call .FacePlayer
	ld a, WILDSPAWN_WAIT_FAST
	ret

.skittish:
; flee from the player within its notice range
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	jr z, .fast
	ld a, [wPlayerRunning]
	and a
	ld a, WILD_SPAWN_NOTICE_RANGE
	jr z, .got_range
.fast
	ld a, WILD_SPAWN_NOTICE_RANGE_FAST
.got_range
	call .Within
	jr nc, .wander
.flee
; away along the longer axis, or along the other one (sideways when the
; player is in line): never toward the player
	call .Unbound
	call .ExactDirectionToPlayer
	xor 1 ; away (DOWN <-> UP, LEFT <-> RIGHT)
	ld l, a
	call Random
	cp 60 percent
	ld a, l
	jr c, .flee_done
	call .DX
	and a
	jr z, .flee_sideways
	call .DY
	and a
	jr z, .flee_sideways
; away along the other axis
	bit 1, l
	jr nz, .flee_vertical ; the longer axis was horizontal
	call .DX
	bit 7, a
	ld a, LEFT
	jr z, .flee_done ; the player is to the right
	ld a, RIGHT
	jr .flee_done
.flee_vertical
	call .DY
	bit 7, a
	ld a, UP
	jr z, .flee_done ; the player is below
	ld a, DOWN
	jr .flee_done

.flee_sideways
	call Random
	and 1
	add 2
	xor l
.flee_done
	set WILDSPAWN_NO_DETOUR_F, a
	ret

.aggressive:
; sees the player in front of it (within 45 degrees), then gives chase
	call .State
	bit WILDSPAWN_ACTIVE_F, [hl]
	jr nz, .chase
	ld a, WILD_SPAWN_SIGHT_RANGE
	call .Within
	jmp nc, .wander
	call .Facing
	jmp nz, .wander
	call .Repelled
	jmp c, .wander
.Notice:
; it reacts to the player: its "!", and it leaves its wander radius; not
; while the map name sign is up
	ld a, [wLandmarkSignTimer]
	and a
	jmp nz, .wander
	set WILDSPAWN_ACTIVE_F, [hl]
	call .Unbound
	push de
	call .Object
	ld e, a
	ld a, WILDSPAWN_EVENT_SPOTTED
	call SetWildSpawnEvent
	pop de
	jmp .Watch

.chase
; toward the player, until they get far enough away
	call .Distance
	cp WILD_SPAWN_GIVE_UP_RANGE + 1
	jr nc, .GiveUp
.ChaseStep:
	call .Adjacent
	jmp z, .Touch
	call .DirectionToPlayer
	or STEP_WALK << 2
	ret

.GiveUp:
	res WILDSPAWN_ACTIVE_F, [hl]
	res WILDSPAWN_ALT_F, [hl]
	call .Rebind
	ld a, WILDSPAWN_WAIT_SLOW
	ret

.curious:
; comes over to look at the player, keeping a step away; now and then it
; comes all the way and starts the battle
	call .State
	bit WILDSPAWN_ACTIVE_F, [hl]
	jr nz, .curious_active
	ld a, WILD_SPAWN_CURIOUS_RANGE
	call .Within
	jmp nc, .wander
	set WILDSPAWN_ACTIVE_F, [hl]
	call .Unbound
	call Random
	cp 17 percent
	jr nc, .look
	call .Repelled
	jr c, .look
	set WILDSPAWN_ALT_F, [hl]
.look
	bit WILDSPAWN_ONCE_F, [hl]
	jmp nz, .Watch
	set WILDSPAWN_ONCE_F, [hl]
	ld a, [wSpawnEmote]
	and a
	jmp nz, .Watch
	ld a, SPAWN_EMOTE_QUESTION
	call .Emote
	jmp .Watch

.curious_active
	call .Distance
	cp WILD_SPAWN_GIVE_UP_RANGE + 1
	jr nc, .GiveUp
	bit WILDSPAWN_ALT_F, [hl]
	jr nz, .approach
	cp 2
	jr c, .back_off
	jmp z, .Watch
	jmp .DirectionToPlayer

.approach
	call .Adjacent
	jmp z, .Touch
	jmp .DirectionToPlayer

.back_off
	call .ExactDirectionToPlayer
	xor 1
	set WILDSPAWN_NO_DETOUR_F, a
	ret

.territorial:
; chases the player out of the area around its home (where it was placed),
; then goes back there
	call .State
	ld a, WILD_SPAWN_TERRITORY
	call .Range
	inc a
	push hl
	ld l, a
	call .HomeDistance
	cp l
	pop hl
	jr nc, .outside
	res WILDSPAWN_ALT_F, [hl]
	bit WILDSPAWN_ACTIVE_F, [hl]
	jmp nz, .ChaseStep
	call .Repelled
	jmp c, .wander
	jmp .Notice

.outside
	bit WILDSPAWN_ACTIVE_F, [hl]
	jmp z, .wander
	bit WILDSPAWN_ALT_F, [hl]
	jr nz, .go_home
	cp WILD_SPAWN_LEASH + 1
	jmp c, .ChaseStep
	set WILDSPAWN_ALT_F, [hl]
.go_home
	call .HomeDirection
	ret nc
; home
	call .State
	jmp .GiveUp

.pacer:
; back and forth along the way it faces, a few steps each way from its spot
; (and back now and then); when it can't step, back the other way, and when
; it can't go either way, sideways
	call .State
	bit WILDSPAWN_ALT2_F, [hl]
	jr z, .pace_free
	bit WILDSPAWN_ALT_F, [hl]
	set WILDSPAWN_ALT_F, [hl]
	ld a, 1 ; back
	jr z, .pace_turn
	res WILDSPAWN_ALT_F, [hl]
	call Random
	and 1
	add 2 ; sideways
.pace_turn
	push af
	call .FacingDirection
	pop hl
	xor h
	jr .pace_go

.pace_free
	res WILDSPAWN_ALT_F, [hl]
	push bc
	call .FacingDirection
	ld b, a
	call Random
	cp 15 percent
	jr c, .turn_back
	ld hl, OBJECT_MAP_X
	add hl, de
	ld a, [hli]
	ld c, [hl] ; OBJECT_MAP_Y
	ld hl, OBJECT_INIT_X
	add hl, de
	bit 1, b
	jr nz, .got_axis ; LEFT or RIGHT
	inc hl ; OBJECT_INIT_Y
	ld a, c
.got_axis
	sub [hl]
	ld c, a ; steps from its spot, + right or down
	ld a, b
	and a ; DOWN
	jr z, .got_ahead
	cp RIGHT
	jr z, .got_ahead
	xor a
	sub c
	ld c, a
.got_ahead
	bit 7, c
	jr nz, .pace
	ld a, c
	cp WILD_SPAWN_PACE
	jr c, .pace
.turn_back
	ld a, b
	xor 1
	ld b, a
.pace
	ld a, b
	pop bc
.pace_go
	call .StepOrTouch
	cp WILDSPAWN_WAIT_SLOW
	ret nc
	set WILDSPAWN_NO_DETOUR_F, a
	ret

.lazy:
; mostly lies around, turning now and then; rarely a step
	call Random
	cp 12 percent
	jmp c, .wander
	cp 40 percent
	ld a, WILDSPAWN_WAIT_SLOW
	ret nc
	call Random
	and %1100
	ld hl, OBJECT_DIRECTION
	add hl, de
	ld [hl], a
	ld a, WILDSPAWN_WAIT_SLOW
	ret

.mimic:
; copies the player's steps when near
	ld a, WILD_SPAWN_MIMIC_RANGE
	call .Within
	jr nc, .mimic_away
	call .Unbound
	ld a, [wPlayerStruct + OBJECT_WALKING]
	cp STANDING
	jmp z, .Watch
	and %11
	or (STEP_WALK << 2) | (1 << WILDSPAWN_NO_DETOUR_F)
	ret

.mimic_away
	ld hl, OBJECT_RADIUS
	add hl, de
	ld a, [hl]
	and a
	call z, .Rebind
	jmp .wander

.hit_and_run:
; dashes at the player, then backs off; a third of the time it starts the
; battle instead
	call .State
	bit WILDSPAWN_ACTIVE_F, [hl]
	jr nz, .hit_active
	ld a, WILD_SPAWN_DASH_RANGE
	call .Within
	jmp nc, .wander
	call .Repelled
	jmp c, .wander
	set WILDSPAWN_ACTIVE_F, [hl]
	call .Unbound
	jmp .Watch

.hit_active
	call .Distance
	cp WILD_SPAWN_GIVE_UP_RANGE + 1
	jmp nc, .GiveUp
	bit WILDSPAWN_ALT_F, [hl]
	jr nz, .retreat
	call .Adjacent
	jr nz, .dash
	call Random
	cp 33 percent
	jmp c, .Touch
	set WILDSPAWN_ALT_F, [hl]
	jmp .Watch

.dash
	call .DirectionToPlayer
	or STEP_RUN << 2
	ret

.retreat
	cp WILD_SPAWN_DASH_RANGE + 1
	jr c, .retreat_step
	res WILDSPAWN_ALT_F, [hl]
	jmp .Watch

.retreat_step
	call .ExactDirectionToPlayer
	xor 1
	or STEP_WALK << 2
	ret

.hider:
; unseen until the player comes close; then it flees or gives chase
	call .State
	bit WILDSPAWN_ACTIVE_F, [hl]
	jr nz, .revealed
	ld a, WILD_SPAWN_HIDE_RANGE
	call .Within
	jr c, .reveal
.hide
	ld hl, OBJECT_FLAGS1
	add hl, de
	set INVISIBLE_F, [hl]
	ld a, WILDSPAWN_WAIT_FAST
	ret

.reveal
; not while the map name sign is up
	ld a, [wLandmarkSignTimer]
	and a
	jr nz, .hide
	call Random
	rrca
	jr c, .reveal_flee
	call .Repelled
	jr nc, .shown
.reveal_flee
	set WILDSPAWN_ALT_F, [hl]
.shown
	push hl
	ld hl, OBJECT_FLAGS1
	add hl, de
	res INVISIBLE_F, [hl]
	pop hl
	jmp .Notice

.revealed
	bit WILDSPAWN_ALT_F, [hl]
	jmp nz, .flee
	jmp .chase

.burrower:
; burrows away once when the player comes close, coming up nearby
	ld a, WILD_SPAWN_BURROW_RANGE
	jr .move_away

.teleporter:
; teleports away once when the player comes close
	ld a, WILD_SPAWN_TELEPORT_RANGE
.move_away
	call .Within
	jmp nc, .wander
	call .State
	bit WILDSPAWN_ONCE_F, [hl]
	jmp nz, .wander
	ld a, [wWildSpawnEvent]
	and a
	jmp nz, .wander
	set WILDSPAWN_ONCE_F, [hl]
	push de
	call .Object
	ld e, a
	ld a, WILDSPAWN_EVENT_MOVE
	call SetWildSpawnEvent
	pop de
	jmp .Watch

.Touch:
; walk into the player: the battle starts (once the player stands still);
; Timid ones don't
	call .FacePlayer
	call .Mods
	bit OW_TIMID_F, a
	jr nz, .wait
	ld a, [wPlayerStruct + OBJECT_WALKING]
	cp STANDING
	jr nz, .wait
	push de
	call .Object
	ld e, a
	ld a, WILDSPAWN_EVENT_TOUCH
	call SetWildSpawnEvent
	pop de
.wait
	ld a, WILDSPAWN_WAIT_FAST
	ret

.Object:
; a = its map object
	push hl
	ld hl, OBJECT_MAP_OBJECT_INDEX
	add hl, de
	ld a, [hl]
	pop hl
	ret

.DX:
; a = player x - its x
	push hl
	ld hl, OBJECT_SPAWN_DX
	add hl, de
	ld a, [hl]
	pop hl
	ret

.DY:
; a = player y - its y
	push hl
	ld hl, OBJECT_SPAWN_DY
	add hl, de
	ld a, [hl]
	pop hl
	ret

.State:
; hl = its MAPOBJECT_SPAWN_STATE
	ld hl, MAPOBJECT_SPAWN_STATE
	add hl, bc
	ret

.Mods:
; a = its modifiers
	push hl
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	ld a, [hl]
	pop hl
	ret

.Range:
; a = range a, for its modifiers
	push hl
	ld l, a
	call .Mods
	bit OW_BOLD_F, a
	jr z, .not_bold
	inc l
	inc l
.not_bold
	bit OW_TIMID_F, a
	jr z, .not_timid
	dec l
.not_timid
	ld a, l
	pop hl
	ret

.Within:
; c if the player is within range a (for its modifiers)
	call .Range
	push hl
	inc a
	ld l, a
	call .Distance
	cp l
	pop hl
	ret

.Repelled:
; c if a Repel keeps it from starting a battle: it's weaker than the first
; Pokémon that isn't fainted (as CheckRepelEffect), and not Bold
	ld a, [wRepelEffect]
	and a
	ret z
	call .Mods
	and OW_BOLD
	ret nz
	push hl
	push bc
	ld hl, wPartyMon1HP
	ld bc, PARTYMON_STRUCT_LENGTH - 1
	ld a, [wPartyCount]
	and a
	jr z, .no_lead
.lead_loop
	push af
	ld a, [hli]
	or [hl]
	jr nz, .got_lead
	add hl, bc
	pop af
	dec a
	jr nz, .lead_loop
.no_lead
	pop bc
	pop hl
	and a
	ret

.got_lead
	pop af
rept MON_HP + 1 - MON_LEVEL
	dec hl
endr
	ld a, [hl] ; its level
	pop bc
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	dec a
	cp [hl] ; nc if the lead is stronger
	ccf
	pop hl
	ret

.Facing:
; z if the player is in front of it (within 45 degrees)
	push bc
	call .FacingDirection
	ld b, a
	call .ExactDirectionToPlayer
	cp b
	pop bc
	ret

.FacingDirection:
; a = the direction it faces
	push hl
	ld hl, OBJECT_DIRECTION
	add hl, de
	ld a, [hl]
	rrca
	rrca
	and %11
	pop hl
	ret

.Stuck:
; WILDSPAWN_ALT2_F: it hasn't moved since it last decided (its map object
; still has its position)
	ld hl, OBJECT_MAP_X
	add hl, de
	ld a, [hli]
	push hl
	ld hl, MAPOBJECT_X_COORD
	add hl, bc
	cp [hl]
	pop hl
	jr nz, .moved
	ld a, [hl] ; OBJECT_MAP_Y
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	cp [hl]
	jr nz, .moved
	call .State
	set WILDSPAWN_ALT2_F, [hl]
	ret

.moved
	call .State
	res WILDSPAWN_ALT2_F, [hl]
	ret

.Emote:
; ask for emote a (SPAWN_EMOTE_*) over it (WildSpawnEmote), if none waits
; or is shown
	push hl
	ld l, a
	ld a, [wSpawnEmote]
	and a
	jr nz, .emote_done
	call .Object
	or l
	ld [wSpawnEmote], a
.emote_done
	pop hl
	ret

.HomeDistance:
; a = how far the player is from its home (OBJECT_INIT_X, OBJECT_INIT_Y)
	push hl
	push bc
	ld hl, OBJECT_INIT_X
	add hl, de
	ld a, [wPlayerMapX]
	sub [hl]
	call SpawnAbs
	ld b, a
	inc hl ; OBJECT_INIT_Y
	ld a, [wPlayerMapY]
	sub [hl]
	call SpawnAbs
	cp b
	jr nc, .got_home_distance
	ld a, b
.got_home_distance
	pop bc
	pop hl
	ret

.HomeDirection:
; a = the direction toward its home, or carry if it's there
	push bc
	ld hl, OBJECT_MAP_X
	add hl, de
	ld a, [hli]
	ld c, [hl] ; OBJECT_MAP_Y
	ld hl, OBJECT_INIT_X
	add hl, de
	ld b, a
	ld a, [hli]
	sub b
	ld b, a ; home x - x
	ld a, [hl] ; OBJECT_INIT_Y
	sub c
	ld c, a ; home y - y
	or b
	scf
	jr z, .home_done
	ld a, b
	call SpawnAbs
	ld h, a
	ld a, c
	call SpawnAbs
	cp h
	jr c, .home_x
	bit 7, c
	ld a, DOWN
	jr z, .home_done_nc
	ld a, UP
	jr .home_done_nc
.home_x
	bit 7, b
	ld a, RIGHT
	jr z, .home_done_nc
	ld a, LEFT
.home_done_nc
	and a
.home_done
	pop bc
	ret

.Rebind:
; it wanders around the spot it's on again
	push hl
	ld hl, OBJECT_MAP_X
	add hl, de
	ld a, [hli]
	push af
	ld a, [hl] ; OBJECT_MAP_Y
	ld hl, OBJECT_INIT_Y
	add hl, de
	ld [hld], a
	pop af
	ld [hl], a ; OBJECT_INIT_X
	ld hl, OBJECT_RADIUS
	add hl, de
	ld [hl], WILD_SPAWN_RADIUS
	ld hl, OBJECT_FLAGS1
	add hl, de
	res MOVE_ANYWHERE_F, [hl]
	pop hl
	ret

.FacePlayer:
	call .ExactDirectionToPlayer
	add a
	add a
	ld hl, OBJECT_DIRECTION
	add hl, de
	ld [hl], a
	ret

.Unbound:
; leave its wander radius and the screen
	push hl
	ld hl, OBJECT_RADIUS
	add hl, de
	ld [hl], 0
	ld hl, OBJECT_FLAGS1
	add hl, de
	set MOVE_ANYWHERE_F, [hl]
	pop hl
	ret

.Distance:
; a = the larger of |dx| and |dy|
	push bc
	call .DX
	call SpawnAbs
	ld b, a
	call .DY
	call SpawnAbs
	cp b
	jr nc, .got_distance
	ld a, b
.got_distance
	pop bc
	ret

.Adjacent:
; z if the player is on a tile next to it
	push bc
	call .DX
	call SpawnAbs
	ld b, a
	call .DY
	call SpawnAbs
	add b
	pop bc
	cp 1
	ret

.DirectionToPlayer:
; a = the direction toward the player along the longer axis (a quarter of the
; time along the other one, or sideways, to get around obstacles)
	push bc
	call .DX
	call SpawnAbs
	ld b, a
	call .DY
	call SpawnAbs
	ld c, a ; b = |dx|, c = |dy|
	call Random
	cp 25 percent
	jr c, .other_axis
	ld a, b
	cp c
	jr nc, .horizontal
	jr .vertical

.other_axis
	ld a, b
	cp c
	jr c, .horizontal
	; the vertical axis; sideways (a random one) if the player is in line
	ld a, c
	and a
	jr nz, .vertical
	call Random
	rrca
	ld a, DOWN
	jr c, .dir_done
	ld a, UP
	jr .dir_done

.vertical
	call .DY
	bit 7, a
	ld a, DOWN
	jr z, .dir_done
	ld a, UP
	jr .dir_done

.horizontal
	call .DX
	and a
	call z, Random ; sideways: a random one
.left_right
	bit 7, a
	ld a, RIGHT
	jr z, .dir_done
	ld a, LEFT
.dir_done
	pop bc
	ret

.ExactDirectionToPlayer:
; a = the direction toward the player along the longer axis
	push bc
	call .DX
	call SpawnAbs
	ld b, a
	call .DY
	call SpawnAbs
	cp b
	jr nc, .exact_vertical
	call .DX
	bit 7, a
	ld a, RIGHT
	jr z, .dir_done
	ld a, LEFT
	jr .dir_done

.exact_vertical
	call .DY
	bit 7, a
	ld a, DOWN
	jr z, .dir_done
	ld a, UP
	jr .dir_done

SparkleEmoteGFX: INCBIN "gfx/emotes/sparkle.2bpp"
PuffEmoteGFX: INCBIN "gfx/emotes/puff.2bpp"
