MoveInfoBox:
; Draw the move info box and set up its type and category icon sprites,
; then put the box on screen in one go. The ordinary V-Blank doesn't send
; the sprites meanwhile: the copy's own V-Blank does, so the box and its
; icons appear in the same frame.
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	call .draw
	pop af
	ldh [hOAMUpdate], a
	ret

.draw
	call _MoveInfoBox
	ld a, [wPlayerDisableCount]
	and a
	jr z, .not_disabled
	swap a
	and $f
	ld b, a
	ld a, [wMenuCursorY]
	cp b
	jmp z, ApplyTilemap ; "Disabled!": no icons

.not_disabled
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	ld b, a
	farcall BattleMoveIcons_Draw
	jmp ApplyTilemap

_MoveInfoBox:
	xor a
	ldh [hBGMapMode], a

	; Battle Info on: one row taller, the top row shows the damage preview
	ld a, [wTextboxFlags]
	bit DAMAGE_INFO_F, a
	hlcoord 0, 8 ; upper left corner of the textbox
	lb bc, 3, 9
	jr z, .got_box
	hlcoord 0, 7
	inc b
.got_box
	call Textbox
	farcall SetBattleMoveBoxPal ; keeps the Battle Tint off the box

.contents ; (PrepareThinkingMoveList: no box, nothing sent to the screen)
	ld a, [wPlayerDisableCount]
	and a
	jr z, .not_disabled

	swap a
	and $f
	ld b, a
	ld a, [wMenuCursorY]
	cp b
	jr nz, .not_disabled

	farcall BattleMoveIcons_Hide
	hlcoord 1, 10
	ld de, .Disabled
	jmp PlaceString

.not_disabled
	ld hl, wMenuCursorY
	dec [hl]
	call SetPlayerTurn
	ld hl, wBattleMonMoves
	ld a, [wMenuCursorY]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld [wCurPlayerMove], a

	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	ld a, WILDMON
	ld [wMonType], a
	callfar GetMaxPPOfMove

	ld hl, wMenuCursorY
	ld c, [hl]
	inc [hl]
	ld b, 0
	ld hl, wBattleMonPP
	add hl, bc
	ld a, [hl]
	and PP_MASK
	ld [wStringBuffer1], a
	call PrintPP

	farcall UpdateMoveData
	ld a, [wTextboxFlags]
	bit DAMAGE_INFO_F, a
	jr z, .no_damage_preview
	farcall PrintMoveDamagePreview
.no_damage_preview

; print "PP:"
	ld de, .pp_string ; "PP"
	hlcoord 2, 11
	call PlaceString

; display type effectiveness in battle menu
	; check if move has no power
	; or not a special move like counter, mirror coat or seismic toss
	; and bail
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	cp 2
	jr c, .skip_type_effectiveness

	call SetPlayerTurn
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_HIDDEN_POWER
	jr nz, .check_effectiveness
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	and ~TYPE_MASK
	ld b, a
	ld a, [wBattleMonHiddenPowerType]
	or b
	ld [wPlayerMoveStruct + MOVE_TYPE], a
.check_effectiveness
	; the foe's ability blocks this type (Levitate, Waterproof, Flame Ward,
	; Grounded, Immunity): show x0
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsEnemyImmuneByAbility
	jr c, .immune
	farcall BattleCheckTypeMatchup
	ld a, [wTypeMatchup]
	and a
	jr z, .immune ; 0 damage

	cp EFFECTIVE / 2
	jr c, .very_ineffective ; 1/4x damage

	cp EFFECTIVE
	jr c, .not_very_effective ; 1/2x damage
	jr z, .neutral

	cp EFFECTIVE * 2 + 1
	jr nc, .quad_effective ; 4x damage
	ld de, .double_damage ; 2x damage
	jr .print_effectiveness

.not_very_effective
	ld de, .half_damage
	jr .print_effectiveness

.very_ineffective
	ld de, .quarter_damage
	jr .print_effectiveness

.neutral
	ld de, .neutral_damage
	jr .print_effectiveness

.immune
	ld de, .zero_damage
	jr .print_effectiveness

.quad_effective
	ld de, .quadruple_damage
	; fallthrough

.print_effectiveness
	hlcoord 8, 9
	call PlaceString

