DetermineMoveOrder:
	ld a, [wLinkMode]
	and a
	jr z, .use_move
	ld a, [wBattleAction]
	cp BATTLEACTION_STRUGGLE
	jr z, .use_move
	cp BATTLEACTION_SKIPTURN
	jr z, .use_move
	sub BATTLEACTION_SWITCH1
	jr c, .use_move
	ld a, [wBattlePlayerAction]
	cp BATTLEPLAYERACTION_SWITCH
	jr nz, .switch
	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr z, .player_2

	farcall Core_50_Percent
	jmp c, .player_first
	jmp .enemy_first

.player_2
	farcall Core_50_Percent
	jmp c, .enemy_first
	jmp .player_first

.switch
	callfar AI_Switch
	call SetEnemyTurn
	farcall SpikesDamage
	jmp .enemy_first

.use_move
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	jmp nz, .player_first
	farcall CompareMovePriority
	jr z, .equal_priority
	jmp c, .player_first ; player goes first
	jmp .enemy_first

.equal_priority
	call SetPlayerTurn
	farcall _GetUserItem
	push bc
	farcall _GetOpponentItem
	pop de
	ld a, d
	cp HELD_QUICK_CLAW
	jr nz, .player_no_quick_claw
	ld a, b
	cp HELD_QUICK_CLAW
	jr z, .both_have_quick_claw
	call BattleRandom
	cp e
	jr nc, .trick_room_check
	jmp .player_first_due_to_quick_claw

.player_no_quick_claw
	ld a, b
	cp HELD_QUICK_CLAW
	jr nz, .trick_room_check
	call BattleRandom
	cp c
	jr nc, .trick_room_check
	jmp .enemy_first_due_to_quick_claw

.both_have_quick_claw
	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr z, .player_2b
	call BattleRandom
	cp c
	jmp c, .enemy_first_due_to_quick_claw
	call BattleRandom
	cp e
	jmp c, .player_first_due_to_quick_claw
	jr .trick_room_check

.player_2b
	call BattleRandom
	cp e
	jmp c, .player_first_due_to_quick_claw
	call BattleRandom
	cp c
	jmp c, .enemy_first_due_to_quick_claw

	; Trick Room
	; The slower Pokemon attacks first
.trick_room_check
	ld a, [wBattleType]
	cp BATTLETYPE_TRICK_ROOM
	jr z, .trick_room_active
	ld a, [wTrickRoomCount]
	and a
	jr z, .speed_check

.trick_room_active

	; if Trick Room is active (from move or battle type)
	; reverse the turn order
	ld de, wBattleMonSpeed
	ld hl, wEnemyMonSpeed
	ld c, 2
	call CompareBytes
	jmp z, .speed_tie
	jmp nc, .enemy_first
	jmp .player_first

.speed_check
	; check player Pokémon
	ld a, [wBattleMonSpecies]
	ld hl, QuickDrawPokemon
	call IsInAbilityList
	jr nc, .quick_draw_mon_not_in_list

	; check enemy Pokémon
	ld a, [wEnemyMonSpecies]
	ld hl, QuickDrawPokemon
	call IsInAbilityList
	jmp c, .continue

	; if we reach here
	; both player and foe are Quick Draw Pokemon

.quick_draw_mon_not_in_list
	; check if player is using a Quick Draw Pokemon
	ld a, [wBattleMonSpecies]
	ld hl, QuickDrawPokemon
	call IsInSpeciesList
	jmp c, .SimulatePlayerQuickDrawDoubleSpeed

	; check if foe is using a Quick Draw Pokemon
	ld a, [wEnemyMonSpecies]
	ld hl, QuickDrawPokemon
	call IsInSpeciesList
	jmp c, .SimulateEnemyQuickDrawDoubleSpeed

; Weather speed boosting abilities
; ===========================
; === Ability: Swift Swim ===
; ===========================
    ld a, [wBattleWeather]
    cp WEATHER_RAIN
    jr nz, .check_sun

    ld a, [wEnemyMonSpecies]
	ld hl, SwiftSwimPokemon
	call IsInAbilityList
	jr c, .check_other_player_rain

    ld a, [wBattleMonSpecies]
	ld hl, SwiftSwimPokemon
	call IsInAbilityList
	jmp c, .SimulatePlayerDoubleSpeed

.check_sun
; ============================
; === Ability: Chlorophyll ===
; ============================
    ld a, [wBattleWeather]
    cp WEATHER_SUN
    jr nz, .check_sand

    ld a, [wEnemyMonSpecies]
	ld hl, ChlorophyllPokemon
	call IsInAbilityList
	jr c, .check_other_player_sun

    ld a, [wBattleMonSpecies]
	ld hl, ChlorophyllPokemon
	call IsInAbilityList
	jmp c, .SimulatePlayerDoubleSpeed

.check_sand
; ==========================
; === Ability: Sand Rush ===
; ==========================
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	jr nz, .check_snow

	ld a, [wEnemyMonSpecies]
	ld hl, SandRushPokemon
	call IsInAbilityList
	jr c, .check_other_player_sand

	ld a, [wBattleMonSpecies]
	ld hl, SandRushPokemon
	call IsInAbilityList
	jmp c, .SimulatePlayerDoubleSpeed

