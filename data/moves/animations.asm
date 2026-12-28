BattleAnim_EatBerry:
	anim_setobjpal PAL_BATTLE_OB_BROWN, PAL_BTLCUSTOM_BERRY
	anim_3gfx BATTLE_ANIM_GFX_BERRY, BATTLE_ANIM_GFX_BUBBLE, BATTLE_ANIM_GFX_SHINE
	anim_sound 0, 0, SFX_SWITCH_POKEMON
	anim_obj BATTLE_ANIM_OBJ_BERRY, 60, 104, $10
	anim_wait 48
	anim_sound 0, 0, SFX_BITE
	anim_wait 24
	anim_sound 0, 0, SFX_BITE
	anim_wait 24
	anim_sound 0, 0, SFX_BITE
	anim_wait 16
	anim_sound 0, 0, SFX_FULL_HEAL
	anim_call BattleAnimSub_RecoveryParticles
	anim_wait 96
	anim_jump BattleAnimSub_RecoveryGlimmer

BattleAnim_SafariThrowRock:
	anim_1gfx BATTLE_ANIM_GFX_ROCKS
	anim_sound 6, 2, SFX_THROW_BALL
	anim_wait 16
	anim_obj BATTLE_ANIM_OBJ_BIG_ROCK, 132, 56, $40
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_Y, $20, $1, $0
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_wait 40
	anim_ret

BattleAnim_SafariThrowBait:
	anim_setobjpal PAL_BATTLE_OB_BROWN, PAL_BTLCUSTOM_BERRY
	anim_1gfx BATTLE_ANIM_GFX_BERRY
	anim_sound 6, 2, SFX_THROW_BALL
	anim_wait 16
	anim_obj BATTLE_ANIM_OBJ_BERRY, 132, 64, $10
	anim_wait 32
	anim_sound 0, 1, SFX_BITE
	anim_wait 16
	anim_sound 0, 1, SFX_BITE
	anim_wait 24
	anim_ret

BattleAnim_Miss:
BattleAnim_Dummy:
	anim_ret

BattleAnim_BattleFlinch:
    anim_1gfx BATTLE_ANIM_GFX_WATER
    anim_call BattleAnim_TargetObj_2Row
    anim_bgeffect BATTLE_BG_EFFECT_DIG, $0, BG_EFFECT_USER, $40
    anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING, $0, $1, $20
    anim_wait 8
    anim_sound 0, 0, SFX_LICK
    anim_obj BATTLE_ANIM_OBJ_WATER_GUN, 56, 100, $0
    anim_wait 14
    anim_incbgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING
    anim_incbgeffect BATTLE_BG_EFFECT_DIG
    anim_jump BattleAnim_ShowMon_0

BattleAnim_StatUp:
; Polished Crystal's stat change animation: the user flashes in the
; stat's colour while a band of chevrons rises, once per stage.
	anim_call BattleAnimSub_StatChange
.loop
	anim_sound 0, 0, SFX_STAT_UP
	anim_obj BATTLE_ANIM_OBJ_STAT_UP, 44, 107, $30
	anim_wait 12
	anim_statloop .loop
	anim_wait 8
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING
	anim_jump BattleAnimSub_StatChangeEnd

BattleAnim_StatDown:
	anim_call BattleAnimSub_StatChange
.loop
	anim_sound 0, 0, SFX_STAT_DOWN
	anim_obj BATTLE_ANIM_OBJ_STAT_DOWN, 44, 56, $10
	anim_wait 12
	anim_statloop .loop
	anim_wait 8
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING
	; fallthrough

BattleAnimSub_StatChangeEnd:
; Give the user its own colours back.
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_DEFAULT
	anim_ret

BattleAnimSub_StatChange:
	anim_1gfx BATTLE_ANIM_GFX_STATS
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING, $0, BG_EFFECT_USER, $40
	anim_if_param_equal DEFENSE, .defense
	anim_if_param_equal SP_ATTACK, .sp_atk
	anim_if_param_equal SP_DEFENSE, .sp_def
	anim_if_param_equal SPEED, .speed
	anim_if_param_equal ACCURACY, .accuracy
	anim_if_param_equal EVASION, .evasion
; attack
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_STAT_ATTACK
	anim_jump .continue
.defense
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_STAT_DEFENSE
	anim_jump .continue
.sp_atk
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_STAT_SP_ATTACK
	anim_jump .continue
.sp_def
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_STAT_SP_DEFENSE
	anim_jump .continue
.speed
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_STAT_SPEED
	anim_jump .continue
.accuracy
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_STAT_ACCURACY
	anim_jump .continue
.evasion
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_STAT_EVASION
.continue
	anim_obp0 $30
	anim_ret

BattleAnim_AnimBattleMiss:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_sound 0, 0, SFX_SUBMISSION
	anim_bgeffect BATTLE_BG_EFFECT_FLAIL, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_FLAIL
	anim_jump BattleAnim_ShowMon_0

BattleAnim_WoodBash:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_2gfx BATTLE_ANIM_GFX_PLANT, BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_sound 0, 0, SFX_OUTRAGE
	anim_wait 72
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $3
	anim_sound 0, 1, SFX_MOVE_PUZZLE_PIECE
	anim_call BattleAnim_LeavesStub
	anim_wait 6
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 152, 40, $0
	anim_wait 16
	anim_ret

BattleAnim_LeavesStub:
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 136, 56, $28
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 136, 56, $5c
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 136, 56, $10
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 136, 56, $e8
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 136, 56, $9c
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 136, 56, $d0
	anim_ret

BattleAnim_Bulldoze:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_WITHDRAW, $0, $1, $50
	anim_wait 4
	anim_incbgeffect BATTLE_BG_EFFECT_WITHDRAW
	anim_call BattleAnim_ShowMon_0
	anim_wait 1
.loop
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $08, $2, $0
	anim_sound 0, 1, SFX_SPARK
	anim_wait 8
	anim_loop 6, .loop
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $2, $0
.loop2
	anim_sound 0, 1, SFX_SPARK
	anim_wait 4
	anim_loop 12, .loop2
	anim_wait 48
	anim_incbgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X
	anim_ret

BattleAnim_ThrowPokeBall:
	anim_if_param_equal NO_ITEM, .TheTrainerBlockedTheBall
	anim_if_param_equal MASTER_BALL, .MasterBall
	; any other ball
	anim_4gfx BATTLE_ANIM_GFX_POKE_BALL, ANIM_GFX_POKE_BALL_BG, BATTLE_ANIM_GFX_SMOKE, BATTLE_ANIM_GFX_OBJECTS
	anim_checkcriticalcapture
	anim_if_var_equal CRITICAL_CAPTURE, .CriticalSFX
	anim_sound 6, 2, SFX_THROW_BALL
	anim_jump .DoneSFX
.CriticalSFX:
	anim_sound 6, 1, SFX_CRITICAL_CAPTURE
.DoneSFX:
	anim_obj BATTLE_ANIM_OBJ_POKE_BALL, 68, 92, $30
	anim_obj ANIM_OBJ_POKE_BALL_BG, 68, 92, $30
	anim_wait 36
	anim_obj BATTLE_ANIM_OBJ_POKE_BALL, 136, 65, $0
	anim_setobj $3, $7
	anim_obj ANIM_OBJ_POKE_BALL_BG, 136, 65, $0
	anim_setobj $4, $7
	anim_wait 16
	anim_sound 0, 1, SFX_BALL_POOF
	anim_obj BATTLE_ANIM_OBJ_BALL_POOF, 136, 60, $10
	anim_wait 16
	anim_jump .Shake

.TheTrainerBlockedTheBall:
	anim_2gfx BATTLE_ANIM_GFX_POKE_BALL, BATTLE_ANIM_GFX_HIT
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj BATTLE_ANIM_OBJ_POKE_BALL_BLOCKED, 64, 92, $20
	anim_wait 20
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 112, 40, $0
	anim_wait 32
	anim_ret

.MasterBall:
	anim_5gfx BATTLE_ANIM_GFX_POKE_BALL, ANIM_GFX_POKE_BALL_BG, BATTLE_ANIM_GFX_SMOKE, BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_OBJECTS
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj BATTLE_ANIM_OBJ_POKE_BALL, 68, 92, $30
	anim_obj ANIM_OBJ_POKE_BALL_BG, 68, 92, $30
	anim_wait 36
	anim_obj BATTLE_ANIM_OBJ_POKE_BALL, 136, 65, $0
	anim_setobj $3, $7
	anim_obj ANIM_OBJ_POKE_BALL_BG, 136, 65, $0
	anim_setobj $4, $7
	anim_wait 16
	anim_sound 0, 1, SFX_BALL_POOF
	anim_obj BATTLE_ANIM_OBJ_BALL_POOF, 136, 60, $10
	anim_wait 24
	anim_sound 0, 1, SFX_MASTER_BALL
	anim_obj BATTLE_ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $31
	anim_obj BATTLE_ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $33
	anim_obj BATTLE_ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $35
	anim_obj BATTLE_ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $37
	anim_wait 64
.Shake:
	anim_bgeffect BATTLE_BG_EFFECT_RETURN_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 8
	anim_incobj 3
	anim_incobj 4
	anim_wait 16
	anim_sound 0, 1, SFX_CHANGE_DEX_MODE
	anim_incobj 1
	anim_incobj 2
	anim_wait 16
	anim_checkcriticalcapture
	anim_if_var_equal 0, .NotCritical
	anim_setobj 1, $c
	anim_setobj 2, $c
	anim_wait 12
	anim_incobj 1
	anim_incobj 2
	anim_wait 24
	anim_setobj 1, 4
	anim_setobj 2, 4
.NotCritical:
	anim_wait 16
	anim_sound 0, 1, SFX_BALL_BOUNCE
	anim_wait 32
	anim_setvar $0
.Loop:
	anim_wait 36
	anim_checkpokeball
	anim_if_var_equal $1, .Click
	anim_if_var_equal $2, .BreakFree
	anim_incobj 1
	anim_incobj 2
	anim_sound 0, 1, SFX_BALL_WOBBLE
	anim_jump .Loop

.Click:
	anim_obj BATTLE_ANIM_OBJ_ENCORE_STAR, 120, 52, $2c
	anim_obj BATTLE_ANIM_OBJ_ENCORE_STAR, 152, 52, $34
	anim_sound 0, 1, SFX_PECK
	anim_wait 4
	anim_sound 0, 1, SFX_PECK
	anim_wait 12
	anim_keepspritesandoam
	anim_ret

.BreakFree:
	anim_setobj $1, $b
	anim_setobj $2, $b
	anim_sound 0, 1, SFX_BALL_POOF
	anim_obj BATTLE_ANIM_OBJ_BALL_POOF, 136, 56, $10
	anim_wait 2
	anim_bgeffect BATTLE_BG_EFFECT_ENTER_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 32
	anim_ret

BattleAnim_SendOutMon:
	anim_if_param_equal $1, .Shiny
	anim_1gfx BATTLE_ANIM_GFX_SMOKE
	anim_sound 0, 0, SFX_BALL_POOF
	anim_obj BATTLE_ANIM_OBJ_BETA_BALL_POOF, 48, 96, $0
	anim_wait 4
	anim_bgeffect BATTLE_BG_EFFECT_ENTER_MON, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_ret

.Shiny:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $3
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SHINY, 48, 96, $0
	anim_wait 4
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SHINY, 48, 96, $8
	anim_wait 4
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SHINY, 48, 96, $10
	anim_wait 4
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SHINY, 48, 96, $18
	anim_wait 4
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SHINY, 48, 96, $20
	anim_wait 4
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SHINY, 48, 96, $28
	anim_wait 4
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SHINY, 48, 96, $30
	anim_wait 4
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SHINY, 48, 96, $38
	anim_wait 32
	anim_ret

BattleAnim_ReturnMon:
	anim_sound 0, 0, SFX_BALL_POOF
BattleAnimSub_Return:
	anim_bgeffect BATTLE_BG_EFFECT_RETURN_MON, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_ret

BattleAnim_Confused:
	anim_1gfx BATTLE_ANIM_GFX_STATUS
	anim_sound 0, 0, SFX_KINESIS
	anim_obj BATTLE_ANIM_OBJ_CHICK, 44, 56, $15
	anim_obj BATTLE_ANIM_OBJ_CHICK, 44, 56, $aa
	anim_obj BATTLE_ANIM_OBJ_CHICK, 44, 56, $bf
	anim_wait 96
	anim_ret


BattleAnim_Slp:
BattleAnim_Rest:
	anim_1gfx BATTLE_ANIM_GFX_STATUS
	anim_sound 0, 0, SFX_TAIL_WHIP
.loop
	anim_obj BATTLE_ANIM_OBJ_ASLEEP, 64, 80, $0
	anim_wait 40
	anim_loop 3, .loop
	anim_wait 32
	anim_ret

BattleAnim_Brn:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_FIRE
.loop
	anim_sound 0, 0, SFX_BURN
	anim_obj BATTLE_ANIM_OBJ_BURNED, 56, 88, $10
	anim_wait 4
	anim_loop 3, .loop
	anim_wait 6
	anim_ret

BattleAnim_Psn:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_1gfx BATTLE_ANIM_GFX_POISON
	anim_sound 0, 0, SFX_POISON
	anim_obj BATTLE_ANIM_OBJ_SKULL, 64, 56, $0
	anim_wait 8
	anim_sound 0, 0, SFX_POISON
	anim_obj BATTLE_ANIM_OBJ_SKULL, 48, 56, $0
	anim_wait 8
	anim_ret

BattleAnim_Sap:
	anim_1gfx BATTLE_ANIM_GFX_CHARGE
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 128, 48, $2
	anim_wait 3
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 136, 64, $3
	anim_wait 3
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 136, 32, $4
	anim_wait 16
	anim_ret

BattleAnim_Frz:
	anim_1gfx BATTLE_ANIM_GFX_ICE
	anim_obj BATTLE_ANIM_OBJ_FROZEN, 44, 112, $0
	anim_sound 0, 0, SFX_SHINE
	anim_wait 16
	anim_sound 0, 0, SFX_SHINE
	anim_wait 16
	anim_ret

BattleAnim_Par:
	anim_1gfx BATTLE_ANIM_GFX_STATUS
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj BATTLE_ANIM_OBJ_PARALYZED, 20, 88, $42
	anim_obj BATTLE_ANIM_OBJ_PARALYZED, 76, 88, $c2
	anim_wait 32
	anim_ret

BattleAnim_InLove:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_PINK
	anim_1gfx BATTLE_ANIM_GFX_OBJECTS
	anim_sound 0, 0, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_HEART, 64, 76, $0
	anim_wait 32
	anim_sound 0, 0, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_HEART, 36, 72, $0
	anim_wait 32
	anim_ret

BattleAnim_InNightmare:
	anim_1gfx BATTLE_ANIM_GFX_ANGELS
	anim_sound 0, 0, SFX_BUBBLEBEAM
	anim_obj BATTLE_ANIM_OBJ_IN_NIGHTMARE, 68, 80, $0
	anim_wait 40
	anim_ret

BattleAnim_HitConfusion:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 0, 0, SFX_POUND
	anim_obj BATTLE_ANIM_OBJ_HIT, 44, 96, $0
	anim_wait 16
	anim_ret

BattleAnim_EnemyDamage:
.loop
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 5
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 5
	anim_loop 2, .loop
	anim_ret

BattleAnim_PlayerDamage:
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_Y, $20, $2, $20
	anim_wait 40
	anim_ret

BattleAnim_KarateChop:
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_CHOP
 	anim_obj BATTLE_ANIM_OBJ_KARATE_CHOP, 136, 71, $0
 	anim_wait 8
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 40, $0
	anim_wait 3
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 52, $0
 	anim_wait 3
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 64, $0
 	anim_wait 20
	anim_ret

BattleAnim_BugBite:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_2gfx BATTLE_ANIM_GFX_ROCKS, BATTLE_ANIM_GFX_HIT
.loop
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 132, 64, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 132, 64, $5c
	anim_wait 4
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 128, 48, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 48, $5c
	anim_wait 4
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 144, 56, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 144, 56, $d0
	anim_wait 4
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 122, 52, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 122, 52, $50
	anim_wait 4
	anim_loop 5, .loop
	anim_wait 32
	anim_ret

BattleAnim_EarthPower:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_2gfx BATTLE_ANIM_GFX_FIRE, BATTLE_ANIM_GFX_ROCKS
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_bgp $1b
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $28, $2, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 120, 68, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 120, 68, $e8
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 120, 68, $9c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 120, 68, $50
	anim_obj BATTLE_ANIM_OBJ_EMBER, 120, 68, $30
	anim_wait 40
	anim_clearobjs
	anim_wait 8
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $28, $2, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 144, 68, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 144, 68, $e8
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 144, 68, $d0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 144, 68, $10
	anim_obj BATTLE_ANIM_OBJ_EMBER, 144, 68, $30
	anim_wait 40
	anim_clearobjs
	anim_wait 8
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $28, $2, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 132, 68, $28
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 132, 68, $e8
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 132, 68, $d0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 132, 68, $50
	anim_obj BATTLE_ANIM_OBJ_EMBER, 132, 68, $30
	anim_wait 48
	anim_ret

BattleAnim_Stomp:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_METALLIC
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 0, 1, SFX_STOMP
	anim_obj BATTLE_ANIM_OBJ_KICK, 136, 40, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 40, $0
	anim_wait 6
	anim_sound 0, 1, SFX_STOMP
	anim_obj BATTLE_ANIM_OBJ_KICK, 136, 44, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 44, $0
	anim_wait 6
	anim_sound 0, 1, SFX_STOMP
	anim_obj BATTLE_ANIM_OBJ_KICK, 136, 48, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 48, $0
	anim_wait 16
	anim_ret

BattleAnim_Roost:
	anim_2gfx BATTLE_ANIM_GFX_MISC, BATTLE_ANIM_GFX_SHINE
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, $1, $40
	anim_wait 16
.loop
	anim_call BattleAnimSub_RoostFeathers
	anim_wait 34
	anim_loop 2, .loop
	anim_wait 28
	anim_jump BattleAnimSub_Glimmer

BattleAnim_HiJumpKick:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $2, $0
	anim_if_param_equal $1, .alternate
	anim_wait 32
	anim_sound 0, 1, SFX_JUMP_KICK
	anim_obj BATTLE_ANIM_OBJ_KICK, 112, 72, $0
	anim_setobj $1, $2
	anim_wait 16
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_HIT, 136, 48, $0
	anim_wait 16
	anim_ret

.alternate:
	anim_wait 16
	anim_sound 0, 0, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_HIT, 44, 88, $0
	anim_wait 16
	anim_ret

BattleAnim_SignalBeam:
	anim_1gfx BATTLE_ANIM_GFX_GLOW
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
.loop
	anim_sound 0, 0, SFX_SPITE
	anim_obj BATTLE_ANIM_OBJ_SIGNAL_BEAM_R, 64, 92, $0
	anim_wait 4
	anim_sound 0, 0, SFX_SPITE
	anim_obj BATTLE_ANIM_OBJ_SIGNAL_BEAM_B, 64, 92, $0
	anim_wait 4
	anim_sound 0, 0, SFX_SPITE
	anim_obj BATTLE_ANIM_OBJ_SIGNAL_BEAM_R, 64, 92, $0
	anim_wait 4
	anim_sound 0, 0, SFX_SPITE
	anim_obj BATTLE_ANIM_OBJ_SIGNAL_BEAM_B, 64, 92, $0
	anim_wait 4
	anim_loop 4, .loop
	anim_wait 64
	anim_ret

BattleAnim_SuperFang:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $2, $0
	anim_wait 48
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $3
.loop
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_FANG, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_FANG, 136, 56, $0
	anim_wait 6
	anim_loop 3, .loop
	anim_ret

BattleAnim_WillOWisp:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WILL_O_WISP
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_WILL_O_WISP
	anim_1gfx BATTLE_ANIM_GFX_FIRE
	anim_bgp $1b
	anim_sound 6, 2, SFX_SLUDGE_BOMB
	anim_obj BATTLE_ANIM_OBJ_DRAGON_RAGE, 64, 92, $0
	anim_wait 40
	anim_sound 0, 0, SFX_CURSE
.loop
	anim_obj BATTLE_ANIM_OBJ_SACRED_FIRE, 132, 68, $0
	anim_wait 8
	anim_loop 4, .loop
	anim_wait 48
	anim_ret

BattleAnimSub_Fire:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_sound 0, 1, SFX_EMBER
.loop
	anim_obj BATTLE_ANIM_OBJ_BURNED, 136, 56, $10
	anim_obj BATTLE_ANIM_OBJ_BURNED, 136, 56, $90
	anim_wait 4
	anim_loop 4, .loop
	anim_wait 48
	anim_ret

BattleAnim_Ember:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_FIRE
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_EMBER, 64, 96, $12
	anim_wait 4
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_EMBER, 64, 100, $14
	anim_wait 4
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_EMBER, 64, 84, $13
	anim_wait 16
	anim_incobj 1
	anim_incobj 2
	anim_incobj 3
	anim_sound 0, 1, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_EMBER, 120, 68, $30
	anim_obj BATTLE_ANIM_OBJ_EMBER, 132, 68, $30
	anim_obj BATTLE_ANIM_OBJ_EMBER, 144, 68, $30
	anim_wait 32
	anim_ret

BattleAnim_FirePunch:
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_FIRE
	anim_obj BATTLE_ANIM_OBJ_PUNCH_SHAKE, 136, 56, $43
	anim_jump BattleAnimSub_Fire

BattleAnim_FireSpin:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_FIRE
.loop
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FIRE_SPIN, 64, 88, $4
	anim_wait 2
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FIRE_SPIN, 64, 96, $3
	anim_wait 2
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FIRE_SPIN, 64, 88, $3
	anim_wait 2
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FIRE_SPIN, 64, 96, $4
	anim_wait 2
	anim_loop 2, .loop
	anim_wait 96
	anim_ret

BattleAnim_DragonRage:
	anim_1gfx BATTLE_ANIM_GFX_FIRE
.loop
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_DRAGON_RAGE, 64, 92, $0
	anim_wait 3
	anim_loop 16, .loop
	anim_wait 64
	anim_ret

BattleAnim_Flamethrower:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_FIRE
	anim_setvar 5 ; starting Y sine phase
.loop
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FLAMETHROWER_ALT, 60, 86, $0
	anim_wait 3
	anim_incvar
	anim_incvar
	anim_obj BATTLE_ANIM_OBJ_FLAMETHROWER_ALT, 60, 86, $0
	anim_wait 3
	anim_incvar
	anim_incvar
	anim_loop 16, .loop
	anim_wait 16
	anim_ret

BattleAnim_FireBlast:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_FIRE
.loop1
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 64, 88, $7
	anim_wait 6
	anim_loop 10, .loop1
.loop2
	anim_sound 0, 1, SFX_EMBER
	anim_wait 8
	anim_loop 10, .loop2
	anim_incobj 1
	anim_incobj 2
	anim_incobj 3
	anim_incobj 4
	anim_incobj 5
	anim_incobj 6
	anim_incobj 7
	anim_incobj 8
	anim_incobj 9
	anim_incobj 10
	anim_wait 2
	anim_sound 0, 1, SFX_EMBER
.loop3
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 132, 52, $1
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 132, 52, $2
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 132, 52, $3
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 132, 52, $4
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 132, 52, $5
	anim_wait 10
	anim_loop 6, .loop3
	anim_wait 32
	anim_ret

BattleAnim_IcePunch:
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_ICE
	anim_obj BATTLE_ANIM_OBJ_PUNCH_SHAKE, 136, 56, $43
	; fallthrough

BattleAnimSub_Ice:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_ICE
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE, 128, 42, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE, 144, 70, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE, 120, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE, 152, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE, 144, 42, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE, 128, 70, $0
	anim_wait 32
	anim_ret

BattleAnim_Moonblast:
	anim_4gfx BATTLE_ANIM_GFX_GLOBE, BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_GLOW, BATTLE_ANIM_GFX_SHINE
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_MOON
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_MOON
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_MOONSHINE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $4, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED, $0, $4, $0
	anim_clearopponenthud
	anim_bgp $1b
	anim_sound 0, 1, SFX_GAME_FREAK_LOGO_GS
	anim_obj BATTLE_ANIM_OBJ_RISING_MOON, 90, 84, $30
	anim_wait 40
.loop
	anim_obj BATTLE_ANIM_OBJ_RISING_SPARKLE, 44, 108, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_RISING_SPARKLE, 36, 108, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_RISING_SPARKLE, 52, 108, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_RISING_SPARKLE, 28, 108, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_RISING_SPARKLE, 60, 108, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_RISING_SPARKLE, 20, 108, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_RISING_SPARKLE, 68, 108, $6
	anim_wait 2
	anim_loop 4, .loop
	anim_wait 8
	anim_sound 0, 1, SFX_GIGA_DRAIN
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON, 48, 96, $4
	anim_wait 16
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_MOONSHINE
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_sound 0, 0, SFX_METRONOME
	anim_obj BATTLE_ANIM_OBJ_GLIMMER_YFIX, 132, 28, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER_YFIX, 112, 60, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER_YFIX, 144, 68, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 148, 32, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 116, 64, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 148, 64, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 116, 32, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 132, 48, $0
	anim_wait 32
	anim_ret

BattleAnim_DisarmVoice:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_2gfx BATTLE_ANIM_GFX_HEARTS, BATTLE_ANIM_GFX_PSYCHIC
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_battlergfx_2row
.loop
	anim_sound 0, 0, SFX_ATTRACT
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_HEART, 64, 88, $4
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_HEART, 64, 80, $4
	anim_obj BATTLE_ANIM_OBJ_WAVE, 64, 88, $2
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_HEART, 64, 96, $4
	anim_wait 6
	anim_loop 3, .loop
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, $1, $0
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_wait 32
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GRAY
	; fallthrough

BattleAnim_ShowMon_1:
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_incobj 1
	anim_wait 1
	anim_ret

BattleAnim_PlayRough:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_sound 6, 2, SFX_THROW_BALL
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_call BattleAnimSub_SpeedLines
	anim_3gfx BATTLE_ANIM_GFX_STARS, BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_HEARTS
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $55, $2, $0
.loop
	anim_sound 0, 1, SFX_BONE_CLUB
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 128, 48, $28
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 128, 48, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HEART_BURST, 144, 64, $5c
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 144, 64, $10
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 144, 64, $0
	anim_wait 3
	anim_sound 0, 1, SFX_DOUBLESLAP
	anim_obj BATTLE_ANIM_OBJ_HEART_BURST, 120, 52, $e8
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 120, 52, $9c
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 120, 52, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 152, 48, $d0
	anim_wait 3
	anim_sound 6, 2, SFX_SLUDGE_BOMB
	anim_obj BATTLE_ANIM_OBJ_HEART_BURST, 152, 48, $1c
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 152, 48, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $50
	anim_wait 3
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HEART_BURST, 136, 56, $dc
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 128, 48, $90
	anim_loop 2, .loop
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_IceBeam:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_ICE
	anim_1gfx BATTLE_ANIM_GFX_ICE
.loop
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE_BEAM, 64, 92, $4
	anim_wait 4
	anim_loop 5, .loop
	anim_obj BATTLE_ANIM_OBJ_ICE_BUILDUP, 136, 74, $10
.loop2
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE_BEAM, 64, 92, $4
	anim_wait 4
	anim_loop 15, .loop2
	anim_wait 48
	anim_sound 0, 1, SFX_SHINE
	anim_wait 8
	anim_sound 0, 1, SFX_SHINE
	anim_wait 8
	anim_ret

BattleAnim_Blizzard:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_ICE
	anim_1gfx BATTLE_ANIM_GFX_ICE
.loop
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_BLIZZARD, 64, 88, $63
	anim_wait 2
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_BLIZZARD, 64, 80, $64
	anim_wait 2
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_BLIZZARD, 64, 96, $63
	anim_wait 2
	anim_loop 3, .loop
	anim_1gfx BATTLE_ANIM_GFX_ICE
	anim_bgeffect BATTLE_BG_EFFECT_WHITE_HUES, $0, $8, $0
	anim_wait 32
	anim_obj BATTLE_ANIM_OBJ_ICE_BUILDUP, 136, 74, $10
	anim_wait 128
	anim_sound 0, 1, SFX_SHINE
	anim_wait 8
	anim_sound 0, 1, SFX_SHINE
	anim_wait 24
	anim_ret

BattleAnim_Bubblebeam:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_BUBBLE
	anim_1gfx BATTLE_ANIM_GFX_BUBBLE_SOUR
.loop
	anim_sound 16, 2, SFX_BUBBLEBEAM
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SOUR, 64, 92, $92
	anim_wait 6
	anim_sound 16, 2, SFX_BUBBLEBEAM
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SOUR, 64, 92, $b3
	anim_wait 6
	anim_sound 16, 2, SFX_BUBBLEBEAM
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SOUR, 64, 92, $f4
	anim_wait 8
	anim_loop 3, .loop
	anim_wait 64
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_START_WATER, $0, BG_EFFECT_TARGET, $0
	anim_wait 1
	anim_call BattleAnim_UserObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_WATER, $1c, $0, $0
	anim_wait 19
	anim_call BattleAnim_ShowMon_1
	anim_bgeffect BATTLE_BG_EFFECT_END_WATER, $0, $0, $0
	anim_wait 8
	anim_ret

