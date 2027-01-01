; Effect command code moved out of the "Effect Commands" bank to make room.
; The BattleCommand_* entry points stay in effect_commands.asm (DoMove jumps to
; them in that bank) and farjp here; calls back into that bank use farcall /
; farjp, which pass a, bc, de, hl and flags through both ways.

; =============================
; === Ability: Priority ===
; =============================
PriorityAbilityPopup:
; Show the ability popup and the priority text the first time a mon uses
; one of the priority moves with its matching species, once each time it's
; sent out (see ShowOncePerSendOutPopup).
; The priority boost itself comes from GetMovePriority in core.asm.
	ldh a, [hBattleTurn]
	and a
	jr nz, .foe

	; player
	ld a, [wCurPlayerMove]
	ld c, a
	ld a, [wBattleMonSpecies]
	jr .got_user

.foe
	ld a, [wCurEnemyMove]
	ld c, a
	ld a, [wEnemyMonSpecies]

.got_user
	; a = user's species, c = move being used
	ld b, a
	ld a, c
	cpmove IRON_HEAD
	jr nz, .not_iron_head
	ld a, b
	ld hl, PreemptIronHeadPokemon_Popup
	call IsInSpeciesList
	ret nc
	; the text and popup, once per send-out
	ld c, SEND_OUT_POPUP_IRON_HEAD
	farcall CheckSendOutPopupShown
	ret nz
	ShowOncePerSendOutPopup SEND_OUT_POPUP_IRON_HEAD, PreemptText
	jr PriorityBattleText_Call

.not_iron_head
	cpmove ZEN_HEADBUTT
	ret nz
	ld a, b
	ld hl, PreemptZenHeadbuttPokemon_Popup
	call IsInSpeciesList
	ret nc

	; the text and popup, once per send-out
	ld c, SEND_OUT_POPUP_ZEN_HEADBUTT
	farcall CheckSendOutPopupShown
	ret nz
	ShowOncePerSendOutPopup SEND_OUT_POPUP_ZEN_HEADBUTT, PreemptText
	; fallthrough

PriorityBattleText_Call:
	ld hl, PriorityBattleText
	call StdBattleTextbox
	; the text has no prompt, and hBGMapMode is off here: put it on screen
	; so it shows together with the popup
	jmp WaitBGMap

PreemptText: db "Preempt@"

PreemptIronHeadPokemon_Popup:
INCLUDE "data/abilities/speed_abilities/preempt_iron_head_mons.asm"

PreemptZenHeadbuttPokemon_Popup:
INCLUDE "data/abilities/speed_abilities/preempt_zen_headbutt_mons.asm"

_BattleCommand_Critical:
; Determine whether this attack's hit will be critical.
	xor a
	ld [wCriticalHit], a
	ld hl, wHitCueFlags
	res HIT_CUE_SCOPE_LENS_F, [hl]

	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVar
	and a
	ret z

	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyMonItem
	ld a, [wEnemyMonSpecies]
	jr nz, .Item
	ld hl, wBattleMonItem
	ld a, [wBattleMonSpecies]

.Item:
	ld c, 0

	cpspecies CHANSEY
	jr nz, .FocusEnergy
	ld a, [hl]
	cp LUCKY_PUNCH
	jr nz, .FocusEnergy

; +2 critical level
	ld c, 2

.FocusEnergy:
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVar
	bit SUBSTATUS_FOCUS_ENERGY, a
	jr z, .CheckCritical

; +2 critical level
	inc c
	inc c

.CheckCritical:
; Slash Crits and Leaf Blade Crits only apply to a single move each, so
; check the animation first and only look the species up once it has
; picked a list. IsInByteArray wipes every register, so keep the species
; on the stack for the lookups that follow.
	call GetCurrentMon
	push af
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cpmove SLASH
	jr z, .SlashCrits
	cpmove LEAF_BLADE
	jr nz, .SuperLuck

; =================================
; === Ability: Leaf Blade Crits ===
; =================================
.LeafBladeCrits:
	ld hl, LeafBladeCritsPokemon
	jr .AbilityMon

; ============================
; === Ability: Slash Crits ===
; ============================
.SlashCrits:
	ld hl, SlashCritsPokemon

