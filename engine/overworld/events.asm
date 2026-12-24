SECTION "Events", ROMX

DEF FIRST_RESET_EVENT EQU EVENT_ILEX_FOREST_TINY_MUSHROOM1
DEF LAST_RESET_EVENT  EQU EVENT_ROUTE_20_APRICORN_2

OverworldLoop::
	xor a ; MAPSTATUS_START
	ld [wMapStatus], a
.loop
	ld a, [wMapStatus]
	ld hl, .Jumptable
	rst JumpTable
	ld a, [wMapStatus]
	cp MAPSTATUS_DONE
	jr nz, .loop
.done
	ret

.Jumptable:
; entries correspond to MAPSTATUS_* constants
	dw StartMap
	dw EnterMap
	dw HandleMap
	dw .done

DisableEvents:
	xor a
	ld [wEnabledPlayerEvents], a
	ret

EnableEvents::
	ld a, $ff
	ld [wEnabledPlayerEvents], a
	ret

EnableWildEncounters:
	ld hl, wEnabledPlayerEvents
	set 4, [hl]
	ret

CheckWarpConnectionsEnabled:
	ld hl, wEnabledPlayerEvents
	bit 2, [hl]
	ret

CheckCoordEventsEnabled:
	ld hl, wEnabledPlayerEvents
	bit 1, [hl]
	ret

CheckStepCountEnabled:
	ld hl, wEnabledPlayerEvents
	bit 0, [hl]
	ret

CheckWildEncountersEnabled:
	ld hl, wEnabledPlayerEvents
	bit 4, [hl]
	ret

StartMap:
	xor a
	ld [wScriptVar], a
	ld [wScriptRunning], a
	ld hl, wMapStatus
	ld bc, wMapStatusEnd - wMapStatus
	call ByteFill
	farcall InitCallReceiveDelay
	call ClearJoypad
EnterMap:
	xor a
	ld [wXYComparePointer], a
	ld [wXYComparePointer + 1], a
	call SetUpFiveStepWildEncounterCooldown
	farcall RunMapSetupScript
	call DisableEvents

	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	call z, EnableEvents
.dont_enable

	ldh a, [hMapEntryMethod]
	cp MAPSETUP_RELOADMAP
	jr nz, .dontresetpoison
	xor a
	ld [wPoisonStepCount], a
.dontresetpoison

	xor a ; end map entry
	ldh [hMapEntryMethod], a
	ld a, MAPSTATUS_HANDLE
	ld [wMapStatus], a
	farjp DeleteSavedMusic

HandleMap:
	call HandleMapTimeAndJoypad
	call HandleStoneTable
	call MapEvents

; Not immediately entering a connected map will cause problems.
	ld a, [wMapStatus]
	cp MAPSTATUS_HANDLE
	ret nz

	call HandleMapObjects
	call NextOverworldFrame
	call HandleMapBackground
	call CheckPlayerState
	; Keep CheckPlayerState's return flags.
	push af
	newfarcall UpdateOverworldWeatherFrame
	pop af
	ret

MapEvents:
	ld a, [wMapEventStatus]
	and a
	ret nz
	call PlayerEvents
	call DisableEvents
	jmp ScriptEvents

NextOverworldFrame:
	; If we haven't already performed a delay outside DelayFrame as a result
	; of a busy LY overflow, perform that now.
	ldh a, [hDelayFrameLY]
	inc a
	jmp nz, DelayFrame
	xor a
	ldh [hDelayFrameLY], a
	ret

HandleMapTimeAndJoypad:
	ld a, [wMapEventStatus]
	cp MAPEVENTS_OFF
	ret z

	call UpdateTime
	call GetJoypad
	jmp TimeOfDayPals

HandleMapObjects:
	farcall HandleNPCStep
	farcall _HandlePlayerStep
	; fallthrough

_CheckObjectEnteringVisibleRange:
	ld hl, wPlayerStepFlags
	bit PLAYERSTEP_STOP_F, [hl]
	ret z
	farjp CheckObjectEnteringVisibleRange

HandleMapBackground:
	farcall _UpdateSprites
	farcall ScrollScreen
	farjp PlaceMapNameSign

CheckPlayerState:
; treat an in-progress turn like an unfinished step
; so it always completes first
	ld a, [wPlayerStepType]
	cp STEP_TYPE_TURN
	jr z, .noevents

	ld a, [wPlayerStepFlags]
	bit PLAYERSTEP_CONTINUE_F, a
	jr z, .events
	bit PLAYERSTEP_STOP_F, a
	jr z, .noevents
	bit PLAYERSTEP_MIDAIR_F, a
	jr nz, .noevents
	call EnableEvents
