; object_struct members (see macros/ram.asm)
rsreset
DEF OBJECT_SPRITE           rb ; 00
DEF OBJECT_MAP_OBJECT_INDEX rb ; 01
DEF OBJECT_SPRITE_TILE      rb ; 02
DEF OBJECT_MOVEMENT_TYPE    rb ; 03
DEF OBJECT_FLAGS1           rb ; 04
DEF OBJECT_FLAGS2           rb ; 05
DEF OBJECT_PALETTE          rb ; 06
DEF OBJECT_WALKING          rb ; 07
DEF OBJECT_DIRECTION        rb ; 08
DEF OBJECT_STEP_TYPE        rb ; 09
DEF OBJECT_STEP_DURATION    rb ; 0a
DEF OBJECT_ACTION           rb ; 0b
DEF OBJECT_STEP_FRAME       rb ; 0c
DEF OBJECT_FACING           rb ; 0d
DEF OBJECT_TILE_COLLISION   rb ; 0e
DEF OBJECT_LAST_TILE        rb ; 0f
DEF OBJECT_MAP_X            rb ; 10
DEF OBJECT_MAP_Y            rb ; 11
DEF OBJECT_LAST_MAP_X       rb ; 12
DEF OBJECT_LAST_MAP_Y       rb ; 13
DEF OBJECT_INIT_X           rb ; 14
DEF OBJECT_INIT_Y           rb ; 15
DEF OBJECT_RADIUS           rb ; 16
DEF OBJECT_SPRITE_X         rb ; 17
DEF OBJECT_SPRITE_Y         rb ; 18
DEF OBJECT_SPRITE_X_OFFSET  rb ; 19
DEF OBJECT_SPRITE_Y_OFFSET  rb ; 1a
DEF OBJECT_MOVEMENT_INDEX   rb ; 1b
DEF OBJECT_STEP_INDEX       rb ; 1c
DEF OBJECT_1D               rb ; 1d
DEF OBJECT_1E               rb ; 1e
DEF OBJECT_JUMP_HEIGHT      rb ; 1f
DEF OBJECT_RANGE            rb ; 20
DEF OBJECT_PAL_INDEX        rb ; 21
DEF OBJECT_SPAWN_DX         rb ; 22 WildSpawnBrain: player x - its x (wild spawns only)
DEF OBJECT_SPAWN_DY         rb ; 23 WildSpawnBrain: player y - its y (wild spawns only)
                            rb_skip 4
DEF OBJECT_LENGTH EQU _RS
DEF NUM_OBJECT_STRUCTS EQU 13 ; see wObjectStructs
DEF FIRST_VRAM1_OBJECT_STRUCT EQU 10

; object_struct OBJECT_DIRECTION values
DEF OW_DOWN  EQU DOWN  << 2
DEF OW_UP    EQU UP    << 2
DEF OW_LEFT  EQU LEFT  << 2
DEF OW_RIGHT EQU RIGHT << 2

; object_struct OBJECT_FLAGS1 bit flags
	const_def
	const INVISIBLE_F     ; 0
	const WONT_DELETE_F   ; 1
	const FIXED_FACING_F  ; 2
	const SLIDING_F       ; 3
	const NOCLIP_TILES_F  ; 4
	const MOVE_ANYWHERE_F ; 5
	const NOCLIP_OBJS_F   ; 6
	const EMOTE_OBJECT_F  ; 7

DEF INVISIBLE     EQU 1 << INVISIBLE_F
DEF WONT_DELETE   EQU 1 << WONT_DELETE_F
DEF FIXED_FACING  EQU 1 << FIXED_FACING_F
DEF SLIDING       EQU 1 << SLIDING_F
DEF NOCLIP_TILES  EQU 1 << NOCLIP_TILES_F
DEF MOVE_ANYWHERE EQU 1 << MOVE_ANYWHERE_F
DEF NOCLIP_OBJS   EQU 1 << NOCLIP_OBJS_F
DEF EMOTE_OBJECT  EQU 1 << EMOTE_OBJECT_F

