FarTurnEndEffects:
	call HandleMysteryberry
	call HandleStatBoostingHeldItems
	call HandleWeatherItem
	farcall SnowCloakCheck ; (snow from the field, a shard, or a mon that lost its Neutralizing Gas foe)
	call HandleSafeguard
	call HandleMist
	call HandleScreens
	call HandleFlameOrb
	call HandleToxicOrb
	call HandleTrickRoom
	; fallthrough

HandleEncore:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .player_1
	call .do_player
	jr .do_enemy

.player_1
	call .do_enemy
.do_player
	ld hl, wPlayerSubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	ret z
	ld hl, wPlayerEncoreCount
	ld a, [hl]
	inc a
	jr z, .player_pp ; a Choice lock (255) doesn't count down
	dec [hl]
	jr z, .end_player_encore
.player_pp
	ld hl, wBattleMonPP
	ld a, [wCurMoveNum]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	and PP_MASK
	ret nz
	; out of PP: a Choice lock ends without the Encore text
	ld a, [wPlayerEncoreCount]
	inc a
	jr nz, .end_player_encore
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_ENCORED, [hl]
	ret

.end_player_encore
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_ENCORED, [hl]
	call SetEnemyTurn
	ld hl, BattleText_TargetsEncoreEnded
	jmp StdBattleTextbox

.do_enemy
	ld hl, wEnemySubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	ret z
	ld hl, wEnemyEncoreCount
	ld a, [hl]
	inc a
	jr z, .enemy_pp ; a Choice lock (255) doesn't count down
	dec [hl]
	jr z, .end_enemy_encore
.enemy_pp
	ld hl, wEnemyMonPP
	ld a, [wCurEnemyMoveNum]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	and PP_MASK
	ret nz
	; out of PP: a Choice lock ends without the Encore text
	ld a, [wEnemyEncoreCount]
	inc a
	jr nz, .end_enemy_encore
	ld hl, wEnemySubStatus5
	res SUBSTATUS_ENCORED, [hl]
	ret

.end_enemy_encore
	ld hl, wEnemySubStatus5
	res SUBSTATUS_ENCORED, [hl]
	call SetPlayerTurn
	ld hl, BattleText_TargetsEncoreEnded
	jmp StdBattleTextbox

HandleTrickRoom:
	ld hl, wTrickRoomCount
	ld a, [hl]
	and a
	ret z
	inc a ; TRICK_ROOM_PERMANENT
	ret z
	dec [hl]
	ret nz
	ld hl, TrickRoomEndedText
	jmp StdBattleTextbox

TurnEndForBothSides:
; Call hl once for each side, with hBattleTurn set to it: the player's side
; first, unless this is the external-clock side of a link battle.
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	ld a, 0 ; no-optimize a = 0 (flags used): player first
	jr nz, .got_first
	inc a ; enemy first
.got_first
	push hl
	push af
	call .side
	pop af
	pop hl
	xor 1
.side
	ldh [hBattleTurn], a
	jp hl

SentOutThisTurn:
; Return nz if the current side's (hBattleTurn) mon was sent out this turn
; (switched in, replaced a fainted mon, U-turn, Baton Pass...): its held
; items don't activate until the end of its next turn.
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurBattleMon]
	ld hl, wPlayerTurnStartMon
	jr z, .got_side
	ld a, [wCurOTMon]
	ld hl, wEnemyTurnStartMon
.got_side
	cp [hl]
	ret

GetSideHeldItem:
; Return the current side's (hBattleTurn) held item at bc and its party
; struct's copy at hl, unless its mon was sent out this turn (then nz).
	call SentOutThisTurn
	ret nz
	; fallthrough

GetSideItem:
; Return the current side's (hBattleTurn) held item at bc and its party
; struct's copy at hl (z).
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy
	farcall GetPartymonItem
	xor a
	ret
.enemy
	farcall GetOTPartymonItem
	xor a
	ret

HandleStatBoostingHeldItems:
; X Accuracy (accuracy): +1 at the end of a turn the holder started.
; (Haste Herb: CheckHasteHerbs)
	ld hl, .Side
	jr TurnEndForBothSides

