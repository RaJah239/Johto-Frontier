; Core components of the battle engine.

DoBattle:
	farcall ResetAllSendOutPopups
	xor a
	ld [wBattleParticipantsNotFainted], a
	ld [wBattleParticipantsIncludingFainted], a
	ld [wBattlePlayerAction], a
	ld [wBattleEnded], a
	ld [wAISwitchCount], a
	ld [wAIPlayerSwitchCount], a
	ld [wAIPlayerSeenMons], a
	ld [wTrainerInfoSeenEnemyMons], a
	ld [wAILastWinsVs], a
	ld [wAIBadSwitched], a
	ld [wAIBadStayed], a
	ld [wAIProtectMon], a
	ld [wMSimActiveCached], a
	ld [wAIBatonPass], a
	dec a
	ld [wAISwitchedFrom], a
	ld a, 1
	ld [wBattleHasJustStarted], a
	ld hl, wOTPartyMon1HP
	ld bc, PARTYMON_STRUCT_LENGTH - 1
	ld d, BATTLEACTION_SWITCH1 - 1
.loop
	inc d
	ld a, [hli]
	or [hl]
	jr nz, .alive
	add hl, bc
	jr .loop

.alive
	ld a, d
	ld [wBattleAction], a
	ld a, [wLinkMode]
	and a
	jr z, .not_linked

	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr z, .player_2

.not_linked
	ld a, [wBattleMode]
	dec a
	jr z, .wild
	xor a
	ld [wEnemySwitchMonIndex], a
	call NewEnemyMonStatus
	call ResetEnemyStatLevels
	call BreakAttraction
	call EnemySwitch

.wild
.player_2
	call LoadTilemapToTempTilemap
	call CheckPlayerPartyForFitMon
	ld a, d
	and a
	jmp z, LostBattle
	call SafeLoadTempTilemapToTilemap
	ld a, [wBattleType]
	cp BATTLETYPE_TUTORIAL
	jmp z, BattleMenu
	cp BATTLETYPE_SAFARI
	jmp z, SafariBattleTurn
	xor a
	ld [wCurPartyMon], a
.loop2
	call CheckIfCurPartyMonIsFitToFight
	jr nz, .alive2
	ld hl, wCurPartyMon
	inc [hl]
	jr .loop2

.alive2
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	inc a
	ld hl, wPartySpecies - 1
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld [wCurPartySpecies], a
	ld [wTempBattleMonSpecies], a
	hlcoord 1, 5
	ld a, 9
	call SlideBattlePicOut
	call LoadTilemapToTempTilemap
	call ResetBattleParticipants
	call InitBattleMon_Etc
	call SetPlayerTurn
	call SpikesDamage
	ld a, [wLinkMode]
	and a
	jr z, .not_linked_2
	ldh a, [hSerialConnectionStatus]
	cp USING_INTERNAL_CLOCK
	jr nz, .not_linked_2
	xor a
	ld [wEnemySwitchMonIndex], a
	call NewEnemyMonStatus
	call ResetEnemyStatLevels
	call BreakAttraction
	call EnemySwitch
	call SetEnemyTurn
	call SpikesDamage

.not_linked_2
    ld a, [wLinkMode]
    and a
    jr nz, .skipEffects
	call SetEnemyTurn
	call SpikesDamage

.skipEffects
	farcall StartBattleEntryAbilities
	farcall FieldWeather
	farcall SnowCloakCheck
	farcall GetTimeOfDayImage
	; fallthrough

BattleTurn:
.loop
	call CheckContestBattleOver
	ret c

	ld a, [wBattleTurnCount]
	cp HIGH(9999)
	jr c, .increment_turn_count
	jr nz, .over_9999
	ld a, [wBattleTurnCount + 1]
	cp LOW(9999)
	jr nc, .over_9999
.increment_turn_count
	ld hl, wBattleTurnCount + 1
	inc [hl]
	jr nz, .counted_turn
	dec hl
	inc [hl]
	jr .counted_turn
.over_9999
	ld a, 1
	ld [wBattleTurnCountOver9999], a
.counted_turn
	xor a
	ld [wPlayerIsSwitching], a
	ld [wEnemyIsSwitching], a
	ld [wBattleHasJustStarted], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	; damage taken counts this turn only (Avalanche: "if user is hit first")
	assert wEnemyDamageTaken == wPlayerDamageTaken + 2
	ld hl, wPlayerDamageTaken
rept 4
	ld [hli], a
endr
	; mons that come in from here on are "sent out this turn" (SentOutThisTurn)
	ld a, [wCurBattleMon]
	ld [wPlayerTurnStartMon], a
	ld a, [wCurOTMon]
	ld [wEnemyTurnStartMon], a

; ======================
; === Trap Abilities ===
; ======================
	farcall TrapAbilities

	call UpdateBattleMonInParty
	farcall CheckPlayerLockedIn
	jr c, .locked_in
	ld a, [wLinkMode]
	and a
	jr nz, .think_first
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .think_first
	; a trainer: BattleMenu opens first, so the player doesn't wait for the AI
	ld a, BATTLE_MENU_THINK
	ld [wBattleMenuThinking], a
	jr .loop1
.locked_in
	call AI_Think
	jr .skip_iteration
.think_first
	call AI_Think
.loop1
	call BattleMenu
	ret c
	ld a, [wBattleEnded]
	and a
	ret nz
	ld a, [wForcedSwitch] ; roared/whirlwinded/teleported
	and a
	ret nz
.skip_iteration
	call ParsePlayerAction
	push af
	call ClearSprites
	pop af
	jr nz, .loop1

	call EnemyTriesToFlee
	ret c

	farcall DetermineMoveOrder
	jr c, .false
	call Battle_EnemyFirst
	jr .proceed
.false
	call Battle_PlayerFirst
.proceed
	ld a, [wForcedSwitch]
	and a
	ret nz

	ld a, [wBattleEnded]
	and a
	ret nz

	call HandleBetweenTurnEffects
	ld a, [wBattleEnded]
	and a
	ret nz
	jmp .loop

AI_Think:
; The enemy's whole decision for this turn. It never depends on the player's
; input: BattleMenu may be open meanwhile. Both parts share the ability flags
; worked out for it (engine/battle/ai/ability_flags.asm).
	newfarcall AbilityCacheOn
	farcall AIChooseMove
	; and whether it switches out, before the player's choice is known
	farcall AI_PlanSwitch
	xor a ; (the hits AI_SimMoveChoice kept are for AI_PlanSwitch only)
	ld [wMSimActiveCached], a
	ld [wAbilityCacheOn], a
	ret

WildFled_EnemyFled_LinkBattleCanceled:
	call SafeLoadTempTilemapToTilemap
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add DRAW
	ld [wBattleResult], a
	ld a, [wLinkMode]
	and a
	ld hl, BattleText_WildFled
	jr z, .print_text

	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	ld [wBattleResult], a ; WIN
	ld hl, BattleText_EnemyForfeited

.print_text
	call StdBattleTextbox

.skip_text
	call StopDangerSound
	ld de, SFX_RUN
	call WaitPlaySFX
	call SetPlayerTurn
	ld a, 1
	ld [wBattleEnded], a
	ret

HandleBetweenTurnEffects:
	farcall HandleSolarPowerHPLoss
	
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .CheckEnemyFirst
	call CheckFaint_PlayerThenEnemy
	ret c
	farcall HandleWeather
	call CheckFaint_PlayerThenEnemy
	ret c
	farcall HandleWrap
	call CheckFaint_PlayerThenEnemy
	ret c
	farcall HandlePerishSong
	call CheckFaint_PlayerThenEnemy
	ret c
	jr .NoMoreFaintingConditions

.CheckEnemyFirst:
	call CheckFaint_EnemyThenPlayer
	ret c
	farcall HandleWeather
	call CheckFaint_EnemyThenPlayer
	ret c
	farcall HandleWrap
	call CheckFaint_EnemyThenPlayer
	ret c
	farcall HandlePerishSong
	call CheckFaint_EnemyThenPlayer
	ret c

.NoMoreFaintingConditions:
	call HandleLeftovers
	farcall FarTurnEndEffects
	farcall TurnEndAbilities
	call HandleHealingItems
	farcall CheckHasteHerbs ; engine/battle/turn_end_effects.asm
	farcall CheckUnburden ; engine/abilities/unburden.asm
	call UpdateBattleMonInParty
	jmp LoadTilemapToTempTilemap

HandleLeftovers:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .DoEnemyFirst
	call SetPlayerTurn
	call .do_it
	call SetEnemyTurn
	jr .do_it

.DoEnemyFirst:
	call SetEnemyTurn
	call .do_it
	call SetPlayerTurn
.do_it
; Aqua Ring heals 1/16 of max HP, then Leftovers do
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVar
	bit SUBSTATUS_AQUA_RING, a
	jr z, .item
	ld hl, AQUA_RING
	call GetMoveIDFromIndex
	ld [wNamedObjectIndex], a
	call GetMoveName
	ldh a, [hBattleTurn]
	push af
	call .heal
	pop af
	ldh [hBattleTurn], a ; (.heal may switch it to word the text)
.item
	callfar GetUserItem
	ld a, [hl]
	ld [wNamedObjectIndex], a
	call GetItemName
	ld a, b
	cp HELD_LEFTOVERS
	ret nz

.heal
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP

.got_hp
; Don't restore if we're already at max HP
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	cp b
	jr nz, .restore
	ld a, [hl]
	cp c
	ret z

.restore
	call GetSixteenthMaxHP
	call SwitchTurnCore
	call RestoreHP
	ld hl, BattleText_TargetRecoveredWithItem
	call StdBattleTextbox
	ld c, 30
	jmp DelayFrames

HasAnyoneFainted:
 	call HasPlayerFainted
 	jmp nz, HasEnemyFainted
 	ret

CheckFaint_PlayerThenEnemy:
.faint_loop
 	call .Function
 	ret c
 	call HasAnyoneFainted
 	ret nz
 	jr .faint_loop
 
 .Function:
	call HasPlayerFainted
	jr nz, .PlayerNotFainted
	call HandlePlayerMonFaint
	ld a, [wBattleEnded]
	and a
	jr nz, .BattleIsOver

.PlayerNotFainted:
	call HasEnemyFainted
	jr nz, .BattleContinues
	call HandleEnemyMonFaint
	ld a, [wBattleEnded]
	and a
	jr nz, .BattleIsOver

.BattleContinues:
	; (after each end-of-turn HP loss)
	farcall CheckHasteHerbs ; engine/battle/turn_end_effects.asm
	and a
	ret

.BattleIsOver:
	scf
	ret

CheckFaint_EnemyThenPlayer:
.faint_loop
	call .Function
	ret c
	call HasAnyoneFainted
	ret nz
	jr .faint_loop

.Function:
	call HasEnemyFainted
	jr nz, .EnemyNotFainted
	call HandleEnemyMonFaint
	ld a, [wBattleEnded]
	and a
	jr nz, .BattleIsOver

.EnemyNotFainted:
	call HasPlayerFainted
	jr nz, .BattleContinues
	call HandlePlayerMonFaint
	ld a, [wBattleEnded]
	and a
	jr nz, .BattleIsOver

.BattleContinues:
	; (after each end-of-turn HP loss)
	farcall CheckHasteHerbs ; engine/battle/turn_end_effects.asm
	and a
	ret

.BattleIsOver:
	scf
	ret

EnemyTriesToFlee:
	ld a, [wLinkMode]
	and a
	jr z, .not_linked
	ld a, [wBattleAction]
	cp BATTLEACTION_FORFEIT
	jr z, .forfeit

.not_linked
	and a
	ret

.forfeit
	call WildFled_EnemyFled_LinkBattleCanceled
	scf
	ret

CheckContestBattleOver:
; The Bug-Catching Contest or the Safari Game is over when the balls run out.
	ld a, [wBattleType]
	cp BATTLETYPE_CONTEST
	jr z, .check_balls
	cp BATTLETYPE_SAFARI
	jr nz, .contest_not_over
.check_balls
	assert wSafariBallsRemaining == wParkBallsRemaining
	ld a, [wParkBallsRemaining]
	and a
	jr nz, .contest_not_over
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add DRAW
	ld [wBattleResult], a
	scf
	ret

.contest_not_over
	and a
	ret

SafariBattleTurn:
; A Safari Game battle (from DoBattle): no Pokemon is sent out. Each turn the
; player throws a Ball, Bait or a Rock, or runs; then the wild Pokemon eats, is
; angry or watches, and may flee (CheckSafariMonRan). Eating and anger count
; down at the start of a turn, so the throw's own turn is never one of them.
	xor a
	ld [wSafariMonAngerCount], a
	ld [wSafariMonEating], a
	ld a, 2 ; Ball
	ld [wBattleMenuCursorPosition], a
.loop
	call CheckContestBattleOver
	ret c
	call CountDownSafariAngerEating
	call BattleMenu
	ret c
	ld a, [wBattleEnded]
	and a
	ret nz
	call PrintSafariAngerEatingStatus
	call CheckSafariMonRan
	ld a, [wBattleEnded]
	and a
	jr z, .loop
	ret

CountDownSafariAngerEating:
; A turn of eating, else of anger, is over; the catch rate is back to normal
; when the anger is.
	ld hl, wSafariMonEating
	ld a, [hl]
	and a
	jr z, .angry
	dec [hl]
	ret

.angry
	dec hl
	assert wSafariMonEating - 1 == wSafariMonAngerCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	; fallthrough

