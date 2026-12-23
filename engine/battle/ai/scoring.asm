AIScoring: ; used only for BANK(AIScoring)

INCLUDE "engine/battle/ai/layers/ai_basic.asm"
INCLUDE "engine/battle/ai/layers/ai_types.asm"
INCLUDE "engine/battle/ai/layers/ai_smart.asm"
INCLUDE "engine/battle/ai/layers/ai_aggressive.asm"
INCLUDE "engine/battle/ai/layers/ai_final_attack.asm"
INCLUDE "engine/battle/ai/layers/ai_smart_switch.asm"
INCLUDE "engine/battle/ai/layers/ai_none.asm"

INCLUDE "engine/battle/ai/ability_lists.asm"
INCLUDE "engine/battle/ai/contact_recoil.asm"
INCLUDE "engine/battle/ai/last_turn.asm"
INCLUDE "engine/battle/ai/turn_reads.asm"
INCLUDE "engine/battle/ai/added_effects.asm"
INCLUDE "data/battle/ai/status_only_effects.asm"

BoostingMoveEffects:
	db EFFECT_ATTACK_UP_2
	db EFFECT_SP_ATK_UP
	db EFFECT_SP_ATK_UP_2
	db EFFECT_SUBSTITUTE
	db EFFECT_CURSE
	db EFFECT_CALM_MIND
	db EFFECT_BULK_UP
	db EFFECT_DRAGON_DANCE
	db EFFECT_QUIVER_DANCE
	db EFFECT_FURY_DRIVE
	db EFFECT_GROWTH
	db -1 ; end

AIDiscourageMove:
	ld a, [hl]
	add 20
	ld [hl], a
	ret

AIGetEnemyMove:
; Load attributes of move a into ram

	push hl
	push de
	push bc
	ld de, wEnemyMoveStruct
	call AILoadMoveStruct
	jmp PopBCDEHL

AIGetPlayerMove:
; Load attributes of move a into ram

	push hl
	push de
	push bc
	ld de, wPlayerMoveStruct
	call AILoadMoveStruct

	pop bc
	pop de
	pop hl
	ret

AI_80_20:
	call Random
	cp 20 percent - 1
	ret

AI_50_50:
	call Random
	cp 50 percent + 1
	ret

AIPlayerDamageCalc:
; wCurDamage = the player's move in wPlayerMoveStruct against the enemy
; (hBattleTurn = 0): fixed damage for Seismic Toss, Super Fang and the like.
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	ld de, 1
	ld hl, ConstantDamageEffects
	call IsInArray
	jr nc, .notconstant
	farjp AI_FixedDamage ; engine/battle/ai/ko_checks.asm

.notconstant
	callfar PlayerAttackDamage
	callfar BattleCommand_DamageCalc
	callfar BattleCommand_Stab
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	jr AI_ApplyDoubleHit.effect

AIDamageCalc:
	ld a, 1
	ldh [hBattleTurn], a
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld de, 1
	ld hl, ConstantDamageEffects
	call IsInArray
	jr nc, .notconstant
	farjp AI_FixedDamage ; engine/battle/ai/ko_checks.asm

.notconstant
	callfar EnemyAttackDamage
	callfar BattleCommand_DamageCalc
	callfar BattleCommand_Stab
	; fallthrough

AI_ApplyDoubleHit:
; What the move's script adds to its damage: conditional doubling
; (AI_AdjustDamage), then two hits for two-hit moves (Iron Dukes,
; Twineedle-like) and for 2-5 hit moves (Rock Blast, Fury Strikes: counted
; at 2 hits, the cautious estimate). The same for the player's, from
; AIPlayerDamageCalc.
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
.effect
	newfarcall AI_AdjustDamage ; engine/battle/ai/ko_checks.asm
	cp EFFECT_DOUBLE_FLINCH_HIT
	jr z, .double
	cp EFFECT_POISON_MULTI_HIT
	jr z, .double
	cp EFFECT_MULTI_HIT
	ret nz
.double
	push hl
	ld hl, wCurDamage + 1
	ld a, [hl]
	add a
	ld [hld], a
	ld a, [hl]
	adc a
	ld [hl], a
	jr nc, .done
	ld a, $ff
	ld [hli], a
	ld [hl], a
.done
	pop hl
	ret

INCLUDE "data/battle/ai/constant_damage_effects.asm"

AICheckPlayerMaxHP:
	push hl
	push de
	push bc
	ld de, wBattleMonHP
	ld hl, wBattleMonMaxHP
	jr AICheckMaxHP

AICheckEnemyMaxHP:
	push hl
	push de
	push bc
	ld de, wEnemyMonHP
	ld hl, wEnemyMonMaxHP
	; fallthrough