BattleAnim_WaterGun:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WATER
	anim_bgeffect BATTLE_BG_EFFECT_START_WATER, $0, BG_EFFECT_TARGET, $0
	anim_1gfx BATTLE_ANIM_GFX_WATER
	anim_call BattleAnim_UserObj_2Row
	anim_sound 16, 2, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_WATER_GUN, 64, 88, $0
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_WATER_GUN, 64, 76, $0
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_WATER_GUN, 64, 82, $0
	anim_wait 24
	anim_bgeffect BATTLE_BG_EFFECT_WATER, $1c, $0, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_WATER, $8, $0, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_WATER, $30, $0, $0
	anim_wait 32
	anim_call BattleAnim_ShowMon_1
	anim_bgeffect BATTLE_BG_EFFECT_END_WATER, $0, $0, $0
	anim_wait 16
	anim_ret

BattleAnim_HydroPump:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WATER
	anim_2gfx BATTLE_ANIM_GFX_WATER, BATTLE_ANIM_GFX_WATER_BALL
	anim_battlergfx_1row
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $2, $0
.loop
	anim_sound 0, 1, SFX_AEROBLAST
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP_SHOT, 64, 88, $6
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP_SHOT, 64, 88, $6
	anim_wait 1
	anim_loop 14, .loop
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_2ROW, $0, BG_EFFECT_USER, $0
	anim_wait 2
	anim_bgeffect BATTLE_BG_EFFECT_NIGHT_SHADE, $0, BG_EFFECT_TARGET, $8
	anim_sound 0, 1, SFX_HYDRO_PUMP
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 132, 72, $3a
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 124, 72, $3a
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 140, 72, $3a
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 116, 72, $3a
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 148, 72, $3a
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 108, 72, $3a
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 156, 72, $3a
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_NIGHT_SHADE
	anim_call BattleAnim_ShowMon_1
	anim_wait 16
	anim_ret

BattleAnim_Surf:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WATER
	anim_1gfx BATTLE_ANIM_GFX_BUBBLE
	anim_bgeffect BATTLE_BG_EFFECT_SURF, $0, $0, $0
	anim_obj BATTLE_ANIM_OBJ_SURF, 11, 0,  13, 0, $8
	anim_sound 0, 1, SFX_SURF
	anim_wait 112
	anim_incobj 1
	anim_wait 56
	anim_ret

BattleAnim_VineWhip:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_1gfx BATTLE_ANIM_GFX_WHIP
	anim_sound 0, 1, SFX_VINE_WHIP
	anim_obj BATTLE_ANIM_OBJ_VINE_WHIP2, 116, 52, $80
	anim_wait 4
	anim_sound 0, 1, SFX_VINE_WHIP
	anim_obj BATTLE_ANIM_OBJ_VINE_WHIP1, 128, 60, $0
	anim_wait 4
	anim_incobj 1
	anim_wait 4
	anim_ret

BattleAnim_LeechSeed:
	anim_1gfx BATTLE_ANIM_GFX_PLANT
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_obj BATTLE_ANIM_OBJ_LEECH_SEED, 48, 80, $20
	anim_wait 8
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_obj BATTLE_ANIM_OBJ_LEECH_SEED, 48, 80, $30
	anim_wait 8
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_obj BATTLE_ANIM_OBJ_LEECH_SEED, 48, 80, $28
	anim_wait 32
	anim_sound 0, 1, SFX_CHARGE
	anim_wait 128
	anim_ret

BattleAnim_SeedBomb:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_2gfx BATTLE_ANIM_GFX_PLANT, BATTLE_ANIM_GFX_EXPLOSION
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_obj ANIM_OBJ_SEED_BOMB, 56, 72, $20
	anim_wait 8
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_obj ANIM_OBJ_SEED_BOMB, 48, 72, $30
	anim_wait 8
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_obj ANIM_OBJ_SEED_BOMB, 64, 72, $28
	anim_wait 8
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_obj ANIM_OBJ_SEED_BOMB, 48, 72, $20
	anim_wait 8
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_obj ANIM_OBJ_SEED_BOMB, 56, 72, $30
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $3
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $2, $0
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 136, 56, $0
	anim_wait 8
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 130, 68, $0
	anim_wait 8
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 134, 50, $0
	anim_wait 8
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 132, 54, $0
	anim_wait 8
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 136, 62, $0
	anim_wait 24
	anim_ret

BattleAnim_MeteorMash:
	anim_3gfx BATTLE_ANIM_GFX_STARS, BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_WATER
	anim_bgp $1b
	anim_sound 0, 1, SFX_MORNING_SUN
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 64
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $28, $2, $0
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_LONG_PUNCH, 136, 56, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $28
	anim_wait 3
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $5c
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $10
	anim_wait 3
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $e8
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $9c
	anim_wait 3
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $d0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $1c
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $50
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $dc
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $90
	anim_wait 32
	anim_ret

BattleAnim_DrainPunch:
	anim_setobjpal PAL_BATTLE_OB_GREEN, PAL_BTLCUSTOM_PEACH
	anim_3gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_SHINE
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_LONG_PUNCH, 136, 52, $0
	anim_wait 16
.loop
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB_2, 128, 48, $2
	anim_wait 2
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB_2, 136, 64, $3
	anim_wait 3
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB_2, 136, 32, $4
	anim_wait 2
	anim_loop 5, .loop
	anim_incobj 1
	anim_wait 32
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PEACH
	anim_call BattleAnimSub_Glimmer
	anim_ret

BattleAnim_Absorb:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_GREEN
	anim_2gfx BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_SHINE
	anim_call SappingStub
	anim_wait 36
	anim_call BattleAnimSub_Glimmer
	anim_ret

BattleAnim_ShadowPunch:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	; the lunge scrolls whole rows: hold the target still as an object meanwhile
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_sound 0, 0, SFX_CURSE
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 6
	anim_call BattleAnim_ShowMon_0
	anim_wait 2
	anim_bgp $1b
	anim_wait 8
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_PUNCH_SHAKE, 136, 56, $43
	anim_wait 16
	anim_bgp $e4
	anim_wait 4
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 8
	anim_ret

BattleAnim_Astonish:
	anim_2gfx BATTLE_ANIM_GFX_SHINE, BATTLE_ANIM_GFX_MISC_2
	anim_battlergfx_2row
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WATER
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, BG_EFFECT_TARGET, $0
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 1
	anim_clearobjs
	anim_wait 1
	anim_battlergfx_2row
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, BG_EFFECT_USER, $0
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, BG_EFFECT_TARGET, $0
	anim_sound 0, 0, SFX_RAGE
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 136, 48, $0
	anim_obj BATTLE_ANIM_OBJ_DROPLET_R, 146, 52, $38
	anim_obj BATTLE_ANIM_OBJ_DROPLET_L, 126, 52, $28
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_ret

BattleAnim_EnergyBall:
	anim_3gfx BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_EGG, BATTLE_ANIM_GFX_EXPLOSION
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, BG_EFFECT_USER, $40
	anim_sound 6, 3, SFX_GIGA_DRAIN
	anim_obj BATTLE_ANIM_OBJ_ABSORB_CENTER, 48, 84, $0
	anim_obj BATTLE_ANIM_OBJ_SOLAR_BEAM_CHARGE, 48, 84, $0
	anim_obj BATTLE_ANIM_OBJ_SOLAR_BEAM_CHARGE, 48, 84, $8
	anim_obj BATTLE_ANIM_OBJ_SOLAR_BEAM_CHARGE, 48, 84, $10
	anim_obj BATTLE_ANIM_OBJ_SOLAR_BEAM_CHARGE, 48, 84, $18
	anim_obj BATTLE_ANIM_OBJ_SOLAR_BEAM_CHARGE, 48, 84, $20
	anim_obj BATTLE_ANIM_OBJ_SOLAR_BEAM_CHARGE, 48, 84, $28
	anim_obj BATTLE_ANIM_OBJ_SOLAR_BEAM_CHARGE, 48, 84, $30
	anim_obj BATTLE_ANIM_OBJ_SOLAR_BEAM_CHARGE, 48, 84, $38
	anim_wait 64
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_WHITE, $0, $4, $2
	anim_wait 64
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_call BattleAnim_ShowMon_0
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj BATTLE_ANIM_OBJ_ENERGY_BALL, 64, 92, $10
	anim_wait 36
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_ShellSmash:
	anim_3gfx BATTLE_ANIM_GFX_REFLECT, BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_ROCKS
	anim_bgeffect BATTLE_BG_EFFECT_RETURN_MON, $0, BG_EFFECT_USER, $0
	anim_wait 6
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SHELL_SMASH_SHELL, 48, 106, $0
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $58, $2, $0
	anim_sound 0, 0, SFX_OUTRAGE
	anim_wait 72
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $6, $0
	anim_incbgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_bgeffect BATTLE_BG_EFFECT_ENTER_MON, $0, BG_EFFECT_USER, $0
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_SHELL_SMASH_HIT, 48, 106, $0
	anim_obj BATTLE_ANIM_OBJ_SHELL_SMASH_DEBRIS, 48, 106, $5c
	anim_obj BATTLE_ANIM_OBJ_SHELL_SMASH_DEBRIS, 48, 106, $e8
	anim_obj BATTLE_ANIM_OBJ_SHELL_SMASH_DEBRIS, 48, 106, $d0
	anim_obj BATTLE_ANIM_OBJ_SHELL_SMASH_DEBRIS, 48, 106, $50
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING, $0, BG_EFFECT_USER, $40
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_ShadowClaw:
	anim_2gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_SPEED
	anim_obp0 $ef
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_BLACK_HUES, $0, $8, $0
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_DOWN_LEFT, 144, 48, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_DOWN_LEFT, 140, 44, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_DOWN_LEFT, 136, 40, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_RED_STAR, 136, 56, $5c
	anim_obj BATTLE_ANIM_OBJ_RED_STAR, 136, 56, $e8
	anim_obj BATTLE_ANIM_OBJ_RED_STAR, 136, 56, $d0
	anim_obj BATTLE_ANIM_OBJ_RED_STAR, 136, 56, $50
	anim_wait 32
	anim_ret

BattleAnim_RazorLeaf:
	anim_1gfx BATTLE_ANIM_GFX_PLANT
	anim_sound 0, 0, SFX_VINE_WHIP
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $28
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $5c
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $10
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $e8
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $9c
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $d0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $1c
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $50
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $dc
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 48, 80, $90
	anim_wait 80
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 3
	anim_wait 2
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 5
	anim_wait 2
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 7
	anim_wait 2
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 9
	anim_wait 2
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 1
	anim_wait 2
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 2
	anim_wait 2
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 4
	anim_wait 2
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 6
	anim_wait 2
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 8
	anim_wait 2
	anim_sound 16, 2, SFX_VINE_WHIP
	anim_incobj 10
	anim_wait 64
	anim_ret

BattleAnim_ShadowSneak:
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_ANGELS
	anim_bgp $f8
	anim_obp0 $ef
	anim_sound 6, 2, SFX_WHIRLWIND
	anim_obj BATTLE_ANIM_OBJ_DESTINY_BOND, 44, 120, $2
	anim_wait 48
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 120, 38, $0
	anim_wait 4
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 148, 46, $0
	anim_wait 4
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 114, 54, $0
	anim_wait 4
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 124, 42, $0
	anim_wait 4
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 134, 58, $0
	anim_wait 32
	anim_ret

BattleAnim_IronBash:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BLUE
	anim_1gfx BATTLE_ANIM_GFX_REFLECT
	anim_obp0 $0
	anim_sound 0, 0, SFX_RAGE
	anim_call BattleAnim_TargetObj_1Row
	anim_call BattleAnimSub_Metallic
	anim_call BattleAnim_ShowMon_0
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_resetobp0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
.loop
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 132, 40, $0
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 140, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 132, 56, $0
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 124, 48, $0
	anim_wait 8
	anim_loop 3, .loop
	anim_ret

BattleAnim_LeafBlade:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_2gfx BATTLE_ANIM_GFX_PLANT, BATTLE_ANIM_GFX_CUT
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 152, 40, $0
	anim_call BattleAnim_LeavesStub
	anim_wait 32
	anim_ret

BattleAnim_Solarbeam:
	anim_if_param_equal $0, .FireSolarBeam
	; charge turn
	anim_2gfx BATTLE_ANIM_GFX_SHINE, BATTLE_ANIM_GFX_SPEED
	anim_sound 0, 0, SFX_MORNING_SUN
.loop
	anim_obj BATTLE_ANIM_OBJ_MORNING_SUN, 16, 48, $88
	anim_wait 6
	anim_loop 5, .loop
	anim_wait 24
	anim_sound 0, 0, SFX_SWORDS_DANCE
	anim_jump BattleAnim_SubFocusingAnim

.FireSolarBeam
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PEACH
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_call BattleAnimSub_Glimmer2
	anim_wait 24
	anim_1gfx BATTLE_ANIM_GFX_BEAM
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_call BattleAnimSub_Beam
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PEACH
	anim_ret

BattleAnim_Thunderpunch:
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_LIGHTNING
	anim_obj BATTLE_ANIM_OBJ_PUNCH_SHAKE, 136, 56, $43
BattleAnim_Thunderpunch_Stub:
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $2
	anim_sound 0, 1, SFX_THUNDER
	anim_obj BATTLE_ANIM_OBJ_THUNDER_RIGHT, 152, 68, $0
	anim_wait 64
	anim_ret

BattleAnim_Thundershock:
	anim_2gfx BATTLE_ANIM_GFX_LIGHTNING, BATTLE_ANIM_GFX_EXPLOSION
	anim_obj BATTLE_ANIM_OBJ_THUNDERSHOCK_BALL, 136, 56, $2
	anim_wait 16
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_obj BATTLE_ANIM_OBJ_SPARKS_CIRCLE, 136, 56, $0
	anim_wait 96
	anim_ret

BattleAnim_Thunderbolt:
	anim_2gfx BATTLE_ANIM_GFX_LIGHTNING, BATTLE_ANIM_GFX_EXPLOSION
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_THUNDERBOLT_BALL, 132, 52, $2
	anim_wait 16
	anim_obj BATTLE_ANIM_OBJ_SPARKS_CIRCLE_BIG, 132, 52, $0
.loop
	anim_sound 0, 1, SFX_THUNDERBOLT
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $7, $6
	anim_wait 68
	anim_loop 2, .loop
	anim_ret

BattleAnim_PowerGem:
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_bgp $1b
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_METRONOME
	anim_obj ANIM_OBJ_POWER_GEM, 46, 88, $0
	anim_wait 1
	anim_obj ANIM_OBJ_POWER_GEM, 24, 90, $0
	anim_wait 1
	anim_obj ANIM_OBJ_POWER_GEM, 36, 72, $0
	anim_wait 1
	anim_obj ANIM_OBJ_POWER_GEM, 44, 112, $0
	anim_wait 1
	anim_obj ANIM_OBJ_POWER_GEM, 30, 106, $0
	anim_wait 1
	anim_obj ANIM_OBJ_POWER_GEM, 64, 104, $0
	anim_wait 1
	anim_obj ANIM_OBJ_POWER_GEM, 54, 68, $0
	anim_wait 1
	anim_obj ANIM_OBJ_POWER_GEM, 72, 82, $0
	anim_wait 80
	anim_sound 0, 1, SFX_SHINE
	anim_incobj  8
	anim_wait 2
	anim_incobj  7
	anim_wait 2
	anim_sound 0, 1, SFX_SHINE
	anim_incobj  6
	anim_wait 4
	anim_sound 0, 1, SFX_SHINE
	anim_incobj  4
	anim_wait 2
	anim_incobj  1
	anim_wait 2
	anim_sound 0, 1, SFX_SHINE
	anim_incobj  3
	anim_wait 2
	anim_incobj  5
	anim_wait 2
	anim_sound 0, 1, SFX_SHINE
	anim_incobj  2
	anim_wait 34
	anim_ret

BattleAnim_ThunderWave:
	anim_1gfx BATTLE_ANIM_GFX_LIGHTNING
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $3
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_obj BATTLE_ANIM_OBJ_THUNDER_WAVE, 136, 56, $0
	anim_wait 20
	anim_bgp $1b
	anim_incobj 1
	anim_wait 96
	anim_ret

BattleAnim_MilkDrink:
	anim_2gfx BATTLE_ANIM_GFX_MISC, BATTLE_ANIM_GFX_BUBBLE
	anim_obj BATTLE_ANIM_OBJ_MILK_DRINK, 74, 104, $0
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, BG_EFFECT_USER, $40
	anim_sound 0, 0, SFX_MILK_DRINK
	anim_jump BattleAnimSub_SoftboiledHeal

BattleAnim_Thunder:
	anim_1gfx BATTLE_ANIM_GFX_LIGHTNING
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $20
	anim_sound 0, 1, SFX_THUNDER
	anim_obj BATTLE_ANIM_OBJ_THUNDER_LEFT, 120, 68, $0
	anim_wait 16
	anim_sound 0, 1, SFX_THUNDER
	anim_obj BATTLE_ANIM_OBJ_THUNDER_RIGHT, 152, 68, $0
	anim_wait 16
	anim_sound 0, 1, SFX_THUNDER
	anim_obj BATTLE_ANIM_OBJ_THUNDER_CENTER, 136, 68, $0
	anim_wait 48
	anim_ret

BattleAnim_AirSlash:
	anim_2gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_WHIP
	anim_resetobp0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $0a, $2, $0
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 152, 40, $0
	anim_obj BATTLE_ANIM_OBJ_AIR_SLASH, 144, 40, $28
	anim_obj BATTLE_ANIM_OBJ_AIR_SLASH, 152, 48, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_AIR_SLASH, 136, 48, $28
	anim_obj BATTLE_ANIM_OBJ_AIR_SLASH, 144, 56, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_AIR_SLASH, 128, 56, $28
	anim_obj BATTLE_ANIM_OBJ_AIR_SLASH, 136, 64, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_AIR_SLASH, 120, 64, $28
	anim_obj BATTLE_ANIM_OBJ_AIR_SLASH, 128, 72, $8
	anim_wait 32
	anim_ret

BattleAnim_Gust:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BROWN
	anim_2gfx BATTLE_ANIM_GFX_WIND, BATTLE_ANIM_GFX_HIT
.loop
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_GUST, 136, 72, $0
	anim_wait 6
	anim_loop 9, .loop
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 144, 64, $18
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 128, 32, $18
	anim_wait 16
	anim_ret

BattleAnim_ThroatChop:
	anim_call BattleAnim_InvertScreenColoursSub
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_GRAY
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_3gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_CHOP, BATTLE_ANIM_GFX_HIT
 	anim_sound 0, 1, SFX_MEGA_PUNCH
 	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $58, $1, $0
 	anim_obj BATTLE_ANIM_OBJ_CROSS_CHOP1, 128, 48, $28
 	anim_obj BATTLE_ANIM_OBJ_CROSS_CHOP2, 142, 48, $38
 	anim_setobj $1, $2
 	anim_setobj $2, $2
 	anim_wait 48
 	anim_clearobjs
 	anim_obj BATTLE_ANIM_OBJ_CROSS_CHOP1, 116, 36, $8
 	anim_obj BATTLE_ANIM_OBJ_CROSS_CHOP2, 154, 36, $18
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $58, $2, $0
	anim_setobj $3, $3
 	anim_setobj $4, $3
	anim_sound 0, 1, SFX_VICEGRIP
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $10
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 150, 38, $0
 	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_RIGHT, 120, 38, $0
 	anim_wait 32
 	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GRAY
 	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_BLUE
	anim_ret

BattleAnim_IronDukes:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_if_param_equal $1, .alternate
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $2, $0
	anim_wait 48
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $3
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 144, 48, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 144, 48, $0
	anim_wait 8
	anim_ret

.alternate:
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $2, $0
	anim_wait 48
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $3
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 120, 64, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 120, 64, $0
	anim_wait 8
	anim_ret

BattleAnim_Explosion:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_EXPLOSION
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $4, $10
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $24
	anim_if_param_equal $1, .loop
	anim_call BattleAnimSub_Explosion2
	anim_wait 16
	anim_ret

.loop
	anim_call BattleAnimSub_Explosion1
	anim_wait 5
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_loop 2, .loop
	anim_wait 16
	anim_ret

BattleAnim_Acid:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_ACID
	anim_1gfx BATTLE_ANIM_GFX_POISON
	anim_call BattleAnimSub_Acid
	anim_obj BATTLE_ANIM_OBJ_POISON_DROPLET, 128, 36, $11
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_POISON_DROPLET, 144, 36, $0f
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_POISON_DROPLET, 124, 36, $11
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_POISON_DROPLET, 148, 36, $0f
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_POISON_DROPLET, 120, 36, $11
	anim_wait 48
	anim_ret

BattleAnim_RockBlast:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BROWN
	anim_2gfx BATTLE_ANIM_GFX_ROCKS, BATTLE_ANIM_GFX_HIT
	anim_sound 6, 2, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_ROCK_BLAST, 64, 92, $4
	anim_wait 16
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 128, 56, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 56, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 56, $e8
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 56, $d0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 56, $50
	anim_wait 32
	anim_ret

BattleAnim_StoneEdge:
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_ROCKS
	anim_sound 0, 0, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 156, 64, $8
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 152, 64, $8
	anim_wait 1
	anim_sound 0, 0, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 128, 64, $8
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 108, 64, $8
	anim_wait 1
	anim_sound 0, 0, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 112, 64, $8
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 148, 64, $8
	anim_wait 1
	anim_sound 0, 0, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 118, 64, $8
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 136, 64, $8
	anim_wait 1
	anim_sound 0, 0, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 116, 64, $8
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE_STILL, 144, 64, $8
	anim_wait 32
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 156, 64, $8
	anim_wait 2
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $55, $1, $0
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 152, 64, $8
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 128, 64, $8
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 120, 40, $0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 108, 64, $8
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 112, 64, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 148, 64, $8
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 152, 48, $0
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 118, 64, $8
	anim_wait 2
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 136, 64, $8
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 116, 64, $8
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 136, 56, $0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_STONE_EDGE, 144, 64, $8
	anim_wait 32
	anim_ret

BattleAnim_Sing:
	anim_1gfx BATTLE_ANIM_GFX_NOISE
	anim_sound 16, 2, SFX_SING
.loop
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_AURORA
	anim_obj BATTLE_ANIM_OBJ_SING, 64, 92, $0
	anim_wait 8
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_obj BATTLE_ANIM_OBJ_SING, 64, 92, $1
	anim_wait 8
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BULK_UP
	anim_obj BATTLE_ANIM_OBJ_SING, 64, 92, $2
	anim_wait 8
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_obj BATTLE_ANIM_OBJ_SING, 64, 92, $0
	anim_wait 8
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PINK
	anim_obj BATTLE_ANIM_OBJ_SING, 64, 92, $2
	anim_wait 8
	anim_loop 4, .loop
	anim_wait 64
	anim_ret

BattleAnim_Acrobatics:
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT
	anim_battlergfx_1row
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_2ROW, $0, $0, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $0, $11, $4
.loop
	anim_sound 0, 0, SFX_SQUEAK
	anim_wait 8
	anim_loop 3, .loop
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_incbgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X
	anim_call BattleAnimSub_SpeedLines
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_wait 12
	anim_clearobjs
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 140, 44, $0
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 124, 60, $0
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 140, 60, $0
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 124, 44, $0
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 132, 52, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $a, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_wait 16
	anim_ret

BattleAnim_Poisonpowder:
BattleAnim_SleepPowder:
BattleAnim_StunSpore:
	anim_1gfx BATTLE_ANIM_GFX_POWDER
.loop
	anim_sound 0, 1, SFX_POWDER
	anim_obj BATTLE_ANIM_OBJ_POWDER, 104, 16, $0
	anim_wait 4
	anim_sound 0, 1, SFX_POWDER
	anim_obj BATTLE_ANIM_OBJ_POWDER, 136, 16, $0
	anim_wait 4
	anim_sound 0, 1, SFX_POWDER
	anim_obj BATTLE_ANIM_OBJ_POWDER, 112, 16, $0
	anim_wait 4
	anim_sound 0, 1, SFX_POWDER
	anim_obj BATTLE_ANIM_OBJ_POWDER, 128, 16, $0
	anim_wait 4
	anim_sound 0, 1, SFX_POWDER
	anim_obj BATTLE_ANIM_OBJ_POWDER, 120, 16, $0
	anim_wait 4
	anim_loop 2, .loop
	anim_wait 96
	anim_ret

BattleAnim_Spore:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_DRAGON_BREATH
	anim_3gfx BATTLE_ANIM_GFX_MUSHROOM, BATTLE_ANIM_GFX_POWDER, BATTLE_ANIM_GFX_SMOKE
	anim_sound 0, 1, SFX_JUMP_OVER_LEDGE
	anim_obj BATTLE_ANIM_OBJ_BALL_POOF_YFIX, 48, 88, $0
	anim_wait 12
	anim_obj BATTLE_ANIM_OBJ_MUSHROOM, 48, 88, $0
	anim_wait 32
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_SPORE
	anim_sound 0, 1, SFX_SWEET_SCENT_2
	anim_obj BATTLE_ANIM_OBJ_POWDER_SHOOT, 48, 88, $35
	anim_obj BATTLE_ANIM_OBJ_POWDER_SHOOT, 48, 88, $2b
	anim_obj BATTLE_ANIM_OBJ_POWDER_SHOOT, 48, 88, $39
	anim_obj BATTLE_ANIM_OBJ_POWDER_SHOOT, 48, 88, $27
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_wait 16
	anim_jump BattleAnim_StunSpore.loop

BattleAnim_HyperBeam:
	anim_1gfx BATTLE_ANIM_GFX_BEAM
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $30, $4, $10
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $40
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	; fallthrough

BattleAnimSub_Beam:
	anim_sound 0, 0, SFX_HYPER_BEAM
	anim_obj BATTLE_ANIM_OBJ_BEAM, 64, 92, $0
	anim_wait 4
	anim_sound 0, 0, SFX_HYPER_BEAM
	anim_obj BATTLE_ANIM_OBJ_BEAM, 80, 84, $0
	anim_wait 4
	anim_sound 0, 1, SFX_HYPER_BEAM
	anim_obj BATTLE_ANIM_OBJ_BEAM, 96, 76, $0
	anim_wait 4
	anim_sound 0, 1, SFX_HYPER_BEAM
	anim_obj BATTLE_ANIM_OBJ_BEAM, 112, 68, $0
	anim_obj BATTLE_ANIM_OBJ_BEAM_TIP, 126, 62, $0
	anim_wait 48
	anim_ret

BattleAnim_AuroraBeam:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_AURORA
	anim_1gfx BATTLE_ANIM_GFX_BEAM
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_wait 64
	anim_call BattleAnimSub_Beam
	anim_incobj 5
	anim_wait 64
	anim_ret

BattleAnim_FuryStrikes:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_2gfx BATTLE_ANIM_GFX_MISC, BATTLE_ANIM_GFX_HIT
	anim_sound 0, 1, SFX_KINESIS_2
	anim_obj BATTLE_ANIM_OBJ_ANGER, 72, 72, $0
	anim_wait 40
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT, 128, 40, $0
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT, 136, 56, $0
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT, 132, 48, $0
	anim_wait 8
	anim_ret

BattleAnim_Cut:
	anim_2gfx BATTLE_ANIM_GFX_REFLECT, BATTLE_ANIM_GFX_HIT
	anim_obp0 $0
	anim_sound 0, 0, SFX_RAGE
	anim_call BattleAnim_TargetObj_1Row
	anim_call BattleAnimSub_Metallic
	anim_call BattleAnim_ShowMon_0
	anim_resetobp0
	anim_call BattleAnim_TargetObj_1Row
	anim_1gfx BATTLE_ANIM_GFX_CUT
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 152, 40, $0
	anim_wait 24
	anim_jump BattleAnim_ShowMon_0

BattleAnim_Slash:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_CUT
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 19, 0,  5, 0, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 18, 4,  4, 4, $0
	anim_wait 32
	anim_ret

BattleAnim_BulletPunch:
	anim_1gfx BATTLE_ANIM_GFX_HIT_3
	anim_call BattleAnim_UserObj_1Row
	anim_resetobp0
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_obj BATTLE_ANIM_OBJ_BULLET_PUNCH, 140, 44, $0
	anim_sound 0, 1, SFX_TACKLE
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_BULLET_PUNCH, 112, 46, $0
	anim_sound 0, 1, SFX_TACKLE
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_BULLET_PUNCH, 150, 60, $0
	anim_sound 0, 1, SFX_TACKLE
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_BULLET_PUNCH, 120, 30, $0
	anim_sound 0, 1, SFX_TACKLE
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_BULLET_PUNCH, 116, 64, $0
	anim_sound 0, 1, SFX_TACKLE
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_BULLET_PUNCH, 132, 68, $0
	anim_sound 0, 1, SFX_TACKLE
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_MachPunch:
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_sound 0, 0, SFX_MENU
	anim_call BattleAnimSub_SpeedLines
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 136, 56, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 16
	anim_ret

BattleAnim_Bite:
	anim_2gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_HIT
	anim_obj BATTLE_ANIM_OBJ_BITE, 136, 56, $98
	anim_obj BATTLE_ANIM_OBJ_BITE, 136, 56, $18
	anim_wait 8
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 144, 48, $18
	anim_wait 16
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 128, 64, $18
	anim_wait 8
	anim_ret

