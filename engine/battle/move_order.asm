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
	jr nc, .quick_draw_check
	jmp .player_first_due_to_quick_claw

.player_no_quick_claw
	ld a, b
	cp HELD_QUICK_CLAW
	jr nz, .quick_draw_check
	call BattleRandom
	cp c
	jr nc, .quick_draw_check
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
	jr .quick_draw_check

.player_2b
	call BattleRandom
	cp e
	jmp c, .player_first_due_to_quick_claw
	call BattleRandom
	cp c
	jmp c, .enemy_first_due_to_quick_claw

.quick_draw_check
	; Quick Draw first: like Quick Claw, it works in Trick Room too (N15)
	; check player Pokémon
	ld a, [wBattleMonSpecies]
	ld hl, QuickDrawPokemon
	call IsInAbilityList
	jr nc, .quick_draw_mon_not_in_list

	; check enemy Pokémon
	ld a, [wEnemyMonSpecies]
	ld hl, QuickDrawPokemon
	call IsInAbilityList
	jr c, .continue

	; if we reach here
	; both player and foe are Quick Draw Pokemon

.quick_draw_mon_not_in_list
	; check if player is using a Quick Draw Pokemon
	ld a, [wBattleMonSpecies]
	ld hl, QuickDrawPokemon
	call IsInSpeciesList
	jr c, .SimulatePlayerQuickDrawDoubleSpeed

	; check if foe is using a Quick Draw Pokemon
	ld a, [wEnemyMonSpecies]
	ld hl, QuickDrawPokemon
	call IsInSpeciesList
	jr c, .SimulateEnemyQuickDrawDoubleSpeed

	jr .continue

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

.continue
	; Trick Room
	; The slower Pokemon attacks first
	ld a, [wTrickRoomCount]
	and a
	jr z, .speed_check

	; if Trick Room is active (from move or battle type: InitBattleTypeTrickRoom)
	; reverse the turn order
	call .CompareSpeeds
	jr z, .speed_tie
	jr nc, .enemy_first
	jr .player_first

.speed_check
	call .CompareSpeeds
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

.CompareSpeeds:
; The player's Speed against the enemy's: carry if it's lower, z on a tie.
	call GetBattleSpeeds
	ld a, d
	cp h
	ret nz
	ld a, e
	cp l
	ret

.EnemySpeedCanDouble
; (Quick Draw) Carry if the enemy's mon would move first with its Speed doubled: not
; paralysed, the foe isn't at +2 Speed or more, and its own Speed isn't at -2 or less.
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
; (Quick Draw) Carry if the player's mon would move first with its Speed doubled: not
; paralysed, the foe isn't at +2 Speed or more, and its own Speed isn't at -2 or less.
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

; === Abilities: Swift Swim, Chlorophyll, Sand Rush, Slush Rush ===
; They double their mon's Speed in rain, sun, a sandstorm or snow. The turn order,
; the AI and the battle Info tab all count it through these two routines; the Speed
; in the battle struct stays as it is.

GetBattleSpeeds::
; de = the player's Speed, hl = the enemy's, doubled by a weather speed ability.
; Preserves bc.
	ld hl, wBattleMonSpeed
	ld a, [wBattleMonSpecies]
	call .Speed
	push hl
	ld hl, wEnemyMonSpeed
	ld a, [wEnemyMonSpecies]
	call .Speed
	pop de
	ret

.Speed:
	call HasWeatherSpeed
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ret nc
	add hl, hl
	ret

HasWeatherSpeed::
; Carry if species a has a weather speed ability that this weather turns on (not
; under Neutralizing Gas). Preserves a, bc, de, hl.
	push hl
	push af
	ld a, [wBattleWeather]
	ld hl, SwiftSwimPokemon
	cp WEATHER_RAIN
	jr z, .weather_found
	ld hl, ChlorophyllPokemon
	cp WEATHER_SUN
	jr z, .weather_found
	ld hl, SandRushPokemon
	cp WEATHER_SANDSTORM
	jr z, .weather_found
	ld hl, SlushRushPokemon
	cp WEATHER_SNOW
	jr z, .weather_found
	pop af
	pop hl
	and a
	ret
.weather_found
	pop af
	call IsInAbilityList
	pop hl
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