.events
	ld a, MAPEVENTS_ON
	ld [wMapEventStatus], a
	ret

.noevents
	ld a, MAPEVENTS_OFF
	ld [wMapEventStatus], a
	ret

PlayerEvents:
; If there's already a player event, don't interrupt it.
	ld a, [wScriptRunning]
	and a
	ret nz

	call CheckTrainerEvent
	jr c, .ok

	call CheckTileEvent
	jr c, .ok

	call RunMemScript
	jr c, .ok

	call RunSceneScript
	jr c, .ok

	call CheckTimeEvents
	jr c, .ok

	call OWPlayerInput
	jr c, .ok

	xor a
	ret

.ok
	push af
	call EnableScriptMode
	pop af

	ld [wScriptRunning], a
	call DoPlayerEvent
	ld a, [wScriptRunning]
	cp PLAYEREVENT_CONNECTION
	jr z, .ok2
	cp PLAYEREVENT_JOYCHANGEFACING
	jr z, .ok2

	xor a
	ld [wLandmarkSignTimer], a
	ld [wQuestNotifyID], a

; Back to the walking sprite for whatever the event does (Polished Crystal).
	ld a, [wPlayerRunning]
	and a
	jr z, .ok2
	xor a
	ld [wPlayerRunning], a
	call UpdatePlayerSprite

.ok2
	scf
	ret

CheckTrainerEvent:
	newfarcall CheckTrainerBattle
	jr nc, .nope

	ld a, PLAYEREVENT_SEENBYTRAINER
	scf
	ret

.nope
	xor a
	ret

CheckTileEvent:
; Check for warps, coord events, or wild battles.

	call CheckWarpConnectionsEnabled
	jr z, .connections_disabled

	farcall CheckMovingOffEdgeOfMap
	jr c, .map_connection

	call CheckWarpTile
	jr c, .warp_tile

.connections_disabled
	call CheckCoordEventsEnabled
	jr z, .coord_events_disabled

	call CheckCurrentMapCoordEvents
	jr c, .coord_event

.coord_events_disabled
	call CheckStepCountEnabled
	jr z, .step_count_disabled

	call CountStep
	ret c

.step_count_disabled
	call CheckWildEncountersEnabled
	jr z, .ok

	call RandomEncounter
	ret c

.ok
	xor a
	ret

.map_connection
	ld a, PLAYEREVENT_CONNECTION
	scf
	ret

.warp_tile
	ld a, [wPlayerTileCollision]
	call CheckPitTile
	jr nz, .not_pit
	ld a, PLAYEREVENT_FALL
	scf
	ret

.not_pit
	ld a, PLAYEREVENT_WARP
	scf
	ret

.coord_event
	ld hl, wCurCoordEventScriptAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetMapScriptsBank
	jmp CallScript

CheckWildEncounterCooldown::
	ld hl, wWildEncounterCooldown
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret z
	scf
	ret

SetUpFiveStepWildEncounterCooldown:
	ld a, 5
	ld [wWildEncounterCooldown], a
	ret

RunSceneScript:
	ld a, [wCurMapSceneScriptCount]
	and a
	jr z, .nope

	ld c, a
	call CheckScenes
	cp c
	jr nc, .nope

	ld e, a
	ld d, 0
	ld hl, wCurMapSceneScriptsPointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
rept SCENE_SCRIPT_SIZE
	add hl, de
endr

	call GetMapScriptsBank
	call GetFarWord
	call GetMapScriptsBank
	call CallScript

	ld hl, wScriptFlags
	res 3, [hl]

	call EnableScriptMode
	call ScriptEvents

	ld hl, wScriptFlags
	bit 3, [hl]
	jr z, .nope

	ld hl, wDeferredScriptAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wDeferredScriptBank]
	call CallScript
	scf
	ret

.nope
	xor a
	ret

CheckTimeEvents:
	ld a, [wLinkMode]
	and a
	jr nz, .nothing

	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	jr z, .do_daily

	farcall CheckBugContestTimer
	jr c, .end_bug_contest
	xor a
	ret

.do_daily
	farcall CheckDailyResetTimer
	farcall CheckPokerusTick
	farcall CheckPhoneCall
	ret c

.nothing
	xor a
	ret

.end_bug_contest
	ld a, BANK(BugCatchingContestOverScript)
	ld hl, BugCatchingContestOverScript
	call CallScript
	scf
	ret

OWPlayerInput:
	call PlayerMovement
	ret c
	and a
	jr nz, .NoAction