; object_struct OBJECT_FLAGS2 bit flags
	const_def
	const LOW_PRIORITY_F  ; 0
	const HIGH_PRIORITY_F ; 1
	const OBJ_FLAGS2_2    ; 2
	const OVERHEAD_F      ; 3
	const USE_OBP1_F      ; 4
	const FROZEN_F        ; 5
	const OBJ_FLAGS2_6    ; 6
	const OBJ_FLAGS2_7    ; 7

DEF LOW_PRIORITY  EQU 1 << LOW_PRIORITY_F
DEF HIGH_PRIORITY EQU 1 << HIGH_PRIORITY_F
DEF OVERHEAD      EQU 1 << OVERHEAD_F
DEF USE_OBP1      EQU 1 << USE_OBP1_F

; object_struct OBJECT_PALETTE bit flags
	const_def 5
	const SWIMMING_F         ; 5
	const STRENGTH_BOULDER_F ; 6
	const BIG_OBJECT_F       ; 7

DEF SWIMMING         EQU 1 << SWIMMING_F
DEF STRENGTH_BOULDER EQU 1 << STRENGTH_BOULDER_F
DEF BIG_OBJECT       EQU 1 << BIG_OBJECT_F

; facing attribute bit flags
DEF RELATIVE_ATTRIBUTES_F EQU 1
DEF ABSOLUTE_TILE_ID_F    EQU 2

DEF RELATIVE_ATTRIBUTES EQU 1 << RELATIVE_ATTRIBUTES_F
DEF ABSOLUTE_TILE_ID    EQU 1 << ABSOLUTE_TILE_ID_F

; map_object struct members (see macros/ram.asm)
; struct initialized by object_event macro (see macros/scripts/maps.asm)
rsreset
DEF MAPOBJECT_OBJECT_STRUCT_ID rb ; 0
DEF MAPOBJECT_SPRITE           rb ; 1
DEF MAPOBJECT_Y_COORD          rb ; 2
DEF MAPOBJECT_X_COORD          rb ; 3
DEF MAPOBJECT_MOVEMENT         rb ; 4
DEF MAPOBJECT_RADIUS           rb ; 5
DEF MAPOBJECT_PALETTE          rb ; 6
DEF MAPOBJECT_TIMEOFDAY        rb ; 7
DEF MAPOBJECT_TYPE             rb ; 8
DEF MAPOBJECT_SIGHT_RANGE      rb ; 9
DEF MAPOBJECT_SCRIPT_POINTER   rw ; a
DEF MAPOBJECT_EVENT_FLAG       rw ; c
                               rb_skip 2
DEF MAPOBJECT_LENGTH EQU _RS
DEF NUM_OBJECTS EQU 21
DEF PLAYER_OBJECT EQU 0

; OBJECTTYPE_WILDSPAWN objects (engine/overworld/wild_spawns.asm) keep their
; battle data in fields their type doesn't use
DEF MAPOBJECT_SPAWN_SPECIES EQU MAPOBJECT_SCRIPT_POINTER ; 16-bit index; bit 15: shiny
DEF MAPOBJECT_SPAWN_LEVEL   EQU MAPOBJECT_EVENT_FLAG + 2 ; the first padding byte
DEF MAPOBJECT_SPAWN_STATE   EQU MAPOBJECT_EVENT_FLAG + 3 ; behavior and state (WILDSPAWN_*)
DEF MAPOBJECT_SPAWN_MODS    EQU MAPOBJECT_SIGHT_RANGE    ; modifiers (OW_SPEEDY...)
DEF SPAWN_SHINY_F EQU 7 ; in the high byte of MAPOBJECT_SPAWN_SPECIES
DEF SPAWN_TELL_F  EQU 7 ; in MAPOBJECT_SPAWN_LEVEL: it comes in with a tell before its puff (ShowSpawnPoof)
DEF SPAWN_LEVEL_MASK EQU ~(1 << SPAWN_TELL_F) & $ff
	assert MAX_LEVEL <= SPAWN_LEVEL_MASK

