; wInputType::
DEF AUTO_INPUT EQU $ff

; wDebugFlags::
	const_def
	const DEBUG_BATTLE_F          ; the debug animation sweep is playing: B stops it
	const DEBUG_FIELD_F
	const DEBUG_ANIM_CANCELLED_F  ; B stopped the debug animation sweep

; wCurDexMode::
	const_def
	const DEXMODE_NEW
	const DEXMODE_OLD
	const DEXMODE_ABC
	const DEXMODE_UNOWN

; wMonType::
	const_def
	const PARTYMON   ; 0
	const OTPARTYMON ; 1
	const BOXMON     ; 2
	const TEMPMON    ; 3
	const WILDMON    ; 4
	const BUFFERMON  ; 5

; wGameTimerPaused::
DEF GAME_TIMER_COUNTING_F EQU 0
DEF GAME_TIMER_UNUSED_7_F   EQU 7

; wJoypadDisable::
DEF JOYPAD_DISABLE_MON_FAINT_F    EQU 6
DEF JOYPAD_DISABLE_RESET_F EQU 7

; wOptions1::
DEF TEXT_DELAY_MASK EQU %111
	const_def 3
	const CLOCK_SECONDS ; 3
	const NO_TEXT_SCROLL ; 4
	const STEREO         ; 5
	const BATTLE_SHIFT   ; 6
	const BATTLE_SCENE   ; 7

DEF TEXT_DELAY_FAST EQU %001 ; 1
DEF TEXT_DELAY_NONE EQU %000 ; 0

; wTextboxFrame::
	const_def
	const FRAME_1 ; 0
	const FRAME_2 ; 1
	const FRAME_3 ; 2
	const FRAME_4 ; 3
	const FRAME_5 ; 4
	const FRAME_6 ; 5
	const FRAME_7 ; 6
	const FRAME_8 ; 7
DEF NUM_FRAMES EQU const_value
DEF IDLE_SPIN_F EQU 6 ; "Idle Spin" On: the idle player spins in the overworld (bits 3-5 are free)
DEF OW_TURBO_A_F EQU 7 ; "OW Turbo A" On: the idle player presses A repeatedly in the overworld
DEF OW_TURBO_A_FRAMES EQU 8 ; frames between OW Turbo A presses

; wTextboxFlags::
	const_def
	const FAST_TEXT_DELAY_F     ; 0
	const TEXT_DELAY_F          ; 1
	const ZERO_EXP_F            ; 2
	const MAIN_MENU_BOOT_F      ; 3
	const REMATCH_NOYES_F       ; 4
	const KNOCKOUT_FLAIR_F      ; 5
	const DAMAGE_INFO_F         ; 6
	const OW_WEATHER_OFF_F      ; 7

; wOptions2::
	const_def
	const RUNNING_SHOES ; 0
	const MINIMAL_DIALOGUE ; 1
	const AUTO_BICYCLE ; 2
	const FAST_BOOT ; 3
	const HARD_MODE ; 4
	const NURSE_HEAL ; 5
	const EXP_SHARE ; 6
	const SCALED_EXP ; 7

; wOptions3::
	const_def
	const FIELD_ACTIONS ; 0
	const STATUS_TEXT ; 1
	const TURBO_A_BUTTON ; 2
	const QUICK_SAVE ; 3
	const TURBO_B_BUTTON ; 4
	const NO_MUSIC ; 5
	const NO_COLOR_VARY ; 6
	const STAT_MESSAGES ; 7

; wOptions4::
	const_def
	const ABILITY_BANNERS ; 0
	const POKE_PICS ; 1
	const INTRO_OUTROS ; 2
	const EXP_N_LV_UP ; 3
	const EFFECTIVE_TEXT ; 4
	const WEATHER_TEXT ; 5
	const FIELD_HAZARDS ; 6
	const NICKNAMING ; 7

; wOptions5::
	const_def
	const SKIP_BICYCLE_MUSIC ; 0
	const SKIP_RECOIL_TEXT   ; 1
	const SKIP_SURF_MUSIC    ; 2
	const SLOW_BICYCLE_TURN  ; 3
	const NO_RTC             ; 4
	const NO_TOD_TINT        ; 5
	const NO_BATTLE_TINT     ; 6
	const AUTO_WILD           ; 7

; wWalkingDirection::
	const_def -1
	const STANDING ; -1
	const DOWN     ; 0
	const UP       ; 1
	const LEFT     ; 2
	const RIGHT    ; 3
DEF NUM_DIRECTIONS EQU const_value

DEF DOWN_MASK  EQU 1 << DOWN
DEF UP_MASK    EQU 1 << UP
DEF LEFT_MASK  EQU 1 << LEFT
DEF RIGHT_MASK EQU 1 << RIGHT