.Side:
	call GetSideHeldItem
	ret nz
	ld de, HeldStatUpItems
	jr UseHeldStatUpItem

CheckHasteHerbs::
; Both sides: Haste Herb raises its holder's Speed as soon as the holder is
; at 1/3 of its max HP or less: after each move, after each end-of-turn HP
; loss and when it comes in (RunEntryItems). Then it's used up.
; Use with farcall. Preserves hBattleTurn and the move's results.
	ldh a, [hBattleTurn]
	push af
	ld a, [wAttackMissed]
	push af
	ld a, [wEffectFailed]
	push af
	ld a, [wFailedMessage]
	push af
	ld hl, UseHeldHasteHerb
	call TurnEndForBothSides
	pop af
	ld [wFailedMessage], a
	pop af
	ld [wEffectFailed], a
	pop af
	ld [wAttackMissed], a
	pop af
	ldh [hBattleTurn], a
	ret

UseHeldHasteHerb::
; The current side's (hBattleTurn) Haste Herb, if its mon is at 1/3 of its
; max HP or less (and hasn't fainted). Clobbers the move's results, but only
; for a Haste Herb holder: others just read their item.
	call GetSideItem
	ld a, [bc]
	cp HASTE_HERB
	ret nz
	push hl
	push bc
	call HPAboveThird
	pop bc
	pop hl
	ret c
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld [wFailedMessage], a
	ld de, HeldPinchStatUpItems
	; fallthrough

UseHeldStatUpItem:
; bc = the held item, hl = its party struct copy: use it if its held effect
; is in table de.
	push hl
	push bc
	push de
	ld a, [bc]
	ld b, a
	farcall GetItemHeldEffect
	pop hl
.loop
	ld a, [hli]
	cp -1
	jr z, .finish
	inc hl
	inc hl
	cp b
	jr nz, .loop
	pop bc
	ld a, [bc]
	ld [wNamedObjectIndex], a
	push bc
	dec hl
	dec hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, BANK(BattleCommand_AttackUp)
	call FarCall_hl
	pop bc
	pop de
	ld a, [wFailedMessage]
	and a
	ret nz
	xor a
	ld [bc], a
	ld [de], a
	call GetItemName
	farcall SwitchTurnCore
	farcall ItemRecoveryAnim
	farcall SwitchTurnCore
	ld hl, BattleText_UsersStringBuffer1Activated
	call StdBattleTextbox
	farjp BattleCommand_StatUpMessage

.finish
	pop bc
	pop de
	ret

HPAboveThird:
; Return c if the current side's (hBattleTurn) mon has more than 1/3 of its
; max HP, or has fainted.
	farcall GetThirdMaxHP ; bc
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	ld a, [hli]
	or [hl]
	scf
	ret z
	ld a, c
	sub [hl]
	dec hl
	ld a, b
	sbc [hl]
	ret

INCLUDE "data/battle/held_stat_up.asm"

UseHeldWeatherShard::
; The current side's (hBattleTurn) mon was just sent out: use its weather
; shard now (RunEntryItems in engine/abilities/entry_abilities.asm).
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy
	farcall GetPartymonItem
	jr HandleWeatherItem.HandleItem
.enemy
	farcall GetOTPartymonItem
	jr HandleWeatherItem.HandleItem

HandleWeatherItem:
	ld hl, .Side
	jmp TurnEndForBothSides

.Side:
	call GetSideHeldItem
	ret nz
.HandleItem:
	ld d, h
	ld e, l
	push de
	push bc
	ld a, [bc]
	ld b, a
	farcall GetItemHeldEffect
	ld hl, HeldWeatherItems
.loop
	ld a, [hli]
	cp -1
	jmp z, .finish
	inc hl
	inc hl
	cp b
	jr nz, .loop
	; that weather is already up: keep the shard (using it would only reset
	; the weather to 4 turns, cutting a longer or permanent weather short)
	call .GetShardWeather
	ld a, [wBattleWeather]
	cp c
	jmp z, .finish
	pop bc
	ld a, [bc]
	ld [wNamedObjectIndex], a
	push bc
	dec hl
	dec hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	xor a
	ld [wAttackMissed], a
	ld a, BANK(StartWeatherItem)
	call FarCall_hl
	pop bc
	pop de
	xor a
	ld [bc], a
	ld [de], a
	call GetItemName
	; take the used shard off the HUD before the item animation, so the
	; HUD it puts back afterwards doesn't show it
	call RefreshBattleHuds
	farcall SwitchTurnCore
	farcall ItemRecoveryAnim
	farcall SwitchTurnCore
	ld hl, BattleText_UsersStringBuffer1Activated
	call StdBattleTextbox

	push hl
	push de
	push bc

	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .SunAnim
	cp WEATHER_SANDSTORM
	jr z, .SandstormAnim
	cp WEATHER_SNOW
	jr z, .SnowAnim

;.RainAnim
	ldanim RAIN_DANCE
	call .PlayWeatherAnim
	ld hl, DownpourText
	call StdBattleTextbox
	jr .FinishAnim

.SunAnim
	ldanim SUNNY_DAY
	call .PlayWeatherAnim
	ld hl, SunsRaysIntensifiedText
	call StdBattleTextbox
	jr .FinishAnim

.SnowAnim
	ldanim SNOW
	call .PlayWeatherAnim
	ld hl, ItStartedToSnowText
	call StdBattleTextbox
	jr .FinishAnim

.SandstormAnim
	ldanim SANDSTORM
	call .PlayWeatherAnim
	ld hl, SandstormBrewedText
	call StdBattleTextbox
	; fallthrough

.FinishAnim
	pop hl
.finish
	pop bc
	pop de
	ret

.PlayWeatherAnim:
; Play the weather's animation, then retint the battle palettes for the new
; weather (as FieldWeather does): later animations rebuild the screen from
; wBGPals1, so a stale tint there shows white and tinted palettes mixed.
	call BattleItemAnimCommon
	farjp RefreshBattleTint

.GetShardWeather:
; b = held effect of a weather shard. Return the weather it sets in c.
	ld c, WEATHER_RAIN
	ld a, b
	cp HELD_SET_RAIN
	ret z
	ld c, WEATHER_SUN
	cp HELD_SET_SUN
	ret z
	ld c, WEATHER_SANDSTORM
	cp HELD_SET_SAND
	ret z
	ld c, WEATHER_SNOW
	ret

	assert BANK(StartWeatherItem) == BANK(BattleCommand_ItemRain) && \
		BANK(StartWeatherItem) == BANK(BattleCommand_ItemSun) && \
		BANK(StartWeatherItem) == BANK(BattleCommand_ItemSandstorm) && \
		BANK(StartWeatherItem) == BANK(BattleCommand_ItemSnow), \
		"weather shard routines must share a bank"

BattleItemAnimCommon:
; a = the low byte of the animation; ldanim set the high byte
	ld [wFXAnimID], a
	xor a
	ld [wNumHits], a
	predef_jump PlayBattleAnim

HandleMysteryberry:
	ld hl, .do_it
	jmp TurnEndForBothSides

.do_it
	call SentOutThisTurn
	ret nz
	farcall GetUserItem
	ld a, b
	cp HELD_RESTORE_PP
	ret nz
	ld hl, wPartyMon1PP
	ld a, [wCurBattleMon]
	call GetPartyLocation
	ld d, h
	ld e, l
	ld hl, wPartyMon1Moves
	ld a, [wCurBattleMon]
	call GetPartyLocation
	ldh a, [hBattleTurn]
	and a
	jr z, .wild
	ld de, wWildMonPP
	ld hl, wWildMonMoves
	ld a, [wBattleMode]
	dec a
	jr z, .wild
	ld hl, wOTPartyMon1PP
	ld a, [wCurOTMon]
	call GetPartyLocation
	ld d, h
	ld e, l
	ld hl, wOTPartyMon1Moves
	ld a, [wCurOTMon]
	call GetPartyLocation

.wild
	ld c, $0
.loop
	ld a, [hl]
	and a
	ret z
	ld a, [de]
	and PP_MASK
	jr z, .restore
	inc hl
	inc de
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop

.quit
	ret

.restore
	; lousy hack
	ld a, [hl]
	cpmove SKETCH
	ld b, 1
	jr z, .sketch
	ld b, 5
.sketch
	ld a, [de]
	add b
	ld [de], a
	push bc
	push bc
	ld a, [hl]
	ld [wTempByteValue], a
	ld de, wBattleMonMoves - 1
	ld hl, wBattleMonPP
	ldh a, [hBattleTurn]
	and a
	jr z, .player_pp
	ld de, wEnemyMonMoves - 1
	ld hl, wEnemyMonPP
.player_pp
	inc de
	pop bc
	ld b, 0
	add hl, bc
	push hl
	ld h, d
	ld l, e
	add hl, bc
	pop de
	pop bc

	ld a, [wTempByteValue]
	cp [hl]
	jr nz, .skip_checks
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerSubStatus5]
	jr z, .check_transform
	ld a, [wEnemySubStatus5]
