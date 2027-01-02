; Wild PokÃ©mon that wander on the map. On every map load, maps with land wild
; PokÃ©mon get up to MAX_WILD_SPAWNS of them in free map object slots: on routes
; and in towns on tall grass, in caves and dungeons on any floor the player can
; reach (fewer where NPCs fill the objects near the player: CheckWildSpawnRoom).
; They're placed only around the screen (SPAWN_AREA_SIZE), and one left far
; off screen is taken away (CullFarWildSpawns), so they stay near the player.
; While the map has room, more come in from outside the screen, one a step
; (or nearer, under a puff, where no grass outside it is close enough:
; WildSpawnFrame).
; On a map with land and water wild Pokémon, at most MAX_OFF_GROUND_SPAWNS of
; them are on the ground the player isn't on (GetQuotaSpawnGround); when the
; player starts or stops surfing, the ones off screen on the ground they left
; are taken away (CullOffGroundSpawns).
; Once the player is a screen and a half from where they were last reset (on
; either axis), all but the shiny ones are taken away (off screen at once, on
; screen with a puff), and new ones come in. Shiny ones stay until the player
; leaves. There are no random encounters on a step, on land or water: wild
; Pokémon only wander (fishing, Headbutt and Rock Smash still find them). In
; the Bug-Catching Contest or a Safari Game, the wanderers are
; its Pokémon (ContestMons, the area's SafariZoneMons), and a battle with one
; is a contest or Safari battle (StartBattle makes it one).
; While the player takes no step (turning, bumping, standing on a bike or
; surfing all count), every WILD_SPAWN_IDLE_FRAMES frames one more comes in
; on screen: first its tell (a rustle, or a ripple on water), then its puff.
; A spawn ages on those ticks only: after WILD_SPAWN_LIFETIME of them (30
; seconds), it goes as a reset's do (with a puff, or diving on water). Shiny
; ones stay.
; Walking into one, pressing A on it or being walked into by it starts a
; single wild battle with it, but only once it's in view: not while it's
; hidden for its tell or puff. It's removed afterwards. Each species has two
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
DEF wWildSpawnResetY EQUS "(wPlayerStruct + OBJECT_SPAWN_DY + 1)" ; wYCoord at the last reset (wWildSpawnResetX: its wXCoord)
DEF wWildSpawnEvent  EQUS "(wPlayerStruct + OBJECT_SPAWN_DY + 2)" ; map object bits 0-4, WILDSPAWN_EVENT_* bits 5-6
DEF wSpawnEmote      EQUS "(wPlayerStruct + OBJECT_SPAWN_DY + 3)" ; map object bits 0-4, SPAWN_EMOTE_* bits 5-6; bit 7 clear: asked for; set: shown (bits 5-6 kept only for a puff)
DEF wSpawnEmoteTimer EQUS "(wPlayerStruct + OBJECT_SPAWN_DY + 4)"
	assert OBJECT_SPAWN_DY + 5 <= OBJECT_LENGTH

DEF MAX_WILD_SPAWNS EQU 5
DEF MAX_OFF_GROUND_SPAWNS EQU 1 ; on a map with both grounds: on the one the player isn't on
DEF FIRST_SPAWN_OBJECT EQU 1
DEF LAST_SPAWN_OBJECT EQU NUM_OBJECTS - 1
DEF SPAWN_SPECIES_TRIES EQU 8 ; table rolls to find a species for a sprite slot
DEF SPAWN_ROLL_SPOTS EQU 6 ; a roll takes about as long as this many spots tried
DEF WILD_SPAWN_TRIES EQU 48 ; random spots tried per spawn
DEF WILD_SPAWN_FRAME_TRIES EQU 16 ; of them, per frame while walking (WildSpawnFrame)
	assert WILD_SPAWN_TRIES % WILD_SPAWN_FRAME_TRIES == 0
	assert WILD_SPAWN_TRIES / WILD_SPAWN_FRAME_TRIES <= %11
DEF SPAWN_AREA_SIZE EQU 16 ; steps across: the area around the player for spots (the screen and a ring past it)
DEF WILD_SPAWN_CULL_DISTANCE EQU SPAWN_AREA_SIZE / 2 + 2 ; one off screen past this is taken away (its wander radius past the area)
DEF WILD_SPAWN_MIN_DISTANCE EQU 3 ; from the player, in steps
DEF WILD_SPAWN_OFFSCREEN_DISTANCE EQU 7 ; a respawn appears outside the object structs' range (it scrolls in)
DEF WILD_SPAWN_NEAR_DISTANCE EQU 4 ; or, on its last search round, this near (WildSpawnFrame)
	assert WILD_SPAWN_NEAR_DISTANCE < WILD_SPAWN_OFFSCREEN_DISTANCE
; a reset (ResetWildSpawns): a screen and a half (10 x 9 steps) from the last
DEF WILD_SPAWN_RESET_X EQU 15 ; steps across
DEF WILD_SPAWN_RESET_Y EQU 14 ; steps up or down (13.5, rounded up)
DEF WILD_SPAWN_POOF_FRAMES EQU 16
DEF WILD_SPAWN_TELL_FRAMES EQU 60 ; a standing player's new spawn shows its tell this long before its puff
DEF WILD_SPAWN_DIVE_FRAMES EQU 24 ; a water spawn's ripple as it goes
; while the player takes no step (WildSpawnIdleFrame): a tick every 2 seconds
DEF WILD_SPAWN_IDLE_FRAMES EQU 120
	assert WILD_SPAWN_IDLE_FRAMES < $100
; a spawn's age: the high nibble of its MAPOBJECT_TIMEOFDAY, ticks left (the
; low nibble stays ANYTIME); a new one has all of them (-1)
DEF WILD_SPAWN_AGE EQU 1 << 4
DEF WILD_SPAWN_LIFETIME EQU $f ; ticks: 30 seconds
	assert ANYTIME == $f
; FindSpawnSpot: e's bit 7 picks a spot on screen, not around it
DEF SPAWN_SPOT_ON_SCREEN_F EQU 7
DEF WILD_SPAWN_RADIUS EQU $22 ; wander radius: 2 steps each way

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
	ld [wSpawnBuild], a
	ldh [hWildSpawnIdle], a
	ret