; overworld behaviors (data/pokemon/overworld_behaviors.asm)
	const_def
	const OW_WANDERER    ; 0 random steps around its spot
	const OW_SKITTISH    ; 1 flees from the player
	const OW_AGGRESSIVE  ; 2 sees the player in front of it, then chases
	const OW_SLEEPY      ; 3 still until the player is next to it
	const OW_CURIOUS     ; 4 comes over to look, sometimes touches
	const OW_TERRITORIAL ; 5 chases the player out of its area
	const OW_PACER       ; 6 back and forth
	const OW_LAZY        ; 7 mostly lies around
	const OW_MIMIC       ; 8 copies the player's steps
	const OW_HIT_AND_RUN ; 9 dashes at the player, then backs off
	const OW_HIDER       ; a unseen until the player is close
	const OW_TELEPORTER  ; b teleports away once
	const OW_BURROWER    ; c burrows away once, comes up nearby
DEF NUM_OW_BEHAVIORS EQU const_value
	assert NUM_OW_BEHAVIORS <= 16

; overworld behavior modifiers
	const_def
	const OW_NOCTURNAL_F ; Sleepy in the morning and day
	const OW_DIURNAL_F   ; Sleepy in the evening and at night
	const OW_SPEEDY_F    ; steps one speed faster
	const OW_SLUGGISH_F  ; half its steps are pauses
	const OW_BOLD_F      ; notices from 2 tiles farther; Repel doesn't stop it
	const OW_TIMID_F     ; notices from 1 tile closer; never starts a battle itself
DEF OW_NOCTURNAL EQU 1 << OW_NOCTURNAL_F
DEF OW_DIURNAL   EQU 1 << OW_DIURNAL_F
DEF OW_SPEEDY    EQU 1 << OW_SPEEDY_F
DEF OW_SLUGGISH  EQU 1 << OW_SLUGGISH_F
DEF OW_BOLD      EQU 1 << OW_BOLD_F
DEF OW_TIMID     EQU 1 << OW_TIMID_F
; a spawn's modifier byte: bit 6 is set once its shiny sparkle has shown
DEF OW_SPARKLED_F EQU 6
; bit 7: a reset takes it away (ResetWildSpawns)
DEF OW_RESET_F EQU 7

; MAPOBJECT_SPAWN_STATE
DEF WILDSPAWN_BEHAVIOR_MASK EQU %1111
DEF WILDSPAWN_ACTIVE_F EQU 4 ; it reacted to the player (woke, charging, chasing, revealed...)
DEF WILDSPAWN_ONCE_F   EQU 5 ; its once-a-visit reaction is used ("Zzz", "?", a teleport)
DEF WILDSPAWN_ALT_F    EQU 6 ; its behavior's second phase (retreating, going home...)
DEF WILDSPAWN_ALT2_F   EQU 7 ; it hasn't moved since it last decided

; WildSpawnBrain results: a direction (0-3) plus a speed (STEP_* << 2), or a wait
DEF WILDSPAWN_WAIT_SLOW EQU $80
DEF WILDSPAWN_WAIT_FAST EQU $81
DEF WILDSPAWN_NO_DETOUR_F EQU 6 ; with a direction: don't try sideways if it's blocked

; wWildSpawnEvent kinds (bits 5-6), by priority
DEF WILDSPAWN_EVENT_OBJECT_MASK EQU %11111
DEF WILDSPAWN_EVENT_MOVE    EQU 1 << 5 ; a teleporter or burrower moves away
DEF WILDSPAWN_EVENT_SPOTTED EQU 2 << 5 ; its "!"
DEF WILDSPAWN_EVENT_TOUCH   EQU 3 << 5 ; the battle starts
DEF WILDSPAWN_EVENT_KIND_MASK EQU %1100000
	assert NUM_OBJECTS <= WILDSPAWN_EVENT_OBJECT_MASK + 1

