; significant level values
DEF MAX_LEVEL EQU 100
DEF PRE_CHAMPION_LEVEL_CAP EQU 50
DEF MIN_LEVEL EQU 1
DEF EGG_LEVEL EQU 1

; maximum moves known per mon
DEF NUM_MOVES EQU 4

; significant stat values
DEF BASE_STAT_LEVEL EQU 7
DEF MAX_STAT_LEVEL EQU 13

; turns that sleep lasts
DEF REST_SLEEP_TURNS EQU 2
DEF TREEMON_SLEEP_TURNS EQU 3

; default move priority
DEF BASE_PRIORITY EQU 1

; type effectiveness factors, scaled by 10
DEF EXTREMELY_EFFECTIVE   EQU 40
DEF SUPER_EFFECTIVE       EQU 20
DEF MORE_EFFECTIVE        EQU 15
DEF EFFECTIVE             EQU 10
DEF NOT_VERY_EFFECTIVE    EQU 05
DEF NO_EFFECT             EQU 00

; wTypeModifier
DEF EFFECTIVENESS_MASK EQU %01111111
DEF STAB_DAMAGE        EQU %10000000

DEF STAB_DAMAGE_F EQU 6

; enemy AI behavior
DEF BASE_AI_SWITCH_SCORE EQU 10
DEF AI_BOSS_STAY_CHANCE EQU 10 percent ; AI_MatchupSwitch: chance it stays in anyway (every trainer)
DEF AI_NONBOSS_SWITCH_CAP EQU 5 ; voluntary switches per battle for them
DEF AI_SACK_CHIP EQU 33 percent ; AI_LastTurn: a doomed mon still attacks if that takes this much
DEF AI_SACK_BONUS EQU 6 ; AI_LastTurn: taken off its lasting moves' scores
DEF AI_SWITCHY_PLAYER EQU 2 ; player switches (wAIPlayerSwitchCount) that make the AI expect more

; wPlayerStatLevels and wEnemyStatLevels indexes (see wram.asm)
; GetStatName arguments (see data/battle/stat_names.asm)
	const_def
	const ATTACK
	const DEFENSE
	const SPEED
	const SP_ATTACK
	const SP_DEFENSE
	const ACCURACY
	const EVASION
	const ABILITY ; used for BattleCommand_Curse
DEF NUM_LEVEL_STATS EQU const_value

; move struct members (see data/moves/moves.asm)
rsreset
DEF MOVE_ANIM   rb ; 0
DEF MOVE_EFFECT rb ; 1
DEF MOVE_POWER  rb ; 2
DEF MOVE_TYPE   rb ; 3
DEF MOVE_ACC    rb ; 4
DEF MOVE_PP     rb ; 5
DEF MOVE_CHANCE rb ; 6
DEF MOVE_LENGTH EQU _RS

; stat constants
; indexes for:
; - wPlayerStats and wEnemyStats (see wram.asm)
; - party_struct and battle_struct members (see macros/ram.asm)
	const_def 1
	const STAT_HP
	const STAT_ATK
	const STAT_DEF
	const STAT_SPD
	const STAT_SATK
DEF NUM_EXP_STATS EQU const_value - 1
	const STAT_SDEF
DEF NUM_STATS EQU const_value - 1
DEF NUM_BATTLE_STATS EQU NUM_STATS - 1 ; don't count HP

; stat formula constants
DEF STAT_MIN_NORMAL EQU 5
DEF STAT_MIN_HP EQU 10

DEF MAX_STAT_VALUE EQU 999

; perfect DVs given to forced-shiny mons (BATTLETYPE_FORCESHINY); the DVs
; no longer decide shininess (see MON_SHINY_F)
DEF ATKDEFDV_SHINY EQU $FF
DEF SPDSPCDV_SHINY EQU $FF

; battle classes (wBattleMode values)
	const_def 1
	const WILD_BATTLE
	const TRAINER_BATTLE