BattleAnim_Teleport:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_TELEPORT, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 3
	anim_incbgeffect BATTLE_BG_EFFECT_TELEPORT
	anim_call BattleAnim_ShowMon_0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $1, $0
	anim_call BattleAnimSub_WarpAway
	anim_wait 64
	anim_ret

BattleAnim_Fly:
	anim_if_param_equal $1, .turn1
	anim_if_param_equal $2, .miss
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 0, 1, SFX_WING_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 32
.miss:
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_ret

.turn1:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $1, $0
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_call BattleAnimSub_WarpAway
	anim_wait 64
	anim_ret

BattleAnim_GunkShot:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_PURPLE
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_setobjpal PAL_BATTLE_OB_BROWN, PAL_BTLCUSTOM_PURPLE
	anim_2gfx BATTLE_ANIM_GFX_WIND_BG, BATTLE_ANIM_GFX_POISON_2
	anim_bgeffect BATTLE_BG_EFFECT_BLACK_HUES, $0, $8, $0
	anim_obj BATTLE_ANIM_OBJ_GUNK_SHOT, 48, 96, $0
	anim_call BattleAnimSub_AgilityMinor
.loop
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_GUNK_SHOT_BUBBLES, 48, 88, $5c
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_GUNK_SHOT_BUBBLES, 48, 88, $e8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_GUNK_SHOT_BUBBLES, 48, 88, $d0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_GUNK_SHOT_BUBBLES, 48, 88, $50
	anim_wait 2
	anim_loop 6, .loop
	anim_wait 16
	anim_clearobjs
	anim_bgp $1b
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PSYCHO_BOOST_2
	anim_setobjpal PAL_BATTLE_OB_BROWN, PAL_BTLCUSTOM_PSYCHO_BOOST_2
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $4, $10
.loop2
	anim_sound 6, 2, SFX_BUBBLEBEAM
	anim_obj BATTLE_ANIM_OBJ_MUD_SHOT, 64, 92, $4
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_MUD_SHOT, 64, 92, $4
	anim_wait 4
	anim_sound 6, 2, SFX_BUBBLEBEAM
	anim_obj BATTLE_ANIM_OBJ_INK_SPLASH, 136, 56, $5c
	anim_obj BATTLE_ANIM_OBJ_INK_SPLASH, 136, 56, $e8
	anim_obj BATTLE_ANIM_OBJ_INK_SPLASH, 136, 56, $d0
	anim_obj BATTLE_ANIM_OBJ_INK_SPLASH, 136, 56, $50
	anim_obj BATTLE_ANIM_OBJ_MUD_SHOT, 64, 92, $4
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_MUD_SHOT, 64, 92, $4
	anim_wait 4
	anim_loop 4, .loop2
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_INK_SPLASH, 136, 56, $5c
	anim_obj BATTLE_ANIM_OBJ_INK_SPLASH, 136, 56, $e8
	anim_obj BATTLE_ANIM_OBJ_INK_SPLASH, 136, 56, $d0
	anim_obj BATTLE_ANIM_OBJ_INK_SPLASH, 136, 56, $50
	anim_wait 32
	anim_ret

BattleAnimSub_Sludge:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
.loop
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 132, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 116, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 148, 72, $0
	anim_wait 8
	anim_loop 3, .loop
	anim_wait 36
	anim_ret

BattleAnim_SlackOff:
BattleAnim_Recover:
	anim_2gfx BATTLE_ANIM_GFX_BUBBLE, BATTLE_ANIM_GFX_SHINE
	anim_sound 0, 0, SFX_SHARPEN
	anim_call BattleAnimSub_RecoveryParticles
	anim_wait 96
BattleAnimSub_RecoveryGlimmer:
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_jump BattleAnimSub_Glimmer2

BattleAnimSub_RecoveryParticles:
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, BG_EFFECT_USER, $40
	anim_obj BATTLE_ANIM_OBJ_RECOVER, 44, 88, $30
	anim_obj BATTLE_ANIM_OBJ_RECOVER, 44, 88, $31
	anim_obj BATTLE_ANIM_OBJ_RECOVER, 44, 88, $32
	anim_obj BATTLE_ANIM_OBJ_RECOVER, 44, 88, $33
	anim_obj BATTLE_ANIM_OBJ_RECOVER, 44, 88, $34
	anim_obj BATTLE_ANIM_OBJ_RECOVER, 44, 88, $35
	anim_obj BATTLE_ANIM_OBJ_RECOVER, 44, 88, $36
	anim_obj BATTLE_ANIM_OBJ_RECOVER, 44, 88, $37
	anim_ret

BattleAnimSub_Glimmer2:
	anim_sound 0, 0, SFX_METRONOME
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 44, 64, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 24, 96, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 56, 104, $0
	anim_wait 24
	anim_ret

BattleAnim_MegaDrain:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_GREEN
	anim_2gfx BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_SHINE
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MONS_TO_BLACK_REPEATING, $0, BG_EFFECT_TARGET, $10
	anim_obj BATTLE_ANIM_OBJ_ABSORB_CENTER, 44, 88, $0
	anim_call SappingStub
	anim_wait 120
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MONS_TO_BLACK_REPEATING
	anim_call BattleAnim_ShowMon_0
	anim_call BattleAnimSub_Glimmer
	anim_ret

SappingStub:
.loop
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 128, 48, $2
	anim_wait 2
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 136, 64, $3
	anim_wait 3
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 136, 32, $4
	anim_wait 1
	anim_loop 4, .loop
	anim_ret

BattleAnim_Softboiled:
	anim_2gfx BATTLE_ANIM_GFX_EGG, BATTLE_ANIM_GFX_BUBBLE
	anim_sound 0, 0, SFX_SWITCH_POKEMON
	anim_obj BATTLE_ANIM_OBJ_EGG, 44, 104, $6
	anim_wait 128
	anim_incobj 1
	anim_obj BATTLE_ANIM_OBJ_EGG, 76, 104, $b
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, BG_EFFECT_USER, $40
	anim_sound 0, 0, SFX_METRONOME
	;fallthrough

BattleAnimSub_SoftboiledHeal:
.loop
	anim_obj BATTLE_ANIM_OBJ_RECOVER, 44, 88, $20
	anim_wait 8
	anim_loop 8, .loop
	anim_wait 128
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_ret

BattleAnim_BulkUp:
	anim_2gfx BATTLE_ANIM_GFX_BULK_UP, BATTLE_ANIM_GFX_WIND
	anim_sound 0, 0, SFX_SQUEAK
	anim_obj BATTLE_ANIM_OBJ_BULK_UP, 48, 88, $0
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $08, $2, $0
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BULK_UP
	anim_sound 0, 0, SFX_HORN_ATTACK
	anim_wait 16
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GRAY
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $08, $2, $0
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BULK_UP
	anim_sound 0, 0, SFX_HORN_ATTACK
	anim_wait 24
	anim_clearobjs
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GRAY
	anim_sound 0, 0, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SWAGGER, 72, 88, $44
	anim_wait 32
	anim_ret

BattleAnim_FuryDrive:
	anim_1gfx BATTLE_ANIM_GFX_MISC
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $c0, $1, $0
	anim_sound 0, 0, SFX_KINESIS_2
	anim_obj BATTLE_ANIM_OBJ_ANGER, 72, 87, $0 ; 72 left right, 80 up down
	anim_wait 16
	anim_sound 0, 0, SFX_KINESIS_2
	anim_obj BATTLE_ANIM_OBJ_ANGER, 20, 100, $0
	anim_wait 16
	anim_sound 0, 0, SFX_KINESIS_2
	anim_obj BATTLE_ANIM_OBJ_ANGER, 43, 65, $0
	anim_wait 16
	anim_ret

BattleAnim_FocusEnergy:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT, $0, BG_EFFECT_USER, $40
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
.loop
	; fallthrough

BattleAnim_SubFocusingAnim:
.loop
	anim_sound 0, 0, SFX_SWORDS_DANCE
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 44, 108, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 36, 108, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 52, 108, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 28, 108, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 60, 108, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 20, 108, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 68, 108, $8
	anim_wait 2
	anim_loop 2, .loop
	anim_wait 8
	anim_incbgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING
	anim_jump BattleAnim_ShowMon_0

BattleAnim_DarkPulse:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_DARK_PULSE
	anim_1gfx BATTLE_ANIM_GFX_OBJECTS_2
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_WHIRLPOOL, $0, $0, $0
	anim_bgp $1b
	anim_sound 0, 1, SFX_SPITE
	anim_obj BATTLE_ANIM_OBJ_DARK_PULSE_E,  52, 92, $0
	anim_obj BATTLE_ANIM_OBJ_DARK_PULSE_SE, 48, 96, $8
	anim_obj BATTLE_ANIM_OBJ_DARK_PULSE_S,  44, 96, $10
	anim_obj BATTLE_ANIM_OBJ_DARK_PULSE_SW, 40, 96, $18
	anim_obj BATTLE_ANIM_OBJ_DARK_PULSE_W,  36, 92, $20
	anim_obj BATTLE_ANIM_OBJ_DARK_PULSE_NW, 40, 88, $28
	anim_obj BATTLE_ANIM_OBJ_DARK_PULSE_N,  44, 88, $30
	anim_obj BATTLE_ANIM_OBJ_DARK_PULSE_NE, 48, 88, $38
	anim_wait 96
	anim_incbgeffect BATTLE_BG_EFFECT_WHIRLPOOL
	anim_ret

BattleAnim_InvertScreenColoursSub:
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_EGG
	anim_sound 0, 0, SFX_RAGE
	anim_bgp $1b
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $2, $0
	anim_ret

BattleAnim_Avalanche:
	anim_setobjpal PAL_BATTLE_OB_BROWN, PAL_BTLCUSTOM_SNOW
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_SNOW
	anim_2gfx BATTLE_ANIM_GFX_ROCKS, ANIM_GFX_SMOKE_PUFF
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_Y, $c0, $1, $0
	anim_bgp $90
	anim_obj BATTLE_ANIM_OBJ_AVALANCHE_SMALL, 134, 250, $10
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SNOW_FALL, 110, 20, $12
	anim_wait 2
.loop
	anim_obj BATTLE_ANIM_OBJ_AVALANCHE_SMALL, 122, 250, $12
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SNOW_FALL, 142, 20, $0e
	anim_wait 2
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_AVALANCHE_BIG, 144, 250, $0e
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SNOW_FALL, 118, 20, $11
	anim_wait 2
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_AVALANCHE_SMALL, 154, 250, $0f
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SNOW_FALL, 130, 20, $10
	anim_wait 2
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_AVALANCHE_BIG, 118, 250, $11
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SNOW_FALL, 154, 20, $0f
	anim_wait 2
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_AVALANCHE_SMALL, 134, 250, $10
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SNOW_FALL, 110, 20, $12
	anim_wait 2
	anim_sound 0, 1, SFX_TACKLE
	anim_loop 4, .loop
	anim_wait 32
	anim_ret

BattleAnim_RockSlide:
	anim_call BattleAnim_RockSlideStub
	anim_wait 56
	anim_ret

BattleAnim_RockSlideStub:
	anim_1gfx BATTLE_ANIM_GFX_ROCKS
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 129, 64, $40
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_BIG_ROCK, 141, 68, $30
	anim_wait 4
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_Y, $80, $1, $0
.loop
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_obj BATTLE_ANIM_OBJ_BIG_ROCK, 123, 68, $30
	anim_wait 4
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 147, 64, $40
	anim_wait 4
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 117, 68, $30
	anim_wait 4
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 129, 64, $40
	anim_wait 4
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_obj BATTLE_ANIM_OBJ_BIG_ROCK, 141, 68, $30
	anim_wait 4
	anim_loop 4, .loop
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_wait 4
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_ret

BattleAnim_IcicleCrash:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_ICE
	anim_3gfx BATTLE_ANIM_GFX_HIT_2, BATTLE_ANIM_GFX_ICICLECRASH, BATTLE_ANIM_GFX_ICE
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_ICICLE_CRASH, 128, 250, $10
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ICICLE_CRASH, 120, 250, $10
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 128, 66, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $30, $2, $0
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 128, 66, $28
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 128, 66, $9c
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ICICLE_CRASH, 152, 250, $10
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 120, 66, $0
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 120, 66, $28
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 120, 66, $9c
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ICICLE_CRASH, 144, 250, $10
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 152, 66, $0
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 152, 66, $28
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 152, 66, $9c
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ICICLE_CRASH, 136, 250, $10
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 144, 66, $0
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 144, 66, $28
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 136, 56, $9c
	anim_wait 6
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 66, $0
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 136, 66, $28
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 136, 66, $9c
	anim_wait 32
	anim_ret

BattleAnim_IcicleSpear:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_ICE
	anim_3gfx BATTLE_ANIM_GFX_HORN, BATTLE_ANIM_GFX_ICE, BATTLE_ANIM_GFX_HIT
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_MEDIUM_HORN, 64, 92, $28
	anim_wait 12
	anim_obj BATTLE_ANIM_OBJ_MEDIUM_HORN, 56, 84, $28
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 136, 56, $28
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 136, 56, $10
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 136, 56, $9c
	anim_wait 12
	anim_obj BATTLE_ANIM_OBJ_MEDIUM_HORN, 52, 88, $28
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 128, 48, $0
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 128, 48, $28
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 128, 48, $10
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 128, 48, $9c
	anim_wait 12
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 132, 52, $0
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 132, 52, $28
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 132, 52, $10
	anim_obj BATTLE_ANIM_OBJ_ICE_SPLASH, 132, 52, $9c
	anim_wait 16
	anim_ret

BattleAnim_Wrap:
	anim_1gfx BATTLE_ANIM_GFX_ROPE
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_BIND, 132, 64, $0
	anim_wait 8
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_BIND, 132, 56, $0
	anim_wait 8
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_BIND, 132, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_BIND
	anim_incobj 1
	anim_incobj 2
	anim_incobj 3
	anim_wait 64
	anim_ret

BattleAnim_Confusion:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_UserObj_2Row
	anim_sound 0, 1, SFX_PSYCHIC
	anim_bgeffect BATTLE_BG_EFFECT_NIGHT_SHADE, $0, BG_EFFECT_TARGET, $8
	anim_wait 128
	anim_incbgeffect BATTLE_BG_EFFECT_NIGHT_SHADE
	anim_jump BattleAnim_ShowMon_1

BattleAnim_Earthquake:
	anim_1gfx BATTLE_ANIM_GFX_ROCKS
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $40
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $4, $10
.loop
	anim_sound 0, 1, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 72, $5c
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 72, $d0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 144, 72, $e8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 152, 72, $50
	anim_wait 4
	anim_loop 5, .loop
	anim_ret

BattleAnim_Growl:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_NOISE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_cry $0
.loop
	anim_call BattleAnimSub_Sound
	anim_wait 16
	anim_loop 3, .loop
	anim_wait 17
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING, $0, BG_EFFECT_TARGET, $40
	anim_wait 64
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 5
	anim_incobj 9
	anim_wait 8
	anim_ret

BattleAnim_Roar:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_NOISE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_cry $1
.loop
	anim_call BattleAnimSub_Sound
	anim_wait 16
	anim_loop 3, .loop
	anim_wait 16
	anim_if_param_equal $0, .done
	anim_bgeffect BATTLE_BG_EFFECT_REMOVE_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 64
.done
	anim_ret

BattleAnim_Supersonic:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_PSYCHIC
.loop
	anim_sound 6, 2, SFX_SUPERSONIC
	anim_obj BATTLE_ANIM_OBJ_WAVE, 64, 88, $2
	anim_wait 4
	anim_loop 10, .loop
	anim_wait 64
	anim_ret

BattleAnim_IceFang:
	anim_call BattleAnim_Bite
	anim_clearobjs
	anim_1gfx BATTLE_ANIM_GFX_ICE
	anim_jump BattleAnimSub_Ice

BattleAnim_Screech:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_PSYCHIC
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $8, $1, $20
	anim_sound 6, 2, SFX_SCREECH
.loop
	anim_obj BATTLE_ANIM_OBJ_WAVE, 64, 88, $2
	anim_wait 2
	anim_loop 2, .loop
	anim_wait 64
	anim_ret

BattleAnim_XScissor:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_1gfx BATTLE_ANIM_GFX_CUT
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 18, 0,  6, 0, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_RIGHT, 15, 0,  6, 0, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $58, $2, $0
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 18, 4,  5, 0, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_RIGHT, 14, 4,  5, 0, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $58, $2, $0
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 19, 0,  4, 0, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_RIGHT, 14, 0,  4, 0, $0
	anim_wait 32
	anim_sound 0, 1, SFX_VICEGRIP
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $10
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 18, 4,  5, 0, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_RIGHT, 14, 4,  5, 0, $0
	anim_wait 20
	anim_bgp $e4
	anim_ret

BattleAnim_ConfuseRay:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED, $0, $4, $0
	anim_obj BATTLE_ANIM_OBJ_CONFUSE_RAY, 64, 88, $0
	anim_obj BATTLE_ANIM_OBJ_CONFUSE_RAY, 64, 88, $80
	anim_obj BATTLE_ANIM_OBJ_CONFUSE_RAY, 64, 88, $88
	anim_obj BATTLE_ANIM_OBJ_CONFUSE_RAY, 64, 88, $90
	anim_obj BATTLE_ANIM_OBJ_CONFUSE_RAY, 64, 88, $98
	anim_obj BATTLE_ANIM_OBJ_CONFUSE_RAY, 64, 88, $a0
	anim_obj BATTLE_ANIM_OBJ_CONFUSE_RAY, 64, 88, $a8
	anim_obj BATTLE_ANIM_OBJ_CONFUSE_RAY, 64, 88, $b0
	anim_obj BATTLE_ANIM_OBJ_CONFUSE_RAY, 64, 88, $b8
.loop
	anim_sound 6, 2, SFX_WHIRLWIND
	anim_wait 16
	anim_loop 8, .loop
	anim_wait 32
	anim_ret

BattleAnim_Leer:
	anim_1gfx BATTLE_ANIM_GFX_BEAM
	; fallthrough

BattleAnimSub_EyeBeams:
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 6, 2, SFX_LEER
	anim_obj BATTLE_ANIM_OBJ_LEER, 72, 84, $0
	anim_obj BATTLE_ANIM_OBJ_LEER, 64, 80, $0
	anim_obj BATTLE_ANIM_OBJ_LEER, 88, 76, $0
	anim_obj BATTLE_ANIM_OBJ_LEER, 80, 72, $0
	anim_obj BATTLE_ANIM_OBJ_LEER, 104, 68, $0
	anim_obj BATTLE_ANIM_OBJ_LEER, 96, 64, $0
	anim_obj BATTLE_ANIM_OBJ_LEER, 120, 60, $0
	anim_obj BATTLE_ANIM_OBJ_LEER, 112, 56, $0
	anim_obj BATTLE_ANIM_OBJ_LEER_TIP, 130, 54, $0
	anim_obj BATTLE_ANIM_OBJ_LEER_TIP, 122, 50, $0
	anim_wait 16
	anim_ret

BattleAnim_Reflect:
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_REFLECT
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_REFLECT
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $6, $0
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $0
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $8
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $10
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $18
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $20
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $28
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $30
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $38
	anim_wait 20
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_wait 64
	anim_ret

BattleAnim_LightScreen:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_LIGHTSCREEN
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_REFLECT
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_FLASH
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $10
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $18
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $20
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $28
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $30
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $38
	anim_wait 64
	anim_ret

BattleAnim_LightScreen_Branch:
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $10
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $18
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $20
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $28
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $30
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $38
	anim_ret

BattleAnim_Amnesia:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_WATER
	anim_1gfx BATTLE_ANIM_GFX_STATUS
	anim_sound 0, 0, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_AMNESIA, 64, 80, $2
	anim_wait 16
	anim_obj BATTLE_ANIM_OBJ_AMNESIA, 68, 80, $1
	anim_wait 16
	anim_obj BATTLE_ANIM_OBJ_AMNESIA, 72, 80, $0
	anim_wait 64
	anim_ret

BattleAnim_TrickRoom:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PSYCHO_BOOST_2
	anim_1gfx BATTLE_ANIM_GFX_TRICK_ROOM
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $6, $0
	anim_bgeffect BATTLE_BG_EFFECT_PSYCHIC, $0, $0, $0
.loop
	anim_sound 0, 0, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 80, 72, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 156, 36, $0
	anim_wait 3
	anim_sound 0, 0, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 40, 24, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 140, 100, $0
	anim_wait 3
	anim_sound 0, 0, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 164, 64, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 48, 66, $0
	anim_wait 3
	anim_sound 0, 0, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 102, 86, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 150, 14, $0
	anim_wait 3
	anim_sound 0, 0, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 26, 80, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 12, 50, $0
	anim_wait 3
	anim_sound 0, 0, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 72, 30, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 110, 62, $0
	anim_wait 3
	anim_sound 0, 0, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 170, 94, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_TRICK_ROOM, 80, 104, $0
	anim_wait 3
	anim_loop 2, .loop
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_PSYCHIC
	anim_wait 4
	anim_ret

BattleAnim_Splash:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 0, 0, SFX_VICEGRIP
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN, $0, BG_EFFECT_USER, $0
	anim_wait 96
	anim_incbgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN
	anim_jump BattleAnim_ShowMon_0

BattleAnim_Dig:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BROWN
	anim_2gfx BATTLE_ANIM_GFX_SAND, BATTLE_ANIM_GFX_HIT
	anim_if_param_equal $0, .hit
	anim_if_param_equal $2, .fail
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_DIG, $0, BG_EFFECT_USER, $1
	anim_obj BATTLE_ANIM_OBJ_DIG_PILE, 72, 104, $0
.loop
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_DIG_SAND, 56, 104, $0
	anim_wait 16
	anim_loop 6, .loop
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 8
	anim_incbgeffect BATTLE_BG_EFFECT_DIG
	anim_jump BattleAnim_ShowMon_0

.hit
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 32
.fail
	anim_bgeffect BATTLE_BG_EFFECT_ENTER_MON, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_ret

BattleAnim_DrainKiss:
	anim_3gfx BATTLE_ANIM_GFX_OBJECTS, BATTLE_ANIM_GFX_ANGELS, BATTLE_ANIM_GFX_CHARGE
	anim_obj BATTLE_ANIM_OBJ_SWEET_KISS, 96, 40, $0
	anim_sound 0, 1, SFX_SWEET_KISS
	anim_wait 32
	anim_clearobjs
	anim_obj BATTLE_ANIM_OBJ_HEART_SHORT, 120, 40, $0
	anim_wait 8
.loop
	anim_sound 0, 1, SFX_SWEET_KISS_2
	anim_obj BATTLE_ANIM_OBJ_ABSORB_2, 128, 48, $2
	anim_wait 2
	anim_sound 0, 1, SFX_SWEET_KISS_2
	anim_obj BATTLE_ANIM_OBJ_ABSORB_2, 136, 64, $3
	anim_wait 3
	anim_sound 0, 1, SFX_SWEET_KISS_2
	anim_obj BATTLE_ANIM_OBJ_ABSORB_2, 136, 32, $4
	anim_wait 2
	anim_loop 5, .loop
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PINK
	anim_call BattleAnimSub_Glimmer2
	anim_ret

BattleAnim_StringShot:
	anim_1gfx BATTLE_ANIM_GFX_WEB
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_STRING_SHOT, 64, 80, $0
	anim_wait 4
	anim_sound 0, 1, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_STRING_SHOT, 132, 48, $1
	anim_wait 4
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_STRING_SHOT, 64, 88, $0
	anim_wait 4
	anim_sound 0, 1, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_STRING_SHOT, 132, 64, $1
	anim_wait 4
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_STRING_SHOT, 64, 84, $0
	anim_wait 4
	anim_sound 0, 1, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_STRING_SHOT, 132, 56, $2
	anim_wait 64
	anim_ret

BattleAnim_Tackle:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 48, $0
	anim_wait 8
	anim_jump BattleAnim_ShowMon_0

BattleAnim_BodyPress:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT
	anim_if_param_equal $1, BattleAnim_HiJumpKick
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $1, $0
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_sound 0, 0, SFX_OUTRAGE
	anim_call BattleAnim_DiveBomb_Branch
	anim_wait 32
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 43, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 53, $0
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_BodySlam:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN
	anim_wait 4
	anim_bgeffect BATTLE_BG_EFFECT_BODY_SLAM, $0, BG_EFFECT_USER, $0
	anim_wait 3
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 48, $0
	anim_wait 6
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 144, 48, $0
	anim_wait 3
	anim_jump BattleAnim_ShowMon_0

BattleAnim_Psyshock:
	anim_2gfx BATTLE_ANIM_GFX_SHINE, BATTLE_ANIM_GFX_CHARGE
	anim_call BattleAnim_UserObj_1Row
	anim_sound 0, 0, SFX_RAGE
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 44, 96, $0
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_sound 0, 1, SFX_PSYCHIC
	anim_bgeffect BATTLE_BG_EFFECT_TELEPORT, $0, $0, $0
.loop
	anim_obj ANIM_OBJ_PSYSHOCK, 136, 56, $38
	anim_wait 4
	anim_obj ANIM_OBJ_PSYSHOCK, 136, 56, $20
	anim_wait 4
	anim_obj ANIM_OBJ_PSYSHOCK, 136, 56, $8
	anim_wait 4
	anim_obj ANIM_OBJ_PSYSHOCK, 136, 56, $10
	anim_wait 4
	anim_obj ANIM_OBJ_PSYSHOCK, 136, 56, $28
	anim_wait 4
	anim_obj ANIM_OBJ_PSYSHOCK, 136, 56, $0
	anim_wait 4
	anim_obj ANIM_OBJ_PSYSHOCK, 136, 56, $18
	anim_wait 4
	anim_obj ANIM_OBJ_PSYSHOCK, 136, 56, $30
	anim_wait 4
	anim_loop 2, .loop
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_TELEPORT
	anim_jump BattleAnim_ShowMon_1

BattleAnim_FocusBlast:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GLOW_YELLOW
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_RED
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_GLOW_YELLOW
	anim_3gfx BATTLE_ANIM_GFX_VORTEX, BATTLE_ANIM_GFX_WIND_BG, BATTLE_ANIM_GFX_SWIRL
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_call BattleAnimSub_AgilityMinor
	anim_sound 0, 1, SFX_OUTRAGE
.loop
	anim_obj BATTLE_ANIM_OBJ_SWIRL_SHORT, 44, 96, $0
	anim_wait 8
	anim_loop 4, .loop
	anim_obj BATTLE_ANIM_OBJ_VORTEX, 44, 96, $0
	anim_wait 64
	anim_clearobjs
	anim_wait 1
	anim_2gfx BATTLE_ANIM_GFX_BIG_GLOW_CLEAR, BATTLE_ANIM_GFX_FOCUS_BLAST
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_FOCUS_BLAST, 64, 88, $12
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $10
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $2, $0
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_BIG_GLOW_CLEAR, 136, 48, $0
	anim_wait 40
	anim_ret

BattleAnimSub_AgilityMinor:
	anim_obj BATTLE_ANIM_OBJ_AGILITY_WIND_BG, 8, 24, $10
	anim_obj BATTLE_ANIM_OBJ_AGILITY_WIND_BG, 8, 48, $2
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_AGILITY_WIND_BG, 8, 56, $c
	anim_obj BATTLE_ANIM_OBJ_AGILITY_WIND_BG, 8, 80, $4
	anim_obj BATTLE_ANIM_OBJ_AGILITY_WIND_BG, 8, 104, $e
	anim_ret

BattleAnim_Psyblast:
	anim_4gfx BATTLE_ANIM_GFX_PSYSTRIKE, BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_GLOW, BATTLE_ANIM_GFX_SPEED
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_TRI_COLOR
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $1, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED, $0, $6, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $4, $0
	anim_sound 0, 0, SFX_BIND
	anim_obj BATTLE_ANIM_OBJ_PSYSTRIKE_BALL, 64, 88, $12
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $1
	anim_sound 0, 1, SFX_PSYCHIC
	anim_bgeffect BATTLE_BG_EFFECT_PSYCHIC, $0, $0, $0
.loop
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 136, 48, $38
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 136, 48, $20
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 136, 48, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 136, 48, $10
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 136, 48, $28
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 136, 48, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 136, 48, $18
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 136, 48, $30
	anim_wait 4
	anim_loop 2, .loop
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $ff
	anim_sound 0, 1, SFX_GRAVITY
.loop2
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW_YFIX, 148, 36, $0
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 132, 68, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 124, 68, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW_YFIX, 116, 48, $0
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 140, 68, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 116, 68, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW_YFIX, 132, 60, $0
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 148, 68, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 108, 68, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW_YFIX, 124, 24, $0
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 156, 68, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW_YFIX, 144, 52, $0
	anim_wait 2
	anim_loop 3, .loop2
	anim_incbgeffect BATTLE_BG_EFFECT_PSYCHIC
	anim_wait 1
	anim_clearobjs
	anim_ret

BattleAnimSub_Agility:
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 24, $10
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 48, $2
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 88, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 32, $6
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 56, $c
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 80, $4
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 104, $e
	anim_ret