ResetSafariCatchRate:
	ld a, [wEnemyMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld a, [wBaseCatchRate]
	ld [wEnemyMonCatchRate], a
	ret

PrintSafariAngerEatingStatus:
	ld hl, BattleText_WildMonIsEating
	ld a, [wSafariMonEating]
	and a
	jr nz, .finish
	ld hl, BattleText_WildMonIsAngry
	ld a, [wSafariMonAngerCount]
	and a
	jr nz, .finish
	ld hl, BattleText_WildMonIsWatching
.finish
	push hl
	call SafeLoadTempTilemapToTilemap
	pop hl
	jmp StdBattleTextbox

CheckSafariMonRan:
; The wild Pokemon always flees once the balls are gone. Else as in Gen 1: it
; flees if a random number is below 2 * its Speed (it always does from 256),
; a quarter as likely while eating and twice as likely while angry. The full
; 16-bit Speed counts, and eating lowers it before that cap.
	ld a, [wSafariBallsRemaining]
	and a
	jr z, .flee
	ld hl, wEnemyMonSpeed
	ld a, [hli]
	ld l, [hl]
	ld h, a
	add hl, hl
	ld a, [wSafariMonEating]
	and a
	jr z, .not_eating
	srl h
	rr l
	srl h
	rr l
.not_eating
	ld a, [wSafariMonAngerCount]
	and a
	jr z, .roll
	add hl, hl
.roll
	ld a, h
	and a
	jr nz, .flee
	call BattleRandom
	cp l
	ret nc
.flee
	jmp WildFled_EnemyFled_LinkBattleCanceled

BattleMenu_Rock:
; doubles the catch rate, makes the wild Pokemon angry and stops it eating
	ld hl, BattleText_ThrewRock
	call StdBattleTextbox
	ld hl, wEnemyMonCatchRate
	ld a, [hl]
	add a
	jr nc, .got_rate
	ld a, $ff
.got_rate
	ld [hl], a
	ld de, ANIM_SAFARI_THROW_ROCK
	call Call_PlayBattleAnim
	ld hl, wSafariMonAngerCount
	ld de, wSafariMonEating
	jr BaitRockCommon

BattleMenu_Bait:
; halves the catch rate (never to 0), makes the wild Pokemon eat and calms it;
; a Rock's doubling ends with the anger it stops
	ld hl, BattleText_ThrewBait
	call StdBattleTextbox
	ld a, [wSafariMonAngerCount]
	and a
	call nz, ResetSafariCatchRate
	ld hl, wEnemyMonCatchRate
	srl [hl]
	jr nz, .got_rate
	inc [hl]
.got_rate
	ld de, ANIM_SAFARI_THROW_BAIT
	call Call_PlayBattleAnim
	ld hl, wSafariMonEating
	ld de, wSafariMonAngerCount
	; fallthrough

BaitRockCommon:
; [de] = 0; [hl] += 2-6 (at most $ff): this turn, then 1-5 more
	xor a
	ld [de], a
.random
	call BattleRandom
	and 7
	cp 5
	jr nc, .random
	add 2
	add [hl]
	jr nc, .got_count
	ld a, $ff
.got_count
	ld [hl], a
	and a
	ret

ParsePlayerAction:
	farcall CheckPlayerLockedIn
	jr c, .locked_in
	ld hl, wPlayerSubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	jr z, .not_encored
	ld a, [wLastPlayerMove]
	ld [wCurPlayerMove], a
	jr .encored

.not_encored
	ld a, [wBattlePlayerAction]
	cp BATTLEPLAYERACTION_SWITCH
	jr z, .reset_protect
	and a
	jr nz, .locked_in
	xor a
	ld [wMoveSelectionMenuType], a
	ld [wFXAnimID + 1], a
	inc a ; move index 1
	ld [wFXAnimID], a
	call MoveSelectionScreen
	push af
	call SafeLoadTempTilemapToTilemap
	farcall BattleMoveIcons_Hide
	farcall RestoreBattleScreenAttrs
	call UpdateBattleHuds
	ld a, [wCurPlayerMove]
	cpmove STRUGGLE
	call nz, PlayClickSFX

.struggle
	ld a, $1
	ldh [hBGMapMode], a
	pop af
	ret nz

.encored
	call SetPlayerTurn
	callfar UpdateMoveData
	xor a
	ld [wPlayerCharging], a
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_PROTECT
	jr z, .continue_protect
	cp EFFECT_KINGS_SHIELD
	jr z, .continue_protect
	xor a
	ld [wPlayerProtectCount], a
	jr .continue_protect

.locked_in
	xor a
	ld [wPlayerProtectCount], a

.continue_protect
	call ParseEnemyAction
	xor a
	ret

.reset_protect
	xor a
	ld [wPlayerProtectCount], a
	xor a
	ret

TryEnemyFlee:
	ld a, [wBattleMode]
	dec a
	jr nz, .Stay

	ld a, [wEnemySubStatus5] ; rooted by its Aqua Ring
	bit SUBSTATUS_AQUA_RING, a
	jr nz, .Stay

	ld a, [wEnemyMonSpecies] ; Run Away escapes Mean Look and binds
	ld hl, RunAwayPokemon
	call IsInAbilityList
	jr c, .free

	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jr nz, .Stay

	ld a, [wEnemyWrapCount]
	and a
	jr nz, .Stay
.free

	ld a, [wEnemyMonStatus]
	and SLP_MASK
	jr nz, .Stay

	; 30% chance to flee
	call BattleRandom
	ld b, a
	cp 30 percent + 1
	jr nc, .Stay

	push bc
	ld a, [wTempEnemyMonSpecies]
	ld hl, SometimesFleeMons
	call IsInSpeciesList
	pop bc
	jr c, .Flee

.Stay:
	and a
	ret

.Flee:
	scf
	ret

INCLUDE "data/wild/flee_mons.asm"

CompareMovePriority:
; Compare the priority of the player and enemy's moves.
; Return carry if the player goes first, or z if they match.

	ld a, [wBattleMonItem]
	ld c, a
	ld a, [wBattleMonSpecies]
	ld d, a
	ld e, 0 ; player
	ld a, [wCurPlayerMove]
	call .Get
	push bc
	ld a, [wEnemyMonItem]
	ld c, a
	ld a, [wEnemyMonSpecies]
	ld d, a
	ld e, 1 ; enemy
	ld a, [wCurEnemyMove]
	call .Get
	ld a, b
	pop bc
	cp b
	ret

.Get:
; b = the priority of move a used by species d holding item c, on side e
; (0 = player, 1 = enemy): abilities like Prankster and Gale Wings included
	push af
	push de
	call GetMovePriority
	pop de
	ld b, a
	pop af
	ld c, a
	farjp MovePriorityAbilities ; engine/abilities/gale_wings.asm

GetEnemyMovePriority_Far:
; farcall-friendly GetMovePriority for move b used by the enemy's mon.
; Returns the priority in b (farcall doesn't preserve a). Preserves de.
	push de
	ld e, 1 ; enemy
	ld a, [wEnemyMonItem]
	ld c, a
	ld a, [wEnemyMonSpecies]
	jr GetMovePriority_Far

GetPlayerMovePriority_Far:
; The same for move b used by the player's mon.
	push de
	ld e, 0 ; player
	ld a, [wBattleMonItem]
	ld c, a
	ld a, [wBattleMonSpecies]
GetMovePriority_Far:
	ld d, a
	ld a, b
	push af
	push de
	call GetMovePriority
	pop de
	ld b, a
	pop af
	ld c, a
	newfarcall MovePriorityAbilities ; engine/abilities/gale_wings.asm
	pop de
	ret

GetMovePriority:
; Return the priority (0-4) of move a used by species d holding item c.

	ld b, a

	; Vital Throw goes last.
;	cp VITAL_THROW
;	ld a, 0
;	ret z

	; check move (one index lookup for all of them)
	call GetMoveIndexFromID
	cphl16 IRON_HEAD
	jr z, .mon_check
	cphl16 ZEN_HEADBUTT
	jr z, .mon_check3

	; check if a Weather move was used
	cphl16 SUNNY_DAY
	jr z, .check_rock
	cphl16 RAIN_DANCE
	jr z, .check_rock
	cphl16 SANDSTORM
	jr z, .check_rock
	cphl16 SNOW
	jr z, .check_rock

	; check if Trick Room was used
	cphl16 TRICK_ROOM
	jr z, .check_trick_stick

	; standard priority
.regular_priority
	; preserve the holder's item (in c) across getmoveeffect, which clobbers it
	ld a, c
	push af
	call GetMoveEffect
	pop af
	ld c, a
	; Light Clay gives priority to Light Screen and Reflect
	cp LIGHT_CLAY
	jr nz, .no_light_clay
	ld a, b
	cp EFFECT_LIGHT_SCREEN
	jr z, .priority_2
	cp EFFECT_REFLECT
	jr z, .priority_2
.no_light_clay
	ld hl, MoveEffectPriorities
.loop
	ld a, [hli]
	cp b
	jr z, .done
	inc hl
	cp -1
	jr nz, .loop

	ld a, BASE_PRIORITY
	ret

.mon_check
	; Iron Head gets priority when Blastoise uses it
	ld a, d
	ld hl, PreemptIronHeadPokemon
	push bc
	call IsInAbilityList ; (not for a mon Neutralizing Gas suppresses)
	pop bc
	jr c, .priority_2
	jr .regular_priority

.mon_check3
	; Zen Headbutt gets priority when Drowzee or Hypno uses it
	ld a, d
	ld hl, PreemptZenHeadbuttPokemon
	push bc
	call IsInAbilityList ; (not for a mon Neutralizing Gas suppresses)
	pop bc
	jr c, .priority_2
	jr .regular_priority

.check_trick_stick
	; check if Trick Stick is equipped
	ld a, c
	cp TRICK_STICK
	jr nz, .regular_priority
	jr .priority_2

.check_rock
	; check if Weather Rock is equipped
	ld a, c
	cp WEATHER_ROCK
	jr nz, .regular_priority

	; give priority 2
.priority_2
	ld a, 2
	ret

.done
	ld a, [hl]
	ret

INCLUDE "data/moves/effects_priorities.asm"

PreemptIronHeadPokemon:
INCLUDE "data/abilities/speed_abilities/preempt_iron_head_mons.asm"

PreemptZenHeadbuttPokemon:
INCLUDE "data/abilities/speed_abilities/preempt_zen_headbutt_mons.asm"

GetMoveEffect:
	ld a, b
	newfarcall MoveData_GetEffect
	ld b, a
	ret

Battle_EnemyFirst:
	call LoadTilemapToTempTilemap
	call TryEnemyFlee
	jmp c, WildFled_EnemyFled_LinkBattleCanceled
	call SetEnemyTurn
	ld a, $1
	ld [wEnemyGoesFirst], a
	call TryEnemySwitch
	jr c, .switched
	call EnemyTurn_EndOpponentProtectEndureDestinyBond
	ld a, [wForcedSwitch]
	and a
	ret nz
	; Apply the enemy's status damage immediately, before scoring KOs.
	call SetEnemyTurn
	call ResidualDamage
	jmp z, HandleEnemyMonFaint
	call HasPlayerFainted
	jmp z, HandlePlayerMonFaint
	call HasEnemyFainted
	jmp z, HandleEnemyMonFaint
	jr .after_enemy_residual

.switched
	call SetEnemyTurn
	call EnemySwitchSpikes
	jmp z, HandleEnemyMonFaint
	call ResidualDamage
	jmp z, HandleEnemyMonFaint

.after_enemy_residual
	call RefreshBattleHuds
	call PlayerTurn_EndOpponentProtectEndureDestinyBond
	ld a, [wForcedSwitch]
	and a
	ret nz

	; Apply the player's status damage immediately, before scoring KOs.
	call SetPlayerTurn
	call ResidualDamage
	jmp z, HandlePlayerMonFaint
	call HasEnemyFainted
	jmp z, HandleEnemyMonFaint
	call HasPlayerFainted
	jmp z, HandlePlayerMonFaint
	call RefreshBattleHuds
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

Battle_PlayerFirst:
	xor a
	ld [wEnemyGoesFirst], a
	call SetEnemyTurn
	call TryEnemySwitch
	push af
	call EnemySwitchSpikes
	jr z, .spikes_faint
	call PlayerTurn_EndOpponentProtectEndureDestinyBond
	pop bc
	ld a, [wForcedSwitch]
	and a
	ret nz

	; Apply the player's status damage immediately, before scoring KOs.
	push bc
	call SetPlayerTurn
	call ResidualDamage
	pop bc
	jmp z, HandlePlayerMonFaint
	call HasEnemyFainted
	jmp z, HandleEnemyMonFaint
	call HasPlayerFainted
	jmp z, HandlePlayerMonFaint
	push bc
	call RefreshBattleHuds
	pop af
	jr c, .switched
	call LoadTilemapToTempTilemap
	call TryEnemyFlee
	jmp c, WildFled_EnemyFled_LinkBattleCanceled
	call EnemyTurn_EndOpponentProtectEndureDestinyBond
	ld a, [wForcedSwitch]
	and a
	ret nz

	; Apply the enemy's status damage immediately, before scoring KOs.
	call SetEnemyTurn
	call ResidualDamage
	jmp z, HandleEnemyMonFaint
	call HasPlayerFainted
	jmp z, HandlePlayerMonFaint
	call HasEnemyFainted
	jmp z, HandleEnemyMonFaint
	jr .skip_second_residual

.switched
	call SetEnemyTurn
	call ResidualDamage
	jmp z, HandleEnemyMonFaint
.skip_second_residual
	call RefreshBattleHuds
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

.spikes_faint
	pop af ; realign stack, don't care about values
	jmp HandleEnemyMonFaint

TryEnemySwitch:
; if AI_Smart_Switch (during AIChooseMove) asked for a switch
; (wEnemyIsSwitching), try it (AI_TrySwitch: not when trapped, set up or
; alone; the switch-in picker chooses the mon); otherwise
; use AI_TryMatchupSwitch. Return carry if the enemy switched.
; In trainer battles AI_PlanSwitch decided it before the player's menu: do that.
	ld a, [wAITeleportPlan]
	and a ; AI_TELEPORT_PLAN_NONE
	jr z, .no_plan
	cp AI_TELEPORT_PLAN_SWITCH
	jr nz, .no_switch
	farjp AI_Switch

.no_plan
	ld a, [wEnemyIsSwitching]
	and a
	jr z, .no_smart_switch
	xor a
	ld [wEnemyIsSwitching], a ; (AI_Switch sets it again if it switches)
	ld a, [wLinkMode]
	and a
	ret nz
	; which mon: the switch-in picker (needs another alive mon)
	farcall FindAliveEnemyMons
	jr c, .no_switch
	ld a, 1 ; MSIM_MODE_ENTRY_HIT: switch-ins take the player's hit coming in
	ld [wMSimMode], a
	farcall FindForcedReplacementInOTParty
	inc b
	ld a, b
	ld [wEnemySwitchMonIndex], a
	callfar AI_TrySwitch
	ret c
.no_switch
	and a
	ret

.no_smart_switch
	farjp AI_TryMatchupSwitch

EnemySwitchSpikes:
	ld a, [wEnemyIsSwitching]
	and a
	jr z, .no
	call SpikesDamage
	jr HasEnemyFainted

.no
; return nz
	ld a, $1
	and a
	ret

PlayerTurn_EndOpponentProtectEndureDestinyBond:
	call SetPlayerTurn
	call EndUserDestinyBond
	callfar DoPlayerTurn
	farcall CheckHasteHerbs ; engine/battle/turn_end_effects.asm
	farcall CheckUnburden ; engine/abilities/unburden.asm
	; fallthrough

EndOpponentProtectEndureDestinyBond:
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	res SUBSTATUS_PROTECT, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	res SUBSTATUS_DESTINY_BOND, [hl]
	ret

EnemyTurn_EndOpponentProtectEndureDestinyBond:
	call SetEnemyTurn
	call EndUserDestinyBond
	callfar DoEnemyTurn
	farcall CheckHasteHerbs ; engine/battle/turn_end_effects.asm
	farcall CheckUnburden ; engine/abilities/unburden.asm
	jr EndOpponentProtectEndureDestinyBond

EndUserDestinyBond:
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	res SUBSTATUS_DESTINY_BOND, [hl]
	ret

HasUserFainted:
	ldh a, [hBattleTurn]
	and a
	jr z, HasPlayerFainted

HasEnemyFainted:
	ld hl, wEnemyMonHP
	jr CheckIfHPIsZero

HasPlayerFainted:
	ld hl, wBattleMonHP
	; fallthrough

CheckIfHPIsZero:
	ld a, [hli]
	or [hl]
	ret

ResidualDamage:
; magic guard pokemon take no residual damage
    call GetCurrentMon
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	jmp c, .not_cursed

; Return z if the user fainted before
; or as a result of residual damage.
; For Sandstorm damage, see HandleWeather.

	call HasUserFainted
	ret z

	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and 1 << PSN | 1 << BRN | 1 << FRZ
	jr z, .did_psn_brn

	; Poison Heal: heals instead (engine/abilities/turn_end_abilities.asm)
	bit PSN, a
	jr z, .no_poison_heal
	farcall PoisonHeal
	jr c, .did_psn_brn
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar

.no_poison_heal
	ld hl, HurtByPoisonText
	ld de, ANIM_PSN
	bit PSN, a
	jr nz, .got_anim

	ld hl, HurtByBurnText
	ld de, ANIM_BRN
	bit BRN, a
	jr nz, .got_anim

	ld hl, HurtByFrostbiteText
	ld de, ANIM_FRZ
.got_anim

	; skip status text
	call CheckStatusText
	jr nz, .skip_status_text

	push de
	call StdBattleTextbox
	pop de

.skip_status_text
	xor a
	ld [wNumHits], a
	call Call_PlayBattleAnim_OnlyIfVisible
	call GetSixteenthMaxHP
	ld de, wPlayerToxicCount
	ldh a, [hBattleTurn]
	and a
	jr z, .check_toxic
	ld de, wEnemyToxicCount
.check_toxic

	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVar
	bit SUBSTATUS_TOXIC, a
	jr z, .did_toxic
	call GetSixteenthMaxHP
	ld a, [de]
	inc a
	ld [de], a
	ld hl, 0
.add
	add hl, bc
	dec a
	jr nz, .add
	ld b, h
	ld c, l
.did_toxic

	call SubtractHPFromUser
.did_psn_brn

	call HasUserFainted
	jmp z, .fainted

	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	bit SUBSTATUS_LEECH_SEED, [hl]
	jr z, .not_seeded

	; the seed's receiver (the opponent) has fainted: no drain, animation,
	; healing or text (and never put HP back on a fainted mon)
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyMonHP
	jr z, .got_seed_receiver
	ld hl, wBattleMonHP
.got_seed_receiver
	ld a, [hli]
	or [hl]
	jr z, .not_seeded

	call SwitchTurnCore
	xor a
	ld [wNumHits], a
	ld de, ANIM_SAP
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	call z, Call_PlayBattleAnim_OnlyIfVisible
	call SwitchTurnCore

	call GetEighthMaxHP
	call SubtractHPFromUser
	ld a, $1
	ldh [hBGMapMode], a
	call RestoreHP

	call CheckStatusText
	jr nz, .not_seeded
	ld hl, LeechSeedSapsText
	call StdBattleTextbox

.not_seeded
	call HasUserFainted
	jmp z, .fainted

	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	bit SUBSTATUS_NIGHTMARE, [hl]
	jr nz, .nightmare

; =============================
; ==== Ability: Bad Dreams ====
; =============================
	call GetOpposingMon
	ld hl, BadDreamsPokemon
	call IsInSpeciesList
	jr nc, .not_nightmare

.check_if_asleep
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	and SLP_MASK
	jr z, .not_nightmare

	; Bad Dreams belongs to the other side's mon: its popup, once each time
	; that mon is sent out (none of it if Neutralizing Gas suppresses it)
	ldh a, [hBattleTurn]
	xor 1
	ShowOncePerSendOutPopupOnSide SEND_OUT_POPUP_BAD_DREAMS, BadDreamsText, KEEP
	jr c, .not_nightmare
.nightmare
.in_night_mare
	xor a
	ld [wNumHits], a
	ld de, ANIM_IN_NIGHTMARE
	call Call_PlayBattleAnim_OnlyIfVisible
	call GetEighthMaxHP ; Nightmare now does 1/8 max HP for balance
	call SubtractHPFromUser
	ld hl, HasANightmareText
	call StdBattleTextbox

.not_nightmare
	call HasUserFainted
	jr z, .fainted

	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	bit SUBSTATUS_CURSE, [hl]
	jr z, .not_cursed

; magic guard pokemon take no residual curse damage
    call GetCurrentMon
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	jr c, .not_cursed

	xor a
	ld [wNumHits], a
	ld de, ANIM_IN_NIGHTMARE
	call Call_PlayBattleAnim_OnlyIfVisible
	call GetQuarterMaxHP
	call SubtractHPFromUser
	ld hl, HurtByCurseText
	call StdBattleTextbox

.not_cursed
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .check_fainted
	ld hl, wEnemyMonHP

.check_fainted
	ld a, [hli]
	or [hl]
	ret nz

.fainted
	call RefreshBattleHuds
	xor a
	ret

BadDreamsText: db "Bad Dreams@"

BadDreamsPokemon:
INCLUDE "data/abilities/status_abilities/bad_dreams_mons.asm"

SwitchCoreItemCueAnim:
; ItemCueAnim for the acting side's item
	call SwitchTurnCore
	call ItemCueAnim
	jr SwitchTurnCore

SwitchCoreItemRecoveryAnim:
	call SwitchTurnCore
	call ItemRecoveryAnim
	; fallthrough

SwitchTurnCore:
	ldh a, [hBattleTurn]
	xor 1
	ldh [hBattleTurn], a
	ret

SubtractHPFromTarget:
	call SubtractHP
	jmp UpdateHPBar

SubtractHPFromUser:
; Subtract HP from mon
	call SubtractHP
	jmp UpdateHPBarBattleHuds

SubtractHP:
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyMonHP
.ok
	inc hl
	ld a, [hl]
	ld [wHPBuffer2], a
	sub c
	ld [hld], a
	ld [wHPBuffer3], a
	ld a, [hl]
	ld [wHPBuffer2 + 1], a
	sbc b
	ld [hl], a
	ld [wHPBuffer3 + 1], a
	ret nc

	ld a, [wHPBuffer2]
	ld c, a
	ld a, [wHPBuffer2 + 1]
	ld b, a
	xor a
	ld [hli], a
	ld [hl], a
	ld [wHPBuffer3], a
	ld [wHPBuffer3 + 1], a
	ret

GetSixteenthMaxHP:
	call GetQuarterMaxHP
; quarter result
	srl c
	srl c
; at least 1
	ld a, c
	and a
	ret nz
	inc c
	ret

GetTenthMaxHP:
; output: bc
	call GetMaxHP

	ld a, b
	ldh [hDividend + 0], a
	ld a, c
	ldh [hDividend + 1], a

	ld a, 10
	ldh [hDivisor], a
	ld b, 2
	call Divide

	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a

	; ensure at least 1
	ld a, b
	or c
	ret nz
	inc c
	ret

GetEighthMaxHP:
; output: bc
	call GetQuarterMaxHP
; assumes nothing can have 1024 or more hp
; halve result
	srl c
; at least 1
	ld a, c
	and a
	ret nz
	inc c
	ret

GetQuarterMaxHP:
; output: bc
	call GetMaxHP

; quarter result
	srl b
	rr c
	srl b
	rr c

; assumes nothing can have 1024 or more hp
; at least 1
	ld a, c
	and a
	ret nz
	inc c
	ret

GetHalfMaxHP:
; output: bc
	call GetMaxHP

; halve result
	srl b
	rr c

; at least 1
	ld a, c
	or b
	ret nz
	inc c
	ret

GetThirdMaxHP:
; Assumes HP<768
	call GetMaxHP
	xor a
	inc b
.loop
	dec b
	inc a
	dec bc
	dec bc
	dec bc
	inc b
	jr nz, .loop
	dec a
	ld c, a
	ret nz
	inc c
	ret
	
GetTwoThirdsMaxHP: ; 2/3 Max HP
    ; outputs bc from GetThirdMaxHP
    call GetThirdMaxHP
    sla c  ; Multiply by 2
    rl b
    ret

GetMaxHP:
; output: bc, wHPBuffer1

	ld hl, wBattleMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyMonMaxHP
.ok
	ld a, [hli]
	ld [wHPBuffer1 + 1], a
	ld b, a

	ld a, [hl]
	ld [wHPBuffer1], a
	ld c, a
	ret

RestoreHP:
	ld hl, wEnemyMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wBattleMonMaxHP
.ok
	ld a, [hli]
	ld [wHPBuffer1 + 1], a
	ld a, [hld]
	ld [wHPBuffer1], a
	dec hl
	ld a, [hl]
	ld [wHPBuffer2], a
	add c
	ld [hld], a
	ld [wHPBuffer3], a
	ld a, [hl]
	ld [wHPBuffer2 + 1], a
	adc b
	ld [hli], a
	ld [wHPBuffer3 + 1], a

	ld a, [wHPBuffer1]
	ld c, a
	ld a, [hld]
	sub c
	ld a, [wHPBuffer1 + 1]
	ld b, a
	ld a, [hl]
	sbc b
	jr c, .overflow
	ld a, b
	ld [hli], a
	ld [wHPBuffer3 + 1], a
	ld a, c
	ld [hl], a
	ld [wHPBuffer3], a
.overflow

	call SwitchTurnCore
	call UpdateHPBarBattleHuds
	jmp SwitchTurnCore

UpdateHPBarBattleHuds:
	call UpdateHPBar
	jmp UpdateBattleHuds

UpdateHPBar:
	hlcoord 10, 9
	ldh a, [hBattleTurn]
	and a
	ld a, 1
	jr z, .ok
	hlcoord 2, 2
	xor a
.ok
	push bc
	ld [wWhichHPBar], a
	predef AnimateHPBar
	pop bc
	ret

HandleEnemyMonFaint:
	call FaintEnemyPokemon
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	call z, FaintYourPokemon
	xor a
	ld [wWhichMonFaintedFirst], a
	call UpdateBattleStateAndExperienceAfterEnemyFaint
	call CheckPlayerPartyForFitMon
	ld a, d
	and a
	jmp z, LostBattle

	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	call nz, UpdatePlayerHUD

	ld a, $1
	ldh [hBGMapMode], a

	ld a, [wBattleMode]
	dec a
	jr nz, .trainer

	call TryDropWildItem
	ld a, 1
	ld [wBattleEnded], a
	ret

.trainer
	call CheckEnemyTrainerDefeated
	jmp z, WinTrainerBattle

	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	jr nz, .player_mon_not_fainted

	call AskUseNextPokemon
	jr nc, .dont_flee

	ld a, 1
	ld [wBattleEnded], a
	ret

.dont_flee
	call ForcePlayerMonChoice

	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	call HandleEnemySwitch
	jmp z, WildFled_EnemyFled_LinkBattleCanceled
	jr DoubleSwitch

.player_mon_not_fainted
	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	call HandleEnemySwitch
	jmp z, WildFled_EnemyFled_LinkBattleCanceled
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

DoubleSwitch:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .player_1
	call ClearSprites
	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox
	call PlayerPartyMonEntrance
	ld a, $1
	call EnemyPartyMonEntrance
	jr .done

.player_1
	ld a, [wCurPartyMon]
	push af
	ld a, $1
	call EnemyPartyMonEntrance
	call ClearSprites
	call LoadTilemapToTempTilemap
	pop af
	ld [wCurPartyMon], a
	call PlayerPartyMonEntrance

.done
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

UpdateBattleStateAndExperienceAfterEnemyFaint:
	call UpdateBattleMonInParty
	ld a, [wBattleMode]
	dec a
	jr z, .wild
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	xor a
	ld [hli], a
	ld [hl], a

.wild
	ld hl, wPlayerSubStatus3
	res SUBSTATUS_IN_LOOP, [hl]
	xor a
	ld hl, wEnemyDamageTaken
	ld [hli], a
	ld [hl], a
	call NewEnemyMonStatus
	call BreakAttraction
	ld a, [wBattleMode]
	dec a
	jr nz, .trainer

.wild2
	farcall DexTrackerKO
	call StopDangerSound
	ld a, $1
	ld [wBattleLowHealthAlarm], a

.trainer
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	jr nz, .player_mon_did_not_faint
	ld a, [wWhichMonFaintedFirst]
	and a
	call z, UpdateFaintedPlayerMon

.player_mon_did_not_faint
	call CheckPlayerPartyForFitMon
	ld a, d
	and a
	ret z
	ld a, [wBattleMode]
	dec a
	call z, PlayVictoryMusic
	call EmptyBattleTextbox_LoadTilemapToTempTilemap
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	ld [wBattleResult], a ; WIN
	; fallthrough

ApplyExperienceAfterEnemyCaught:
	; Preserve bits of non-fainted participants
	xor a
	ld[wExpShare], a
	ld[wExpShareText], a
	ld a, [wBattleParticipantsNotFainted]
	ld d, a
	push de
	call GiveExperiencePoints
	pop de
	; If Exp. Share is ON, give 50% EXP to non-participants
	ld a, 1
	ld[wExpShare], a
	ld a, [wExpShareToggle]
	and a
	ret z
	ld hl, wEnemyMonBaseExp

; Note: Exp Share
; gives 1/2 exp to all non-participating Pokemon
; until all 8 Johto badges are obtained
; then gives full exp to all

	ld a, [wJohtoBadges]
	inc a ; all 8 badges = $ff
	jr z, .continue

	; havling experience points in done here
	srl [hl]

.continue
	ld a, [wBattleParticipantsNotFainted]
	push af
	ld a, d
	xor %00111111
	ld [wBattleParticipantsNotFainted], a

	call GiveExperiencePoints
	pop af
	ld [wBattleParticipantsNotFainted], a
	ret

StopDangerSound:
	xor a
	ld [wLowHealthAlarm], a
	ret

FaintYourPokemon:
	farcall LoadPlayerFaintIcon
	call WaitBGMap

	; The foe's knock-out ability (also when this mon fainted on its own turn:
	; recoil, poison, Spikes...)
	ldh a, [hBattleTurn]
	push af
	ld a, 1 ; (the enemy's, whichever side's turn it is)
	ldh [hBattleTurn], a
	farcall KOBoost
	pop af
	ldh [hBattleTurn], a

	call StopDangerSound
	call WaitSFX

	; plays player mon's cry when fainting
	ld a, $f0
	ld [wCryTracks], a
	ld a, [wBattleMonSpecies]
	call PlayStereoCry

	ld de, SFX_KINESIS
	call PlaySFX	
	call PlayerMonFaintedAnimation
	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox

	; Skip player mon fainted text
	call CheckIntrosOutros
	jr nz, .replay_cry

	ld hl, BattleText_MonFainted
	call StdBattleTextbox

.replay_cry
	jmp ReplayEnemyCry

FaintEnemyPokemon:
	farcall LoadEnemyFaintIcon
	call WaitBGMap

	; The foe's knock-out ability (also when this mon fainted on its own turn:
	; recoil, poison, Spikes...)
	ldh a, [hBattleTurn]
	push af
	xor a ; (the player's, whichever side's turn it is)
	ldh [hBattleTurn], a
	farcall KOBoost
	pop af
	ldh [hBattleTurn], a

	call WaitSFX

	; plays enemy mon's cry when fainting
	ld a, $f
	ld [wCryTracks], a
	ld a, [wTempEnemyMonSpecies]
	call PlayStereoCry

	ld de, SFX_KINESIS
	call PlaySFX
	call EnemyMonFaintedAnimation
	ld de, SFX_FAINT
	call PlaySFX
	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox

	; Skip foe mon fainted text
	call CheckIntrosOutros
	ret nz

	ld hl, BattleText_EnemyMonFainted
	jmp StdBattleTextbox

CheckEnemyTrainerDefeated:
	ld a, [wOTPartyCount]
	ld b, a
	xor a
	ld hl, wOTPartyMon1HP
	ld de, PARTYMON_STRUCT_LENGTH

.loop
	or [hl]
	inc hl
	or [hl]
	dec hl
	add hl, de
	dec b
	jr nz, .loop

	and a
	ret

HandleEnemySwitch:
	ld hl, wEnemyHPPal
	ld e, HP_BAR_LENGTH_PX
	call UpdateHPPal
	call WaitBGMap
	farcall EnemySwitch_TrainerHud
	ld a, [wLinkMode]
	and a
	jr z, .not_linked

	call LinkBattleSendReceiveAction
	ld a, [wBattleAction]
	cp BATTLEACTION_FORFEIT
	ret z

	call SafeLoadTempTilemapToTilemap

.not_linked
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	ld a, $0
	jr nz, EnemyPartyMonEntrance
	inc a
	ret

EnemyPartyMonEntrance:
	push af
	xor a
	ld [wEnemySwitchMonIndex], a
	call NewEnemyMonStatus
	call ResetEnemyStatLevels
	call BreakAttraction
	pop af
	and a
	jr nz, .set
	call EnemySwitch
	jr .done_switch

.set
	call EnemySwitch_SetMode
.done_switch
	call ResetBattleParticipants
	call SetEnemyTurn
	call SpikesDamage
	xor a
	ld [wEnemyMoveStruct + MOVE_ANIM], a
	ld [wBattlePlayerAction], a
	inc a
	ret

WinTrainerBattle:
; Player won the battle
	call StopDangerSound
	ld a, $1
	ld [wBattleLowHealthAlarm], a
	ld [wBattleEnded], a
	ld a, [wLinkMode]
	and a
	ld a, b
	call z, PlayVictoryMusic

	; Skip trainer was defeated battle text
	call CheckIntrosOutros
	jr nz, .skip_victory_text

	call _Battle_GetTrainerName

	call IsPluralTrainer
	ld hl, BattleText_PluralEnemyWereDefeated
	jr z, .got_defeat_phrase
	ld hl, BattleText_EnemyWasDefeated
.got_defeat_phrase:
	call StdBattleTextbox

.skip_victory_text
	ld a, [wLinkMode]
	and a
	ret nz

	ld a, [wInBattleTowerBattle]
	bit 0, a
	jr nz, .battle_tower

	call BattleWinSlideInEnemyTrainerFrontpic
	; (no heal here: the Grand Gauntlet and Battle Plaza scripts heal)
	call PrintWinLossText

; Don't show money award text if base reward = 0
	ld a, [wEnemyTrainerBaseReward]
	and a
	ret z

	; check if in battle plaza and
	; do not award money in battle plaza
    ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	cp LANDMARK_BATTLE_PLAZA
    ret z

	jr .give_money

.battle_tower
	call BattleWinSlideInEnemyTrainerFrontpic
	call EmptyBattleTextbox
	ld c, BATTLETOWERTEXT_LOSS_TEXT
	call PrintBattleTowerOrCustomText
	call WaitPressAorB_BlinkCursor
	ld hl, wPayDayMoney
	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	ret nz
	call ClearTilemap
	jmp ClearBGPalettes

.give_money
; Rematch trainers give 1/4 of the money
	ld a, [wTrainerRematchReduced]
	and a
	jr z, .full_reward
	ld hl, wBattleReward
	srl [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]
	ld hl, wBattleReward
	srl [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]

.full_reward
	ld a, MOD_AMULET_COIN
	newfarcall CheckMod
	call nz, .DoubleReward
	call .CheckMaxedOutMomMoney
	push af
	ld a, FALSE
	jr nc, .okay
	ld a, [wMomSavingMoney]
	and MOM_SAVING_MONEY_MASK
	cp (1 << MOM_SAVING_SOME_MONEY_F) | (1 << MOM_SAVING_HALF_MONEY_F)
	jr nz, .okay
	inc a ; TRUE

.okay
	ld b, a
	ld c, 4
.loop
	ld a, b
	and a
	jr z, .loop2
	call .AddMoneyToMom
	dec c
	dec b
	jr .loop

.loop2
	ld a, c
	and a
	jr z, .done
	call .AddMoneyToWallet
	dec c
	jr .loop2

.done
	call .DoubleReward
	call .DoubleReward
	pop af
	jr nc, .KeepItAll
	ld a, [wMomSavingMoney]
	and MOM_SAVING_MONEY_MASK
	jr z, .KeepItAll
	ld hl, .SentToMomTexts
	dec a
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp StdBattleTextbox

.KeepItAll:
	ld hl, GotMoneyForWinningText
	jmp StdBattleTextbox

.AddMoneyToMom:
	push bc
	ld hl, wBattleReward + 2
	ld de, wMomsMoney + 2
	call AddBattleMoneyToAccount
	pop bc
	ret

.AddMoneyToWallet:
	push bc
	ld hl, wBattleReward + 2
	ld de, wMoney + 2
	call AddBattleMoneyToAccount
	pop bc
	ret

.DoubleReward:
	ld hl, wBattleReward + 2
	; fallthrough
.DoubleMoney:
; double the 3-byte amount ending at hl, capped at $ffffff
	sla [hl]
	dec hl
	rl [hl]
	dec hl
	rl [hl]
	ret nc
	ld a, $ff
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

.SentToMomTexts:
; entries correspond to MOM_SAVING_* constants
	dw SentSomeToMomText
	dw SentHalfToMomText
	dw SentAllToMomText

.CheckMaxedOutMomMoney:
	ld hl, wMomsMoney + 2
	ld a, [hld]
	cp LOW(MAX_MONEY)
	ld a, [hld]
	sbc HIGH(MAX_MONEY) ; mid
	ld a, [hl]
	sbc HIGH(MAX_MONEY >> 8)
	ret

CheckPayDay::
; After a won battle, pick up the coins Pay Day scattered (doubled by the
; Amulet Coin mod, as the reward is).
	ld hl, wPayDayMoney
	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	ret z
	ld a, MOD_AMULET_COIN
	newfarcall CheckMod
	call nz, WinTrainerBattle.DoubleMoney ; hl = wPayDayMoney + 2
	ld hl, wPayDayMoney + 2
	ld de, wMoney + 2
	call AddBattleMoneyToAccount
	ld hl, BattleText_PlayerPickedUpPayDayMoney
	jmp StdBattleTextbox

AddBattleMoneyToAccount:
	ld c, 3
	and a
	push de
	push hl
	push bc
	ld b, h
	ld c, l
	pop bc
	pop hl
.loop
	ld a, [de]
	adc [hl]
	ld [de], a
	dec de
	dec hl
	dec c
	jr nz, .loop
	pop hl
	ld a, [hld]
	cp LOW(MAX_MONEY)
	ld a, [hld]
	sbc HIGH(MAX_MONEY) ; mid
	ld a, [hl]
	sbc HIGH(MAX_MONEY >> 8)
	ret c
	ld [hl], HIGH(MAX_MONEY >> 8)
	inc hl
	ld [hl], HIGH(MAX_MONEY) ; mid
	inc hl
	ld [hl], LOW(MAX_MONEY)
	ret

PlayVictoryMusic:
	push de
	ld e, MUSIC_NONE
	call PlayMusic
	call DelayFrame
	ld e, MUSIC_WILD_VICTORY
	ld a, [wBattleMode]
	dec a
	jr nz, .trainer_victory
	ld hl, wPayDayMoney
	ld a, [hli]
	or [hl]
	jr nz, .play_music
	ld a, [wBattleParticipantsNotFainted]
	and a
	jr z, .lost
	jr .play_music

