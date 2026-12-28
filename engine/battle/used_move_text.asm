; ====================================
; === Debug Move Animation Testing ===
; ====================================
; "View Animations" in the Debug menu (engine/menus/debug_menu.asm) starts a wild
; battle with wBattleType = BATTLETYPE_DEBUG. The first move used in it plays
; every move's animation, in alphabetical order: each move first with the
; player as the user (player -> enemy), then with the enemy as the user
; (enemy -> player). B stops the sweep, as in the Move Dex ("B: Cancel" on the
; textbox). Then the battle goes on as normal.
IF DEF(_DEBUG)
SetDebugAnimationBattle:
	ld a, BATTLETYPE_DEBUG
	ld [wBattleType], a
	ret

MoveTable: ; every move, alphabetically by name
	dw ABSORB        ; Absorb
	dw ACID          ; Acid
	dw ACROBATICS    ; Acrobatics
	dw AERIAL_ACE    ; Aerial Ace
	dw AEROBLAST     ; Aeroblast
	dw AGILITY       ; Agility
	dw AIR_SLASH     ; Air Slash
	dw AMNESIA       ; Amnesia
	dw ANCIENTPOWER  ; AncientPower
	dw AQUA_JET      ; Aqua Jet
	dw AQUA_RING     ; Aqua Ring
	dw AQUA_TAIL     ; Aqua Tail
	dw ASTONISH      ; Astonish
	dw ATTRACT       ; Attract
	dw AURA_SPHERE   ; Aura Sphere
	dw AURORA_BEAM   ; Aurora Beam
	dw AVALANCHE     ; Avalanche
	dw BARRIER       ; Barrier
	dw BATON_PASS    ; Baton Pass
	dw BELLY_DRUM    ; Belly Drum
	dw BITE          ; Bite
	dw BLAZE_KICK    ; Blaze Kick
	dw BLIZZARD      ; Blizzard
	dw BLUE_FLARE    ; Blue Flare
	dw BODY_PRESS    ; Body Press
	dw BODY_SLAM     ; Body Slam
	dw BOOMBURST     ; Boomburst
	dw BRICK_BREAK   ; Brick Break
	dw BUBBLEBEAM    ; Bubblebeam
	dw BUG_BITE      ; Bug Bite
	dw BUG_BUZZ      ; Bug Buzz
	dw BULK_UP       ; Bulk Up
	dw BULLDOZE      ; Bulldoze
	dw BULLET_PUNCH  ; Bullet Punch
	dw CALM_MIND     ; Calm Mind
	dw CHARM         ; Charm
	dw CLAMP         ; Clamp
	dw CLOSE_COMBAT  ; Close Combat
	dw CONFUSE_RAY   ; Confuse Ray
	dw CONFUSION     ; Confusion
	dw COTTON_SPORE  ; Cotton Spore
	dw COUNTER       ; Counter
	dw COVET         ; Covet
	dw CROSS_POISON  ; Cross Poison
	dw CRUNCH        ; Crunch
	dw CRYSTAL_BOLT  ; Crystal Bolt
	dw CURSE         ; Curse
	dw CUT           ; Cut
	dw DARK_PULSE    ; Dark Pulse
	dw DARK_VOID     ; Dark Void
	dw DEFENSE_CURL  ; Defense Curl
	dw DEFOG         ; Defog
	dw DESTINY_BOND  ; Destiny Bond
	dw DIG           ; Dig
	dw DISABLE       ; Disable
	dw DISARM_VOICE  ; Disarm Voice
	dw DISCHARGE     ; Discharge
	dw DIVE          ; Dive
	dw DIVE_BOMB     ; Dive Bomb
	dw DIZZY_PUNCH   ; Dizzy Punch
	dw DOUBLE_EDGE   ; Double-Edge
	dw DOUBLE_TEAM   ; Double Team
	dw DRACO_METEOR  ; Draco Meteor
	dw DRAGON_CLAW   ; Dragon Claw
	dw DRAGON_DANCE  ; Dragon Dance
	dw DRAGON_PULSE  ; Dragon Pulse
	dw DRAGON_RAGE   ; Dragon Rage
	dw DRAGONBREATH  ; DragonBreath
	dw DRAIN_KISS    ; Drain Kiss
	dw DRAIN_PUNCH   ; Drain Punch
	dw DREAM_EATER   ; Dream Eater
	dw DRILL_PECK    ; Drill Peck
	dw DRILL_RUN     ; Drill Run
	dw DUAL_CHOP     ; Dual Chop
	dw DYNAMICPUNCH  ; DynamicPunch
	dw EARTH_POWER   ; Earth Power
	dw EARTHQUAKE    ; Earthquake
	dw EMBER         ; Ember
	dw ENCORE        ; Encore
	dw ENERGY_BALL   ; Energy Ball
	dw EXPLOSION     ; Explosion
	dw EXTRASENSORY  ; Extrasensory
	dw EXTREMESPEED  ; ExtremeSpeed
	dw FACADE        ; Facade
	dw FAIRY_FLASH   ; Fairy Flash
	dw FAKE_OUT      ; Fake Out
	dw FALSE_SWIPE   ; False Swipe
	dw FEINT_ATTACK  ; Feint Attack
	dw FIRE_BLAST    ; Fire Blast
	dw FIRE_FANG     ; Fire Fang
	dw FIRE_PUNCH    ; Fire Punch
	dw FIRE_SPIN     ; Fire Spin
	dw FLAIL         ; Flail
	dw FLAME_CHARGE  ; Flame Charge
	dw FLAMETHROWER  ; Flamethrower
	dw FLARE_BLITZ   ; Flare Blitz
	dw FLASH_CANNON  ; Flash Cannon
	dw FLIP_TURN     ; Flip Turn
	dw FLY           ; Fly
	dw FOCUS_BLAST   ; Focus Blast
	dw FOCUS_ENERGY  ; Focus Energy
	dw FORESIGHT     ; Foresight
	dw FOUL_PLAY     ; Foul Play
	dw FREEZE_DRY    ; Freeze-Dry
	dw FRUSTRATION   ; Frustration
	dw FURY_DRIVE    ; Fury Drive
	dw FURY_STRIKES  ; Fury Strikes
	dw GIGA_DRAIN    ; Giga Drain
	dw GIGA_IMPACT   ; Giga Impact
	dw GLARE         ; Glare
	dw GRASS_KNOT    ; Grass Knot
	dw GROWL         ; Growl
	dw GROWTH        ; Growth
	dw GUNK_SHOT     ; Gunk Shot
	dw GUST          ; Gust
	dw GYRO_BALL     ; Gyro Ball
	dw HAMMER_ARM    ; Hammer Arm
	dw HARDEN        ; Harden
	dw HAZE          ; Haze
	dw HEADBUTT      ; Headbutt
	dw HEAL_BELL     ; Heal Bell
	dw HEALING_LIGHT ; HealingLight
	dw HEAT_WAVE     ; Heat Wave
	dw HEX           ; Hex
	dw HI_JUMP_KICK  ; Hi-Jump Kick
	dw HIDDEN_FORCE  ; Hidden Force
	dw HIDDEN_POWER  ; Hidden Power
	dw HONE_CLAWS    ; Hone Claws
	dw HORN_ATTACK   ; Horn Attack
	dw HOWL          ; Howl
	dw HURRICANE     ; Hurricane
	dw HYDRO_PUMP    ; Hydro Pump
	dw HYPER_BEAM    ; Hyper Beam
	dw HYPNOSIS      ; Hypnosis
	dw ICE_BALL      ; Ice Ball
	dw ICE_BEAM      ; Ice Beam
	dw ICE_FANG      ; Ice Fang
	dw ICE_HAMMER    ; Ice Hammer
	dw ICE_PUNCH     ; Ice Punch
	dw ICE_SHARD     ; Ice Shard
	dw ICICLE_CRASH  ; Icicle Crash
	dw ICICLE_SPEAR  ; Icicle Spear
	dw ICY_WIND      ; Icy Wind
	dw IRON_BASH     ; Iron Bash
	dw IRON_DUKES    ; Iron Dukes
	dw IRON_HEAD     ; Iron Head
	dw JUMP_KICK     ; Jump Kick
	dw KARATE_CHOP   ; Karate Chop
	dw KINESIS       ; Kinesis
	dw KINGS_SHIELD  ; King's Shield
	dw KNOCK_OFF     ; Knock Off
	dw LAVA_PLUME    ; Lava Plume
	dw LEAF_BLADE    ; Leaf Blade
	dw LEAF_STORM    ; Leaf Storm
	dw LEECH_LIFE    ; Leech Life
	dw LEECH_SEED    ; Leech Seed
	dw LEER          ; Leer
	dw LICK          ; Lick
	dw LIGHT_SCREEN  ; Light Screen
	dw LOVELY_KISS   ; Lovely Kiss
	dw LOW_KICK      ; Low Kick
	dw MACH_PUNCH    ; Mach Punch
	dw MAGNITUDE     ; Magnitude
	dw MEAN_LOOK     ; Mean Look
	dw MEDITATE      ; Meditate
	dw MEGA_DRAIN    ; Mega Drain
	dw MEGA_KICK     ; Mega Kick
	dw MEGA_PUNCH    ; Mega Punch
	dw MEGAHORN      ; Megahorn
	dw METAL_CLAW    ; Metal Claw
	dw METAL_SOUND   ; Metal Sound
	dw METEOR_MASH   ; Meteor Mash
	dw METRONOME     ; Metronome
	dw MILK_DRINK    ; Milk Drink
	dw MIRROR_COAT   ; Mirror Coat
	dw MIRROR_SHOT   ; Mirror Shot
	dw MIST          ; Mist
	dw MOONBLAST     ; Moonblast
	dw MUD_BOMB      ; Mud Bomb
	dw MUD_SHOT      ; Mud Shot
	dw MUD_SLAP      ; Mud-Slap
	dw MUDDY_WATER   ; Muddy Water
	dw MYSTIC_DANCE  ; Mystic Dance
	dw NASTY_PLOT    ; Nasty Plot
	dw NEEDLE_ARM    ; Needle Arm
	dw NIGHT_SHADE   ; Night Shade
	dw NIGHT_SLASH   ; Night Slash
	dw OUTRAGE       ; Outrage
	dw OVERHEAT      ; Overheat
	dw PAIN_SPLIT    ; Pain Split
	dw PAY_DAY       ; Pay Day
	dw PECK          ; Peck
	dw PERISH_SONG   ; Perish Song
	dw PETAL_DANCE   ; Petal Dance
	dw PHOTON_BLAST  ; Photon Blast
	dw PLAY_ROUGH    ; Play Rough
	dw POISON_FANG   ; Poison Fang
	dw POISON_JAB    ; Poison Jab
	dw POISON_STING  ; Poison Sting
	dw POISONPOWDER  ; PoisonPowder
	dw POLLEN_PUFF   ; Pollen Puff
	dw POUNCE        ; Pounce
	dw POWDER_SNOW   ; Powder Snow
	dw POWER_GEM     ; Power Gem
	dw POWER_WHIP    ; Power Whip
	dw PROTECT       ; Protect
	dw PSYBEAM       ; Psybeam
	dw PSYBLAST      ; Psyblast
	dw PSYCHIC_M     ; Psychic
	dw PSYCHO_CUT    ; Psycho Cut
	dw PSYSHOCK      ; Psyshock
	dw PURSUIT       ; Pursuit
	dw QUICK_ATTACK  ; Quick Attack
	dw QUIVER_DANCE  ; Quiver Dance
	dw RAIN_DANCE    ; Rain Dance
	dw RAPID_SPIN    ; Rapid Spin
	dw RAZOR_LEAF    ; Razor Leaf
	dw RECOVER       ; Recover
	dw REFLECT       ; Reflect
	dw REST          ; Rest
	dw RETURN        ; Return
	dw REVENGE       ; Revenge
	dw REVERSAL      ; Reversal
	dw ROAR          ; Roar
	dw ROCK_BLAST    ; Rock Blast
	dw ROCK_CLIMB    ; Rock Climb
	dw ROCK_SLIDE    ; Rock Slide
	dw ROCK_THROW    ; Rock Throw
	dw ROCK_TOMB     ; Rock Tomb
	dw ROLLOUT       ; Rollout
	dw ROOST         ; Roost
	dw RUNIC_POWER   ; Runic Power
	dw SACRED_FIRE   ; Sacred Fire
	dw SAFEGUARD     ; Safeguard
	dw SAND_TOMB     ; Sand Tomb
	dw SANDSTORM     ; Sandstorm
	dw SCALD         ; Scald
	dw SCARY_FACE    ; Scary Face
	dw SCREECH       ; Screech
	dw SEED_BOMB     ; Seed Bomb
	dw SEISMIC_TOSS  ; Seismic Toss
	dw SELFDESTRUCT  ; Selfdestruct
	dw SHADOW_BALL   ; Shadow Ball
	dw SHADOW_CLAW   ; Shadow Claw
	dw SHADOW_PUNCH  ; Shadow Punch
	dw SHADOW_SNEAK  ; Shadow Sneak
	dw SHELL_SMASH   ; Shell Smash
	dw SIGNAL_BEAM   ; Signal Beam
	dw SILVER_WIND   ; Silver Wind
	dw SING          ; Sing
	dw SKETCH        ; Sketch
	dw SKY_ATTACK    ; Sky Attack
	dw SLACK_OFF     ; Slack Off
	dw SLASH         ; Slash
	dw SLEEP_POWDER  ; Sleep Powder
	dw SLEEP_TALK    ; Sleep Talk
	dw SLUDGE        ; Sludge
	dw SLUDGE_BOMB   ; Sludge Bomb
	dw SMOKESCREEN   ; Smokescreen
	dw SNARL         ; Snarl
	dw SNORE         ; Snore
	dw SNOW          ; Snow
	dw SOFTBOILED    ; Softboiled
	dw SOLARBEAM     ; Solarbeam
	dw SPARK         ; Spark
	dw SPIDER_WEB    ; Spider Web
	dw SPIKE_CANNON  ; Spike Cannon
	dw SPIKES        ; Spikes
	dw SPIRIT_BREAK  ; Spirit Break
	dw SPITE         ; Spite
	dw SPLASH        ; Splash
	dw SPORE         ; Spore
	dw STEALTH_ROCK  ; Stealth Rock
	dw STEEL_WING    ; Steel Wing
	dw STICKY_WEB    ; Sticky Web
	dw STOMP         ; Stomp
	dw STONE_EDGE    ; Stone Edge
	dw STRING_SHOT   ; String Shot
	dw STRUGGLE      ; Struggle
	dw STUN_SPORE    ; Stun Spore
	dw SUBSTITUTE    ; Substitute
	dw SUCKER_PUNCH  ; Sucker Punch
	dw SUNNY_DAY     ; Sunny Day
	dw SUPER_FANG    ; Super Fang
	dw SUPERPOWER    ; Superpower
	dw SUPERSONIC    ; Supersonic
	dw SURF          ; Surf
	dw SWAGGER       ; Swagger
	dw SWIFT         ; Swift
	dw SWORDS_DANCE  ; Swords Dance
	dw TACKLE        ; Tackle
	dw TAUNT         ; Taunt
	dw TELEPORT      ; Teleport
	dw THRASH        ; Thrash
	dw THROAT_CHOP   ; Throat Chop
	dw THUNDER       ; Thunder
	dw THUNDER_FANG  ; Thunder Fang
	dw THUNDER_WAVE  ; Thunder Wave
	dw THUNDERBOLT   ; Thunderbolt
	dw THUNDERPUNCH  ; ThunderPunch
	dw THUNDERSHOCK  ; Thundershock
	dw TICKLE        ; Tickle
	dw TOXIC         ; Toxic
	dw TOXIC_SPIKES  ; Toxic Spikes
	dw TRANSFORM     ; Transform
	dw TREMOR        ; Tremor
	dw TRICK         ; Trick
	dw TRICK_ROOM    ; Trick Room
	dw U_TURN        ; U-Turn
	dw VENOSHOCK     ; Venoshock
	dw VINE_WHIP     ; Vine Whip
	dw VOLT_SWITCH   ; Volt Switch
	dw VOLT_TACKLE   ; Volt Tackle
	dw WATER_GUN     ; Water Gun
	dw WATER_PULSE   ; Water Pulse
	dw WATERFALL     ; Waterfall
	dw WHIRLPOOL     ; Whirlpool
	dw WHIRLWIND     ; Whirlwind
	dw WILD_CHARGE   ; Wild Charge
	dw WILL_O_WISP   ; Will-O-Wisp
	dw WING_ATTACK   ; Wing Attack
	dw WOOD_BASH     ; Wood Bash
	dw WORK_UP       ; Work Up
	dw WRAP          ; Wrap
	dw X_SCISSOR     ; X-Scissor
	dw ZEN_HEADBUTT  ; Zen Headbutt
	dw 0