; wWildSpawnStepPending: the spawns' step work, run a frame at a time
; (WildSpawnFrame), never on the frame a step ends
DEF WILD_SPAWN_PENDING_STEP_F  EQU 0 ; CountStep counted a step: WildSpawnStep
DEF WILD_SPAWN_PENDING_RESET_F EQU 1 ; spawns a reset marked are still to go (OW_RESET_F)
DEF WILD_SPAWN_PENDING_RESPAWN_F EQU 2 ; a respawn (off screen)
DEF WILD_SPAWN_PENDING_SHOW_F EQU 3 ; spawns in view with no object struct yet (WildSpawnShowFrame)
DEF WILD_SPAWN_PENDING_IDLE_F EQU 4 ; the respawn is a standing player's (WildSpawnIdleFrame): on screen, with a tell
DEF WILD_SPAWN_PENDING_ROUND   EQU 1 << 6 ; bits 6-7: searches for its spot done so far

; wWildSpawnGround: the ground the map's spawns come on (SpawnWildMons; for a
; spawn moving away, only its own: WildSpawnNewSpot)
DEF SPAWN_ON_LAND_F  EQU 0 ; the map has land wild Pokémon
DEF SPAWN_ON_WATER_F EQU 1 ; it has water wild Pokémon
DEF SPAWN_GROUND_MASK EQU 1 << SPAWN_ON_LAND_F | 1 << SPAWN_ON_WATER_F
DEF SPAWN_PLAYER_ON_WATER_F EQU 2 ; the player was on water at the last check (CullOffGroundSpawns)

; wSpawnBuild: the stage done (bits 5-6) of a spawn's sprite (bits 0-4: map
; object), one a frame: its follower sprite decompressed, then masked and
; reordered; then its object struct copies it (LoadSpawnSprite). In the
; player's object struct, whose spawn bytes no spawn brain uses (WRAM is full);
; WRAM bank 1, like the rest of it (engine/overworld/wild_spawns.asm).
DEF wSpawnBuild      EQUS "(wPlayerStruct + OBJECT_SPAWN_DX)"
DEF wSpawnBuildFrame EQUS "(wPlayerStruct + OBJECT_SPAWN_DY)" ; hVBlankCounter when its last stage was done
DEF WILD_SPAWN_BUILD_DECOMPRESSED EQU 1 << 5
DEF WILD_SPAWN_BUILD_READY        EQU 2 << 5
DEF WILD_SPAWN_BUILD_COPY         EQU 3 << 5 ; LoadSpawnSprite: copy the ready tiles
DEF WILD_SPAWN_BUILD_STAGE_MASK   EQU %1100000
DEF WILD_SPAWN_BUILD_MAX_FRAMES   EQU 2 ; frames from one stage to the next, at most

; wSpawnEmote
DEF SPAWN_EMOTE_SHOWN_F EQU 7
DEF SPAWN_EMOTE_SLEEP    EQU 1 << 5
DEF SPAWN_EMOTE_QUESTION EQU 2 << 5
DEF SPAWN_EMOTE_POOF     EQU 3 << 5 ; a puff, then the spawn is taken away

DEF MAPOBJECT_TYPE_MASK    EQU %00001111

; SpriteMovementData struct members (see data/sprites/map_objects.asm)
rsreset
DEF SPRITEMOVEATTR_MOVEMENT rb ; 0
DEF SPRITEMOVEATTR_FACING   rb ; 1
DEF SPRITEMOVEATTR_ACTION   rb ; 2
DEF SPRITEMOVEATTR_FLAGS1   rb ; 3
DEF SPRITEMOVEATTR_FLAGS2   rb ; 4
DEF SPRITEMOVEATTR_PALFLAGS rb ; 5
DEF NUM_SPRITEMOVEDATA_FIELDS EQU _RS