.trainer_victory
	ld e, MUSIC_GYM_VICTORY
	call IsBossTrainer
	jr c, .play_music
	ld e, MUSIC_TRAINER_VICTORY

.play_music
	call PlayMusic

.lost
	pop de
	ret

IsKantoGymLeader:
	ld hl, KantoGymLeaders
	jr IsBossTrainerCommon

IsGymLeader:
	ld hl, GymLeaders
	jr IsBossTrainerCommon

IsBossTrainer:
	ld hl, BossTrainers
IsBossTrainerCommon:
	push de
	ld a, [wOtherTrainerClass]
	call IsInByteArray
	pop de
	ret

INCLUDE "data/trainers/leaders.asm"

IsPluralTrainer:
; return z for plural trainers
	ld a, [wOtherTrainerClass]
	cp TWINS
	ret

HandlePlayerMonFaint:
	call FaintYourPokemon
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	call z, FaintEnemyPokemon
	ld a, $1
	ld [wWhichMonFaintedFirst], a
	call UpdateFaintedPlayerMon
	call CheckPlayerPartyForFitMon
	ld a, d
	and a
	jmp z, LostBattle
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	jr nz, .notfainted
	call UpdateBattleStateAndExperienceAfterEnemyFaint
	ld a, [wBattleMode]
	dec a
	jr nz, .trainer

	ld a, $1
	ld [wBattleEnded], a
	ret

.trainer
	call CheckEnemyTrainerDefeated
	jmp z, WinTrainerBattle

.notfainted
	call AskUseNextPokemon
	jr nc, .switch
	ld a, $1
	ld [wBattleEnded], a
	ret

.switch
	call ForcePlayerMonChoice
	ld a, c
	and a
	ret nz
	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	call HandleEnemySwitch
	jmp z, WildFled_EnemyFled_LinkBattleCanceled
	jmp DoubleSwitch

UpdateFaintedPlayerMon:
	ld a, [wCurBattleMon]
	ld c, a
	ld hl, wBattleParticipantsNotFainted
	ld b, RESET_FLAG
	predef SmallFarFlagAction
	ld hl, wEnemySubStatus3
	res SUBSTATUS_IN_LOOP, [hl]
	xor a
	ld [wLowHealthAlarm], a
	ld hl, wPlayerDamageTaken
	ld [hli], a
	ld [hl], a
	ld [wBattleMonStatus], a
	call UpdateBattleMonInParty
	ld c, HAPPINESS_FAINTED
	; If TheirLevel > (YourLevel + 30), use a different parameter
	ld a, [wBattleMonLevel]
	add 30
	ld b, a
	ld a, [wEnemyMonLevel]
	cp b
	jr c, .got_param
	ld c, HAPPINESS_BEATENBYSTRONGFOE

.got_param
	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	callfar ChangeHappiness
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add LOSE
	ld [wBattleResult], a
	ld a, [wWhichMonFaintedFirst]
	and a
	ret

AskUseNextPokemon:
	call EmptyBattleTextbox_LoadTilemapToTempTilemap
; We don't need to be here if we're in a Trainer battle,
; as that decision is made for us.
	ld a, [wBattleMode]
	and a
	dec a
	ret nz

	ld hl, BattleText_UseNextMon
	call StdBattleTextbox
	farcall AutoWild_StartFaint
.loop
	lb bc, 1, 7
	call PlaceYesNoBox
	ld a, [wMenuCursorY]
	jr c, .pressed_b
	and a
	ret

.pressed_b
	ld a, [wMenuCursorY]
	cp $1 ; YES
	jr z, .loop
	ld hl, wPartyMon1Speed
	ld de, wEnemyMonSpeed
	jmp TryToRunAwayFromBattle

ForcePlayerMonChoice:
	call EmptyBattleTextbox
	call LoadStandardMenuHeader
	call SetUpBattlePartyMenu
	call ForcePickPartyMonInBattle
	ld a, [wLinkMode]
	and a
	jr z, .skip_link
	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	call LinkBattleSendReceiveAction

.skip_link
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	jr nz, .send_out_pokemon

	call ClearSprites
	call ClearBGPalettes
	call _LoadHPBar
	call ExitMenu
	call LoadTilemapToTempTilemap
	call WaitBGMap
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	xor a
	ld c, a
	ret

.send_out_pokemon
	call ClearSprites
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call AddBattleParticipant
	call InitBattleMon
	call ResetPlayerStatLevels
	call ClearPalettes
	call DelayFrame
	call _LoadHPBar
	call CloseWindow
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	call SendOutMonText
	call NewBattleMonStatus_Etc
	call SetPlayerTurn
	call SpikesDamage
	ld a, $1
	and a
	ld c, a
	ret

PlayerPartyMonEntrance:
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call AddBattleParticipant
	call InitBattleMon_Etc
	call SetPlayerTurn
	jmp SpikesDamage

SetUpBattlePartyMenu:
	call ClearBGPalettes
SetUpBattlePartyMenu_Loop: ; switch to fullscreen menu?
	farcall LoadPartyMenuGFX
	farcall InitPartyMenuWithCancel
	farcall InitPartyMenuBGPal7
	farjp InitPartyMenuGFX

JumpToPartyMenuAndPrintText:
	farcall WritePartyMenuTilemap
	farcall PlacePartyMenuText
	call WaitBGMap
	call SetDefaultBGPAndOBP
	jmp DelayFrame

BattleMenuPKMN_ReturnFromStats_Forced:
	call Battle_StatsScreen
	call ExitMenu
	call LoadStandardMenuHeader
	call ClearBGPalettes
.setup
	call SetUpBattlePartyMenu_Loop
	; fallthrough

PickPartyMonInBattle:
.loop
	ld a, PARTYMENUACTION_SWITCH ; Which PKMN?
	ld [wPartyMenuActionText], a
	call JumpToPartyMenuAndPrintText
	farcall PartyMenuSelect
	ret c
	call CheckIfCurPartyMonIsFitToFight
	jr z, .loop

.submenu_loop
	farcall FreezeMonIcons
	farcall BattleMonMenu
	jr c, BattleMenuPKMN_ReturnFromStats_Forced.setup

	call PlaceHollowCursor
	ld a, [wMenuCursorY]
	cp $1 ; Switch
	ret z ; No need for xor a.
	
	cp $2 ; Stats
	jr z, BattleMenuPKMN_ReturnFromStats_Forced

	cp $3 ; Moves
	jr z, .check_moves

	cp $4 ; Cancel
	jr z, BattleMenuPKMN_ReturnFromStats_Forced.setup
	jr .submenu_loop

.check_moves
	farcall ManagePokemonMoves
	farcall ReloadBattleStatusIconTiles
	jr BattleMenuPKMN_ReturnFromStats_Forced.setup

SwitchMonAlreadyOut:
	ld hl, wCurBattleMon
	ld a, [wCurPartyMon]
	cp [hl]
	jr nz, .notout

	ld hl, BattleText_MonIsAlreadyOut
	call StdBattleTextbox
	scf
	ret

.notout
	xor a
	ret

ForcePickPartyMonInBattle:
; Can't back out.

.pick
	call PickPartyMonInBattle
	ret nc

	ld de, SFX_WRONG
	call PlaySFX
	call WaitSFX
	jr .pick

ForcePickSwitchMonInBattle:
; Can't back out.

.pick
	call ForcePickPartyMonInBattle
	call SwitchMonAlreadyOut
	jr c, .pick

	xor a
	ret

PrintBattleTowerOrCustomText:
; Tower trainers speak; Dueling Book opponents have no speech data.
	ld a, [wInBattleTowerBattle]
	bit CUSTOM_TEAM_BATTLE_F, a
	jr nz, .custom
	farjp BattleTowerText

.custom
	ld hl, .WonText
	ld a, c
	cp BATTLETOWERTEXT_LOSS_TEXT ; the player won
	jr z, .print
	ld hl, .LostText
.print
	bccoord 1, 14
	jmp PrintTextboxTextAt

.WonText:
	text "You won!"
	done

.LostText:
	text "You lost."
	done

LostBattle:
	ld a, 1
	ld [wBattleEnded], a
	call ShowFoeMonsRemainingOnLoss

	ld a, [wInBattleTowerBattle]
	bit 0, a
	jr nz, .battle_tower

	ld a, [wBattleType]
	cp BATTLETYPE_CANLOSE
	jr nz, .not_canlose

; Remove the enemy from the screen.
	call LossSlideInEnemyTrainer

	jmp PrintWinLossText

.battle_tower
; Remove the enemy from the screen.
	call LossSlideInEnemyTrainer

	call EmptyBattleTextbox
	ld c, BATTLETOWERTEXT_WIN_TEXT
	call PrintBattleTowerOrCustomText
	call WaitPressAorB_BlinkCursor
	call ClearTilemap
	jmp ClearBGPalettes

.not_canlose
	ld a, [wLinkMode]
	and a
	jr nz, .LostLinkBattle

; trainers with something to say about winning says it before the whiteout
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .no_loss_text
	ld hl, wLossTextPointer
	ld a, [hli]
	or [hl]
	jr z, .no_loss_text

; remove the enemy from the screen and bring in the trainer.
	call LossSlideInEnemyTrainer
	call PrintWinLossText

.no_loss_text
; Grayscale
	ld b, SCGB_BATTLE_GRAYSCALE
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	jr .end

.LostLinkBattle:
	call CheckEnemyTrainerDefeated
	jr nz, .not_tied
	ld hl, TiedAgainstText
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add DRAW
	ld [wBattleResult], a
	jr .text

.not_tied
	ld hl, LostAgainstText

.text
	call StdBattleTextbox

.end
	scf
	ret

ShowFoeMonsRemainingOnLoss:
; Show the foe's party balls over its HUD for 90 frames. They stay up
; through the trainer's slide-in and text. Ties show every ball fainted.
	ld a, [wBattleMode]
	dec a
	ret z ; wild
	call UpdateEnemyMonInParty
	farcall EnemySwitch_TrainerHud
; Clear the mon's name, level and HP bar, keeping the balls' bracket.
	hlcoord 1, 0
	lb bc, 2, 11
	call ClearBox
	hlcoord 2, 2
	lb bc, 1, 10
	call ClearBox
	ld a, 1
	ldh [hBGMapMode], a
	ld c, 90
	jmp DelayFrames

LossSlideInEnemyTrainer:
; Remove the enemy's pic, keeping the party balls' HUD, and bring in the trainer.
	hlcoord 12, 0
	lb bc, 8, 8
	call ClearBox
	jmp BattleWinSlideInEnemyTrainerFrontpic

EnemyMonFaintedAnimation:
	hlcoord 12, 5
	decoord 12, 6
	jr MonFaintedAnimation

PlayerMonFaintedAnimation:
	hlcoord 1, 10
	decoord 1, 11
	; fallthrough

MonFaintedAnimation:
	ld a, [wJoypadDisable]
	push af
	set JOYPAD_DISABLE_MON_FAINT_F, a
	ld [wJoypadDisable], a

	ld b, 7

.OuterLoop:
	push bc
	push de
	push hl
	ld b, 6

.InnerLoop:
	push bc
	push hl
	push de
	ld bc, 7
	call CopyBytes
	pop de
	pop hl
	ld bc, -SCREEN_WIDTH
	add hl, bc
	push hl
	ld h, d
	ld l, e
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	pop bc
	dec b
	jr nz, .InnerLoop

	ld bc, 20
	add hl, bc
	ld de, .Spaces
	call PlaceString
	ld c, 2
	call DelayFrames
	pop hl
	pop de
	pop bc
	dec b
	jr nz, .OuterLoop

	pop af
	ld [wJoypadDisable], a
	ret

.Spaces:
	db "       @"

SlideBattlePicOut:
	ldh [hMapObjectIndex], a
	ld c, a
.loop
	push bc
	push hl
	ld b, $7
.loop2
	push hl
	call .DoFrame
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .loop2
	ld c, 2
	call DelayFrames
	pop hl
	pop bc
	dec c
	jr nz, .loop
	ret

.DoFrame:
	ldh a, [hMapObjectIndex]
	ld c, a
	cp $8
	jr nz, .back
.forward
	ld a, [hli]
	ld [hld], a
	dec hl
	dec c
	jr nz, .forward
	ret

.back
	ld a, [hld]
	ld [hli], a
	inc hl
	dec c
	jr nz, .back
	ret

EnemyUTurnSwitch:
	farcall FindForcedReplacementInOTParty
	; 'b' contains the PartyNr of the mon the AI will switch to
	ld a, b
	inc a
	ld [wEnemySwitchMonIndex], a
	; fallthrough

ForceEnemySwitch:
	call ResetEnemyBattleVars
	ld a, [wEnemySwitchMonIndex]
	dec a
	ld b, a
	call LoadEnemyMonToSwitchTo
	call ClearEnemyMonBox
	call NewEnemyMonStatus
	call ResetEnemyStatLevels
	call ShowSetEnemyMonAndSendOutAnimation
	call BreakAttraction
	jmp ResetBattleParticipants

EnemySwitch:
	call CheckWhetherToAskSwitch
	jr nc, EnemySwitch_SetMode
	; Shift Mode
	call ResetEnemyBattleVars
	call CheckWhetherSwitchmonIsPredetermined
	jr c, .skip
	farcall FindForcedReplacementInOTParty
.skip
	; 'b' contains the PartyNr of the mon the AI will switch to
	call LoadEnemyMonToSwitchTo
	push af
	call ClearEnemyMonBox
	call ShowBattleTextEnemySentOut

	; Skip ShowBattleTextEnemySentOut text
	call CheckIntrosOutros
	call z, ShowSetEnemyMonAndSendOutAnimation

.skip2
	pop af
	ret c
	; If we're here, then we're switching too
	xor a
	ld [wBattleParticipantsNotFainted], a
	ld [wBattleParticipantsIncludingFainted], a
	ld [wBattlePlayerAction], a
	inc a
	ld [wEnemyIsSwitching], a
	call LoadTilemapToTempTilemap
	jmp PlayerSwitch

EnemySwitch_SetMode:
	call ResetEnemyBattleVars
	call CheckWhetherSwitchmonIsPredetermined
	jr c, .skip
	farcall FindForcedReplacementInOTParty
.skip
	; 'b' contains the PartyNr of the mon the AI will switch to
	call LoadEnemyMonToSwitchTo
	ld a, 1
	ld [wEnemyIsSwitching], a
	call ClearEnemyMonBox
	call CheckDialogueMode

	; Skip ShowBattleTextEnemySentOut text
	call CheckIntrosOutros
	call z, ShowBattleTextEnemySentOut

.send_out_animation
	jmp ShowSetEnemyMonAndSendOutAnimation

CheckWhetherSwitchmonIsPredetermined:
; returns the enemy switchmon index in b, or
; returns carry if the index is not yet determined.
	ld a, [wLinkMode]
	and a
	jr z, .not_linked

	ld a, [wBattleAction]
	sub BATTLEACTION_SWITCH1
	ld b, a
	jr .return_carry

.not_linked
	ld a, [wEnemySwitchMonIndex]
	and a
	jr z, .check_wBattleHasJustStarted

	dec a
	ld b, a
	jr .return_carry

.check_wBattleHasJustStarted
	ld a, [wBattleHasJustStarted]
	and a
	ld b, 0
	jr nz, .return_carry

	and a
	ret

.return_carry
	scf
	ret

ResetEnemyBattleVars:
; and draw empty Textbox
	xor a
	ld [wLastPlayerCounterMove], a
	ld [wLastEnemyCounterMove], a
	ld [wLastEnemyMove], a
	ld [wCurEnemyMove], a
	ld [wPlayerWrapCount], a
	hlcoord 18, 0
	ld a, 8
	call SlideBattlePicOut
	call EmptyBattleTextbox
	jmp LoadStandardMenuHeader

ResetBattleParticipants:
	xor a
	ld [wBattleParticipantsNotFainted], a
	ld [wBattleParticipantsIncludingFainted], a
AddBattleParticipant:
	ld a, [wCurBattleMon]
	ld c, a
	ld hl, wBattleParticipantsNotFainted
	ld b, SET_FLAG
	push bc
	predef SmallFarFlagAction
	pop bc
	ld hl, wBattleParticipantsIncludingFainted
	predef_jump SmallFarFlagAction

LoadEnemyMonToSwitchTo:
	; 'b' contains the PartyNr of the mon the AI will switch to
	push bc
	farcall EnemyRegenerator ; the mon that's switching out
	farcall ResetEnemySendOutPopups ; the incoming mon's popups can show again
	pop bc
	ld a, b
	ld [wCurPartyMon], a
	ld hl, wOTPartyMon1Level
	call GetPartyLocation
	ld a, [hl]
	ld [wCurPartyLevel], a
	ld a, [wCurPartyMon]
	inc a
	ld hl, wOTPartyCount
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld [wTempEnemyMonSpecies], a
	ld [wCurPartySpecies], a
	; A new mon: LoadEnemyMon mustn't give it the transformed one's backup
	; DVs, nature and Hidden Power type (Roar or U-turn before NewEnemyMonStatus)
	ld hl, wEnemySubStatus5
	res SUBSTATUS_TRANSFORMED, [hl]
	call LoadEnemyMon
	; This slot has been committed to the send-out, including forced switches.
	ld a, [wCurOTMon]
	ld hl, wTrainerInfoSeenEnemyMons
	call AI_SetSlotBit
	call MaybePlayFinalPokemonMusic

	ld a, [wCurPartySpecies]
	cpspecies UNOWN
	jr nz, .skip_unown
	ld a, [wFirstUnownSeen]
	and a
	jr nz, .skip_unown
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
	ld a, [wUnownLetter]
	ld [wFirstUnownSeen], a
.skip_unown

	ld hl, wEnemyMonHP
	ld a, [hli]
	ld [wEnemyHPAtTimeOfPlayerSwitch], a
	ld a, [hl]
	ld [wEnemyHPAtTimeOfPlayerSwitch + 1], a
	ret

MaybePlayFinalPokemonMusic:
	push hl
	push de
	push bc
	push af

	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .done
	ld a, [wLinkMode]
	and a
	jr nz, .done
	ld a, [wOptions3]
	bit NO_MUSIC, a
	jr nz, .done
	; Keep the Music Player's chosen battle theme.
	ld a, [wPersistentBattleMusicOverride]
	ld b, a
	ld a, [wPersistentBattleMusicOverride + 1]
	or b
	jr nz, .done

	; Every Battle Tower opponent is eligible, regardless of trainer class
	ld a, [wInBattleTowerBattle]
	bit 0, a
	jr nz, .eligible

	; IsGymLeader includes both Johto and Kanto.
	; Other bosses keep their music
	call IsGymLeader
	jr c, .eligible
	ld a, [wOtherTrainerClass]
	ld hl, .AdditionalTrainerClasses
	call IsInByteArray
	jr nc, .done

.eligible
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	jr z, .done
	; Check the whole party: the last survivor need not occupy the last slot.
	farcall CheckAnyOtherAliveEnemyMons
	jr nz, .done

	; SFX and cries overwrite wMusicID, so use the music channel's ID.
	ld a, [wChannel1MusicID]
	cp MUSIC_FINAL_POKEMON_BW
	jr z, .done
	ld e, MUSIC_NONE
	call PlayMusic
	call DelayFrame
	ld e, MUSIC_FINAL_POKEMON_BW
	call PlayMusic
.done
	jmp PopAFBCDEHL

INCLUDE "data/music/final_pokemon_music.asm"

CheckWhetherToAskSwitch:
	ld a, [wBattleHasJustStarted]
	dec a
	jr z, .return_nc
	ld a, [wPartyCount]
	dec a
	jr z, .return_nc
	ld a, [wLinkMode]
	and a
	jr nz, .return_nc

	ld a, [wBattleMode]
	bit WILD_BATTLE, a

	jr nz, .return_nc
	ld a, [wCurPartyMon]
	push af
	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	farcall CheckCurPartyMonFainted
	pop bc
	ld a, b
	ld [wCurPartyMon], a
	jr c, .return_nc
	scf
	ret

.return_nc
	and a
	ret

ClearEnemyMonBox:
	xor a
	ldh [hBGMapMode], a
	call ExitMenu
	call ClearSprites
	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox
	call WaitBGMap
	jmp FinishBattleAnim

ShowBattleTextEnemySentOut:
	call _Battle_GetTrainerName
	ld hl, BattleText_EnemySentOut
	call StdBattleTextbox
	jmp WaitBGMap

ShowSetEnemyMonAndSendOutAnimation:
	ld a, [wTempEnemyMonSpecies]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	call GetBaseData
	ld a, OTPARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon
	call GetEnemyMonFrontpic

	xor a
	ld [wNumHits], a
	ld [wBattleAnimParam], a
	call SetEnemyTurn
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim

	call BattleCheckEnemyShininess
	jr nc, .not_shiny

	ld a, 1 ; shiny anim
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim

.not_shiny
	ld bc, wTempMonSpecies
	farcall CheckFaintedFrzSlp
	jr c, .skip_cry

	farcall CheckBattleScene
	jr c, .cry_no_anim

	hlcoord 12, 0
	lb de, $0, ANIM_MON_SLOW
	predef AnimateFrontpic
	jr .skip_cry

.cry_no_anim
	ld a, $f
	ld [wCryTracks], a
	ld a, [wTempEnemyMonSpecies]
	call PlayStereoCry

.skip_cry
	call UpdateEnemyHUD
	ld a, $1
	ldh [hBGMapMode], a
	; fallthrough

FinalPkmnQuote:
; A trainer with a quote for their last Pokemon: the Pokemon steps aside,
; the trainer comes on screen to say it, then leaves and the Pokemon returns
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	ret nz
	; the Intros & Outros option can turn this off
	call CheckIntrosOutros
	ret nz
	farcall GetFinalPkmnTextPointer
	ret nc
	push hl
	farcall CheckAnyOtherAliveEnemyMons
	pop hl
	ret nz

	push hl
	call EmptyBattleTextbox
	ld c, 20
	call DelayFrames
	hlcoord 18, 0
	ld a, 8
	call SlideBattlePicOut
	ld a, [wTempEnemyMonSpecies]
	push af
	call BattleWinSlideInEnemyTrainerFrontpic
	pop af
	ld [wTempEnemyMonSpecies], a
	pop de
	farcall PrintFinalPkmnText ; the quote is in final_text.asm's bank
	call EmptyBattleTextbox
	call WaitBGMap
	hlcoord 18, 0
	ld a, 8
	call SlideBattlePicOut
	ld c, 10
	call DelayFrames
	; fallthrough

FinalPkmnSlideInEnemyMonFrontpic:
	call FinishBattleAnim
	call GetEnemyMonFrontpic
	hlcoord 19, 0
	ld c, 0
.outer_loop
	inc c
	ld a, c
	cp 9
	ret z
	xor a
	ldh [hBGMapMode], a
	ldh [hBGMapThird], a
	ld d, 0
	push bc
	push hl
.inner_loop
	call .CopyColumn
	inc hl
	ld a, 7
	add d
	ld d, a
	dec c
	jr nz, .inner_loop
	ld a, $1
	ldh [hBGMapMode], a
	ld c, 4
	call DelayFrames
	pop hl
	pop bc
	dec hl
	jr .outer_loop

.CopyColumn:
	push hl
	push de
	push bc
	ld e, 7
.loop
	ld a, d
	cp 7 * 7
	jr c, .ok
	ld a, " "
.ok
	ld [hl], a
	ld bc, SCREEN_WIDTH
	add hl, bc
	inc d
	dec e
	jr nz, .loop
	jmp PopBCDEHL

ReplayEnemyCry:
; replay the foe's cry when its attack KO'd the player,
; with the music still playing
; wPlayerFaintedByEnemy is set by DoPlayerDamage and cleared here
	ld a, [wPlayerFaintedByEnemy]
	and a
	ret z
	xor a
	ld [wPlayerFaintedByEnemy], a

	; knockout flair option
	ld a, [wTextboxFlags]
	bit KNOCKOUT_FLAIR_F, a
	ret z

	; only trainer battles have a foe to replay the cry for
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	ret nz
	ld a, [wLinkMode]
	and a
	ret nz

	; the foe must still be standing
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	ret z

	; don't disturb a substitute or a minimized foe
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	ld a, [wEnemyMinimized]
	and a
	ret nz

	ldh a, [hBattleTurn]
	push af
	ld a, [wCurPartySpecies]
	push af
	ld a, [wCurSpecies]
	push af

	; animatefrontpic animates wcurpartyspecies, so point it at the foe
	ld a, [wEnemyMonSpecies]
	ld [wCurPartySpecies], a

	call WaitSFX

	farcall CheckBattleScene
	push af
	call nc, GetEnemyMonFrontpic
.skip_frontpic

	; start the cry without waiting. it normally sets wsfxpriority to mute
	; the music; clear that, so the music keeps playing underneath the cry.
	; (the master volume isn't lowered: NR50 is shared with the cry, which
	; came out at half volume)
	ld a, $f
	ld [wCryTracks], a
	ld a, [wEnemyMonSpecies]
	call PlayStereoCry2

	xor a
	ld [wSFXPriority], a

	pop af
	jr c, .finish

	; restore the battle palettes and attribute map first: the KO can come
	; right after a move animation or the faint sequence, and AnimateFrontpic
	; copies wAttrmap to the screen, so leftovers there tinted the foe (blue)
	call FinishBattleAnim

	; animate the frontpic with a script that doesn't start another cry
	hlcoord 12, 0
	lb de, $0, ANIM_MON_SLOW_NOCRY
	predef AnimateFrontpic

.finish
	ld a, $1
	ldh [hBGMapMode], a ; AnimateFrontpic leaves this cleared

	; wait for the cry to finish
	call WaitSFX

	pop af
	ld [wCurSpecies], a
	pop af
	ld [wCurPartySpecies], a
	pop af
	ldh [hBattleTurn], a
	ret

NewEnemyMonStatus:
	xor a
	ld [wLastPlayerCounterMove], a
	ld [wLastEnemyCounterMove], a
	ld [wLastEnemyMove], a
	ld hl, wEnemySubStatus1
rept 4
	ld [hli], a
endr
	ld [hl], a
	ld [wEnemyDisableCount], a
	ld [wEnemyProtectCount], a
	ld [wEnemyDisabledMove], a
	ld [wEnemyMinimized], a
	ld [wPlayerWrapCount], a
	ld [wEnemyWrapCount], a
	ld [wEnemyTurnsTaken], a
	ld [wEnemyTauntCount], a
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_CANT_RUN, [hl]
	ret