DisplayUsedMoveText:
	ld a, [wBattleType]
	cp BATTLETYPE_DEBUG
	jmp nz, .do_it
	; play the animations once, then back to a normal battle
	xor a ; BATTLETYPE_NORMAL
	ld [wBattleType], a
	ld hl, wDebugFlags
	set DEBUG_BATTLE_F, [hl] ; B stops the sweep (RunBattleAnimScript)
	res DEBUG_ANIM_CANCELLED_F, [hl]
	ldh a, [hBattleTurn]
	push af
	; the sweep overwrites both sides' moves: keep the ones picked this turn
	ld a, [wCurPlayerMove]
	ld b, a
	ld a, [wCurEnemyMove]
	ld c, a
	push bc
	ld de, MoveTable
.loop
	ld a, [wDebugFlags]
	bit DEBUG_ANIM_CANCELLED_F, a
	jr nz, .done
	ld h, d
	ld l, e
	call GetMoveIDFromHL
	inc de
	inc de
	and a
	jr z, .done
	ld b, a
	push de
	xor a ; the player uses it
	call .play
	ld a, 1 ; the enemy uses it
	call .play
	pop de
	jr .loop

.done
	ld hl, wDebugFlags
	res DEBUG_BATTLE_F, [hl]
	res DEBUG_ANIM_CANCELLED_F, [hl]
	pop bc
	ld a, b
	ld [wCurPlayerMove], a
	ld a, c
	ld [wCurEnemyMove], a
	; each side's move struct back to its picked move, the current side last
	pop af
	push af
	xor 1
	ldh [hBattleTurn], a
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	and a
	jr z, .other_side_no_move
	farcall UpdateMoveData