SpawnWildMons::
; LoadMapObjects, before InitializeVisibleSprites: fill the map with spawns.
; After a connection, they come in one per step outside the screen instead
; (WildSpawnStep), so the map loads sooner. Either way, the player's spot is
; the one the next reset is counted from.
	call InitWildSpawnGround
	call CullOffGroundSpawns ; (no spawns yet: it only notes the player's ground)
	call SetWildSpawnResetSpot
	call CheckWildSpawnsAllowed
	ret c
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	ret z

.loop
	call CheckWildSpawnRoom
	ret c
	; time doesn't count here: enough for every roll and all the spots
	lb de, WILD_SPAWN_TRIES + (SPAWN_SPECIES_TRIES - 1) * SPAWN_ROLL_SPOTS, WILD_SPAWN_MIN_DISTANCE
	call AddWildSpawn
	jr nc, .loop
	ret

ContinueWildSpawns::
; MapSetupScript_Continue, after LoadBlockData and before LoadMapGraphics:
; Continue keeps the saved map objects and skips LoadMapObjects/SpawnWildMons,
; while the unsaved WRAM state (wWildSpawnGround, wWildSpawnResetX,
; wWildSpawnStepPending) was cleared on reset. Rebuild that state so existing
; spawns aren't reset on the first step and new spawns can still appear.
	call InitWildSpawnGround
	call GetPlayerSpawnGround
	add a
	assert 1 << SPAWN_ON_WATER_F << 1 == 1 << SPAWN_PLAYER_ON_WATER_F
	and 1 << SPAWN_PLAYER_ON_WATER_F
	ld hl, wWildSpawnGround
	or [hl]
	ld [hl], a
	call SetWildSpawnResetSpot
	xor a
	ld [wSpawnBuild], a
	ldh [hWildSpawnIdle], a
; resume any saved spawns that were mid-reset or in range without an object struct
	ld e, FIRST_SPAWN_OBJECT
.loop
	ld a, e
	call GetMapObject
	call IsWildSpawn
	jr nz, .next
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	bit OW_RESET_F, [hl]
	jr z, .check_show
	ld hl, wWildSpawnStepPending
	set WILD_SPAWN_PENDING_RESET_F, [hl]
.check_show
	call IsSpawnToShow
	jr nc, .next
	ld hl, wWildSpawnStepPending
	set WILD_SPAWN_PENDING_SHOW_F, [hl]
.next
	inc e
	ld a, e
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	ret

InitWildSpawnGround:
	xor a
	ld [wWildSpawnStepPending], a ; not the last map's step
	ld [wWildSpawnGround], a
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_SAFARI_GAME_F, a
	jr nz, .safari
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	jr z, .not_contest
	ld a, 1 << SPAWN_ON_LAND_F ; the Bug-Catching Contest's ContestMons
	jr .got_ground

.safari
	farcall SafariSpawnGround ; the area's SafariZoneMons
.got_ground
	ld [wWildSpawnGround], a
	ret

.not_contest
	farcall HasLandWildMons
	jr nc, .no_land
	ld hl, wWildSpawnGround
	set SPAWN_ON_LAND_F, [hl]
.no_land
	farcall HasWaterWildMons
	ret nc
	ld hl, wWildSpawnGround
	set SPAWN_ON_WATER_F, [hl]
	ret

CheckWildSpawnsAllowed:
; carry if this map can't have spawns now
	ld a, [wStatusFlags]
	bit STATUSFLAGS_NO_WILD_ENCOUNTERS_F, a
	jr nz, .no
	farcall CheckNomadSigil
	jr nz, .no ; the Nomad Sigil mod: no wild battles
	; (a Repel keeps away only the lower-level ones: GetRepelLevel)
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

GetRepelLevel:
; a = the level a Repel keeps spawns under: the party's highest (eggs
; skipped, fainted ones counted); 0 with no Repel. Preserves bc and de.
	ld a, [wRepelEffect]
	and a
	ret z
	push bc
	push de
	ld hl, wPartySpecies
	ld de, wPartyMon1Level
	ld a, [wPartyCount]
	ld b, a
	ld c, 0 ; the highest
	inc b
	jr .start
.loop
	ld a, [hli]
	cp EGG
	jr z, .next
	ld a, [de]
	cp c
	jr c, .next
	ld c, a
.next
	ld a, e
	add PARTYMON_STRUCT_LENGTH
	ld e, a
	adc d
	sub e
	ld d, a
.start
	dec b
	jr nz, .loop
	ld a, c
	pop de
	pop bc
	ret

RepelKeepsAway:
; carry if a Repel keeps a spawn of level a away: it's lower than
; GetRepelLevel. Preserves bc and de.
	ld l, a
	push hl
	call GetRepelLevel
	pop hl
	cp l
	ret z ; the same level
	ccf ; c if the Repel's level is higher (with no Repel, 0: never)
	ret

MarkRepelledSpawns:
; While a Repel lasts, mark the spawns lower in level than GetRepelLevel to be
; taken away (WildSpawnResetFrame), but not the shiny ones: they stay until
; the player leaves the map.
	call GetRepelLevel
	and a
	ret z
	ld e, a
	ld a, FIRST_SPAWN_OBJECT
.loop
	push af
	call GetMapObject
	call IsWildSpawn
	jr nz, .next
	ld hl, MAPOBJECT_SPAWN_SPECIES + 1
	add hl, bc
	bit SPAWN_SHINY_F, [hl]
	jr nz, .next
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	ld a, [hl]
	and SPAWN_LEVEL_MASK
	cp e
	jr nc, .next
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	set OW_RESET_F, [hl]
	ld hl, wWildSpawnStepPending
	set WILD_SPAWN_PENDING_RESET_F, [hl]
.next
	pop af
	inc a
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	ret

SetWildSpawnResetSpot:
; the next reset is counted from where the player is now
	ld a, [wXCoord]
	ld [wWildSpawnResetX], a
	ld a, [wYCoord]
	ld [wWildSpawnResetY], a
	ret

CheckWildSpawnRoom:
; carry if the map has its cap of spawns, or if one more object near the
; player (within SPAWN_AREA_SIZE / 2 steps) could leave a visible object, or
; an emote, without an object struct
	ld de, 0 ; d: shown objects near the player, e: spawns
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
; and at most WILD_SPAWN_TRIES are tried), on the map's ground
; (wWildSpawnGround): land, water or either, within the quota
; (GetQuotaSpawnGround). Carry if there's no room, no wild PokÃ©mon or no spot.
	ld a, [wWildSpawnGround]
	and SPAWN_GROUND_MASK
	scf
	ret z ; no wild PokÃ©mon
; its spot (at most WILD_SPAWN_TRIES tries), then its species from the
; spot's ground with the time left: a round with no spot rolls none (a roll
; took a fifth of a respawn's search frame)
	call FindFreeSpawnSlot
	ret c
	push af ; the map object
	ld a, d
	sub WILD_SPAWN_TRIES
	jr nc, .past_tries
	xor a
.past_tries
	ld l, a ; the time past WILD_SPAWN_TRIES spots, kept for the rolls
	ld a, d
	sub l
	ld d, a
	push hl
	call GetQuotaSpawnGround
	ld hl, wWildSpawnGround
	ld c, [hl]
	ld [hl], a ; for the search only
	push bc
	call FindSpawnSpot
	pop bc
	ld hl, wWildSpawnGround
	ld [hl], c
	pop hl
	jr c, .fail
	add l
	ld h, a ; the time left for the rolls
	push hl
	push de
	call GetCoordTileCollision
	pop de
	pop hl
	cp COLL_WATER
	ld l, SPRITEMOVEDATA_WILDSPAWN
	jr nz, .got_movement
	inc l ; SPRITEMOVEDATA_WILDSPAWN_SWIM: it stays on water
	assert SPRITEMOVEDATA_WILDSPAWN_SWIM == SPRITEMOVEDATA_WILDSPAWN + 1
.got_movement
	pop af
	push af ; the map object
	push de ; the spot
	push hl
	call GetMapObject
	pop hl
	ld d, h
	ld a, l
	ld hl, MAPOBJECT_MOVEMENT
	add hl, bc
	ld [hl], a ; (ChooseSpawnMon's table)
	call ChooseSpawnMon
	pop de
	jr c, .fail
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
; Roll the map's wild PokÃ©mon for the spawn in map object bc (free, with no
; sprite yet; its MAPOBJECT_MOVEMENT picks the land or water table,
; ChooseWildSpawnMon): write its species and level there, and return a = its
; sprite slot, a free one if a few rolls find a species not shown yet, else
; one showing the same species and shininess. Carry if none, or if a roll is
; lower in level than a Repel keeps away (RepelKeepsAway). Preserves bc.
; d = the spots AddWildSpawn has time left for: each roll past the first takes
; as long as SPAWN_ROLL_SPOTS of them (a frame's share in WildSpawnFrame fits
; then), and none is rolled that would leave none. Returns d = the spots left,
; at most WILD_SPAWN_TRIES.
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
	call RepelKeepsAway
	jr c, .none ; lower than a Repel's level: no spawn, and no other roll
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
; GetSpawnSlotSpecies with WRAM bank 1 mapped; if it's used, a = its spawns'
; MAPOBJECT_MOVEMENT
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
	ld bc, MAPOBJECT_MOVEMENT
	add hl, bc
	ld d, [hl]
	ld bc, MAPOBJECT_SPAWN_SPECIES - MAPOBJECT_MOVEMENT
	assert MAPOBJECT_SPAWN_SPECIES > MAPOBJECT_MOVEMENT
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, d ; its movement (land or water)
.done
	pop de
	pop bc
	ret