ResetEnemyStatLevels:
	ld a, BASE_STAT_LEVEL
	ld b, NUM_LEVEL_STATS
	ld hl, wEnemyStatLevels
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ret

CheckPlayerPartyForFitMon:
; Has the player any mon in his Party that can fight?
	ld a, [wPartyCount]
	ld e, a
	xor a
	ld hl, wPartyMon1HP
	ld bc, PARTYMON_STRUCT_LENGTH - 1
.loop
	or [hl]
	inc hl ; + 1
	or [hl]
	add hl, bc
	dec e
	jr nz, .loop
	ld d, a
	ret

CheckIfCurPartyMonIsFitToFight:
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	ret nz

	ld a, [wBattleHasJustStarted]
	and a
	jr nz, .finish_fail
	ld hl, wPartySpecies
	ld a, [wCurPartyMon]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	cp EGG
	ld hl, BattleText_AnEGGCantBattle
	jr z, .print_textbox

	ld hl, BattleText_TheresNoWillToBattle

.print_textbox
	; Replace the sixth mon's status/HP row and its attributes together.
	; Applying attributes first briefly exposes font glyphs and wrong HP colors.
	push hl
	xor a
	ldh [hBGMapMode], a
	call SpeechTextbox
	farcall ApplyPartyMenuTilemap
	pop hl
	call StdBattleTextbox

.finish_fail
	xor a
	ret

TryToRunAwayFromBattle:
; Run away from battle, with or without item
	ld a, [wBattleType]
	cp BATTLETYPE_CONTEST
	jr z, .can_escape
	cp BATTLETYPE_SAFARI
	jr z, .can_escape

	ld a, [wLinkMode]
	and a
	jr nz, .trainer_battle_info

	ld a, [wBattleMode]
	dec a
	jr nz, .trainer_battle_info

	ld a, [wBattleType]
	cp BATTLETYPE_FORCESHINY
	jr z, .shiny_cant_escape

	; can't run from Shiny Pokemon
	push hl
	push de
	call BattleCheckEnemyShininess
	pop de
	pop hl
	jr c, .shiny_cant_escape

	ld a, MOD_SMOKE_BALL
	newfarcall CheckMod
	jr nz, .can_escape

	ld a, [wBattleType]
	cp BATTLETYPE_TRAP
	jr z, .cant_escape
	cp BATTLETYPE_CELEBI
	jr z, .cant_escape
	cp BATTLETYPE_SUICUNE
	jr z, .cant_escape

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jr z, .not_held
	push hl
	ld a, [wBattleMonSpecies] ; Run Away escapes Mean Look
	ld hl, RunAwayPokemon
	call IsInAbilityList
	pop hl
	jr nc, .cant_escape
.not_held
	ld a, [wPlayerSubStatus5] ; rooted by its Aqua Ring
	bit SUBSTATUS_AQUA_RING, a
	jr nz, .cant_escape
	newfarcall TryWildFleeBattle
	jr c, .can_escape
	and a
	ret

.cant_escape
	ld hl, BattleText_CantEscape
	call StdBattleTextbox
	ld a, TRUE
	ld [wFailedToFlee], a
	call LoadTilemapToTempTilemap
	and a
	ret

.shiny_cant_escape
	ld hl, BattleText_ShinyCantEscape
	call StdBattleTextbox
	call LoadTilemapToTempTilemap
	and a
	ret

.trainer_battle_info
	farjp TrainerBattleInfo

.can_escape
	ld a, DRAW
	call SetBattleResultAndPlayRunSFX

	; Skip GotAwaySafely text
	call CheckIntrosOutros
	jr nz, .skip

	ld hl, BattleText_GotAwaySafely
	call StdBattleTextbox
	call WaitSFX
.skip
	call LoadTilemapToTempTilemap
	scf
	ret

LinkBattleForfeit:
; The player forfeits a link battle: tell the other Game Boy, which ends
; the battle there too (EnemyTriesToFlee). Return carry (battle over).
	call LoadTilemapToTempTilemap
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ld [wCurPlayerMove], a
	ld a, BATTLEACTION_FORFEIT
	ld [wCurMoveNum], a
	call LinkBattleSendReceiveAction
	call SafeLoadTempTilemapToTilemap

	; a loss, or a draw if both players forfeited at the same time
	ld a, [wBattleAction]
	cp BATTLEACTION_FORFEIT
	ld a, DRAW
	jr z, .got_result
	dec a ; LOSE
.got_result
	call SetBattleResultAndPlayRunSFX
	ld hl, BattleText_YouForfeited
	call StdBattleTextbox
	call WaitSFX
	call LoadTilemapToTempTilemap
	scf
	ret

SetBattleResultAndPlayRunSFX:
; a = WIN/LOSE/DRAW
	ld b, a
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add b
	ld [wBattleResult], a
	call StopDangerSound
	push de
	ld de, SFX_RUN
	call WaitPlaySFX
	pop de
	ret

AI_SetSlotBit:
; Set bit a (a party slot, 0-5) of [hl].
	inc a
	ld b, a
	ld a, $80
.loop
	rlca
	dec b
	jr nz, .loop
	or [hl]
	ld [hl], a
	ret

InitBattleMon:
	farcall PlayerRegenerator ; the mon that's switching out
	farcall ResetPlayerSendOutPopups ; the incoming mon's popups can show again
	ld a, [wCurPartyMon]
	ld [wBattleMonPartySlot], a
	; the AI has seen this mon now (AI_FindSwitchIn)
	ld hl, wAIPlayerSeenMons
	call AI_SetSlotBit
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld de, wBattleMonSpecies
	ld bc, MON_ID
	call CopyBytes
	ld bc, MON_AWAY - MON_ID
	add hl, bc
	ld de, wBattleMonAway
	ld bc, MON_POKERUS - MON_AWAY ; Away/nature, Hidden Power type, Unown form, DVs, PP, happiness
	call CopyBytes
	inc hl
	inc hl
	inc hl
	ld de, wBattleMonLevel
	ld bc, PARTYMON_STRUCT_LENGTH - MON_LEVEL
	call CopyBytes
	ld a, [wBattleMonSpecies]
	ld [wTempBattleMonSpecies], a
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	call GetBaseData
	ld a, [wBaseType1]
	ld [wBattleMonType1], a
	ld a, [wBaseType2]
	ld [wBattleMonType2], a
	ld hl, wPartyMonNicknames
	ld a, [wCurBattleMon]
	call SkipNames
	ld de, wBattleMonNickname
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	ld hl, wBattleMonAttack
	ld de, wPlayerStats
	ld bc, PARTYMON_STRUCT_LENGTH - MON_ATK
	call CopyBytes
	jmp ApplyStatusEffectOnPlayerStats

BattleCheckPlayerShininess:
	call GetPartyMonDVs
	jr BattleCheckShininess

BattleCheckEnemyShininess:
	call GetEnemyMonDVs
	; fallthrough

BattleCheckShininess:
	ld b, h
	ld c, l
	farjp CheckShininess

GetPartyMonDVs:
	ld hl, wBattleMonDVs
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	ret z
	ld hl, wPartyMon1DVs
	ld a, [wCurBattleMon]
	jmp GetPartyLocation

GetEnemyMonDVs:
	ld hl, wEnemyMonDVs
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	ret z
	ld hl, wEnemyBackupDVs
	ld a, [wBattleMode]
	dec a
	ret z
	ld hl, wOTPartyMon1DVs
	ld a, [wCurOTMon]
	jmp GetPartyLocation

ResetPlayerStatLevels:
	ld a, BASE_STAT_LEVEL
	ld b, NUM_LEVEL_STATS
	ld hl, wPlayerStatLevels
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ret

InitEnemyMon:
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1Species
	call GetPartyLocation
	ld de, wEnemyMonSpecies
	ld bc, MON_ID
	call CopyBytes
	ld bc, MON_AWAY - MON_ID
	add hl, bc
	ld de, wEnemyMonAway
	ld bc, MON_POKERUS - MON_AWAY ; Away/nature, Hidden Power type, Unown form, DVs, PP, happiness
	call CopyBytes
	inc hl
	inc hl
	inc hl
	ld de, wEnemyMonLevel
	ld bc, PARTYMON_STRUCT_LENGTH - MON_LEVEL
	call CopyBytes
	ld a, [wEnemyMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld hl, wOTPartyMonNicknames
	ld a, [wCurPartyMon]
	call SkipNames
	ld de, wEnemyMonNickname
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	ld hl, wEnemyMonAttack
	ld de, wEnemyStats
	ld bc, PARTYMON_STRUCT_LENGTH - MON_ATK
	call CopyBytes
	call ApplyStatusEffectOnEnemyStats
	ld hl, wBaseType1
	ld de, wEnemyMonType1
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	; The enemy mon's base Sp. Def isn't needed since its base
	; Sp. Atk is also used to calculate Sp. Def stat experience.
	ld hl, wBaseStats
	ld de, wEnemyMonBaseStats
	ld b, NUM_STATS - 1
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .loop
	ld a, [wCurPartyMon]
	ld [wCurOTMon], a
	ret

SwitchPlayerMon:
	call ClearSprites
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call AddBattleParticipant
	call InitBattleMon
	call ResetPlayerStatLevels
	call NewBattleMonStatus_Etc
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	ret

SendOutPlayerMon:
	ld hl, wBattleMonDVs
	predef GetUnownLetter
	hlcoord 1, 5
	lb bc, 7, 8
	call ClearBox

	; Clear the old HUD together with the old Pokemon first
	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox

	call WaitBGMap
	xor a
	ldh [hBGMapMode], a
	call GetBattleMonBackpic
	xor a
	ldh [hGraphicStartTile], a
	ld [wBattleMenuCursorPosition], a
	ld [wCurMoveNum], a
	ld [wTypeModifier], a
	ld [wPlayerMoveStruct + MOVE_ANIM], a
	ld [wLastPlayerCounterMove], a
	ld [wLastEnemyCounterMove], a
	ld [wLastPlayerMove], a
	call FinishBattleAnim
	xor a
	ld [wEnemyWrapCount], a
	call SetPlayerTurn
	xor a
	ld [wNumHits], a
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim
	call BattleCheckPlayerShininess
	jr nc, .not_shiny
	ld a, 1
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim

.not_shiny
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld b, h
	ld c, l
	farcall CheckFaintedFrzSlp
	jr c, .statused

	ld a, $f0
	ld [wCryTracks], a
	ld a, [wCurPartySpecies]
	call PlayStereoCry

.statused
	call UpdatePlayerHUD
	ld a, $1
	ldh [hBGMapMode], a
	ret

NewBattleMonStatus:
	xor a
	ld hl, wPlayerSubStatus1
rept 4
	ld [hli], a
endr
	ld [hl], a
	ld [wPlayerTauntCount], a
	ld hl, wEnemySubStatus5
	res SUBSTATUS_CANT_RUN, [hl]
	; fallthrough

PassedBattleMonStatus:
; What even Baton Pass doesn't pass (as for the enemy, it passes the substatus,
; Taunt and being trapped).
	xor a
	ld [wLastPlayerCounterMove], a
	ld [wLastEnemyCounterMove], a
	ld [wLastPlayerMove], a
	ld hl, wPlayerUsedMoves
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld [wPlayerDisableCount], a
	ld [wPlayerProtectCount], a
	ld [wDisabledMove], a
	ld [wPlayerMinimized], a
	ld [wEnemyWrapCount], a
	ld [wPlayerWrapCount], a
	ld [wPlayerTurnsTaken], a
	ret

BreakAttraction:
	ld hl, wPlayerSubStatus1
	res SUBSTATUS_IN_LOVE, [hl]
	ld hl, wEnemySubStatus1
	res SUBSTATUS_IN_LOVE, [hl]
	ret

SpikesDamage:
	; Entry abilities run before hazard damage. Don't let a hazard they lay
	; against this same switch-in affect the newly arrived Pokemon immediately.
	ldh a, [hBattleTurn]
	ld [wEntryHazardSwitchTurn], a
	xor a
	ld [wEntryHazardSkipMask], a

	; the hBattleTurn side sent out a mon: its entry abilities go off
	; once both sides have a mon out (engine/abilities/entry_abilities.asm);
	; an Ultimate mon skips the hazards (engine/abilities/ultimate.asm)
	newfarcall UltimateQueueEntry
	call .Hazards
	; then its entry items (weather shards), after any hazard damage
	farjp RunPendingEntryItems

.Hazards:
	call GetCurrentMon
	ld hl, HazardGuardMons
	call IsInAbilityList
	ret c

	call _GetUserItem
	ld a, b
	cp HELD_HEAVY_BOOTS
	ret z

	; ClearFailures
	xor a
	ld [wFailedMessage], a
	ld [wEffectFailed], a
	ld [wAttackMissed], a

	ld hl, wPlayerScreens
	ld de, wBattleMonType
	ld bc, UpdatePlayerHUD
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyScreens
	ld de, wEnemyMonType
	ld bc, UpdateEnemyHUD
.ok
	call .Spikes
	call .StealthRock
	call .ToxicSpikes
	jmp .StickyWeb

.Spikes:
	ld a, [wEntryHazardSkipMask]
	bit SCREENS_SPIKES, a
	ret nz
	bit SCREENS_SPIKES, [hl]
	ret z

	; Flying-types aren't affected by Spikes.
	ld a, [de]
	cp FLYING
	ret z
	inc de
	ld a, [de]
	dec de
	cp FLYING
	ret z

	push hl
	push de
	push bc
	call GetCurrentMon
	ld hl, SpikesImmunePokemon
	call IsInAbilityList ; (not while Neutralizing Gas suppresses it)
	pop bc
	pop de
	pop hl
	ret c

	push bc
	push hl
	push de

	call CheckFieldHazards
	jr nz, .skip_spikes_text

	ld hl, BattleText_UserHurtBySpikes ; "hurt by SPIKES!"
	call StdBattleTextbox
.skip_spikes_text

	call GetEighthMaxHP
	call SubtractHPFromTarget
	call WaitBGMap
	jmp .pop

.StealthRock:
	ld a, [wEntryHazardSkipMask]
	bit SCREENS_STEALTH_ROCK, a
	ret nz
	bit SCREENS_STEALTH_ROCK, [hl]
	ret z

	push hl
	push de
	push bc
	call GetCurrentMon
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	pop bc
	pop de
	pop hl
	ret c

	push bc
	push hl
	push de

	call CheckFieldHazards
	jr nz, .skip_stealth_rock_text

	ld hl, BattleText_UserHurtByStealthRock
	call StdBattleTextbox

.skip_stealth_rock_text
	callfar CheckStealthRockTypeMatchup
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	jr nc, .doubleDamage
	cp EFFECTIVE - 1
	jr c, .halfDamage
	call GetEighthMaxHP
	jr .finish
.halfDamage
    call GetSixteenthMaxHP
    jr .finish
.doubleDamage
    call GetQuarterMaxHP
.finish
	call SubtractHPFromTarget
	call WaitBGMap
	jmp .pop

.ToxicSpikes:

; End if there aren't Toxic Spikes down.
	ld a, [wEntryHazardSkipMask]
	bit SCREENS_TOXIC_SPIKES, a
	ret nz
	bit SCREENS_TOXIC_SPIKES, [hl]
	ret z

	push hl
	push de
	push bc
	call GetCurrentMon
	ld hl, LevitatePokemon
	call IsInAbilityList
	pop bc
	pop de
	pop hl
	ret c

; Toxic Spikes can't poison a Flying-, Steel-, or Poison-type; a grounded
; Poison type absorbs them, whatever its other type (Steel too: D7)
	ld a, [de]
	cp FLYING
	ret z
	inc de
	ld a, [de]
	dec de
	cp FLYING
	ret z
	cp POISON
	jr z, .AbsorbToxicSpikes
	ld a, [de]
	cp POISON
	jr z, .AbsorbToxicSpikes
	cp STEEL
	ret z
	inc de
	ld a, [de]
	dec de
	cp STEEL
	ret z

; Toxic Spikes can't poison a mon behind its side's Safeguard
	bit SCREENS_SAFEGUARD, [hl]
	ret nz

	push bc
	push hl
	push de

; Leaf Guard: no Toxic Spikes poisoning in the sun
	newfarcall UserHasLeafGuardInSun ; engine/abilities/leaf_guard.asm
	jr c, .pop

; Serenity and Immunity: no Toxic Spikes poisoning
	newfarcall UserHasSerenity ; engine/battle/effect_commands.asm
	jr c, .pop
	newfarcall UserHasImmunity ; engine/abilities/defensive_abilities.asm
	jr c, .pop

; Toxic Spikes can't poison a Pokemon that already has a status condition
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	and a
	jr nz, .pop

; Apply poison
	set PSN, [hl]
	ld de, ANIM_PSN
	call Call_PlayBattleAnim
	call RefreshBattleHuds

	call CheckFieldHazards
	jr nz, .skip_toxic_spikes_text

	ld hl, WasPoisonedText
	call SwitchTurnCore
	call StdBattleTextbox
	call SwitchTurnCore

.skip_toxic_spikes_text
	jr .pop

.AbsorbToxicSpikes:
; Poison/Flying Pokemon won't absorb toxic spikes
	inc de
	ld a, [de]
	dec de
	cp FLYING
	ret z

	push bc
	push hl
	push de

	res SCREENS_TOXIC_SPIKES, [hl]
	ld hl, AbsorbedToxicSpikesText
	call StdBattleTextbox
	jr .pop

.StickyWeb:

; End if there isn't a Sticky Web down.
	ld a, [wEntryHazardSkipMask]
	bit SCREENS_STICKY_WEB, a
	ret nz
	bit SCREENS_STICKY_WEB, [hl]
	ret z

; sticky web does not affect levitating pokemon
	push hl
	push de
	push bc
	call GetCurrentMon
	ld hl, LevitatePokemon
	call IsInAbilityList
	pop bc
	pop de
	pop hl
	ret c

; Flying-types aren't affected by Sticky Web.
	ld a, [de]
	cp FLYING
	ret z
	inc de
	ld a, [de]
	dec de
	cp FLYING
	ret z

	push bc
	push hl
	push de

	; as the foe's move would: Resilience and Contrary count
	call SwitchTurnCore
	farcall EntrySpeedDown
	farcall BattleCommand_StatDownMessage
	call SwitchTurnCore
	; fallthrough

.pop
    pop de
	pop hl
	pop bc
	ret

INCLUDE "data/abilities/defensive_abilities/hazard_guard_mons.asm"
INCLUDE "data/residual_damage/spike_immune_mons.asm"

PursuitSwitch:
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld b, a
	call GetMoveEffect
	ld a, b
	cp EFFECT_PURSUIT
	jmp nz, .done

	ld a, [wCurBattleMon]
	push af

	ld hl, DoPlayerTurn
	ldh a, [hBattleTurn]
	and a
	jr z, .do_turn
	ld hl, DoEnemyTurn
	ld a, [wLastPlayerMon]
	ld [wCurBattleMon], a
.do_turn
	ld a, BANK(DoPlayerTurn) ; aka BANK(DoEnemyTurn)
	rst FarCall

	ld a, BATTLE_VARS_MOVE
	call GetBattleVarAddr
	ld a, $ff
	ld [hl], a

	pop af
	ld [wCurBattleMon], a

	ldh a, [hBattleTurn]
	and a
	jr z, .check_enemy_fainted

	ld a, [wLastPlayerMon]
	call UpdateBattleMon
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	jr nz, .done

	ld a, $f0
	ld [wCryTracks], a
	ld a, [wBattleMonSpecies]
	call PlayStereoCry

	ld a, [wCurBattleMon]
 	push af
	ld a, [wLastPlayerMon]
	ld [wCurBattleMon], a
 	call UpdateFaintedPlayerMon
 	pop af
 	ld [wCurBattleMon], a
	call PlayerMonFaintedAnimation

	; Skip player mon fainted text
	call CheckIntrosOutros
	jr nz, .player_fainted_done

	ld hl, BattleText_MonFainted
	call StdBattleTextbox

.player_fainted_done
	call ReplayEnemyCry
	jr .skip

.check_enemy_fainted
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	jr nz, .done

	ld de, SFX_KINESIS
	call PlaySFX
	call WaitSFX
	ld de, SFX_FAINT
	call PlaySFX
	call WaitSFX
	call EnemyMonFaintedAnimation

	; Skip foe mon fainted text
	call CheckIntrosOutros
	jr nz, .skip

	ld hl, BattleText_EnemyMonFainted

.done_fainted
	call StdBattleTextbox
.skip
	scf
	ret

.done
	and a
	ret

RecallPlayerMon:
	ldh a, [hBattleTurn]
	push af
	xor a
	ldh [hBattleTurn], a
	ld [wNumHits], a
	ld de, ANIM_RETURN_MON
	call Call_PlayBattleAnim
	pop af
	ldh [hBattleTurn], a
	ret

HandleHealingItems:
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .player_1
	call SetPlayerTurn
	call HandleHPHealingItem
	call UseHeldStatusHealingItem
	call UseConfusionHealingItem
	call SetEnemyTurn
	call HandleHPHealingItem
	call UseHeldStatusHealingItem
	jmp UseConfusionHealingItem

.player_1
	call SetEnemyTurn
	call HandleHPHealingItem
	call UseHeldStatusHealingItem
	call UseConfusionHealingItem
	call SetPlayerTurn
	call HandleHPHealingItem
	call UseHeldStatusHealingItem
	jmp UseConfusionHealingItem

HandleHPHealingItem:
	call _GetOpponentItem
	ld a, b
	cp HELD_BERRY_4TH
	jr z, .quarter
	cp HELD_BERRY_3RD
	jr z, .third
	cp HELD_BERRY
	jr z, .proceed
	ret

.third
	ldh a, [hBattleTurn]
	and a
	push bc
	jr z, .third_enemy
.third_player
	call SetPlayerTurn
	call GetThirdMaxHP
	call SetEnemyTurn
	jr .finish
.third_enemy
	call SetEnemyTurn
	call GetThirdMaxHP
	call SetPlayerTurn
	jr .finish

.quarter
	ldh a, [hBattleTurn]
	and a
	push bc
	jr z, .quarter_enemy
.quarter_player
	call SetPlayerTurn
	call GetQuarterMaxHP
	call SetEnemyTurn
	jr .finish
.quarter_enemy
	call SetEnemyTurn
	call GetQuarterMaxHP
	call SetPlayerTurn

.finish
	ld a, c
	pop bc
	ld c, a
.proceed
	ld de, wEnemyMonHP + 1
	ld hl, wEnemyMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .go
	ld de, wBattleMonHP + 1
	ld hl, wBattleMonMaxHP

.go
; If, and only if, Pokemon's HP is less than half max, use the item.
; Store current HP in Buffer 3/4
	push bc
	ld a, [de]
	ld [wHPBuffer2], a
	add a
	ld c, a
	dec de
	ld a, [de]
	inc de
	ld [wHPBuffer2 + 1], a
	adc a
	ld b, a
	ld a, b
	cp [hl]
	ld a, c
	pop bc
	jr z, .equal
	jr c, .less
	ret

.equal
	inc hl
	cp [hl]
	dec hl
	ret nc

.less
	call ItemRecoveryAnim
	; store max HP in wHPBuffer1
	ld a, [hli]
	ld [wHPBuffer1 + 1], a
	ld a, [hl]
	ld [wHPBuffer1], a
	ld a, [de]
	add c
	ld [wHPBuffer3], a
	ld c, a
	dec de
	ld a, [de]
	adc 0
	ld [wHPBuffer3 + 1], a
	ld b, a
	ld a, [hld]
	cp c
	ld a, [hl]
	sbc b
	jr nc, .okay
	ld a, [hli]
	ld [wHPBuffer3 + 1], a
	ld a, [hl]
	ld [wHPBuffer3], a

.okay
	ld a, [wHPBuffer3 + 1]
	ld [de], a
	inc de
	ld a, [wHPBuffer3]
	ld [de], a
	ldh a, [hBattleTurn]
	ld [wWhichHPBar], a
	and a
	hlcoord 2, 2
	jr z, .got_hp_bar_coords
	hlcoord 10, 9

.got_hp_bar_coords
	ld [wWhichHPBar], a
	predef AnimateHPBar
	; fallthrough

UseOpponentItem:
	call RefreshBattleHuds
	call _GetOpponentItem
	ld a, [hl]
	ld [wNamedObjectIndex], a
	call GetItemName
	callfar ConsumeHeldItem
	ld hl, RecoveredUsingText
	jmp StdBattleTextbox

ItemRecoveryAnim:
	push hl
	push de
	push bc
	call EmptyBattleTextbox
	jr ItemAnim_Play

ItemCueAnim:
; As ItemRecoveryAnim, but the text box stays: the move's "used" text shows
; during the hit cues (Wide / Zoom / Scope Lens, BrightPowder).
	push hl
	push de
	push bc
ItemAnim_Play:
; the item holder is the opponent here; if its item was already
; cleared (PP restore), fall back to wNamedObjectIndex
	call _GetOpponentItem
	ld a, [hl]
	and a
	jr nz, .got_item
	ld a, [wNamedObjectIndex]
.got_item
	ld b, a
	ld a, [wCurItem]
	push af
	ld a, b
	ld [wCurItem], a
	callfar CheckItemPocket
	pop af
	ld [wCurItem], a
; Select the eating animation only for berries.
	ld a, [wItemAttributeValue]
	cp FRUITS
	ld de, RECOVER
	jr nz, .got_anim
	ld de, ANIM_EAT_BERRY
.got_anim
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	call SwitchTurnCore
	xor a
	ld [wNumHits], a
	predef PlayBattleAnim
	call SwitchTurnCore
	jmp PopBCDEHL

BattleDodgeAnimation:
	push hl
	push de
	push bc
	call EmptyBattleTextbox
	ld a, LOW(ANIM_BATTLE_MISS)
	ld [wFXAnimID], a
	ld a, HIGH(ANIM_BATTLE_MISS)
	ld [wFXAnimID + 1], a
	call SwitchTurnCore
	xor a
	ld [wNumHits], a
	predef PlayBattleAnim
	call SwitchTurnCore
	jmp PopBCDEHL

; must stay in this file
BattleFlinchAnimation:
	push hl
	push de
	push bc
	call EmptyBattleTextbox
	ld a, LOW(ANIM_FLINCH)
	ld [wFXAnimID], a
	ld a, HIGH(ANIM_FLINCH)
	ld [wFXAnimID + 1], a
	call SwitchTurnCore
	xor a
	ld [wNumHits], a
	predef PlayBattleAnim
	call SwitchTurnCore
	jmp PopBCDEHL

