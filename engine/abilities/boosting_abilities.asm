CheckBoostingAbilities:
	call HandleGuts
	call HandleRivalry
	call HandleSandForce
	call HandleTechnician
	call HandleSheerForceBoost
	call HandleAnalytic
	call HandleMultiscale
	call HandleThickFat
	call HandleSolarPowerBoost
	call HandleIronArm
	call HandleZenFocus
	call HandleRainSurge
	call HandlePillowFort
	call HandleChrysalisHide
	call HandleMoveEnchancingAbilities
	; fallthrough

; added last to recalculate after boosting abilities are factored in
; =================
; === Hard Mode ===
; =================
; hard mode gives 20% boosted Attack and Defense stats to all enemy trainers
CheckIfHardModeAndBoost:
	; exit if in link battles
	; prevents desyncs and any other shenanigans
	ld a, [wLinkMode]
	and a
	ret nz

	; exit if in wild battle
	; don't want to make every foe 20% stronger...
	ld a, [wBattleMode]
	dec a
	ret z

	; is hard mode enabled?
	ld a, [wOptions2]
	bit HARD_MODE, a
	ret z

	; Reduce the player's attack or boost the enemy's attack by 20%.
	ldh a, [hBattleTurn]
	and a
	jmp z, TwentyPercentNerf
	jmp TwentyPercentBoost

HandleGuts:
	call GetCurrentMon
	live_to_static
	ld hl, GutsPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and 1 << PSN | 1 << BRN | 1 << PAR | 1 << FRZ
	ret z
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp SPECIAL
	ret nc
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp FiftyPercentBoost

GutsPokemon:
INCLUDE "data/abilities/attack_boosting_abilities/guts_mons.asm"

HandleRivalry:
	call GetCurrentMon
	live_to_static
	ld hl, RivalryPokemon
	call IsInByteArray
	ret nc

	farcall CheckOppositeGender
	ret c
	jmp z, TwentyFivePercentBoost
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp TwentyFivePercentNerf

INCLUDE "data/abilities/attack_boosting_abilities/rivalry_mons.asm"

HandleSandForce:
	; get move type
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and TYPE_MASK
	ld d, a

	; select attacker types
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .check
	ld hl, wEnemyMonType1

.check
	ld a, [hl]
	cp d
	ret z         ; STAB → exit
	inc hl
	ld a, [hl]
	cp d
	ret z         ; STAB → exit
	; no STAB → continue

	; boost damage of non stab moves that fit
	call GetCurrentMon
	live_to_static
	ld hl, SandForcePokemon
	call IsInByteArray
	ret nc

	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	ret nz

	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and TYPE_MASK
	cp ROCK
	jr z, .SandForceBoost
	cp GROUND
	jr z, .SandForceBoost
	cp STEEL
	ret nz

.SandForceBoost:
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp ThirtyPercentBoost

INCLUDE "data/abilities/weather_abilities/sand_force_mons.asm"

HandleTechnician:
	call GetCurrentMon
	live_to_static
	ld hl, TechnicianPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVar
	cp 61            ; power < 61 → boost
	ret nc           ; power >= 61, no boost
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp FiftyPercentBoost

INCLUDE "data/abilities/attack_boosting_abilities/technician_mons.asm"

HandleAnalytic:
; attacks do 1.3x when the user moves after the foe this turn
	call GetCurrentMon
	live_to_static
	ld hl, AnalyticPokemon
	call IsInByteArray
	ret nc

	ld a, [wEnemyGoesFirst] ; 0 if the player went first
	ld b, a
	ldh a, [hBattleTurn] ; 0 on the player's turn
	xor b
	ret z ; the user went first
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp ThirtyPercentBoost

INCLUDE "data/abilities/attack_boosting_abilities/analytic_mons.asm"

HandleSheerForceBoost:
; moves with a secondary effect do 1.3x (engine/abilities/sheer_force.asm)
	newfarcall SheerForceApplies
	ret nc
	jmp ThirtyPercentBoost

HandleMultiscale:
	call GetOpposingMon
	live_to_static
	ld hl, MultiscalePokemon
	call IsInByteArray
	ret nc

	farcall CheckOpponentFullHP
	ret nz
	newfarcall AttackerHasMoldBreaker ; (no popup)
	ret c
	; the target's ability (unless Neutralizing Gas suppresses it)
	ldh a, [hBattleTurn]
	xor 1
	call IsSideSuppressed
	ret c
	jmp FiftyPercentNerf