; wFacingDirection::
	const_def NUM_DIRECTIONS - 1, -1
	shift_const FACE_DOWN  ; 8
	shift_const FACE_UP    ; 4
	shift_const FACE_LEFT  ; 2
	shift_const FACE_RIGHT ; 1
DEF FACE_CURRENT EQU 0

; wStateFlags
DEF SPRITE_UPDATES_DISABLED_F             EQU 0
DEF LAST_12_SPRITE_OAM_STRUCTS_RESERVED_F EQU 1
DEF BILLS_PC_OPEN_F                       EQU 2 ; garbage collection keeps the PC's icon species
DEF BT_RECORDS_F                          EQU 3 ; garbage collection keeps the Battle Tower records' IDs
DEF TEXT_STATE_F                          EQU 6
DEF SCRIPTED_MOVEMENT_STATE_F             EQU 7

; wPokemonWithdrawDepositParameter::
DEF PC_WITHDRAW       EQU 0
DEF PC_DEPOSIT        EQU 1
DEF REMOVE_PARTY      EQU 0
DEF REMOVE_BOX        EQU 1
DEF DAY_CARE_WITHDRAW EQU 2
DEF DAY_CARE_DEPOSIT  EQU 3

; wPlayerStepFlags::
	const_def 4
	const PLAYERSTEP_MIDAIR_F   ; 4
	const PLAYERSTEP_CONTINUE_F ; 5
	const PLAYERSTEP_STOP_F     ; 6
	const PLAYERSTEP_START_F    ; 7

; wTimeOfDay::
	const_def
	const MORN_F     ; 0
	const DAY_F      ; 1
	const NITE_F     ; 2
	const EVE_F      ; 3
DEF NUM_DAYTIMES EQU const_value

DEF MORN     EQU 1 << MORN_F
DEF DAY      EQU 1 << DAY_F
DEF NITE     EQU 1 << NITE_F
DEF EVE	     EQU 1 << EVE_F

DEF ANYTIME EQU MORN | DAY | EVE | NITE

; wTimeOfDayPalset::
; Must be different from any in ReplaceTimeOfDayPals BrightnessLevels
DEF DARKNESS_PALSET EQU (MORN_F << 6) | (DAY_F << 4) | (EVE_F << 2) | NITE_F

; wBattleAnimFlags::
	const_def
	const BATTLEANIM_STOP_F          ; 0
	const BATTLEANIM_IN_SUBROUTINE_F ; 1
	const BATTLEANIM_IN_LOOP_F       ; 2
	const BATTLEANIM_KEEPSPRITES_F   ; 3
	const BATTLEANIM_KEEPOAM_F       ; 4

; wPlayerSpriteSetupFlags::
DEF PLAYERSPRITESETUP_FACING_MASK       EQU %11
DEF PLAYERSPRITESETUP_FEMALE_TO_MALE_F  EQU 2
DEF PLAYERSPRITESETUP_CUSTOM_FACING_F   EQU 5
DEF PLAYERSPRITESETUP_SKIP_RELOAD_GFX_F EQU 6
DEF PLAYERSPRITESETUP_RESET_ACTION_F    EQU 7

; wPlayerGender::
DEF PLAYERGENDER_FEMALE_F EQU 0

; wMapStatus::
	const_def
	const MAPSTATUS_START  ; 0
	const MAPSTATUS_ENTER  ; 1
	const MAPSTATUS_HANDLE ; 2
	const MAPSTATUS_DONE   ; 3

; wMapEventStatus::
	const_def
	const MAPEVENTS_ON  ; 0
	const MAPEVENTS_OFF ; 1

; wScriptFlags::
DEF SCRIPT_RUNNING EQU 2

; wScriptMode::
	const_def
	const SCRIPT_OFF
	const SCRIPT_READ
	const SCRIPT_WAIT_MOVEMENT
	const SCRIPT_WAIT

; wSpawnAfterChampion::
DEF SPAWN_LANCE EQU 1
DEF SPAWN_RED   EQU 2

; wCurDay::
	const_def
	const SUNDAY    ; 0
	const MONDAY    ; 1
	const TUESDAY   ; 2
	const WEDNESDAY ; 3
	const THURSDAY  ; 4
	const FRIDAY    ; 5
	const SATURDAY  ; 6

; wStatusFlags::
	const_def
	const STATUSFLAGS_POKEDEX_F                  ; 0
	const STATUSFLAGS_UNOWN_DEX_F                ; 1
	const STATUSFLAGS_FLASH_F                    ; 2
	const STATUSFLAGS_CAUGHT_POKERUS_F           ; 3
	const STATUSFLAGS_ROCKET_SIGNAL_F            ; 4
	const STATUSFLAGS_NO_WILD_ENCOUNTERS_F       ; 5
	const STATUSFLAGS_HALL_OF_FAME_F             ; 6
	const STATUSFLAGS_UNUSED_7_F ; 7