BattleAnim_CloseCombat:
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_call BattleAnimSub_SpeedLines
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $2, $0
	anim_bgp $90
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
.loop
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 148, 56, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 148, 56, $0
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 122, 34, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 122, 34, $0
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 132, 64, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 132, 64, $0
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 140, 42, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 140, 42, $0
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 114, 52, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 114, 52, $0
	anim_wait 2
	anim_loop 4, .loop
	anim_wait 8
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GRAY
	anim_call BattleAnimSub_SpeedLines
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 8
	anim_ret

BattleAnim_Defog:
	anim_2gfx BATTLE_ANIM_GFX_HAZE, BATTLE_ANIM_GFX_WIND
	anim_sound 0, 1, SFX_SURF
	anim_obj BATTLE_ANIM_OBJ_DEFOG, 124, 28, $2
	anim_obj BATTLE_ANIM_OBJ_DEFOG, 148, 36, $2
	anim_obj BATTLE_ANIM_OBJ_DEFOG, 120, 52, $2
	anim_obj BATTLE_ANIM_OBJ_DEFOG, 144, 60, $2
	anim_wait 16
.loop
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_DEFOG_GUST, 64, 112, $0
	anim_wait 6
	anim_loop 4, .loop
	anim_incobj 5
	anim_incobj 6
	anim_incobj 7
	anim_incobj 8
	anim_sound 16, 2, SFX_WHIRLWIND
	anim_wait 76
	anim_incobj 1
	anim_incobj 2
	anim_incobj 3
	anim_incobj 4
	anim_incobj 5
	anim_incobj 6
	anim_incobj 7
	anim_incobj 8
	anim_wait 48
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_WHITE, $0, $4, $2
	anim_wait 16
	anim_ret

BattleAnim_Whirlwind:
	anim_1gfx BATTLE_ANIM_GFX_WIND
.loop
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_GUST, 64, 112, $0
	anim_wait 6
	anim_loop 9, .loop
	anim_incobj 1
	anim_incobj 2
	anim_incobj 3
	anim_incobj 4
	anim_incobj 5
	anim_incobj 6
	anim_incobj 7
	anim_incobj 8
	anim_incobj 9
	anim_sound 16, 2, SFX_WHIRLWIND
	anim_wait 128
	anim_if_param_equal $0, .done
	anim_bgeffect BATTLE_BG_EFFECT_REMOVE_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 64
.done
	anim_ret

BattleAnim_Hypnosis:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_PSYCHIC
.loop
	anim_sound 6, 2, SFX_SUPERSONIC
	anim_obj BATTLE_ANIM_OBJ_WAVE, 64, 88, $2
	anim_obj BATTLE_ANIM_OBJ_WAVE, 56, 80, $2
	anim_wait 8
	anim_loop 3, .loop
	anim_wait 56
	anim_ret

BattleAnim_Haze:
	anim_1gfx BATTLE_ANIM_GFX_HAZE
	anim_sound 0, 1, SFX_SURF
.loop
	anim_obj BATTLE_ANIM_OBJ_HAZE, 48, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HAZE, 132, 16, $0
	anim_wait 12
	anim_loop 5, .loop
	anim_wait 96
	anim_ret

BattleAnim_Mist:
	anim_obp0 $54
	anim_1gfx BATTLE_ANIM_GFX_HAZE
	anim_sound 0, 0, SFX_SURF
.loop
	anim_obj BATTLE_ANIM_OBJ_MIST, 48, 56, $0
	anim_wait 8
	anim_loop 10, .loop
	anim_wait 96
	anim_ret

BattleAnim_HornAttack:
	anim_2gfx BATTLE_ANIM_GFX_HORN, BATTLE_ANIM_GFX_HIT
	anim_obj BATTLE_ANIM_OBJ_HORN, 72, 80, $1
	anim_wait 16
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_GigaImpact:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_CHARGE
	anim_bgeffect BATTLE_BG_EFFECT_WHITE_HUES, $0, $8, $0
	anim_sound 0, 0, SFX_OUTRAGE
.loop
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $0
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $20
	anim_wait 4
	anim_loop 4, .loop
	anim_wait 48
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $40
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, $1, $0
	anim_sound 0, 0, SFX_SPARK
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_wait 4
	anim_clearobjs
	anim_sound 0, 1, SFX_THUNDER
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $4, $10
.loop2
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 48, $0
	anim_wait 20
	anim_loop 3, .loop2
	anim_wait 16
	anim_ret

BattleAnim_DoubleEdge:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $10
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_wait 3
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 128, 48, $0
	anim_wait 6
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 144, 48, $0
	anim_wait 3
	anim_jump BattleAnim_ShowMon_0

BattleAnim_RockTomb:
	anim_1gfx BATTLE_ANIM_GFX_ROCKS
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $4, $2, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_TOMB, 128, 43, $10
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB	
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $4, $2, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_TOMB, 152, 42, $10
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $4, $2, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_TOMB, 112, 42, $10
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $20, $2, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_TOMB, 136, 41, $10
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_wait 36
	anim_ret

BattleAnim_PoisonSting:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_2gfx BATTLE_ANIM_GFX_HORN, BATTLE_ANIM_GFX_HIT
	anim_obj BATTLE_ANIM_OBJ_NEEDLE, 64, 92, $14
	anim_wait 16
	anim_sound 0, 1, SFX_POISON_STING
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_Thrash:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $30, $2, $0
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_sound 0, 1, SFX_POUND
	anim_obj BATTLE_ANIM_OBJ_PALM, 120, 72, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 120, 72, $0
	anim_wait 6
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_sound 0, 1, SFX_MOVE_PUZZLE_PIECE
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 6
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_KICK, 152, 40, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 152, 40, $0
	anim_wait 16
	anim_ret

; (the move animation scripts span more than one bank: anim_call / anim_jump / anim_if_param_equal carry the bank)
SECTION "Move Animations 2", ROMX

BattleAnim_UTurn:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_sound 6, 2, SFX_THROW_BALL
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_call BattleAnimSub_SpeedLines
	anim_wait 12
	anim_1gfx BATTLE_ANIM_GFX_U_TURN
	anim_obj BATTLE_ANIM_OBJ_BLUR_DIAGONAL, 64, 92, $18
	anim_wait 8
	anim_clearobjs
	anim_wait 1
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_wait 1
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 132, 56, $0
	anim_wait 8
	anim_clearobjs
	anim_wait 1
	anim_1gfx BATTLE_ANIM_GFX_U_TURN
	anim_wait 1
	anim_sound 0, 0, SFX_RETURN
	anim_obj BATTLE_ANIM_OBJ_BLUR_VERTICAL_UP, 132, 30, $30
	anim_wait 32
	anim_clearobjs
	anim_obj BATTLE_ANIM_OBJ_BLUR_VERTICAL_DOWN, 48, 0, $10
	anim_wait 16
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_Transform:
	anim_call BattleAnim_TargetObj_2Row
	anim_transform
	anim_bgeffect BATTLE_BG_EFFECT_WAVE_DEFORM_MON, $0, BG_EFFECT_USER, $0
	anim_wait 16
	anim_updateactorpic
	anim_incbgeffect BATTLE_BG_EFFECT_WAVE_DEFORM_MON
	anim_wait 16
	anim_jump BattleAnim_ShowMon_0

BattleAnim_Tremor:
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $4, $10
	anim_sound 0, 1, SFX_EMBER
	anim_wait 24
	anim_ret

BattleAnim_LovelyKiss:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PINK
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_PINK
	anim_2gfx BATTLE_ANIM_GFX_OBJECTS, BATTLE_ANIM_GFX_ANGELS
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_LOVELY_KISS, 152, 40, $0
	anim_wait 32
	anim_sound 0, 1, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_HEART, 128, 40, $0
	anim_wait 40
	anim_ret

BattleAnim_Swift:
	anim_1gfx BATTLE_ANIM_GFX_OBJECTS
	anim_sound 6, 2, SFX_METRONOME
	anim_obj BATTLE_ANIM_OBJ_SWIFT, 64, 88, $4
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SWIFT, 64, 72, $4
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SWIFT, 64, 76, $4
	anim_wait 64
	anim_ret

BattleAnim_FairyFlash:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_TRI_COLOR
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_TRI_COLOR
	anim_3gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_SHINE
	anim_sound 0, 1, SFX_MOONLIGHT
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 44, 88, $0
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 44, 88, $8
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 44, 88, $10
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 44, 88, $18
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 44, 88, $20
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 44, 88, $28
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 44, 88, $30
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 44, 88, $38
	anim_wait 64
	anim_incbgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES
	anim_sound 0, 1, SFX_FLASH
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $20
	anim_wait 4
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING, $0, $1, $20
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 24, 64, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 56, 104, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 24, 104, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 56, 64, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 40, 84, $0
	anim_wait 32
	anim_ret

BattleAnim_NightSlash:
	anim_2gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_WIND
	anim_bgp $1b
	anim_obp0 $c0
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 24, $10
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 88, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 32, $6
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 80, $4
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $08, $2, $0
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 18, 4,  4, 4, $0
	anim_wait 40
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $08, $2, $0
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 19, 0,  5, 0, $0
	anim_wait 32
	anim_ret

BattleAnim_BugBuzz:
; Polished Crystal's Bug Buzz
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_PALE_LIME
	anim_2gfx BATTLE_ANIM_GFX_MID_GLOW_CLEAR, BATTLE_ANIM_GFX_BUG_BUZZ
	anim_battlergfx_2row
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $4a, BG_EFFECT_USER, $0
.loop
	anim_obj BATTLE_ANIM_OBJ_MID_GLOW_SHRINKING, 48, 96, $0
	anim_sound 6, 2, SFX_BIND
	anim_obj BATTLE_ANIM_OBJ_BUG_BUZZ, 32, 84, $28
	anim_obj BATTLE_ANIM_OBJ_BUG_BUZZ, 64, 84, $38
	anim_wait 2
	anim_sound 6, 2, SFX_BIND
	anim_wait 2
	anim_sound 6, 2, SFX_BIND
	anim_obj BATTLE_ANIM_OBJ_BUG_BUZZ, 32, 84, $28
	anim_obj BATTLE_ANIM_OBJ_BUG_BUZZ, 64, 84, $38
	anim_wait 2
	anim_sound 6, 2, SFX_BIND
	anim_wait 2
	anim_loop 6, .loop
	anim_wait 2
	anim_sound 6, 2, SFX_SUPERSONIC
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, BG_EFFECT_USER, $0
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_wait 64
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_ret

BattleAnim_Peck:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 128, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_DrillPeck:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $64, $1, $0
.loop
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 128, 40, $0
	anim_wait 2
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 139, 45, $0
	anim_wait 2
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 144, 56, $0
	anim_wait 2
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 139, 67, $0
	anim_wait 2
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 128, 72, $0
	anim_wait 2
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 117, 67, $0
	anim_wait 2
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 112, 56, $0
	anim_wait 2
	anim_sound 0, 1, SFX_PECK
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 117, 45, $0
	anim_wait 2
	anim_loop 3, .loop
	anim_wait 16
	anim_ret

BattleAnim_DragonPulse:
	anim_2gfx BATTLE_ANIM_GFX_GLOW, BATTLE_ANIM_GFX_CHARGE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $55, $1, $0
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_jump BattleAnim_CannonSub

BattleAnim_FlashCannon:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_BRIGHT
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BRIGHT
	anim_4gfx BATTLE_ANIM_GFX_BIG_GLOW_CLEAR, BATTLE_ANIM_GFX_GLOW, BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $6, $0
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_BIG_GLOW_CLEAR, 48, 96, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_clearobjs
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $3, $0
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE, 64, 80, $0
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_CHARGE, 48, 96, $00
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_CHARGE, 48, 96, $30
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE, 32, 114, $0
	anim_wait 6
	anim_sound 0, 0, SFX_CHARGE
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_CHARGE, 48, 96, $0c
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE, 64, 114, $0
	anim_wait 6
	anim_sound 0, 0, SFX_CHARGE
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_CHARGE, 48, 96, $24
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE, 32, 80, $0
	anim_wait 6
	anim_sound 0, 0, SFX_CHARGE
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_CHARGE, 48, 96, $18
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE, 48, 96, $0
	anim_wait 6
	anim_sound 0, 0, SFX_CHARGE
	anim_wait 6
	anim_sound 0, 0, SFX_CHARGE
	anim_wait 32
	anim_clearobjs
	anim_wait 1
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_SIGNAL_BEAM_RED
	anim_sound 0, 0, SFX_GIGA_DRAIN
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON, 48, 96, $4
	anim_wait 24
	anim_sound 0, 0, SFX_AEROBLAST
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW, 140, 44, $0
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_WHITE, 136, 48, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_RED, 136, 48, $28
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_WHITE, 136, 48, $30
	anim_wait 1
	anim_sound 0, 0, SFX_METRONOME
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_RED, 136, 48, $38
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW, 124, 60, $0
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_WHITE, 136, 48, $20
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_RED, 136, 48, $8
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_WHITE, 136, 48, $18
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_RED, 136, 48, $4
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW, 140, 60, $0
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_WHITE, 136, 48, $2b
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_RED, 136, 48, $14
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_WHITE, 136, 48, $3b
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_RED, 136, 48, $24
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW, 124, 44, $0
	anim_obj BATTLE_ANIM_OBJ_FLASH_CANNON_SPARKS_WHITE, 136, 48, $b
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW, 132, 52, $0
	anim_wait 32
	anim_ret

BattleAnim_MirrorShot:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_METALLIC
	anim_2gfx BATTLE_ANIM_GFX_REFLECT, BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_FLASH
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_wait 4
.glint
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $10
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $20
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $30
	anim_wait 4
	anim_loop 2, .glint
	anim_wait 16
	anim_clearobjs
	anim_wait 2 ; hide the old sprites before their graphics are replaced
	anim_3gfx BATTLE_ANIM_GFX_GLOW, BATTLE_ANIM_GFX_BIG_GLOW, BATTLE_ANIM_GFX_OBJECTS
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SMALL_GLOW, 48, 96, $0
	anim_wait 16
	anim_clearobjs
	anim_obj BATTLE_ANIM_OBJ_BIG_GLOW, 48, 96, $0
	anim_wait 16
	anim_clearobjs
	anim_sound 6, 2, SFX_METRONOME
.stars
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_STAR, 64, 88, $4
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_STAR, 64, 72, $4
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_STAR, 64, 96, $4
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_STAR, 64, 80, $4
	anim_wait 4
	anim_loop 2, .stars
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
.burst
	anim_sound 0, 1, SFX_FORESIGHT
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW, 148, 36, $0
	anim_wait 4
	anim_sound 0, 1, SFX_FORESIGHT
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW, 116, 48, $0
	anim_wait 4
	anim_sound 0, 1, SFX_FORESIGHT
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW, 132, 60, $0
	anim_wait 4
	anim_loop 3, .burst
	anim_wait 8
	anim_ret

BattleAnim_Substitute:
	anim_sound 0, 0, SFX_SHARPEN
	anim_if_param_equal $3, .dropsub2
	anim_if_param_equal $2, .raisesub
	anim_if_param_equal $1, .dropsub
	anim_1gfx BATTLE_ANIM_GFX_SMOKE
	anim_bgeffect BATTLE_BG_EFFECT_REMOVE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_raisesub
	anim_sound 0, 0, SFX_THROW_BALL
	anim_obj BATTLE_ANIM_OBJ_BALL_POOF, 48, 96, $0
	anim_bgeffect BATTLE_BG_EFFECT_ENTER_MON, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_ret

.dropsub:
	anim_bgeffect BATTLE_BG_EFFECT_REMOVE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_dropsub
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_ret

.raisesub:
	anim_bgeffect BATTLE_BG_EFFECT_REMOVE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_raisesub
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_ret

.dropsub2:
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 32
	anim_dropsub
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_ret

BattleAnim_ThunderFang:
	anim_call BattleAnim_Bite
	anim_clearobjs
	anim_1gfx BATTLE_ANIM_GFX_LIGHTNING
	anim_jump BattleAnim_Thunderpunch_Stub

BattleAnim_SkyAttack:
	anim_1gfx BATTLE_ANIM_GFX_SKY_ATTACK
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_bgeffect BATTLE_BG_EFFECT_REMOVE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED, $0, $4, $0
	anim_obp0 $30
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_SKY_ATTACK, 48, 88, $0
	anim_wait 16
	anim_clearobjs
	anim_sound 0, 0, SFX_HYPER_BEAM
	anim_obj BATTLE_ANIM_OBJ_SKY_ATTACK, 48, 88, $18
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_wait 64
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_ret

BattleAnim_NightShade:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_bgp $1b
	anim_obp1 $1b
	anim_wait 32
	anim_call BattleAnim_UserObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_NIGHT_SHADE, $0, BG_EFFECT_TARGET, $8
	anim_sound 0, 1, SFX_PSYCHIC
	anim_wait 96
	anim_incbgeffect BATTLE_BG_EFFECT_NIGHT_SHADE
	anim_jump BattleAnim_ShowMon_1

BattleAnim_Lick:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_1gfx BATTLE_ANIM_GFX_WATER
	anim_sound 0, 1, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_LICK, 136, 56, $0
	anim_wait 64
	anim_ret

BattleAnim_PhotonBlast:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_TRI_COLOR
	anim_setobjpal PAL_BATTLE_OB_BROWN, PAL_BTLCUSTOM_PEACH
	anim_2gfx BATTLE_ANIM_GFX_ICE, BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_sound 0, 0, SFX_FLASH
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $10
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $18
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $20
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $28
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $30
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHINY, 72, 80, $38
	anim_wait 16
.loop
	anim_sound 6, 2, SFX_SHINE
	anim_obj ANIM_OBJ_POWER_GEM2, 64, 92, $4
	anim_wait 4
	anim_loop 20, .loop
	anim_wait 32
	anim_ret

BattleAnim_Psybeam:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_PSYCHIC
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED, $0, $4, $0
.loop
	anim_sound 6, 2, SFX_PSYBEAM
	anim_obj BATTLE_ANIM_OBJ_WAVE, 64, 88, $4
	anim_wait 4
	anim_loop 10, .loop
	anim_wait 48
	anim_ret

BattleAnim_DreamEater:
	anim_setobjpal PAL_BATTLE_OB_GREEN, PAL_BTLCUSTOM_PINK
	anim_2gfx BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_SHINE
	anim_bgp $1b
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $6, $0
.loop
	anim_sound 6, 3, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 128, 48, $2
	anim_wait 3
	anim_sound 6, 3, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 136, 64, $3
	anim_wait 3
	anim_sound 6, 3, SFX_WARP_TO
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 136, 32, $4
	anim_wait 3
	anim_loop 7, .loop
	anim_wait 32
	anim_call BattleAnimSub_Glimmer
	anim_ret

BattleAnim_LeechLife:
	anim_setobjpal PAL_BATTLE_OB_GREEN, PAL_BTLCUSTOM_YELLOW
	anim_3gfx BATTLE_ANIM_GFX_HIT_2, BATTLE_ANIM_GFX_HORN, BATTLE_ANIM_GFX_CHARGE
	anim_obj BATTLE_ANIM_OBJ_NEEDLE, 64, 92, $14
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $2
	anim_sound 0, 1, SFX_POISON_STING
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_2, 136, 56, $0
	anim_wait 16
.loop
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 128, 48, $2
	anim_wait 2
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 136, 64, $3
	anim_wait 3
	anim_sound 6, 3, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_ABSORB, 136, 32, $4
	anim_wait 2
	anim_loop 5, .loop
	anim_wait 28
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_jump BattleAnimSub_Glimmer2

BattleAnim_Harden:
	anim_1gfx BATTLE_ANIM_GFX_REFLECT
	anim_obp0 $0
	anim_call BattleAnim_TargetObj_1Row
	anim_call BattleAnimSub_Metallic
	anim_jump BattleAnim_ShowMon_0

BattleAnim_IceShard:
	anim_4gfx BATTLE_ANIM_GFX_ICE, BATTLE_ANIM_GFX_HAZE, BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_ICE
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_ICE
	anim_bgeffect BATTLE_BG_EFFECT_WHITE_HUES, $0, $8, $0
	anim_sound 0, 0, SFX_SWORDS_DANCE
	anim_obp0 $54
.loop
	anim_obj BATTLE_ANIM_OBJ_ICE_SHARD_MIST, 48, 80, $0
	anim_wait 8
	anim_loop 4, .loop
	anim_obj BATTLE_ANIM_OBJ_ICE, 40, 78, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ICE, 56, 106, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ICE, 32, 92, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ICE, 64, 92, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ICE, 56, 78, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ICE, 40, 106, $0
	anim_wait 6
	anim_resetobp0
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_ICE
	anim_sound 0, 0, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_ICE_SHARD, 48, 84, $18
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ICE_SHARD, 48, 116, $18
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 140, 44, $0
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE_SHARD, 48, 108, $18
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 124, 60, $0
	anim_sound 6, 2, SFX_SHINE
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_ICE_SHARD, 48, 92, $18
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 140, 60, $0
	anim_sound 6, 2, SFX_SHINE
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 124, 44, $0
	anim_sound 6, 2, SFX_SHINE
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 132, 52, $0
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 148, 32, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 116, 64, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 148, 64, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 116, 32, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 132, 48, $0
	anim_wait 32
	anim_ret

BattleAnim_CalmMind:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PINK
	anim_3gfx BATTLE_ANIM_GFX_BIG_RINGS, BATTLE_ANIM_GFX_RINGS, BATTLE_ANIM_GFX_GLOW
	anim_bgp $1b
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_ATTRACT
	anim_obj BATTLE_ANIM_OBJ_SMALL_GLOW, 48, 96, $0
	anim_wait 32
	anim_clearobjs
	anim_sound 0, 1, SFX_GAME_FREAK_LOGO_GS
.loop
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_RING_BIG, 48, 96, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_RING_SMALL, 48, 96, $0
	anim_wait 16
	anim_loop 4, .loop
	anim_wait 16
	anim_ret

BattleAnim_Growth:
	anim_bgeffect BATTLE_BG_EFFECT_WHITE_HUES, $0, $8, $0
	anim_1gfx BATTLE_ANIM_GFX_CHARGE
	anim_sound 0, 0, SFX_SWORDS_DANCE
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $0
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $8
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $10
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $18
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $20
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $28
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $30
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $38
	anim_wait 64
	anim_ret

BattleAnim_Hurricane:
	anim_2gfx BATTLE_ANIM_GFX_HURRICANE, BATTLE_ANIM_GFX_WIND
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $90, $4, $10
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $4, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $4, $0
	anim_obj BATTLE_ANIM_OBJ_HURRICANE, 132, 56, $38
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 24, $10
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 48, $2
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 56, $c
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 80, $4
	anim_obj BATTLE_ANIM_OBJ_AGILITY, 8, 104, $e
.loop
	anim_sound 0, 1, SFX_THUNDER
	anim_wait 4
	anim_loop 18, .loop
	anim_wait 24
	anim_ret

BattleAnim_Smokescreen:
	anim_3gfx BATTLE_ANIM_GFX_HAZE, BATTLE_ANIM_GFX_EGG, BATTLE_ANIM_GFX_SMOKE
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj BATTLE_ANIM_OBJ_SMOKESCREEN, 64, 92, $6c
	anim_wait 24
	anim_incobj 1
	anim_sound 0, 1, SFX_BALL_POOF
	anim_obj BATTLE_ANIM_OBJ_BALL_POOF, 108, 70, $10
	anim_wait 8
.loop
	anim_sound 0, 1, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SMOKE, 132, 60, $20
	anim_wait 8
	anim_loop 5, .loop
	anim_wait 128
	anim_ret

BattleAnim_RockThrow:
	anim_1gfx BATTLE_ANIM_GFX_ROCKS
	anim_obj BATTLE_ANIM_OBJ_BIG_ROCK, 132, 64, $40
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_BIG_ROCK, 140, 68, $30
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_Y, $30, $1, $0
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 120, 68, $30
	anim_wait 6
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_obj BATTLE_ANIM_OBJ_BIG_ROCK, 124, 64, $40
	anim_wait 6
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 140, 68, $30
	anim_wait 6
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_wait 6
	anim_sound 0, 1, SFX_PLACE_PUZZLE_PIECE_DOWN
	anim_wait 56
	anim_ret

BattleAnim_SwordsDance:
	anim_1gfx BATTLE_ANIM_GFX_WHIP
	anim_call BattleAnim_SwordsStub
	anim_wait 56
	anim_ret

BattleAnim_SwordsStub:
	anim_sound 0, 0, SFX_SWORDS_DANCE
	anim_obj BATTLE_ANIM_OBJ_SWORDS_DANCE, 48, 108, $0
	anim_obj BATTLE_ANIM_OBJ_SWORDS_DANCE, 48, 108, $d
	anim_obj BATTLE_ANIM_OBJ_SWORDS_DANCE, 48, 108, $1a
	anim_obj BATTLE_ANIM_OBJ_SWORDS_DANCE, 48, 108, $27
	anim_obj BATTLE_ANIM_OBJ_SWORDS_DANCE, 48, 108, $34
	anim_ret

BattleAnimSub_RoostFeathers:
	anim_sound 0, 0, SFX_SWORDS_DANCE
	anim_obj BATTLE_ANIM_OBJ_ROOST_FEATHER, 48, 108, $0
	anim_obj BATTLE_ANIM_OBJ_ROOST_FEATHER, 48, 108, $d
	anim_obj BATTLE_ANIM_OBJ_ROOST_FEATHER, 48, 108, $1a
	anim_obj BATTLE_ANIM_OBJ_ROOST_FEATHER, 48, 108, $27
	anim_obj BATTLE_ANIM_OBJ_ROOST_FEATHER, 48, 108, $34
	anim_ret

BattleAnim_QuickAttack:
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT
	anim_sound 0, 0, SFX_MENU
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_call BattleAnimSub_SpeedLines
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 16
	anim_ret

BattleAnim_Pounce:
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT
	anim_if_param_equal $1, BattleAnim_HiJumpKick
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $1, $0
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_sound 0, 0, SFX_OUTRAGE
	anim_call BattleAnim_DiveBomb_Branch
	anim_wait 32
	anim_sound 0, 1, SFX_HEADBUTT
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_DiveBomb:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT
	anim_if_param_equal $1, BattleAnim_HiJumpKick
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $1, $0
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_sound 0, 0, SFX_OUTRAGE
	anim_call BattleAnim_DiveBomb_Branch
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $3
	anim_sound 0, 1, SFX_MOVE_PUZZLE_PIECE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 120, 72, $0
	anim_wait 6
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 152, 40, $0
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_Facade:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WATER
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, BG_EFFECT_USER, $40
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_MISC_2
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN, $0, BG_EFFECT_USER, $0
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_RED
	anim_sound 0, 0, SFX_RETURN
	anim_obj BATTLE_ANIM_OBJ_DROPLET_R, 64, 102, $3b
	anim_obj BATTLE_ANIM_OBJ_DROPLET_L, 44, 102, $24
	anim_wait 24
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_WATER
	anim_sound 0, 0, SFX_RETURN
	anim_obj BATTLE_ANIM_OBJ_DROPLET_R, 64, 82, $3b
	anim_obj BATTLE_ANIM_OBJ_DROPLET_L, 44, 82, $24
	anim_wait 24
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_YELLOW
	anim_sound 0, 0, SFX_RETURN
	anim_obj BATTLE_ANIM_OBJ_DROPLET_R, 64, 102, $3b
	anim_obj BATTLE_ANIM_OBJ_DROPLET_L, 44, 102, $24
	anim_wait 24
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_DEFAULT
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_sound 0, 0, SFX_RETURN
	anim_obj BATTLE_ANIM_OBJ_DROPLET_R, 64, 82, $3b
	anim_obj BATTLE_ANIM_OBJ_DROPLET_L, 44, 82, $24
	anim_wait 24
	anim_incbgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN
	anim_call BattleAnim_ShowMon_0
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_DefenseCurl:
	anim_1gfx BATTLE_ANIM_GFX_SHAPES
	anim_obp0 $e4
	anim_call BattleAnim_TargetObj_1Row
	anim_sound 0, 0, SFX_SHARPEN
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, BG_EFFECT_USER, $40
	anim_obj BATTLE_ANIM_OBJ_DEFENSE_CURL, 48, 88, $0
	anim_wait 96
	anim_incobj 2
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_jump BattleAnim_ShowMon_0

BattleAnim_SeismicToss:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GLOBE
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_sound 0, 0, SFX_MENU
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_call BattleAnimSub_SpeedLines
	anim_wait 12
	anim_1gfx BATTLE_ANIM_GFX_U_TURN
	anim_obj BATTLE_ANIM_OBJ_BLUR_DIAGONAL, 64, 92, $18
	anim_wait 8
	anim_clearobjs
	anim_wait 1
	anim_1gfx BATTLE_ANIM_GFX_GLOBE
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_TARGET, $0
	anim_sound 0, 1, SFX_BONE_CLUB
	anim_obj BATTLE_ANIM_OBJ_SEISMIC_TOSS_2, 132, 48, $0
	anim_wait 24
	anim_clearobjs
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj BATTLE_ANIM_OBJ_SEISMIC_TOSS_UP, 132, 48, $30
	anim_wait 64
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_SEISMIC_TOSS_DOWN, 132, 240, $10
	anim_wait 16
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_TARGET, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $4, $10
	anim_wait 16
	anim_ret