INCLUDE "data/abilities/defense_boosting_abilities/multiscale_mons.asm"

HandleThickFat:
	call GetOpposingMon
	live_to_static
	ld hl, ThickFatPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and TYPE_MASK
	cp FIRE
	jr z, .nerf
	cp ICE
	ret nz
.nerf
	newfarcall AttackerHasMoldBreaker ; (no popup)
	ret c
	; the target's ability (unless Neutralizing Gas suppresses it)
	ldh a, [hBattleTurn]
	xor 1
	call IsSideSuppressed
	ret c
	jmp FiftyPercentNerf

INCLUDE "data/abilities/defense_boosting_abilities/thick_fat_mons.asm"

; handle the HP loss in engine/abilities/turn_end_abilities.asm 
HandleSolarPowerBoost:
	call GetCurrentMon
	live_to_static
	ld hl, SolarPowerPokemon
	call IsInByteArray
	ret nc

	; check if it is sunny
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	ret nz

	; boost special type attacks by 50 percent
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp SPECIAL
	ret c
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp FiftyPercentBoost

SolarPowerPokemon:
INCLUDE "data/abilities/weather_abilities/solar_power_mons.asm"

HandleIronArm:
	call GetCurrentMon
	live_to_static
	ld hl, IronArmPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and TYPE_MASK
	cp STEEL
	ret nz
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp FiftyPercentBoost

INCLUDE "data/abilities/attack_boosting_abilities/iron_arm_mons.asm"

HandleZenFocus:
	call GetCurrentMon
	live_to_static
	ld hl, ZenFocusPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and TYPE_MASK
	cp PSYCHIC_TYPE
	ret nz
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp FiftyPercentBoost

INCLUDE "data/abilities/attack_boosting_abilities/zen_focus_mons.asm"

HandleRainSurge:
	call GetCurrentMon
	live_to_static
	ld hl, RainSurgePokemon
	call IsInByteArray
	ret nc

	; check if it is raining
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	ret nz

	; boost special type attacks by 50 percent
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp SPECIAL
	ret c
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp FiftyPercentBoost

INCLUDE "data/abilities/weather_abilities/rain_surge_mons.asm"

HandlePillowFort:
	call GetOpposingMon
	live_to_static
	ld hl, PillowFortPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp SPECIAL
	ret nc
	newfarcall AttackerHasMoldBreaker ; (no popup)
	ret c
	; the target's ability (unless Neutralizing Gas suppresses it)
	ldh a, [hBattleTurn]
	xor 1
	call IsSideSuppressed
	ret c
	jmp TwentyFivePercentNerf

INCLUDE "data/abilities/defense_boosting_abilities/pillow_fort_mons.asm"

HandleChrysalisHide:
	call GetOpposingMon
	ld hl, ChrysalisHidePokemon
	call IsInAbilityList
	ret nc

	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp SPECIAL
	ret c
	newfarcall AttackerHasMoldBreaker ; (no popup)
	ret c
	jmp FiftyPercentNerf

INCLUDE "data/abilities/defense_boosting_abilities/chrysalis_hide_mons.asm"

HandleMoveEnchancingAbilities:
	; get move type
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and TYPE_MASK
	ld d, a

	; select attacker types
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .check
	ld hl, wEnemyMonType1

.check
	ld a, [hl]
	cp d
	ret z         ; STAB → exit
	inc hl
	ld a, [hl]
	cp d
	ret z         ; STAB → exit
	; no STAB → continue

	; boost damage of non stab moves that fit
	call HandleSharpness
	call HandleBallistics
	call HandleIronFist
	jr HandleStrongJaw

HandleSharpness:
	call GetCurrentMon
	live_to_static
	ld hl, SharpnessPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld hl, SharpMoves
	call IsInByteArray
	ret nc
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jmp FiftyPercentBoost

INCLUDE "data/abilities/attack_boosting_abilities/sharpness_mons.asm"

HandleBallistics:
	call GetCurrentMon
	live_to_static
	ld hl, BallisticsPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld hl, BallisticsMoves
	call IsInByteArray
	ret nc
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jr_dyn FiftyPercentBoost