.skip_type_effectiveness
; print move BP (Base Power)
	ld de, .power_string ; "p/"
	hlcoord 4, 10
	call PlaceString

	hlcoord 1, 10
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_LEVEL_DAMAGE
	jr z, .has_variable_power
	cp EFFECT_MIRROR_COAT
	jr z, .has_variable_power
	cp EFFECT_COUNTER
	jr z, .has_variable_power

	ld a, [wPlayerMoveStruct + MOVE_POWER]
	cp 2
	jr c, .nopower
	; MOVE_POWER is 2 or higher

	; code for moves with power 2+
	jr .haspower

.has_variable_power:
	ld de, .place_var_string
	call PlaceString
	jr .place_accuracy

.nopower:
	ld de, .nopower_string
	call PlaceString
	jr .place_accuracy

.haspower:
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, 1, 3 ; number of bytes this number is in, in 'b', number of possible digits in 'c'
	call PrintNum

; print move's accuracy
.place_accuracy
	ld a, [wEnemyMonStatus]
	and SLP_MASK
	jr nz, .perfect_accuracy
	farcall NoGuardCheck
	jr c, .perfect_accuracy
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	ld b, a
	farcall BattleHasSureHitAbility
	jr c, .perfect_accuracy
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_THUNDER
	jr z, .rainsunaccuracy
	cp EFFECT_HURRICANE
	jr nz, .check_perfect_accuracy
.rainsunaccuracy
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	jr z, .perfect_accuracy
	cp WEATHER_SUN
	jr z, .sun_accuracy
.check_perfect_accuracy
	ld a, [wCurSpecies]
	newfarcall MoveData_GetEffect

	ld hl, PerfectAccuracyEffects
	call IsInByteArray
	jr nc, .imperfect

.perfect_accuracy
	ld de, .nopower_string
	ld bc, 3
	hlcoord 6, 10
	jmp PlaceString

.imperfect
	ld a, [wCurSpecies]
	newfarcall MoveData_GetAccuracy

	call ConvertPercentages
	jr .print_accuracy

.sun_accuracy
	ld a, 50
.print_accuracy
	ld [wBuffer1], a
	ld de, wBuffer1
	lb bc, 1, 3
	hlcoord 6, 10
	call PrintNum
	ld [hl], "<%>" ; displays percent symbol
	hlcoord 9, 9
	ret

.nopower_string: db "---@"
.place_var_string: db " var@"
.power_string: db "p/@"
.pp_string: db "<PP><PP>:@"
.zero_damage: db "×0@"
.half_damage: db "×<half>@"
.quarter_damage: db "×<quarter>@"
.neutral_damage: db "×1@"
.double_damage: db "×2@"
.quadruple_damage: db "×4@"
.Disabled: db "Disabled!@"

PrintPP:
	hlcoord 5, 11
	push hl
	ld de, wStringBuffer1
	lb bc, 1, 2
	call PrintNum
	pop hl
	inc hl
	inc hl
	ld [hl], "/"
	inc hl
	ld de, wNamedObjectIndex
	lb bc, 1, 2
	jmp PrintNum

HandlePerishSong:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .EnemyFirst
	call SetPlayerTurn
	call .do_it
	call SetEnemyTurn
	jr .do_it

.EnemyFirst:
	call SetEnemyTurn
	call .do_it
	call SetPlayerTurn

.do_it
	ld hl, wPlayerPerishCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_count
	ld hl, wEnemyPerishCount

.got_count
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVar
	bit SUBSTATUS_PERISH, a
	ret z
	dec [hl]
	ld a, [hl]
	ld [wTextDecimalByte], a
	push af
	ld hl, PerishCountText
	call StdBattleTextbox
	pop af
	ret nz
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_PERISH, [hl]
	ldh a, [hBattleTurn]
	and a
	jr nz, .kill_enemy
	ld hl, wBattleMonHP
	xor a
	ld [hli], a
	ld [hl], a
	ld hl, wPartyMon1HP
	ld a, [wCurBattleMon]
	call GetPartyLocation
	xor a
	ld [hli], a
	ld [hl], a
	ret

.kill_enemy
	ld hl, wEnemyMonHP
	xor a
	ld [hli], a
	ld [hl], a
	ld a, [wBattleMode]
	dec a
	ret z
	ld hl, wOTPartyMon1HP
	ld a, [wCurOTMon]
	call GetPartyLocation
	xor a
	ld [hli], a
	ld [hl], a
	ret