BattleAnim_ZenHeadbutt:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_SIGNAL_BEAM_BLUE
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_SIGNAL_BEAM_BLUE
	anim_2gfx BATTLE_ANIM_GFX_GLOW, BATTLE_ANIM_GFX_SHINE
	anim_battlergfx_2row
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $6, $0
	anim_bgp $1b
	anim_sound 0, 0, SFX_PSYBEAM
	anim_obj BATTLE_ANIM_OBJ_ZEN_HEADBUTT, 44, 104, $30
	anim_wait 8
.loop
	anim_obj BATTLE_ANIM_OBJ_ZEN_HEADBUTT_PARTICLE, 44, 96, $5c
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_ZEN_HEADBUTT_PARTICLE, 44, 96, $e8
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_ZEN_HEADBUTT_PARTICLE, 44, 96, $d0
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_ZEN_HEADBUTT_PARTICLE, 44, 96, $50
	anim_wait 8
	anim_loop 2, .loop
	anim_clearobjs
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_STARS
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, $0, $0
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, $1, $0
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_clearobjs
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_sound 0, 0, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
.loop2
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $5c
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $e8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $d0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $50
	anim_wait 2
	anim_loop 2, .loop2
	anim_wait 32
	anim_ret

BattleAnim_Headbutt:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_wait 32
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_sound 0, 1, SFX_HEADBUTT
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 8
	anim_jump BattleAnim_ShowMon_0

BattleAnim_Agility:
	anim_1gfx BATTLE_ANIM_GFX_WIND
	anim_obp0 $fc
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, BG_EFFECT_USER, $40
	anim_call BattleAnimSub_Agility
.loop
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_wait 4
	anim_loop 18, .loop
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_jump BattleAnim_ShowMon_0

BattleAnim_Barrier:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_GRAY
	anim_1gfx BATTLE_ANIM_GFX_REFLECT
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_wait 8
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_wait 32
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_wait 32
	anim_ret

BattleAnim_Waterfall:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WATER
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_WATER
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_WATER
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_BODY_SLAM, $0, BG_EFFECT_USER, $0
	anim_wait 16
	anim_call BattleAnim_ShowMon_0
	anim_sound 0, 0, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 9, 4, 13, 0, $0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 10, 4, 12, 2, $0
	anim_wait 1
	anim_sound 0, 0, SFX_MENU
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 11, 4, 11, 4, $0
	anim_wait 2
	anim_sound 0, 0, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 12, 4, 10, 6, $0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 13, 4, 10, 0, $0
	anim_wait 1
	anim_sound 0, 0, SFX_MENU
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 14, 4, 9, 2, $0
	anim_wait 2
	anim_sound 0, 0, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_HYDRO_PUMP, 15, 4, 8, 4, $0
	anim_wait 3
	anim_sound 0, 1, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 3
	anim_sound 0, 1, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 48, $0
	anim_wait 3
	anim_sound 0, 1, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 40, $0
	anim_wait 3
	anim_sound 0, 1, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 32, $0
	anim_wait 3
	anim_sound 0, 1, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 24, $0
	anim_wait 3
	anim_ret

BattleAnim_AquaJet:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_BUBBLE
	anim_4gfx BATTLE_ANIM_GFX_HIT_2, BATTLE_ANIM_GFX_AQUA_JET, BATTLE_ANIM_GFX_BUBBLE, BATTLE_ANIM_GFX_SPEED
	anim_sound 0, 0, SFX_MENU
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_call BattleAnimSub_SpeedLines
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BUBBLE
	anim_sound 0, 1, SFX_SURF
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET, 72, 89, $0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 72, 89, $d0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 72, 89, $50
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET, 92, 78, $0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 92, 78, $d0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 92, 78, $50
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET, 112, 67, $0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 112, 67, $d0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 112, 67, $50
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET, 132, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 140, 56, $d0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 140, 56, $50
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 48, $0
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 40, $0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 140, 40, $d0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 140, 40, $50
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 32, $0
	anim_wait 3
	anim_sound 0, 1, SFX_WATER_GUN
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 24, $0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 140, 24, $d0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 140, 24, $50
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_wait 16
	anim_ret

BattleAnim_PsychicM:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_1gfx BATTLE_ANIM_GFX_PSYCHIC
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_PSYCHIC, $0, $0, $0
.loop
	anim_sound 6, 2, SFX_PSYCHIC
	anim_obj BATTLE_ANIM_OBJ_WAVE, 64, 88, $2
	anim_wait 8
	anim_loop 8, .loop
	anim_wait 96
	anim_incbgeffect BATTLE_BG_EFFECT_PSYCHIC
	anim_wait 4
	anim_ret

BattleAnim_Sludge:
	anim_1gfx BATTLE_ANIM_GFX_POISON
	anim_jump BattleAnimSub_Sludge

BattleAnim_Toxic:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_1gfx BATTLE_ANIM_GFX_POISON
	anim_bgeffect BATTLE_BG_EFFECT_BLACK_HUES, $0, $8, $0
	anim_call BattleAnimSub_Acid
	anim_wait 32
	anim_jump BattleAnimSub_Sludge

BattleAnim_Taunt:
	anim_2gfx BATTLE_ANIM_GFX_TAUNT1, BATTLE_ANIM_GFX_TAUNT2
.loop
	anim_obj BATTLE_ANIM_OBJ_TAUNT1, 72, 84, $0
	anim_wait 16
	anim_sound 0, 0, SFX_SQUEAK
	anim_wait 3
	anim_clearobjs
	anim_obj BATTLE_ANIM_OBJ_TAUNT2, 72, 84, $0
	anim_wait 16
	anim_clearobjs
	anim_loop 2, .loop
	anim_1gfx BATTLE_ANIM_GFX_MISC
	anim_sound 0, 1, SFX_KINESIS_2
	anim_obj BATTLE_ANIM_OBJ_ANGER, 112, 50, $0
	anim_wait 16
	anim_sound 0, 1, SFX_KINESIS_2
	anim_obj BATTLE_ANIM_OBJ_ANGER, 148, 32, $0
	anim_wait 32
	anim_ret

BattleAnim_Metronome:
	anim_2gfx BATTLE_ANIM_GFX_MISC, BATTLE_ANIM_GFX_SPEED
	anim_sound 0, 0, SFX_METRONOME
	anim_obj BATTLE_ANIM_OBJ_METRONOME_HAND, 72, 88, $0
.loop
	anim_obj BATTLE_ANIM_OBJ_METRONOME_SPARKLE, 72, 80, $0
	anim_wait 8
	anim_loop 5, .loop
	anim_wait 48
	anim_ret

BattleAnim_Counter:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_HIT
.loop
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $2
	anim_sound 0, 1, SFX_POUND
	anim_obj BATTLE_ANIM_OBJ_PALM, 120, 72, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 120, 72, $0
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $2
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 136, 40, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 40, $0
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $2
	anim_sound 0, 1, SFX_MEGA_KICK
	anim_obj BATTLE_ANIM_OBJ_KICK, 152, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 152, 56, $0
	anim_wait 6
	anim_loop 3, .loop
	anim_wait 16
	anim_ret

BattleAnim_LowKick:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_KICK, 124, 64, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 124, 64, $0
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_KICK, 132, 64, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 132, 64, $0
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_KICK, 140, 64, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 140, 64, $0
	anim_wait 16
	anim_ret

BattleAnim_WingAttack:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_METALLIC
	anim_1gfx BATTLE_ANIM_GFX_HIT
.hit
	anim_sound 0, 1, SFX_WING_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 148, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 116, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_WING_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 144, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 120, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_WING_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 140, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 124, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_Disable:
	anim_2gfx BATTLE_ANIM_GFX_LIGHTNING, BATTLE_ANIM_GFX_STATUS
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_DISABLE, 132, 56, $0
	anim_wait 16
	anim_sound 0, 1, SFX_BIND
	anim_obj BATTLE_ANIM_OBJ_PARALYZED, 104, 56, $42
	anim_obj BATTLE_ANIM_OBJ_PARALYZED, 160, 56, $c2
	anim_wait 96
	anim_ret

BattleAnim_Struggle:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 0, 1, SFX_POUND
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_Sketch:
	anim_1gfx BATTLE_ANIM_GFX_OBJECTS
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING, $0, BG_EFFECT_USER, $20
	anim_sound 0, 0, SFX_SKETCH
	anim_obj BATTLE_ANIM_OBJ_SKETCH, 72, 80, $0
	anim_wait 80
	anim_incbgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING
	anim_jump BattleAnim_ShowMon_0

BattleAnim_Boomburst:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_2gfx BATTLE_ANIM_GFX_NOISE, BATTLE_ANIM_GFX_PSYCHIC
.loop
	anim_cry $0
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $30, $2, $0
	anim_call BattleAnimSub_Sound
	anim_obj BATTLE_ANIM_OBJ_WAVE,  7, 0, 11, 0, $2
	anim_obj BATTLE_ANIM_OBJ_WAVE,  7, 0, 13, 0, $2
	anim_obj BATTLE_ANIM_OBJ_WAVE,  9, 0, 11, 0, $2
	anim_obj BATTLE_ANIM_OBJ_WAVE,  9, 0, 13, 0, $2
	anim_wait 28
	anim_call BattleAnimSub_Sound
	anim_wait 28
	anim_loop 2, .loop
	anim_wait 8
	anim_ret

BattleAnim_KnockOff:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 3, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_PALM, 136, 08, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_PALM, 136, 16, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_PALM, 136, 24, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_PALM, 136, 32, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_PALM, 136, 40, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_PALM, 136, 48, $0
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_Y  , $10, $1, $20
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 48, $0
	anim_obj BATTLE_ANIM_OBJ_PALM, 136, 56, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_PALM, 136, 64, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_PALM, 136, 72, $0
	anim_wait 8
	anim_ret

BattleAnim_StickyWeb:
	anim_3gfx BATTLE_ANIM_GFX_WEB, BATTLE_ANIM_GFX_BUBBLE, BATTLE_ANIM_GFX_SHINE
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_STICKY_WEB_SILK, 48, 88, $20
	anim_wait 8
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_STICKY_WEB_SILK, 48, 88, $30
	anim_wait 8
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_STICKY_WEB_SILK, 48, 88, $28
	anim_wait 40
	anim_sound 0, 1, SFX_SPIDER_WEB
	anim_obj BATTLE_ANIM_OBJ_STICKY_WEB_STRAND, 124, 80, $1
	anim_obj BATTLE_ANIM_OBJ_STICKY_WEB_STRAND, 124, 86, $2
	anim_wait 16
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_STICKY_WEB_DEW, 108, 76, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_STICKY_WEB_DEW, 140, 80, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_STICKY_WEB_DEW, 124, 84, $0
	anim_wait 24
	anim_ret

BattleAnim_SpiderWeb:
	anim_1gfx BATTLE_ANIM_GFX_WEB
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_SPIDER_WEB, 132, 48, $0
	anim_sound 6, 2, SFX_SPIDER_WEB
	anim_obj BATTLE_ANIM_OBJ_STRING_SHOT, 64, 80, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_STRING_SHOT, 64, 88, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_STRING_SHOT, 64, 84, $0
	anim_wait 64
	anim_ret

BattleAnim_DragonDance:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_WATER
	anim_2gfx BATTLE_ANIM_GFX_FIRE, BATTLE_ANIM_GFX_SPEED
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_WOBBLE_MON, $0, BG_EFFECT_USER, $0
.loop
	anim_sound 0, 0, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FLAME_WHEEL,   6, 0,  12, 0, $0
	anim_wait 6
	anim_sound 0, 0, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_SACRED_FIRE,   6, 0,  13, 0, $0
	anim_wait 6
	anim_loop 4, .loop
	anim_wait 96
	anim_incbgeffect BATTLE_BG_EFFECT_WOBBLE_MON
	anim_jump BattleAnim_ShowMon_0

BattleAnim_QuiverDance:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_2gfx BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_SHINE
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_WOBBLE_MON, $0, $1, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
.loop
	anim_sound 0, 0, SFX_FORESIGHT
	anim_obj ANIM_OBJ_QUIVER_DANCE, 48, 104, $0
	anim_wait 12
	anim_loop 8, .loop
	anim_wait 16
	anim_incbgeffect BATTLE_BG_EFFECT_WOBBLE_MON
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, $1, $40
	anim_sound 0, 1, SFX_FLASH
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 44, 64, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 24, 96, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 56, 104, $0
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_MysticDance:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_PINK
	anim_2gfx BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_WHITE_HUES, $0, $8, $0
	anim_sound 0, 0, SFX_OUTRAGE
.loop
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $0
	anim_obj BATTLE_ANIM_OBJ_GROWTH, 48, 108, $20
	anim_wait 4
	anim_loop 4, .loop
	anim_wait 24
	anim_ret

BattleAnim_Trick:
	anim_1gfx BATTLE_ANIM_GFX_STATUS
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_sound 0, 1, SFX_GET_COIN_FROM_SLOTS
	anim_obj ANIM_OBJ_TRICK, 90, 68, $18
	anim_obj ANIM_OBJ_TRICK, 90, 68, $38
	anim_wait 16
.loop
	anim_sound 0, 1, SFX_STOP_SLOT
	anim_wait 32
	anim_loop 4, .loop
	anim_wait 7
	anim_sound 0, 1, SFX_SLOT_MACHINE_START
	anim_incobj 1
	anim_incobj 2
	anim_wait 6
	anim_clearobjs
	anim_wait 6
	anim_ret

BattleAnim_FlameCharge:
	anim_1gfx BATTLE_ANIM_GFX_FIRE
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_FIRE
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, $1, $40
.loop
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FLAME_CHARGE, 40, 86, $10
	anim_wait 6
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FLAME_CHARGE, 56, 86, $90
	anim_wait 6
	anim_loop 5, .loop
	anim_wait 80
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_wait 1
	anim_clearobjs
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $3
	anim_sound 0, 1, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 136, 48, $1
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 136, 48, $4
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 136, 48, $5
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_wait 4
	anim_incobj 9
	anim_wait 8
	anim_ret

BattleAnim_DoubleTeam:
	anim_call BattleAnim_TargetObj_2Row
	anim_sound 0, 0, SFX_PSYBEAM
	anim_bgeffect BATTLE_BG_EFFECT_DOUBLE_TEAM, $0, BG_EFFECT_USER, $0
	anim_wait 96
	anim_incbgeffect BATTLE_BG_EFFECT_DOUBLE_TEAM
	anim_wait 24
	anim_incbgeffect BATTLE_BG_EFFECT_DOUBLE_TEAM
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Curse:
	anim_if_param_equal $1, .NotGhost
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_OBJECTS
	anim_obj BATTLE_ANIM_OBJ_CURSE, 68, 72, $0
	anim_sound 0, 0, SFX_CURSE
	anim_wait 32
	anim_incobj 1
	anim_wait 12
	anim_sound 0, 0, SFX_POISON_STING
	anim_obj BATTLE_ANIM_OBJ_HIT, 44, 96, $0
	anim_wait 16
	anim_ret

.NotGhost:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING, $0, BG_EFFECT_USER, $40
	anim_sound 0, 0, SFX_SHARPEN
	anim_wait 64
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT, $0, BG_EFFECT_USER, $40
	anim_ret

BattleAnim_Flail:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_WOBBLE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 120, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 152, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 48, $0
	anim_wait 8
	anim_incbgeffect BATTLE_BG_EFFECT_WOBBLE_MON
	anim_wait 1
	anim_jump BattleAnim_ShowMon_0

BattleAnim_Hex:
	anim_2gfx BATTLE_ANIM_GFX_FIRE, BATTLE_ANIM_GFX_SPEED
	anim_battlergfx_2row
	anim_bgp $f8
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, BG_EFFECT_USER, $0
	anim_wait 8
	anim_sound 6, 2, SFX_SLUDGE_BOMB
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_wait 40
	anim_bgp $1b
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_PURPLE
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_WILL_O_WISP
	anim_sound 0, 0, SFX_SPITE
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_obj BATTLE_ANIM_OBJ_BURNED, 116, 52, $10
	anim_obj BATTLE_ANIM_OBJ_BURNED, 148, 52, $90
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $55, $1, $0
.loop
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 136, 72, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 128, 72, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 144, 72, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 120, 72, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 152, 72, $6
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 112, 72, $8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_FOCUS, 160, 72, $8
	anim_wait 2
	anim_loop 3, .loop
	anim_wait 8
	anim_wait 16
	anim_ret

BattleAnim_Aeroblast:
	anim_2gfx BATTLE_ANIM_GFX_BEAM, BATTLE_ANIM_GFX_AEROBLAST
	anim_bgp $1b
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $50, $4, $10
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_AEROBLAST
	anim_obj BATTLE_ANIM_OBJ_AEROBLAST, 72, 88, $0
	anim_wait 32
	anim_sound 0, 0, SFX_HYPER_BEAM
	anim_obj BATTLE_ANIM_OBJ_BEAM, 80, 84, $0
	anim_wait 2
	anim_sound 0, 1, SFX_HYPER_BEAM
	anim_obj BATTLE_ANIM_OBJ_BEAM, 96, 76, $0
	anim_wait 2
	anim_sound 0, 1, SFX_HYPER_BEAM
	anim_obj BATTLE_ANIM_OBJ_BEAM, 112, 68, $0
	anim_obj BATTLE_ANIM_OBJ_BEAM_TIP, 126, 62, $0
	anim_wait 48
	anim_ret

BattleAnim_Venoshock:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_1gfx BATTLE_ANIM_GFX_POISON
	anim_call BattleAnim_UserObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_BLACK_HUES, $0, $8, $0
	anim_sound 6, 2, SFX_SLUDGE_BOMB
	anim_obj BATTLE_ANIM_OBJ_ACID, 64, 92, $10
	anim_wait 36
	anim_sound 0, 1, SFX_THUNDER
	anim_wait 8
	anim_bgp $1b
	anim_obp0 $30
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_call BattleAnimSub_Sludge
	anim_jump BattleAnim_ShowMon_1

BattleAnim_Spite:
	anim_1gfx BATTLE_ANIM_GFX_ANGELS
	anim_obj BATTLE_ANIM_OBJ_SPITE, 132, 16, $0
	anim_sound 0, 1, SFX_SPITE
	anim_wait 96
	anim_ret

BattleAnim_Snow:
BattleAnim_InSnow:
	anim_1gfx BATTLE_ANIM_GFX_POWDER
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_WHITE_HUES, $0, $8, $0
	anim_obj BATTLE_ANIM_OBJ_SNOW, 11, 0,  0, 0, $0
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SNOW,  9, 0,  0, 0, $1
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SNOW,  7, 0,  0, 0, $2
.loop
	anim_sound 0, 1, SFX_SHINE
	anim_wait 4
	anim_sound 0, 0, SFX_SHINE
	anim_wait 4
	anim_loop 7, .loop
	anim_wait 8
	anim_ret

BattleAnim_KingsShield:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_METALLIC
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_GLOW_YELLOW
	anim_3gfx BATTLE_ANIM_GFX_WHIP, BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_REFLECT
	anim_call BattleAnim_SwordsStub
	anim_wait 28
	anim_clearobjs
	anim_sound 0, 0, SFX_PROTECT
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $0
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $10
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $20
	anim_obj BATTLE_ANIM_OBJ_DAZZLE, 72, 80, $30
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_METALLIC
	anim_wait 16
	anim_sound 0, 0, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_HARDEN, 48, 84, $0
	anim_wait 32
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_DEFAULT
	anim_wait 8
	anim_ret

BattleAnim_Protect:
	anim_1gfx BATTLE_ANIM_GFX_OBJECTS
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_PROTECT, 80, 80, $0
	anim_obj BATTLE_ANIM_OBJ_PROTECT, 80, 80, $d
	anim_obj BATTLE_ANIM_OBJ_PROTECT, 80, 80, $1a
	anim_obj BATTLE_ANIM_OBJ_PROTECT, 80, 80, $27
	anim_obj BATTLE_ANIM_OBJ_PROTECT, 80, 80, $34
	anim_sound 0, 0, SFX_PROTECT
	anim_wait 96
	anim_ret

BattleAnim_ScaryFace:
	anim_1gfx BATTLE_ANIM_GFX_BEAM
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_call BattleAnimSub_EyeBeams
	anim_wait 48
	anim_ret

BattleAnim_VoltSwitch:
	anim_3gfx BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_VOLT_SWITCH, BATTLE_ANIM_GFX_LIGHTNING
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $4, $0
	anim_battlergfx_2row
	anim_sound 0, 0, SFX_WARP_TO
	anim_call BattleAnimSub_EnergyOrb
	anim_wait 12
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH, 64, 92, $4
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH_SPARKS, 64, 92, $5c
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH_SPARKS, 76, 84, $d0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH_SPARKS, 108, 76, $e8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH_SPARKS, 112, 68, $50
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH_SPARKS, 100, 60, $5c
	anim_wait 4
	anim_sound 0, 0, SFX_THUNDERSHOCK
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $10, $ff
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, $1, $0
.loop
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH_SPARKS, 132, 56, $5c
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH_SPARKS, 132, 56, $e8
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH_SPARKS, 128, 56, $d0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_VOLT_SWITCH_SPARKS, 156, 56, $50
	anim_wait 2
	anim_loop 8, .loop
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_wait 4
	anim_ret

BattleAnim_SuckerPunch:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_HIT
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 104, 34, $0
	anim_wait 2
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 124, 34, $0
	anim_wait 2
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 144, 34, $0
	anim_wait 16
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 156, 52, $0
	anim_wait 2
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 138, 52, $0
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 122, 52, $0
	anim_wait 12
	anim_ret

BattleAnim_Dynamicpunch:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_EXPLOSION
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_PUNCH_SHAKE, 136, 56, $43
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $12
	anim_call BattleAnimSub_Explosion2
	anim_wait 16
	anim_ret

BattleAnim_SludgeBomb:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_2gfx BATTLE_ANIM_GFX_EGG, BATTLE_ANIM_GFX_POISON
	anim_bgeffect BATTLE_BG_EFFECT_BLACK_HUES, $0, $8, $0
	anim_sound 6, 2, SFX_SLUDGE_BOMB
	anim_obj BATTLE_ANIM_OBJ_SLUDGE_BOMB, 64, 92, $10
	anim_wait 36
	anim_jump BattleAnimSub_Sludge

BattleAnim_MudSlap:
	anim_1gfx BATTLE_ANIM_GFX_SAND
	anim_obp0 $fc
	anim_call BattleAnimSub_SandOrMud
	anim_wait 32
	anim_ret

BattleAnim_Spikes:
	anim_1gfx BATTLE_ANIM_GFX_MISC
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SPIKES, 48, 88, $20
	anim_wait 8
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SPIKES, 48, 88, $30
	anim_wait 8
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SPIKES, 48, 88, $28
	anim_wait 32
	anim_ret

BattleAnim_ToxicSpikes:
	anim_call BattleAnim_Spikes
	anim_1gfx BATTLE_ANIM_GFX_POISON
	anim_jump BattleAnimSub_Sludge

BattleAnim_Foresight:
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_sound 0, 1, SFX_FORESIGHT
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 132, 40, $0
	anim_wait 24
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING, $0, BG_EFFECT_TARGET, $40
	anim_wait 64
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_BLACK_REPEATING
	anim_wait 8
	anim_ret

BattleAnim_DestinyBond:
	anim_1gfx BATTLE_ANIM_GFX_ANGELS
	anim_bgp $1b
	anim_obp0 $0
	anim_if_param_equal $1, .fainted
	anim_sound 6, 2, SFX_WHIRLWIND
	anim_obj BATTLE_ANIM_OBJ_DESTINY_BOND, 44, 120, $2
	anim_wait 64
	anim_ret

.fainted:
	anim_obj BATTLE_ANIM_OBJ_DESTINY_BOND, 132, 76, $0
	anim_sound 0, 1, SFX_KINESIS
	anim_bgeffect BATTLE_BG_EFFECT_RETURN_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 32
	anim_ret

BattleAnim_PerishSong:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BLUE
	anim_1gfx BATTLE_ANIM_GFX_NOISE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_sound 0, 2, SFX_PERISH_SONG
	anim_obj BATTLE_ANIM_OBJ_PERISH_SONG, 88, 0, $0
	anim_obj BATTLE_ANIM_OBJ_PERISH_SONG, 88, 0, $8
	anim_obj BATTLE_ANIM_OBJ_PERISH_SONG, 88, 0, $10
	anim_obj BATTLE_ANIM_OBJ_PERISH_SONG, 88, 0, $18
	anim_obj BATTLE_ANIM_OBJ_PERISH_SONG, 88, 0, $20
	anim_obj BATTLE_ANIM_OBJ_PERISH_SONG, 88, 0, $28
	anim_obj BATTLE_ANIM_OBJ_PERISH_SONG, 88, 0, $30
	anim_obj BATTLE_ANIM_OBJ_PERISH_SONG, 88, 0, $38
	anim_wait 128
	anim_ret

BattleAnim_SandTomb:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BROWN
	anim_2gfx BATTLE_ANIM_GFX_SAND, BATTLE_ANIM_GFX_WIND
	anim_call BattleAnimSub_SandOrMud
.loop
	anim_sound 0, 1, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_GUST, 132, 72, $0
	anim_wait 6
	anim_loop 9, .loop
	anim_wait 24
	anim_ret

BattleAnim_SilverWind:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_sound 0, 1, SFX_GAME_FREAK_LOGO_GS
	anim_bgeffect BATTLE_BG_EFFECT_WHIRLPOOL, $0, $0, $0
.loop	
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_SPARKLE, 64, 88, $4
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_SPARKLE, 64, 80, $4
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_SPARKLE, 64, 96, $4
	anim_wait 8
	anim_loop 4, .loop
	anim_wait 4
	anim_2gfx BATTLE_ANIM_GFX_WIND, BATTLE_ANIM_GFX_HIT
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_call BattleAnim_Gust.loop
	anim_incbgeffect BATTLE_BG_EFFECT_WHIRLPOOL
	anim_wait 16
	anim_ret

BattleAnim_FreezeDry:
	anim_1gfx BATTLE_ANIM_GFX_ICE
.loop
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_POWDER_SNOW, 64, 88, $23
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_POWDER_SNOW, 64, 80, $24
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_POWDER_SNOW, 64, 96, $23
	anim_wait 2
	anim_loop 3, .loop
	anim_bgeffect BATTLE_BG_EFFECT_WHITE_HUES, $0, $8, $0
	anim_wait 24
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_ICE_BUILDUP, 136, 74, $10
	anim_wait 16
	anim_call BattleAnimSub_Ice
	anim_wait 32
	anim_ret

BattleAnim_IcyWind:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_ICE
	anim_1gfx BATTLE_ANIM_GFX_ICE
.loop
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_POWDER_SNOW, 64, 88, $23
	anim_wait 2
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_POWDER_SNOW, 64, 80, $24
	anim_wait 2
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_POWDER_SNOW, 64, 96, $23
	anim_wait 2
	anim_loop 2, .loop
	anim_bgeffect BATTLE_BG_EFFECT_WHITE_HUES, $0, $8, $0
	anim_wait 40
	anim_jump BattleAnimSub_Ice

BattleAnim_Outrage:
	anim_3gfx BATTLE_ANIM_GFX_SWIRL, BATTLE_ANIM_GFX_VORTEX, BATTLE_ANIM_GFX_FIRE
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_DRAGONBREATH
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_DRAGONBREATH
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $8, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_Y, $88, $1, $8
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING, $0, BG_EFFECT_USER, $20
	anim_sound 0, 1, SFX_OUTRAGE
.loop
	anim_obj BATTLE_ANIM_OBJ_SWIRL_SHORT, 44, 96, $0
	anim_wait 8
	anim_loop 7, .loop
	anim_incbgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING
	anim_obj BATTLE_ANIM_OBJ_VORTEX, 44, 96, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED, $0, $4, $0
.loop2
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $38
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $10
	anim_wait 6
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $2a
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $4
	anim_wait 6
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $18
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $3b
	anim_wait 6
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $1a
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $0a
	anim_wait 6
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $1e
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 48, 96, $30
	anim_wait 6
	anim_loop 2, .loop2
	anim_wait 16
	anim_ret

BattleAnim_GigaDrain:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_GREEN
	anim_2gfx BATTLE_ANIM_GFX_BUBBLE, BATTLE_ANIM_GFX_CHARGE
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MONS_TO_BLACK_REPEATING, $0, BG_EFFECT_TARGET, $10
	anim_sound 6, 3, SFX_GIGA_DRAIN
	anim_obj BATTLE_ANIM_OBJ_DRAIN, 132, 44, $0
	anim_obj BATTLE_ANIM_OBJ_DRAIN, 132, 44, $8
	anim_obj BATTLE_ANIM_OBJ_DRAIN, 132, 44, $10
	anim_obj BATTLE_ANIM_OBJ_DRAIN, 132, 44, $18
	anim_obj BATTLE_ANIM_OBJ_DRAIN, 132, 44, $20
	anim_obj BATTLE_ANIM_OBJ_DRAIN, 132, 44, $28
	anim_obj BATTLE_ANIM_OBJ_DRAIN, 132, 44, $30
	anim_obj BATTLE_ANIM_OBJ_DRAIN, 132, 44, $38
	anim_wait 176
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MONS_TO_BLACK_REPEATING
	anim_call BattleAnim_ShowMon_0
	anim_wait 1
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_call BattleAnimSub_Glimmer
	anim_ret

BattleAnim_FireFang:
	anim_call BattleAnim_Bite
	anim_clearobjs
	anim_1gfx BATTLE_ANIM_GFX_FIRE
	anim_jump BattleAnimSub_Fire