FindSpawnSlotWithKey:
; a = the sprite slot whose spawns have species key de, on the ground of the
; spawn in map object bc (a swimming one's tiles have its ripple), or carry.
; Preserves bc and de.
	xor a
.loop
	push af
	call _GetSpawnSlotSpecies
	push hl
	ld hl, MAPOBJECT_MOVEMENT
	add hl, bc
	cp [hl]
	pop hl
	jr nz, .next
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
; Returns d, e = a free spot (map object coordinates) on the map's spawn
; ground (wWildSpawnGround) for a spawn at least e steps from the player on
; either axis (with SPAWN_SPOT_ON_SCREEN_F, on screen), and a = the tries left
; (its own too), or carry after d tries.
	ld c, e
	ld b, d
.loop
	push bc
	bit SPAWN_SPOT_ON_SCREEN_F, c
	jr nz, .on_screen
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
	jr .got_spot

.on_screen
; its columns and rows from wXCoord and wYCoord (SpawnPuffOnScreen's)
	res SPAWN_SPOT_ON_SCREEN_F, c
.x
	call Random
	and $f
	cp SCREEN_WIDTH / 2
	jr nc, .x
	ld d, a
	ld a, [wXCoord]
	add d
	ld d, a
.y
	call Random
	and $f
	cp SCREEN_HEIGHT / 2
	jr nc, .y
	ld e, a
	ld a, [wYCoord]
.got_spot
	add e
	ld e, a
	call CheckSpawnSpot
	pop bc
	jr nc, .found
	dec b
	jr nz, .loop
	scf
	ret

.found
	ld a, b
	ret

CheckSpawnSpot:
; d, e = a spot (map object coordinates): carry unless it's spawn ground
; (IsSpawnGround) in the map at least c steps from the player on either axis,
; with no object on it. Preserves de.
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
; z if collision a at spot d, e is ground a spawn can be placed on, of the
; map's (wWildSpawnGround): on water, plain water (not a whirlpool, waterfall
; or current); on land, tall grass, or plain land in a cave or dungeon; there,
; only where the player can go (CheckCaveSpawnMask), not on the rock the walls
; cut off. Preserves de. (The ground bits are read only for a tile that is
; one: most spots tried are neither.)
	ld b, a
	ld a, [wEnvironment]
	cp CAVE
	jr z, .cave
	cp DUNGEON
	jr z, .cave
	ld a, b
	cp COLL_TALL_GRASS
	jr z, .land
	cp COLL_LONG_GRASS
	jr z, .land
	cp COLL_WATER
	ret nz
.water
	ld a, [wWildSpawnGround]
	and 1 << SPAWN_ON_WATER_F
	jr z, .no
	call IsOpenWater
	jr c, .no
	xor a
	ret

.land
	ld a, [wWildSpawnGround]
	assert SPAWN_ON_LAND_F == 0
	rra
	jr nc, .no
	xor a
	ret

.cave
	ld a, b
	cp COLL_TALL_GRASS
	jr z, .reachable
	cp COLL_LONG_GRASS
	jr z, .reachable
	cp COLL_WATER
	jr z, .water ; (the mask is only for land)
	cp COLL_WALL
	jr nc, .no ; also -1 (no block)
	call GetTilePermission
	and a ; LAND_TILE
	ret nz
.reachable
	ld a, [wWildSpawnGround]
	rra
	jr nc, .no
	farjp CheckCaveSpawnMask

.no
	or 1
	ret

IsOpenWater::
; Carry if water spot d, e is next to land (on any side, not diagonally), or
; to a spot with no block: from there a player who isn't surfing could face
; a spawn on it. A spawn on water is placed (IsSpawnGround) and swims
; (MovementFunction_WildSpawn) only where this is nc. Preserves bc and de.
	push bc
	dec d
	call .Land
	inc d
	jr c, .done
	inc d
	call .Land
	dec d
	jr c, .done
	dec e
	call .Land
	inc e
	jr c, .done
	inc e
	call .Land
	dec e
.done
	pop bc
	ret

.Land:
; carry if spot d, e is land or has no block. Preserves de.
	push de
	call GetCoordTileCollision
	pop de
	cp -1
	jr z, .land
	call GetTilePermission
	and a ; LAND_TILE
	ret nz ; nc
.land
	scf
	ret

SpawnAbs:
	bit 7, a
	ret z
	cpl
	inc a
	ret

PlaceWildSpawn:
; Write the spawn whose species and level ChooseSpawnMon put in map object bc
; (and its movement, AddWildSpawn) at d, e, with sprite slot a.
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
	inc hl ; MAPOBJECT_MOVEMENT: AddWildSpawn wrote it
	ld [hl], WILD_SPAWN_RADIUS ; MAPOBJECT_RADIUS
	inc hl
	ld [hl], 0 ; MAPOBJECT_PALETTE (the species' colors)
	inc hl
	ld [hl], -1 ; MAPOBJECT_TIMEOFDAY (always; all its ticks left: WILD_SPAWN_AGE)
	assert LOW(-1) == WILD_SPAWN_LIFETIME * WILD_SPAWN_AGE | ANYTIME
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
; diurnal ones in the evening and at night. With the Frenzy Musk mod, every one
; is aggressive.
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
	farcall CheckFrenzyMusk
	jr z, .got_behavior
	ld e, OW_AGGRESSIVE
.got_behavior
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
; CountStep: once the player is WILD_SPAWN_RESET_X steps across or
; WILD_SPAWN_RESET_Y steps up or down from where the spawns were last reset,
; reset them (ResetWildSpawns). Then, while the map has room, a new spawn comes
; in from outside the screen: its spot is searched for on the next frames
; (WildSpawnFrame). While the Nomad Sigil is equipped, none comes in, and all
; but the shiny ones are taken away (MarkWildSpawns); while a Repel lasts, the
; ones lower in level than the party's highest are (MarkRepelledSpawns), and
; none of them comes in (ChooseSpawnMon). Shiny ones stay until the player
; leaves the map. A step starts the idle count again (WildSpawnIdleFrame).
	xor a
	ldh [hWildSpawnIdle], a
	ld hl, wWildSpawnStepPending
	res WILD_SPAWN_PENDING_IDLE_F, [hl]
	ld a, [wXCoord]
	ld hl, wWildSpawnResetX
	sub [hl]
	call SpawnAbs
	cp WILD_SPAWN_RESET_X
	jr nc, .reset
	ld a, [wYCoord]
	ld hl, wWildSpawnResetY
	sub [hl]
	call SpawnAbs
	cp WILD_SPAWN_RESET_Y
	jr c, .respawn
.reset
	call ResetWildSpawns
.respawn
	call CullOffGroundSpawns
	call CullFarWildSpawns
	call MarkRepelledSpawns
	call CheckWildSpawnsAllowed
	jr c, .not_allowed
	call CheckWildSpawnRoom
	ret c
	ld hl, wWildSpawnStepPending
	set WILD_SPAWN_PENDING_RESPAWN_F, [hl]
	ret

.not_allowed
; the Nomad Sigil (equipped on this map) takes the shown ones away
	farcall CheckNomadSigil
	ret z
	jr MarkWildSpawns

CullFarWildSpawns:
; Take away the spawns (but the shiny ones) that are off screen (no object
; struct) and more than WILD_SPAWN_CULL_DISTANCE steps from the player on
; either axis: the spawns stay around the player, with room for new ones.
	ld a, FIRST_SPAWN_OBJECT
.loop
	push af
	call GetMapObject
	call IsWildSpawn
	jr nz, .next
	ld h, b
	ld l, c
	ld a, [hli] ; MAPOBJECT_OBJECT_STRUCT_ID
	inc a
	jr nz, .next ; shown
	inc hl ; MAPOBJECT_Y_COORD
	ld a, [wYCoord]
	add 4
	sub [hl]
	call SpawnAbs
	cp WILD_SPAWN_CULL_DISTANCE + 1
	jr nc, .far
	inc hl ; MAPOBJECT_X_COORD
	ld a, [wXCoord]
	add 4
	sub [hl]
	call SpawnAbs
	cp WILD_SPAWN_CULL_DISTANCE + 1
	jr c, .next
.far
	ld hl, MAPOBJECT_SPAWN_SPECIES + 1
	add hl, bc
	bit SPAWN_SHINY_F, [hl]
	jr nz, .next
	pop af
	push af
	call RemoveWildSpawn
.next
	pop af
	inc a
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	ret

ResetWildSpawns:
; Count the next reset from here, and take the spawns away (MarkWildSpawns).
	call SetWildSpawnResetSpot
	; fallthrough

MarkWildSpawns:
; Mark every spawn but the shiny ones (OW_RESET_F) to be taken away on the
; next frames (WildSpawnResetFrame).
	ld d, 0
	; fallthrough

_MarkWildSpawns:
; ... with d = 0; else each ages d (WILD_SPAWN_AGE), and only one with no
; ticks left is marked (AgeWildSpawns)
	ld a, FIRST_SPAWN_OBJECT
.loop
	push af
	call GetMapObject
	call IsWildSpawn
	jr nz, .next
	ld hl, MAPOBJECT_SPAWN_SPECIES + 1
	add hl, bc
	bit SPAWN_SHINY_F, [hl]
	jr nz, .next
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	ld a, d
	and a
	jr z, .mark
	bit OW_RESET_F, [hl]
	jr nz, .next ; (already going: its age is left as it is)
	ld hl, MAPOBJECT_TIMEOFDAY
	add hl, bc
	ld a, [hl]
	sub d
	ld [hl], a
	cp WILD_SPAWN_AGE
	jr nc, .next
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
.mark
	set OW_RESET_F, [hl]
	ld hl, wWildSpawnStepPending
	set WILD_SPAWN_PENDING_RESET_F, [hl]
.next
	pop af
	inc a
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	ret

WildSpawnIdleFrame::
; PlayerEvents, on each frame the player is free to move (no script, menu or
; text: those hold the count): every WILD_SPAWN_IDLE_FRAMES frames with no
; step (WildSpawnStep starts the count again), the spawns age (AgeWildSpawns)
; and, while the map has room, one more comes in on screen with a tell
; (WildSpawnFrame). Not during a search already going. With the Frenzy Musk
; mod, one also comes in halfway through the count (the spawns still age once).
	ldh a, [hWildSpawnIdle]
	inc a
	ldh [hWildSpawnIdle], a
	cp WILD_SPAWN_IDLE_FRAMES / 2
	jr z, .halfway
	cp WILD_SPAWN_IDLE_FRAMES
	ret c
	xor a
	ldh [hWildSpawnIdle], a
	call AgeWildSpawns
.spawn
	call MarkRepelledSpawns ; (the party may have changed: a level up, a swap)
	ld hl, wWildSpawnStepPending
	bit WILD_SPAWN_PENDING_RESPAWN_F, [hl]
	ret nz
	call CheckWildSpawnsAllowed
	ret c
	call CheckWildSpawnRoom
	ret c
	ld hl, wWildSpawnStepPending
	ld a, [hl]
	or 1 << WILD_SPAWN_PENDING_RESPAWN_F | 1 << WILD_SPAWN_PENDING_IDLE_F
	ld [hl], a
	ret

.halfway
	farcall CheckFrenzyMusk
	ret z
	jr .spawn

AgeWildSpawns:
; Each spawn but the shiny ones and the ones already going ages a tick: one
; with none left is taken away as a reset's are (WildSpawnResetFrame).
	ld d, WILD_SPAWN_AGE
	jr _MarkWildSpawns

CullOffGroundSpawns:
; When the player's ground (GetPlayerSpawnGround) isn't the one noted
; (SPAWN_PLAYER_ON_WATER_F), note it, and on a map with both grounds take away
; the spawns (but the shiny ones) off screen (no object struct) on the other
; ground: the player started
; or stopped surfing, and new ones come in on their ground (GetQuotaSpawnGround).
	call GetPlayerSpawnGround
	ld d, a
	add a
	assert 1 << SPAWN_ON_WATER_F << 1 == 1 << SPAWN_PLAYER_ON_WATER_F
	ld hl, wWildSpawnGround
	xor [hl]
	and 1 << SPAWN_PLAYER_ON_WATER_F
	ret z ; the same ground
	xor [hl]
	ld [hl], a
	and SPAWN_GROUND_MASK
	cp SPAWN_GROUND_MASK
	ret nz ; one ground: no quota, they stay
	ld a, FIRST_SPAWN_OBJECT
.loop
	push af
	call GetMapObject
	call IsWildSpawn
	jr nz, .next
	ld a, [bc] ; MAPOBJECT_OBJECT_STRUCT_ID
	inc a
	jr nz, .next ; shown
	call GetSpawnGround
	cp d
	jr z, .next
	ld hl, MAPOBJECT_SPAWN_SPECIES + 1
	add hl, bc
	bit SPAWN_SHINY_F, [hl]
	jr nz, .next
	pop af
	push af
	push de
	call RemoveWildSpawn
	pop de
.next
	pop af
	inc a
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	ret

GetPlayerSpawnGround:
; a = the ground (SPAWN_ON_* bit) of the player's spot, from the map: on map
; entry, wPlayerTileCollision (CheckOnWater) isn't the new map's yet.
; Preserves de and hl.
	push de
	push hl
	ld a, [wXCoord]
	add 4
	ld d, a
	ld a, [wYCoord]
	add 4
	ld e, a
	call GetCoordTileCollision
	call GetTilePermission
	pop hl
	pop de
	cp WATER_TILE
	ld a, 1 << SPAWN_ON_WATER_F
	ret z
	ld a, 1 << SPAWN_ON_LAND_F
	ret

GetQuotaSpawnGround:
; a = the ground (SPAWN_ON_* bits) a new spawn may come on: the map's, but on a
; map with both, only the player's once MAX_OFF_GROUND_SPAWNS spawns (not ones
; going away) are on the other. Preserves de.
	ld a, [wWildSpawnGround]
	and SPAWN_GROUND_MASK
	cp SPAWN_GROUND_MASK
	ret nz ; one ground: no quota
	push de
	call GetPlayerSpawnGround
	ld d, a
	ld e, 0 ; spawns on the other ground
	ld a, FIRST_SPAWN_OBJECT
.loop
	push af
	call GetMapObject
	call IsWildSpawn
	jr nz, .next
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	bit OW_RESET_F, [hl]
	jr nz, .next ; going away
	call GetSpawnGround
	cp d
	jr z, .next
	inc e
.next
	pop af
	inc a
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	ld a, e
	cp MAX_OFF_GROUND_SPAWNS
	ld a, d
	pop de
	ret nc ; the player's only
	ld a, SPAWN_GROUND_MASK
	ret

WildSpawnResetFrame:
; Take away one spawn a reset marked (OW_RESET_F): at once if it's off screen
; (no object struct), or with a puff (ShowSpawnPoof) if it's on screen and no
; emote is up (SpawnPuffOnScreen: the top row too). One that may be in view
; but can't have a puff (just outside the screen while the player moves, or an
; emote is up) waits. Carry if one was taken away or asked for its puff.
; Once none is left, the reset is done.
	ld de, FIRST_SPAWN_OBJECT ; d: marked ones left, e: map object