.AbilityMon:
	pop af
	push af ; (the species again, for Super Luck: IsInByteArray leaves a = -1)
	push bc
	call IsInSpeciesList
	pop bc
	jr nc, .SuperLuck
	pop af
	jr .AbilityHit

; ===========================
; === Ability: Super Luck ===
; ===========================
.SuperLuck:
	pop af
	push bc
	ld hl, SuperLuckPokemon
	call IsInSpeciesList
	pop bc
	jr nc, .continue

; Super Luck adds one critical stage.
	push bc
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	pop bc
	jr c, .continue ; suppressed by Neutralizing Gas
	inc c
	jr .continue

; The move always lands a critical hit, unless the target has Crit Guard.
.AbilityHit:
; ==========================
; === Ability: Crit Lock ===
; ==========================
	push bc
	ShowOncePerSendOutPopup SEND_OUT_POPUP_CRIT_LOCK, CritlockText, KEEP
	pop bc
	jr nc, .CritGuard ; Crit Lock is active

.continue
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld hl, CriticalHitMoves
	push bc
	call IsInMoveList
	pop bc
	jr nc, .ScopeLens

; High-critical-hit moves add one stage.
	inc c

.ScopeLens:
	push bc
	farcall GetUserItem
	ld a, b
	cp HELD_CRITICAL_UP ; Increased critical chance. Only Scope Lens has this.
	pop bc
	jr nz, .Tally

; +1 critical level
	inc c

; The same rolls as .Tally, also checked one stage lower: if only the lens's
; stage makes this a critical hit, BattleCommand_CriticalText plays its
; animation (HIT_CUE_SCOPE_LENS_F).
	ld a, c
	cp 4
	jr nc, .CritGuard ; +3 or more even without it
	call BattleRandom
	ld b, a
	ld a, c
	cp 3
	jr z, .lens_from_two
	cp 2
	jr z, .lens_from_one
	; +1 (1/8), else the base chance (1/24 of 0..239)
	ld a, b
	and 7
	ret nz
	ld a, b
	cp 240
	jr nc, .lens_crit
	ld c, 24
	call SimpleDivide
	and a
	jr z, .CritGuard
	jr .lens_crit

.lens_from_one
	; +2 (1/2), else +1 (1/8)
	bit 7, b
	ret nz
	ld a, b
	and 7
	jr z, .CritGuard
	jr .lens_crit

.lens_from_two
	; +3 (sure), else +2 (1/2)
	bit 7, b
	jr z, .CritGuard
.lens_crit
	ld hl, wHitCueFlags
	set HIT_CUE_SCOPE_LENS_F, [hl]
	jr .CritGuard

.Tally:
	ld a, c
	cp 3
	jr nc, .CritGuard ; +3 or more always crits
	and a
	jr z, .base_chance
	call BattleRandom
	dec c
	jr z, .stage_one
	bit 7, a ; +2: 1/2
	ret nz
	jr .CritGuard
.stage_one
	and 7 ; +1: 1/8
	ret nz
	jr .CritGuard
.base_chance
; Reject 240..255 so the remaining 240 values divide evenly by 24.
	call BattleRandom
	cp 240
	jr nc, .base_chance
	ld c, 24
	call SimpleDivide
	and a
	ret nz

; ===========================
; === Ability: Crit Guard ===
; ===========================
.CritGuard:
	call GetOpposingMon
	ld hl, CritGuardPokemon
	call IsInAbilityListNG
	jr nc, .crit_guard_checks_done

	showdefensiveability CritGuardText
	ret

.crit_guard_checks_done
CriticialHitLoaded:
	ld a, 1
	ld [wCriticalHit], a
	ret

CritlockText: db "Crit Lock@"
CritGuardText: db "Crit Guard@"

INCLUDE "data/moves/critical_hit_moves.asm"
INCLUDE "data/abilities/defensive_abilities/crit_guard_mons.asm"
INCLUDE "data/abilities/critical_hit_abilities/slash_crits_mons.asm"
INCLUDE "data/abilities/critical_hit_abilities/leaf_blade_crits_mons.asm"
INCLUDE "data/abilities/critical_hit_abilities/super_luck_mons.asm"


_BattleCommand_CheckHit:
; Pressure: the move is used on the target (engine/abilities/pressure.asm)
	farcall PressureDeductPP