; Can't perform button actions while sliding on ice.
	farcall CheckStandingOnIce
	jr c, .NoAction

	call CheckAPressOW
	jr c, .Action

	call CheckMenuOW
	jr c, .Action

	call IdleSpin
	jr c, .Action

.NoAction:
	xor a
	ret

.Action:
	push af
	farcall StopPlayerForEvent
	pop af
	scf
	ret

CheckAPressOW:
	ldh a, [hJoyPressed]
	and A_BUTTON
	jr nz, .pressed
	call OWTurboA
	ret nc
.pressed
	call TryObjectEvent
	ret c
	newfarcall TryTalkToFollower
	ret c
	call TryBGEvent
	ret c
	call TryTileCollisionEvent
	ret c
	xor a
	ret

PlayTalkObject:
    push de
    ld de, SFX_READ_TEXT_2
    call PlaySFX
    pop de
    push bc
    call SFXDelay3
    pop bc
    ret

TryObjectEvent:
	farcall CheckFacingObject
	jr c, .IsObject
	xor a
	ret

.IsObject:
	call PlayTalkObject
	ldh a, [hObjectStructIndex]
	call GetObjectStruct
	ld hl, OBJECT_MAP_OBJECT_INDEX
	add hl, bc
	ld a, [hl]
	ldh [hLastTalked], a
	call GetMapObject
	ld hl, MAPOBJECT_TYPE
	add hl, bc
	ld a, [hl]
	and MAPOBJECT_TYPE_MASK

	push bc
	ld de, 3
	ld hl, ObjectEventTypeArray
	call IsInArray
	pop bc
	jr nc, .nope

	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.nope
	xor a
	ret

ObjectEventTypeArray:
	table_width 3, ObjectEventTypeArray
	dbw OBJECTTYPE_SCRIPT, .script
	dbw OBJECTTYPE_ITEMBALL, .itemball
	dbw OBJECTTYPE_TRAINER, .trainer
	; the remaining four are dummy events
	dbw OBJECTTYPE_GENERICTRAINER, .trainer
	dbw OBJECTTYPE_COMMAND, .command
	dbw OBJECTTYPE_5, .five
	dbw OBJECTTYPE_6, .six
	assert_table_length NUM_OBJECT_TYPES
	db -1 ; end

.script
	ld hl, MAPOBJECT_SCRIPT_POINTER
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetMapScriptsBank
	jmp CallScript

.itemball
	ld hl, MAPOBJECT_SCRIPT_POINTER
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetMapScriptsBank
	ld de, wItemBallData
	ld bc, wItemBallDataEnd - wItemBallData
	call FarCopyBytes
	ld a, PLAYEREVENT_ITEMBALL
	scf
	ret

.trainer
	call TalkToTrainer
	ld a, PLAYEREVENT_TALKTOTRAINER
	scf
	ret

.command
	ld hl, MAPOBJECT_SIGHT_RANGE
	add hl, bc
	ld de, wTempScriptBuffer
rept 3
	ld a, [hli]
	ld [de], a
	inc de
endr
	ld a, [hl]
	ld [de], a
	ld hl, wTempScriptBuffer
	ld a, [wMapScriptsBank]
	jmp CallScript

.five
	xor a
	ret

.six
	xor a
	ret

TryBGEvent:
	call CheckFacingBGEvent
	jr c, .is_bg_event
	xor a
	ret

.is_bg_event:
	ld a, [wCurBGEventType]
	cp BGEVENT_ITEM
	jr nc, BGEventJumptable.itemifset
	call StackJumpTable
	; fallthrough

BGEventJumptable:
	table_width 2, BGEventJumptable
	dw .read
	dw .up
	dw .down
	dw .right
	dw .left
	dw .ifset
	dw .ifnotset
	dw .jumptext ; BGEVENT_JUMPTEXT
	dw .jumpstd  ; BGEVENT_JUMPSTD
	assert_table_length NUM_BGEVENTS

.up:
	ld b, OW_UP
	jr .checkdir

.down:
	ld b, OW_DOWN
	jr .checkdir

.right:
	ld b, OW_RIGHT
	jr .checkdir

.left:
	ld b, OW_LEFT
	; fallthrough

.checkdir:
	ld a, [wPlayerDirection]
	and %1100
	cp b
	jr nz, .dontread
.read:
	call PlayTalkObject
	ld hl, wCurBGEventScriptAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetMapScriptsBank
	call CallScript
	scf
	ret