.check_transform
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .skip_checks
	ld a, [de]
	add b
	ld [de], a
.skip_checks
	farcall GetUserItem
	ld a, [hl]
	ld [wNamedObjectIndex], a
	xor a
	ld [hl], a
	farcall GetPartymonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .consume_item
	ld a, [wBattleMode]
	dec a
	jr z, .skip_consumption
	farcall GetOTPartymonItem

.consume_item
	xor a
	ld [hl], a

.skip_consumption
	call GetItemName
	farcall SwitchTurnCore
	farcall ItemRecoveryAnim
	farcall SwitchTurnCore
	ld hl, BattleText_UserRecoveredPPUsing
	jmp StdBattleTextbox

HandleSafeguard:
	ld hl, .Side
	jmp TurnEndForBothSides

.Side:
	ld a, 1 << SCREENS_SAFEGUARD
	ld de, wPlayerSafeguardCount
	ld hl, BattleText_SafeguardFaded
	jr TickSideTimer

HandleMist:
	ld hl, .Side
	jmp TurnEndForBothSides

.Side:
	ld a, 1 << SCREENS_MIST
	ld de, wPlayerMistCount
	ld hl, BattleText_MistFaded
	; fallthrough

TickSideTimer:
; Count down the current side's (hBattleTurn) timer for the SCREENS_* mask a;
; de = the player's counter (the enemy's is the same distance further as
; wEnemySafeguardCount is from wPlayerSafeguardCount). When it runs out,
; clear the mask and print text hl.
	assert wEnemyMistCount - wPlayerMistCount == wEnemySafeguardCount - wPlayerSafeguardCount
	push hl
	ld c, a
	ld hl, wPlayerScreens
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld a, wEnemySafeguardCount - wPlayerSafeguardCount
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	ld hl, wEnemyScreens
.got_side
	ld a, [hl]
	and c
	jr z, .done
	ld a, [de]
	dec a
	ld [de], a
	jr nz, .done
	ld a, c
	cpl
	and [hl]
	ld [hl], a
	pop hl
	jmp StdBattleTextbox