; battle types (wBattleType values)
	const_def
	const BATTLETYPE_NORMAL
	const BATTLETYPE_CANLOSE
	const BATTLETYPE_DEBUG
	const BATTLETYPE_TUTORIAL
	const BATTLETYPE_FISH
	const BATTLETYPE_CONTEST
	const BATTLETYPE_FORCESHINY
	const BATTLETYPE_TREE
	const BATTLETYPE_TRAP
	const BATTLETYPE_FORCEITEM
	const BATTLETYPE_CELEBI
	const BATTLETYPE_SUICUNE
	const BATTLETYPE_INVERSE
	const BATTLETYPE_TRICK_ROOM
	const BATTLETYPE_TYPELESS
	const BATTLETYPE_SAFARI ; set by StartBattle for wild battles in a Safari Game

; Ability popups and one-time ability messages shown once each time a mon is
; sent out (each side has its own flags: see send_out_popup.asm).
	const_def
	const SEND_OUT_POPUP_SOLAR_POWER_HP_LOSS
	const SEND_OUT_POPUP_KINDLE
	const SEND_OUT_POPUP_SURE_SHOCK
	const SEND_OUT_POPUP_FERAL_MIND
	const SEND_OUT_POPUP_OVERDRIVE
	const SEND_OUT_POPUP_TYPE_SYNC ; tracks its one-time damage message
	const SEND_OUT_POPUP_BAD_DREAMS
	const SEND_OUT_POPUP_CRIT_LOCK
	const SEND_OUT_POPUP_STONE_FALL
	const SEND_OUT_POPUP_STONEBOUND
	const SEND_OUT_POPUP_TRUE_HORN
	const SEND_OUT_POPUP_STORMBOUND
	const SEND_OUT_POPUP_TRUE_FLAME
	const SEND_OUT_POPUP_FROST_LOCK
	const SEND_OUT_POPUP_HYDRO_AIM
	const SEND_OUT_POPUP_DREAM_GAZE
	const SEND_OUT_POPUP_DREAM_SONG
	const SEND_OUT_POPUP_ASTRAL_AIM
	const SEND_OUT_POPUP_COMBATANT
	const SEND_OUT_POPUP_PRANKSTER
	const SEND_OUT_POPUP_GALE_WINGS
	const SEND_OUT_POPUP_IRON_HEAD
	const SEND_OUT_POPUP_ZEN_HEADBUTT
	const SEND_OUT_POPUP_SNOW_CLOAK ; its evasion boost has gone off
	const SEND_OUT_POPUP_ULTIMATE ; its send-out popup (or a hazard it ignored)
DEF NUM_SEND_OUT_POPUPS EQU const_value

; wEntryAbilitiesPending bits (engine/abilities/entry_abilities.asm)
DEF ENTRY_ABILITIES_PLAYER_F EQU 0
DEF ENTRY_ABILITIES_ENEMY_F  EQU 1
DEF ENTRY_ITEM_PLAYER_F      EQU 2
DEF ENTRY_ITEM_ENEMY_F       EQU 3
; Unburden (engine/abilities/unburden.asm): the side's mon held an item
DEF UNBURDEN_ITEM_PLAYER_F   EQU 4
DEF UNBURDEN_ITEM_ENEMY_F    EQU 5
; Magic Bounce (engine/abilities/magic_bounce.asm): a move is being bounced
DEF MAGIC_BOUNCE_ACTIVE_F    EQU 6
DEF MAGIC_BOUNCE_GOES_FIRST_F EQU 7 ; wEnemyGoesFirst, saved while it bounces a move

; wAITeleportPlan (see AI_PlanTeleport)
	const_def
	const AI_TELEPORT_PLAN_NONE   ; no plan: TryEnemySwitch checks for a switch
	const AI_TELEPORT_PLAN_MOVE   ; use its move (Teleport, a pivot move, or a locked-in move)
	const AI_TELEPORT_PLAN_SWITCH ; switch out (to wEnemySwitchMonIndex)
	const AI_TELEPORT_PLAN_STAY   ; stay in and use the selected move

; wBattleMenuThinking (0: the AI is done)
DEF BATTLE_MENU_THINK    EQU $01 ; it thinks once the menu is open
DEF BATTLE_MENU_THINKING EQU $80 ; it's thinking (bit 7: VBlank0 checks it)
DEF BATTLE_MENU_LIST_F   EQU 6   ; and the move list is open (VBlank0 checks this too)