; ================================================================================
; === Defensive Abilities: Flame War, Grounded, Immunity, Levitate, Waterproof ===
; ================================================================================
	farcall DefensiveAbilities

	farcall DreamEaterMiss
	jmp z, .Miss

	farcall ProtectMiss
	jmp nz, .Miss

	farcall DrainSub
	jmp z, .Miss

; ========================
; === Ability: No Guard ===
; ========================
	; the user or the target has No Guard: it hits (even in the air or
	; underground)
	farcall NoGuardCheck
	ret c

	farcall FlyDigMovesMiss
	jmp nz, .Miss

	farcall ThunderRain
	ret z

	farcall ToxicPoison
	ret z

	farcall BlizzardSnow
	ret z

	farcall HurricaneRain
	ret z 

	farcall XAccuracy
	ret nz

	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_target

	; Check if either side is asleep
	; Sleeping Pokemon can't dodge any moves
	; player attacking enemy
	ld a, [wEnemyMonStatus]
	jr .check_sleep

.enemy_target
	; enemy attacking player
	ld a, [wBattleMonStatus]

.check_sleep
	and SLP_MASK
	jr z, .not_asleep

	; target is asleep â‡’ always hit
	scf
	ret

.not_asleep

	; Perfect-accuracy moves
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_ALWAYS_HIT
	ret z
	cp EFFECT_FORCE_SWITCH
	ret z
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cpmove STRUGGLE
	ret z

; ==========================
; === Ability: True Horn ===
; ==========================
	surefire_ability MEGAHORN, TrueHornPokemon, SEND_OUT_POPUP_TRUE_HORN, TrueHornText

; ===========================
; === Ability: Stormbound ===
; ===========================
; Its Electric moves never miss.
	surefire_type_ability ELECTRIC, StormboundPokemon, SEND_OUT_POPUP_STORMBOUND, StormboundText

; ===========================
; === Ability: True Flame ===
; ===========================
; Its Fire moves never miss.
	surefire_type_ability FIRE, TrueFlamePokemon, SEND_OUT_POPUP_TRUE_FLAME, TrueFlameText

; ===========================
; === Ability: Frost Lock ===
; ===========================
; Its Ice moves never miss.
	surefire_type_ability ICE, FrostLockPokemon, SEND_OUT_POPUP_FROST_LOCK, FrostLockText

; ==========================
; === Ability: Hydro Aim ===
; ==========================
; Its Water moves never miss.
	surefire_type_ability WATER, HydroAimPokemon, SEND_OUT_POPUP_HYDRO_AIM, HydroAimText

; ============================
; === Ability: Stonefall =====
; ============================
	surefire_ability ROCK_SLIDE, StonefallPokemon, SEND_OUT_POPUP_STONE_FALL, Stone_FallText

; ============================
; === Ability: Stonebound =====
; ============================
; Its Rock moves never miss.
	surefire_type_ability ROCK, StoneboundPokemon, SEND_OUT_POPUP_STONEBOUND, StoneboundText

; ============================
; === Ability: Drowsy Aura ===
; ============================
; Its sleep moves (EFFECT_SLEEP) never miss.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_SLEEP
	jr nz, .not_drowsy_aura
	call GetCurrentMon
	ld hl, DrowsyAuraPokemon
	call IsInSpeciesList
	jr nc, .not_drowsy_aura
	; its popup over the user's HUD, once per send-out
	ShowOncePerSendOutPopup SEND_OUT_POPUP_DROWSY_AURA, DrowsyAuraText, KEEP
	ret nc
.not_drowsy_aura

; ===========================
; === Ability: Astral Aim ===
; ===========================
	surefire_ability METEOR_MASH, AstralAimPokemon, SEND_OUT_POPUP_ASTRAL_AIM, AstralAimText

; ==========================
; === Ability: Combatant ===
; ==========================
; Its punching and kicking moves (CombatantMoves) never miss.
	call GetCurrentMon
	ld hl, CombatantPokemon
	call IsInSpeciesList
	jr nc, .not_combatant
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld hl, CombatantMoves
	call IsInMoveList
	jr nc, .not_combatant
	; its popup over the user's HUD, once per send-out
	ShowOncePerSendOutPopup SEND_OUT_POPUP_COMBATANT, CombatantText, KEEP
	ret nc