BattleAnim_Charm:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_PINK
	anim_1gfx BATTLE_ANIM_GFX_OBJECTS
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_WOBBLE_MON, $0, BG_EFFECT_USER, $0
	anim_sound 0, 0, SFX_ATTRACT
	anim_obj BATTLE_ANIM_OBJ_HEART, 64, 80, $0
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_WOBBLE_MON
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Rollout:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 0, 0, SFX_SPARK
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_ROLLOUT, $60, $1, $1
	anim_bgeffect BATTLE_BG_EFFECT_BODY_SLAM, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG, 136, 40, $0
	anim_wait 8
	anim_jump BattleAnim_ShowMon_0

BattleAnim_FalseSwipe:
	anim_2gfx BATTLE_ANIM_GFX_SHINE, BATTLE_ANIM_GFX_CUT
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 152, 40, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 136, 40, $0
	anim_wait 32
	anim_ret

BattleAnim_Swagger:
	anim_2gfx BATTLE_ANIM_GFX_MISC, BATTLE_ANIM_GFX_WIND
.loop
	anim_sound 0, 0, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SWAGGER, 72, 88, $44
	anim_wait 32
	anim_loop 2, .loop
	anim_wait 32
	anim_sound 0, 1, SFX_KINESIS_2
	anim_obj BATTLE_ANIM_OBJ_ANGER, 104, 40, $0
	anim_wait 48
	anim_ret

BattleAnim_Scald:
	anim_3gfx BATTLE_ANIM_GFX_HIT_2, BATTLE_ANIM_GFX_MISC, ANIM_GFX_SMOKE_PUFF
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WATER
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_WATER
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_VERY_BRIGHT
	anim_bgp $90
	anim_sound 0, 1, SFX_SURF
	anim_obj ANIM_OBJ_SCALD, 64, 88, $4
	anim_wait 4
	anim_obj ANIM_OBJ_SCALD, 64, 88, $4
	anim_wait 4
	anim_obj ANIM_OBJ_SCALD, 64, 88, $4
	anim_wait 4
.loop
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 52, $0
	anim_obj ANIM_OBJ_SCALD, 64, 88, $4
	anim_obj ANIM_OBJ_SCALD_STEAM, 120, 46, $30
	anim_wait 1
	anim_obj ANIM_OBJ_SCALD_STEAM, 144, 34, $30
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 52, $0
	anim_obj ANIM_OBJ_SCALD, 64, 88, $4
	anim_wait 4
	anim_loop 7, .loop
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 52, $0
	anim_obj ANIM_OBJ_SCALD_STEAM, 120, 46, $30
	anim_wait 1
	anim_obj ANIM_OBJ_SCALD_STEAM, 144, 34, $30
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 52, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 52, $0
	anim_wait 4
	anim_obj ANIM_OBJ_SCALD_STEAM, 120, 46, $30
	anim_wait 1
	anim_obj ANIM_OBJ_SCALD_STEAM, 144, 34, $30
	anim_wait 7
	anim_setobjpal PAL_BATTLE_BG_TARGET, PAL_BTLCUSTOM_FIRE
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MONS_TO_BLACK_REPEATING, $0, $0, $40
	anim_sound 0, 1, SFX_POISON_STING
.loop2
	anim_obj ANIM_OBJ_SCALD_STEAM, 120, 46, $30
	anim_wait 1
	anim_obj ANIM_OBJ_SCALD_STEAM, 144, 34, $30
	anim_wait 8
	anim_loop 6, .loop2
	anim_wait 8
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MONS_TO_BLACK_REPEATING
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_BLUE
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GRAY
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_YELLOW
	anim_setobjpal PAL_BATTLE_BG_TARGET, PAL_BTLCUSTOM_DEFAULT
	anim_ret

BattleAnim_WildCharge:
	anim_3gfx BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_LIGHTNING, BATTLE_ANIM_GFX_EXPLOSION
	anim_battlergfx_1row
	anim_bgp $1b
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_SWORDS_DANCE
	anim_call BattleAnimSub_EnergyOrb
	anim_wait 12
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj BATTLE_ANIM_OBJ_THUNDER_WAVE, 48, 92, $0
	anim_wait 24
	anim_setobj $9, $3
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_2ROW, $0, $0, $0
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_sound 0, 0, SFX_SPARK
	anim_wait 6
	anim_sound 0, 0, SFX_SPARK
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 4
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $50
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 1
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_obj BATTLE_ANIM_OBJ_THUNDERBOLT_BALL, 136, 56, $2
	anim_obj BATTLE_ANIM_OBJ_SPARKS_CIRCLE_BIG, 136, 56, $0
	anim_wait 32
	anim_ret

BattleAnim_Spark:
	anim_call BattleAnim_ChargedUpSub
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_sound 0, 0, SFX_SPARK
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 4
	anim_incobj 2
	anim_wait 1
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_obj BATTLE_ANIM_OBJ_THUNDERBOLT_BALL, 136, 56, $2
	anim_obj BATTLE_ANIM_OBJ_SPARKS_CIRCLE, 136, 56, $0
	anim_wait 32
	anim_ret

BattleAnim_ChargedUpSub:
	anim_2gfx BATTLE_ANIM_GFX_LIGHTNING, BATTLE_ANIM_GFX_EXPLOSION
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $3
	anim_obj BATTLE_ANIM_OBJ_THUNDER_WAVE, 48, 92, $0
	anim_wait 24
	anim_setobj $1, $3
	anim_wait 3
	anim_ret

BattleAnim_SteelWing:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BLUE
	anim_1gfx BATTLE_ANIM_GFX_REFLECT
	anim_obp0 $0
	anim_sound 0, 0, SFX_RAGE
	anim_call BattleAnim_TargetObj_1Row
	anim_call BattleAnimSub_Metallic
	anim_call BattleAnim_ShowMon_0
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_resetobp0
	anim_jump BattleAnim_WingAttack.hit

BattleAnim_MeanLook:
	anim_1gfx BATTLE_ANIM_GFX_PSYCHIC
	anim_obp0 $e0
	anim_sound 0, 1, SFX_MEAN_LOOK
	anim_obj BATTLE_ANIM_OBJ_MEAN_LOOK, 148, 32, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_MEAN_LOOK, 116, 64, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_MEAN_LOOK, 148, 64, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_MEAN_LOOK, 116, 32, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_MEAN_LOOK, 132, 48, $0
	anim_wait 128
	anim_ret

BattleAnim_Attract:
	anim_1gfx BATTLE_ANIM_GFX_OBJECTS
.loop
	anim_sound 0, 0, SFX_ATTRACT
	anim_obj BATTLE_ANIM_OBJ_ATTRACT, 44, 80, $2
	anim_wait 8
	anim_loop 5, .loop
	anim_wait 128
	anim_ret

BattleAnim_SleepTalk:
	anim_1gfx BATTLE_ANIM_GFX_STATUS
.loop
	anim_sound 0, 0, SFX_STRENGTH
	anim_obj BATTLE_ANIM_OBJ_ASLEEP, 64, 80, $0
	anim_wait 40
	anim_loop 2, .loop
	anim_wait 32
	anim_ret

BattleAnim_HealBell:
	anim_2gfx BATTLE_ANIM_GFX_MISC, BATTLE_ANIM_GFX_NOISE
	anim_obj BATTLE_ANIM_OBJ_HEAL_BELL, 72, 56, $0
	anim_wait 32
.loop
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BLUE
	anim_sound 0, 0, SFX_HEAL_BELL
	anim_obj BATTLE_ANIM_OBJ_HEAL_BELL_NOTE, 72, 52, $0
	anim_wait 8
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_sound 0, 0, SFX_HEAL_BELL
	anim_obj BATTLE_ANIM_OBJ_HEAL_BELL_NOTE, 72, 52, $1
	anim_wait 8
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_sound 0, 0, SFX_HEAL_BELL
	anim_obj BATTLE_ANIM_OBJ_HEAL_BELL_NOTE, 72, 52, $2
	anim_wait 8
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_sound 0, 0, SFX_HEAL_BELL
	anim_obj BATTLE_ANIM_OBJ_HEAL_BELL_NOTE, 72, 52, $0
	anim_wait 8
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PINK
	anim_sound 0, 0, SFX_HEAL_BELL
	anim_obj BATTLE_ANIM_OBJ_HEAL_BELL_NOTE, 72, 52, $2
	anim_wait 8
	anim_loop 4, .loop
	anim_wait 64
	anim_ret

BattleAnim_Return:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN, $0, BG_EFFECT_USER, $0
	anim_sound 0, 0, SFX_RETURN
	anim_wait 64
	anim_incbgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_BODY_SLAM, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG, 136, 40, $0
	anim_wait 8
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_AuraSphere:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_BUBBLE
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BUBBLE
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_BUBBLE
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_YELLOW
	anim_4gfx BATTLE_ANIM_GFX_VORTEX, BATTLE_ANIM_GFX_GLOW, BATTLE_ANIM_GFX_WIND_BG, BATTLE_ANIM_GFX_SWIRL
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_call BattleAnimSub_AgilityMinor
	anim_sound 0, 1, SFX_OUTRAGE
.loop
	anim_obj BATTLE_ANIM_OBJ_SWIRL_SHORT, 44, 96, $0
	anim_wait 8
	anim_loop 4, .loop
	anim_obj BATTLE_ANIM_OBJ_VORTEX, 44, 96, $0
	anim_wait 64
	anim_clearobjs
	anim_sound 0, 1, SFX_SLUDGE_BOMB
	anim_obj BATTLE_ANIM_OBJ_SHRINKING_GLOW, 44, 96, $4
	anim_wait 10
	anim_3gfx BATTLE_ANIM_GFX_BIG_GLOW_CLEAR, BATTLE_ANIM_GFX_AURA_SPHERE, BATTLE_ANIM_GFX_WIND_BG
	anim_sound 0, 1, SFX_MEGA_PUNCH
.loop2
	anim_obj BATTLE_ANIM_OBJ_AURA_SPHERE, 64, 88, $6
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $08, $2, $0
	anim_sound 0, 1, SFX_AEROBLAST
	anim_obj BATTLE_ANIM_OBJ_BIG_GLOW_CLEAR, 136, 48, $0
	anim_wait 8
	anim_clearobjs
	anim_wait 32
	anim_ret

BattleAnim_Safeguard:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BLUE
	anim_1gfx BATTLE_ANIM_GFX_MISC
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_SAFEGUARD, 80, 80, $0
	anim_obj BATTLE_ANIM_OBJ_SAFEGUARD, 80, 80, $d
	anim_obj BATTLE_ANIM_OBJ_SAFEGUARD, 80, 80, $1a
	anim_obj BATTLE_ANIM_OBJ_SAFEGUARD, 80, 80, $27
	anim_obj BATTLE_ANIM_OBJ_SAFEGUARD, 80, 80, $34
	anim_sound 0, 0, SFX_PROTECT
	anim_wait 96
	anim_ret

BattleAnim_PainSplit:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_OBJECTS
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_BODY_SLAM, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT, 112, 48, $0
	anim_obj BATTLE_ANIM_OBJ_HIT, 76, 96, $0
	anim_wait 8
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_FlareBlitz:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_FIRE
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_FIRE
	anim_2gfx BATTLE_ANIM_GFX_FIRE, BATTLE_ANIM_GFX_HIT
	anim_battlergfx_2row
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING, $0, $1, $20
.loop
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_FLARE_BLITZ, 44, 108, $6
	anim_wait 2
	anim_obj ANIM_OBJ_FLARE_BLITZ, 36, 108, $6
	anim_wait 2
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_FLARE_BLITZ, 52, 108, $8
	anim_wait 2
	anim_obj ANIM_OBJ_FLARE_BLITZ, 28, 108, $8
	anim_wait 2
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_FLARE_BLITZ, 60, 108, $6
	anim_wait 2
	anim_obj ANIM_OBJ_FLARE_BLITZ, 20, 108, $8
	anim_wait 2
	anim_obj ANIM_OBJ_FLARE_BLITZ, 68, 108, $8
	anim_wait 2
	anim_loop 3, .loop
	anim_wait 16
	anim_incbgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, $0, $0
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, $1, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_wait 1
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED, $0, $4, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $30, $2, $0
	anim_sound 0, 0, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 4
	anim_setobjpal PAL_BATTLE_BG_TARGET, PAL_BTLCUSTOM_FIRE ; the target burns
	anim_sound 0, 0, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $28
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $30
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $38
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $20
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $8
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $18
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $4
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $2b
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $14
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $3b
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $24
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_RADIAL_FLAME, 136, 56, $b
	anim_sound 0, 0, SFX_KARATE_CHOP
	anim_wait 2
	anim_sound 0, 0, SFX_KARATE_CHOP
	anim_wait 32
	anim_wait 1
	anim_clearobjs
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_YELLOW
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_RED
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GRAY
	anim_setobjpal PAL_BATTLE_BG_TARGET, PAL_BTLCUSTOM_DEFAULT
	anim_ret

BattleAnim_FlareBlitz_Stub:
	anim_2gfx BATTLE_ANIM_GFX_FIRE, BATTLE_ANIM_GFX_HIT
	anim_battlergfx_2row
.loop
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_FLARE_BLITZ, 44, 108, $6
	anim_wait 2
	anim_obj ANIM_OBJ_FLARE_BLITZ, 36, 108, $6
	anim_wait 2
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_FLARE_BLITZ, 52, 108, $8
	anim_wait 2
	anim_obj ANIM_OBJ_FLARE_BLITZ, 28, 108, $8
	anim_wait 2
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_FLARE_BLITZ, 60, 108, $6
	anim_wait 2
	anim_obj ANIM_OBJ_FLARE_BLITZ, 20, 108, $8
	anim_wait 2
	anim_obj ANIM_OBJ_FLARE_BLITZ, 68, 108, $8
	anim_wait 2
	anim_loop 3, .loop
	anim_wait 16
	anim_ret

BattleAnim_SacredFire:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_1gfx BATTLE_ANIM_GFX_FIRE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
.loop
	anim_sound 0, 0, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_SACRED_FIRE, 6, 0, 13, 0, $0
	anim_wait 8
	anim_loop 8, .loop
	anim_wait 96
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_sound 0, 1, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, -15, 0, 6, 0, $1
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, -15, 0, 6, 0, $4
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, -15, 0, 6, 0, $5
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_wait 4
	anim_incobj 9
	anim_wait 8
	anim_ret

BattleAnim_Megahorn:
	anim_2gfx BATTLE_ANIM_GFX_HORN, BATTLE_ANIM_GFX_HIT
	anim_battlergfx_2row
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $30, $2, $0
	anim_wait 48
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, BG_EFFECT_TARGET, $0
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj BATTLE_ANIM_OBJ_HORN, 72, 80, $1
	anim_wait 11
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_TARGET, $0
	anim_incobj 1
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $10
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $30, $3, $0
.loop
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 16
	anim_loop 3, .loop
	anim_ret

BattleAnim_BatonPass:
	anim_1gfx BATTLE_ANIM_GFX_MISC
	anim_obj BATTLE_ANIM_OBJ_BATON_PASS, 44, 104, $20
	anim_sound 0, 0, SFX_BATON_PASS
	anim_call BattleAnimSub_Return
	anim_wait 64
	anim_ret

BattleAnim_Encore:
	anim_1gfx BATTLE_ANIM_GFX_OBJECTS
	anim_obj BATTLE_ANIM_OBJ_ENCORE_HAND, 64, 80, $90
	anim_obj BATTLE_ANIM_OBJ_ENCORE_HAND, 64, 80, $10
	anim_sound 0, 0, SFX_ENCORE
	anim_wait 16
	anim_obj BATTLE_ANIM_OBJ_ENCORE_STAR, 64, 72, $2c
	anim_wait 32
	anim_obj BATTLE_ANIM_OBJ_ENCORE_STAR, 64, 72, $34
	anim_wait 16
	anim_ret

BattleAnim_Pursuit:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_METALLIC
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_SpinGuard:
	anim_1gfx BATTLE_ANIM_GFX_WIND
	anim_obp0 $e4
.loop
	anim_sound 0, 0, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_RAPID_SPIN, 44, 112, $0
	anim_wait 2
	anim_loop 5, .loop
	anim_wait 24
	anim_ret

BattleAnim_RapidSpin:
	anim_2gfx BATTLE_ANIM_GFX_WIND, BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_SpinGuard
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_BODY_SLAM, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_resetobp0
	anim_sound 0, 1, SFX_MEGA_KICK
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_obj BATTLE_ANIM_OBJ_HIT, 136, 40, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 4
	anim_incobj 6
	anim_wait 1
	anim_ret

BattleAnim_IronHead:
	anim_setobjpal PAL_BATTLE_OB_BROWN, PAL_BTLCUSTOM_BRIGHT
	anim_3gfx BATTLE_ANIM_GFX_ROCKS, BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_REFLECT
	anim_obp0 $0
	anim_sound 0, 0, SFX_RAGE
	anim_call BattleAnim_TargetObj_1Row
	anim_call BattleAnimSub_Metallic
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_wait 6
	anim_sound 0, 1, SFX_HEADBUTT
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_wait 2
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_clearobjs
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 128, 56, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $28
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $10
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $e8
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $9c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $d0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $1c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $50
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $dc
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 128, 64, $90
	anim_wait 32
	anim_jump BattleAnim_ShowMon_0

BattleAnim_MetalClaw:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BLUE
	anim_1gfx BATTLE_ANIM_GFX_REFLECT
	anim_obp0 $0
	anim_sound 0, 0, SFX_RAGE
	anim_call BattleAnim_TargetObj_1Row
	anim_call BattleAnimSub_Metallic
	anim_call BattleAnim_ShowMon_0
	anim_1gfx BATTLE_ANIM_GFX_CUT
	anim_resetobp0
	anim_sound 0, 1, SFX_SCRATCH
	anim_obj BATTLE_ANIM_OBJ_CUT_DOWN_LEFT, 144, 48, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_DOWN_LEFT, 140, 44, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_DOWN_LEFT, 136, 40, $0
	anim_wait 32
	anim_ret

; Morning Sun's animation during the morning & day
BattleAnim_HealingLight:
	anim_if_param_equal $1, BattleAnim_Moonlight
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_sound 0, 0, SFX_MORNING_SUN
.loop
	anim_obj BATTLE_ANIM_OBJ_MORNING_SUN, 16, 48, $88
	anim_wait 6
	anim_loop 5, .loop
	anim_wait 32
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_GREEN
	anim_call BattleAnimSub_Glimmer
	anim_ret

; Moonlight's animation during the evening and night
BattleAnim_Moonlight:
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_bgp $1b
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_obj BATTLE_ANIM_OBJ_MOONLIGHT, 0, 40, $0
	anim_obj BATTLE_ANIM_OBJ_MOONLIGHT, 16, 56, $0
	anim_obj BATTLE_ANIM_OBJ_MOONLIGHT, 32, 72, $0
	anim_obj BATTLE_ANIM_OBJ_MOONLIGHT, 48, 88, $0
	anim_obj BATTLE_ANIM_OBJ_MOONLIGHT, 64, 104, $0
	anim_wait 1
	anim_sound 0, 0, SFX_MOONLIGHT
	anim_wait 63
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	; fallthrough

BattleAnimSub_Glimmer:
	anim_sound 0, 0, SFX_METRONOME
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 24, 64, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 56, 104, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 24, 104, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 56, 64, $0
	anim_wait 5
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 40, 84, $0
	anim_wait 37
	anim_ret

BattleAnim_InSandstorm:
BattleAnim_Sandstorm:
	anim_1gfx BATTLE_ANIM_GFX_POWDER
	anim_obj BATTLE_ANIM_OBJ_SANDSTORM, 88, 0, $0
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SANDSTORM, 72, 0, $1
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SANDSTORM, 56, 0, $2
.loop
	anim_sound 0, 1, SFX_MENU
	anim_wait 8
	anim_loop 8, .loop
	anim_wait 8
	anim_ret

BattleAnim_PowderSnow:
	anim_1gfx BATTLE_ANIM_GFX_ICE
	anim_bgeffect BATTLE_BG_EFFECT_WHITE_HUES, $0, $8, $0
	anim_obj ANIM_OBJ_SNOW, 88, 0, $0
	anim_wait 8
	anim_obj ANIM_OBJ_SNOW, 72, 0, $1
	anim_wait 8
	anim_obj ANIM_OBJ_SNOW, 56, 0, $2
.loop
	anim_sound 0, 1, SFX_SHINE
	anim_wait 8
	anim_loop 8, .loop
	anim_wait 8
	anim_ret

BattleAnim_Crunch:
	anim_2gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_HIT
	anim_bgp $1b
	anim_obp0 $c0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $20, $2, $0
	anim_obj BATTLE_ANIM_OBJ_BITE, 136, 56, $a8
	anim_obj BATTLE_ANIM_OBJ_BITE, 136, 56, $28
	anim_wait 8
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 144, 48, $18
	anim_wait 16
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 128, 64, $18
	anim_wait 8
	anim_ret

BattleAnim_HiddenPower:
	anim_1gfx BATTLE_ANIM_GFX_CHARGE
	anim_call BattleAnimSub_HiddenPowerPal
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING, $0, $1, $20
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $0
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $8
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $10
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $18
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $20
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $28
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $30
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $38
	anim_call BattleAnim_HiddenSfxSub
	anim_incbgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING
	anim_call BattleAnim_ShowMon_0
	anim_call BattleAnim_HiddenSpinningSub
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_HiddenForce:
	anim_1gfx BATTLE_ANIM_GFX_CHARGE
	anim_call BattleAnimSub_HiddenPowerPal
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING, $0, $1, $20
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $0
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $8
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $10
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $18
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $20
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $28
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $30
	anim_obj BATTLE_ANIM_OBJ_HIDDEN_POWER, 44, 88, $38
	anim_call BattleAnim_HiddenSfxSub
	anim_incbgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING
	anim_call BattleAnim_ShowMon_0
	anim_call BattleAnim_HiddenSpinningSub
	anim_2gfx BATTLE_ANIM_GFX_EGG, BATTLE_ANIM_GFX_EXPLOSION; bombs start here
	anim_sound 0, 0, SFX_SWITCH_POKEMON
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $3
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnimSub_HiddenPowerPal:
	anim_if_param_equal FIGHTING, .fighting
	anim_if_param_equal FLYING, .flying
	anim_if_param_equal POISON, .poison
	anim_if_param_equal GROUND, .ground
	anim_if_param_equal ROCK, .rock
	anim_if_param_equal BUG, .bug
	anim_if_param_equal GHOST, .ghost
	anim_if_param_equal STEEL, .steel
	anim_if_param_equal FIRE, .fire
	anim_if_param_equal WATER, .water
	anim_if_param_equal GRASS, .grass
	anim_if_param_equal ELECTRIC, .electric
	anim_if_param_equal PSYCHIC_TYPE, .psychic
	anim_if_param_equal ICE, .ice
	anim_if_param_equal DRAGON, .dragon
	anim_if_param_equal DARK, .dark
	anim_if_param_equal FAIRY, .fairy
	anim_ret
.fighting
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_FIGHTING
	anim_ret
.flying
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_FLYING
	anim_ret
.poison
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_PURPLE
	anim_ret
.ground
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_GROUND
	anim_ret
.rock
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_ROCK
	anim_ret
.bug
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_BUG
	anim_ret
.dragon
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_DRAGON
	anim_ret
.dark
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_DARK
	anim_ret
.steel
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_STEEL
	anim_ret
.fire
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_ret
.water
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_WATER
	anim_ret
.grass
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_GREEN
	anim_ret
.electric
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_YELLOW
	anim_ret
.psychic
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_PSYCHIC
	anim_ret
.ice
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_ICE
	anim_ret
.ghost
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_HP_GHOST
	anim_ret
.fairy
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_PINK
	anim_ret

BattleAnim_RunicPower:
	anim_1gfx ANIM_GFX_UNOWN
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING, $0, $1, $20
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj ANIM_OBJ_UNOWN, 44, 88, $0
	anim_obj ANIM_OBJ_UNOWN, 44, 88, $e
	anim_obj ANIM_OBJ_UNOWN, 44, 88, $1c
	anim_obj ANIM_OBJ_UNOWN, 44, 88, $2a
	anim_obj ANIM_OBJ_UNOWN, 44, 88, $38
	anim_call BattleAnim_HiddenSfxSub
	anim_incbgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING
	anim_call BattleAnim_ShowMon_0
	anim_call BattleAnim_HiddenSpinningSub
	anim_1gfx BATTLE_ANIM_GFX_EXPLOSION
	anim_call BattleAnimSub_Explosion2
	anim_wait 32
	anim_ret

BattleAnim_HiddenSfxSub:
.loop
	anim_sound 0, 4, SFX_SWORDS_DANCE
	anim_wait 8
	anim_loop 6, .loop
	anim_ret

BattleAnim_HiddenSpinningSub:
	anim_wait 1
	anim_incobj  2
	anim_incobj  3
	anim_incobj  4
	anim_incobj  5
	anim_incobj  6
	anim_incobj  7
	anim_incobj  8
	anim_incobj  9
	anim_wait 16
	anim_ret

BattleAnim_DragonClaw:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_DRAGONBREATH
	anim_call BattleAnim_FlareBlitz_Stub
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_DRAGONBREATH
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_DRAGONBREATH
	anim_1gfx BATTLE_ANIM_GFX_CUT
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_DOWN_LEFT, 144, 48, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_DOWN_LEFT, 140, 44, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_DOWN_LEFT, 136, 40, $0
	anim_wait 32
	anim_ret

BattleAnim_RainDance:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_WATER
	anim_1gfx BATTLE_ANIM_GFX_WATER
	anim_bgp $f8
	anim_sound 0, 1, SFX_RAIN_DANCE
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $0
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $1
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 96
	anim_ret

BattleAnim_SunnyDay:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_YELLOW
	anim_1gfx BATTLE_ANIM_GFX_WATER
	anim_bgp $90
	anim_sound 0, 1, SFX_MORNING_SUN
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 96
	anim_ret

BattleAnim_MirrorCoat:
	anim_2gfx BATTLE_ANIM_GFX_REFLECT, BATTLE_ANIM_GFX_SPEED
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_MIRROR_COAT
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $6, $0
	anim_sound 0, 0, SFX_METRONOME
.loop
	anim_obj BATTLE_ANIM_OBJ_SCREEN, 72, 80, $0
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_SPARKLE, 64, 72, $4
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_SPARKLE, 64, 88, $4
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_SPARKLE, 64, 80, $4
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SHOOTING_SPARKLE, 64, 96, $4
	anim_wait 8
	anim_loop 3, .loop
	anim_wait 32
	anim_ret

BattleAnim_NastyPlot:
	anim_1gfx BATTLE_ANIM_GFX_STATUS
	anim_sound 0, 0, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_1, 64, 88, $2
	anim_wait 16
	anim_sound 0, 0, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_1, 68, 88, $1
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_1, 28, 88, $2
	anim_wait 16
	anim_sound 0, 0, SFX_LICK
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_1, 72, 88, $0
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_1, 24, 88, $1
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_2, 46, 80, $2
	anim_wait 16
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_1, 20, 88, $0
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_2, 46, 80, $1
	anim_wait 16
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_2, 46, 80, $0
	anim_wait 32
	anim_clearobjs
	anim_wait 1
	anim_2gfx BATTLE_ANIM_GFX_OBJECTS_SURPRISED, BATTLE_ANIM_GFX_MISC
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_HAND, 48, 72, $0
	anim_sound 0, 1, SFX_FORESIGHT
	anim_obj BATTLE_ANIM_OBJ_NASTY_PLOT_SURPRISED, 48, 72, $0
	anim_wait 24
	anim_ret

BattleAnim_Extremespeed:
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_call BattleAnimSub_SpeedLines
	anim_wait 12
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_WIND
	anim_call BattleAnimSub_Agility
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $6, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $0a, $2, $0
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 120, 52, $0
	anim_wait 5
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 44, $0
	anim_wait 5
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 152, 48, $0
	anim_wait 24
	anim_clearobjs
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 16
	anim_ret

BattleAnim_Ancientpower:
	anim_2gfx BATTLE_ANIM_GFX_ROCKS, BATTLE_ANIM_GFX_HIT
	anim_sound 0, 0, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_ANCIENTPOWER, 64, 108, $20
	anim_wait 8
	anim_sound 0, 0, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_ANCIENTPOWER, 75, 102, $20
	anim_wait 8
	anim_sound 0, 0, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_ANCIENTPOWER, 85, 97, $20
	anim_wait 8
	anim_sound 0, 0, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_ANCIENTPOWER, 96, 92, $20
	anim_wait 8
	anim_sound 0, 1, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_ANCIENTPOWER, 106, 87, $20
	anim_wait 8
	anim_sound 0, 1, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_ANCIENTPOWER, 116, 82, $20
	anim_wait 8
	anim_sound 0, 1, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_ANCIENTPOWER, 126, 77, $20
	anim_wait 8
	anim_sound 0, 1, SFX_SPARK
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 8
	anim_ret

BattleAnim_ShadowBall:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_SHADOW_BALL
	anim_2gfx BATTLE_ANIM_GFX_GLOW_SHADOW, BATTLE_ANIM_GFX_SMOKE
	anim_bgp $1b
	anim_obj BATTLE_ANIM_OBJ_GROWING_BALL, 64, 92, $0