; wBattleMenuList (0: no prepared move list). Once the AI is done: 0, or the
; open list's cursor (from 1) for MoveSelectionScreen.
	const_def
	const MOVE_LIST_READY_F ; prepared: Fight can open it while the AI thinks
	const MOVE_LIST_DRAWN_F ; open, and drawn in wTilemap
	const MOVE_LIST_ATTRS_F ; VBlank has to send the info box's attributes
	const MOVE_LIST_SEND_F  ; VBlank has to send the cursor, info box and icons
	const MOVE_LIST_FULL_F  ; and the rest of the list (it has just opened)

; wMoveListIcons
	const_def
	const MOVE_LIST_ICONS_F
	const MOVE_LIST_CONTACT_F

DEF MOVE_LIST_INFO_WIDTH EQU 9
DEF MOVE_LIST_INFO_SIZE  EQU MOVE_LIST_INFO_WIDTH * 4 ; (Battle Info on: 4 rows)
DEF MOVE_LIST_NAME_WIDTH EQU 14
DEF MOVE_LIST_SAVED_SIZE EQU 80

DEF SEND_OUT_POPUP_BYTES EQU (NUM_SEND_OUT_POPUPS + 7) / 8 ; per side

DEF ABILITY_SLIDE_WIDTH EQU 10 ; tiles (the player's HUD starts at column 10)
DEF ABILITY_SLIDE_HEIGHT EQU 2 ; tiles: user's name, ability name
DEF ABILITY_SLIDE_TILES EQU ABILITY_SLIDE_WIDTH * ABILITY_SLIDE_HEIGHT
DEF ABILITY_SLIDE_TILE EQU $d4 ; first tile, VRAM bank 1 (borrowed, restored)
DEF ABILITY_SLIDE_TEXT_WIDTH EQU (ABILITY_SLIDE_WIDTH - 1) * TILE_WIDTH ; pixels
DEF ABILITY_SLIDE_TEXT_MAX EQU ABILITY_SLIDE_TEXT_WIDTH - 1 ; widest line, pixels
DEF ABILITY_SLIDE_OVERLAP EQU 10 ; pixels the two lines may overlap when centered
DEF ABILITY_SLIDE_PLAYER_X EQU 0 ; over the player's backpic
DEF ABILITY_SLIDE_PLAYER_Y EQU 8
DEF ABILITY_SLIDE_ENEMY_X EQU 10 ; over the enemy's frontpic
DEF ABILITY_SLIDE_ENEMY_Y EQU 3
DEF ABILITY_POPUP_NAME_LENGTH EQU 16 ; ability name buffer, "@" included
DEF ABILITY_POPUP_HOLD_FRAMES EQU 60 ; how many frames the popup stays up

	const_def
	const ABILITY_POPUP_PLAYER
	const ABILITY_POPUP_ENEMY

; wHitCueFlags bits (engine/battle/effect_commands_far.asm)
; NO_*: leave that effect out of _BattleCommand_CheckHit.FinalAccuracy (the
; reruns that tell whether it decided the hit); only set during those reruns.
; SCOPE_LENS: Scope Lens's stage made this move's critical hit.
	const_def
	const HIT_CUE_NO_KEEN_EYE_F     ; 0
	const HIT_CUE_NO_LENS_F         ; 1
	const HIT_CUE_NO_BRIGHTPOWDER_F ; 2
	const HIT_CUE_SCOPE_LENS_F      ; 3

; BattleVarPairs indexes (see home/battle_vars.asm)
	const_def
	const BATTLE_VARS_SUBSTATUS1
	const BATTLE_VARS_SUBSTATUS2
	const BATTLE_VARS_SUBSTATUS3
	const BATTLE_VARS_SUBSTATUS4
	const BATTLE_VARS_SUBSTATUS5
	const BATTLE_VARS_SUBSTATUS1_OPP
	const BATTLE_VARS_SUBSTATUS2_OPP
	const BATTLE_VARS_SUBSTATUS3_OPP
	const BATTLE_VARS_SUBSTATUS4_OPP
	const BATTLE_VARS_SUBSTATUS5_OPP
	const BATTLE_VARS_STATUS
	const BATTLE_VARS_STATUS_OPP
	const BATTLE_VARS_MOVE_ANIM
	const BATTLE_VARS_MOVE_EFFECT
	const BATTLE_VARS_MOVE_POWER
	const BATTLE_VARS_MOVE_TYPE
	const BATTLE_VARS_MOVE
	const BATTLE_VARS_LAST_COUNTER_MOVE
	const BATTLE_VARS_LAST_COUNTER_MOVE_OPP
	const BATTLE_VARS_LAST_MOVE
	const BATTLE_VARS_LAST_MOVE_OPP
DEF NUM_BATTLE_VARS EQU const_value

; status condition bit flags
DEF SLP_MASK EQU %111 ; 0-7 turns
	const_def 3
	const PSN
	const BRN
	const FRZ
	const PAR

DEF ALL_STATUS EQU (1 << PSN) | (1 << BRN) | (1 << FRZ) | (1 << PAR) | SLP_MASK

; wPlayerSubStatus1 or wEnemySubStatus1 bit flags
	const_def
	const SUBSTATUS_NIGHTMARE
	const SUBSTATUS_CURSE
	const SUBSTATUS_PROTECT
	const SUBSTATUS_IDENTIFIED
	const SUBSTATUS_PERISH
	const_skip
	const SUBSTATUS_ROLLOUT
	const SUBSTATUS_IN_LOVE

; wPlayerSubStatus2 or wEnemySubStatus2 bit flags
	const_def
	const SUBSTATUS_CURLED
	const SUBSTATUS_UNDERWATER ; only read while SUBSTATUS_UNDERGROUND is set

; wPlayerSubStatus3 or wEnemySubStatus3 bit flags
	const_def
	const_skip
	const SUBSTATUS_RAMPAGE
	const SUBSTATUS_IN_LOOP
	const SUBSTATUS_FLINCHED
	const SUBSTATUS_CHARGED
	const SUBSTATUS_UNDERGROUND
	const SUBSTATUS_FLYING
	const SUBSTATUS_CONFUSED

; wPlayerSubStatus4 or wEnemySubStatus4 bit flags
	const_def
	const SUBSTATUS_X_ACCURACY
	const_skip
	const SUBSTATUS_FOCUS_ENERGY
	const_skip
	const SUBSTATUS_SUBSTITUTE
	const SUBSTATUS_RECHARGE
	const_skip
	const SUBSTATUS_LEECH_SEED

; wPlayerSubStatus5 or wEnemySubStatus5 bit flags
	const_def
	const SUBSTATUS_TOXIC
	const SUBSTATUS_AQUA_RING
	const_skip
	const SUBSTATUS_TRANSFORMED
	const SUBSTATUS_ENCORED
	const_skip
	const SUBSTATUS_DESTINY_BOND
	const SUBSTATUS_CANT_RUN

; wPlayerScreens or wEnemyScreens bit flags
	const_def
	const SCREENS_SPIKES
	const SCREENS_MIST
	const SCREENS_SAFEGUARD
	const SCREENS_LIGHT_SCREEN
	const SCREENS_REFLECT
	const SCREENS_STEALTH_ROCK
	const SCREENS_TOXIC_SPIKES
	const SCREENS_STICKY_WEB

; Magnitude's power on average (BattleCommand_Magnitude's MagnitudePower)
DEF MAGNITUDE_AVERAGE_POWER EQU 71