HandleWrap:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .EnemyFirst
	call SetPlayerTurn
	call .do_it
	call SetEnemyTurn
	jr .do_it

.EnemyFirst:
	call SetEnemyTurn
	call .do_it
	call SetPlayerTurn

.do_it
	ld hl, wPlayerWrapCount
	ld de, wPlayerTrappingMove
	ldh a, [hBattleTurn]
	and a
	jr z, .got_addrs
	ld hl, wEnemyWrapCount
	ld de, wEnemyTrappingMove

.got_addrs
	ld a, [hl]
	and a
	ret z

	ld a, [de]
	ld [wNamedObjectIndex], a
	push hl
	call GetMoveIndexFromID ; the animation is the move's 16-bit index
	ld a, l
	ld [wFXAnimID], a
	ld a, h
	ld [wFXAnimID + 1], a
	pop hl
	call GetMoveName
	dec [hl]
	jr z, .release_from_bounds

	; Magic Guard: still trapped, but not hurt
	call GetCurrentMon
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	ret c

	; behind a Substitute: still counting down, but not hurt
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz

	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jr nz, .skip_anim

	farcall SwitchTurnCore
	xor a
	ld [wNumHits], a
	predef PlayBattleAnim
	farcall SwitchTurnCore

.skip_anim
	farcall GetEighthMaxHP
	farcall SubtractHPFromUser
	ld hl, BattleText_UsersHurtByStringBuffer1
	jr .print_text

.release_from_bounds
	ld hl, BattleText_UserWasReleasedFromStringBuffer1
.print_text
	jmp StdBattleTextbox

HandleWeather:
	ld a, [wBattleWeather]
	cp WEATHER_NONE
	ret z

	ld hl, wWeatherCount
	ld a, [hl]
	inc a ; WEATHER_PERMANENT: ability weather never counts down
	jr z, .continues
	dec [hl]
	jr nz, .continues

; ended
	ld a, [wOptions4]
	bit WEATHER_TEXT, a
	jr nz, .skip_weather_end_text

	ld hl, .WeatherEndedMessages
	call .PrintWeatherMessage

.skip_weather_end_text
	xor a
	ld [wBattleWeather], a
	farjp RefreshBattleTint

.continues
	ld a, [wOptions4]
	bit WEATHER_TEXT, a
	jr nz, .skip_weather_text

	ld hl, .WeatherMessages
	call .PrintWeatherMessage

.skip_weather_text
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	ret nz ; (snow does no damage: it only raises Ice types' Defense)

	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .enemy_first

; player first
	call SetPlayerTurn
	call .SandstormDamage
	call SetEnemyTurn
	jr .SandstormDamage

.enemy_first
	call SetEnemyTurn
	call .SandstormDamage
	call SetPlayerTurn

.SandstormDamage:
; magic guard pokemon take no residual damage
	call GetCurrentMon
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	ret c
	; nor do Overcoat pokemon
	newfarcall UserHasOvercoat
	ret c

	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	bit SUBSTATUS_UNDERGROUND, a
	ret nz

	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyMonType1
.ok
	ld a, [hli]
	cp ROCK
	ret z
	cp GROUND
	ret z
	cp STEEL
	ret z

	ld a, [hl]
	cp ROCK
	ret z
	cp GROUND
	ret z
	cp STEEL
	ret z

	; nor do Ultimate pokemon (silently: no popup every turn)
	call GetCurrentMon
	call IsUltimateSpecies
	ret c

	farcall GetSixteenthMaxHP
	farcall SubtractHPFromUser

	ld hl, SandstormHitsText
	jmp StdBattleTextbox

.PrintWeatherMessage:
	ld a, [wBattleWeather]
	dec a
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp StdBattleTextbox

.WeatherMessages:
; entries correspond to WEATHER_* constants
	dw BattleText_RainContinuesToFall
	dw BattleText_TheSunlightContinuesToShine
	dw BattleText_TheSandstormRages
	dw BattleText_SnowContinuesToFall

.WeatherEndedMessages:
; entries correspond to WEATHER_* constants
	dw BattleText_TheRainStopped
	dw BattleText_TheSunlightFaded
	dw BattleText_TheSandstormSubsided
	dw BattleText_TheSnowStopped