.loop
	push de
	ld a, e
	call GetMapObject
	call IsWildSpawn
	jr nz, .next
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	bit OW_RESET_F, [hl]
	jr z, .next
	pop de
	push de
	ld a, e
	call IsSpawnPoofing
	jr z, .left
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .remove
	call SpawnPuffOnScreen
	jr nc, .no_puff
	ld a, [wSpawnEmote]
	and a
	jr nz, .left
	pop de
	ld a, e
	or SPAWN_EMOTE_POOF
	ld [wSpawnEmote], a
	scf
	ret

.no_puff
; hidden (a Hider) or outside the screen: mid-step, the scroll may show it, so
; it waits; with the player standing, it isn't seen (and waiting would hold up
; the idle spawns' search): at once
	ld a, [wPlayerStepFlags]
	bit PLAYERSTEP_CONTINUE_F, a
	jr nz, .left
	; fallthrough

.remove
	pop de
	ld a, e
	call RemoveWildSpawn
	scf
	ret

.left
	pop de
	inc d
	push de
.next
	pop de
	inc e
	ld a, e
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	ld a, d
	and a
	ret nz ; nc
	ld hl, wWildSpawnStepPending
	res WILD_SPAWN_PENDING_RESET_F, [hl]
	ret ; nc

WildSpawnFrame::
; HandleMap, on each overworld frame with work pending: the step CountStep
; counted (WildSpawnStep), a reset's take-away (WildSpawnResetFrame), or a
; frame's share of the search for a new spawn's spot. First, a spawn in view
; with no sprite yet gets one (WildSpawnShowFrame). Not on the frame a step
; ends: that frame also loads the map for the next step.
	ld a, [wPlayerStepFlags]
	bit PLAYERSTEP_STOP_F, a
	ret nz
	ld hl, wWildSpawnStepPending
	bit WILD_SPAWN_PENDING_SHOW_F, [hl]
	jr z, .step
	call WildSpawnShowFrame
	ret c ; that's this frame's work
	ld hl, wWildSpawnStepPending