; values in wBattleWeather
	const_def
	const WEATHER_NONE
	const WEATHER_RAIN
	const WEATHER_SUN
	const WEATHER_SANDSTORM
	const WEATHER_SNOW
	const WEATHER_RAIN_END
	const WEATHER_SUN_END
	const WEATHER_SANDSTORM_END
	const WEATHER_SNOW_END

DEF WEATHER_PERMANENT EQU 255 ; in wWeatherCount: ability weather never ends
DEF TRICK_ROOM_PERMANENT EQU 255 ; in wTrickRoomCount: a Trick Room battle

; values in wBattleTint
	const_def
	const BATTLE_TINT_NONE  ; plain white: outside battle, or Battle Tint is Off
	const BATTLE_TINT_DAY   ; no time of day tint
	const BATTLE_TINT_NIGHT

; wBattleAction
	const_def
	const BATTLEACTION_MOVE1
	const BATTLEACTION_MOVE2
	const BATTLEACTION_MOVE3
	const BATTLEACTION_MOVE4
	const BATTLEACTION_SWITCH1
	const BATTLEACTION_SWITCH2
	const BATTLEACTION_SWITCH3
	const BATTLEACTION_SWITCH4
	const BATTLEACTION_SWITCH5
	const BATTLEACTION_SWITCH6
	const_skip
	const_skip
	const_skip
	const BATTLEACTION_SKIPTURN
	const BATTLEACTION_STRUGGLE
	const BATTLEACTION_FORFEIT