.itemifset:
	ld a, [wCurBGEventScriptAddr]
	ld e, a
	ld a, [wCurBGEventScriptAddr+1]
	ld d, a
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	jr nz, .dontread
	call PlayTalkObject
	ld hl, wHiddenItemEvent
	ld a, [wCurBGEventScriptAddr]
	ld [hli], a ; wHiddenItemEvent
	ld a, [wCurBGEventScriptAddr+1]
	ld [hli], a ; wHiddenItemEvent + 1
	ld a, [wCurBGEventType]
	sub BGEVENT_ITEM
	ld [hl], a ; wHiddenItemID
	ld a, BANK(HiddenItemScript)
	ld hl, HiddenItemScript
	jmp CallScript

.ifset:
	call CheckBGEventFlag
	jr z, .dontread
	jr .thenread

.ifnotset:
	call CheckBGEventFlag
	jr nz, .dontread
.thenread:
	push hl
	call PlayTalkObject
	pop hl
	inc hl
	inc hl
	call GetMapScriptsBank
	call GetFarWord
	call GetMapScriptsBank
	call CallScript
	scf
	ret

.dontread:
	xor a
	ret

.jumptext
	call PlayClickSFX
	ld hl, wTempScriptBuffer + 2
	ld a, [wCurBGEventScriptAddr + 1]
	ld [hld], a
	ld a, [wCurBGEventScriptAddr]
	ld [hld], a
	ld [hl], jumptext_command
	ld a, [wMapScriptsBank]
	jmp CallScript

.jumpstd
	call PlayClickSFX
	ld hl, wTempScriptBuffer + 3
	ld a, [wCurBGEventScriptAddr]
	ld [hld], a
	ld a, jumpstd_command
	ld [hld], a
	ld a, [wCurBGEventScriptAddr + 1]
	ld [hld], a
	ld [hl], setval_command ; just to be safe (as opposed to directly writing to hScriptVar)
	ld a, [wMapScriptsBank]
	jmp CallScript

CheckBGEventFlag:
	ld hl, wCurBGEventScriptAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	call GetMapScriptsBank
	call GetFarWord
	ld e, l
	ld d, h
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	pop hl
	ret

PlayerMovement:
	farcall DoPlayerMovement
	ld a, c
	ld hl, PlayerMovementPointers
	rst JumpTable
	ld a, c
	ret

PlayerMovementPointers:
; entries correspond to PLAYERMOVEMENT_* constants
	table_width 2, PlayerMovementPointers
	dw .normal
	dw .warp
	dw .turn
	dw .force_turn
	dw .finish
	dw .continue
	dw .exit_water
	dw .jump
	assert_table_length NUM_PLAYER_MOVEMENTS

.normal:
.finish:
	xor a
	ld c, a
	ret

.jump:
	xor a
	ld c, a
	ret

.warp:
	ld a, PLAYEREVENT_WARP
	ld c, a
	scf
	ret

.turn:
	ld a, PLAYEREVENT_JOYCHANGEFACING
	ld c, a
	scf
	ret

.force_turn:
; force the player to move in some direction
	ld a, BANK(Script_ForcedMovement)
	ld hl, Script_ForcedMovement
	call CallScript
	ld c, a
	scf
	ret

.continue:
.exit_water:
	ld a, -1
	ld c, a
	and a
	ret

CheckMenuOW:
	xor a
	ldh [hMenuReturn], a
	ldh a, [hJoyPressed]

	bit SELECT_F, a
	jr nz, .Select

	push af
	ld a, [wOptions3]
	bit QUICK_SAVE, a
	jr z, .no_quick_save

	pop af
	bit START_F, a
	jr z, .CheckStartHold

; Start was just pressed. Count the hold instead of opening the
; menu right away: a quick tap opens the menu when Start is
; released, while holding it for START_SAVE_HOLD_FRAMES frames
; saves the game instead.
	ld a, 1
	ld [wStartHoldFrames], a
	jr .NoMenu

.CheckStartHold:
	ld a, [wStartHoldFrames]
	and a
	jr z, .NoMenu

	ldh a, [hJoyReleased]
	bit START_F, a
	jr nz, .StartReleased

	ldh a, [hJoyDown]
	bit START_F, a
	jr nz, .HoldStart

; Start is not held and was not released this frame: the release
; must have happened while a script was running. Forget the hold
; instead of opening the menu later.
	xor a
	ld [wStartHoldFrames], a
	jr .NoMenu

.HoldStart:
	ld a, [wStartHoldFrames]
	inc a
	ld [wStartHoldFrames], a
	cp START_SAVE_HOLD_FRAMES
	jr c, .NoMenu