.check_snow
; ===========================
; === Ability: Slush Rush ===
; ===========================
	ld a, [wBattleWeather]
	cp WEATHER_SNOW
	jmp nz, .continue

	ld a, [wEnemyMonSpecies]
	ld hl, SlushRushPokemon
	call IsInAbilityList
	jr c, .check_other_player_snow

	ld a, [wBattleMonSpecies]
	ld hl, SlushRushPokemon
	call IsInAbilityList
	jmp c, .SimulatePlayerDoubleSpeed
	jmp .continue

; --------------------------------------------------------
; continuing weather speed boosting abilities 

.check_other_player_rain
    ld a, [wBattleMonSpecies]
	ld hl, SwiftSwimPokemon
	call IsInAbilityList
	jr c, .continue
    jr .SimulateEnemyDoubleSpeed

.check_other_player_sun
    ld a, [wBattleMonSpecies]
	ld hl, ChlorophyllPokemon
	call IsInAbilityList
	jr c, .continue
    jr .SimulateEnemyDoubleSpeed

.check_other_player_sand
	ld a, [wBattleMonSpecies]
	ld hl, SandRushPokemon
	call IsInAbilityList
	jr c, .continue
	jr .SimulateEnemyDoubleSpeed

.check_other_player_snow
	ld a, [wBattleMonSpecies]
	ld hl, SlushRushPokemon
	call IsInAbilityList
	jr c, .continue
	jr .SimulateEnemyDoubleSpeed

; --------------------------------------------------------

; enemy moves first unless enemy is paralysed
; or enemy is >+2 speed
; in which case compare speed as normal

.SimulateEnemyQuickDrawDoubleSpeed
	call .EnemySpeedCanDouble
	jr nc, .continue
	call BattleRandom
	cp 33 percent + 1
	jr nc, .continue ; it goes first 1/3 of the time

	lb bc, BANK(QuickDrawAbilityText), ABILITY_POPUP_ENEMY
	ld de, QuickDrawAbilityText
	farcall ShowAbilityPopup
	jr c, .continue ; suppressed by Neutralizing Gas

	ld hl, BattleText_QuickDraw
	call StdBattleTextbox
	jr .enemy_first

.SimulateEnemyDoubleSpeed
	call .EnemySpeedCanDouble
	jr c, .enemy_first
	jr .continue

; player moves first unless player is paralysed
; or enemy is >+2 speed
; in which case compare speed as normal

.SimulatePlayerQuickDrawDoubleSpeed
	call .PlayerSpeedCanDouble
	jr nc, .continue
	call BattleRandom
	cp 33 percent + 1
	jr nc, .continue ; it goes first 1/3 of the time

	lb bc, BANK(QuickDrawAbilityText), ABILITY_POPUP_PLAYER
	ld de, QuickDrawAbilityText
	farcall ShowAbilityPopup
	jr c, .continue ; suppressed by Neutralizing Gas

	ld hl, BattleText_QuickDraw
	call StdBattleTextbox
	jr .player_first

.SimulatePlayerDoubleSpeed
	call .PlayerSpeedCanDouble
	jr c, .player_first

.continue
	ld de, wBattleMonSpeed
	ld hl, wEnemyMonSpeed
	ld c, 2
	call CompareBytes
	jr z, .speed_tie
	jr nc, .player_first
	jr .enemy_first

.speed_tie
	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr z, .player_2c
	farcall Core_50_Percent
	jr c, .player_first
	jr .enemy_first

.player_2c
	farcall Core_50_Percent
	jr c, .enemy_first
.player_first
	scf
	ret

.enemy_first
	and a
	ret

.EnemySpeedCanDouble
; Carry if the enemy's mon moves first with its Speed doubled: not paralysed, the foe
; isn't at +2 Speed or more, and its own Speed isn't at -2 or less.
	ld a, [wEnemyMonStatus]
	and 1 << PAR
	ret nz ; (no carry)
	ld a, [wPlayerSpdLevel]
	cp BASE_STAT_LEVEL + 2
	ret nc
	ld a, [wEnemySpdLevel]
	cp BASE_STAT_LEVEL - 1
	ccf
	ret

.PlayerSpeedCanDouble
; Carry if the player's mon moves first with its Speed doubled: not paralysed, the foe
; isn't at +2 Speed or more, and its own Speed isn't at -2 or less.
	ld a, [wBattleMonStatus]
	and 1 << PAR
	ret nz ; (no carry)
	ld a, [wEnemySpdLevel]
	cp BASE_STAT_LEVEL + 2
	ret nc
	ld a, [wPlayerSpdLevel]
	cp BASE_STAT_LEVEL - 1
	ccf
	ret

.player_first_due_to_quick_claw
	farcall SwitchCoreItemRecoveryAnim
	ld hl, BattleText_QuickClaw
	call StdBattleTextbox
	scf
	ret

.enemy_first_due_to_quick_claw
	call SetEnemyTurn
	farcall SwitchCoreItemRecoveryAnim
	ld hl, BattleText_QuickClaw
	call StdBattleTextbox
	and a
	ret

INCLUDE "data/abilities/speed_abilities/quick_draw_mons.asm"

QuickDrawAbilityText: db "Quick Draw@"

SwiftSwimPokemon:
INCLUDE "data/abilities/weather_abilities/swift_swim_mons.asm"
ChlorophyllPokemon:
INCLUDE "data/abilities/weather_abilities/chlorophyll_mons.asm"
SandRushPokemon:
INCLUDE "data/abilities/weather_abilities/sand_rush_mons.asm"
SlushRushPokemon:
INCLUDE "data/abilities/weather_abilities/slush_rush_mons.asm"