DEF MAPOBJECT_SCREEN_WIDTH  EQU (SCREEN_WIDTH / 2) + 2
DEF MAPOBJECT_SCREEN_HEIGHT EQU (SCREEN_HEIGHT / 2) + 2

; SpriteMovementData indexes (see data/sprites/map_objects.asm)
	const_def
	const SPRITEMOVEDATA_00                   ; 00
	const SPRITEMOVEDATA_STILL                ; 01
	const SPRITEMOVEDATA_WANDER               ; 02
	const SPRITEMOVEDATA_SPINRANDOM_SLOW      ; 03
	const SPRITEMOVEDATA_WALK_UP_DOWN         ; 04
	const SPRITEMOVEDATA_WALK_LEFT_RIGHT      ; 05
	const SPRITEMOVEDATA_STANDING_DOWN        ; 06
	const SPRITEMOVEDATA_STANDING_UP          ; 07
	const SPRITEMOVEDATA_STANDING_LEFT        ; 08
	const SPRITEMOVEDATA_STANDING_RIGHT       ; 09
	const SPRITEMOVEDATA_SPINRANDOM_FAST      ; 0a
	const SPRITEMOVEDATA_PLAYER               ; 0b
	const SPRITEMOVEDATA_INDEXED_1            ; 0c
	const SPRITEMOVEDATA_INDEXED_2            ; 0d
	const SPRITEMOVEDATA_0E                   ; 0e
	const SPRITEMOVEDATA_0F                   ; 0f
	const SPRITEMOVEDATA_10                   ; 10
	const SPRITEMOVEDATA_11                   ; 11
	const SPRITEMOVEDATA_12                   ; 12
	const SPRITEMOVEDATA_FOLLOWING            ; 13
	const SPRITEMOVEDATA_SCRIPTED             ; 14
	const SPRITEMOVEDATA_BIGDOLLSYM           ; 15
	const SPRITEMOVEDATA_POKEMON              ; 16
	const SPRITEMOVEDATA_SUDOWOODO            ; 17
	const SPRITEMOVEDATA_SMASHABLE_ROCK       ; 18
	const SPRITEMOVEDATA_STRENGTH_BOULDER     ; 19
	const SPRITEMOVEDATA_FOLLOWNOTEXACT       ; 1a
	const SPRITEMOVEDATA_SHADOW               ; 1b
	const SPRITEMOVEDATA_EMOTE                ; 1c
	const SPRITEMOVEDATA_SCREENSHAKE          ; 1d
	const SPRITEMOVEDATA_SPINCOUNTERCLOCKWISE ; 1e
	const SPRITEMOVEDATA_SPINCLOCKWISE        ; 1f
	const SPRITEMOVEDATA_BIGDOLLASYM          ; 20
	const SPRITEMOVEDATA_BIGDOLL              ; 21
	const SPRITEMOVEDATA_BOULDERDUST          ; 22
	const SPRITEMOVEDATA_GRASS                ; 23
	const SPRITEMOVEDATA_SWIM_WANDER          ; 24
	const SPRITEMOVEDATA_WILDSPAWN            ; 25
	const SPRITEMOVEDATA_WILDSPAWN_SWIM       ; 26 (stays on water)
DEF NUM_SPRITEMOVEDATA EQU const_value