.loop
	anim_sound 6, 3, SFX_WARP_TO
	anim_wait 8
	anim_loop 6, .loop
	anim_sound 6, 2, SFX_SLUDGE_BOMB
	anim_obj BATTLE_ANIM_OBJ_SHADOW_BALL, 64, 92, $2
	anim_wait 32
	anim_obj BATTLE_ANIM_OBJ_BALL_POOF, 132, 56, $10
	anim_wait 24
	anim_ret

BattleAnim_StealthRock:
	anim_1gfx BATTLE_ANIM_GFX_ROCKS
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 116, 68, $40
	anim_wait 8
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 156, 68, $30
	anim_wait 8
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 136, 68, $30
	anim_wait 64
	anim_ret

BattleAnim_BrickBreak:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 6, 2, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 136, 24, $30
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 24, $30
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $55, $2, $0
	anim_wait 64
	anim_clearobjs
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 136, 82, $30
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 82, $30
	anim_wait 8
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $3
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_wait 34
	anim_ret

BattleAnim_Whirlpool:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_WATER
	anim_1gfx BATTLE_ANIM_GFX_WIND
	anim_bgeffect BATTLE_BG_EFFECT_WHIRLPOOL, $0, $0, $0
	anim_sound 0, 1, SFX_SURF
	anim_wait 16
.loop
	anim_obj BATTLE_ANIM_OBJ_GUST, 132, 72, $0
	anim_wait 6
	anim_loop 9, .loop
	anim_wait 64
	anim_incbgeffect BATTLE_BG_EFFECT_WHIRLPOOL
	anim_wait 1
	anim_ret

BattleAnimSub_WarpAway:
	anim_sound 0, 0, SFX_WARP_TO
BattleAnim_DiveBomb_Branch:
	anim_obj BATTLE_ANIM_OBJ_WARP, 44, 108, $0
	anim_obj BATTLE_ANIM_OBJ_WARP, 44, 100, $0
	anim_obj BATTLE_ANIM_OBJ_WARP, 44, 92, $0
	anim_obj BATTLE_ANIM_OBJ_WARP, 44, 84, $0
	anim_obj BATTLE_ANIM_OBJ_WARP, 44, 76, $0
	anim_obj BATTLE_ANIM_OBJ_WARP, 44, 68, $0
	anim_obj BATTLE_ANIM_OBJ_WARP, 44, 60, $0
	anim_ret

BattleAnimSub_Explosion1:
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 24, 64, $0
	anim_wait 5
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 56, 104, $0
	anim_wait 5
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 24, 104, $0
	anim_wait 5
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 56, 64, $0
	anim_wait 5
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 40, 84, $0
	anim_ret

BattleAnimSub_Explosion2:
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 148, 32, $0
	anim_wait 5
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 116, 72, $0
	anim_wait 5
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 148, 72, $0
	anim_wait 5
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 116, 32, $0
	anim_wait 5
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION1, 132, 52, $0
	anim_ret

BattleAnimSub_Sound:
	anim_obj BATTLE_ANIM_OBJ_SOUND, 64, 76, $0
	anim_obj BATTLE_ANIM_OBJ_SOUND, 64, 88, $1
	anim_obj BATTLE_ANIM_OBJ_SOUND, 64, 100, $2
	anim_ret

BattleAnimSub_Acid:
.loop
	anim_sound 6, 2, SFX_BUBBLEBEAM
	anim_obj BATTLE_ANIM_OBJ_ACID, 64, 92, $10
	anim_wait 5
	anim_loop 8, .loop
	anim_ret

BattleAnimSub_Metallic:
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_METALLIC
	anim_sound 0, 0, SFX_SHINE
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HARDEN, 48, 84, $0
	anim_wait 32
	anim_obj BATTLE_ANIM_OBJ_HARDEN, 48, 84, $0
	anim_wait 64
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_DEFAULT
	anim_ret

BattleAnimSub_SandOrMud:
.loop
	anim_sound 6, 2, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SAND, 64, 92, $4
	anim_wait 4
	anim_loop 3, .loop
	anim_ret

BattleAnim_TargetObj_1Row:
	anim_battlergfx_2row
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, BG_EFFECT_TARGET, $0
	anim_wait 6
	anim_ret

BattleAnim_TargetObj_2Row:
	anim_battlergfx_1row
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_2ROW, $0, BG_EFFECT_TARGET, $0
	anim_wait 6
	anim_ret

BattleAnim_ShowMon_0:
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 5
	anim_incobj 1
	anim_wait 1
	anim_ret

BattleAnim_UserObj_1Row:
	anim_battlergfx_2row
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, BG_EFFECT_USER, $0
	anim_wait 6
	anim_ret

BattleAnim_UserObj_2Row:
	anim_battlergfx_1row
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_2ROW, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_ret

BattleAnimSub_SpeedLines:
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 24, 88, $2
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 32, 88, $1
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 40, 88, $0
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 48, 88, $80
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 56, 88, $81
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 64, 88, $82
	anim_wait 12
	anim_ret

BattleAnim_PoisonJab:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_PURPLE
	anim_3gfx BATTLE_ANIM_GFX_OBJECTS_2, BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_POISON
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $2, $0
.loop1
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_POISON_JAB, 132, 56, $38
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 140, 44, $0
	anim_obj BATTLE_ANIM_OBJ_POISON_JAB, 132, 56, $20
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_POISON_JAB, 132, 56, $8
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 124, 60, $0
	anim_obj BATTLE_ANIM_OBJ_POISON_JAB, 132, 56, $10
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_POISON_JAB, 132, 56, $28
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 140, 60, $0
	anim_obj BATTLE_ANIM_OBJ_POISON_JAB, 132, 56, $0
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_POISON_JAB, 132, 56, $18
	anim_wait 4
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 124, 44, $0
	anim_obj BATTLE_ANIM_OBJ_POISON_JAB, 132, 56, $30
	anim_wait 4
	anim_loop 2, .loop1
.loop2
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 132, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 116, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 148, 72, $0
	anim_wait 8
	anim_loop 2, .loop2
	anim_wait 48
	anim_ret

BattleAnimSub_EnergyOrb:
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 48, 88, $38
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 48, 88, $20
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 48, 88, $8
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 48, 88, $10
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 48, 88, $28
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 48, 88, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 48, 88, $18
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_ENERGY_ORB, 48, 88, $30
	anim_wait 4
	anim_ret

BattleAnim_CannonSub:
	anim_obj BATTLE_ANIM_OBJ_SMALL_GLOW, 48, 96, $0
.loop
	anim_sound 0, 1, SFX_AEROBLAST
	anim_obj BATTLE_ANIM_OBJ_DRAGON_PULSE, 64, 88, $4
	anim_wait 4
	anim_loop 16, .loop
	anim_incobj 1
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_wait 4
	anim_ret

BattleAnim_AerialAce:
	anim_2gfx BATTLE_ANIM_GFX_SPEED, BATTLE_ANIM_GFX_CUT
	anim_sound 0, 0, SFX_MENU
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 24, 88, $2
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 32, 88, $1
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 40, 88, $0
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 48, 88, $80
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 56, 88, $81
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 64, 88, $82
	anim_wait 12
	anim_sound 0, 1, SFX_WING_ATTACK
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 160, 40, $0
	anim_wait 24
	anim_sound 0, 1, SFX_CUT
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $2
	anim_obj BATTLE_ANIM_OBJ_AERIAL_ACE, 120, 68, $0
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_AquaTail:
	anim_1gfx BATTLE_ANIM_GFX_BUBBLE
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_RISING_BUBBLE, 64, 104, $0
	anim_wait 16
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_RISING_BUBBLE, 32, 104, $0
	anim_wait 16
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_RISING_BUBBLE, 48, 104, $0
	anim_wait 32
	anim_clearobjs
	anim_wait 1
	anim_call BattleAnim_TargetObj_1Row
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_SAND
	anim_bgeffect BATTLE_BG_EFFECT_WOBBLE_MON, $0, $1, $0
	anim_wait 16
	anim_sound 0, 1, SFX_BUBBLEBEAM
	anim_obj BATTLE_ANIM_OBJ_AQUA_TAIL, 104, 60, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_TAIL, 112, 60, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_TAIL, 120, 60, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_TAIL, 128, 60, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_TAIL, 136, 60, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_TAIL, 144, 60, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_TAIL, 152, 60, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_TAIL, 160, 60, $0
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 1, SFX_MEGA_KICK
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 48, $0
	anim_wait 16
	anim_incbgeffect BATTLE_BG_EFFECT_WOBBLE_MON
	anim_jump BattleAnim_ShowMon_0

BattleAnim_BlazeKick:
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_FIRE
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $05, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $3
	anim_obj BATTLE_ANIM_OBJ_KICK, 136, 48, $43
	anim_sound 0, 1, SFX_EMBER
.loop
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 136, 48, $1
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 136, 48, $4
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 136, 48, $5
	anim_obj BATTLE_ANIM_OBJ_KICK, 136, 48, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 48, $0
	anim_wait 16
	anim_loop 3, .loop
	anim_wait 32
	anim_ret

BattleAnim_CottonSpore:
	anim_obp0 $54
	anim_1gfx BATTLE_ANIM_GFX_MISC
	anim_sound 0, 1, SFX_POWDER
.loop
	anim_obj BATTLE_ANIM_OBJ_COTTON_SPORE, 132, 32, $0
	anim_wait 8
	anim_loop 5, .loop
	anim_wait 96
	anim_ret

BattleAnim_Covet:
	anim_1gfx BATTLE_ANIM_GFX_HEARTS
	anim_battlergfx_2row
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, $0, $0
	anim_bgeffect BATTLE_BG_EFFECT_WOBBLE_MON, $0, $1, $0
	anim_sound 0, 0, SFX_ATTRACT
	anim_obj BATTLE_ANIM_OBJ_HEART_SMALL, 62, 80, $0
	anim_wait 12
	anim_sound 0, 0, SFX_ATTRACT
	anim_obj BATTLE_ANIM_OBJ_HEART_SMALL, 42, 80, $0
	anim_wait 12
	anim_sound 0, 0, SFX_ATTRACT
	anim_obj BATTLE_ANIM_OBJ_HEART_SMALL, 32, 80, $0
	anim_wait 12
	anim_sound 0, 0, SFX_ATTRACT
	anim_obj BATTLE_ANIM_OBJ_HEART_SMALL, 54, 80, $0
	anim_wait 32
	anim_clearobjs
	anim_incbgeffect BATTLE_BG_EFFECT_WOBBLE_MON
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_wait 4
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, $1, $0
	anim_wait 4
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_DizzyPunch:
	anim_2gfx BATTLE_ANIM_GFX_STATUS, BATTLE_ANIM_GFX_HIT
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 40, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL_YFIX, 136, 64, $0
	anim_wait 16
	anim_sound 0, 1, SFX_KINESIS
	anim_obj BATTLE_ANIM_OBJ_CHICK, 136, 24, $15
	anim_obj BATTLE_ANIM_OBJ_CHICK, 136, 24, $aa
	anim_obj BATTLE_ANIM_OBJ_CHICK, 136, 24, $bf
	anim_wait 96
	anim_ret

BattleAnim_FeintAttack:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_sound 0, 0, SFX_CURSE
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_WHITE_WAIT_FADE_BACK, $0, $1, $80
	anim_wait 96
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 120, 32, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 152, 40, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 136, 48, $0
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_WHITE_WAIT_FADE_BACK
	anim_call BattleAnim_ShowMon_0
	anim_wait 4
	anim_ret

BattleAnim_Glare:
	anim_1gfx BATTLE_ANIM_GFX_BEAM
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $20
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_call BattleAnimSub_EyeBeams
	anim_wait 16
	anim_ret

BattleAnim_BlueFlare:
	anim_2gfx BATTLE_ANIM_GFX_FIRE, BATTLE_ANIM_GFX_FIRE_EXTRA
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED, $0, $4, $0
.loop
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_BLUE_FLARE_1, 64, 88, $63
	anim_wait 2
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_BLUE_FLARE_1, 64, 80, $64
	anim_wait 2
	anim_sound 6, 2, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_BLUE_FLARE_1, 64, 96, $63
	anim_wait 2
	anim_loop 3, .loop
	anim_wait 116
	anim_clearobjs
	anim_sound 0, 1, SFX_EMBER
	anim_obj BATTLE_ANIM_OBJ_BLUE_FLARE_2, 136, 56, $1
	anim_obj BATTLE_ANIM_OBJ_BLUE_FLARE_2, 136, 56, $2
	anim_obj BATTLE_ANIM_OBJ_BLUE_FLARE_2, 136, 56, $3
	anim_obj BATTLE_ANIM_OBJ_BLUE_FLARE_2, 136, 56, $4
	anim_obj BATTLE_ANIM_OBJ_BLUE_FLARE_2, 136, 56, $5
	anim_wait 64
	anim_ret

BattleAnim_DarkVoid:
	anim_1gfx BATTLE_ANIM_GFX_ANGELS
	anim_clearopponenthud
	anim_sound 0, 0, SFX_WARP_TO
	anim_bgeffect BATTLE_BG_EFFECT_RETURN_MON, $0, $1, $0
	anim_wait 16
	anim_bgp $f8
	anim_sound 6, 2, SFX_CURSE
	anim_obj BATTLE_ANIM_OBJ_DESTINY_BOND, 44, 120, $2
	anim_wait 48
	anim_bgeffect BATTLE_BG_EFFECT_DIG, $0, $0, $1
.loop
	anim_sound 0, 0, SFX_SLUDGE_BOMB
	anim_wait 16
	anim_loop 6, .loop
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $0, $0
	anim_wait 8
	anim_incbgeffect BATTLE_BG_EFFECT_DIG
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $0, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_DragonBreath:
	anim_2gfx BATTLE_ANIM_GFX_FIRE, BATTLE_ANIM_GFX_FIRE_EXTRA
	anim_sound 6, 2, SFX_EMBER
.loop
	anim_obj BATTLE_ANIM_OBJ_DRAGONBREATH, 64, 92, $4
	anim_wait 4
	anim_loop 10, .loop
	anim_wait 64
	anim_ret

BattleAnim_HeatWave:
	anim_2gfx BATTLE_ANIM_GFX_WIND, BATTLE_ANIM_GFX_FIRE
	anim_bgp $90
	anim_bgeffect BATTLE_BG_EFFECT_WHIRLPOOL, $0, $0, $0
	anim_sound 0, 0, SFX_EMBER
.loop
	anim_obj BATTLE_ANIM_OBJ_HEAT_WAVE, 88, 0, $1
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HEAT_WAVE, 56, 16, $1
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HEAT_WAVE, 72, 32, $1
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HEAT_WAVE, 24, 48, $1
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HEAT_WAVE, 40, 64, $1
	anim_loop 3, .loop
	anim_incbgeffect BATTLE_BG_EFFECT_WHIRLPOOL
	anim_ret

BattleAnim_Howl:
	anim_1gfx BATTLE_ANIM_GFX_NOISE
	anim_battlergfx_2row
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, $0, $0
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $1, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, $1, $40
	anim_cry 1
.loop
	anim_call BattleAnimSub_Sound
	anim_wait 16
	anim_loop 3, .loop
	anim_wait 16
	anim_jump BattleAnim_ShowMon_0

BattleAnim_IceBall:
	anim_3gfx BATTLE_ANIM_GFX_ICE, BATTLE_ANIM_GFX_ICE_EXTRA, BATTLE_ANIM_GFX_HIT
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj BATTLE_ANIM_OBJ_ICE_BALL, 64, 92, $10
	anim_wait 36
	anim_sound 0, 1, SFX_TACKLE
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 8
	anim_call BattleAnimSub_Ice
	anim_wait 32
	anim_ret

BattleAnim_JumpKick:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_if_param_equal $1, .branch_c96f1
	anim_sound 0, 1, SFX_JUMP_KICK
	anim_obj BATTLE_ANIM_OBJ_KICK, 112, 72, $0
	anim_obj BATTLE_ANIM_OBJ_KICK, 100, 60, $0
	anim_setobj $1, $2
	anim_setobj $2, $2
	anim_wait 24
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_HIT, 136, 48, $0
	anim_wait 16
	anim_ret


.branch_c96f1
	anim_wait 8
	anim_sound 0, 0, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_HIT, 44, 88, $0
	anim_wait 16
	anim_ret

BattleAnim_LavaPlume:
	anim_2gfx BATTLE_ANIM_GFX_FIRE, BATTLE_ANIM_GFX_EXPLOSION
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_bgp $1b ; darken the background
	anim_sound 0, 0, SFX_EMBER
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $24, $1, $0 ; 36 frames, until the rain
.eruption
	anim_obj BATTLE_ANIM_OBJ_SACRED_FIRE, 48, 104, $0
	anim_wait 4
	anim_loop 5, .eruption
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $3, $0
	anim_obj BATTLE_ANIM_OBJ_ERUPTION_FIREBALL, 128, 64, $48
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ERUPTION_FIREBALL, 148, 60, $48
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_ERUPTION_FIREBALL, 120, 56, $48
	anim_wait 4
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 128, 64, $0
	anim_bgp %00000000 ; white flash
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_ERUPTION_FIREBALL, 140, 50, $48
	anim_bgp $1b ; back to dark
	anim_wait 4
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 148, 60, $0
	anim_bgp %00000000 ; white flash
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_ERUPTION_FIREBALL, 132, 68, $48
	anim_bgp $1b ; back to dark
	anim_wait 4
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 120, 56, $0
	anim_bgp %00000000 ; white flash
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_ERUPTION_FIREBALL, 152, 54, $48
	anim_bgp $1b ; back to dark
	anim_wait 4
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 140, 50, $0
	anim_bgp %00000000 ; white flash
	anim_wait 2
	anim_bgp $1b ; back to dark
	anim_wait 4
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 132, 68, $0
	anim_bgp %00000000 ; white flash
	anim_wait 2
	anim_bgp $1b ; back to dark
	anim_wait 4
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 152, 54, $0
	anim_bgp %00000000 ; white flash
	anim_wait 2
	anim_bgp $1b ; back to dark
	anim_wait 24
	anim_clearobjs
	anim_ret

BattleAnim_Meditate:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_sound 0, 0, SFX_PSYBEAM
	anim_bgeffect BATTLE_BG_EFFECT_WAVE_DEFORM_MON, $0, $1, $0
	anim_wait 48
	anim_incbgeffect BATTLE_BG_EFFECT_WAVE_DEFORM_MON
	anim_wait 48
	anim_jump BattleAnim_ShowMon_0

BattleAnim_MegaKick:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $2, $0
	anim_wait 67
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $3
.loop
	anim_sound 0, 1, SFX_MEGA_KICK
	anim_obj BATTLE_ANIM_OBJ_KICK, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_KICK, 136, 56, $0
	anim_wait 6
	anim_loop 3, .loop
	anim_ret

BattleAnim_MegaPunch:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $2, $0
	anim_wait 48
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $3
.loop
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_PUNCH, 136, 56, $0
	anim_wait 6
	anim_loop 3, .loop
	anim_ret

BattleAnim_MetalSound:
	anim_1gfx BATTLE_ANIM_GFX_PSYCHIC
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $16, $1, $20
	anim_sound 6, 2, SFX_SUPERSONIC
.loop
	anim_obj BATTLE_ANIM_OBJ_WAVE, 64, 88, $2
	anim_wait 2
	anim_loop 3, .loop
	anim_wait 62
	anim_ret

BattleAnim_MudShot:
	anim_2gfx BATTLE_ANIM_GFX_POISON, BATTLE_ANIM_GFX_POISON_EXTRA
.loop
	anim_sound 6, 2, SFX_BUBBLEBEAM
	anim_obj BATTLE_ANIM_OBJ_MUD_SHOT_2, 64, 92, $4
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_MUD_SHOT_2, 64, 92, $4
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 136, 56, $5c
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 136, 56, $e8
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 136, 56, $d0
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 136, 56, $50
	anim_loop 8, .loop
	anim_wait 16
	anim_ret

BattleAnim_MuddyWater:
	anim_1gfx BATTLE_ANIM_GFX_BUBBLE
	anim_bgp $f8
	anim_bgeffect BATTLE_BG_EFFECT_SURF, $0, $0, $0
	anim_obj BATTLE_ANIM_OBJ_MUDDY_WATER, 88, 104, $8
.loop
	anim_sound 0, 1, SFX_SURF
	anim_wait 32
	anim_loop 4, .loop
	anim_incobj 1
	anim_wait 56
	anim_ret

BattleAnim_PollenPuff:
	anim_2gfx BATTLE_ANIM_GFX_SMOKE, BATTLE_ANIM_GFX_MISC
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_sound 0, 0, SFX_SWEET_SCENT
	anim_obj BATTLE_ANIM_OBJ_POLLEN_PUFF, 64, 92, $10
	anim_wait 32
	anim_sound 0, 1, SFX_JUMP_OVER_LEDGE
	anim_obj BATTLE_ANIM_OBJ_BALL_POOF_YELLOW, 132, 56, $10
	anim_wait 24
	anim_ret

BattleAnim_Reversal:
	anim_2gfx BATTLE_ANIM_GFX_SHINE, BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 112, 64, $0
	anim_wait 2
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 120, 56, $0
	anim_wait 2
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 128, 56, $0
	anim_wait 2
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 136, 48, $0
	anim_wait 2
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT, 144, 48, $0
	anim_wait 2
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 152, 40, $0
	anim_wait 24
	anim_ret

BattleAnim_RockClimb:
	anim_2gfx BATTLE_ANIM_GFX_ROCKS, BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN, $0, $1, $0
	anim_wait 8
.loop
	anim_obj BATTLE_ANIM_OBJ_ROCK_CLIMB, 56, 112, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_CLIMB, 40, 112, $e8
	anim_sound 6, 2, SFX_SPARK
	anim_wait 28
	anim_loop 2, .loop
	anim_incbgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_BODY_SLAM, $0, $1, $0
	anim_wait 16
	anim_call BattleAnim_ShowMon_0
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 56, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 56, $e8
	anim_wait 3
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 48, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 48, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 48, $e8
	anim_wait 3
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 40, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 40, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 40, $e8
	anim_wait 3
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 32, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 32, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 32, $e8
	anim_wait 3
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 24, $0
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 24, $5c
	anim_obj BATTLE_ANIM_OBJ_ROCK_SMASH, 136, 24, $e8
	anim_wait 8
	anim_ret

BattleAnim_SpikeCannon:
	anim_2gfx BATTLE_ANIM_GFX_HORN, BATTLE_ANIM_GFX_HIT
.loop
	anim_obj BATTLE_ANIM_OBJ_NEEDLE, 64, 92, $18
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_NEEDLE, 56, 84, $18
	anim_sound 0, 1, SFX_POISON_STING
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL, 136, 56, $0
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_NEEDLE, 52, 88, $18
	anim_sound 0, 1, SFX_POISON_STING
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL, 128, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_POISON_STING
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL, 132, 52, $0
	anim_loop 3, .loop
	anim_wait 16
	anim_ret

BattleAnim_WaterPulse:
	anim_2gfx BATTLE_ANIM_GFX_BUBBLE, BATTLE_ANIM_GFX_PSYCHIC
	anim_bgeffect BATTLE_BG_EFFECT_WHIRLPOOL, $0, $0, $0
	anim_sound 6, 2, SFX_BUBBLEBEAM
	anim_wait 64
.loop
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_WATER_PULSE, 64, 88, $2
	anim_wait 6
	anim_loop 3, .loop
	anim_wait 6
	anim_incbgeffect BATTLE_BG_EFFECT_WHIRLPOOL
	anim_wait 12
	anim_call BattleAnim_UserObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_NIGHT_SHADE, $0, $0, $8
.loop2
	anim_sound 0, 1, SFX_LICK
	anim_wait 3
	anim_loop 3, .loop2
	anim_wait 24
	anim_incbgeffect BATTLE_BG_EFFECT_NIGHT_SHADE
	anim_jump BattleAnim_ShowMon_1
	anim_ret

BattleAnim_Selfdestruct:
	anim_1gfx BATTLE_ANIM_GFX_EXPLOSION
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $24
	anim_if_param_equal $1, .loop
	anim_call BattleAnimSub_Explosion2
	anim_wait 16
	anim_ret

.loop
	anim_call BattleAnimSub_Explosion1
	anim_wait 5
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_loop 2, .loop
	anim_wait 16
	anim_ret

BattleAnim_Clamp:
	anim_3gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_CUT_EXTRA, BATTLE_ANIM_GFX_HIT
	anim_obj BATTLE_ANIM_OBJ_CLAMP, 136, 56, $a0
	anim_obj BATTLE_ANIM_OBJ_CLAMP, 136, 56, $20
	anim_wait 16
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 144, 48, $18
	anim_wait 32
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 128, 64, $18
	anim_wait 16
	anim_ret

BattleAnim_Discharge:
	anim_3gfx BATTLE_ANIM_GFX_LIGHTNING, BATTLE_ANIM_GFX_LIGHTNING_EXTRA, BATTLE_ANIM_GFX_EXPLOSION
	anim_battlergfx_2row
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_obj BATTLE_ANIM_OBJ_THUNDERSHOCK_BALL, 48, 88, $2
	anim_obj BATTLE_ANIM_OBJ_SPARKS_CIRCLE, 48, 88, $0
	anim_wait 4
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_wait 4
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_wait 4
	anim_clearobjs
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_obj BATTLE_ANIM_OBJ_THUNDERBOLT_BALL, 48, 88, $2
	anim_obj BATTLE_ANIM_OBJ_SPARKS_CIRCLE, 48, 88, $0
	anim_wait 4
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_wait 4
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_obj BATTLE_ANIM_OBJ_THUNDERBOLT_BALL, 48, 88, $2
	anim_obj BATTLE_ANIM_OBJ_SPARKS_CIRCLE_BIG, 48, 88, $0
	anim_wait 4
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_obj BATTLE_ANIM_OBJ_DISCHARGE, 48, 88, $0
.loop
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_wait 16
	anim_loop 6, .loop
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, $1, $0
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_obj BATTLE_ANIM_OBJ_SPARKS_CIRCLE, 136, 56, $0
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_DrillRun:
	anim_2gfx BATTLE_ANIM_GFX_DRILL, BATTLE_ANIM_GFX_HIT
	anim_obj BATTLE_ANIM_OBJ_DRILL, 72, 80, $4
	anim_wait 8
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $50, $1, $0
.loop
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL, 128, 48, $0
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL, 132, 44, $0
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL, 136, 48, $0
	anim_wait 2
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_SMALL, 132, 52, $0
	anim_wait 2
	anim_loop 6, .loop
	anim_clearobjs
	anim_wait 16
	anim_ret

BattleAnim_Kinesis:
	anim_3gfx BATTLE_ANIM_GFX_MISC, BATTLE_ANIM_GFX_MISC_EXTRA, BATTLE_ANIM_GFX_NOISE
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_KINESIS, 80, 76, $0
	anim_wait 32
.loop
	anim_sound 0, 0, SFX_KINESIS
	anim_obj BATTLE_ANIM_OBJ_SOUND, 64, 88, $0
	anim_wait 32
	anim_loop 3, .loop
	anim_wait 32
	anim_sound 0, 0, SFX_KINESIS_2
	anim_wait 32
	anim_ret

BattleAnim_MudBomb:
	anim_3gfx BATTLE_ANIM_GFX_POISON, BATTLE_ANIM_GFX_POISON_EXTRA, BATTLE_ANIM_GFX_EXPLOSION
	anim_sound 6, 2, SFX_SLUDGE_BOMB
	anim_obj BATTLE_ANIM_OBJ_MUD_BOMB, 64, 92, $10
	anim_wait 36
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_sound 0, 1, SFX_AEROBLAST
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 136, 60, $0
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 128, 56, $5c
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 128, 56, $e8
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 128, 56, $d0
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 128, 56, $50
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 144, 64, $5c
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 144, 64, $e8
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 144, 64, $d0
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 144, 64, $50
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 136, 72, $5c
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 136, 72, $e8
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 136, 72, $d0
	anim_obj BATTLE_ANIM_OBJ_MUD_SPLASH, 136, 72, $50
	anim_wait 24
	anim_ret

BattleAnim_NeedleArm:
	anim_3gfx BATTLE_ANIM_GFX_HORN, BATTLE_ANIM_GFX_HORN_EXTRA, BATTLE_ANIM_GFX_HIT
	anim_obj ANIM_OBJ_LONG_PUNCH, 136, 56, $0
.loop
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_NEEDLE_ARM_N, 136, 56, $30
	anim_obj BATTLE_ANIM_OBJ_NEEDLE_ARM_NE, 136, 56, $38
	anim_obj BATTLE_ANIM_OBJ_NEEDLE_ARM_E, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_NEEDLE_ARM_SE, 136, 56, $8
	anim_obj BATTLE_ANIM_OBJ_NEEDLE_ARM_S, 136, 56, $10
	anim_obj BATTLE_ANIM_OBJ_NEEDLE_ARM_SW, 136, 56, $18
	anim_obj BATTLE_ANIM_OBJ_NEEDLE_ARM_W, 136, 56, $20
	anim_obj BATTLE_ANIM_OBJ_NEEDLE_ARM_NW, 136, 56, $28
	anim_wait 8
	anim_sound 0, 1, SFX_POISON_STING
	anim_loop 6, .loop
	anim_wait 32
	anim_ret