; Start has been held long enough: save the game!
	xor a
	ld [wStartHoldFrames], a
	ld a, [wLinkMode]
	and a
	jr nz, .NoMenu ; never save while linked
	ld a, BANK(QuickSaveScript)
	ld hl, QuickSaveScript
	call CallScript
	scf
	ret

.StartReleased:
; Start was released before the timeout: act like a normal
; Start press and open the start menu.
	xor a
	ld [wStartHoldFrames], a
	ld a, BANK(StartMenuScript)
	ld hl, StartMenuScript
	call CallScript
	scf
	ret

.NoMenu:
	xor a
	ret

.Select:
	call PlayTalkObject
	ld a, BANK(SelectMenuScript)
	ld hl, SelectMenuScript
	call CallScript
	scf
	ret

.no_quick_save:
	pop af
	bit START_F, a
	jr z, .NoMenu
	ld a, BANK(StartMenuScript)
	ld hl, StartMenuScript
	call CallScript
	scf
	ret

QuickSaveScript:
; Triggered by holding Start in the overworld.
	opentext
	callasm QuickSaveGame
	endtext

StartMenuScript:
	callasm StartMenu
	sjump StartMenuCallback

if DEF(_DEBUG)
StartMenuReopenScript::
	callasm StartMenu_Reopen
	sjump StartMenuCallback
endc

SelectMenuScript:
	callasm SelectMenu
	sjump SelectMenuCallback

StartMenuCallback:
SelectMenuCallback:
	readmem hMenuReturn
	ifequal HMENURETURN_SCRIPT, .Script
	ifequal HMENURETURN_ASM, .Asm
	end

.Script:
	memjump wQueuedScriptBank

.Asm:
	memcallasm wQueuedScriptBank
	end

CountStep:
	; Don't count steps in link communication rooms.
	ld a, [wLinkMode]
	and a
	jr nz, .done

	; If there is a special phone call, don't count the step.
	farcall CheckSpecialPhoneCall
	jr c, .doscript

	; If Repel wore off, don't count the step.
	call DoRepelStep
	jr c, .doscript

	; Count down to the follower's next chance to find an item
	ld hl, wFollowerPickupSteps
	ld a, [hl]
	and a
	jr z, .pickup_ready
	dec [hl]
.pickup_ready

	; Count the step for poison and total steps
	ld hl, wPoisonStepCount
	inc [hl]
	
	; Increment 16-bit step count (wStepCount + wStepCountHi)
	ld hl, wStepCount
	inc [hl]

	jr nz, .skip_step_hi
	ld hl, wStepCountHi
	inc [hl]
.skip_step_hi:
	; Check for 1,000 steps (0x01F4)
	ld a, [wStepCount]
	cp $e8
	jr nz, .skip_resetting_steps_event
	ld a, [wStepCountHi]
	cp $03
	jr nz, .skip_resetting_steps_event

	; Reset step counter to 0
	xor a
	ld [wStepCount], a
	ld [wStepCountHi], a

	; Reset multiple event flags every 1,000 steps
    ld de, FIRST_RESET_EVENT
    ld bc, LAST_RESET_EVENT - FIRST_RESET_EVENT + 1
    call ResetEventRange

.skip_resetting_steps_event:
	; Original happiness routine
	ld a, [wStepCount]

	; Every 256 steps, increase the happiness of all your Pokemon.
	jr nz, .skip_happiness

	farcall StepHappiness

.skip_happiness
	; Every 256 steps, offset from the happiness incrementor by 128 steps,
	; decrease the hatch counter of all your eggs until you reach the first
	; one that is ready to hatch.
	ld a, [wStepCount]
	cp $80
	jr nz, .skip_egg

	farcall DoEggStep
	jr nz, .hatch

.skip_egg
	; Increase the EXP of (both) DayCare Pokemon by 1.
	farcall DayCareStep

	; every HEALER_CHARM_STEPS steps, the Healer Charm mod heals the party a little
	farcall HealerCharmStep

	; Every 4 steps, deal damage to all poisoned Pokemon.
	ld hl, wPoisonStepCount
	ld a, [hl]
	cp 4
	jr c, .skip_poison
	ld [hl], 0

	farcall DoPoisonStep
	jr c, .doscript

.skip_poison
	call DoBikeStep

.done
	xor a
	ret

.doscript
	ld a, -1
	scf
	ret

.hatch
	ld a, PLAYEREVENT_HATCH
	scf
	ret

; ResetEventRange
; Input:
;	DE = first event constant
;	BC = number of events to reset
; Destroys: AF
ResetEventRange:
.loop
	push bc
	push de
	ld b, RESET_FLAG
	call EventFlagAction
	pop de
	pop bc

	inc de
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