.done
	pop hl
	ret

HandleScreens:
	ld hl, .Side
	jmp TurnEndForBothSides

.Side:
	ldh a, [hBattleTurn]
	and a
	ld de, .Your
	ld hl, wPlayerScreens
	ld bc, wPlayerLightScreenCount
	jr z, .got_side
	ld de, .Enemy
	ld hl, wEnemyScreens
	ld bc, wEnemyLightScreenCount
.got_side
	push hl
	push bc
	call .Copy
	pop de
	pop hl
	bit SCREENS_LIGHT_SCREEN, [hl]
	call nz, .LightScreenTick
	bit SCREENS_REFLECT, [hl]
	ret z
	; fallthrough

.ReflectTick:
	inc de
	ld a, [de]
	dec a
	ld [de], a
	ret nz
	res SCREENS_REFLECT, [hl]
	farcall SwitchTurnCore
	ld hl, BattleText_MonsReflectFaded
	jmp StdBattleTextbox

.Copy:
	ld hl, wStringBuffer1
	jmp CopyName2

.Your:
	db "Your@"
.Enemy:
	db "Foe@"

.LightScreenTick:
	ld a, [de]
	dec a
	ld [de], a
	ret nz
	res SCREENS_LIGHT_SCREEN, [hl]
	push hl
	push de
	farcall SwitchTurnCore
	ld hl, BattleText_MonsLightScreenFell
	call StdBattleTextbox
	pop de
	pop hl
	ret