.step
	bit WILD_SPAWN_PENDING_STEP_F, [hl]
	jr z, .reset
	res WILD_SPAWN_PENDING_STEP_F, [hl]
	jmp WildSpawnStep

.reset
	bit WILD_SPAWN_PENDING_RESET_F, [hl]
	jr z, .respawn
	call WildSpawnResetFrame
	ret c ; that's this frame's work
	ld hl, wWildSpawnStepPending
	bit WILD_SPAWN_PENDING_RESET_F, [hl]
	ret nz ; some wait: so did the search for them (with a respawn's search, the frame ran long)
.respawn
	bit WILD_SPAWN_PENDING_RESPAWN_F, [hl]
	ret z
	call CheckWildSpawnsAllowed
	jr c, .done
	call CheckWildSpawnRoom
	jr c, .done
; outside the screen, but on the last round nearer (with a puff), so a small
; patch of grass around the player still refills; not while an emote or the
; map name sign is up (the puff needs them gone). A standing player's is on
; screen (WildSpawnIdleFrame): it waits for them.
	ld a, [wSpawnEmote]
	ld hl, wLandmarkSignTimer
	or [hl]
	ld e, a
	ld a, [wWildSpawnStepPending]
	bit WILD_SPAWN_PENDING_IDLE_F, a
	jr z, .walking
	ld a, e
	and a
	ret nz
	ld e, WILD_SPAWN_MIN_DISTANCE | 1 << SPAWN_SPOT_ON_SCREEN_F
	jr .got_distance

.walking
	ld a, e
	and a
	ld e, WILD_SPAWN_OFFSCREEN_DISTANCE
	jr nz, .got_distance
	ld a, [wWildSpawnStepPending]
	and %11 * WILD_SPAWN_PENDING_ROUND
	cp (WILD_SPAWN_TRIES / WILD_SPAWN_FRAME_TRIES - 1) * WILD_SPAWN_PENDING_ROUND
	jr c, .got_distance
	ld e, WILD_SPAWN_NEAR_DISTANCE
.got_distance
	ld d, WILD_SPAWN_FRAME_TRIES
	call AddWildSpawn
	jr c, .no_spot
; in view: its sprite is built on a later frame (WildSpawnShowFrame); a
; standing player's shows its tell first (ShowSpawnPoof)
	ld hl, wWildSpawnStepPending
	set WILD_SPAWN_PENDING_SHOW_F, [hl]
	bit WILD_SPAWN_PENDING_IDLE_F, [hl]
	jr z, .done
	call GetMapObject
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	set SPAWN_TELL_F, [hl]
	jr .done

.no_spot
; no spot yet: search again on the next frame, up to WILD_SPAWN_TRIES in all
	ld hl, wWildSpawnStepPending
	ld a, [hl]
	add WILD_SPAWN_PENDING_ROUND
	ld [hl], a
	and %11 * WILD_SPAWN_PENDING_ROUND
	cp WILD_SPAWN_TRIES / WILD_SPAWN_FRAME_TRIES * WILD_SPAWN_PENDING_ROUND
	ret c
.done
; found, no spot (the next step tries again), no longer allowed, or full
	ld hl, wWildSpawnStepPending
	ld a, [hl]
	and ~(%11 * WILD_SPAWN_PENDING_ROUND | 1 << WILD_SPAWN_PENDING_RESPAWN_F | 1 << WILD_SPAWN_PENDING_IDLE_F)
	ld [hl], a
	ret

WildSpawnShowFrame:
; Build, a stage a frame (wSpawnBuild), the sprite of a spawn in the object
; structs' range with no object struct yet: one that scrolled in (CheckObject-
; EnteringVisibleRange leaves it to this) or a respawn. Its follower sprite is
; decompressed, then masked and reordered, then its object struct copies it
; (ShowNewWildSpawn): all on one frame took most of it, and walking dropped a
; frame. A stage only follows the last within WILD_SPAWN_BUILD_MAX_FRAMES
; (else it starts again: the buffer may have been used meanwhile). Carry if a
; stage was done. Once none is left but ones that wait for an emote to go, or
; none at all, or there's no object struct free, nc; then only waiting ones
; keep it pending.
	ld a, [wSpawnBuild]
	and a
	jr z, .find
	ldh a, [hVBlankCounter]
	ld hl, wSpawnBuildFrame
	sub [hl]
	cp WILD_SPAWN_BUILD_MAX_FRAMES + 1
	jr nc, .restart
	ld a, [wSpawnBuild]
	and WILDSPAWN_EVENT_OBJECT_MASK
	ld e, a
	call IsSpawnToShow
	jr nc, .restart ; shown, taken away or out of range meanwhile
	ld a, [wSpawnBuild]
	and WILD_SPAWN_BUILD_STAGE_MASK
	cp WILD_SPAWN_BUILD_DECOMPRESSED
	jr nz, .copy
; mask and reorder
	push de
	ld hl, MAPOBJECT_MOVEMENT
	add hl, bc
	ld a, [hl]
	call FinishSpawnSprite
	pop de
	ld a, e
	or WILD_SPAWN_BUILD_READY
	jr .stage_done