AICheckMaxHP:
; Return carry if hp at de matches max hp at hl.

	ld a, [de]
	inc de
	cp [hl]
	jr nz, .not_max

	inc hl
	ld a, [de]
	cp [hl]
	jr nz, .not_max

	pop bc
	pop de
	pop hl
	scf
	ret

.not_max
	pop bc
	pop de
	pop hl
	and a
	ret

AICheckPlayerHalfHP:
	push hl
	ld hl, wBattleMonHP
	ld b, [hl]
	inc hl
	ld c, [hl]
	sla c
	rl b
	inc hl
	inc hl
	ld a, [hld]
	cp c
	ld a, [hl]
	sbc b
	pop hl
	ret

AICheckEnemyHalfHP:
	push hl
	push de
	push bc
	ld hl, wEnemyMonHP
	ld b, [hl]
	inc hl
	ld c, [hl]
	sla c
	rl b
	inc hl
	inc hl
	ld a, [hld]
	cp c
	ld a, [hl]
	sbc b
	jmp PopBCDEHL

AICheckEnemyQuarterHP:
	push hl
	push de
	push bc
	ld hl, wEnemyMonHP
	ld b, [hl]
	inc hl
	ld c, [hl]
	sla c
	rl b
	sla c
	rl b
	inc hl
	inc hl
	ld a, [hld]
	cp c
	ld a, [hl]
	sbc b
	jmp PopBCDEHL

AICheckPlayerQuarterHP:
	push hl
	ld hl, wBattleMonHP
	ld b, [hl]
	inc hl
	ld c, [hl]
	sla c
	rl b
	sla c
	rl b
	inc hl
	inc hl
	ld a, [hld]
	cp c
	ld a, [hl]
	sbc b
	pop hl
	ret

AIHasMoveEffect:
; Return carry if the enemy has move b.

	push hl
	ld hl, wEnemyMonMoves
	ld c, NUM_MOVES

.checkmove
	ld a, [hli]
	and a
	jr z, .no

	call AIGetEnemyMove

	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp b
	jr z, .yes

	dec c
	jr nz, .checkmove

.no
	pop hl
	and a
	ret

.yes
	pop hl
	scf
	ret

PlayerHasMoveEffect:
; Return carry if the player has move b.

	push hl
	ld hl, wBattleMonMoves
	ld c, NUM_MOVES

.checkmove
	ld a, [hli]
	and a
	jr z, .no

	call AIGetPlayerMove

	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp b
	jr z, .yes

	dec c
	jr nz, .checkmove

.no
	pop hl
	and a
	ret

.yes
	pop hl
	scf
	ret