.other_side_no_move
	pop af
	ldh [hBattleTurn], a
	farcall UpdateMoveData
	jmp .do_it

.CancelHint: db "B: Cancel@"

.play
; a = whose turn (0 player, 1 enemy), b = move
	ld c, a
	ld a, [wDebugFlags]
	bit DEBUG_ANIM_CANCELLED_F, a
	ret nz
	ld a, c
	ldh [hBattleTurn], a
	push bc
	ld a, BATTLE_VARS_MOVE
	call GetBattleVarAddr
	pop bc
	ld [hl], b
	push bc
	farcall UpdateMoveData
	call .do_it
	hlcoord 9, 17 ; on the textbox's bottom border, as in the Move Dex
	ld de, .CancelHint
	call PlaceString
	call WaitBGMap
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cpmove DIG
	jr z, .first_phase
	cpmove DIVE
	jr z, .first_phase
	cpmove EXPLOSION
	jr z, .first_phase
	cpmove SELFDESTRUCT
	jr z, .first_phase
	cpmove FLY
	jr nz, .animate
.first_phase
	ld a, 1
	ld [wBattleAnimParam], a
	farcall AnimateCurrentMove
	xor a
	ld [wBattleAnimParam], a
.animate
	farcall AnimateCurrentMove
	call .reset_mons
	pop bc
	ret