INCLUDE "data/abilities/attack_boosting_abilities/ballistics_mons.asm"

HandleIronFist:
	call GetCurrentMon
	live_to_static
	ld hl, IronFistPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld hl, PunchingMoves
	call IsInByteArray
	ret nc
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jr TwentyPercentBoost

INCLUDE "data/abilities/attack_boosting_abilities/iron_fist_mons.asm"

HandleStrongJaw:
	call GetCurrentMon
	live_to_static
	ld hl, StrongJawPokemon
	call IsInByteArray
	ret nc

	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld hl, StrongJawMoves
	call IsInByteArray
	ret nc
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jr FiftyPercentBoost

INCLUDE "data/abilities/attack_boosting_abilities/strong_jaw_mons.asm"

; ===========================
; === Ability: Huge Power ===
; ===========================
; A Huge Power mon's Attack stat is doubled: in its damage
; (PolarFangorLightBallBoost in effect_commands.asm, so the AI's damage
; estimates and the move info preview see it too) and in the battle Info
; tab (StatsInfoBox). Not Defense for Body Press, nor special moves.
; Passive: no popup.

IsHugePowerSpecies::
; Carry if species a has Huge Power. Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld hl, HugePowerPokemon
	call IsInAbilityList
	jmp PopBCDEHL

INCLUDE "data/abilities/attack_boosting_abilities/huge_power_mons.asm"

TwentyPercentNerf:
	ld a, 80
	ldh [hMultiplier], a
	call Multiply

	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	jmp Divide

FiftyPercentNerf:
	ld a, 50
	ldh [hMultiplier], a
	call Multiply

	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	jmp Divide

TwentyFivePercentNerf:
	ld a, 75
	ldh [hMultiplier], a
	call Multiply

	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	jmp Divide

FiftyPercentBoost:
	ld a, 50
	jr FinishBoost

ThirtyPercentBoost:
	ld a, 30
	jr FinishBoost

TwentyFivePercentBoost:
	ld a, 25
	jr FinishBoost

TwentyPercentBoost:
	ld a, 20
	; fallthrough

FinishBoost:
	add 100
	ldh [hMultiplier], a
	call Multiply

	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	jmp Divide

PunchingMoves:
	db BULLET_PUNCH
	db DRAIN_PUNCH
	db FIRE_PUNCH
	db ICE_PUNCH
	db MACH_PUNCH
	db METEOR_MASH
	db SHADOW_PUNCH
	db THUNDERPUNCH
	db -1 ; end

SharpMoves:
	db CUT
	db DRAGON_CLAW
	db LEAF_BLADE
	db NIGHT_SLASH
	db SLASH
	db THROAT_CHOP
	db X_SCISSOR
	db -1 ; end

BallisticsMoves:
	db AURORA_BEAM
	db BUBBLEBEAM
	db FIRE_BLAST
	db FLASH_CANNON
	db GUNK_SHOT
	db HYPER_BEAM
	db ICE_BEAM
	db PSYBEAM
	db ROCK_BLAST
	db SIGNAL_BEAM
	db SLUDGE_BOMB
	db WATER_GUN
	db -1 ; end

StrongJawMoves:
	db BITE
	db CRUNCH
	db FIRE_FANG
	db ICE_FANG
	db THUNDER_FANG
	db -1 ; end

; saving a few bytes by putting it here
KnockOffBoost:
	; only apply to knock off
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cp KNOCK_OFF
	ret nz

	; check turn
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_turn

; =====================
; === PLAYER'S TURN ===
; =====================
	ld a, [wEnemyMonItem]
	and a
	ret z                 ; no item → no boost

	; mail don't get knocked off so no boost
	ld [wNamedObjectIndex], a
	ld d, a
	farcall ItemIsMail
	ret c                 ; mail → no boost

	jr FiftyPercentBoost

; ====================
; === ENEMY'S TURN ===
; ====================
.enemy_turn
	ld a, [wBattleMonItem]
	and a
	ret z                 ; no item → no boost

	; mail don't get knocked off so no boost
	ld [wNamedObjectIndex], a
	ld d, a
	farcall ItemIsMail
	ret c                 ; mail → no boost

	jr FiftyPercentBoost