PlayerHasPriorityMove:
; Return carry if the player has a priority attack: a Quick Attack-like move,
; or a Flying move Gale Wings gives priority (it's at full HP). Like
; PlayerHasMoveEffect, clobbers a, b and c.
	ld b, EFFECT_PRIORITY_HIT
	call PlayerHasMoveEffect
	ret c
	farjp GaleWingsPlayerHasPriority_Far ; engine/abilities/gale_wings.asm

AIHasMoveInArray:
; Return carry if the enemy has a move in dw move list hl.

	push hl
	push de
	push bc

	ld de, wEnemyMonMoves
	ld b, NUM_MOVES
.check
	ld a, [de]
	inc de
	call IsInMoveList
	jr c, .done
	dec b
	jr nz, .check

.done
	jmp PopBCDEHL

INCLUDE "data/battle/ai/useful_moves.asm"

DoIt:
rept 7
	dec [hl]
endr
StrongEncourage:
	dec [hl]
StandardEncourage:
	dec [hl]
	dec [hl]
	ret

StandardDiscourage:
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

; ================================
; === Speed Checks - Simulated ===
; ================================
DoesAIOutSpeedPlayer:
; Weather speed abilities (Swift Swim...) don't raise Speed: as in
; DetermineMoveOrder, their user just moves first, unless both have one,
; it's paralyzed, it's at -2 Speed or lower, or the other side is at +2 or
; higher. Not under Trick Room.
	ld a, [wTrickRoomCount]
	and a
	jr nz, .speed_check
	ld a, [wEnemyMonSpecies]
	call .WeatherSpeedActive
	jr nc, .enemy_no_weather
	ld a, [wBattleMonSpecies]
	call .WeatherSpeedActive
	jr c, .speed_check ; both
	ld a, [wEnemyMonStatus]
	and 1 << PAR
	jr nz, .speed_check
	ld a, [wPlayerSpdLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .speed_check
	ld a, [wEnemySpdLevel]
	cp BASE_STAT_LEVEL - 1
	jr nc, .yes
	jr .speed_check

.enemy_no_weather
	ld a, [wBattleMonSpecies]
	call .WeatherSpeedActive
	jr nc, .speed_check
	ld a, [wBattleMonStatus]
	and 1 << PAR
	jr nz, .speed_check
	ld a, [wEnemySpdLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .speed_check
	ld a, [wPlayerSpdLevel]
	cp BASE_STAT_LEVEL - 1
	jr nc, .no

.speed_check
; Return carry if enemy is faster than player (slower under Trick Room: a
; speed tie is never a sure thing either way).
	push bc
	ld a, [wTrickRoomCount]
	and a
	jr nz, .trick_room
	ld a, [wEnemyMonSpeed + 1]
	ld b, a
	ld a, [wBattleMonSpeed + 1]
	cp b
	ld a, [wEnemyMonSpeed]
	ld b, a
	ld a, [wBattleMonSpeed]
	sbc b
	pop bc
	ret

.trick_room
	ld a, [wBattleMonSpeed + 1]
	ld b, a
	ld a, [wEnemyMonSpeed + 1]
	cp b
	ld a, [wBattleMonSpeed]
	ld b, a
	ld a, [wEnemyMonSpeed]
	sbc b
	pop bc
	ret

.yes
	scf
	ret

.no
	xor a
	ret

.WeatherSpeedActive:
; a = species: carry if its weather speed ability works in this weather.
; Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld b, a
	ld a, [wBattleWeather]
	ld hl, SwiftSwimPokemon_AI
	cp WEATHER_RAIN
	jr z, .weather_check
	ld hl, ChlorophyllPokemon_AI
	cp WEATHER_SUN
	jr z, .weather_check
	ld hl, SandRushPokemon_AI
	cp WEATHER_SANDSTORM
	jr z, .weather_check
	ld hl, SlushRushPokemon_AI
	cp WEATHER_SNOW
	jr z, .weather_check
	and a
	jmp PopBCDEHL

.weather_check
	ld a, b
	call IsInAbilityList
	jmp PopBCDEHL

; functions to check if the player can KO the AI
; and decide to use boosting moves
; =============================
; === AI Boosting Functions ===
; =============================
; decide if AI should use boosting moves
; generally don't boost if player will just KO anyway
; returns carry if the AI can boost
ShouldAIBoost:
; its KO checks load other moves into wEnemyMoveStruct: put this one back
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld [wAIBoostMove], a
	call .Decide
	push af
	ld a, [wAIBoostMove]
	call AIGetEnemyMove
	pop af
	ret

.Decide:
	call IsAttackMaxed
	jmp c, .dont_boost
	call IsSpecialAttackMaxed
	jmp c, .dont_boost

; don't boost if choice locked
	call DoesEnemyHaveChoiceItem
	jmp c, .dont_boost

; if players last move was sucker punch - 50% chance to boost
	ld a, [wLastPlayerMove]
	and a
	jr z, .not_using_sucker_punch
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_SUCKER_PUNCH
	jr nz, .not_using_sucker_punch
	call AI_50_50
	jr nc, .not_using_sucker_punch
	; (a boost makes Sucker Punch fail, but not the player's other attacks)
	call CanPlayerKO
	jmp c, .dont_boost
	jmp .boost

.not_using_sucker_punch
; if we are faster and player is flying or underground just boost
	call DoesAIOutSpeedPlayer
	jr nc, .check_uber_immune
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jmp nz, .boost

.check_uber_immune
; if the player has roar/whirlwind/haze
; and we aren't immune to it then 50% to not boost
	ld a, [wEnemyMonSpecies]
	call DoesPokemonHaveUberImmunity
	jr c, .no_force_switch

	ld a, [wLastPlayerMove]
	and a
	jr z, .check_force_switch_moves
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_FORCE_SWITCH
	jmp z, .dont_boost

.check_force_switch_moves
	ld b, EFFECT_FORCE_SWITCH
	call PlayerHasMoveEffect
	jr c, .maybe_dont_boost
	ld b, EFFECT_RESET_STATS
	call PlayerHasMoveEffect
	jr nc, .no_force_switch

.maybe_dont_boost
	call Random
	cp 50 percent
	jr c, .decide_not_to_boost

.no_force_switch
; if our offence is already at or over +1
; and either side can 2HKO, just attack
; this is to prevent the AI from boosting
; until it only gets one attack off,
; should attack earlier for more damage
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 1
	jr nc, .check_mutual_2HKO

.check_special_attack
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 1
	jr c, .check_speed

.check_mutual_2HKO
; if  player is physical then skip mutual 2HKO check
	call IsPlayerPhysicalOrSpecial
	jr c, .check_speed

	call CanAI2HKO
	jr c, .decide_not_to_boost
	call CanPlayer2HKO
	jr c, .decide_not_to_boost

.check_speed
; who moves first
	call DoesAIOutSpeedPlayer
	jr nc, .player_moves_first

.enemy_moves_first
; if AI moves first consider if player can 1HKO
; first if the AI has an intact focus sash
; or sturdy it can boost, unless player has priority move

; does player have priority move
	call PlayerHasPriorityMove
	jr c, .skip_sturdy_sash_check

	call DoesEnemyHaveIntactFocusSashOrSturdy
	jmp c, .boost

.skip_sturdy_sash_check
	call CanPlayerKO
	jr c, .decide_not_to_boost
	jmp .boost

.player_moves_first
; does the boost increase speed,
; these moves are treated differently
	ld a, [wAIBoostMove]
	cpmove DRAGON_DANCE
	jr z, .enemy_moves_first
	cpmove QUIVER_DANCE
	jr z, .enemy_moves_first
	cpmove FURY_DRIVE
	jr z, .enemy_moves_first

; if player moves first consider if they can 2HKO, or KO with a move that
; doesn't work twice in a row (Hyper Beam, Explosion)
	call CanPlayer2HKO
	jr c, .decide_not_to_boost
	call CanPlayerKO
	jmp nc, .boost

.decide_not_to_boost
; if player is asleep and we get more than one turn before they wake up,
; then boost
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr z, .keep_going

	call DoesAIOutSpeedPlayer
	jr nc, .playerFaster
	ld b, 1
	jr .check_sleep
.playerFaster
	ld b, 2

.check_sleep
; boost while the player sleeps for more than those turns
	ld a, [wBattleMonStatus]
	and SLP_MASK
	cp b
	jr z, .keep_going
	jr nc, .boost

.keep_going
; never boost into a hit that knocks it out
	call CanPlayerKO
	jr c, .dont_boost

; is the player behind a sub, if so don't boost, just attack
; unless we have baton pass, in which case boost up
	ld b, EFFECT_BATON_PASS
	call AIHasMoveEffect
	jr c, .skipSubCheck
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a	;check for substitute bit
	jr nz, .dont_boost

.skipSubCheck
; is the player setting up - if so we may want to boost to force them to stop and attack
; if the player already has +4 attack or special attack then they have already set up, just attack
; if the AI already has +2 attack or special attack then just attack
; if the players last move was a healing move 50% chance to set up if we can't already 2HKO from max HP
; otherwise if the players last move was non-damaging 50% chance to set up if we can't already 3HKO from current HP
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 4
	jr nc, .dont_boost
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 4
	jr nc, .dont_boost

	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .dont_boost
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .dont_boost

	ld a, [wLastPlayerMove]
	and a
	jr z, .dont_boost
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_HEAL
	jr z, .check_2HKO_at_max_HP
	cp EFFECT_WEATHER_HEAL
	jr z, .check_2HKO_at_max_HP
	cp EFFECT_SLACK_OFF
	jr z, .check_2HKO_at_max_HP

; the player's last move set it up: boost back
	ld a, [wBattleHasJustStarted]
	and a
	jr nz, .dont_boost

	push hl
	push de
	push bc
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	ld hl, BoostingMoveEffects
	call IsInByteArray
	pop bc
	pop de
	pop hl
	jr nc, .dont_boost

.check_2HKO
	call CanAI2HKO
	jr c, .dont_boost
	call Random
	cp 25 percent + 1
	jr c, .dont_boost
	jr .boost

.check_2HKO_at_max_HP
	call CanAI2HKOMaxHP
	jr c, .dont_boost
	call Random
	cp 25 percent + 1
	jr c, .dont_boost

.boost
	scf ; set carry flag
	ret

.dont_boost
	xor a ; clear carry flag
	ret

DoesEnemyHaveChoiceItem:
	push hl
	push de
	ld a, [wEnemyMonItem]
	ld [wNamedObjectIndex], a
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_CHOICE_BAND
	jr z, .yes
	cp HELD_CHOICE_SPECS
	jr z, .yes
	cp HELD_CHOICE_SCARF
	jr z, .yes
	pop de
	pop hl
	xor a
	ret

.yes
	pop de
	pop hl
	scf
	ret

DoesEnemyHaveIntactFocusSashOrSturdy:
; Is the AI at full HP
	call AICheckEnemyMaxHP
	jr nc, .no

; focus sash
	push hl
	push de
	ld a, [wEnemyMonItem]
	ld [wNamedObjectIndex], a
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_FOCUS_SASH
	pop de
	pop hl
	jr z, .yes

; sturdy
	ld a, [wEnemyMonSpecies]
	push bc
	push hl
	push de
	ld hl, SturdyPokemon_AI
	call IsInAbilityList
	pop de
	pop hl
	pop bc
	jr c, .yes

.no
	xor a ; clear carry flag
	ret

.yes
	scf
	ret

IsAIToxified:
	ld a, [wEnemyMonSpecies]
	call DoesPokemonHaveMagicGuard
	jr c, .no

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TOXIC, a
	jr nz, .yes

.no
	xor a ; clear carry flag
	ret

.yes
	scf
	ret

; return carry if the player has a move that can 1HKO the AI Pokemon from current HP
; used to decide if the AI should use setup moves
CanPlayerKO:
	ld de, wBattleMonMoves ; load player moves
	ld b, NUM_MOVES + 1
.loop_player_KO_moves
	dec b ; b is num moves on 1st pass
	jr z, .done ; if b is 0 return we are done
	ld a, [de] ; load the move
	and a
	jr z, .done ; return if no move
	inc de ; increment to next move
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr z, .loop_player_KO_moves ; skip moves with 0 power
	newfarcall AI_PlayerSlotUnusable
	jr c, .loop_player_KO_moves
	ld a, 0
	ldh [hBattleTurn], a
	push hl
	push de
	push bc
	call AIPlayerDamageCalc
	; highest roll: the AI respects any hit that could KO it
	; damage - HP: no borrow means damage >= HP, a KO
	ld a, [wEnemyMonHP + 1]
	ld c, a
	ld a, [wEnemyMonHP]
	ld b, a
	ld a, [wCurDamage + 1]
	cp c
	ld a, [wCurDamage]
	sbc b
	pop bc
	pop de
	pop hl
	jr c, .loop_player_KO_moves

; one hit is all it takes: Explosion counts, and Solar Beam does in sun or
; once charged
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_SOLARBEAM
	jr nz, .ko
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .ko
	ld a, [wPlayerSubStatus3]
	bit SUBSTATUS_CHARGED, a
	jr z, .loop_player_KO_moves
.ko
	scf
	ret

.done
	xor a ; clear carry flag
	ret

; return carry if the player has a move that can 2HKO the AI Pokemon from current HP
; used to decide if the AI should use setup moves
CanPlayer2HKO:
    ld de, wBattleMonMoves ; load player moves
	ld b, NUM_MOVES + 1
.loop_player_2HKO_moves
	dec b ; b is num moves on 1st pass
	jr z, .done ; if b is 0 return we are done
	ld a, [de] ; load the move
	and a
	jr z, .done ; return if no move
	inc de ; increment to next move
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr z, .loop_player_2HKO_moves ; skip moves with 0 power
	newfarcall AI_PlayerSlotUnusable
	jr c, .loop_player_2HKO_moves
	ld a, 0
	ldh [hBattleTurn], a
	push hl
	push de
	push bc
	call AIPlayerDamageCalc
; double current damage
	ld hl, wCurDamage + 1
	ld a, [hld]
	ld h, [hl]
	ld l, a
	add hl, hl
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
; damage - HP: no borrow means damage >= HP, a KO
	ld a, [wEnemyMonHP + 1]
	ld c, a
	ld a, [wEnemyMonHP]
	ld b, a
	ld a, [wCurDamage + 1]
	sub c
	ld a, [wCurDamage]
	sbc b
	pop bc
	pop de
	pop hl
	jr c, .loop_player_2HKO_moves

; skip moves that can't be used on consecutive turns
; exception for porygon-z which can use Hyper Beam consecutively
; and ursaluna that uses giga impact consecutively
	ld a, [wBattleMonSpecies]
	push hl
	ld hl, OverdrivePokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .set_flag

	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_EXPLOSION
	jr z, .loop_player_2HKO_moves
	cp EFFECT_HYPER_BEAM
	jr z, .loop_player_2HKO_moves
	cp EFFECT_SOLARBEAM
	jr z, .loop_player_2HKO_moves

.set_flag
	scf
	ret

.done
	xor a ; clear carry flag
	ret

; return carry if the player has a move that can 2HKO the AI Pokemon from Max HP
; used to decide if the AI should use recovery moves
CanPlayer2HKOMaxHP:
    ld de, wBattleMonMoves ; load player moves
	ld b, NUM_MOVES + 1
.loop_player_2HKO_max_HP_moves
	dec b ; b is num moves on 1st pass
	jr z, .done ; if b is 0 return we are done
	ld a, [de] ; load the move
	and a
	jr z, .done ; return if no move
	inc de ; increment to next move
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr z, .loop_player_2HKO_max_HP_moves ; skip moves with 0 power
	newfarcall AI_PlayerSlotUnusable
	jr c, .loop_player_2HKO_max_HP_moves
	ld a, 0
	ldh [hBattleTurn], a
	push hl
	push de
	push bc
	call AIPlayerDamageCalc
; double current damage
	ld hl, wCurDamage + 1
	ld a, [hld]
	ld h, [hl]
	ld l, a
	add hl, hl
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
; damage - HP: no borrow means damage >= HP, a KO
	ld a, [wEnemyMonMaxHP + 1]
	ld c, a
	ld a, [wEnemyMonMaxHP]
	ld b, a
	ld a, [wCurDamage + 1]
	sub c
	ld a, [wCurDamage]
	sbc b
	pop bc
	pop de
	pop hl
	jr c, .loop_player_2HKO_max_HP_moves

; skip moves that can't be used on consecutive turns - exception for Porygonz which can use Hyper Beam consecutively
	ld a, [wBattleMonSpecies]
	push hl
	ld hl, OverdrivePokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .set_flag

	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_EXPLOSION
	jr z, .loop_player_2HKO_max_HP_moves
	cp EFFECT_HYPER_BEAM
	jr z, .loop_player_2HKO_max_HP_moves
	cp EFFECT_SOLARBEAM
	jr z, .loop_player_2HKO_max_HP_moves

.set_flag
	scf
	ret

.done
	xor a ; clear carry flag
	ret

; return carry if the player has a move that can 3HKO the AI Pokemon from Max HP
; used to decide if the AI should use rest
CanPlayer3HKOMaxHP:
	ld de, wBattleMonMoves ; load player moves
	ld b, NUM_MOVES + 1
.loop_player_3HKO_max_HP_moves
	dec b ; b is num moves on 1st pass
	jr z, .done ; if b is 0 return we are done
	ld a, [de] ; load the move
	and a
	jr z, .done ; return if no move
	inc de ; increment to next move
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr z, .loop_player_3HKO_max_HP_moves ; skip moves with 0 power
	newfarcall AI_PlayerSlotUnusable
	jr c, .loop_player_3HKO_max_HP_moves
	ld a, 0
	ldh [hBattleTurn], a
	push hl
	push de
	push bc
	call AIPlayerDamageCalc
; triple current damage
	ld hl, wCurDamage + 1
	ld a, [hld]
	ld h, [hl]
	ld l, a
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
; damage - HP: no borrow means damage >= HP, a KO
	ld a, [wEnemyMonMaxHP + 1]
	ld c, a
	ld a, [wEnemyMonMaxHP]
	ld b, a
	ld a, [wCurDamage + 1]
	sub c
	ld a, [wCurDamage]
	sbc b
	pop bc
	pop de
	pop hl
	jr c, .loop_player_3HKO_max_HP_moves

; skip moves that can't be used on consecutive turns - exception for Porygonz which can use Hyper Beam consecutively
	ld a, [wBattleMonSpecies]
	push hl
	ld hl, OverdrivePokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .set_flag

	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_EXPLOSION
	jr z, .loop_player_3HKO_max_HP_moves
	cp EFFECT_HYPER_BEAM
	jr z, .loop_player_3HKO_max_HP_moves
	cp EFFECT_SOLARBEAM
	jr z, .loop_player_3HKO_max_HP_moves

.set_flag
	scf
	ret

.done
	xor a ; clear carry flag
	ret

; return carry if the AI has a move that can 1HKO the player Pokemon from current HP
CanAIKO:
	ld de, wEnemyMonMoves ; load player moves
	ld b, NUM_MOVES + 1
.loop_AI_KO_moves
	dec b ; b is num moves on 1st pass
	jr z, .done ; if b is 0 return we are done
	ld a, [de] ; load the move
	and a
	jr z, .done ; return if no move
	inc de ; increment to next move
	call AIGetEnemyMove
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .loop_AI_KO_moves ; skip moves with 0 power
	newfarcall AI_EnemySlotUnusable
	jr c, .loop_AI_KO_moves

	call CanAIMoveKO
	jr nc, .loop_AI_KO_moves

; Explosion (it faints too) and Solar Beam, Fly and Dig (they charge first)
; aren't a KO to play for; Hyper Beam is
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_EXPLOSION
	jr z, .loop_AI_KO_moves
	cp EFFECT_SOLARBEAM
	jr z, .loop_AI_KO_moves
	cp EFFECT_FLY
	jr z, .loop_AI_KO_moves
	scf
	ret

.done
	xor a ; clear carry flag
	ret

CanAIMoveKO:
; carry if the damaging move in wEnemyMoveStruct KOs the player's pokemon
; on its lowest roll: only count KOs that are guaranteed. A Focus Sash or
; Sturdy at full HP only falls to a second hit.
	push hl
	push de
	push bc
	call AIDamageCalc
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_MULTI_HIT
	jr z, .check_roll
	cp EFFECT_POISON_MULTI_HIT
	jr z, .check_roll
	cp EFFECT_DOUBLE_FLINCH_HIT
	jr z, .check_roll
	call DoesPlayerHaveIntactFocusSashOrSturdy
	ccf
	jr nc, .done
.check_roll
	farcall AI_MinRollKOsPlayer
.done
	jmp PopBCDEHL

; return carry if the AI has a move that can 2HKO the player Pokemon from current HP
CanAI2HKO:
	ld de, wEnemyMonMoves ; load AI moves
	ld b, NUM_MOVES + 1
.loop_moves
	dec b ; b is num moves on 1st pass
	jr z, .done ; if b is 0 return we are done
	ld a, [de] ; load the move
	and a
	jr z, .done ; return if no move
	inc de ; increment to next move
	call AIGetEnemyMove
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .loop_moves ; skip moves with 0 power
	newfarcall AI_EnemySlotUnusable
	jr c, .loop_moves

	push hl
	push de
	push bc
	call AIDamageCalc
; double current damage
	ld hl, wCurDamage + 1
	ld a, [hld]
	ld h, [hl]
	ld l, a
	add hl, hl
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
; lowest roll, as CanAIKO: only count KOs that are guaranteed
	farcall AI_MinRollKOsPlayer
	pop bc
	pop de
	pop hl
	jr nc, .loop_moves

; Super Fang only halves what's left
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_SUPER_FANG
	jr z, .loop_moves

; skip moves that can't be used on consecutive turns, except hyper beam
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, OverdrivePokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .set_flag

	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_EXPLOSION
	jr z, .loop_moves
	cp EFFECT_HYPER_BEAM
	jr z, .loop_moves
	cp EFFECT_SOLARBEAM
	jr z, .loop_moves
	cp EFFECT_FLY
	jr z, .loop_moves

.set_flag
	scf
	ret

.done
	xor a ; clear carry flag
	ret

; return carry if the AI has a move that can 2HKO the player Pokemon from Max HP
CanAI2HKOMaxHP:
	ld de, wEnemyMonMoves ; load AI moves
	ld b, NUM_MOVES + 1
.loop_moves
	dec b ; b is num moves on 1st pass
	jr z, .done ; if b is 0 return we are done
	ld a, [de] ; load the move
	and a
	jr z, .done ; return if no move
	inc de ; increment to next move
	call AIGetEnemyMove
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .loop_moves ; skip moves with 0 power
	newfarcall AI_EnemySlotUnusable
	jr c, .loop_moves

	push hl
	push de
	push bc
	call AIDamageCalc
; double current damage
	ld hl, wCurDamage + 1
	ld a, [hld]
	ld h, [hl]
	ld l, a
	add hl, hl
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
; lowest roll, as CanAI2HKO
	farcall AI_MinRollKOsPlayerMaxHP
	pop bc
	pop de
	pop hl
	jr nc, .loop_moves

; Super Fang only halves what's left
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_SUPER_FANG
	jr z, .loop_moves

; skip moves that can't be used on consecutive turns, except hyper beam
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, OverdrivePokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .set_flag

	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_EXPLOSION
	jr z, .loop_moves
	cp EFFECT_HYPER_BEAM
	jr z, .loop_moves
	cp EFFECT_SOLARBEAM
	jr z, .loop_moves
	cp EFFECT_FLY
	jr z, .loop_moves

.set_flag
	scf
	ret

.done
	xor a ; clear carry flag
	ret

DoesPlayerHaveIntactFocusSashOrSturdy:
; Is the AI at full HP
	call AICheckPlayerMaxHP
	jr nc, .no

; focus sash
	push hl
	push de
	ld a, [wBattleMonItem]
	ld [wNamedObjectIndex], a
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_FOCUS_SASH
	pop de
	pop hl
	jr z, .yes

; sturdy
	ld a, [wBattleMonSpecies]
	push bc
	push hl
	push de
	ld hl, SturdyPokemon_AI
	call IsInAbilityList
	pop de
	pop hl
	pop bc
	jr c, .yes

.no
	xor a ; clear carry flag
	ret

.yes
	scf
	ret

; return carry if enemy base Attack is higher than base Special Attack
; return z if the base offenses are tied
IsEnemyPhysicalOrSpecial:
	push bc
	ld a, [wEnemyMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld a, [wBaseAttack]
	ld b, a
	ld a, [wBaseSpecialAttack]
	cp b
	pop bc
	jr c, .yes
	jr z, .tie
	ld a, 1
	and a
	ret

.tie
	xor a
	ret

.yes
	scf
	ret

; return carry if players Attack is higher than Special Attack
IsPlayerPhysicalOrSpecial:
	; compare high bytes
	push bc
	ld a, [wBattleMonAttack]
	ld b, a
	ld a, [wBattleMonSpclAtk]
	cp b
	pop bc
	jr c, .yes ; attack high byte is bigger
	jr nz, .no ; spclAtk high byte is bigger

	; here both high bytes are the same so check low byte
	push bc
	ld a, [wBattleMonAttack + 1]
	ld b, a
	ld a, [wBattleMonSpclAtk + 1]
	cp b
	pop bc
	jr c, .yes ; attack bigger than special attack

.no
	xor a
	ret

.yes
	scf
	ret

IsAttackMaxed:
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 6
	jr z, .yes

	ld a, [wEnemyMonAttack + 1]
	sub LOW(MAX_STAT_VALUE)
	jr nz, .no
	ld a, [wEnemyMonAttack]
	sbc HIGH(MAX_STAT_VALUE)
	jr z, .yes

.no
	xor a
	ret

.yes
	scf
	ret

IsDefenseMaxed:
	ld a, [wEnemyDefLevel]
	cp BASE_STAT_LEVEL + 6
	jr z, .yes

	ld a, [wEnemyMonDefense + 1]
	sub LOW(MAX_STAT_VALUE)
	jr nz, .no
	ld a, [wEnemyMonDefense]
	sbc HIGH(MAX_STAT_VALUE)
	jr z, .yes

.no
	xor a
	ret

.yes
	scf
	ret

IsSpecialAttackMaxed:
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 6
	jr z, .yes

	ld a, [wEnemyMonSpclAtk + 1]
	sub LOW(MAX_STAT_VALUE)
	jr nz, .no
	ld a, [wEnemyMonSpclAtk]
	sbc HIGH(MAX_STAT_VALUE)
	jr z, .yes

.no
	xor a
	ret

.yes
	scf
	ret

IsSpecialDefenseMaxed:
	ld a, [wEnemySDefLevel]
	cp BASE_STAT_LEVEL + 6
	jr z, .yes

	ld a, [wEnemyMonSpclDef + 1]
	sub LOW(MAX_STAT_VALUE)
	jr nz, .no
	ld a, [wEnemyMonSpclDef]
	sbc HIGH(MAX_STAT_VALUE)
	jr z, .yes

.no
	xor a
	ret

.yes
	scf
	ret

DoesPokemonHaveUberImmunity:
; (Ultimate: Roar, Whirlwind and Haze don't work on it)
	call IsUltimateSpecies
	ret c
	push hl
	push de
	push bc
	ld hl, UberImmunePokemon_AI
	call IsInByteArray
	pop bc
	pop de
	pop hl
	jr c, .yes
	xor a
	ret

.yes
	scf
	ret

DoesPokemonHaveMagicGuard:
	push hl
	push de
	push bc
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	pop bc
	pop de
	pop hl
	jr c, .yes
	xor a
	ret

.yes
	scf
	ret

DoesPokemonHaveResilience:
	push hl
	push de
	push bc
	ld hl, ResiliencePokemon_AI
	call IsInAbilityList
	pop bc
	pop de
	pop hl
	jr c, .yes
	xor a
	ret

.yes
	scf
	ret

IsAISetup:
; don't switch if enemy mon is already set up: +2 Attack, Sp. Atk, Speed or
; evasion would all be lost
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .yes
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .yes
	ld a, [wEnemySpdLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .yes
	ld a, [wEnemyEvaLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .yes
	xor a
	ret

.yes
	scf
	ret

AI_90_10:
	call Random
	cp 10 percent
	ret

AIDismissMove:
	ld a, [hl]
	add 10
	ld [hl], a
	ret

AIGetMoveAttributes:
; Load attributes of move a into enemy move struct.

	push hl
	push de
	push bc
	ld de, wEnemyMoveStruct
	call AILoadMoveStruct

	pop bc
	pop de
	pop hl
	ret

AI_EnemyHasSureShock:
; Return carry if the enemy's species is in SureShockPokemon.
	ld hl, SureShockPokemon
	ld d, BANK(SureShockPokemon)
	jr AI_IsEnemyInFarList

AI_EnemyHasKindle:
; Return carry if the enemy's species is in KindlePokemon.
	ld hl, KindlePokemon
	ld d, BANK(KindlePokemon)
	; fallthrough

AI_IsEnemyInFarList:
; hl = species list in bank d, ending in -1. Return carry if the enemy's
; species is in it. Clobbers de and hl.
	ld a, [wEnemyMonSpecies]
	call IsSpeciesSuppressed ; (Neutralizing Gas)
	jmp nc, IsInFarSpeciesList

.no
	and a
	ret