UseHeldStatusHealingItem:
	call _GetOpponentItem
	ld hl, HeldStatusHealingEffects
.loop
	ld a, [hli]
	cp $ff
	ret z
	inc hl
	cp b
	jr nz, .loop
	dec hl
	ld b, [hl]
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	and b
	ret z
	xor a
	ld [hl], a
	push bc
	call UpdateOpponentInParty
	pop bc
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	and [hl]
	res SUBSTATUS_TOXIC, [hl]
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	and [hl]
	res SUBSTATUS_NIGHTMARE, [hl]
	ld a, b
	cp ALL_STATUS
	jr nz, .skip_confuse
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVarAddr
	res SUBSTATUS_CONFUSED, [hl]

.skip_confuse
	ld hl, CalcEnemyStats
	ldh a, [hBattleTurn]
	and a
	jr z, .got_pointer
	ld hl, CalcPlayerStats

.got_pointer
	call SwitchTurnCore
	ld a, BANK(CalcPlayerStats) ; aka BANK(CalcEnemyStats)
	rst FarCall
	call SwitchTurnCore
	call ItemRecoveryAnim
	call UseOpponentItem
	ld a, $1
	and a
	ret

INCLUDE "data/battle/held_heal_status.asm"

UseConfusionHealingItem:
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	bit SUBSTATUS_CONFUSED, a
	ret z
	call _GetOpponentItem
	ld a, b
	cp HELD_HEAL_CONFUSION
	jr z, .heal_status
	cp HELD_HEAL_STATUS
	ret nz

.heal_status
	ld a, [hl]
	ld [wNamedObjectIndex], a
	; used up: remember it for Harvest, as ConsumeHeldItem does (F75)
	newfarcall RecordHarvestBerry ; engine/abilities/turn_end_abilities.asm
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVarAddr
	res SUBSTATUS_CONFUSED, [hl]
	call GetItemName
	call ItemRecoveryAnim
	ld hl, BattleText_ItemHealedConfusion
	call StdBattleTextbox
	ldh a, [hBattleTurn]
	and a
	jr nz, .do_partymon
	call GetOTPartymonItem
	xor a
	ld [bc], a
	ld a, [wBattleMode]
	dec a
	ret z
	ld [hl], $0
	ret

.do_partymon
	call GetPartymonItem
	xor a
	ld [bc], a
	ld [hl], a
	ret

GetPartymonItem:
	ld hl, wPartyMon1Item
	ld a, [wCurBattleMon]
	call GetPartyLocation
	ld bc, wBattleMonItem
	ret

GetOTPartymonItem:
	ld hl, wOTPartyMon1Item
	ld a, [wCurOTMon]
	call GetPartyLocation
	ld bc, wEnemyMonItem
	ret

UpdateBattleHUDs:
	push hl
	push de
	push bc
	call DrawPlayerHUD
	ld hl, wPlayerHPPal
	call SetHPPal
	call CheckDanger
	call DrawEnemyHUD
	ld hl, wEnemyHPPal
	call SetHPPal
	jmp PopBCDEHL

UpdatePlayerHUD::
	push hl
	push de
	push bc
	call DrawPlayerHUD
	call UpdatePlayerHPPal
	call CheckDanger
	jmp PopBCDEHL

DrawPlayerHUD:
	xor a
	ldh [hBGMapMode], a

	; Clear the area
	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox

	farcall DrawPlayerHUDBorder

	hlcoord 18, 9
	ld [hl], $73 ; vertical bar
	call PrintPlayerHUD

	; HP bar
	hlcoord 10, 9
	ld b, 1
	xor a ; PARTYMON
	ld [wMonType], a
	predef DrawPlayerHP

	; Exp bar
	push de
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Exp + 2
	call GetPartyLocation
	ld d, h
	ld e, l

	hlcoord 10, 11
	ld a, [wTempMonLevel]
	ld b, a
	call FillInExpBar
	pop de
	ret

UpdatePlayerHPPal:
	ld hl, wPlayerHPPal
	jmp UpdateHPPal

CheckDanger:
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	jr z, .no_danger
	ld a, [wBattleLowHealthAlarm]
	and a
	ret nz
	ld hl, wLowHealthAlarm
	ld a, [wPlayerHPPal]
	cp HP_RED
	jr z, .danger

.no_danger
	ld [hl], 0
	ret

.danger
	set DANGER_ON_F, [hl]
	ret

PrintPlayerHUD:
	ld de, wBattleMonNickname
	hlcoord 10, 7
	call PlaceString

	push bc

	ld a, [wCurBattleMon]
	ld hl, wPartyMon1DVs
	call GetPartyLocation
	ld de, wTempMonDVs
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld hl, wBattleMonLevel
	ld de, wTempMonLevel
	ld bc, wTempMonStructEnd - wTempMonLevel
	call CopyBytes ; battle_struct and party_struct end with the same data
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Species
	call GetPartyLocation
	ld a, [hl]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	call GetBaseData

	pop hl
	dec hl

	ld bc, wBattleMonDVs
	farcall CheckShininess
	jr nc, .not_shiny
	ld a, "<⁂>"
	hlcoord 17, 8
	ld [hl], a

.not_shiny
	; place floaticon (the species abilities come from: Transform's copy)
	ld a, [wBattleMonSpecies]
	ld hl, LevitatePokemon
	call IsInAbilityList
	jr nc, .skip_floaticon
	hlcoord 18, 8
	ld [hl], $72
.skip_floaticon

	ld a, [wBattleMonItem]
	cp NO_ITEM
	jr z, .NoItemHeld

	; not a weather shard it's about to use as it comes in (RunEntryItems)
	ld b, a
	ld a, [wEntryAbilitiesPending]
	bit ENTRY_ITEM_PLAYER_F, a
	ld a, b
	jr z, .draw_item
	cp FROST_SHARD
	jr z, .NoItemHeld
	cp RAIN_SHARD
	jr z, .NoItemHeld
	cp SUN_SHARD
	jr z, .NoItemHeld
	cp SAND_SHARD
	jr z, .NoItemHeld
.draw_item
	; Draw the held item icon
	hlcoord 10, 8 ; coordinates of held item
	ld [hl], $70 ; caught held icon
.NoItemHeld:

	ld a, TEMPMON
	ld [wMonType], a
	callfar GetGender
	ld a, " "
	jr c, .got_gender_char
	ld a, BATTLE_GENDER_TILE
	jr nz, .got_gender_char
	inc a ; female

.got_gender_char
	hlcoord 16, 8 ;  where the player's mon gender is printed
	ld [hl], a
	farcall LoadPlayerStatusIcon

	hlcoord 13, 8 ; where the player mon's lvl is printed
	ld a, [wBattleMonLevel]
	ld [wTempMonLevel], a
	jmp _PrintCondensedLevel

UpdateEnemyHUD::
	push hl
	push de
	push bc
	call DrawEnemyHUD
	call UpdateEnemyHPPal
	jmp PopBCDEHL

DrawEnemyHUD:
	xor a
	ldh [hBGMapMode], a

	hlcoord 1, 0
	lb bc, 4, 11
	call ClearBox

	farcall DrawEnemyHUDBorder

	ld a, [wTempEnemyMonSpecies]
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	call GetBaseData
	ld de, wEnemyMonNickname
	hlcoord 1, 0
	call PlaceString
	ld h, b
	ld l, c
	dec hl

	ld hl, wEnemyMonDVs
	ld de, wTempMonDVs
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr z, .ok
	ld hl, wEnemyBackupDVs
.ok
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a

	ld bc, wEnemyMonDVs
	farcall CheckShininess
	jr nc, .not_shiny
	ld a, "<⁂>"
	hlcoord 8, 1
	ld [hl], a

.not_shiny
	ld a, TEMPMON
	ld [wMonType], a
	callfar GetGender
	ld a, " "
	jr c, .got_gender
	ld a, BATTLE_GENDER_TILE
	jr nz, .got_gender
	inc a ; female

.got_gender
	hlcoord 7, 1 ;  where the enemy's mons gender is printed
	ld [hl], a
	farcall LoadEnemyStatusIcon

	hlcoord 4, 1 ; where the enemy mon's lvl is printed
	ld a, [wEnemyMonLevel]
	ld [wTempMonLevel], a
	call _PrintCondensedLevel

	; place floaticon (the species abilities come from: Transform's copy)
	ld a, [wEnemyMonSpecies]
	ld hl, LevitatePokemon
	call IsInAbilityList
	jr nc, .skip_floaticon
	hlcoord 9, 1
	ld [hl], $72
.skip_floaticon

	ld hl, wEnemyMonHP
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hld]
	ldh [hMultiplicand + 2], a
	or [hl]
	jr nz, .not_fainted

	ld c, a
	ld e, a
	ld d, HP_BAR_LENGTH
	jr .draw_bar

.not_fainted
	xor a
	ldh [hMultiplicand + 0], a
	ld a, HP_BAR_LENGTH_PX
	ldh [hMultiplier], a
	call Multiply
	ld hl, wEnemyMonMaxHP
	ld a, [hli]
	ld b, a
	ld a, [hl]
	ldh [hMultiplier], a
	ld a, b
	and a
	jr z, .less_than_256_max
	ldh a, [hMultiplier]
	srl b
	rr a
	srl b
	rr a
	ldh [hDivisor], a
	ldh a, [hProduct + 2]
	ld b, a
	srl b
	ldh a, [hProduct + 3]
	rr a
	srl b
	rr a
	ldh [hProduct + 3], a
	ld a, b
	ldh [hProduct + 2], a

.less_than_256_max
	ldh a, [hProduct + 2]
	ldh [hDividend + 0], a
	ldh a, [hProduct + 3]
	ldh [hDividend + 1], a
	ld a, 2
	ld b, a
	call Divide
	ldh a, [hQuotient + 3]
	ld e, a
	ld a, HP_BAR_LENGTH
	ld d, a
	ld c, a

.draw_bar
	xor a
	ld [wWhichHPBar], a
	hlcoord 2, 2
	ld b, 0
	call DrawBattleHPBar

	; Battle Info on: "HP/max HP" under the foe's HP bar
	ld a, [wTextboxFlags]
	bit DAMAGE_INFO_F, a
	ret z
	; SetHPPal's caller still needs e = the bar's pixel length.
	push de
	hlcoord 4, 3
	ld de, wEnemyMonHP
	lb bc, 2, 3
	call PrintNum
	ld [hl], "/"
	inc hl
	ld de, wEnemyMonMaxHP
	lb bc, 2, 3
	call PrintNum
	pop de
	ret

UpdateEnemyHPPal:
	ld hl, wEnemyHPPal
	; fallthrough

UpdateHPPal:
	ld b, [hl]
	call SetHPPal
	ld a, [hl]
	cp b
	ret z
	jmp FinishBattleAnim

BattleMenu:
	xor a
	ld [wCurrentBattleWindow], a
; The enemy type box is an overlay on the HUD above; UpdateBattleHuds
; below repaints the HUD, so the overlay is no longer on screen. Drop
; the flag too or Select would refuse to redraw it for the rest of this
; battle.
	ld [wEnemyTypeDisplayActive], a
	ldh [hBGMapMode], a
	call LoadTempTilemapToTilemap
	farcall GetTimeOfDayImage

	ld a, [wBattleType]
	cp BATTLETYPE_TUTORIAL
	jr z, .ok
	cp BATTLETYPE_SAFARI
	jr z, .ok
	call EmptyBattleTextbox
	call UpdateBattleHuds
	call EmptyBattleTextbox_LoadTilemapToTempTilemap
.ok
; weather that started or ended since the palettes were loaded
	farcall RefreshBattleTint

	ld a, [wBattleMenuThinking]
	and a
	jr z, .loop
	; the AI thinks behind the open menu
	farcall PrepareThinkingMoveList
	farcall OpenTrainerBattleMenu
	call AI_Think
	farcall ResumeTrainerBattleMenu
	jr .next

.loop
	ld a, [wBattleType]
	cp BATTLETYPE_SAFARI
	jr z, .safari
	cp BATTLETYPE_CONTEST
	jr nz, .not_contest
	farcall ContestBattleMenu
	jr .next
.not_contest

	; Auto wild battle: the AI chooses its move
	farcall AutoWild_StartMenu
	ld a, [wAutoWildActive]
	and a
	jr nz, .skip_dude_pack_select

	; Auto input: choose "ITEM"
	ld a, [wInputType]
	or a
	jr z, .skip_dude_pack_select
	farcall _DudeAutoInput_DownA
.skip_dude_pack_select
	call LoadBattleMenu2
	ret c

.next
	ld a, [wBattleMenuList]
	and a
	jr nz, BattleMenu_ThinkingFight
	inc a
	ldh [hBGMapMode], a
	ld a, [wBattleMenuCursorPosition]
	cp $1
	jr z, BattleMenu_Fight
	cp $2
	jr z, BattleMenu_Pack
	cp $3
	jmp z, BattleMenu_PKMN
	cp $4
	jmp z, BattleMenu_Run
	jr .loop

.safari
	farcall SafariBattleMenu
	; the time/weather icon's sprites would stay over the action's text
	call ClearSprites
	ld a, 1
	ldh [hBGMapMode], a
	ld a, [wBattleMenuCursorPosition]
	dec a
	jmp z, BattleMenu_Bait
	dec a
	jr z, BattleMenu_Pack ; Ball
	dec a
	jmp z, BattleMenu_Rock
	jmp BattleMenu_Run

BattleMenu_ThinkingFight:
; The move list is on screen already: MoveSelectionScreen draws the same one
; over it, so nothing may be sent to the screen before that.
	ld a, 1
	ld [wCurrentBattleWindow], a
	xor a
	ld [wNumFleeAttempts], a
	call LoadTempTilemapToTilemap
	and a
	ret

BattleMenu_Fight:
	ld a, 1
	ld [wCurrentBattleWindow], a
	call ClearSprites
	xor a
	ld [wNumFleeAttempts], a
	call SafeLoadTempTilemapToTilemap
	and a
	ret

LoadBattleMenu2:
	farcall LoadBattleMenu
	and a
	ret

BattleMenu_Pack:
	ld a, [wLinkMode]
	and a
	jr nz, .ForfeitQuestionFunction

	ld a, [wInBattleTowerBattle]
	and a
	jr nz, .ForfeitQuestionFunction

	ld a, [wBattleMode]
	bit WILD_BATTLE, a
	jr nz, .ForfeitQuestionFunction

	call LoadStandardMenuHeader

	ld a, [wBattleType]
	cp BATTLETYPE_TUTORIAL
	jr z, .tutorial
	cp BATTLETYPE_CONTEST
	jr z, .contest
	cp BATTLETYPE_SAFARI
	jr z, .safari

	ld a, 2
	ld [wCurrentBattleWindow], a
	farcall BattlePack
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	jr z, .didnt_use_item
	jr .UseItem

.tutorial
	farcall TutorialPack
	ld a, POKE_BALL
	ld [wCurItem], a
	call DoItemEffect
	jr .UseItem

.safari
	ld a, SAFARI_BALL
	jr .throw_ball

.contest
	ld a, PARK_BALL
.throw_ball
	ld [wCurItem], a
	call ClearSprites
	call DoItemEffect
	jr .UseItem

.didnt_use_item
	call ClearPalettes
	call DelayFrame
	call _LoadBattleFontsHPBar
	call GetBattleMonBackpic
	call GetEnemyMonFrontpic
	call ExitMenu
	call WaitBGMap
	call FinishBattleAnim
	call LoadTilemapToTempTilemap
	farcall GetTimeOfDayImage
	jmp BattleMenu

.ForfeitQuestionFunction:
; instant win
;IF DEF(_DEBUG)
;	call ClearSprites
;	call FaintEnemyPokemon
;	call WinTrainerBattle
;	call WaitSFX
;	call LoadTilemapToTempTilemap
;	scf
;	ret
;ENDC
	
	call ClearSprites
	ld a, [wLinkMode]
	and a
	jr z, .not_linked

	farcall AskForfeitBattle
	jmp c, BattleMenu ; no
	jmp LinkBattleForfeit

.not_linked
	farcall ForfeitQuestionFunction
	jmp c, SetEnemyTurn
	jmp BattleMenu

.UseItem:
	ld a, [wWildMon]
	and a
	jr nz, .run
	callfar CheckItemPocket
	ld a, [wItemAttributeValue]
	cp BALL
	call nz, ClearBGPalettes

.ball
	xor a
	ldh [hBGMapMode], a
	call _LoadBattleFontsHPBar
	call ClearSprites
	ld a, [wBattleType]
	cp BATTLETYPE_TUTORIAL
	jr z, .tutorial2
	cp BATTLETYPE_SAFARI ; the player's backpic stays
	call nz, GetBattleMonBackpic

.tutorial2
	call GetEnemyMonFrontpic
	ld a, $1
	ld [wMenuCursorY], a
	call ExitMenu
	ld a, [wBattleType]
	cp BATTLETYPE_SAFARI
	call nz, UpdateBattleHUDs
	call WaitBGMap
	call LoadTilemapToTempTilemap
	call ClearWindowData
	call FinishBattleAnim
	and a
	ret

.run
	xor a
	ld [wWildMon], a
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	ld [wBattleResult], a ; WIN
	call ClearWindowData
	call SetDefaultBGPAndOBP
	scf
	ret

BattleMenu_PKMN:
	ld a, 3
	ld [wCurrentBattleWindow], a
	call LoadStandardMenuHeader
	; fallthrough

BattleMenuPKMN_ReturnFromStats:
	call ExitMenu
	call LoadStandardMenuHeader
	call ClearBGPalettes
	; fallthrough

BattleMenuPKMN_Loop:
	call SetUpBattlePartyMenu_Loop
	xor a
	ld [wPartyMenuActionText], a
	call JumpToPartyMenuAndPrintText
	farcall PartyMenuSelect
	jr c, .Cancel
.loop
	farcall FreezeMonIcons
	farcall BattleMonMenu
	jr c, BattleMenuPKMN_Loop ; .PressedB
	call PlaceHollowCursor
	ld a, [wMenuCursorY]
	cp $1 ; SWITCH
	jmp z, TryPlayerSwitch
	cp $2 ; STATS
	jr z, .Stats
	cp $3 ; MOVES
	jr z, .Moves
	cp $4 ; CANCEL
	jr z, .Cancel
	jr .loop

.Stats:
	call Battle_StatsScreen
	jr BattleMenuPKMN_ReturnFromStats

.Moves:
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .Cancel
	farcall ManagePokemonMoves
	farcall ReloadBattleStatusIconTiles
	jr BattleMenuPKMN_ReturnFromStats

.Cancel:
	call ClearSprites
	call ClearPalettes
	call DelayFrame
	call _LoadHPBar
	call CloseWindow
	call GetBattleMonBackpic
	call WaitBGMap
	call LoadTilemapToTempTilemap
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	farcall GetTimeOfDayImage
	jmp BattleMenu

Battle_StatsScreen:
; The summary screen's sprites are in vTiles0, so the BG tiles it replaces
; are kept in SRAM.
	call DisableLCD
	ld hl, vTiles2
	ld de, sBattleSummaryTiles
	call .CopyTiles
	call EnableLCD

	call ClearSprites
	call LowVolume
	xor a ; PARTYMON
	ld [wMonType], a
	farcall SummaryScreenInit
	call MaxVolume

	call DisableLCD
	ld hl, sBattleSummaryTiles
	ld de, vTiles2
	call .CopyTiles
	jmp EnableLCD

.CopyTiles:
	ld a, BANK(sBattleSummaryTiles)
	call OpenSRAM
	ld bc, BATTLE_SUMMARY_TILES tiles
	call CopyBytes
	jmp CloseSRAM

TryPlayerSwitch:
	ld a, [wCurBattleMon]
	ld d, a
	ld a, [wCurPartyMon]
	cp d
	jr nz, .check_trapped
	ld hl, BattleText_MonIsAlreadyOut
	call StdBattleTextbox
	jmp BattleMenuPKMN_Loop

.check_trapped
	ld a, [wPlayerSubStatus5] ; rooted by its Aqua Ring
	bit SUBSTATUS_AQUA_RING, a
	jr nz, .trapped
	ld a, [wBattleMonSpecies] ; its own Run Away (TeleportUserTrapped)
	ld hl, RunAwayPokemon
	call IsInAbilityList
	jr c, .try_switch

	ld a, [wPlayerWrapCount]
	and a
	jr nz, .trapped
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jr z, .try_switch

.trapped
	ld hl, BattleText_MonCantBeRecalled
	call StdBattleTextbox
	jmp BattleMenuPKMN_Loop

.try_switch
	call CheckIfCurPartyMonIsFitToFight
	jmp z, BattleMenuPKMN_Loop
	; the AI keeps count of the player's switches (AI_SWITCHY_PLAYER)
	ld hl, wAIPlayerSwitchCount
	inc [hl]
	jr nz, .counted
	dec [hl]
.counted
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, BATTLEPLAYERACTION_SWITCH
	ld [wBattlePlayerAction], a
	call ClearPalettes
	call DelayFrame
	call ClearSprites
	call _LoadHPBar
	call GetBattleMonBackpic
	call WaitBGMap
	call CloseWindow
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	; fallthrough

PlayerSwitch:
	ld a, 1
	ld [wPlayerIsSwitching], a
	ld a, [wLinkMode]
	and a
	jr z, .not_linked
	call LoadStandardMenuHeader
	call LinkBattleSendReceiveAction
	call CloseWindow

.not_linked
	call ParseEnemyAction
	ld a, [wLinkMode]
	and a
	jr nz, .linked

.switch
	call BattleMonEntrance
	and a
	ret

.linked
	ld a, [wBattleAction]
	cp BATTLEACTION_STRUGGLE
	jr z, .switch
	cp BATTLEACTION_SKIPTURN
	jr z, .switch
	cp BATTLEACTION_SWITCH1
	jr c, .switch
	cp BATTLEACTION_FORFEIT
	jmp z, WildFled_EnemyFled_LinkBattleCanceled

.dont_run
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .player_1
	call BattleMonEntrance
	call EnemyMonEntrance
	and a
	ret

.player_1
	call EnemyMonEntrance
	call BattleMonEntrance
	and a
	ret

RunAwayPokemon:
INCLUDE "data/abilities/trapping_abilities/run_away_mons.asm"

TeleportUserTrapped::
; Carry if the mon whose turn it is (hBattleTurn) can't leave the battle,
; like the battle menu's switch check: the other mon trapped it (Mean Look,
; Spider Web, a trapping ability: its SUBSTATUS_CANT_RUN) or it's bound
; (Wrap, Fire Spin...). Run Away escapes both. Its own Aqua Ring roots it
; (Run Away or not). Use with newfarcall; preserves bc, de and hl.
	push hl
	push de
	push bc
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVar
	bit SUBSTATUS_AQUA_RING, a
	jr nz, .trapped
	call GetCurrentMon
	ld hl, RunAwayPokemon
	call IsInAbilityList
	jr c, .free
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerWrapCount]
	ld hl, wEnemySubStatus5
	jr z, .got_side
	ld a, [wEnemyWrapCount]
	ld hl, wPlayerSubStatus5
.got_side
	and a
	jr nz, .trapped
	bit SUBSTATUS_CANT_RUN, [hl]
	jr nz, .trapped
.free
	and a
	jr .done
.trapped
	scf
.done
	jmp PopBCDEHL

EnemyMonEntrance:
	callfar AI_Switch
	call SetEnemyTurn
	jmp SpikesDamage

BattleMonEntrance:
	call WithdrawMonText

	call SetEnemyTurn
	call PursuitSwitch
	jr c, .ok
	farcall RegeneratorShowPlayer
	call RecallPlayerMon
.ok

	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox

	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call AddBattleParticipant
	call InitBattleMon_Etc
	call SetPlayerTurn
	call SpikesDamage
	ld a, $2
	ld [wMenuCursorY], a
	ret