; wStatusFlags2::
	const_def
	const STATUSFLAGS2_ROCKETS_IN_RADIO_TOWER_F ; 0
	const STATUSFLAGS2_SAFARI_GAME_F            ; 1
	const STATUSFLAGS2_BUG_CONTEST_TIMER_F      ; 2
	const STATUSFLAGS2_UNUSED_3_F               ; 3
	const STATUSFLAGS2_BIKE_SHOP_CALL_F         ; 4
	const STATUSFLAGS2_UNUSED_5_F               ; 5
	const STATUSFLAGS2_REACHED_GOLDENROD_F      ; 6
	const STATUSFLAGS2_ROCKETS_IN_MAHOGANY_F    ; 7

; wMomSavingMoney::
DEF MOM_SAVING_SOME_MONEY_F EQU 0
DEF MOM_SAVING_HALF_MONEY_F EQU 1
DEF MOM_SAVING_ALL_MONEY_F  EQU 2
DEF MOM_ACTIVE_F            EQU 7

DEF MOM_SAVING_MONEY_MASK EQU (1 << MOM_SAVING_SOME_MONEY_F) | (1 << MOM_SAVING_HALF_MONEY_F) | (1 << MOM_SAVING_ALL_MONEY_F)

; wJohtoBadges::
	const_def
	const ZEPHYRBADGE
	const HIVEBADGE
	const PLAINBADGE
	const FOGBADGE
	const MINERALBADGE
	const STORMBADGE
	const GLACIERBADGE
	const RISINGBADGE
DEF NUM_JOHTO_BADGES EQU const_value

; wKantoBadges::
	const_def
	const BOULDERBADGE
	const CASCADEBADGE
	const THUNDERBADGE
	const RAINBOWBADGE
	const SOULBADGE
	const MARSHBADGE
	const VOLCANOBADGE
	const EARTHBADGE
DEF NUM_KANTO_BADGES EQU const_value
DEF NUM_BADGES       EQU NUM_JOHTO_BADGES + NUM_KANTO_BADGES

; wPokegearFlags::
	const_def
	const POKEGEAR_MAP_CARD_F   ; 0
	const POKEGEAR_RADIO_CARD_F ; 1
	const POKEGEAR_PHONE_CARD_F ; 2
	const POKEGEAR_PAGER_CARD_F ; 3 (was the EXPN card)
	const ENGINE_START_MENU_WARP_F ; 4
	const POKEGEAR_PAGER_HEADBUTT_F    ; 5 (PPS row 8)
	const POKEGEAR_PAGER_SWEET_SCENT_F ; 6 (PPS row 9)
	const POKEGEAR_OBTAINED_F   ; 7

; wPagerFlags:: (PPS rows 0-7, in list order)
	const_def
	const PAGER_CUT_F        ; 0 Scyther Call
	const PAGER_FLY_F        ; 1 Pidgeot Call
	const PAGER_SURF_F       ; 2 Lanturn Call
	const PAGER_STRENGTH_F   ; 3 Donphan Call
	const PAGER_FLASH_F      ; 4 Flaaffy Call
	const PAGER_WHIRLPOOL_F  ; 5 Kingdra Call
	const PAGER_WATERFALL_F  ; 6 Milotic Call
	const PAGER_ROCK_SMASH_F ; 7 Gallade Call
; rows 8 (Tauros Call: Headbutt) and 9 (Roselia Call: Sweet Scent) are bits 5
; and 6 of wPokegearFlags: wPagerFlags is the only spare saved byte
DEF NUM_PAGER_ROWS EQU 10

; registered item slots
DEF NUM_REGISTERED_ITEMS EQU 4

; wPlayerState::
DEF PLAYER_NORMAL    EQU 0
DEF PLAYER_BIKE      EQU 1
DEF PLAYER_SKATE     EQU 2
DEF PLAYER_SURF      EQU 4
DEF PLAYER_SURF_PIKA EQU 8

; wPalFadeMode::
DEF PALFADE_WHICH        EQU %11
DEF PALFADE_FLASH_F      EQU 2
DEF PALFADE_PARTIAL_F    EQU 3
DEF PALFADE_SKIP_FIRST_F EQU 4

; hBattlePalFadeMode::
DEF PALFADE_BOTH       EQU %00
DEF PALFADE_BG         EQU %01
DEF PALFADE_OBJ        EQU %10
DEF PALFADE_FLASH      EQU 1 << PALFADE_FLASH_F
DEF PALFADE_PARTIAL    EQU 1 << PALFADE_PARTIAL_F
DEF PALFADE_SKIP_FIRST EQU 1 << PALFADE_SKIP_FIRST_F