HandleFlameOrb:
	call TurnEnd_ClearFailures
	ld hl, .Side
	jmp TurnEndForBothSides

.Side:
	farcall GetUserItem
	ld a, b
	cp HELD_FLAME_ORB
	ret nz
	call GetOrbTarget
	ret nc
	call IsUltimateSpecies ; (N16: an Ultimate mon's own orb doesn't status it)
	ret c
	farcall UserHasSerenity ; engine/battle/effect_commands.asm
	ret c
	farcall UserHasLeafGuardInSun ; Leaf Guard: not in the sun
	ret c
	ld a, FIRE
	cp b
	ret z
	cp c
	ret z
	ld hl, FlameOrbText
	call OrbStatusText
	set BRN, [hl]
	call UpdateUserInParty
	farcall BattleCommand_SwitchTurn
	ld hl, ApplyBrnEffectOnAttack
	ld a, BANK("Battle Core")
	call FarCall_hl
	ld de, ANIM_BRN
	jr OrbAnim

HandleToxicOrb:
	call TurnEnd_ClearFailures
	ld hl, .Side
	jmp TurnEndForBothSides

.Side:
	farcall GetUserItem
	ld a, b
	cp HELD_TOXIC_ORB
	ret nz
	call GetOrbTarget
	ret nc
	call IsUltimateSpecies ; (N16)
	ret c
	farcall UserHasSerenity ; engine/battle/effect_commands.asm
	ret c
	farcall UserHasImmunity ; engine/abilities/defensive_abilities.asm
	ret c
	farcall UserHasLeafGuardInSun ; Leaf Guard: not in the sun
	ret c
	ld a, POISON
	cp b
	ret z
	cp c
	ret z
	ld a, STEEL
	cp b
	ret z
	cp c
	ret z
	ld hl, ToxicOrbText
	call OrbStatusText
	set PSN, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	set SUBSTATUS_TOXIC, [hl]
	ldh a, [hBattleTurn]
	and a
	ld hl, wPlayerToxicCount
	jr z, .got_toxic_count
	ld hl, wEnemyToxicCount
.got_toxic_count
	ld [hl], 0
	call UpdateUserInParty
	farcall BattleCommand_SwitchTurn
	ld de, ANIM_PSN
	; fallthrough

OrbAnim:
	farcall PlayOpponentBattleAnim
	farjp BattleCommand_SwitchTurn

TurnEnd_ClearFailures:
	xor a
	ld [wFailedMessage], a
	ld [wEffectFailed], a
	ld [wAttackMissed], a
	ret

GetOrbTarget:
; Carry if the current side's (hBattleTurn) mon has no status and wasn't
; sent out this turn, with its types in b and c and its species in a.
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	jr nz, .no
	call SentOutThisTurn
	jr nz, .no
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonType1
	ld a, [wBattleMonSpecies]
	jr z, .got_side
	ld hl, wEnemyMonType1
	ld a, [wEnemyMonSpecies]
.got_side
	ld b, [hl]
	inc hl
	ld c, [hl]
	scf
	ret

.no
	and a
	ret

OrbStatusText:
; Print text hl (unless status texts are off) and return the current side's
; status at hl.
	push hl
	call ClearSprites
	pop hl
	call CheckStatusText
	call z, StdBattleTextbox
	ld a, BATTLE_VARS_STATUS
	jmp GetBattleVarAddr