PassedBattleMonEntrance:
	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox

	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call AddBattleParticipant
	call InitBattleMon
	call SendOutMonText
	; (ResetBatonPassStatus clears the substatus that isn't passed)
	call PassedBattleMonStatus
	call BreakAttraction
	call SendOutPlayerMon
	xor a ; FALSE
	ld [wApplyStatLevelMultipliersToEnemy], a
	call ApplyStatLevelMultiplierOnAllStats
	call EmptyBattleTextbox_LoadTilemapToTempTilemap
	call SetPlayerTurn
	jmp SpikesDamage

BattleMenu_Run:
	call ClearSprites
	call SafeLoadTempTilemapToTilemap
	ld a, $3
	ld [wMenuCursorY], a
	inc a
	ld [wCurrentBattleWindow], a
	ld hl, wBattleMonSpeed
	ld de, wEnemyMonSpeed
	call TryToRunAwayFromBattle
	ld a, FALSE
	ld [wFailedToFlee], a
	ret c
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	ret nz
	jmp BattleMenu

MoveSelectionScreen:
	ld hl, wEnemyMonMoves
	ld a, [wMoveSelectionMenuType]
	dec a
	jr z, .got_menu_type
	dec a
	jr z, .ether_elixer_menu
	call CheckPlayerHasUsableMoves
	ret z ; use Struggle
	ld hl, wBattleMonMoves
	jr .got_menu_type

.ether_elixer_menu
	ld a, MON_MOVES
	call GetPartyParamLocation

.got_menu_type
	ld de, wListMoves_MoveIndicesBuffer
	ld bc, NUM_MOVES
	call CopyBytes
	xor a
	ldh [hBGMapMode], a

	hlcoord 4, 17 - NUM_MOVES - 1
	lb bc, 4, 14
	ld a, [wMoveSelectionMenuType]
	cp $2
	jr nz, .got_dims
	hlcoord 4, 17 - NUM_MOVES - 1 - 4
	lb bc, 4, 14
.got_dims
	call Textbox

	hlcoord 6, 17 - NUM_MOVES
	ld a, [wMoveSelectionMenuType]
	cp $2
	jr nz, .got_start_coord
	hlcoord 6, 17 - NUM_MOVES - 4
.got_start_coord
	ld a, SCREEN_WIDTH
	ld [wListMovesLineSpacing], a
	predef ListMoves

	ld b, 5
	ld a, [wMoveSelectionMenuType]
	cp $2
	ld a, 17 - NUM_MOVES
	jr nz, .got_default_coord
	ld b, 5
	ld a, 17 - NUM_MOVES - 4

.got_default_coord
	ld [w2DMenuCursorInitY], a
	ld a, b
	ld [w2DMenuCursorInitX], a
	ld a, [wMoveSelectionMenuType]
	cp $1
	jr z, .skip_inc
	ld a, [wCurMoveNum]
	inc a

.skip_inc
	ld [wMenuCursorY], a
	ld a, 1
	ld [wMenuCursorX], a
	ld a, [wNumMoves]
	inc a
	ld [w2DMenuNumRows], a
	ld a, 1
	ld [w2DMenuNumCols], a
	ld c, STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP
	ld a, [wMoveSelectionMenuType]
	dec a
	ld b, D_DOWN | D_UP | A_BUTTON
	jr z, .okay
	dec a
	ld b, D_DOWN | D_UP | A_BUTTON | B_BUTTON
	jr z, .okay
	ld a, [wLinkMode]
	and a
	jr nz, .okay
	ld b, D_DOWN | D_UP | A_BUTTON | B_BUTTON | SELECT | START

.okay
	ld a, b
	ld [wMenuJoypadFilter], a
	ld a, c
	ld [w2DMenuFlags1], a
	xor a
	ld [w2DMenuFlags2], a
	ld a, $10
	ld [w2DMenuCursorOffsets], a
	; from the list that was open while the AI thought: keep its cursor on screen
	ld hl, wBattleMenuList
	ld a, [hl]
	ld [hl], 0
	and a
	jr z, .menu_loop
	ld [wMenuCursorY], a
	farcall Place2DMenuCursor
.menu_loop
	ld a, [wMoveSelectionMenuType]
	and a
	jr z, .battle_player_moves
	dec a
	jr nz, .interpret_joypad
	hlcoord 11, 14
	ld de, .empty_string
	call PlaceString
	jr .interpret_joypad

.battle_player_moves
	farcall MoveInfoBox
	farcall GetWeatherImage
	ld a, [wSwappingMove]
	and a
	jr z, .interpret_joypad
	hlcoord 5, 13
	ld bc, SCREEN_WIDTH
	dec a
	call AddNTimes
	ld [hl], "▷"

.interpret_joypad
	ld a, $1
	ldh [hBGMapMode], a
	call ScrollingMenuJoypad
	bit D_UP_F, a
	jmp nz, .pressed_up
	bit D_DOWN_F, a
	jmp nz, .pressed_down
	bit SELECT_F, a
	jmp nz, .pressed_select
	bit START_F, a
	jmp nz, .pressed_start
	bit B_BUTTON_F, a
	; A button
	push af

	xor a
	ld [wSwappingMove], a
	ld a, [wMenuCursorY]
	dec a
	ld [wMenuCursorY], a
	ld b, a
	ld a, [wMoveSelectionMenuType]
	dec a
	jr nz, .not_enemy_moves_process_b

	pop af
	ret

.not_enemy_moves_process_b
	dec a
	ld a, b
	ld [wCurMoveNum], a
	jr nz, .use_move

	pop af
	ret

.use_move
	pop af
	ret nz

	ld hl, wBattleMonPP
	ld a, [wMenuCursorY]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, .no_pp_left
	ld a, [wPlayerDisableCount]
	swap a
	and $f
	dec a
	cp c
	jr z, .move_disabled
	ld a, [wMenuCursorY]
	ld hl, wBattleMonMoves
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]

	; Taunt and Assault Vest block the use of moves with 0 power
	ld b, a ; the index of the current move
	ld hl, BattleText_TauntedNoStatusMoves
	ld a, [wPlayerTauntCount]
	and a
	jr nz, .status_blocked
	ld hl, BattleText_AssaultVestNoStatusMoves
	ld a, [wBattleMonItem]
	cp ASSAULT_VEST
	ld a, b
	jr nz, .skip2
.status_blocked
	push hl
	push bc
	ld a, b
	newfarcall GetMovePower
	pop bc
	pop hl
	and a
	ld a, b
	jr nz, .skip2
	ld a, [wPlayerTauntCount]
	and a
	jr z, .vest
.taunted
	jr .place_textbox_start_over
.vest
	jr .place_textbox_start_over

.skip2
	ld [wCurPlayerMove], a
	xor a
	ret

.move_disabled
	ld hl, BattleText_TheMoveIsDisabled
	jr .place_textbox_start_over

.no_pp_left
	ld hl, BattleText_TheresNoPPLeftForThisMove
.place_textbox_start_over
	push hl
	call ClearSprites
	pop hl
	call StdBattleTextbox
	call SafeLoadTempTilemapToTilemap
	jmp MoveSelectionScreen

.empty_string
	db "@"

.pressed_up
	ld a, [wMenuCursorY]
	and a
	jmp nz, .menu_loop
	ld a, [wNumMoves]
	inc a
	ld [wMenuCursorY], a
	jmp .menu_loop

.pressed_down
	ld a, [wMenuCursorY]
	ld b, a
	ld a, [wNumMoves]
	inc a
	inc a
	cp b
	jmp nz, .menu_loop
	ld a, $1
	ld [wMenuCursorY], a
	jmp .menu_loop

.pressed_select
	ld a, [wSwappingMove]
	and a
	jr z, .start_swap
	call SwapBattleMonMoves

; Fixes the COOLTRAINER glitch
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .transformed
	ld hl, wPartyMon1Moves
	ld a, [wCurBattleMon]
	call GetPartyLocation
	push hl
	call SwapMoveSlots
	pop hl
	ld bc, MON_PP - MON_MOVES
	add hl, bc
	call SwapMoveSlots

.transformed
	xor a
	ld [wSwappingMove], a
	jmp MoveSelectionScreen

.start_swap
	ld a, [wMenuCursorY]
	ld [wSwappingMove], a
	jmp MoveSelectionScreen

.pressed_start
; Show Eff% and move description under the move info box
	ld a, [wMoveSelectionMenuType]
	and a
	jmp nz, .menu_loop

; Preserve cursor so the redraw restores the same move.
	ld a, [wMenuCursorY]
	dec a
	ld [wCurMoveNum], a

; Get hovered move id into wCurSpecies for description/Eff lookups
; wMenuCursorY is 1-based; wBattleMonMoves index is cursor - 1.
	ld a, [wMenuCursorY]
	dec a
	ld c, a
	ld b, 0
	ld hl, wBattleMonMoves
	add hl, bc
	ld a, [hl]
	and a
	jmp z, .menu_loop
	ld [wCurSpecies], a
	ld [wCurPlayerMove], a

	farcall ShowBattleMoveInfo
	jmp MoveSelectionScreen

PartyMenuSwapBattleMonMoves::
; The party's move screen swapped moves wSwappingMove and wMenuCursorY of party
; mon wCurPartyMon: the same in battle, if it's the mon out (not Transformed:
; its moves are the copied ones). Its Encore or Choice lock keeps its move.
	ld a, [wCurPartyMon]
	ld hl, wCurBattleMon
	cp [hl]
	ret nz
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	ret nz
	call SwapBattleMonMoves
	ld a, [wSwappingMove]
	dec a
	ld b, a
	ld a, [wMenuCursorY]
	dec a
	ld c, a
	ld hl, wCurMoveNum
	ld a, [hl]
	cp b
	jr nz, .not_first
	ld [hl], c
	ret

.not_first
	cp c
	ret nz
	ld [hl], b
	ret

SwapBattleMonMoves:
; Swap the battle mon's moves wSwappingMove and wMenuCursorY (from 1), their PP,
; and which of them is Disabled.
	ld hl, wBattleMonMoves
	call SwapMoveSlots
	ld hl, wBattleMonPP
	call SwapMoveSlots
	ld hl, wPlayerDisableCount
	ld a, [hl]
	swap a
	and $f
	ld b, a
	ld a, [wMenuCursorY]
	cp b
	jr nz, .not_swapping_disabled_move
	ld a, [hl]
	and $f
	ld b, a
	ld a, [wSwappingMove]
	swap a
	add b
	ld [hl], a
	ret

.not_swapping_disabled_move
	ld a, [wSwappingMove]
	cp b
	ret nz
	ld a, [hl]
	and $f
	ld b, a
	ld a, [wMenuCursorY]
	swap a
	add b
	ld [hl], a
	ret

SwapMoveSlots:
; Swap bytes wSwappingMove and wMenuCursorY (from 1) of the four at hl.
	push hl
	ld a, [wSwappingMove]
	dec a
	ld c, a
	ld b, 0
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld a, [wMenuCursorY]
	dec a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [de]
	ld b, [hl]
	ld [hl], a
	ld a, b
	ld [de], a
	ret

CheckPlayerHasUsableMoves:
	ldmove STRUGGLE
	ld [wCurPlayerMove], a
	call PlayerHasPickableMove
	ret nz
.force_struggle
	ld hl, BattleText_MonHasNoMovesLeft
	call StdBattleTextbox
	xor a
	ret

PlayerHasPickableMove::
; nz if the player's mon has a move MoveSelectionScreen lets it pick: PP left,
; not Disabled, and not a status move (power 0) while Taunted or holding an
; Assault Vest. Else Struggle.
	ld a, [wPlayerDisableCount]
	swap a
	and $f
	ld e, a ; the Disabled move's slot + 1 (0: none)
	ld hl, wBattleMonPP
	ld bc, wBattleMonMoves
	ld d, 0
.loop
	inc d
	ld a, d
	cp NUM_MOVES + 1
	ret z
	ld a, [hli]
	and PP_MASK
	jr z, .next
	ld a, d
	cp e
	jr z, .next
	ld a, [wPlayerTauntCount]
	and a
	jr nz, .status_blocked
	ld a, [wBattleMonItem]
	cp ASSAULT_VEST
	jr nz, .found
.status_blocked
	ld a, [bc]
	newfarcall MoveData_GetPower
	and a
	ret nz
.next
	inc bc
	jr .loop

.found
	inc a ; nz
	ret

ParseEnemyAction:
	ld a, [wEnemyIsSwitching]
	and a
	ret nz
	ld a, [wLinkMode]
	and a
	jr z, .not_linked
	call EmptyBattleTextbox_LoadTilemapToTempTilemap
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	call z, LinkBattleSendReceiveAction
	call SafeLoadTempTilemapToTilemap
	ld a, [wBattleAction]
	cp BATTLEACTION_STRUGGLE
	jr z, .struggle
	cp BATTLEACTION_SKIPTURN
	jr z, .skip_turn
	cp BATTLEACTION_SWITCH1
	jmp nc, ResetVarsForSubstatusRage
	ld [wCurEnemyMoveNum], a
	ld c, a
	ld a, [wEnemySubStatus1]
	bit SUBSTATUS_ROLLOUT, a
	jmp nz, .skip_load
	ld a, [wEnemySubStatus3]
	and 1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE
	jmp nz, .skip_load

	ld hl, wEnemySubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	ld a, [wLastEnemyMove]
	jr nz, .finish
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	jr .finish

.not_linked
	ld hl, wEnemySubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	jr z, .skip_encore
	call SetEncoredEnemyMoveNum
	jr .finish

.skip_encore
	call CheckEnemyLockedIn
	jmp nz, ResetVarsForSubstatusRage
.continue
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	ld b, NUM_MOVES
.loop
	ld a, [hl]
	and a
	jr z, .struggle
	ld a, [wEnemyDisabledMove]
	cp [hl]
	jr z, .disabled
	ld a, [de]
	and PP_MASK
	jr nz, .enough_pp
.disabled
	inc hl
	inc de
	dec b
	jr nz, .loop
.struggle
	ldmove STRUGGLE
	jr .finish

.skip_turn
	ld a, $ff
	jr .finish

.enough_pp
	ld a, [wBattleMode]
	dec a
	jr nz, .skip_load
; wild
.loop2
	ld hl, wEnemyMonMoves
	call BattleRandom
	maskbits NUM_MOVES
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [wEnemyDisableCount]
	swap a
	and $f
	dec a
	cp c
	jr z, .loop2
	ld a, [hl]
	and a
	jr z, .loop2
	ld hl, wEnemyMonPP
	add hl, bc
	ld b, a
	ld a, [hl]
	and PP_MASK
	jr z, .loop2
	; pick again if it can't affect the player and another move can
	push bc
	farcall AI_WildRerollImmuneMove
	pop bc
	jr c, .loop2
	ld a, c
	ld [wCurEnemyMoveNum], a
	ld a, b
.finish
	ld [wCurEnemyMove], a
.skip_load
	call SetEnemyTurn
	callfar UpdateMoveData
	xor a
	ld [wEnemyCharging], a
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_PROTECT
	ret z
	cp EFFECT_KINGS_SHIELD
	ret z
	xor a
	ld [wEnemyProtectCount], a
	ret

ResetVarsForSubstatusRage:
	xor a
	ld [wEnemyProtectCount], a
	ret

SetEncoredEnemyMoveNum:
; The enemy is locked into wLastEnemyMove (Encore or a Choice item): set
; wCurEnemyMoveNum to its slot, so its own PP is used. Returns a = the move.
	ld a, [wLastEnemyMove]
	ld b, a
	ld hl, wEnemyMonMoves
	ld c, 0
.loop
	ld a, [hli]
	cp b
	jr z, .found
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
	ld a, b
	ret

.found
	ld a, c
	ld [wCurEnemyMoveNum], a
	ld a, b
	ret

CheckEnemyLockedIn:
	ld a, [wEnemySubStatus4]
	and 1 << SUBSTATUS_RECHARGE
	ret nz

	ld hl, wEnemySubStatus3
	ld a, [hl]
	and 1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE
	ret nz

	ld hl, wEnemySubStatus1
	bit SUBSTATUS_ROLLOUT, [hl]
	ret

LinkBattleSendReceiveAction:
	farjp _LinkBattleSendReceiveAction

LoadEnemyMon:
; Initialize enemy monster parameters
; To do this we pull the species from wTempEnemyMonSpecies

; Notes:
;   BattleRandom is used to ensure sync between Game Boys

; Clear the whole enemy mon struct (wEnemyMon)
	xor a
	ld hl, wEnemyMonSpecies
	ld bc, wEnemyMonEnd - wEnemyMon
	call ByteFill

; We don't need to be here if we're in a link battle
	ld a, [wLinkMode]
	and a
	jmp nz, InitEnemyMon

; and also not in a BattleTower-Battle
	ld a, [wInBattleTowerBattle]
	bit 0, a
	jmp nz, InitEnemyMon

; Make sure everything knows what species we're working with
	ld a, [wTempEnemyMonSpecies]
	ld [wEnemyMonSpecies], a
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a

; Grab the BaseData for this species
	call GetBaseData

; Let's get the item:

; Is the item predetermined?
	ld a, [wBattleMode]
	dec a
	jr z, .WildItem

; If we're in a trainer battle, the item is in the party struct
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1Item
	call GetPartyLocation ; bc = PartyMon[wCurPartyMon] - wPartyMons
	ld a, [hl]
	jr .UpdateItem

.WildItem:
; In a wild battle, we pull from the item slots in BaseData

; Force Item1
; Used for Ho-Oh, Lugia and Snorlax encounters
	ld a, [wBattleType]
	cp BATTLETYPE_FORCEITEM
	ld a, [wBaseItem1]
	jr z, .UpdateItem

; Failing that, it's all up to chance (89% NO_ITEM / 10% Item1 / 1% Item2).
; _RollWildHeldItem (Crystal Features 1) writes the result to wEnemyMonItem.
	farcall _RollWildHeldItem
	jr .ItemSet

.UpdateItem:
	ld [wEnemyMonItem], a

.ItemSet:
; Initialize DVs

; If we're in a trainer battle, DVs are predetermined
	ld a, [wBattleMode]
	and a
	jr z, .InitDVs

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr z, .InitDVs

; Restore transformed enemy's nature, Hidden Power type, Unown form, and DVs
	ld hl, wEnemyBackupAway
	ld de, wEnemyMonAway
rept 4
	ld a, [hli]
	ld [de], a
	inc de
endr
	ld a, [hl]
	ld [de], a
	jmp .Happiness

.InitDVs:
	ld a, [wBattleMode]
	dec a
	jr z, .WildDVs

; Trainer DVs, nature, Hidden Power type, and Unown form
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1Away
	call GetPartyLocation
	ld a, [wBattleMode]
	and a
	jr z, .GiftUnownForm
	ld a, [hli]
	ld [wEnemyMonAway], a
	ld a, [hli]
	ld [wEnemyMonHiddenPowerType], a
	ld a, [hli]
	ld [wEnemyMonUnownForm], a
	jr .GotUnownForm

.GiftUnownForm:
; Not in a battle: a Pokemon given to the player that goes to a box
	inc hl
	inc hl
	inc hl
	push hl
	newfarcall GenerateNature
	ld [wEnemyMonAway], a
	newfarcall GenerateHiddenPowerType
	ld [wEnemyMonHiddenPowerType], a
	newfarcall GenerateUnownForm
	ld [wEnemyMonUnownForm], a
	pop hl

.GotUnownForm:
	ld b, [hl]
	inc hl
	ld c, [hl]
	jr .UpdateDVs

.WildDVs:
; Wild DVs
; Here's where the fun starts
	newfarcall GenerateNature
	ld [wEnemyMonAway], a
	newfarcall GenerateHiddenPowerType
	ld [wEnemyMonHiddenPowerType], a

; Shininess goes in wEnemyMonUnownForm now; the Unown letter is added to it
; below without touching that bit, and Magikarp's DV rerolls keep it.