.reset_mons
; Put both mons back to normal for the next move: Transform swaps the two
; pictures, Substitute replaces the user's, and some moves (Teleport) make it
; vanish.
	farcall DropPlayerSub ; the player's back pic
	farcall DropEnemySub ; the enemy's front pic
	; put both pictures back on screen (Teleport and others hide the user)
	ldh a, [hBattleTurn]
	push af
	xor a
	ldh [hBattleTurn], a
	farcall AppearUser
	ld a, 1
	ldh [hBattleTurn], a
	farcall AppearUser
	pop af
	ldh [hBattleTurn], a
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	call DelayFrame
	jmp WaitBGMap

.do_it
ELSE
DisplayUsedMoveText:
ENDC
	ld hl, UsedMoveText
	call BattleTextbox
	jmp WaitBGMap

UsedMoveText:
	text_far _ActorNameText
	text_asm

	ldh a, [hBattleTurn]
	and a
	jr nz, .start

	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	call UpdateUsedMoves

.start
	ld a, BATTLE_VARS_LAST_MOVE
	call GetBattleVarAddr
	ld d, h
	ld e, l

	ld a, BATTLE_VARS_LAST_COUNTER_MOVE
	call GetBattleVarAddr

	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld [wTempByteValue], a

	push hl
	farcall CheckUserIsCharging
	pop hl
	jr nz, .ok

	; update last move
	ld a, [wTempByteValue]
	ld [hl], a
	ld [de], a