DoRepelStep:
	ld a, [wRepelEffect]
	and a
	ret z

	dec a
	ld [wRepelEffect], a
	ret nz

	ld a, [wRepelType]
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	ld a, BANK(RepelWoreOffScript)
	ld hl, RepelWoreOffScript
	jr nc, .got_script
	ld a, BANK(UseAnotherRepelScript)
	ld hl, UseAnotherRepelScript
.got_script
	call CallScript
	scf
	ret

DoPlayerEvent:
	ld a, [wScriptRunning]
	and a
	ret z

	cp PLAYEREVENT_MAPSCRIPT ; run script
	ret z

	cp NUM_PLAYER_EVENTS
	ret nc

	ld c, a
	ld b, 0
	ld hl, PlayerEventScriptPointers
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld [wScriptBank], a
	ld a, [hli]
	ld [wScriptPos], a
	ld a, [hl]
	ld [wScriptPos + 1], a
	ret

PlayerEventScriptPointers:
; entries correspond to PLAYEREVENT_* constants
	table_width 3, PlayerEventScriptPointers
	dba InvalidEventScript      ; PLAYEREVENT_NONE
	dba SeenByTrainerScript     ; PLAYEREVENT_SEENBYTRAINER
	dba TalkToTrainerScript     ; PLAYEREVENT_TALKTOTRAINER
	dba FindItemInBallScript    ; PLAYEREVENT_ITEMBALL
	dba EdgeWarpScript          ; PLAYEREVENT_CONNECTION
	dba WarpToNewMapScript      ; PLAYEREVENT_WARP
	dba FallIntoMapScript       ; PLAYEREVENT_FALL
	dba OverworldWhiteoutScript ; PLAYEREVENT_WHITEOUT
	dba HatchEggScript          ; PLAYEREVENT_HATCH
	dba ChangeDirectionScript   ; PLAYEREVENT_JOYCHANGEFACING
	dba InvalidEventScript      ; (NUM_PLAYER_EVENTS)
	assert_table_length NUM_PLAYER_EVENTS + 1

HatchEggScript:
	callasm OverworldHatchEgg
InvalidEventScript:
	end

WarpToNewMapScript:
	warpsound
	newloadmap MAPSETUP_DOOR
	end

FallIntoMapScript:
	newloadmap MAPSETUP_FALL
	playsound SFX_KINESIS
	applymovement PLAYER, .SkyfallMovement
	playsound SFX_STRENGTH
	scall LandAfterPitfallScript
	end

.SkyfallMovement:
	skyfall
	step_end

LandAfterPitfallScript:
	earthquake 16
	end

EdgeWarpScript:
	reloadend MAPSETUP_CONNECTION

ChangeDirectionScript:
	deactivatefacing 3
	callasm EnableWildEncounters
	end

INCLUDE "engine/overworld/scripting.asm"

WarpToSpawnPoint::
	ld hl, wStatusFlags2
	res STATUSFLAGS2_SAFARI_GAME_F, [hl]
	res STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	ret

RunMemScript::
; If there is no script here, we don't need to be here.
	ld a, [wMapReentryScriptQueueFlag]
	and a
	ret z
; Execute the script at (wMapReentryScriptBank):(wMapReentryScriptAddress).
	ld hl, wMapReentryScriptAddress
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wMapReentryScriptBank]
	call CallScript
	scf
; Clear the buffer for the next script.
	push af
	xor a
	ld hl, wMapReentryScriptQueueFlag
	ld bc, 8
	call ByteFill
	pop af
	ret

LoadMemScript::
; If there's already a script here, don't overwrite.
	ld hl, wMapReentryScriptQueueFlag
	ld a, [hl]
	and a
	ret nz
; Set the flag
	ld [hl], 1
	inc hl
; Load the script pointer b:de into (wMapReentryScriptBank):(wMapReentryScriptAddress)
	ld [hl], b
	inc hl
	ld [hl], e
	inc hl
	ld [hl], d
	scf
	ret

TryTileCollisionEvent::
	call GetFacingTileCoord
	ld [wFacingTileID], a
	ld c, a
	; CheckFacingTileForStdScript preserves c, and
	; farcall copies c back into a.
	farcall CheckFacingTileForStdScript
	jr c, .done

	; CheckCutTreeTile expects a == [wFacingTileID], which
	; it still is after the previous farcall.
	call CheckCutTreeTile
	jr nz, .whirlpool
	farcall TryCutOW
	jr .done