; Shininess and DVs already rolled for the pokepic shown before this battle
; (so the picture showed whether it's shiny): use them. Used up either way.
	ld hl, wPokepicWildSpecies
	ld a, [hli]
	or [hl]
	jr z, .no_pokepic_dvs
	dec hl
	ld a, [wTempEnemyMonSpecies]
	newfarcall CompareSpeciesIndex
	ld [hl], 0 ; used up (ld leaves the flags alone)
	inc hl
	ld [hl], 0
	jr nz, .no_pokepic_dvs
	ld a, [wPokepicWildForm]
	ld [wEnemyMonUnownForm], a
	ld a, [wPokepicWildDVs]
	ld b, a
	ld a, [wPokepicWildDVs + 1]
	ld c, a
	jr .UpdateDVs

.no_pokepic_dvs
	ld a, [wBattleType]
; Register a contains wBattleType

; Forced shiny battle type
; Used by Red Gyarados at Lake of Rage
	cp BATTLETYPE_FORCESHINY
	jr nz, .RollShininess

	ld a, SHINY_MASK
	ld [wEnemyMonUnownForm], a
	lb bc, ATKDEFDV_SHINY, SPDSPCDV_SHINY ; $ff / $ff
	jr .UpdateDVs

.RollShininess:
	ld a, [wTempEnemyMonSpecies]
	newfarcall RollWildShininess
	ld [wEnemyMonUnownForm], a

.GenerateDVs:
	call RollWildDVs

.UpdateDVs:
	farcall SetUpSelfDVs
; Input DVs in register bc
	ld hl, wEnemyMonDVs
	ld a, b
	ld [hli], a
	ld [hl], c

; We've still got more to do if we're dealing with a wild monster
	ld a, [wBattleMode]
	dec a
	jmp nz, .Happiness

; Species-specfic:

; Unown
	ld a, [wTempEnemyMonSpecies]
	cpspecies UNOWN
	jr nz, .Magikarp

; The letter is rolled on its own (it isn't part of the DVs), so a shiny
; Unown can be any letter.
.UnownLetter:
	call BattleRandom
	and UNOWN_FORM_MASK
	cp NUM_UNOWN
	jr nc, .UnownLetter
	ld b, a
	ld a, [wEnemyMonUnownForm]
	and SHINY_MASK ; keep the shininess rolled above
	or b
	ld [wEnemyMonUnownForm], a
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
; Can't use any letters that haven't been unlocked
	call CheckUnownLetter
	jr c, .UnownLetter ; try again

.Magikarp:
; These filters are untranslated.
; They expect at wMagikarpLength a 2-byte value in mm,
; but the value is in feet and inches (one byte each).

; The first filter is supposed to make very large Magikarp even rarer,
; by targeting those 1600 mm (= 5'3") or larger.
; After the conversion to feet, it is unable to target any,
; since the largest possible Magikarp is 5'3", and $0503 = 1283 mm.
	ld a, [wTempEnemyMonSpecies]
	cpspecies MAGIKARP
	jr nz, .Happiness

; Get Magikarp's length
	ld de, wEnemyMonDVs
	ld bc, wPlayerID
	callfar CalcMagikarpLength

; No reason to keep going if length > 1536 mm (i.e. if HIGH(length) > 6 feet)
	ld a, [wMagikarpLength]
	cp 5
	jr nz, .CheckMagikarpArea

; 5% chance of skipping both size checks
	call Random
	cp 5 percent
	jr c, .CheckMagikarpArea
; Try again if length >= 1616 mm (i.e. if LOW(length) >= 4 inches)
	ld a, [wMagikarpLength + 1]
	cp 4
	jr nc, .GenerateDVs

; 20% chance of skipping this check
	call Random
	cp 20 percent - 1
	jr c, .CheckMagikarpArea
; Try again if length >= 1600 mm (i.e. if LOW(length) >= 3 inches)
	ld a, [wMagikarpLength + 1]
	cp 3
	jmp nc, .GenerateDVs

.CheckMagikarpArea:
	ld a, [wMapGroup]
	cp GROUP_LAKE_OF_RAGE
	jr nz, .Happiness
	ld a, [wMapNumber]
	cp MAP_LAKE_OF_RAGE
	jr nz, .Happiness
; 40% chance of not flooring
	call Random
	cp 39 percent + 1
	jr c, .Happiness
; Try again if length < 1024 mm (i.e. if HIGH(length) < 3 feet)
	ld a, [wMagikarpLength]
	cp 3
	jmp c, .GenerateDVs ; try again

; Finally done with DVs

.Happiness:
; Set happiness
	ld a, [wBattleMode]
	dec a
	ld a, $ff				; Give the enemy mon max happiness
	jr nz, .load_happiness	; if it's a Trainer battle.
	ld a, BASE_HAPPINESS
.load_happiness
	ld [wEnemyMonHappiness], a
; Set level
	ld a, [wCurPartyLevel]
	ld [wEnemyMonLevel], a
; Fill stats
	ld de, wEnemyMonMaxHP
	ld b, FALSE
	ld hl, wEnemyMonDVs - (MON_DVS - MON_EVS + 1)
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .no_evs
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1EVs - 1
	call GetPartyLocation
	ld b, TRUE
.no_evs
	predef CalcMonStats

; If we're in a trainer battle,
; get the rest of the parameters from the party struct
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr z, .OpponentParty

; If we're in a wild battle, check wild-specific stuff
	and a
	jr z, .TreeMon

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .Moves

.TreeMon:
; If we're headbutting trees, some monsters enter battle asleep
	call CheckSleepingTreeMon
	ld a, TREEMON_SLEEP_TURNS
	jr c, .UpdateStatus
; Otherwise, no status
	xor a

.UpdateStatus:
	ld hl, wEnemyMonStatus
	ld [hli], a

; Unused byte
	xor a
	ld [hli], a

; Full HP..
	ld a, [wEnemyMonMaxHP]
	ld [hli], a
	ld a, [wEnemyMonMaxHP + 1]
	ld [hl], a

	ld a, [wBattleType]
	jr .Moves

.OpponentParty:
; Get HP from the party struct
	ld hl, (wOTPartyMon1HP + 1)
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld a, [hld]
	ld [wEnemyMonHP + 1], a
	ld a, [hld]
	ld [wEnemyMonHP], a

; Make sure everything knows which monster the opponent is using
	ld a, [wCurPartyMon]
	ld [wCurOTMon], a

; Get status from the party struct
	dec hl
	ld a, [hl] ; OTPartyMonStatus
	ld [wEnemyMonStatus], a

.Moves:
	ld hl, wBaseType1
	ld de, wEnemyMonType1
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a

; Get moves
	ld de, wEnemyMonMoves
; Are we in a trainer battle?
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .WildMoves
; Then copy moves from the party struct
	ld hl, wOTPartyMon1Moves
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld bc, NUM_MOVES
	call CopyBytes
	jr .PP

.WildMoves:
; Clear wEnemyMonMoves
	xor a
	ld h, d
	ld l, e
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld [wSkipMovesBeforeLevelUp], a
; Fill moves based on level
	predef FillMoves
	farcall ApplyWildAreaSpecialMove

.PP:
; Trainer battle?
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr z, .TrainerPP

; Fill wild PP
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	predef FillPP
	jr .Finish

.TrainerPP:
; Copy PP from the party struct
	ld hl, wOTPartyMon1PP
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld de, wEnemyMonPP
	ld bc, NUM_MOVES
	call CopyBytes

.Finish:
; Copy the first five base stats (the enemy mon's base Sp. Atk
; is also used to calculate Sp. Def stat experience)
	ld hl, wBaseStats
	ld de, wEnemyMonBaseStats
	ld b, NUM_STATS - 1
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .loop

	ld a, [wBaseCatchRate]
	ld [de], a
	inc de

	ld a, [wBaseExp]
	ld [de], a

	ld a, [wTempEnemyMonSpecies]
	ld [wNamedObjectIndex], a

; Did we catch it?
	ld a, [wBattleMode]
	and a
	ret z

; Update enemy nickname
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE?
	jr z, .no_nickname
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_NICKNAME_F, a
	jr z, .no_nickname
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMonNicknames
	ld bc, MON_NAME_LENGTH
	call AddNTimes
	jr .got_nickname
.no_nickname
	call GetPokemonName
	ld hl, wStringBuffer1
.got_nickname
	ld de, wEnemyMonNickname
	ld bc, MON_NAME_LENGTH
	call CopyBytes

; Saw this mon
	ld a, [wTempEnemyMonSpecies]
	call SetSeenMon

	ld hl, wEnemyMonStats
	ld de, wEnemyStats
	ld bc, NUM_BATTLE_STATS * 2
	call CopyBytes

	jmp ApplyStatusEffectOnEnemyStats

CheckSleepingTreeMon:
; Return carry if species is in the list
; for the current time of day

; Don't do anything if this isn't a tree encounter
	ld a, [wBattleType]
	cp BATTLETYPE_TREE
	jr nz, .NotSleeping

; Get list for the time of day
	ld hl, AsleepTreeMonsMorn
	ld a, [wTimeOfDay]
	cp DAY_F
	jr c, .Check
	ld hl, AsleepTreeMonsDay
	jr z, .Check
	ld hl, AsleepTreeMonsNite
	; fallthrough

.Check:
	ld a, [wTempEnemyMonSpecies]
	call IsInSpeciesList
; If it's a match, the opponent is asleep
	ret c

.NotSleeping:
	and a
	ret

INCLUDE "data/wild/treemons_asleep.asm"

CheckUnownLetter:
; Return carry if the Unown letter hasn't been unlocked yet

	ld a, [wUnlockedUnowns]
	ld c, a
	ld de, 0

.loop

; Don't check this set unless it's been unlocked
	srl c
	jr nc, .next

; Is our letter in the set?
	ld hl, UnlockedUnownLetterSets
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a

	push de
	ld a, [wUnownLetter]
	ld de, 1
	push bc
	call IsInArray
	pop bc
	pop de

	jr c, .match

.next
; Make sure we haven't gone past the end of the table
	inc e
	inc e
	ld a, e
	cp NUM_UNLOCKED_UNOWN_SETS * 2
	jr c, .loop

; Hasn't been unlocked, or the letter is invalid
	scf
	ret

.match
; Valid letter
	and a
	ret

INCLUDE "data/wild/unlocked_unowns.asm"

BattleWinSlideInEnemyTrainerFrontpic:
	xor a
	ld [wTempEnemyMonSpecies], a
	call FinishBattleAnim
	ld a, [wOtherTrainerClass]
	ld [wTrainerClass], a
	ld de, vTiles2
	callfar GetTrainerPic
	hlcoord 19, 0
	ld c, 0

.outer_loop
	inc c
	ld a, c
	cp 7
	ret z
	xor a
	ldh [hBGMapMode], a
	ldh [hBGMapThird], a
	ld d, $0
	push bc
	push hl

.inner_loop
	call .CopyColumn
	inc hl
	ld a, 7
	add d
	ld d, a
	dec c
	jr nz, .inner_loop

	ld a, $1
	ldh [hBGMapMode], a
	ld c, 4
	call DelayFrames
	pop hl
	pop bc
	dec hl
	jr .outer_loop

.CopyColumn:
	push hl
	push de
	push bc
	ld e, 7

.loop
	ld [hl], d
	ld bc, SCREEN_WIDTH
	add hl, bc
	inc d
	dec e
	jr nz, .loop
	jmp PopBCDEHL

ApplyStatusEffectOnPlayerStats:
	ld a, 1
	jr ApplyStatusEffectOnStats

ApplyStatusEffectOnEnemyStats:
	xor a

ApplyStatusEffectOnStats:
	ldh [hBattleTurn], a
	call ApplyPrzEffectOnSpeed
	call ApplyFrbEffectOnSpclAttack
	call ApplyChoiceScarfEffectOnSpeed
	call ApplyTrickStickEffectOnSpeed
	call ApplyStallEffectOnSpeed
	jmp ApplyBrnEffectOnAttack

ApplyFrbEffectOnSpclAttack:
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy

	ld a, [wBattleMonSpecies]
	call DoesMonHaveResilience
	ret c

	ld a, [wBattleMonStatus]
	and 1 << FRZ
	ret z
	ld hl, wBattleMonSpclAtk + 1
	jr .proceed

.enemy
	ld a, [wEnemyMonSpecies]
	call DoesMonHaveResilience
	ret c

	ld a, [wEnemyMonStatus]
	and 1 << FRZ
	ret z
	ld hl, wEnemyMonSpclAtk + 1
.proceed
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .ok
	ld b, $1 ; min special attack

.ok
	ld [hl], b
	ret

ApplyPrzEffectOnSpeed:
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy

	ld a, [wBattleMonSpecies]
	call DoesMonHaveResilience
	ret c

	ld a, [wBattleMonStatus]
	and 1 << PAR
	ret z
	ld hl, wBattleMonSpeed + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .player_ok
	ld b, $1 ; min speed

.player_ok
	ld [hl], b
	ret

.enemy
	ld a, [wEnemyMonSpecies]
	call DoesMonHaveResilience
	ret c

	ld a, [wEnemyMonStatus]
	and 1 << PAR
	ret z
	ld hl, wEnemyMonSpeed + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .enemy_ok
	ld b, $1 ; min speed

.enemy_ok
	ld [hl], b
	ret

; ====================
; === Choice Scarf ===
; ====================
ApplyChoiceScarfEffectOnSpeed:
; boost the user's speed by 50% while it holds a choice scarf
; runs right after the turn is switched
; so hbattleturn is the opposite of the mon whose stats were just calculated
; (same convention as ApplyPrzEffectOnSpeed)
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy

	ld a, [wBattleMonItem]
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_CHOICE_SCARF
	ret nz
	ld hl, wBattleMonSpeed + 1
	jr .boost

.enemy
	ld a, [wEnemyMonItem]
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_CHOICE_SCARF
	ret nz
	ld hl, wEnemyMonSpeed + 1

.boost
	ld a, [hld]
	ld e, a ; low byte
	ld d, [hl] ; high byte
	push hl
	ld h, d
	ld l, e
	srl d
	rr e ; de = Speed / 2
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld [hl], d
	inc hl
	ld [hl], e
	ret

; =======================
; === Ability: Stall ====
; =======================
ApplyStallEffectOnSpeed:
; A Stall mon's Speed is 0 in battle (hBattleTurn: nonzero for the player's
; mon, like ApplyPrzEffectOnSpeed). Run after every other Speed change.
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyMonSpeed
	ld a, [wEnemyMonSpecies]
	jr z, .got_mon
	ld hl, wBattleMonSpeed
	ld a, [wBattleMonSpecies]
.got_mon
	push hl
	ld hl, StallPokemon
	call IsInAbilityList
	pop hl
	ret nc
	xor a
	ld [hli], a
	ld [hl], a
	ret

INCLUDE "data/abilities/speed_abilities/stall_mons.asm"

ApplyTrickStickEffectOnSpeed:
; quarter the holder's Speed while it holds a Trick Stick
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy

	ld a, [wBattleMonItem]
	cp TRICK_STICK
	ret nz
	ld hl, wBattleMonSpeed + 1
	jr .quarter

.enemy
	ld a, [wEnemyMonItem]
	cp TRICK_STICK
	ret nz
	ld hl, wEnemyMonSpeed + 1

.quarter
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .ok
	ld b, $1

.ok
	ld [hl], b
	ret

ApplyBrnEffectOnAttack:
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy

	ld a, [wBattleMonSpecies]
	call DoesMonHaveResilience
	ret c

	ld a, [wBattleMonSpecies]
	call DoesMonHaveGuts
	ret c

	ld a, [wBattleMonStatus]
	and 1 << BRN
	ret z
	ld hl, wBattleMonAttack + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .player_ok
	ld b, $1 ; min attack

.player_ok
	ld [hl], b
	ret

.enemy
	ld a, [wEnemyMonSpecies]
	call DoesMonHaveResilience
	ret c

	ld a, [wEnemyMonSpecies]
	call DoesMonHaveGuts
	ret c

	ld a, [wEnemyMonStatus]
	and 1 << BRN
	ret z
	ld hl, wEnemyMonAttack + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	srl a
	rr b
	ld [hli], a
	or b
	jr nz, .enemy_ok
	ld b, $1 ; min attack

.enemy_ok
	ld [hl], b
	ret

DoesMonHaveResilience:
	push hl
	push de
	push bc
	ld hl, Core_ResiliencePokemon
	call IsInAbilityList ; (not while Neutralizing Gas suppresses it)
	pop bc
	pop de
	pop hl
	jr c, .yes
	xor a
	ret

.yes
	scf
	ret

Core_ResiliencePokemon:
INCLUDE "data/abilities/defensive_abilities/resilience_mons.asm" ; (the battle's list)

DoesMonHaveGuts:
	push hl
	push de
	push bc
	ld hl, Core_GutsPokemon
	call IsInAbilityList ; (not while Neutralizing Gas suppresses it)
	pop bc
	pop de
	pop hl
	jr c, .yes
	xor a
	ret

.yes
	scf
	ret

Core_GutsPokemon:
INCLUDE "data/abilities/attack_boosting_abilities/guts_mons.asm" ; (the battle's list)

ApplyStatLevelMultiplierOnAllStats:
; Apply StatLevelMultipliers on all 5 Stats
	ld c, 0
.stat_loop
	call ApplyStatLevelMultiplier
	inc c
	ld a, c
	cp NUM_BATTLE_STATS
	jr nz, .stat_loop
	ret

ApplyStatLevelMultiplier:
	push bc
	push bc
	ld a, [wApplyStatLevelMultipliersToEnemy]
	and a
	ld a, c
	ld hl, wBattleMonAttack
	ld de, wPlayerStats
	ld bc, wPlayerAtkLevel
	jr z, .got_pointers
	ld hl, wEnemyMonAttack
	ld de, wEnemyStats
	ld bc, wEnemyAtkLevel

.got_pointers
	add c
	ld c, a
	jr nc, .okay
	inc b
.okay
	ld a, [bc]
	pop bc
	ld b, a
	push bc
	sla c
	ld b, 0
	add hl, bc
	ld a, c
	add e
	ld e, a
	jr nc, .okay2
	inc d
.okay2
	pop bc
	push hl
	ld hl, StatLevelMultipliers_Applied
	dec b
	sla b
	ld c, b
	ld b, 0
	add hl, bc
	xor a
	ldh [hMultiplicand + 0], a
	ld a, [de]
	ldh [hMultiplicand + 1], a
	inc de
	ld a, [de]
	ldh [hMultiplicand + 2], a
	ld a, [hli]
	ldh [hMultiplier], a
	call Multiply
	ld a, [hl]
	ldh [hDivisor], a
	ld b, 4
	call Divide
	pop hl

; Cap at 999.
	ldh a, [hQuotient + 3]
	sub LOW(MAX_STAT_VALUE)
	ldh a, [hQuotient + 2]
	sbc HIGH(MAX_STAT_VALUE)
	jr c, .okay3

	ld a, HIGH(MAX_STAT_VALUE)
	ldh [hQuotient + 2], a
	ld a, LOW(MAX_STAT_VALUE)
	ldh [hQuotient + 3], a

.okay3
	ldh a, [hQuotient + 2]
	ld [hli], a
	ld b, a
	ldh a, [hQuotient + 3]
	ld [hl], a
	or b
	jr nz, .okay4
	inc [hl]

.okay4
	pop bc
	ret

INCLUDE "data/battle/stat_multipliers_2.asm"

_LoadBattleFontsHPBar:
	farjp LoadBattleFontsHPBar

_LoadHPBar:
	farjp LoadHPBar

RollWildDVs::
; Random wild DVs in bc. Shininess is rolled apart (RollShininess). Also used
; for a wild pokepic (PrerollWildPokepic) and for trainer mons without
; specified DVs (TryAddMonToParty).
	call BattleRandom
	ld b, a
	call BattleRandom
	ld c, a
	ret

EmptyBattleTextbox:
	ld hl, .empty
	jmp BattleTextbox

.empty:
	text_end

_BattleRandom::
; If the normal RNG is used in a link battle it'll desync.
; To circumvent this a shared PRNG is used instead.

; But if we're in a non-link battle we're safe to use it
	ld a, [wLinkMode]
	and a
	jmp z, Random

; The PRNG operates in streams of 10 values.

; Which value are we trying to pull?
	push hl
	push bc
	ld a, [wLinkBattleRNCount]
	ld c, a
	ld b, 0
	ld hl, wLinkBattleRNs
	add hl, bc
	inc a
	ld [wLinkBattleRNCount], a

; If we haven't hit the end yet, we're good
	cp 10 - 1 ; Exclude last value. See the closing comment
	ld a, [hl]
	pop bc
	pop hl
	ret c

; If we have, we have to generate new pseudorandom data
; Instead of having multiple PRNGs, ten seeds are used
	push hl
	push bc
	push af

; Reset count to 0
	xor a
	ld [wLinkBattleRNCount], a
	ld hl, wLinkBattleRNs
	ld b, 10 ; number of seeds

; Generate next number in the sequence for each seed
; a[n+1] = (a[n] * 5 + 1) % 256
.loop
	; get last #
	ld a, [hl]

	; a * 5 + 1
	ld c, a
	add a
	add a
	add c
	inc a

	; update #
	ld [hli], a
	dec b
	jr nz, .loop

; This has the side effect of pulling the last value first,
; then wrapping around. As a result, when we check to see if
; we've reached the end, we check the one before it.

	pop af
	pop bc
	pop hl
	ret

Call_PlayBattleAnim_OnlyIfVisible:
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret nz

Call_PlayBattleAnim:
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	call WaitBGMap
	predef_jump PlayBattleAnim

FinishBattleAnim:
	push af
	push bc
	push de
	push hl
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	call DelayFrame
	pop hl
	pop de
	pop bc
	pop af
	ret

GiveExperiencePoints:
; Give experience.
; Don't give experience if linked or in the Battle Tower.
	ld a, [wLinkMode]
	and a
	ret nz

	ld a, [wInBattleTowerBattle]
	bit 0, a
	ret nz

	xor a
	ld [wCurPartyMon], a
	ld bc, wPartyMon1Species

.loop
	ld hl, MON_HP
	add hl, bc
	ld a, [hli]
	or [hl]
	jmp z, .next_mon ; fainted

	push bc
	ld hl, wBattleParticipantsNotFainted
	ld a, [wCurPartyMon]
	ld c, a
	ld b, CHECK_FLAG
	ld d, 0
	predef SmallFarFlagAction
	ld a, c
	and a
	pop bc
	jmp z, .next_mon

; Give EVs
; e bit 0: Pokérus; bit 1: Power Belt mod (each doubles EVs, stacking to 4x)
	ld e, 0
	ld hl, MON_POKERUS
	add hl, bc
	ld a, [hl]
	and a
	jr z, .no_pokerus
	set 0, e
.no_pokerus
	ld a, MOD_POWER_BELT
	newfarcall CheckMod
	jr z, .no_power_belt
	set 1, e
.no_power_belt
	ld hl, MON_EVS
	add hl, bc
	push bc
	ld a, [wEnemyMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
; EV yield format: %hhaaddss %ttff0000
; h = hp, a = atk, d = def, s = spd
; t = sat, f = sdf, 0 = unused bits
	ld a, [wBaseHPAtkDefSpdEVs]
	ld b, a
	ld c, NUM_STATS ; six EVs
.ev_loop
	rlc b
	rlc b
	ld a, b
	and %11
	bit 0, e
	jr z, .no_pokerus_boost
	add a
.no_pokerus_boost
	bit 1, e
	jr z, .no_power_belt_boost
	add a
.no_power_belt_boost
	add [hl]
	jr c, .ev_overflow
	cp MAX_EV + 1
	jr c, .got_ev
.ev_overflow
	ld a, MAX_EV
.got_ev
	ld [hli], a
	dec c
	jr z, .evs_done
; Use the second byte for Sp.Atk and Sp.Def
	ld a, c
	cp 2 ; two stats left, Sp.Atk and Sp.Def
	jr nz, .ev_loop
	ld a, [wBaseSpAtkSpDefEVs]
	ld b, a
	jr .ev_loop
.evs_done
	pop bc
	ld hl, MON_LEVEL
	add hl, bc
	newfarcall GetLevelCap
	ld d, a
	ld a, [hl]
	cp d
	jmp nc, .next_mon

; "Experience Gain" set to Zero: give nothing and say nothing.
; Without this the regular text would report "gained 0 EXP points",
; and the mon would still be handed an experience bar animation.
	ld a, [wTextboxFlags]
	bit ZERO_EXP_F, a
	jmp nz, .next_mon
	push bc

	; Original Gen II formula: (BaseExp × EnemyLevel) ÷ 7
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, [wEnemyMonBaseExp]
	ldh [hMultiplicand + 2], a
	ld a, [wEnemyMonLevel]
	ldh [hMultiplier], a
	call Multiply
	ld a, 7
	ldh [hDivisor], a
	ld b, 4
	call Divide

	; Now apply level scaling to the result
	; Scaling factor = ((EnemyLevel + 10) / (PlayerLevel + 10))^3
	; This aggressively penalizes higher-level Pokémon fighting lower-level enemies

	; check if exp scaling is turned on
	ld a, [wOptions2]
	bit SCALED_EXP, a
	jr z, .skip_exp_scaling

	; Chansey and Blissey always give unscaled (normal) experience,
	; even when Experience Gain is set to Scaled. They are the classic
	; EXP-training targets, so the level-scaling penalty is skipped.
	ld a, [wEnemyMonSpecies]
	ld hl, UnscaledExpMons
	call IsInSpeciesList
	jr c, .skip_exp_scaling

	; Get player mon's level
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Species
	call GetPartyLocation
	ld bc, MON_LEVEL
	add hl, bc
	ld a, [hl]               ; a = player level
	ld b, a

	; Calculate scaling numerator: (EnemyLevel + 10)
	ld a, [wEnemyMonLevel]
	add 10
	ld c, a                  ; c = enemy_level + 10

	; Calculate scaling denominator: (PlayerLevel + 10)
	ld a, b                  ; player level
	add 10
	ld d, a                  ; d = player_level + 10

	; Move base exp quotient to multiplicand for scaling
	ldh a, [hQuotient + 2]
	ldh [hMultiplicand + 1], a
	ldh a, [hQuotient + 3]
	ldh [hMultiplicand + 2], a
	xor a
	ldh [hMultiplicand + 0], a

	; --- First multiply: multiply by (EnemyLevel + 10) ---
	ld a, c
	ldh [hMultiplier], a
	call Multiply

	; --- First divide: divide by (PlayerLevel + 10) ---
	ld a, d
	ldh [hDivisor], a
	ld b, 4
	call Divide

	; --- Second multiply: multiply by (EnemyLevel + 10) again ---
	ldh a, [hQuotient + 1]
	ldh [hMultiplicand + 0], a
	ldh a, [hQuotient + 2]
	ldh [hMultiplicand + 1], a
	ldh a, [hQuotient + 3]
	ldh [hMultiplicand + 2], a

	ld a, c
	ldh [hMultiplier], a
	call Multiply

	; --- Second divide: divide by (PlayerLevel + 10) again ---
	ld a, d
	ldh [hDivisor], a
	ld b, 4
	call Divide

	; --- Third multiply: multiply by (EnemyLevel + 10) again (cubing the ratio) ---
	ldh a, [hQuotient + 1]
	ldh [hMultiplicand + 0], a
	ldh a, [hQuotient + 2]
	ldh [hMultiplicand + 1], a
	ldh a, [hQuotient + 3]
	ldh [hMultiplicand + 2], a

	ld a, c
	ldh [hMultiplier], a
	call Multiply

	; --- Third divide: divide by (PlayerLevel + 10) again ---
	ld a, d
	ldh [hDivisor], a
	ld b, 4
	call Divide

.skip_exp_scaling:
	call CapExpAt65535
; Boost Experience for traded Pokemon
	pop bc
	ld hl, MON_ID
	add hl, bc
	ld a, [wPlayerID]
	cp [hl]
	jr nz, .boosted
	inc hl
	ld a, [wPlayerID + 1]
	cp [hl]
	ld a, 0
	jr z, .no_boost

.boosted
	call BoostExp
	ld a, 1

.no_boost
; Boost experience for a Trainer Battle
	ld [wStringBuffer2 + 2], a
	ld a, [wBattleMode]
	dec a
	call nz, BoostExp
; Boost experience for Lucky Egg
	push bc
	ld a, MON_ITEM
	call GetPartyParamLocation
	ld a, [hl]
	cp LUCKY_EGG
	call z, BoostExp

; Rematch trainers give 1/4 of the EXP
	call QuarterRematchExp

	ldh a, [hQuotient + 3]
	ld [wStringBuffer2 + 1], a
	ldh a, [hQuotient + 2]
	ld [wStringBuffer2], a
	ld a, [wCurPartyMon]
	ld hl, wPartyMonNicknames
	call GetNickname
	ld a, [wExpShare]
	and a
	jr nz, .ExpShareON

	; Skip regular exp text if fast battles is on
	ld a, [wOptions4]
	bit EXP_N_LV_UP, a
	jr nz, .ExpShareON

	ld hl, Text_MonGainedExpPoint
	jr .Text
.ExpShareON
	ld a, [wExpShareText]
	and a
	jr nz, .AfterText

	; Skip exp share text if fast battles is on
	ld a, [wOptions4]
	bit EXP_N_LV_UP, a
	jr nz, .AfterText

	inc a
	ld [wExpShareText], a
	ld hl, Text_TeamGainedExpPoint
.Text
	call BattleTextbox
.AfterText
	ld a, [wStringBuffer2 + 1]
	ldh [hQuotient + 3], a
	ld a, [wStringBuffer2]
	ldh [hQuotient + 2], a
	pop bc
; Give Exp
	call AnimateExpBar
	push bc
	call LoadTilemapToTempTilemap
	pop bc
	ld hl, MON_EXP + 2
	add hl, bc
	ld d, [hl]
	ldh a, [hQuotient + 3]
	add d
	ld [hld], a
	ld d, [hl]
	ldh a, [hQuotient + 2]
	adc d
	ld [hl], a
	jr nc, .no_exp_overflow
	dec hl
	inc [hl]
	jr nz, .no_exp_overflow
	ld a, $ff
	ld [hli], a
	ld [hli], a
	ld [hl], a

.no_exp_overflow
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	ld [wCurSpecies], a
	call GetBaseData
	push bc
	newfarcall GetLevelCap
	ld d, a
	callfar CalcExpAtLevel
	pop bc
	ld hl, MON_EXP + 2
	add hl, bc
	push bc
	ldh a, [hQuotient + 1]
	ld b, a
	ldh a, [hQuotient + 2]
	ld c, a
	ldh a, [hQuotient + 3]
	ld d, a
	ld a, [hld]
	sub d
	ld a, [hld]
	sbc c
	ld a, [hl]
	sbc b
	jr c, .not_max_exp
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hld], a

.not_max_exp
; Check if the mon leveled up
	xor a ; PARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon
	callfar CalcLevel
	pop bc
	ld hl, MON_LEVEL
	add hl, bc
	newfarcall GetLevelCap
	ld e, a
	ld a, [hl]
	cp e
	jmp nc, .next_mon
	cp d
	jmp z, .next_mon
; <NICKNAME> grew to level ##!
	ld [wTempLevel], a
	ld a, [wCurPartyLevel]
	push af
	ld a, d
	ld [wCurPartyLevel], a
	ld [hl], a
	ld hl, MON_SPECIES
	add hl, bc
	ld a, [hl]
	ld [wCurSpecies], a
	ld [wTempSpecies], a ; unused?
	call GetBaseData
	ld hl, MON_MAXHP + 1
	add hl, bc
	ld a, [hld]
	ld e, a
	ld d, [hl]
	push de
	ld hl, MON_MAXHP
	add hl, bc
	ld d, h
	ld e, l
	ld hl, MON_EVS - 1
	add hl, bc
	push bc
	push de
	push hl
	ld hl, 0
	add hl, de
	ld a, BANK(SaveLevelUpOldStats)
	ld de, SaveLevelUpOldStats
	call FarCall_de
	pop hl
	pop de
	ld b, TRUE
	predef CalcMonStats
	pop bc
	pop de
	ld hl, MON_MAXHP + 1
	add hl, bc
	ld a, [hld]
	sub e
	ld e, a
	ld a, [hl]
	sbc d
	ld d, a
	dec hl
	ld a, [hl]
	add e
	ld [hld], a
	ld a, [hl]
	adc d
	ld [hl], a
	ld a, [wCurBattleMon]
	ld d, a
	ld a, [wCurPartyMon]
	cp d
	jr nz, .skip_active_mon_update
	ld de, wBattleMonHP
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld de, wBattleMonMaxHP
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH - MON_MAXHP
	call CopyBytes
	pop bc
	ld hl, MON_LEVEL
	add hl, bc
	ld a, [hl]
	ld [wBattleMonLevel], a
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .transformed
	ld hl, MON_ATK
	add hl, bc
	ld de, wPlayerStats
	ld bc, PARTYMON_STRUCT_LENGTH - MON_ATK
	call CopyBytes

.transformed
	xor a ; FALSE
	ld [wApplyStatLevelMultipliersToEnemy], a
	call ApplyStatLevelMultiplierOnAllStats
	call ApplyStatusEffectOnPlayerStats
	call UpdatePlayerHUD
	call EmptyBattleTextbox_LoadTilemapToTempTilemap
	ld a, $1
	ldh [hBGMapMode], a

.skip_active_mon_update
	farcall LevelUpHappinessMod
	ld a, [wCurBattleMon]
	ld b, a
	ld a, [wCurPartyMon]
	cp b
	jr z, .skip_exp_bar_animation
	ld de, SFX_HIT_END_OF_EXP_BAR
	call PlaySFX
	call WaitSFX

	; Skip GrewToLevel text if fast battles is on
	ld a, [wOptions4]
	bit EXP_N_LV_UP, a
	jr nz, .next

	ld hl, BattleText_StringBuffer1GrewToLevel
	call StdBattleTextbox
.next
	call LoadTilemapToTempTilemap

.skip_exp_bar_animation
	xor a ; PARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon

	; Skip lv up stat text and textbox if fast battles is on
	ld a, [wOptions4]
	bit EXP_N_LV_UP, a
	jr nz, .skip

	predef PrintTempMonLevelUpStats
.skip
	call SafeLoadTempTilemapToTilemap
	xor a ; PARTYMON
	ld [wMonType], a
	ld a, [wCurSpecies]
	ld [wTempSpecies], a ; unused?
	ld a, [wCurPartyLevel]
	push af
	ld c, a
	ld a, [wTempLevel]
	ld b, a

.level_loop
	inc b
	ld a, b
	ld [wCurPartyLevel], a
	push bc
	predef LearnLevelMoves
	pop bc
	ld a, b
	cp c
	jr nz, .level_loop
	pop af
	ld [wCurPartyLevel], a
	farcall EvolveDuringBattle
	pop af
	ld [wCurPartyLevel], a

.next_mon
	ld a, [wPartyCount]
	ld b, a
	ld a, [wCurPartyMon]
	inc a
	cp b
	jr z, .done
	ld [wCurPartyMon], a
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld b, h
	ld c, l
	jmp .loop

.done
	jmp ResetBattleParticipants

QuarterRematchExp:
; Quarter the experience (at least 1) during a trainer rematch.
	ld a, [wTrainerRematchReduced]
	and a
	ret z
	ld hl, hQuotient + 2
	srl [hl]
	inc hl
	rr [hl]
	dec hl
	srl [hl]
	inc hl
	rr [hl]
	ld a, [hld]
	or [hl]
	ret nz
	inc hl
	ld [hl], 1
	ret

BoostExp:
; Multiply experience by 1.5x (at most 65535)
	push bc
; load experience value
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	ld c, a
; halve it
	srl b
	rr c
; add it back to the whole exp value
	add c
	ldh [hProduct + 3], a
	ldh a, [hProduct + 2]
	adc b
	ldh [hProduct + 2], a
	pop bc
	ret nc
	ld a, $ff
	ldh [hProduct + 2], a
	ldh [hProduct + 3], a
	ret

CapExpAt65535:
; Experience is handled in 16 bits (hQuotient + 2/3): a larger result (from
; the level scaling) becomes 65535 instead of losing its top bytes.
	ldh a, [hQuotient + 0]
	and a
	jr nz, .cap
	ldh a, [hQuotient + 1]
	and a
	ret z
.cap
	xor a
	ldh [hQuotient + 0], a
	ldh [hQuotient + 1], a
	dec a
	ldh [hQuotient + 2], a
	ldh [hQuotient + 3], a
	ret

CheckOpponentFullHP:
; check if the opponent has full HP
; z: yes, nz: no
	ld hl, wEnemyMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, DoCheckFullHP
	ld hl, wBattleMonHP
	
DoCheckFullHP:
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	cp b
	ret nz
	ld a, [hl]
	cp c
	ret

Text_MonGainedExpPoint:
	text_far Text_Gained
	text_asm
	ld hl, ExpPointsText
	ld a, [wStringBuffer2 + 2] ; IsTradedMon
	and a
	ret z

	ld hl, BoostedExpPointsText
	ret

Text_TeamGainedExpPoint:
	text_asm
	ld hl, TeamGainedExpPointText
	ret

TeamGainedExpPointText:
	text_far _TeamGainedExpText
	text_end

BoostedExpPointsText:
	text_far _BoostedExpPointsText
	text_end

ExpPointsText:
	text_far _ExpPointsText
	text_end

AnimateExpBar:
	push bc

	ld hl, wCurPartyMon
	ld a, [wCurBattleMon]
	cp [hl]
	jmp nz, .finish

	newfarcall GetLevelCap
	ld b, a
	ld a, [wBattleMonLevel]
	cp b
	jmp nc, .finish

	ldh a, [hProduct + 3]
	ld [wExperienceGained + 2], a
	push af
	ldh a, [hProduct + 2]
	ld [wExperienceGained + 1], a
	push af
	xor a
	ld [wExperienceGained], a
	xor a ; PARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon
	ld a, [wTempMonLevel]
	ld b, a
	ld e, a
	push de
	ld de, wTempMonExp + 2
	call CalcExpBar
	push bc
	ld hl, wTempMonExp + 2
	ld a, [wExperienceGained + 2]
	add [hl]
	ld [hld], a
	ld a, [wExperienceGained + 1]
	adc [hl]
	ld [hld], a
	jr nc, .NoOverflow
	inc [hl]
	jr nz, .NoOverflow
	ld a, $ff
	ld [hli], a
	ld [hli], a
	ld [hl], a

.NoOverflow:
	newfarcall GetLevelCap
	ld d, a
	callfar CalcExpAtLevel
	ldh a, [hProduct + 1]
	ld b, a
	ldh a, [hProduct + 2]
	ld c, a
	ldh a, [hProduct + 3]
	ld d, a
	ld hl, wTempMonExp + 2
	ld a, [hld]
	sub d
	ld a, [hld]
	sbc c
	ld a, [hl]
	sbc b
	jr c, .AlreadyAtMaxExp
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hld], a

.AlreadyAtMaxExp:
	callfar CalcLevel
	ld a, d
	pop bc
	pop de
	ld d, a
	cp e
	jr nc, .LoopLevels
	ld a, e
	ld d, a

.LoopLevels:
	newfarcall GetLevelCap
	cp e
	jr z, .FinishExpBar
	jr c, .FinishExpBar
	ld a, e
	cp d
	jr z, .FinishExpBar
	inc a
	ld [wTempMonLevel], a
	ld [wCurPartyLevel], a
	ld [wBattleMonLevel], a
	push de
	call .PlayExpBarSound
	ld c, $40
	call .LoopBarAnimation
	call PrintPlayerHUD
	ld hl, wBattleMonNickname
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	call TerminateExpBarSound
	ld de, SFX_HIT_END_OF_EXP_BAR
	call PlaySFX
	farcall AnimateEndOfExpBar
	call WaitSFX

	; Skip GrewToLevel text if fast battles is on
	ld a, [wOptions4]
	bit EXP_N_LV_UP, a
	jr nz, .next2

	ld hl, BattleText_StringBuffer1GrewToLevel
	call StdBattleTextbox
.next2
	pop de
	inc e
	ld b, $0
	jr .LoopLevels

.FinishExpBar:
	push bc
	ld b, d
	ld de, wTempMonExp + 2
	call CalcExpBar
	ld a, b
	pop bc
	ld c, a
	call .PlayExpBarSound
	call .LoopBarAnimation
	call TerminateExpBarSound
	pop af
	ldh [hProduct + 2], a
	pop af
	ldh [hProduct + 3], a

.finish
	pop bc
	ret

.PlayExpBarSound:
	push bc
	call WaitSFX
	ld de, SFX_EXP_BAR
	call PlaySFX
	pop bc
	ret

.LoopBarAnimation:
	ld d, 1
	dec b
.anim_loop
	inc b
	push bc
	push de
	hlcoord 17, 11
	call PlaceExpBar
	pop de
	ld a, $1
	ldh [hBGMapMode], a
	ld c, d
	call DelayFrames
	xor a
	ldh [hBGMapMode], a
	pop bc
	ld a, c
	cp b
	jr z, .end_animation
	inc b
	push bc
	push de
	hlcoord 17, 11
	call PlaceExpBar
	pop de
	ld a, $1
	ldh [hBGMapMode], a
	ld c, d
	call DelayFrames
	xor a
	ldh [hBGMapMode], a
	dec d
	jr nz, .min_number_of_frames
	inc d
.min_number_of_frames
	pop bc
	ld a, c
	cp b
	jr nz, .anim_loop
.end_animation
	ld a, $1
	ldh [hBGMapMode], a
	ret

SendOutMonText:
	ld a, [wLinkMode]
	and a
	jr z, .not_linked

; If we're in a LinkBattle print just "Go <PlayerMon>"
; unless DoBattle already set [wBattleHasJustStarted]
	ld hl, GoMonText
	ld a, [wBattleHasJustStarted]
	and a
	jr nz, .skip_to_textbox

.not_linked
; Depending on the HP of the enemy mon, the game prints a different text
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	ld hl, GoMonText
	jr z, .skip_to_textbox

	; compute enemy health remaining as a percentage
	xor a
	ldh [hMultiplicand + 0], a
	ld hl, wEnemyMonHP
	ld a, [hli]
	ld [wEnemyHPAtTimeOfPlayerSwitch], a
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ld [wEnemyHPAtTimeOfPlayerSwitch + 1], a
	ldh [hMultiplicand + 2], a
	ld hl, wEnemyMonMaxHP
	ld a, [hli]
	ld b, [hl]
	ld c, 100
 	and a
 	jr z, .shift_done
 .shift
 	rra
	rr b
	srl c
 	and a
 	jr nz, .shift
 .shift_done
 	ld a, c
 	ldh [hMultiplier], a
 	call Multiply
	ld a, b
	ld b, 4
	ldh [hDivisor], a
	call Divide

	ldh a, [hQuotient + 3]
	ld hl, GoMonText
	cp 70
	jr nc, .skip_to_textbox

	ld hl, DoItMonText
	cp 40
	jr nc, .skip_to_textbox

	ld hl, GoForItMonText
	cp 10
	jr nc, .skip_to_textbox

	ld hl, YourFoesWeakGetmMonText
.skip_to_textbox
	jmp BattleTextbox

GoMonText:
	text_far _GoMonText
	text_asm
	jr PrepareBattleMonNicknameText

DoItMonText:
	text_far _DoItMonText
	text_asm
	jr PrepareBattleMonNicknameText

GoForItMonText:
	text_far _GoForItMonText
	text_asm
	jr PrepareBattleMonNicknameText

YourFoesWeakGetmMonText:
	text_far _YourFoesWeakGetmMonText
	text_asm
PrepareBattleMonNicknameText:
	ld hl, BattleMonNicknameText
	ret

BattleMonNicknameText:
	text_far _BattleMonNicknameText
	text_end

WithdrawMonText:
	ld hl, .WithdrawMonText
	jmp BattleTextbox

.WithdrawMonText:
	text_far _BattleMonNickCommaText
	text_asm
; Depending on the HP lost since the enemy mon was sent out, the game prints a different text
	push de
	push bc
	; compute enemy health lost as a percentage
	ld hl, wEnemyMonHP + 1
	ld de, wEnemyHPAtTimeOfPlayerSwitch + 1
	ld b, [hl]
	dec hl
	ld a, [de]
	sub b
	ldh [hMultiplicand + 2], a
	dec de
	ld b, [hl]
	ld a, [de]
	sbc b
	ldh [hMultiplicand + 1], a
	ld hl, wEnemyMonMaxHP
	ld a, [hli]
	ld b, [hl]
	ld c, 100
 	and a
 	jr z, .shift_done
 .shift
 	rra
	rr b
	srl c
 	and a
 	jr nz, .shift
 .shift_done
 	ld a, c
 	ldh [hMultiplier], a
 	call Multiply
	ld a, b
	ld b, 4
	ldh [hDivisor], a
	call Divide
	pop bc
	pop de
	ldh a, [hQuotient + 3]
	ld hl, ThatsEnoughComeBackText
	and a
	ret z

	ld hl, ComeBackText
	cp 30
	ret c

	ld hl, OKComeBackText
	cp 70
	ret c

	ld hl, GoodComeBackText
	ret

ThatsEnoughComeBackText:
	text_far _ThatsEnoughComeBackText
	text_end

OKComeBackText:
	text_far _OKComeBackText
	text_end

GoodComeBackText:
	text_far _GoodComeBackText
	text_end

ComeBackText:
	text_far _ComeBackText
	text_end

FillInExpBar:
	push hl
	call CalcExpBar
	pop hl
	ld de, 7
	add hl, de
	jmp PlaceExpBar

CalcExpBar:
; Calculate the percent exp between this level and the next
; Level in b
	push de
	ld d, b
	push de
	callfar CalcExpAtLevel
	pop de
; exp at current level gets pushed to the stack
	ld hl, hMultiplicand
	ld a, [hli]
	push af
	ld a, [hli]
	push af
	ld a, [hl]
	push af
; next level
	inc d
	callfar CalcExpAtLevel
; back up the next level exp, and subtract the two levels
	ld hl, hMultiplicand + 2
	ld a, [hl]
	ldh [hMathBuffer + 2], a
	pop bc
	sub b
	ld [hld], a
	ld a, [hl]
	ldh [hMathBuffer + 1], a
	pop bc
	sbc b
	ld [hld], a
	ld a, [hl]
	ldh [hMathBuffer], a
	pop bc
	sbc b
	ld [hl], a
	pop de

	ld hl, hMultiplicand + 1
	ld a, [hli]
	push af
	ld a, [hl]
	push af

; get the amount of exp remaining to the next level
	ld a, [de]
	dec de
	ld c, a
	ldh a, [hMathBuffer + 2]
	sub c
	ld [hld], a
	ld a, [de]
	dec de
	ld b, a
	ldh a, [hMathBuffer + 1]
	sbc b
	ld [hld], a
	ld a, [de]
	ld c, a
	ldh a, [hMathBuffer]
	sbc c
	ld [hld], a
	xor a
	ld [hl], a
	ld a, 64
	ldh [hMultiplier], a
	call Multiply
	pop af
	ld c, a
	pop af
	ld b, a
.loop
	ld a, b
	and a
	jr z, .done
	srl b
	rr c
	ld hl, hProduct
	srl [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]
	jr .loop

.done
	ld a, c
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	ld b, a
	ld a, $40
	sub b
	ld b, a
	ret

PlaceExpBar:
	ld c, $8 ; number of tiles
.loop1
	ld a, b
	sub $8
	jr c, .next
	ld b, a
	ld a, $5d ; full bar
	ld [hld], a
	dec c
	ret z
	jr .loop1

.next
	add $8
	jr z, .loop2
	add $55 ; tile to the left of small exp bar tile
	jr .skip

.loop2
	ld a, $55 ; empty bar

.skip
	ld [hld], a
	ld a, $55 ; empty bar
	dec c
	jr nz, .loop2
	ret

GetBattleMonBackpic:
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ld hl, BattleAnimCmd_RaiseSub
	jr nz, GetBattleMonBackpic_DoAnim ; substitute
	; fallthrough

DropPlayerSub:
	ld a, [wPlayerMinimized]
	and a
	ld hl, BattleAnimCmd_MinimizeOpp
	jr nz, GetBattleMonBackpic_DoAnim
	ld a, [wCurPartySpecies]
	push af
	ld a, [wBattleMonSpecies]
	ld [wCurPartySpecies], a
	ld hl, wBattleMonDVs
	predef GetUnownLetter
	ld de, vTiles2 tile $31
	predef GetMonBackpic
	pop af
	ld [wCurPartySpecies], a
	ret

GetBattleMonBackpic_DoAnim:
	ldh a, [hBattleTurn]
	push af
	xor a
	ldh [hBattleTurn], a
	ld a, BANK(BattleAnimCommands)
	rst FarCall
	pop af
	ldh [hBattleTurn], a
	ret

GetEnemyMonFrontpic:
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ld hl, BattleAnimCmd_RaiseSub
	jr nz, GetEnemyMonFrontpic_DoAnim
	; fallthrough

DropEnemySub:
	ld a, [wEnemyMinimized]
	and a
	ld hl, BattleAnimCmd_MinimizeOpp
	jr nz, GetEnemyMonFrontpic_DoAnim

	ld a, [wCurPartySpecies]
	push af
	ld a, [wEnemyMonSpecies]
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	call GetBaseData
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
	ld de, vTiles2
	predef GetAnimatedFrontpic
	pop af
	ld [wCurPartySpecies], a
	ret

GetEnemyMonFrontpic_DoAnim:
	ldh a, [hBattleTurn]
	push af
	call SetEnemyTurn
	ld a, BANK(BattleAnimCommands)
	rst FarCall
	pop af
	ldh [hBattleTurn], a
	ret

StartBattle:
; This check prevents you from entering a battle without any Pokemon.
; Those using walk-through-walls to bypass getting a Pokemon experience
; the effects of this check.
	ld a, [wPartyCount]
	and a
	ret z

	ld a, [wTimeOfDayPal]
	push af
	call BattleIntro
	; After BattleIntro, which still shows the fishing and headbutt texts.
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_SAFARI_GAME_F, a
	jr z, .not_safari
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	jr nz, .not_safari
	ld a, BATTLETYPE_SAFARI
	ld [wBattleType], a
.not_safari
	call DoBattle
	farcall ExitBattle
	pop af
	ld [wTimeOfDayPal], a
	scf
	ret

BattleIntro:
	call LoadTrainerOrWildMonPic
	xor a
	ld [wTempBattleMonSpecies], a
	ld [wBattleMenuCursorPosition], a
	xor a
	ldh [hMapAnims], a
	farcall PlayBattleMusic
	farcall ShowLinkBattleParticipants
	farcall FindFirstAliveMonAndStartBattle
	call DisableSpriteUpdates
	farcall ClearBattleRAM
	call InitEnemy
	farcall AutoWild_BattleStart ; before the "appeared!" text, which is auto too
	call BackUpBGMap2
	ld b, SCGB_BATTLE_GRAYSCALE
	call GetSGBLayout
	ld hl, rLCDC
	res rLCDC_WINDOW_TILEMAP, [hl] ; select vBGMap0/vBGMap2
	call InitBattleDisplay
	call BattleStartMessage
	ld hl, rLCDC
	set rLCDC_WINDOW_TILEMAP, [hl] ; select vBGMap1/vBGMap3
	xor a
	ldh [hBGMapMode], a
	call EmptyBattleTextbox
	hlcoord 9, 7
	lb bc, 5, 11
	call ClearBox
	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox
	call ClearSprites
	ld a, [wBattleMode]
	cp WILD_BATTLE
	call z, UpdateEnemyHUD
	ld a, $1
	ldh [hBGMapMode], a
	ret

LoadTrainerOrWildMonPic:
	ld a, [wOtherTrainerClass]
	and a
	jr nz, .Trainer
	ld a, [wTempWildMonSpecies]
	ld [wCurPartySpecies], a
.Trainer:
	ld [wTempEnemyMonSpecies], a
	ret

InitEnemyTrainer:
	ld [wTrainerClass], a
	xor a
	ld [wTempEnemyMonSpecies], a
	callfar GetTrainerAttributes
	
	ld a, [wLinkMode]
	and a
	jr nz, .notCal

	ld a, [wOtherTrainerClass]
	cp CAL
	jr z, .self
	cp CAL_F
	jr nz, .notCal
.self
	callfar ReadPlayerPartyAsTrainerParty
	jr .ok

.notCal
	callfar ReadTrainerParty
.ok
	ld de, vTiles2
	callfar GetBattleTrainerPic
	xor a
	ldh [hGraphicStartTile], a
	hlcoord 12, 0
	lb bc, 7, 7
	predef PlaceGraphic
	ld a, -1
	ld [wCurOTMon], a
	ld a, TRAINER_BATTLE
	ld [wBattleMode], a

	call IsBossTrainer
	ret nc
	xor a
	ld [wCurPartyMon], a
	ld a, [wPartyCount]
	ld b, a
.partyloop
	push bc
	ld a, MON_HP
	call GetPartyParamLocation
	ld a, [hli]
	or [hl]
	jr z, .skipfaintedmon
	ld c, HAPPINESS_GYMBATTLE
	callfar ChangeHappiness
.skipfaintedmon
	pop bc
	dec b
	ret z
	ld hl, wCurPartyMon
	inc [hl]
	jr .partyloop

InitEnemy:
	ld a, [wOtherTrainerClass]
	and a
	jr nz, InitEnemyTrainer ; trainer
.InitEnemyWildmon
	ld a, WILD_BATTLE
	ld [wBattleMode], a
	call LoadEnemyMon
	ld hl, wEnemyMonMoves
	ld de, wWildMonMoves
	ld bc, NUM_MOVES
	call CopyBytes
	ld hl, wEnemyMonPP
	ld de, wWildMonPP
	ld bc, NUM_MOVES
	call CopyBytes
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
	ld a, [wCurPartySpecies]
	cpspecies UNOWN
	jr nz, .skip_unown
	ld a, [wFirstUnownSeen]
	and a
	jr nz, .skip_unown
	ld a, [wUnownLetter]
	ld [wFirstUnownSeen], a
.skip_unown
	ld de, vTiles2
	predef GetAnimatedFrontpic
	xor a
	ld [wTrainerClass], a
	ldh [hGraphicStartTile], a
	hlcoord 12, 0
	lb bc, 7, 7
	predef_jump PlaceGraphic

BackUpBGMap2:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld hl, wDecompressScratch
	ld bc, $40 tiles ; vBGMap3 - vBGMap2
	ld a, $2
	call ByteFill
	ldh a, [rVBK]
	push af
	ld a, $1
	ldh [rVBK], a
	ld de, wDecompressScratch
	hlbgcoord 0, 0 ; vBGMap2
	lb bc, BANK(BackUpBGMap2), $40
	call Request2bpp
	pop af
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	ret

CleanUpBattleRAM:
	xor a
	ld [wBattleTint], a
	ld [wLowHealthAlarm], a
	ld [wBattleMode], a
	ld [wBattleType], a
	ld [wAttackMissed], a
	ld [wTempWildMonSpecies], a
	ld [wOtherTrainerClass], a
	ld [wFailedToFlee], a
	ld [wNumFleeAttempts], a
	ld [wForcedSwitch], a
	ld [wPartyMenuCursor], a
	ld [wKeyItemsPocketCursor], a
	ld [wItemsPocketCursor], a
	ld [wBattleMenuCursorPosition], a
	ld [wCurMoveNum], a
	ld [wBallsPocketCursor], a
	ld [wLastPocket], a
	ld [wMenuScrollPosition], a
	ld [wKeyItemsPocketScrollPosition], a
	ld [wItemsPocketScrollPosition], a
	ld [wBallsPocketScrollPosition], a
	ld hl, wPlayerSubStatus1
	ld b, wEnemyTauntCount - wPlayerSubStatus1
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	jmp WaitSFX

ShowLinkBattleParticipantsAfterEnd:
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Status
	call GetPartyLocation
	ld a, [wEnemyMonStatus]
	ld [hl], a
	call ClearTilemap
	farjp _ShowLinkBattleParticipants

DisplayLinkBattleResult:
	ld a, [wBattleResult]
	and $f
	cp LOSE
	jr c, .win ; WIN
	jr z, .lose ; LOSE
	; DRAW
	ld de, .Draw
	jr .store_result

.win
	ld de, .YouWin
	jr .store_result

.lose
	ld de, .YouLose
	; fallthrough

.store_result
	hlcoord 6, 8
	call PlaceString
	ld c, 200
	call DelayFrames

	ld a, BANK(sLinkBattleStats)
	call OpenSRAM

	farcall AddLastLinkBattleToLinkRecord
	farcall ReadAndPrintLinkBattleRecord

	call CloseSRAM

	call WaitPressAorB_BlinkCursor
	jmp ClearTilemap

.YouWin:
	db "You Win@"
.YouLose:
	db "You Lose@"
.Draw:
	db "  Draw@"

_DisplayLinkRecord:
	ld a, BANK(sLinkBattleStats)
	call OpenSRAM

	farcall ReadAndPrintLinkBattleRecord

	call CloseSRAM
	hlcoord 0, 0, wAttrmap
	xor a
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call ByteFill
	call WaitBGMap2
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	ld c, 8
	call DelayFrames
	jmp WaitPressAorB_BlinkCursor

InitBattleDisplay:
	farcall InitBackPic
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	hlcoord 1, 5
	lb bc, 3, 7
	call ClearBox
	call LoadStandardFont
	call _LoadBattleFontsHPBar
	call .BlankBGMap
	xor a
	ldh [hMapAnims], a
	ldh [hSCY], a
	ld a, $90
	ldh [hWY], a
	ldh [rWY], a
	call CopyTilemapAtOnce ; the screen is still black: no need for WaitBGMap's 4 frames
	xor a
	ldh [hBGMapMode], a
	farcall BattleIntroSlidingPics
	ld a, $1
	ldh [hBGMapMode], a
	ld a, $31
	ldh [hGraphicStartTile], a
	hlcoord 2, 6
	lb bc, 6, 6
	predef PlaceGraphic
	xor a
	ldh [hWY], a
	ldh [rWY], a
	call WaitBGMap
	call HideSprites
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	ld a, $90
	ldh [hWY], a
	xor a
	ldh [hSCX], a
	ret

.BlankBGMap:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a

	ld hl, wDecompressScratch
	ld bc, BG_MAP_WIDTH * BG_MAP_HEIGHT
	ld a, " "
	call ByteFill

	ld de, wDecompressScratch
	hlbgcoord 0, 0
	lb bc, BANK(@), (BG_MAP_WIDTH * BG_MAP_HEIGHT) / LEN_2BPP_TILE
	call Request2bpp

	pop af
	ldh [rSVBK], a
	ret

BattleStartMessage:
	ld a, [wBattleMode]
	dec a
	jr z, .wild

	ld de, SFX_SHINE
	call PlaySFX
	call WaitSFX

	; Skip trainer wants to battle text
	call CheckIntrosOutros
	jr nz, .PrintBattleStartText

	call _Battle_GetTrainerName

	call IsPluralTrainer
	ld hl, WantToBattlePluralText
	jr z, .PrintBattleStartText
	ld hl, WantsToBattleText
	jr .PrintBattleStartText

.wild
	call BattleCheckEnemyShininess
	jr nc, .not_shiny

	xor a
	ld [wAutoWildActive], a ; a shiny foe is the player's to handle
	ld [wNumHits], a
	ld a, 1
	ldh [hBattleTurn], a
	ld a, 1
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call Call_PlayBattleAnim

.not_shiny
	call CheckSleepingTreeMon
	jr c, .skip_cry

	farcall CheckBattleScene
	jr c, .cry_no_anim

	hlcoord 12, 0
	lb de, $0, ANIM_MON_NORMAL
	predef AnimateFrontpic
	jr .skip_cry ; cry is played during the animation

.cry_no_anim
	ld a, $f
	ld [wCryTracks], a
	ld a, [wTempEnemyMonSpecies]
	call PlayStereoCry

.skip_cry
	; Skip PokemonAttacked text
	call CheckIntrosOutros
	jr nz, .PrintBattleStartText

	ld a, [wBattleType]
	cp BATTLETYPE_FISH
	jr nz, .NotFishing

	ld hl, HookedPokemonAttackedText
	jr .PrintBattleStartText

.NotFishing:
	ld hl, PokemonFellFromTreeText
	cp BATTLETYPE_TREE
	jr z, .PrintBattleStartText
	ld hl, WildCelebiAppearedText
	cp BATTLETYPE_CELEBI
	jr z, .PrintBattleStartText
	ld hl, WildPokemonAppearedText

.PrintBattleStartText:
	push hl
	farcall BattleStart_TrainerHuds
	pop hl

	; Skip PokemonAttacked text
	; need to do this or the game would crash
	call CheckIntrosOutros
	ret nz
	jmp StdBattleTextbox

InitBattleMon_Etc:
	call InitBattleMon
	call ResetPlayerStatLevels
	call SendOutMonText
	; fallthrough

NewBattleMonStatus_Etc:
	call NewBattleMonStatus
	call BreakAttraction
	call SendOutPlayerMon
	; fallthrough

EmptyBattleTextbox_LoadTilemapToTempTilemap:
	call EmptyBattleTextbox
	jmp LoadTilemapToTempTilemap

_GetUserItem:
	farjp GetUserItem

_GetOpponentItem:
	farjp GetOpponentItem

_Battle_GetTrainerName:
	farjp Battle_GetTrainerName

Core_50_Percent:
	call BattleRandom
	cp 50 percent + 1
	ret

CheckFieldHazards:
	ld a, [wOptions4]
	bit FIELD_HAZARDS, a
	ret

UnscaledExpMons:
; always give unscaled experience (see .skip_exp_scaling)
	dw CHANSEY
	dw BLISSEY
	dw -1 ; end