; StepFunction_FromMovement.Pointers indexes (see engine/overworld/map_objects.asm)
	const_def
	const SPRITEMOVEFN_00                    ; 00
	const SPRITEMOVEFN_RANDOM_WALK_Y         ; 01
	const SPRITEMOVEFN_RANDOM_WALK_X         ; 02
	const SPRITEMOVEFN_RANDOM_WALK_XY        ; 03
	const SPRITEMOVEFN_SLOW_RANDOM_SPIN      ; 04
	const SPRITEMOVEFN_FAST_RANDOM_SPIN      ; 05
	const SPRITEMOVEFN_STANDING              ; 06
	const SPRITEMOVEFN_OBEY_DPAD             ; 07
	const SPRITEMOVEFN_INDEXED_1             ; 08
	const SPRITEMOVEFN_INDEXED_2             ; 09
	const SPRITEMOVEFN_0A                    ; 0a
	const SPRITEMOVEFN_0B                    ; 0b
	const SPRITEMOVEFN_0C                    ; 0c
	const SPRITEMOVEFN_0D                    ; 0d
	const SPRITEMOVEFN_0E                    ; 0e
	const SPRITEMOVEFN_FOLLOW                ; 0f
	const SPRITEMOVEFN_SCRIPTED              ; 10
	const SPRITEMOVEFN_STRENGTH              ; 11
	const SPRITEMOVEFN_FOLLOWNOTEXACT        ; 12
	const SPRITEMOVEFN_SHADOW                ; 13
	const SPRITEMOVEFN_EMOTE                 ; 14
	const SPRITEMOVEFN_BIG_SNORLAX           ; 15
	const SPRITEMOVEFN_BOUNCE                ; 16
	const SPRITEMOVEFN_SCREENSHAKE           ; 17
	const SPRITEMOVEFN_SPIN_CLOCKWISE        ; 18
	const SPRITEMOVEFN_SPIN_COUNTERCLOCKWISE ; 19
	const SPRITEMOVEFN_BOULDERDUST           ; 1a
	const SPRITEMOVEFN_GRASS                 ; 1b
	const SPRITEMOVEFN_WILDSPAWN             ; 1c
DEF NUM_SPRITEMOVEFN EQU const_value

; StepTypesJumptable indexes (see engine/overworld/map_objects.asm)
	const_def
	const STEP_TYPE_RESET            ; 00
	const STEP_TYPE_FROM_MOVEMENT    ; 01
	const STEP_TYPE_NPC_WALK         ; 02
	const STEP_TYPE_SLEEP            ; 03
	const STEP_TYPE_STANDING         ; 04
	const STEP_TYPE_RESTORE          ; 05
	const STEP_TYPE_PLAYER_WALK      ; 06
	const STEP_TYPE_CONTINUE_WALK    ; 07
	const STEP_TYPE_NPC_JUMP         ; 08
	const STEP_TYPE_PLAYER_JUMP      ; 09
	const STEP_TYPE_TURN             ; 0a
	const STEP_TYPE_BUMP             ; 0b
	const STEP_TYPE_TELEPORT_FROM    ; 0c
	const STEP_TYPE_TELEPORT_TO      ; 0d
	const STEP_TYPE_SKYFALL          ; 0e
	const STEP_TYPE_STRENGTH_BOULDER ; 0f
	const STEP_TYPE_GOT_BITE         ; 10
	const STEP_TYPE_ROCK_SMASH       ; 11
	const STEP_TYPE_RETURN_DIG       ; 12
	const STEP_TYPE_TRACKING_OBJECT  ; 13
	const STEP_TYPE_14               ; 14
	const STEP_TYPE_SCREENSHAKE      ; 15
	const STEP_TYPE_16               ; 16
	const STEP_TYPE_17               ; 17
	const STEP_TYPE_DELETE           ; 18
	const STEP_TYPE_SKYFALL_TOP      ; 19
DEF NUM_STEP_TYPES EQU const_value

; ObjectActionPairPointers indexes (see engine/overworld/map_object_action.asm)
	const_def
	const OBJECT_ACTION_00            ; 00
	const OBJECT_ACTION_STAND         ; 01
	const OBJECT_ACTION_STEP          ; 02
	const OBJECT_ACTION_BUMP          ; 03
	const OBJECT_ACTION_SPIN          ; 04
	const OBJECT_ACTION_SPIN_FLICKER  ; 05
	const OBJECT_ACTION_FISHING       ; 06
	const OBJECT_ACTION_SHADOW        ; 07
	const OBJECT_ACTION_EMOTE         ; 08
	const OBJECT_ACTION_BIG_DOLL_SYM  ; 09
	const OBJECT_ACTION_BOUNCE        ; 0a
	const OBJECT_ACTION_WEIRD_TREE    ; 0b
	const OBJECT_ACTION_BIG_DOLL_ASYM ; 0c
	const OBJECT_ACTION_BIG_DOLL      ; 0d
	const OBJECT_ACTION_BOULDER_DUST  ; 0e
	const OBJECT_ACTION_GRASS_SHAKE   ; 0f
	const OBJECT_ACTION_SKYFALL       ; 10
	const OBJECT_ACTION_RUN           ; 11