.not_combatant

	; the base accuracy, for the cue reruns (.FinalAccuracy rewrites it)
	call .UserMoveAcc
	ld a, [hl]
	ld [wHitCueBaseAcc], a
	call .FinalAccuracy
	ld a, b
	cp -1
	jr z, .sure_hit

	call BattleRandom
	cp b
	jr c, .HitCues

; BrightPowder's animation if the move would have hit without it
	push af
	ld a, 1 << HIT_CUE_NO_BRIGHTPOWDER_F
	call .AccuracyWithout
	pop af
	call .MissedOn
	jmp c, .Miss
	farcall ItemCueAnim ; (the holder is the target)
	jmp .Miss

.sure_hit
; It can't miss: roll only if Keen Eye or a lens is what makes it sure.
	ld a, 1 << HIT_CUE_NO_KEEN_EYE_F
	call .AccuracyWithout
	inc b
	jr nz, .roll_for_cues
	ld a, 1 << HIT_CUE_NO_LENS_F
	call .AccuracyWithout
	inc b
	ret z
.roll_for_cues
	call BattleRandom
	; fallthrough

.HitCues:
; a = the roll the move hit on. Keen Eye's popup and the lens's animation,
; each if the move would have missed without it.
	push af
	ld a, 1 << HIT_CUE_NO_KEEN_EYE_F
	call .AccuracyWithout
	pop af
	push af
	call .MissedOn
	jr nc, .keen_eye_cue_done
	ld b, BANK(KeenEyeText)
	ldh a, [hBattleTurn]
	ld c, a ; ABILITY_POPUP_PLAYER / ABILITY_POPUP_ENEMY
	ld de, KeenEyeText
	farcall ShowAbilityPopup
.keen_eye_cue_done
	; last, so the move struct keeps the full stat-modified accuracy
	ld a, 1 << HIT_CUE_NO_LENS_F
	call .AccuracyWithout
	pop af
	call .MissedOn
	ret nc
	farjp SwitchCoreItemCueAnim ; (the holder is the user)

.MissedOn:
; Carry if roll a misses against accuracy b (255 never misses).
	inc b
	jr z, .never_misses
	dec b
	cp b
	ccf
	ret
.never_misses
	and a
	ret

.AccuracyWithout:
; b = the final accuracy with the HIT_CUE_NO_* effects in a left out.
	ld hl, wHitCueFlags
	or [hl]
	ld [hl], a
	call .UserMoveAcc
	ld a, [wHitCueBaseAcc]
	ld [hl], a
	call .FinalAccuracy
	ld hl, wHitCueFlags
	ld a, [hl]
	and 1 << HIT_CUE_SCOPE_LENS_F
	ld [hl], a
	ret

.UserMoveAcc:
	ld hl, wPlayerMoveStruct + MOVE_ACC
	ldh a, [hBattleTurn]
	and a
	ret z
	ld hl, wEnemyMoveStruct + MOVE_ACC
	ret

.FinalAccuracy:
; b = the move's accuracy after stages, Keen Eye, Wide / Zoom Lens and
; Bright Powder (also AI_EnemyMoveAccuracy).
	call .StatModifiers

	ld a, [wPlayerMoveStruct + MOVE_ACC]
	ld b, a
	ldh a, [hBattleTurn]
	and a
	jr z, .WideLens
	ld a, [wEnemyMoveStruct + MOVE_ACC]
	ld b, a

.WideLens:
	call .WideLensBoost

;.BrightPowder:
	ld a, [wHitCueFlags]
	bit HIT_CUE_NO_BRIGHTPOWDER_F, a
	ret nz
	push bc
	farcall GetOpponentItem
	ld a, b
	cp HELD_BRIGHTPOWDER
	ld a, c ; % miss
	pop bc
	jr nz, .skip_brightpowder

	ld c, a
	ld a, b
	sub c
	ld b, a
	jr nc, .skip_brightpowder
	ld b, 0

.skip_brightpowder
	ret

.Miss:
; Keep the damage value intact if we're using (Hi) Jump Kick.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_JUMP_KICK
	call nz, ResetDamage

.Missed:
	farjp Eff_Comands_AttackedMissed

.WideLensBoost:
	ld a, [wHitCueFlags]
	bit HIT_CUE_NO_LENS_F, a
	ret nz
	push bc
	farcall GetUserItem
	pop bc
	ld a, [hl]
	cp ZOOM_LENS
	jr z, .zoom_lens
	cp WIDE_LENS
	ret nz
	jmp Add10PercentToB