; wBattlePlayerAction
	const_def
	const BATTLEPLAYERACTION_USEMOVE
	const BATTLEPLAYERACTION_USEITEM
	const BATTLEPLAYERACTION_SWITCH

; wBattleResult
	const_def
	const WIN
	const LOSE
	const DRAW

DEF BATTLERESULT_CAUGHT_CELEBI EQU 6
DEF BATTLERESULT_BOX_FULL EQU 7
DEF BATTLERESULT_BITMASK EQU (1 << BATTLERESULT_CAUGHT_CELEBI) | (1 << BATTLERESULT_BOX_FULL)

; link_battle_record struct
DEF LINK_BATTLE_RECORD_LENGTH EQU 2 + (NAME_LENGTH - 1) + 2 * 3
DEF NUM_LINK_BATTLE_RECORDS EQU 5

; wMSimMemo (engine/battle/ai/hits_memo.asm)
DEF MSIM_MEMO_KEY     EQU 127 ; everything the hits depend on
DEF MSIM_MEMO_ENTRY   EQU MSIM_MEMO_KEY + 1 + 6 + 2 * 12 ; and which sides are kept, and their hits
DEF MSIM_MEMO_ENTRIES EQU 8

; Ability flags (engine/battle/ai/ability_flags.asm). An ability species list that
; starts with `dw AFLAG_<name>` is answered from the AI's per-decision cache,
; wAbilityFlags, while the AI decides: one byte per species ID on each of
; AFLAG_PAGES pages, bit 0 = worked out. The marker's high byte is AFLAG_MARKER +
; its page (no species index is that high), its low byte the list's bit, shifted
; down one (IsInSpeciesList tests it after rotating bit 0 out).
DEF AFLAG_MARKER EQU $f8
DEF AFLAG_PAGES  EQU 5
DEF NUM_AFLAGS = 0
MACRO ability_flag
	DEF AFLAG_\1 EQU (AFLAG_MARKER + NUM_AFLAGS / 7) << 8 | 1 << (NUM_AFLAGS % 7)
	DEF NUM_AFLAGS += 1
ENDM
	ability_flag MoldBreaker
	ability_flag Unaware
	ability_flag GaleWings
	ability_flag Ultimate
	ability_flag Scrappy
	ability_flag Rivalry
	ability_flag SheerForce
	ability_flag Analytic
	ability_flag Multiscale
	ability_flag TintedLens
	ability_flag SolidRock
	ability_flag FurCoat
	ability_flag CritGuard
	ability_flag SuperLuck
	ability_flag Prankster
	ability_flag Sharpness
	ability_flag Ballistics
	ability_flag IronFist
	ability_flag StrongJaw
	ability_flag HugePower
	ability_flag PillowFort
	ability_flag ChrysalisHide
	ability_flag Resilience
	ability_flag TypeSync
	ability_flag MagicGuard
	ability_flag Recovery
	ability_flag PoisonHeal
	ability_flag SpeedBoost
	ability_flag Tenacity
	ability_flag Unburden
	ability_flag Harvest
	ability_flag Sturdy
	ability_flag Grounded
	ability_flag NoGuard
	ability_flag RoughSkin
	assert NUM_AFLAGS <= AFLAG_PAGES * 7, "too many ability flags"