.copy
	ld a, [wPlayerStepFlags]
	bit PLAYERSTEP_MIDAIR_F, a
	jr nz, .hold ; (a ledge jump: FixSpawnSpriteMidStep doesn't count it)
	call SpawnSpotTaken
	jr c, .restart ; (the others go first)
	call SpawnMustWait
	jr c, .hold
	ld a, e
	or WILD_SPAWN_BUILD_COPY
	ld [wSpawnBuild], a
	push de
	ld a, e
	call ShowNewWildSpawn
	pop de
	xor a
	ld [wSpawnBuild], a
	ldh a, [hVBlankCounter]
	ld [wSpawnBuildFrame], a ; (no emote now: WildSpawnEmoteRequest)
	ld a, e
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .none ; no object struct free: the next one to scroll in tries again
	scf
	ret

.hold
; on screen while an emote is up: its tiles stay ready (nothing else here
; uses the buffer) until it goes
	ldh a, [hVBlankCounter]
	ld [wSpawnBuildFrame], a
	and a
	ret

.restart
	xor a
	ld [wSpawnBuild], a
.find
	ld de, FIRST_SPAWN_OBJECT ; d: waiting ones, e: map object
.loop
	call IsSpawnToShow
	jr nc, .next
	call SpawnMustWait
	jr c, .wait
	call SpawnSpotTaken
	jr c, .wait
; decompress its follower sprite
	ld hl, MAPOBJECT_SPAWN_SPECIES
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push de
	call DecompressSpawnSprite
	pop de
	ld a, e
	or WILD_SPAWN_BUILD_DECOMPRESSED
.stage_done
	ld [wSpawnBuild], a
	ldh a, [hVBlankCounter]
	ld [wSpawnBuildFrame], a
	scf
	ret

.wait
	inc d
.next
	inc e
	ld a, e
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	ld a, d
	and a
	ret nz ; nc
.none
	ld hl, wWildSpawnStepPending
	res WILD_SPAWN_PENDING_SHOW_F, [hl]
	and a
	ret

IsSpawnToShow:
; carry if map object e is a spawn in the object structs' range with no object
; struct, and not hidden (a teleporter's move); bc = the map object.
; Preserves de.
	ld a, e
	call GetMapObject
	call IsWildSpawn
	jr nz, .no
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr nz, .no ; shown
	ld hl, wObjectMasks
	ld a, l
	add e
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and a
	jr nz, .no
	jr SpawnInStructRange

.no
	and a
	ret

SpawnMustWait:
; carry if map object bc, a spawn, is on screen (the top row too, for the
; puff) while an emote is up: it can't come in under a puff yet. An unseen
; Hider never waits (it has no puff). Preserves bc and de.
	ld hl, MAPOBJECT_X_COORD
	add hl, bc
	ld a, [hl]
	ld hl, wXCoord
	sub [hl]
	cp SCREEN_WIDTH / 2
	jr nc, .no
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	ld a, [hl]
	ld hl, wYCoord
	sub [hl]
	cp SCREEN_HEIGHT / 2
	jr nc, .no
	call IsUnseenHider
	jr z, .no
	ld a, [wSpawnEmote]
	and a
	ret z ; nc
	scf
	ret

.no
	and a
	ret

SpawnSpotTaken:
; carry if an object struct, the player's too, is on map object bc's spot or
; stepping off it: the spawn waits until it's free, or it would come in on
; the player (the player walks over a spawn with no object struct yet).
; Preserves bc and de.
	push bc
	push de
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	ld a, [hli]
	ld e, a
	ld d, [hl] ; MAPOBJECT_X_COORD
	ldh a, [hMapObjectIndex]
	ld b, a
	ldh a, [hObjectStructIndex]
	ld c, a
	push bc
	ld a, -1 ; no object struct is skipped
	ldh [hMapObjectIndex], a
	farcall IsNPCAtCoord
	pop bc
	ld a, c
	ldh [hObjectStructIndex], a
	ld a, b
	ldh [hMapObjectIndex], a
	pop de
	pop bc
	ret

SpawnInStructRange:
; carry if map object bc is where it has an object struct when shown: the
; screen and a step around it (InitializeVisibleSprites)
	ld hl, MAPOBJECT_X_COORD
	add hl, bc
	ld a, [hl]
	inc a
	ld hl, wXCoord
	sub [hl]
	cp MAPOBJECT_SCREEN_WIDTH
	ret nc
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	ld a, [hl]
	inc a
	ld hl, wYCoord
	sub [hl]
	cp MAPOBJECT_SCREEN_HEIGHT
	ret

ShowNewWildSpawn:
; A spawn on map object a inside the object structs' range around the player,
; with no object struct, gets one now, and on screen it comes in under a puff
; (SPAWN_EMOTE_POOF; WildSpawnEmote then shows it): carry instead if it's on
; screen while an emote is up, or something stands on its spot
; (SpawnSpotTaken), so it waits (WildSpawnShowFrame). Off screen it
; is shown at once; a Hider is hidden. Building its sprite takes most of a
; frame: WildSpawnShowFrame does one a frame, never on the one a step ends.
	ld e, a
	call GetMapObject
	call SpawnInStructRange
	ret nc ; (not in range: nothing to do)
	call SpawnMustWait
	ret c
	call SpawnSpotTaken
	ret c
	ldh a, [hMapObjectIndex]
	push af
	ldh a, [hObjectStructIndex]
	push af
	push de
	ld a, e
	call UnmaskCopyMapObjectStruct
	pop de
	ld a, e
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .done ; no object struct free
	push bc
	call GetObjectStruct
	call FixSpawnSpriteMidStep
	pop bc
	call IsUnseenHider
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	jr z, .unseen_hider
	call SpawnPuffOnScreen
	jr nc, .no_tell ; off screen
	ld a, [wSpawnEmote]
	and a
	jr nz, .no_tell
; hidden until its puff, or first its tell (WildSpawnEmoteRequest: it loads
; the puff's tiles, which takes a frame, so not here)
	ld a, e
	or SPAWN_EMOTE_POOF
	ld [wSpawnEmote], a
	call .Hide
	jr .done

.unseen_hider
; unseen until the player comes close: no puff
	call GetObjectStruct
	call .Hide
.no_tell
; shown with no puff: no tell either
	ld a, e
	call GetMapObject
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	res SPAWN_TELL_F, [hl]
.done
	pop af
	ldh [hObjectStructIndex], a
	pop af
	ldh [hMapObjectIndex], a
	and a ; built (or no object struct free)
	ret

.Hide:
	ld hl, OBJECT_FLAGS1
	add hl, bc
	set INVISIBLE_F, [hl]
	ret

FixSpawnSpriteMidStep:
; Object struct bc was just made on a frame between steps: WildSpawnFrame runs
; before this frame's step, so the screen has scrolled part of the way, and
; CopyObjectStruct placed the sprite as if it hadn't (as at a step's end, the
; only time the game made object structs). Off by up to a tile, the spawn was
; drawn beside its tile: the player walked over it. Take that scroll out: the
; step vector v times the frames done, 16 * sign(v) - v * (frames left).
; Preserves bc and de.
	ld a, [wPlayerStepFlags]
	and (1 << PLAYERSTEP_CONTINUE_F) | (1 << PLAYERSTEP_STOP_F)
	cp 1 << PLAYERSTEP_CONTINUE_F
	ret nz ; standing, or the step just ended (wXCoord and wYCoord are new)
	push de
	ld a, [wPlayerStepVectorX]
	ld hl, OBJECT_SPRITE_X
	call .Fix
	ld a, [wPlayerStepVectorY]
	ld hl, OBJECT_SPRITE_Y
	call .Fix
	pop de
	ret

.Fix:
	and a
	ret z
	ld d, a
	add hl, bc
	ld a, [wPlayerStruct + OBJECT_STEP_DURATION]
	ld e, a ; the frames left
	ld a, TILE_WIDTH * 2
	bit 7, d
	jr z, .got_step
	ld a, -TILE_WIDTH * 2
.got_step
	inc e
	jr .count
.loop
	sub d
.count
	dec e
	jr nz, .loop
	ld e, a ; the scroll so far
	ld a, [hl]
	sub e
	ld [hl], a
	ret

IsUnseenHider:
; z if map object bc is a Hider not yet revealed. Preserves bc and de.
	ld hl, MAPOBJECT_SPAWN_STATE
	add hl, bc
	bit WILDSPAWN_ACTIVE_F, [hl]
	ret nz
	ld a, [hl]
	and WILDSPAWN_BEHAVIOR_MASK
	cp OW_HIDER
	ret

SpawnStructOnScreen:
; carry if object struct a is visible and on screen, with room above it for
; an emote (the sparkle); bc = the object struct. Preserves de.
	push de
	ld d, SPARKLE_SCREEN_BELOW + SPARKLE_SCREEN_ABOVE + 1 ; rows
	jr _SpawnStructOnScreen

SpawnPuffOnScreen:
; carry if object struct a is visible and on screen, the top row too: a puff
; is drawn over the spawn, not above it; bc = the object struct. Preserves de.
	push de
	ld d, SPARKLE_SCREEN_BELOW + SPARKLE_SCREEN_ABOVE + 2 ; rows
_SpawnStructOnScreen:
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
	jr nc, .done
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, [wPlayerMapY]
	sub [hl]
	add SPARKLE_SCREEN_BELOW
	cp d
	jr .done

.no
	and a
.done
	pop de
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
; The player bumped into object struct bc: if it's a spawn, start the battle;
; not while it's hidden (for its tell, the rustle, or its puff), so it has
; been seen first.
	ld hl, OBJECT_FLAGS1
	add hl, bc
	bit INVISIBLE_F, [hl]
	ret nz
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
; a burrower (or nowhere, if there's no free spot), on its own ground: water
; for one on water, though the map has land too.
	ldh a, [hLastTalked]
	call GetMapObject
	ld a, [wWildSpawnGround]
	push af
	call GetSpawnGround
	ld [wWildSpawnGround], a
	call .Move
	pop af
	ld [wWildSpawnGround], a
	ret

.Move:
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

GetSpawnGround:
; a = the ground (SPAWN_ON_* bit) of the spawn in map object bc: it stays on
; it when it moves away. Preserves bc and de.
	ld hl, MAPOBJECT_MOVEMENT
	add hl, bc
	ld a, [hl]
	cp SPRITEMOVEDATA_WILDSPAWN_SWIM
	ld a, 1 << SPAWN_ON_WATER_F
	ret z
	ld a, 1 << SPAWN_ON_LAND_F
	ret

WildSpawnScript::
	faceplayer
	callasm WildSpawnLoadBattle
	startbattle
	callasm WildSpawnRemoveLastTalked
	reloadmapafterbattle
	checkflag ENGINE_BUG_CONTEST_TIMER
	iftrue .BugCatchingContest
	end

.BugCatchingContest:
; the contest is over once the last Park Ball is thrown
	readmem wParkBallsRemaining
	iffalse .OutOfBalls
	end

.OutOfBalls:
	farsjump BugCatchingContestOutOfBallsScript

WildSpawnLoadBattle:
; Set up a single wild battle with the spawn hLastTalked: its species, level
; and shininess, with new DVs (as PrerollWildPokepic does). In the
; Bug-Catching Contest, it's a contest battle.
	ldh a, [hLastTalked]
	call GetMapObject
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	ld a, [hl]
	and SPAWN_LEVEL_MASK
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
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	ld a, BATTLETYPE_NORMAL
	jr z, .got_type
	ld a, BATTLETYPE_CONTEST
.got_type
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
	ld d, a
	call GetMapObject
	call IsWildSpawn
	ret nz
; a reset's puff takes the spawn away; a respawn's shows it, and its tell
; asks for its puff
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	bit OW_RESET_F, [hl]
	ld a, d
	jmp nz, RemoveWildSpawn
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	bit SPAWN_TELL_F, [hl]
	jr z, .show
	res SPAWN_TELL_F, [hl]
	or SPAWN_EMOTE_POOF
	ld [wSpawnEmote], a
	ret

.show
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z ; (scrolled out meanwhile: shown when it's back)
	call GetObjectStruct
	ld hl, OBJECT_FLAGS1
	add hl, bc
	res INVISIBLE_F, [hl]
	ret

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
; With no spawn emote shown: show the emote a spawn asked for over it, or else
; the sparkle of a shiny spawn on screen (first the request: the sparkle would
; overwrite it, and a respawn waits hidden for its puff). Not on the frame a
; spawn's sprite was copied (WildSpawnShowFrame): with the emote's objects,
; a weather fade's frame ran past VBlank.
	ld a, [wSpawnBuild]
	and a
	jr nz, .not_copied
	ldh a, [hVBlankCounter]
	ld hl, wSpawnBuildFrame
	cp [hl]
	ret z
.not_copied
	ld hl, wSpawnEmote
	ld a, [hl]
	and a
	jmp z, WildSpawnSparkle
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
; an emote object over object struct a, with palette c (0: the emote's own);
; none if that palette would take the follower's slot (CheckFreeObjPal), so
; a puff or sparkle doesn't hide the follower
	push af
	ld a, c
	and a
	jr nz, .got_check
	ld a, PAL_OW_EMOTE_BLACK ; SpawnEmote.EmoteObject's
.got_check
	farcall CheckFreeObjPal
	jr nc, .palette_free
	pop af
	ret

.palette_free
	pop af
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
	farcall InitTempObject ; (and its palette: CopyTempObjectToObjectStruct)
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
; WILD_SPAWN_POOF_FRAMES frames, then WildSpawnEmote takes it away (one a reset
; marked) or shows it (a respawn: ShowNewWildSpawn). A water spawn that goes
; dives instead (a ripple), and a standing player's new one (SPAWN_TELL_F)
; shows its tell first (a rustle, dust in a cave, or a ripple): WildSpawnEmote
; then asks for its puff. The puff starts invisible: ShowPoofEmote shows it.
	push de
	ld a, d
	call GetObjectStruct
	ld hl, OBJECT_FLAGS1
	add hl, bc
	set INVISIBLE_F, [hl]
	ld a, e
	and WILDSPAWN_EVENT_OBJECT_MASK
	call GetMapObject
	call GetSpawnGround
	and 1 << SPAWN_ON_WATER_F
	ld e, a ; nz: on water
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	bit OW_RESET_F, [hl]
	ld hl, SpawnPoofs.puff
	jr z, .coming
	ld a, e
	and a
	jr z, .got_poof
	ld hl, SpawnPoofs.dive
	jr .got_poof

.coming
	push hl
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	bit SPAWN_TELL_F, [hl]
	pop hl
	jr z, .got_poof
	ld hl, SpawnPoofs.ripple
	ld a, e
	and a
	jr nz, .got_poof
	ld hl, SpawnPoofs.rustle
	ld a, [wEnvironment]
	cp CAVE
	jr z, .dust
	cp DUNGEON
	jr nz, .got_poof
.dust
	ld hl, SpawnPoofs.dust
.got_poof
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	call LoadSpawnEmoteGFX
	pop hl
	pop de
	push de
	ld a, [hli]
	ld c, a
	push hl
	ld a, d
	call SpawnEmoteObject
	call FindSpawnEmote
	jr c, .no_puff
	ld hl, OBJECT_FLAGS1
	add hl, de
	set INVISIBLE_F, [hl]
.no_puff
	pop hl
	ld a, [hli]
	ld e, a
	ld d, 0
	ld c, [hl] ; its frames
	push bc
	call PlaySFX
	pop bc
	pop de
	ld a, e
	jmp _ShowSpawnEmote

SpawnPoofs:
; gfx (in this bank), palette, sound, frames
MACRO spawn_poof
	dw \1
	db \2, \3, \4
	assert \3 < $100
ENDM
.puff   spawn_poof PuffEmoteGFX,   PAL_OW_EMOTE_GRAY,  SFX_BALL_POOF,     WILD_SPAWN_POOF_FRAMES
.dive   spawn_poof RippleEmoteGFX, PAL_OW_EMOTE_BLUE,  SFX_WATER_GUN,     WILD_SPAWN_DIVE_FRAMES
.ripple spawn_poof RippleEmoteGFX, PAL_OW_EMOTE_BLUE,  SFX_WATER_GUN,     WILD_SPAWN_TELL_FRAMES
.rustle spawn_poof RustleEmoteGFX, PAL_OW_EMOTE_GREEN, SFX_GRASS_RUSTLE,  WILD_SPAWN_TELL_FRAMES
.dust   spawn_poof RustleEmoteGFX, PAL_OW_EMOTE_GRAY,  SFX_GRASS_RUSTLE,  WILD_SPAWN_TELL_FRAMES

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

DecompressSpawnSprite:
; The follower sprite of species key hl (bit 15, a shiny, doesn't count) and
; its mask into SPAWN_BUFFER and SPAWN_MASK_BUFFER.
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
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld a, b
	ld de, SPAWN_BUFFER ; the mask follows in SPAWN_MASK_BUFFER
	call FarDecompress
	pop af
	ldh [rSVBK], a
	ret

FinishSpawnSprite:
; DecompressSpawnSprite's sprite, masked and reordered into SPAWN_MASK_BUFFER
; as LoadSpawnSprite copies it; a = the spawn's movement: a swimming one's
; (SPRITEMOVEDATA_WILDSPAWN_SWIM) takes its ripple (AddSwimRipple)
	ld d, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	push de
	call LoadSpawnSprite.ApplyMask
	call LoadSpawnSprite.Reorder
	pop af
	cp SPRITEMOVEDATA_WILDSPAWN_SWIM
	call z, AddSwimRipple
	pop af
	ldh [rSVBK], a
	ret

AddSwimRipple:
; A swimming spawn's tiles in SPAWN_MASK_BUFFER: each standing frame's last 4
; rows are under water (SwimRippleGFX), and each walking frame sits a pixel
; lower over the ripple's second frame, so it bobs as it steps, or as it
; stands (InitSprite)
	ld hl, SPAWN_MASK_BUFFER
	ld c, 3 ; down, up, side
.loop
	push bc
	push hl
	ld bc, 2 tiles + 8 ; its bottom tiles' last 4 rows
	add hl, bc
	ld de, SwimRippleGFX
	call .Ripple
	call .Ripple
	pop hl
	push hl
	push de ; the ripple's second frame
	ld bc, 12 tiles ; its walking frame
	add hl, bc
; each bottom tile takes its top tile's last row, then the top tiles move
	push hl
	call .ShiftColumn
	pop hl
	push hl
	ld bc, 1 tiles
	add hl, bc
	call .ShiftColumn
	pop hl
	ld bc, 2 tiles + 8
	add hl, bc
	pop de
	call .Ripple
	call .Ripple
	pop hl
	ld bc, 4 tiles
	add hl, bc
	pop bc
	dec c
	jr nz, .loop
	ret

.Ripple:
; 4 rows from de to hl; hl = the same rows of the next tile
	ld b, 8
.ripple_loop
	ld a, [de]
	inc de
	ld [hli], a
	dec b
	jr nz, .ripple_loop
	ld bc, 8
	add hl, bc
	ret

.ShiftColumn:
; top tile hl and the bottom tile under it (2 tiles on) a pixel lower
	push hl
	ld de, 1 tiles - 2
	add hl, de
	ld a, [hli]
	ld e, a
	ld d, [hl] ; its last row
	ld bc, 2 tiles - (1 tiles - 1)
	add hl, bc
	call .ShiftDown
	pop hl
	ld de, 0
	; fallthrough

.ShiftDown:
; tile hl a pixel lower (its last row goes), with row de on top
	push de
	ld de, 1 tiles - 1
	add hl, de
	ld d, h
	ld e, l
	dec de
	dec de
	ld b, 1 tiles - 2
.shift
	ld a, [de]
	ld [hld], a
	dec de
	dec b
	jr nz, .shift
	pop de
	ld a, d
	ld [hld], a
	ld [hl], e
	ret

LoadSpawnSprite::
; GetUsedSprite for SPRITE_SPAWN_1 and up: the species' follower sprite (with
; its white made colour 1, as the sprite has one layer), its standing frames
; at tile hUsedSpriteTile and, unless wSpriteFlags bit 5 is set, its walking
; frames at the same tile in vTiles1 (as for a walking sprite).
; WildSpawnShowFrame may have built the tiles over the last frames.
	ldh a, [hUsedSpriteIndex]
	sub SPRITE_SPAWN_1
	call _GetSpawnSlotSpecies
	ld b, a ; its movement
	ld a, h
	or l
	ret z
	ld a, [wSpawnBuild]
	and WILD_SPAWN_BUILD_STAGE_MASK
	cp WILD_SPAWN_BUILD_COPY
	jr z, .ready
	push bc
	call DecompressSpawnSprite
	pop af ; its movement
	call FinishSpawnSprite
.ready
	ld a, [wSpriteFlags]
	ld c, a ; bit 5: VRAM bank 0, no walking frames
	ldh a, [rVBK]
	push af
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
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
; Timid ones don't, nor a hidden one (it must be seen first)
	call .FacePlayer
	call .Mods
	bit OW_TIMID_F, a
	jr nz, .wait
	ld hl, OBJECT_FLAGS1
	add hl, de
	bit INVISIBLE_F, [hl]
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
; c if a Repel keeps it from starting a battle (a shiny one that stayed): it's
; lower in level than the party's highest (RepelKeepsAway), Bold or not
	push hl
	ld hl, MAPOBJECT_SPAWN_LEVEL
	add hl, bc
	ld a, [hl]
	and SPAWN_LEVEL_MASK
	call RepelKeepsAway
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

; aligned for GDMA (LoadSpawnEmoteGFX): else Get2bpp waits a frame, and a
; puff while walking dropped one
	align 4
SparkleEmoteGFX: INCBIN "gfx/emotes/sparkle.2bpp"
	assert @ % 16 == 0
PuffEmoteGFX: INCBIN "gfx/emotes/puff.2bpp"
	assert @ % 16 == 0
RippleEmoteGFX: INCBIN "gfx/emotes/ripple.2bpp"
	assert @ % 16 == 0
RustleEmoteGFX: INCBIN "gfx/emotes/rustle.2bpp"

SwimRippleGFX:
; AddSwimRipple: the last 4 rows of a swimming spawn's bottom tiles (left,
; right), as it stands, then as it walks or bobs; white (colour 1) where it
; meets the water
	dw `00111111, `11000000, 0, 0
	dw `11111100, `00000011, 0, 0
	dw `00111111, `01100000, `10000000, 0
	dw `11111100, `00000110, `00000001, 0
	assert @ - SwimRippleGFX == 2 tiles