.whirlpool
	ld a, [wFacingTileID]
	call CheckWhirlpoolTile
	jr nz, .waterfall
	farcall TryWhirlpoolOW
	jr .done

.waterfall
	ld a, [wFacingTileID]
	call CheckWaterfallTile
	jr nz, .headbutt
	farcall TryWaterfallOW
	jr .done

.headbutt
	ld a, [wFacingTileID]
	call CheckHeadbuttTreeTile
	jr nz, .surf
	farcall TryHeadbuttOW
	jr c, .done
	jr .noevent

.surf
	farcall TrySurfOW
	jr c, .done

.flash
	farcall TryFlashOW
	jr c, .done

.noevent
	xor a
	ret

.done
	call PlayClickSFX
	ld a, PLAYEREVENT_MAPSCRIPT
	scf
	ret

OWTurboA:
; "OW Turbo A" option: while no button is held, act as an A press every
; OW_TURBO_A_FRAMES frames, so objects, trees, rocks and water are tried
; again and again. Holding any button stops it. Only reached from
; CheckAPressOW, so scripts, menus and movement stop it too
; (script text and yes/no boxes have their own: OWTurboA_TextFrame and
; OWTurboA_YesNoFrame). Back here, they are handed to turbo again.
; Returns carry to press A.
	xor a
	ld [wOWTurboAManual], a
	ld hl, wOWTurboATimer
	ld a, [wTextboxFrame]
	bit OW_TURBO_A_F, a
	jr z, .reset
	ld a, [wCurInput]
	and a
	jr nz, .reset
	inc [hl]
	ld a, [hl]
	cp OW_TURBO_A_FRAMES
	ccf
	ret nc
	ld [hl], 0 ; carry still set
	ret

.reset
	xor a
	ld [hl], a
	ret

OWTurboA_TextFrame::
; Called on each frame a text prompt waits for A or B (PromptButton,
; JoyWaitAorB). With OW Turbo A on, in an overworld script, press A after
; OW_TURBO_A_FRAMES frames with no button held: return carry. Any button
; but A hands the rest of the script's text and yes/no boxes to the player.
	assert OW_TURBO_A_F == 7
	ld a, [wTextboxFrame]
	add a ; carry = OW_TURBO_A_F
	ret nc
	ld a, [wScriptRunning]
	and a
	ret z
	ld a, [wBattleMode]
	ld hl, wOWTurboAManual
	or [hl]
	jr nz, .no
	ld hl, wOWTurboATimer
	ldh a, [hJoyDown]
	and a
	jr z, .idle
	ld [hl], 0
	and ~A_BUTTON
	ret z ; a real A advances the text itself
	ld [wOWTurboAManual], a
.no
	xor a
	ret

.idle
	inc [hl]
	ld a, [hl]
	cp OW_TURBO_A_FRAMES
	ccf
	ret nc
	ld [hl], 0
	ld a, A_BUTTON
	ldh [hJoyPressed], a
	ret ; carry still set

DEF IDLE_SPIN_FRAMES EQU 5

IdleSpin:
; "Idle Spin" option: while no button is held, turn the player clockwise
; (Up, Right, Down, Left) every IDLE_SPIN_FRAMES frames, and roll for a
; wild encounter on every turn, like a manual turn. Spins are not
; steps: Repel, poison, eggs and the step counter are untouched.
; Only reached from OWPlayerInput, so scripts and menus stop the spin.
; Returns carry with a script queued if a wild battle starts.
	ld hl, wIdleSpinTimer
	ld a, [wTextboxFrame]
	bit IDLE_SPIN_F, a
	jr z, .reset
	ld a, [wCurInput] ; all buttons held, or a forced downhill D_DOWN
	and a
	jr nz, .reset
	inc [hl]
	ld a, [hl]
	cp IDLE_SPIN_FRAMES
	jr c, .no_turn
	ld [hl], 0
	ld hl, wPlayerDirection
	ld a, [hl]
	rrca
	rrca
	maskbits NUM_DIRECTIONS
	add LOW(.Clockwise)
	ld e, a
	adc HIGH(.Clockwise)
	sub e
	ld d, a
	ld a, [de] ; new direction
	add a
	add a
	ld d, a
	ld a, [hl]
	and %11110011
	or d
	ld [hl], a
	jr RandomEncounter

.no_turn
	and a
	ret

.reset
	xor a
	ld [hl], a
	ret

.Clockwise:
; the next direction clockwise, indexed by the current one
	db LEFT  ; DOWN
	db RIGHT ; UP
	db UP    ; LEFT
	db DOWN  ; RIGHT