.zoom_lens
; Only works if user goes second
	farcall CheckOpponentWentFirst
	ret z
	jmp Add20PercentToB

.StatModifiers:
	; load the user's accuracy into b and the opponent's evasion into c.
	ld hl, wPlayerMoveStruct + MOVE_ACC
	ld a, [wPlayerAccLevel]
	ld b, a
	ld a, [wEnemyEvaLevel]
	ld c, a
	call .UnawareStages

	ldh a, [hBattleTurn]
	and a
	jr z, .got_acc_eva

	ld hl, wEnemyMoveStruct + MOVE_ACC
	ld a, [wEnemyAccLevel]
	ld b, a
	ld a, [wPlayerEvaLevel]
	ld c, a
	call .UnawareStages

.got_acc_eva
	ld a, c
	cp b
	jr c, .skip_foresight_check

	; if the target's evasion is greater than the user's accuracy,
	; check the target's foresight status
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	bit SUBSTATUS_IDENTIFIED, a
	ret nz

.skip_foresight_check
	; subtract evasion from 14
	ld a, MAX_STAT_LEVEL + 1
	sub c
	ld c, a
	; store the base move accuracy for math ops
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	push hl
	ld d, 2 ; do this twice, once for the user's accuracy and once for the target's evasion

.accuracy_loop
	; look up the multiplier from the table
	push bc
	ld hl, AccuracyLevelMultipliers
	dec b
	sla b
	ld c, b
	ld b, 0
	add hl, bc
	pop bc
	; multiply by the first byte in that row...
	ld a, [hli]
	ldh [hMultiplier], a
	call Multiply
	; ... and divide by the second byte
	ld a, [hl]
	ldh [hDivisor], a
	ld b, 4
	call Divide
	; minimum accuracy is $0001
	ldh a, [hQuotient + 3]
	ld b, a
	ldh a, [hQuotient + 2]
	or b
	jr nz, .min_accuracy
	ldh [hQuotient + 2], a
	ld a, 1
	ldh [hQuotient + 3], a

.min_accuracy
	; do the same thing to the target's evasion
	ld b, c
	dec d
	jr nz, .accuracy_loop

; =========================
; === Ability: Keen Eye ===
; =========================
; The attacker's moves are 1.3x as accurate, unless Neutralizing Gas
; suppresses its ability.
	ld a, [wHitCueFlags]
	bit HIT_CUE_NO_KEEN_EYE_F, a
	jr nz, .skip_keen_eye
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	jr c, .skip_keen_eye
	call GetCurrentMon
	ld hl, KeenEyePokemon
	call IsInSpeciesList
	jr nc, .skip_keen_eye
	ld a, 130
	call AccuracyCalc

.skip_keen_eye
	; if the result is more than 2 bytes, max out at 100%
	ldh a, [hQuotient + 2]
	and a
	ldh a, [hQuotient + 3]
	jr z, .finish_accuracy
	ld a, $ff

.finish_accuracy
	pop hl
	ld [hl], a
	ret


_BattleCommand_CheckHit.UnawareStages:
; b = the attacker's accuracy stage, c = the target's evasion stage.
; Unaware: an Unaware attacker ignores the target's evasion stage, and an
; Unaware target ignores the attacker's accuracy stage. Keeps hl.
	push hl
	farcall IsAttackerUnaware ; (keeps bc)
	jr nc, .attacker_not_unaware
	ld c, BASE_STAT_LEVEL
.attacker_not_unaware
	farcall IsTargetUnaware
	jr nc, .done
	ld b, BASE_STAT_LEVEL
.done
	pop hl
	ret

AccuracyCalc:
	ldh [hMultiplier], a
	call Multiply

	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	jmp Divide

INCLUDE "data/abilities/accuracy_abilities/true_horn_mons.asm"
INCLUDE "data/abilities/accuracy_abilities/stormbound_mons.asm"
INCLUDE "data/abilities/accuracy_abilities/true_flame_mons.asm"
INCLUDE "data/abilities/accuracy_abilities/true_blizzard_mons.asm"
INCLUDE "data/abilities/accuracy_abilities/sure_stream_mons.asm"
INCLUDE "data/abilities/accuracy_abilities/stonefall_mons.asm"
INCLUDE "data/abilities/accuracy_abilities/stonebound_mons.asm"
INCLUDE "data/abilities/accuracy_abilities/drowsy_aura_mons.asm"
INCLUDE "data/abilities/accuracy_abilities/meteor_lock_mons.asm"
INCLUDE "data/abilities/accuracy_abilities/combatant_mons.asm"