DEF NUM_OBJECT_ACTIONS EQU const_value

; Facings indexes (see data/sprites/facings.asm)
	const_def
	const FACING_STEP_DOWN_0    ; 00
	const FACING_STEP_DOWN_1    ; 01
	const FACING_STEP_DOWN_2    ; 02
	const FACING_STEP_DOWN_3    ; 03
	const FACING_STEP_UP_0      ; 04
	const FACING_STEP_UP_1      ; 05
	const FACING_STEP_UP_2      ; 06
	const FACING_STEP_UP_3      ; 07
	const FACING_STEP_LEFT_0    ; 08
	const FACING_STEP_LEFT_1    ; 09
	const FACING_STEP_LEFT_2    ; 0a
	const FACING_STEP_LEFT_3    ; 0b
	const FACING_STEP_RIGHT_0   ; 0c
	const FACING_STEP_RIGHT_1   ; 0d
	const FACING_STEP_RIGHT_2   ; 0e
	const FACING_STEP_RIGHT_3   ; 0f
	const FACING_FISH_DOWN      ; 10
	const FACING_FISH_UP        ; 11
	const FACING_FISH_LEFT      ; 12
	const FACING_FISH_RIGHT     ; 13
	const FACING_EMOTE          ; 14
	const FACING_SHADOW         ; 15
	const FACING_BIG_DOLL_ASYM  ; 16
	const FACING_BIG_DOLL_SYM   ; 17
	const FACING_WEIRD_TREE_0   ; 18
	const FACING_WEIRD_TREE_1   ; 19
	const FACING_WEIRD_TREE_2   ; 1a
	const FACING_WEIRD_TREE_3   ; 1b
	const FACING_BOULDER_DUST_1 ; 1c
	const FACING_BOULDER_DUST_2 ; 1d
	const FACING_GRASS_1        ; 1e
	const FACING_GRASS_2        ; 1f
DEF NUM_FACINGS EQU const_value

; DoPlayerMovement.DoStep arguments (see engine/overworld/player_movement.asm)
	const_def
	const STEP_SLOW          ; 0
	const STEP_WALK          ; 1
	const STEP_RUN           ; 2
	const STEP_BIKE          ; 3
	const STEP_LEDGE         ; 4
	const STEP_ICE           ; 5
	const STEP_TURN          ; 6
	const STEP_BACK_LEDGE    ; 7
	const STEP_WALK_IN_PLACE ; 8
	const STEP_BIKE_LEDGE    ; 9
DEF NUM_STEPS EQU const_value

; Object Scripts - use skips for the ones we don't need or
; rearrange engine\events\std_scripts.asm as needed
	const_def
	const DIFFICULT_BOOKSHELF_SCRIPT
	const PICTURE_BOOKSHELF_SCRIPT
	const MAGAZINE_BOOKSHELF_SCRIPT
	const RADIO1SCRIPT
	const RADIO2SCRIPT
	const NO_BERRY_OR_FRUIT_SCRIPT
	const POKECENTER_SIGN_SCRIPT
	const MART_SIGN_SCRIPT
	const ROCK_SMASH_SCRIPT
	const CHANSEY_POKECENTER_SCRIPT
	const HEAL_POKECENTER_SCRIPT
	const HEAL_CHANSEY_SCRIPT
	const VARIABLE_MART_SCRIPT
	const PORYGON_PC_SCRIPT
	const STRENGTH_SCRIPT
	const ELEVATOR_BUTTON_SCRIPT
	const TRASH_CAN_SCRIPT