BattleAnim_PetalDance:
	anim_sound 0, 0, SFX_MENU
	anim_2gfx BATTLE_ANIM_GFX_FLOWER, BATTLE_ANIM_GFX_HIT
.loop
	anim_obj BATTLE_ANIM_OBJ_PETAL_DANCE, 48, 56, $0
	anim_wait 11
	anim_loop 8, .loop
	anim_wait 128
	anim_wait 64
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_PsychoCut:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_3gfx BATTLE_ANIM_GFX_WHIP, BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_sound 6, 2, SFX_PSYCHIC
	anim_obj BATTLE_ANIM_OBJ_SONICBOOM_JP, 64, 80, $4
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_SONICBOOM_JP, 64, 90, $4
	anim_wait 10
	anim_sound 0, 1, SFX_CUT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $10, $2, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 152, 40, $0
	anim_wait 6
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_RIGHT, 120, 40, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 52, $0
	anim_wait 32
	anim_ret

BattleAnim_VoltTackle:
	anim_4gfx BATTLE_ANIM_GFX_LIGHTNING, BATTLE_ANIM_GFX_LIGHTNING_EXTRA, BATTLE_ANIM_GFX_EXPLOSION, BATTLE_ANIM_GFX_SPEED
	anim_sound 0, 1, SFX_THUNDERSHOCK
	anim_obj BATTLE_ANIM_OBJ_THUNDER_WAVE, 48, 88, $0
	anim_bgp $1b
	anim_incobj 1
	anim_wait 48
	anim_clearobjs
	anim_sound 0, 0, SFX_MENU
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 24, 88, $2
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 32, 88, $1
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 40, 88, $0
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 48, 88, $80
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 56, 88, $81
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 64, 88, $82
	anim_wait 12
.loop
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj BATTLE_ANIM_OBJ_VOLT_TACKLE, 48, 88, $0
	anim_wait 1
	anim_loop 8, .loop
	anim_wait 2
.loop2
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj BATTLE_ANIM_OBJ_VOLT_TACKLE, 158, 72, $20
	anim_wait 1
	anim_loop 8, .loop2
	anim_wait 2
.loop3
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj BATTLE_ANIM_OBJ_VOLT_TACKLE, 0, 56, $0
	anim_wait 1
	anim_loop 8, .loop3
	anim_wait 2
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $4, $10
	anim_obp0 $30
	anim_sound 0, 1, SFX_THUNDER
	anim_obj BATTLE_ANIM_OBJ_THUNDERBOLT_BALL, 136, 56, $2
	anim_wait 16
	anim_obj BATTLE_ANIM_OBJ_SPARKS_CIRCLE_BIG, 136, 56, $0
	anim_wait 64
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_DualChop:
	anim_1gfx BATTLE_ANIM_GFX_CUT
	anim_sound 0, 1, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 152, 40, $0
	anim_sound 0, 1, SFX_VICEGRIP
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_wait 24
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_RIGHT, 112, 40, $0
	anim_sound 0, 1, SFX_VICEGRIP
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_wait 32
	anim_ret

BattleAnim_Revenge:
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING, $0, $1, $20
.loop
	anim_sound 0, 0, SFX_SWORDS_DANCE
	anim_wait 14
	anim_loop 3, .loop
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_CYCLE_MON_LIGHT_DARK_REPEATING
	anim_bgeffect BATTLE_BG_EFFECT_BODY_SLAM, $0, $1, $0
	anim_wait 8
	anim_call BattleAnim_ShowMon_0
	anim_clearobjs
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 120, 64, $0
	anim_wait 2
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 126, 56, $0
	anim_wait 2
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 130, 48, $0
	anim_wait 2
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 133, 40, $0
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $3
	anim_sound 0, 1, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 32, $0
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_wait 32
	anim_ret

BattleAnim_Snore:
	anim_2gfx BATTLE_ANIM_GFX_STATUS, BATTLE_ANIM_GFX_NOISE
	anim_obj BATTLE_ANIM_OBJ_ASLEEP, 64, 80, $0
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $2, $0
	anim_sound 0, 0, SFX_SNORE
.loop
	anim_call BattleAnimSub_Sound
	anim_wait 16
	anim_loop 2, .loop
	anim_wait 8
	anim_ret

BattleAnim_FakeOut:
	anim_1gfx BATTLE_ANIM_GFX_OBJECTS
	anim_obj BATTLE_ANIM_OBJ_ENCORE_HAND, 136, 46, $e0
	anim_obj BATTLE_ANIM_OBJ_ENCORE_HAND, 136, 46, $20
	anim_wait 16
	anim_sound 0, 0, SFX_CUT
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $2
	anim_clearobjs
	anim_wait 1
	anim_sound 0, 0, SFX_RAGE
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_wait 32
	anim_ret

BattleAnim_BellyDrum:
	anim_3gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_NOISE, BATTLE_ANIM_GFX_NOISE_EXTRA
	anim_sound 0, 0, SFX_BELLY_DRUM
	anim_obj BATTLE_ANIM_OBJ_AA, 64, 104, $0
	anim_obj BATTLE_ANIM_OBJ_AB, 64, 92, $f8
	anim_wait 24
	anim_sound 0, 0, SFX_BELLY_DRUM
	anim_obj BATTLE_ANIM_OBJ_AA, 64, 104, $0
	anim_obj BATTLE_ANIM_OBJ_AB, 64, 92, $f8
	anim_wait 24
	anim_sound 0, 0, SFX_BELLY_DRUM
	anim_obj BATTLE_ANIM_OBJ_AA, 64, 104, $0
	anim_obj BATTLE_ANIM_OBJ_AB, 64, 92, $f8
	anim_wait 12
	anim_sound 0, 0, SFX_BELLY_DRUM
	anim_obj BATTLE_ANIM_OBJ_AA, 64, 104, $0
	anim_obj BATTLE_ANIM_OBJ_AB, 64, 92, $f8
	anim_wait 12
	anim_sound 0, 0, SFX_BELLY_DRUM
	anim_obj BATTLE_ANIM_OBJ_AA, 64, 104, $0
	anim_obj BATTLE_ANIM_OBJ_AB, 64, 92, $f8
	anim_wait 24
	anim_sound 0, 0, SFX_BELLY_DRUM
	anim_obj BATTLE_ANIM_OBJ_AA, 64, 104, $0
	anim_obj BATTLE_ANIM_OBJ_AB, 64, 92, $f8
	anim_wait 12
	anim_sound 0, 0, SFX_BELLY_DRUM
	anim_obj BATTLE_ANIM_OBJ_AA, 64, 104, $0
	anim_obj BATTLE_ANIM_OBJ_AB, 64, 92, $f8
	anim_wait 12
	anim_sound 0, 0, SFX_BELLY_DRUM
	anim_obj BATTLE_ANIM_OBJ_AA, 64, 104, $0
	anim_obj BATTLE_ANIM_OBJ_AB, 64, 92, $f8
	anim_wait 12
	anim_sound 0, 0, SFX_BELLY_DRUM
	anim_obj BATTLE_ANIM_OBJ_AA, 64, 104, $0
	anim_obj BATTLE_ANIM_OBJ_AB, 64, 92, $f8
	anim_wait 12
	anim_ret

BattleAnim_Superpower:
	anim_2gfx BATTLE_ANIM_GFX_SUPERPOWER, BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, BG_EFFECT_USER, $40
	anim_sound 0, 0, SFX_OUTRAGE
.aura
	anim_obj BATTLE_ANIM_OBJ_SUPERPOWER_FLAME, 26, 100, $0
	anim_obj BATTLE_ANIM_OBJ_SUPERPOWER_FLAME, 66, 100, $20
	anim_wait 10
	anim_obj BATTLE_ANIM_OBJ_SUPERPOWER_FLAME, 46, 88, $10
	anim_wait 10
	anim_loop 3, .aura
	anim_wait 16
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_wait 1
	anim_clearobjs
	anim_sound 0, 0, SFX_MEGA_PUNCH
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_call BattleAnimSub_SpeedLines
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_WHITE, $0, $4, $2
	anim_sound 0, 1, SFX_THUNDER
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $30, $4, $10
	anim_obj BATTLE_ANIM_OBJ_SUPERPOWER_STAR, 136, 44, $0
	anim_wait 36
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_SUPERPOWER_EMBER, 30, 96, $0
	anim_obj BATTLE_ANIM_OBJ_SUPERPOWER_EMBER, 62, 92, $20
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_SUPERPOWER_EMBER, 46, 84, $10
	anim_wait 24
	anim_ret

BattleAnim_Overheat:
	anim_1gfx BATTLE_ANIM_GFX_FIRE
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, $1, $40
	anim_sound 0, 0, SFX_OUTRAGE
	anim_wait 72
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_wait 1
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $44, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_BGPALS_INVERTED, $0, $4, $0
	anim_sound 0, 0, SFX_EMBER
.loop
	anim_obj BATTLE_ANIM_OBJ_OVERHEAT, 44, 88, $0
	anim_obj BATTLE_ANIM_OBJ_OVERHEAT, 44, 88, $8
	anim_obj BATTLE_ANIM_OBJ_OVERHEAT, 44, 88, $10
	anim_obj BATTLE_ANIM_OBJ_OVERHEAT, 44, 88, $18
	anim_obj BATTLE_ANIM_OBJ_OVERHEAT, 44, 88, $20
	anim_obj BATTLE_ANIM_OBJ_OVERHEAT, 44, 88, $28
	anim_obj BATTLE_ANIM_OBJ_OVERHEAT, 44, 88, $30
	anim_obj BATTLE_ANIM_OBJ_OVERHEAT, 44, 88, $38
	anim_wait 8
	anim_loop 6, .loop
.loop2
	anim_sound 0, 0, SFX_BURN
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 136, 48, $1
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 136, 48, $4
	anim_obj BATTLE_ANIM_OBJ_FIRE_BLAST, 136, 48, $5
	anim_wait 4
	anim_loop 3, .loop2
	anim_wait 32
	anim_ret

BattleAnim_LeafStorm:
	anim_1gfx BATTLE_ANIM_GFX_LEAF_STORM
	anim_bgeffect BATTLE_BG_EFFECT_ALTERNATE_HUES, $0, $2, $0
	anim_obj BATTLE_ANIM_OBJ_LEAF_STORM_SMALL, 44, 80, $18
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_LEAF_STORM_BIG, 44, 92, $18
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_LEAF_STORM_SMALL, 44, 112, $18
	anim_wait 2
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $55, $2, $0
.loop
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_LEAF_STORM_BIG, 44, 96, $18
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_LEAF_STORM_SMALL, 44, 80, $18
	anim_wait 2
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_LEAF_STORM_SMALL, 44, 112, $18
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_LEAF_STORM_SMALL, 44, 80, $18
	anim_wait 2
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_LEAF_STORM_BIG, 44, 92, $18
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_LEAF_STORM_SMALL, 44, 112, $18
	anim_wait 2
	anim_loop 5, .loop
	anim_incbgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_wait 4
	anim_sound 0, 0, SFX_RAZOR_WIND
	anim_wait 32
	anim_ret

BattleAnim_DracoMeteor:
	anim_3gfx BATTLE_ANIM_GFX_METEOR, BATTLE_ANIM_GFX_EXPLOSION, BATTLE_ANIM_GFX_WATER
	anim_bgp $1b
	anim_sound 0, 1, SFX_MORNING_SUN
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 64
	anim_clearobjs
	anim_obj BATTLE_ANIM_OBJ_METEOR, 88, 0, $2
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $8, $3, $0
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 150, 64, $0
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_METEOR, 72, 0, $2
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $8, $3, $0
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 134, 64, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_METEOR, 96, 0, $2
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $3, $0
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 158, 64, $0
	anim_wait 4
	anim_obj BATTLE_ANIM_OBJ_METEOR, 76, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 138, 64, $0
	anim_obj BATTLE_ANIM_OBJ_METEOR, 84, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 146, 64, $0
	anim_obj BATTLE_ANIM_OBJ_METEOR, 96, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 158, 64, $0
	anim_obj BATTLE_ANIM_OBJ_METEOR, 76, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 138, 64, $0
	anim_obj BATTLE_ANIM_OBJ_METEOR, 84, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj BATTLE_ANIM_OBJ_EXPLOSION2, 146, 64, $0
	anim_wait 32
	anim_ret

BattleAnim_HammerArm:
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_HIT_EXTRA
	anim_obj BATTLE_ANIM_OBJ_HAMMER_ARM, 136, 68, $30
	anim_wait 18
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 48, $0
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $4, $10
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_wait 44
	anim_ret

BattleAnim_IceHammer:
	anim_3gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_HIT_EXTRA, BATTLE_ANIM_GFX_ICE
	anim_obj BATTLE_ANIM_OBJ_HAMMER_ARM_2, 136, 68, $30
	anim_wait 18
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $60, $4, $10
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_wait 12
	anim_call BattleAnimSub_Ice
	anim_wait 32
	anim_ret

BattleAnim_Frustration:
	anim_2gfx BATTLE_ANIM_GFX_MISC, BATTLE_ANIM_GFX_MISC_EXTRA
	anim_sound 0, 0, SFX_KINESIS_2
	anim_obj BATTLE_ANIM_OBJ_ANGER_2, 72, 80, $0
	anim_wait 40
	anim_1gfx BATTLE_ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect BATTLE_BG_EFFECT_WOBBLE_MON, $0, $1, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 120, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 152, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 136, 48, $0
	anim_wait 8
	anim_incbgeffect BATTLE_BG_EFFECT_WOBBLE_MON
	anim_wait 1
	anim_jump BattleAnim_ShowMon_0

BattleAnim_Magnitude:
	anim_1gfx BATTLE_ANIM_GFX_ROCKS
.loop
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $e, $4, $0
	anim_sound 0, 1, SFX_STRENGTH
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 128, 64, $40
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 120, 68, $30
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 152, 68, $30
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 144, 64, $40
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_SMALL_ROCK, 136, 68, $30
	anim_wait 2
	anim_jumpuntil .loop
	anim_wait 96
	anim_ret

BattleAnim_GrassKnot:
	anim_2gfx BATTLE_ANIM_GFX_GRASS_KNOT, BATTLE_ANIM_GFX_PLANT
	anim_call BattleAnim_UserObj_1Row
	anim_obj BATTLE_ANIM_OBJ_GRASS_KNOT, 136, 56, $0
	anim_wait 26
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 136, 40, $28
	anim_obj BATTLE_ANIM_OBJ_RAZOR_LEAF, 136, 40, $5c
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_wait 8
	anim_wait 32
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_FoulPlay:
	anim_call BattleAnim_TargetObj_2Row
	anim_bgp $f8
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, $1, $0
	anim_wait 4
	anim_sound 0, 1, SFX_BEAT_UP
	anim_wait 4
	anim_call BattleAnim_ShowMon_0
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_HIT, 136, 56, $0
	anim_wait 2
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 134, 40, $0
	anim_wait 4
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 152, 62, $0
	anim_wait 4
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 120, 59, $0
	anim_wait 24
	anim_ret

BattleAnim_WorkUp:
	anim_1gfx BATTLE_ANIM_GFX_WIND
	anim_call BattleAnim_TargetObj_2Row
	anim_sound 0, 0, SFX_AEROBLAST
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, $1, $40
.loop
	anim_bgeffect BATTLE_BG_EFFECT_WITHDRAW, $0, $1, $50
	anim_wait 3
	anim_incbgeffect BATTLE_BG_EFFECT_WITHDRAW
	anim_loop 16, .loop
	anim_wait 32
	anim_sound 0, 0, SFX_MENU
	anim_obj BATTLE_ANIM_OBJ_SWAGGER, 72, 88, $44
	anim_wait 32
	anim_jump BattleAnim_ShowMon_0

BattleAnim_PoisonFang:
	anim_3gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_POISON
	anim_obj BATTLE_ANIM_OBJ_BITE, 136, 56, $98
	anim_obj BATTLE_ANIM_OBJ_BITE, 136, 56, $18
	anim_wait 8
	anim_sound 0, 1, SFX_BITE
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 144, 48, $18
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_wait 4
	anim_clearobjs
	anim_wait 8
.loop
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 132, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 116, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 148, 72, $0
	anim_wait 8
	anim_loop 2, .loop
	anim_wait 48
	anim_ret

BattleAnim_Tickle:
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_call BattleAnim_UserObj_2Row
	anim_sound 0, 1, SFX_FORESIGHT
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 64, 88, $0
	anim_obj BATTLE_ANIM_OBJ_FORESIGHT, 32, 88, $0
	anim_wait 32
	anim_sound 0, 0, SFX_SWEET_SCENT
	anim_bgeffect BATTLE_BG_EFFECT_WOBBLE_MON, $0, $0, $0
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_WOBBLE_MON
	anim_jump BattleAnim_ShowMon_1

BattleAnim_AquaRing:
	anim_3gfx BATTLE_ANIM_GFX_AQUA_RING, BATTLE_ANIM_GFX_CHARGE, BATTLE_ANIM_GFX_CHARGE_EXTRA
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, $1, $40
	anim_obj BATTLE_ANIM_OBJ_AQUA_RING_CENTER, 48, 96, $0
	anim_obj BATTLE_ANIM_OBJ_AQUA_RING, 48, 96, $0
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_RING, 48, 96, $0
	anim_sound 0, 1, SFX_GAME_FREAK_LOGO_GS
	anim_wait 96
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_ret

BattleAnim_CrystalBolt:
	anim_3gfx BATTLE_ANIM_GFX_ICE, BATTLE_ANIM_GFX_LIGHTNING, BATTLE_ANIM_GFX_LIGHTNING_EXTRA
	anim_sound 0, 0, SFX_ZAP_CANNON
.loop
	anim_obj BATTLE_ANIM_OBJ_CRYSTAL_BOLT_1, 48, 88, $30
	anim_wait 2
	anim_loop 10, .loop
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $20
	anim_sound 0, 1, SFX_THUNDER
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $28, $2, $0
.loop2
	anim_obj BATTLE_ANIM_OBJ_CRYSTAL_BOLT_2, 136, 68, $0
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_CRYSTALS, 136, 72, $5c
	anim_obj BATTLE_ANIM_OBJ_CRYSTALS, 136, 72, $e8
	anim_obj BATTLE_ANIM_OBJ_CRYSTALS, 136, 72, $d0
	anim_obj BATTLE_ANIM_OBJ_CRYSTALS, 136, 72, $50
	anim_wait 8
	anim_loop 4, .loop2
	anim_wait 8
	anim_ret

BattleAnim_PayDay:
	anim_3gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_STATUS, BATTLE_ANIM_GFX_STATUS_EXTRA
	anim_sound 0, 1, SFX_POUND
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 128, 56, $0
	anim_wait 16
	anim_sound 0, 1, SFX_PAY_DAY
	anim_obj BATTLE_ANIM_OBJ_PAY_DAY, 120, 76, $1
	anim_wait 64
	anim_ret

BattleAnim_FlipTurn:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_BUBBLE
	anim_4gfx BATTLE_ANIM_GFX_HIT_2, BATTLE_ANIM_GFX_AQUA_JET, BATTLE_ANIM_GFX_BUBBLE, BATTLE_ANIM_GFX_SPEED
	anim_sound 0, 0, SFX_MENU
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, $1, $0
	anim_call BattleAnimSub_SpeedLines
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BUBBLE
	anim_sound 0, 1, SFX_SURF
	anim_wait 1
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET, 72, 89, $0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 72, 89, $d0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 72, 89, $50
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET, 92, 78, $0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 92, 78, $d0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 92, 78, $50
	anim_wait 6
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET, 112, 67, $0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 112, 67, $d0
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET_BUBBLE, 112, 67, $50
	anim_wait 6
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj BATTLE_ANIM_OBJ_AQUA_JET, 132, 56, $0
	anim_obj BATTLE_ANIM_OBJ_HIT_2_YFIX, 136, 56, $0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 140, 56, $d0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 140, 56, $50
	anim_wait 12
	anim_clearobjs
	anim_wait 1
	anim_1gfx BATTLE_ANIM_GFX_U_TURN
	anim_wait 1
	anim_sound 0, 0, SFX_RETURN
	anim_obj BATTLE_ANIM_OBJ_BLUR_VERTICAL_UP, 132, 30, $30
	anim_wait 32
	anim_clearobjs
	anim_obj BATTLE_ANIM_OBJ_BLUR_VERTICAL_DOWN, 48, 0, $10
	anim_wait 16
	anim_clearobjs
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, $1, $0
	anim_ret

BattleAnim_GyroBall:
	anim_1gfx BATTLE_ANIM_GFX_GYRO_BALL
	anim_bgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING, $0, BG_EFFECT_USER, $40
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_GRAY
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BRIGHT
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_BRIGHT
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj BATTLE_ANIM_OBJ_GYRO_BALL, 44, 96, $0
	anim_wait 64
	anim_incbgeffect BATTLE_BG_EFFECT_FADE_MON_TO_LIGHT_REPEATING
	anim_clearobjs
	anim_battlergfx_2row ; (after the ball: it fills the ball's last tiles)
	anim_bgeffect BATTLE_BG_EFFECT_BATTLEROBJ_1ROW, $0, BG_EFFECT_TARGET, $0
	anim_wait 6
	anim_bgeffect BATTLE_BG_EFFECT_TACKLE, $0, BG_EFFECT_USER, $0
	anim_wait 13
	anim_incobj 1
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_TARGET, $0
	anim_wait 1
	anim_clearobjs
	anim_2gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_WIND
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $4, $0
	anim_sound 0, 0, SFX_KARATE_CHOP
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 48, $0
	anim_wait 8
	anim_setbgpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_DEFAULT
	anim_sound 0, 0, SFX_OUTRAGE
.loop
	anim_obj BATTLE_ANIM_OBJ_RAPID_SPIN, 136, 72, $0
	anim_wait 2
	anim_loop 5, .loop
	anim_wait 62
	anim_ret

BattleAnim_Dive:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WATER
	anim_3gfx BATTLE_ANIM_GFX_HIT, BATTLE_ANIM_GFX_BUBBLE, BATTLE_ANIM_GFX_MISC_2
	anim_if_param_equal $0, .hit
	anim_if_param_equal $2, .fail
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN, $0, BG_EFFECT_USER, $0
	anim_sound 0, 0, SFX_WATER_GUN
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_wait 8
	anim_incbgeffect BATTLE_BG_EFFECT_BOUNCE_DOWN
	anim_call .divedroplets
	anim_call BattleAnim_ShowMon_0
	anim_wait 40
	anim_ret
.hit
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_WATER
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_BUBBLE
	anim_call .attack
	anim_wait 8
.fail
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_WATER
	anim_bgeffect BATTLE_BG_EFFECT_ENTER_MON, $0, BG_EFFECT_USER, $0
	anim_wait 8
	anim_call .divedroplets
	anim_wait 16
	anim_ret

.divedroplets:
	anim_obj BATTLE_ANIM_OBJ_DROPLET_L, 44, 92, $24
	anim_obj BATTLE_ANIM_OBJ_DROPLET_R, 64, 92, $3b
	anim_ret

.attack
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $14, $2, $0
	anim_sound 0, 1, SFX_BUBBLEBEAM
	anim_wait 8
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 134, 64, $0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 138, 64, $d0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 130, 64, $10
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 134, 56, $0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 138, 56, $d0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 130, 56, $10
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 134, 48, $0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 138, 48, $d0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 130, 48, $10
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 134, 40, $0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 138, 40, $d0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 130, 40, $10
	anim_wait 3
	anim_obj BATTLE_ANIM_OBJ_HIT_YFIX, 134, 32, $0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 138, 32, $d0
	anim_obj BATTLE_ANIM_OBJ_BUBBLE_SPLASH, 130, 32, $10
	anim_wait 8
	anim_ret

BattleAnim_PowerWhip:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_GREEN
	anim_2gfx BATTLE_ANIM_GFX_BIG_WHIP, BATTLE_ANIM_GFX_HIT
	anim_sound 0, 0, SFX_CUT
	anim_obj BATTLE_ANIM_OBJ_POWER_WHIP, 96, 245, $0c
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_POWER_WHIP, 96, 245, $0c
	anim_wait 12
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $6, $08
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_Y, $28, $2, $0
	anim_sound 0, 1, SFX_THUNDER
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG, 136, 48, $0
	anim_wait 32
	anim_ret

BattleAnim_Extrasensory:
	anim_1gfx BATTLE_ANIM_GFX_SHINE
	anim_call BattleAnim_UserObj_2Row
	anim_sound 0, 1, SFX_CUT
	anim_bgp $1b
	anim_bgeffect BATTLE_BG_EFFECT_VIBRATE_MON, $0, $0, $0
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 44, 96, $0
	anim_wait 40
	anim_sound 0, 1, SFX_CUT
	anim_bgeffect BATTLE_BG_EFFECT_NIGHT_SHADE, $0, BG_EFFECT_TARGET, $8
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 44, 96, $0
	anim_wait 32
	anim_incbgeffect BATTLE_BG_EFFECT_NIGHT_SHADE
	anim_wait 8
	anim_sound 0, 1, SFX_CUT
	anim_bgeffect BATTLE_BG_EFFECT_TELEPORT, $0, BG_EFFECT_TARGET, $0
	anim_obj BATTLE_ANIM_OBJ_GLIMMER, 44, 96, $0
	anim_wait 4
	anim_sound 0, 1, SFX_PSYCHIC
	anim_wait 64
	anim_incbgeffect BATTLE_BG_EFFECT_TELEPORT
	anim_jump BattleAnim_ShowMon_1

BattleAnim_HoneClaws:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_GRAY
	anim_2gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_SPEED
	anim_bgeffect BATTLE_BG_EFFECT_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 1, SFX_SCRATCH
	anim_obj BATTLE_ANIM_OBJ_HONE_CLAWS_RIGHT, 24, 84, $0
	anim_wait 7
	anim_sound 0, 1, SFX_SHINE
	anim_wait 5
	anim_sound 0, 1, SFX_SCRATCH
	anim_obj BATTLE_ANIM_OBJ_HONE_CLAWS_LEFT, 72, 84, $0
	anim_wait 7
	anim_sound 0, 1, SFX_SHINE
	anim_wait 5
.loop
	anim_sound 0, 1, SFX_SCRATCH
	anim_obj BATTLE_ANIM_OBJ_HONE_CLAWS_RIGHT, 24, 84, $0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 20, 72, $0
	anim_wait 5
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 28, 104, $0
	anim_wait 5
	anim_sound 0, 1, SFX_SCRATCH
	anim_obj BATTLE_ANIM_OBJ_HONE_CLAWS_LEFT, 72, 84, $0
	anim_wait 2
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 76, 72, $0
	anim_wait 5
	anim_sound 0, 1, SFX_SHINE
	anim_obj BATTLE_ANIM_OBJ_PULSING_SPARKLE_YFIX, 68, 104, $0
	anim_wait 5
	anim_loop 3, .loop
	anim_ret

BattleAnim_Snarl:
	anim_1gfx BATTLE_ANIM_GFX_NOISE
	anim_bgp $1b
	anim_obp0 $c0
	anim_cry $1
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $40, $1, $0
.loop
	anim_call BattleAnimSub_Sound
	anim_wait 16
	anim_loop 3, .loop
	anim_wait 16
	anim_bgp $e4
	anim_ret

BattleAnim_SpiritBreak:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PINK
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_PINK
	anim_1gfx BATTLE_ANIM_GFX_SPEED
	anim_sound 6, 2, SFX_THROW_BALL
	anim_bgeffect BATTLE_BG_EFFECT_HIDE_MON, $0, BG_EFFECT_USER, $0
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 24, 88, $2
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 32, 88, $1
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 40, 88, $0
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 48, 88, $80
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 56, 88, $81
	anim_obj BATTLE_ANIM_OBJ_SPEED_LINE, 64, 88, $82
	anim_wait 20
	anim_2gfx BATTLE_ANIM_GFX_STARS, BATTLE_ANIM_GFX_HIT
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $4, $3
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $28, $2, $0
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj BATTLE_ANIM_OBJ_HIT_BIG_YFIX, 136, 52, $0
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $28
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $5c
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $10
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $e8
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $9c
	anim_obj BATTLE_ANIM_OBJ_STAR_BURST, 136, 56, $d0
	anim_wait 8
	anim_sound 0, 1, SFX_SHINE
	anim_wait 16
	anim_bgeffect BATTLE_BG_EFFECT_SHOW_MON, $0, BG_EFFECT_USER, $0
	anim_wait 8
	anim_ret

BattleAnim_CrossPoison:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_2gfx BATTLE_ANIM_GFX_CUT, BATTLE_ANIM_GFX_POISON
	anim_sound 0, 1, SFX_CUT
	anim_bgeffect BATTLE_BG_EFFECT_SHAKE_SCREEN_X, $08, $2, $0
	anim_bgeffect BATTLE_BG_EFFECT_FLASH_INVERTED, $0, $8, $2
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_LEFT, 150, 40, $0
	anim_obj BATTLE_ANIM_OBJ_CUT_LONG_DOWN_RIGHT, 118, 40, $0
	anim_wait 24
.loop
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 132, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 116, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj BATTLE_ANIM_OBJ_SLUDGE, 148, 72, $0
	anim_wait 8
	anim_loop 3, .loop
	anim_clearobjs
	anim_wait 1
	anim_ret