INCLUDE "data/abilities/accuracy_abilities/keen_eye_mons.asm"

KeenEyeText: db "Keen Eye@"

AI_EnemyMoveAccuracy::
; a = the chance (0-255, 255: it can't miss) that the enemy's move in
; wEnemyMoveStruct hits the player's mon, as _BattleCommand_CheckHit works it
; out: No Guard on either side, Thunder / Hurricane in rain, Blizzard in snow,
; Toxic from a Poison type, X Accuracy, a sleeping target, moves that can't
; miss, the always-hit abilities (True Horn, Stormbound...), then accuracy /
; evasion stages, Keen Eye, Wide / Zoom Lens and Bright Powder. Immunities,
; Protect and Fly / Dig are left to the callers. Use with farcall;
; preserves bc, de, hl.
	push hl
	push de
	push bc
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	ld a, [wEnemyMoveStruct + MOVE_ACC]
	push af
	call .chance
	ld b, a
	pop af
	ld [wEnemyMoveStruct + MOVE_ACC], a ; (.FinalAccuracy writes it)
	pop af
	ldh [hBattleTurn], a
	ld a, b
	pop bc
	pop de
	pop hl
	ret

.chance
	farcall NoGuardCheck
	jr c, .sure
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_TOXIC
	jr z, .toxic
	ld b, WEATHER_RAIN
	cp EFFECT_THUNDER
	jr z, .weather
	cp EFFECT_HURRICANE
	jr z, .weather
	ld b, WEATHER_SNOW
	cp EFFECT_BLIZZARD
	jr nz, .no_weather
.weather
	ld a, [wBattleWeather]
	cp b
	jr z, .sure
	jr .no_weather
.toxic
	ld a, [wEnemyMonType1]
	cp POISON
	jr z, .sure
	ld a, [wEnemyMonType2]
	cp POISON
	jr z, .sure
.no_weather
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_X_ACCURACY, a
	jr nz, .sure
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr nz, .sure
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_ALWAYS_HIT
	jr z, .sure
	cp EFFECT_FORCE_SWITCH
	jr z, .sure
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove STRUGGLE
	jr z, .sure
	; the always-hit abilities
	ld b, a
	call BattleHasSureHitAbility
	jr c, .sure
	call _BattleCommand_CheckHit.FinalAccuracy
	ld a, b
	ret
.sure
	ld a, $ff
	ret

BattleHasSureHitAbility::
; b = move. Carry if the acting mon's ability makes it never miss.
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	jr nc, .active
	and a
	ret
.active
	call GetCurrentMon
	; fallthrough

SpeciesHasSureHitAbility::
; a = species, b = move. Carry if its ability makes this move never miss.
; Ignores battle suppression for party move screens. Use with farcall.
	push bc
	push de
	push af
	ld a, b
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	ld hl, .SureHitAbilities
	ld de, 4
	call IsInWordArray
	jr nc, .absent
	inc hl
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	push af
	call IsInSpeciesList
	jr nc, .absent ; (another of its abilities may cover the move)
	pop af
	pop de
	pop bc
	scf
	ret
.absent
	pop af
	pop de
	pop bc
	push bc
	push de
	push af
	; the abilities of the move's type (Stormbound...)
	ld a, b
	farcall MoveData_GetType
	and TYPE_MASK
	ld c, a
	ld hl, .SureHitTypes
.type_loop
	ld a, [hli]
	cp -1
	jr z, .not_type
	cp c
	ld a, [hli]
	ld e, a ; (de: this type's list)
	ld a, [hli]
	ld d, a
	jr nz, .type_loop
	pop af
	push af
	ld h, d
	ld l, e
	call IsInSpeciesList
	jr c, .sure
.not_type
	; Combatant: its punching and kicking moves
	ld a, b
	ld hl, CombatantMoves
	call IsInMoveList
	jr nc, .not_combatant
	pop af
	push af
	ld hl, CombatantPokemon
	call IsInSpeciesList
	jr c, .sure
.not_combatant
	; Drowsy Aura: its sleep moves
	ld a, b
	farcall MoveData_GetEffect
	cp EFFECT_SLEEP
	jr nz, .not_drowsy_aura
	pop af
	push af
	ld hl, DrowsyAuraPokemon
	call IsInSpeciesList
	jr c, .sure
.not_drowsy_aura
	pop af
	pop de
	pop bc
	and a
	ret

.sure
	pop af
	pop de
	pop bc
	scf
	ret

.SureHitTypes:
; the types whose moves never miss for these species (surefire_type_ability)
	dbw ELECTRIC, StormboundPokemon
	dbw FIRE, TrueFlamePokemon
	dbw ICE, FrostLockPokemon
	dbw WATER, HydroAimPokemon
	dbw ROCK, StoneboundPokemon
	db -1

.SureHitAbilities:
; the moves that never miss for these species (_BattleCommand_CheckHit)
	dw MEGAHORN,    TrueHornPokemon
	dw ROCK_SLIDE,  StonefallPokemon
	dw METEOR_MASH, AstralAimPokemon
	dw -1

AI_CritStage::
; The critical stage of the move in the attacker's move struct (hBattleTurn:
; 0 the player's, 1 the enemy's), as _BattleCommand_Critical works it out
; before its roll: a = 0, 1, 2 or 3 (3: it always crits: +3 or more, or Slash
; Crits / Leaf Blade Crits); a = $ff if it can't crit (no power, or the
; target has Crit Guard). Use with farcall; preserves bc, de, hl.
	push hl
	push de
	push bc
	call .stage
	pop bc
	pop de
	pop hl
	ret