RandomEncounter::
	call CheckWildEncounterCooldown
	jr c, .nope
	call CanEncounterWildMon
	jr nc, .nope
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	jr nz, .bug_contest
	farcall TryWildEncounter
	jr nz, .nope
	jr .ok

.bug_contest
	call _TryWildEncounter_BugContest
	jr c, .ok_bug_contest

.nope
	ld a, 1
	and a
	ret

.ok
	ld a, BANK(WildBattleScript)
	ld hl, WildBattleScript
	jr .done

.ok_bug_contest
	ld a, BANK(BugCatchingContestBattleScript)
	ld hl, BugCatchingContestBattleScript
	; fallthrough

.done
	call CallScript
	scf
	ret

WildBattleScript:
	randomwildmon
	startbattle
	reloadmapafterbattle
	end

CanEncounterWildMon::
	ld hl, wStatusFlags
	bit STATUSFLAGS_NO_WILD_ENCOUNTERS_F, [hl]
	jr nz, .no
	ld a, [wEnvironment]
	cp CAVE
	jr z, .ice_check
	cp DUNGEON
	jr z, .ice_check
	farcall CheckGrassCollision
	jr nc, .no

.ice_check
	ld a, [wPlayerTileCollision]
	call CheckIceTile
	jr z, .no
	scf
	ret

.no
	and a
	ret

_TryWildEncounter_BugContest:
	call TryWildEncounter_BugContest
	ret nc
	call ChooseWildEncounter_BugContest
	farjp CheckRepelEffect

ChooseWildEncounter_BugContest::
; Pick a random mon out of ContestMons.

.loop
	call Random
	cp 100 << 1
	jr nc, .loop
	srl a

	ld hl, ContestMons
	ld de, 5 ; chance, 16-bit species, min, max
.CheckMon:
	sub [hl]
	jr c, .GotMon
	add hl, de
	jr .CheckMon

.GotMon:
	inc hl

; Species
	call GetSpeciesIDFromHL
	inc hl
	inc hl
	ld [wTempWildMonSpecies], a

; Min level
	ld a, [hli]
	ld d, a

; Max level
	ld a, [hl]

	sub d
	jr nz, .RandomLevel

; If min and max are the same.
	ld a, d
	jr .GotLevel

.RandomLevel:
; Get a random level between the min and max.
	ld c, a
	inc c
	call Random
	ldh a, [hRandomAdd]
	call SimpleDivide
	add d

.GotLevel:
	ld [wCurPartyLevel], a

	xor a
	ret

TryWildEncounter_BugContest:
	ld a, [wPlayerTileCollision]
	call CheckSuperTallGrassTile
	ld b, 40 percent
	jr z, .ok
	ld b, 20 percent

.ok
	farcall ApplyMusicEffectOnEncounterRate
	farcall ApplyCleanseTagEffectOnEncounterRate
	call Random
	ldh a, [hRandomAdd]
	cp b
	ret c
	ld a, 1
	and a
	ret

INCLUDE "data/wild/bug_contest_mons.asm"

DoBikeStep::
	; If the bike shop owner doesn't have our number, or
	; if we've already gotten the call, we don't have to
	; be here.
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BIKE_SHOP_CALL_F, [hl]
	jr z, .NoCall

	; If we're not on the bike, we don't have to be here.
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	jr nz, .NoCall

	; If we're not in an area of phone service, we don't
	; have to be here.
	call GetMapPhoneService
	and a
	jr nz, .NoCall

	; Check the bike step count and check whether we've
	; taken 65536 of them yet.
	ld hl, wBikeStep
	ld a, [hli]
	ld d, a
	ld e, [hl]
	cp 255
	jr nz, .increment
	ld a, e
	cp 255
	jr z, .dont_increment

.increment
	inc de
	ld [hl], e
	dec hl
	ld [hl], d

.dont_increment
	; If we've taken at least 1024 steps, have the bike
	;  shop owner try to call us.
	ld a, d
	cp HIGH(1024)
	jr c, .NoCall

	; If a call has already been queued, don't overwrite
	; that call.
	ld a, [wSpecialPhoneCallID]
	and a
	jr nz, .NoCall

	; Queue the call.
	ld a, SPECIALCALL_BIKESHOP
	ld [wSpecialPhoneCallID], a
	xor a
	ld [wSpecialPhoneCallID + 1], a
	ld hl, wStatusFlags2
	res STATUSFLAGS2_BIKE_SHOP_CALL_F, [hl]
	scf
	ret

.NoCall:
	xor a
	ret

INCLUDE "engine/overworld/cmd_queue.asm"