.ok
	ldh a, [hBattleTurn]
	and a
	jr z, .player_move
	ld a, [wTempByteValue]
	ld [wBattleLastEnemyMove], a
.player_move
	ld hl, UsedMoveInsteadText
	ret

UsedMoveInsteadText:
	text_far _UsedMoveText
	text_asm
	ld hl, MoveNameText
	ret

MoveNameText:
	text_far _MoveNameText
	text_end

UpdateUsedMoves:
; append move a to wPlayerUsedMoves unless it has already been used

	push bc
; start of list
	ld hl, wPlayerUsedMoves
; get move id
	ld b, a
; next count
	ld c, NUM_MOVES

.loop
; get move from the list
	ld a, [hli]
; not used yet?
	and a
	jr z, .add
; already used?
	cp b
	jr z, .quit
; next byte
	dec c
	jr nz, .loop

; if the list is full and the move hasn't already been used
; shift the list back one byte, deleting the first move used
; this can occur with struggle or a new learned move
	ld hl, wPlayerUsedMoves + 1
; 1 = 2
	ld a, [hld]
	ld [hli], a
; 2 = 3
	inc hl
	ld a, [hld]
	ld [hli], a
; 3 = 4
	inc hl
	ld a, [hld]
	ld [hl], a
; 4 = new move
	ld a, b
	ld [wPlayerUsedMoves + 3], a
	jr .quit

.add
; go back to the byte we just inced from
	dec hl
; add the new move
	ld [hl], b

.quit
; list updated
	pop bc
	ret