.none
	ld a, $ff
	ret

.stage
	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVar
	and a
	jr z, .none
	call GetOpposingMon
	ld hl, CritGuardPokemon
	call IsInAbilityList
	jr c, .none
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyMonItem
	ld a, [wEnemyMonSpecies]
	jr nz, .got_mon
	ld hl, wBattleMonItem
	ld a, [wBattleMonSpecies]
.got_mon
	ld c, 0
	cpspecies CHANSEY
	jr nz, .focus
	ld a, [hl]
	cp LUCKY_PUNCH
	jr nz, .focus
	ld c, 2
.focus
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVar
	bit SUBSTATUS_FOCUS_ENERGY, a
	jr z, .lock
	inc c
	inc c
.lock
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld de, SlashCritsPokemon
	cpmove SLASH
	jr z, .lock_list
	ld de, LeafBladeCritsPokemon
	cpmove LEAF_BLADE
	jr nz, .luck
.lock_list
	push bc
	call GetCurrentMon
	ld h, d
	ld l, e
	call IsInAbilityList
	pop bc
	jr c, .always
.luck
	push bc
	call GetCurrentMon
	ld hl, SuperLuckPokemon
	call IsInAbilityList
	pop bc
	jr nc, .high
	inc c
.high
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld hl, CriticalHitMoves
	push bc
	call IsInMoveList
	pop bc
	jr nc, .lens
	inc c
.lens
	push bc
	farcall GetUserItem
	ld a, b
	pop bc
	cp HELD_CRITICAL_UP
	jr nz, .tally
	inc c
.tally
	ld a, c
	cp 3
	ret c
.always
	ld a, 3
	ret

INCLUDE "data/battle/accuracy_multipliers.asm"

; Input: percentage in B.
; Output: B *= 1.1. A clobbered.
Add10PercentToB:
	ld a, b
	push bc
	ld c, 10
	call SimpleDivide ; Divide a by c. Return quotient b and remainder a.
	cp 5 ; We use the remainder to round the quotient.
	ld a, b ; Saves the quotient in A.
	pop bc
	jr c, .floor

	; ceil
	inc a

.floor
	add b
	ld b, a
	ret nc

	ld b, $ff ; Prevent overflow.
	ret

; Input: percentage in B.
; Output: B *= 1.2. A clobbered.
Add20PercentToB:
	ld a, b
	push bc
	ld c, 5
	call SimpleDivide ; Divide a by c. Return quotient b and remainder a.
	cp 3 ; round if remainder >= 3 (half of 5)
	ld a, b ; quotient
	pop bc
	jr c, .floor

	; ceil
	inc a

.floor
	add b
	ld b, a
	ret nc

	ld b, $ff ; Prevent overflow.
	ret