; wCelebiEvent::
DEF CELEBIEVENT_FOREST_IS_RESTLESS_F EQU 2

; wBikeFlags::
	const_def
	const BIKEFLAGS_STRENGTH_ACTIVE_F ; 0
	const BIKEFLAGS_ALWAYS_ON_BIKE_F  ; 1
	const BIKEFLAGS_DOWNHILL_F        ; 2

; wDailyFlags1::
	const_def
	const DAILYFLAGS1_KURT_MAKING_BALLS_F             ; 0
	const DAILYFLAGS1_BUG_CONTEST_F                   ; 1
	const DAILYFLAGS1_SWARM_F                         ; 2
	const DAILYFLAGS1_GOT_SHUCKIE_TODAY_F             ; 3
	const DAILYFLAGS1_GOLDENROD_UNDERGROUND_BARGAIN_F ; 4
	const DAILYFLAGS1_ENGINE_MET_OTIS_TODAY_F         ; 5

; wDailyFlags1 9-16
	const DAILYFLAGS1_CIANWOOD_PHOTOGRAPH
	const DAILYFLAGS1_ENGINE_DAILY_MYSTERY_GIFT

; wDailyFlags2::
	const_def
	const DAILYFLAGS2_MT_MOON_SQUARE_CLEFAIRY_F           ; 0
	const DAILYFLAGS2_UNION_CAVE_LAPRAS_F                 ; 1
	const DAILYFLAGS2_GOLDENROD_UNDERGROUND_GOT_HAIRCUT_F ; 2
	const DAILYFLAGS2_GOLDENROD_DEPT_STORE_TM27_RETURN_F  ; 3
	const DAILYFLAGS2_DAISYS_GROOMING_F                   ; 4
	const DAILYFLAGS2_INDIGO_PLATEAU_RIVAL_FIGHT_F        ; 5
	const DAILYFLAGS2_MOVE_TUTOR_F                        ; 6
	const DAILYFLAGS2_BUENAS_PASSWORD_F                   ; 7

; wSwarmFlags::
	const_def
	const SWARMFLAGS_BUENAS_PASSWORD_F           ; 0
	const SWARMFLAGS_GOLDENROD_DEPT_STORE_SALE_F ; 1
	const SWARMFLAGS_ALT_SWARM_F                 ; 2
	const SWARMFLAGS_YANMA_SWARM_F               ; 3
	const SWARMFLAGS_UNUSED_4_F                  ; 4 ; unused

; wDayCareMan::
DEF DAYCAREMAN_HAS_MON_F         EQU 0
DEF DAYCAREMAN_MONS_COMPATIBLE_F EQU 5
DEF DAYCAREMAN_HAS_EGG_F         EQU 6
DEF DAYCAREMAN_ACTIVE_F          EQU 7

; wDayCareLady::
DEF DAYCARELADY_HAS_MON_F        EQU 0
DEF DAYCARELADY_ACTIVE_F         EQU 7

; wUnlockedUnowns::
	const_def
	const UNLOCKED_UNOWNS_A_TO_K_F
	const UNLOCKED_UNOWNS_L_TO_R_F
	const UNLOCKED_UNOWNS_S_TO_W_F
	const UNLOCKED_UNOWNS_X_TO_Z_F
DEF NUM_UNLOCKED_UNOWN_SETS EQU const_value

; wItemFlags::
	const_def
	const IN_BAG_F
	const IN_PC_F

; wPalFlags
	const_def
	const NO_DYN_PAL_APPLY_F   ; 0
	const SCAN_OBJECTS_FIRST_F ; 1
	const USE_DAYTIME_PAL_F    ; 2
	const DISABLE_DYN_PAL_F    ; 3
	const SCAN_SPAWNS_F        ; 4
	const SPAWN_PAL_PENDING_F  ; 5

; wFollowerDistance::
	const_def
	const FOLLOWER_WAITING     ; 0: stays on its tile during the player's step
	const FOLLOWER_BEHIND      ; 1: one tile behind the player
	const FOLLOWER_JUMPING     ; 2: two tiles behind, jumping a ledge
	const FOLLOWER_CATCHING_UP ; 3: walking through wFollowerTrail

; wFollowerStowed::
	const_def
	const FOLLOWER_OUT           ; 0
	const FOLLOWER_STOWED        ; 1: until ReleasePartyFollower
	const FOLLOWER_STOWED_SCRIPT ; 2: until the script ends and no NPC follows the player

; wFollowerBallTimer::
DEF FOLLOWER_BALL_FRAMES EQU 12

; wFollowerTrail::
DEF FOLLOWER_TRAIL_SIZE EQU 8 ; must be a power of 2
