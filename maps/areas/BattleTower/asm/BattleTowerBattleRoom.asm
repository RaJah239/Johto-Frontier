	object_const_def
	const BATTLETOWERBATTLEROOM_YOUNGSTER
	const BATTLETOWERBATTLEROOM_RECEPTIONIST
; TODOTEXT to optimise this eventually
BattleTowerBattleRoom_MapScripts:
	def_scene_scripts
	scene_script BattleTowerBattleRoomEnterScene, SCENE_BATTLETOWERBATTLEROOM_ENTER
	scene_script BattleTowerBattleRoomNoopScene,  SCENE_BATTLETOWERBATTLEROOM_NOOP

	def_callbacks

BattleTowerBattleRoomEnterScene:
	disappear BATTLETOWERBATTLEROOM_YOUNGSTER
	sdefer Script_BattleRoom
	setscene SCENE_BATTLETOWERBATTLEROOM_NOOP
BattleTowerBattleRoomNoopScene:
	end

Script_BattleRoom:
	applymovement PLAYER, MovementData_BattleTowerBattleRoomPlayerWalksIn
	readmem wBattleFactoryMode
	iffalse Script_BattleRoomLoop
	callasm BattleFactory_Start
	iffalse Script_BattleRoomGenerationFailed
; beat all 3 opponents in a row
Script_BattleRoomLoop:
	setval BATTLETOWERBATTLEROOM_YOUNGSTER
	special LoadOpponentTrainerAndPokemonWithOTSprite
	iffalse Script_BattleRoomGenerationFailed
	appear BATTLETOWERBATTLEROOM_YOUNGSTER
	warpsound
	waitsfx
	applymovement BATTLETOWERBATTLEROOM_YOUNGSTER, MovementData_BattleTowerBattleRoomOpponentWalksIn
	opentext
	battletowertext BATTLETOWERTEXT_INTRO
	promptbutton
	closetext
	checkevent EVENT_BATTLE_TOWER_TRICK_ROOM_MODE
	iftrue .trick_room
	checkevent EVENT_BATTLE_TOWER_INVERSE_MODE
	iftrue .Inverse
	sjump .Merge2
.Inverse:
	loadvar VAR_BATTLETYPE, BATTLETYPE_INVERSE
	sjump .Merge2
.trick_room:
	loadvar VAR_BATTLETYPE, BATTLETYPE_TRICK_ROOM
.Merge2:
	special BattleTowerBattle ; predef StartBattle
	special FadeOutPalettes
	reloadmap
	ifequal $ff, Script_BattleRoomGenerationFailed
	ifnotequal $0, Script_FailedBattleTowerChallenge
	readmem wNrOfBeatenBattleTowerTrainers
	ifequal BATTLETOWER_STREAK_LENGTH, Script_BeatenAllTrainers
	applymovement BATTLETOWERBATTLEROOM_YOUNGSTER, MovementData_BattleTowerBattleRoomOpponentWalksOut
	warpsound
	disappear BATTLETOWERBATTLEROOM_YOUNGSTER
	readmem wBattleFactoryMode
	iftrue .factory_exchange
	applymovement BATTLETOWERBATTLEROOM_RECEPTIONIST, MovementData_BattleTowerBattleRoomReceptionistWalksToPlayer
	applymovement PLAYER, MovementData_BattleTowerBattleRoomPlayerTurnsToFaceReceptionist
	opentext
	writetext Text_YourMonWillBeHealedToFullHealth
	waitbutton
	closetext
	special SaveMusic
	playmusic MUSIC_HEAL
	special FadeOutPalettes
	special LoadMapPalettes
	pause 60
	special FadeInPalettes_EnableDynNoApply
	special RestoreMusic
	opentext
	writetext Text_NextUpOpponentNo
	yesorno
	iffalse Script_DontBattleNextOpponent
	sjump Script_ContinueAndBattleNextOpponent

.factory_exchange
	applymovement BATTLETOWERBATTLEROOM_RECEPTIONIST, MovementData_BattleTowerBattleRoomReceptionistWalksToPlayer
	applymovement PLAYER, MovementData_BattleTowerBattleRoomPlayerTurnsToFaceReceptionist
	opentext
	writetext Text_BattleFactoryAdjustParty
	yesorno
	iffalse Script_ContinueAndBattleNextOpponent
	closetext
	callasm BattleFactory_ExchangeDefeatedTeam
	sjump Script_BattleRoomNextOpponent

Script_ContinueAndBattleNextOpponent:
	closetext
Script_BattleRoomNextOpponent:
	applymovement PLAYER, MovementData_BattleTowerBattleRoomPlayerTurnsToFaceNextOpponent
	applymovement BATTLETOWERBATTLEROOM_RECEPTIONIST, MovementData_BattleTowerBattleRoomReceptionistWalksAway
	sjump Script_BattleRoomLoop

Script_DontBattleNextOpponent:
	writetext Text_SaveAndEndTheSession
	yesorno
	iffalse Script_DontSaveAndEndTheSession
	setval BATTLETOWERACTION_SAVELEVELGROUP ; save level group
	special BattleTowerAction
	setval BATTLETOWERACTION_SAVEOPTIONS ; choose reward
	special BattleTowerAction
	setval BATTLETOWERACTION_SAVE_AND_QUIT ; quicksave
	special BattleTowerAction
	pause 5
	playsound SFX_SAVE
	waitsfx
	pause 10
	special FadeOutPalettes
	special Reset
Script_DontSaveAndEndTheSession:
	writetext Text_CancelYourBattleRoomChallenge
	yesorno
	iffalse Script_ContinueAndBattleNextOpponent
	setval BATTLETOWERACTION_CHALLENGECANCELED
	special BattleTowerAction
	closetext
	special FadeOutPalettes
	warpfacing UP, BATTLE_TOWER_1F, 7, 7
	opentext
	sjump Script_BattleTowerHopeToServeYouAgain

Script_BattleRoomGenerationFailed:
	; Reject a partial team without awarding a win or resetting points.
	setval 0
	writemem wCopyEnemyParty
	setval BATTLETOWERACTION_CHALLENGECANCELED
	special BattleTowerAction
	special FadeOutPalettes
	warpfacing UP, BATTLE_TOWER_1F, 7, 7
	opentext
	sjump Script_BattleTowerHopeToServeYouAgain

Script_FailedBattleTowerChallenge:
	pause 30
	special BattleTowerFade
	warpfacing UP, BATTLE_TOWER_1F, 7, 7
	; Stage cancellation in working SRAM; TryQuickSave commits cancellation,
	; reset points and map position atomically in one StorageProdSaveFull.
	callasm StageBattleTowerChallengeCanceled

	; determine mirror mode first
	callasm CheckCopyEnemyPartyFlag
	iftrue .mirror_mode

.normal_mode
	callasm CheckHardModeASM
	iftrue .normal_hard

	callasm ResetBattleTowerPoints
	sjump .finish

.normal_hard
	callasm ResetHardModeBattleTowerPoints
	sjump .finish

.mirror_mode
	callasm CheckHardModeASM
	iftrue .mirror_hard

	callasm ResetBattleTowerRandomModePoints
	sjump .finish

.mirror_hard
	callasm ResetBattleTowerRandomModeHardModePoints

.finish
	; give back player their party
	setval 0
	writemem wCopyEnemyParty

	opentext
	special TryQuickSave
	iftrue .saved
	setval BATTLETOWERACTION_CHALLENGECANCELED
	special BattleTowerAction
.saved
	writetext Text_ThanksForVisiting
	waitendtext

StageBattleTowerChallengeCanceled:
	ld a, BANK(sBattleTowerChallengeState)
	call OpenSRAM
	ld a, BATTLETOWER_NO_CHALLENGE
	ld [sBattleTowerChallengeState], a
	jmp CloseSRAM

ResetBattleTowerRandomModePoints:
	; determine mode and pick WRAM pointer
	CheckEventFlag EVENT_BATTLE_TOWER_INVERSE_MODE
	jr nz, .inverse

	CheckEventFlag EVENT_BATTLE_TOWER_TRICK_ROOM_MODE
	jr nz, .trick_room

.normal
	ld hl, wBattleTowerRandomModeNormalPoints
	jr .set_zero

.inverse
	ld hl, wBattleTowerRandomModeInversePoints
	jr .set_zero

.trick_room
	ld hl, wBattleTowerRandomModeTrickRoomPoints

.set_zero
	ld a, 0
	ld [hl], a
	ret

ResetBattleTowerPoints:
	; determine mode and pick WRAM pointer
	CheckEventFlag EVENT_BATTLE_TOWER_INVERSE_MODE
	jr nz, .inverse

	CheckEventFlag EVENT_BATTLE_TOWER_TRICK_ROOM_MODE
	jr nz, .trick_room

.normal
	ld hl, wBattleTowerNormalPoints
	jr .set_zero

.inverse
	ld hl, wBattleTowerInversePoints
	jr .set_zero

.trick_room
	ld hl, wBattleTowerTrickRoomPoints

.set_zero
	ld a, 0
	ld [hl], a
	ret

ResetBattleTowerRandomModeHardModePoints:
	; determine mode and pick WRAM pointer
	CheckEventFlag EVENT_BATTLE_TOWER_INVERSE_MODE
	jr nz, .inverse

	CheckEventFlag EVENT_BATTLE_TOWER_TRICK_ROOM_MODE
	jr nz, .trick_room

.normal
	ld hl, wBattleTowerRandomModeHardModeNormalPoints
	jr .set_zero

.inverse
	ld hl, wBattleTowerRandomModeHardModeInversePoints
	jr .set_zero

.trick_room
	ld hl, wBattleTowerRandomModeHardModeTrickRoomPoints

.set_zero
	ld a, 0
	ld [hl], a
	ret

ResetHardModeBattleTowerPoints:
	; determine mode and pick WRAM pointer
	CheckEventFlag EVENT_BATTLE_TOWER_INVERSE_MODE
	jr nz, .inverse

	CheckEventFlag EVENT_BATTLE_TOWER_TRICK_ROOM_MODE
	jr nz, .trick_room

.normal
	ld hl, wBattleTowerHardModeNormalPoints
	jr .set_zero

.inverse
	ld hl, wBattleTowerHardModeInversePoints
	jr .set_zero

.trick_room
	ld hl, wBattleTowerHardModeTypelessPoints

.set_zero
	ld a, 0
	ld [hl], a
	ret

Script_BeatenAllTrainers:
	pause 30
	special BattleTowerFade
	warpfacing UP, BATTLE_TOWER_1F, 7, 7
Script_BeatenAllTrainers2:
	opentext
	writetext Text_CongratulationsYouveBeatenAllTheTrainers
	sjump Script_GivePlayerPointsThenPrize

Text_BattleFactoryAdjustParty:
	text "Adjust your party"
	line "before continuing?"
	done

BattleTowerBattleRoom_MapEvents:
	def_warp_events
	warp_event  3,  7, BATTLE_TOWER_HALLWAY, 4
	warp_event  4,  7, BATTLE_TOWER_HALLWAY, 4

	def_coord_events

	def_bg_events

	def_object_events
	object_event  4,  0, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_BATTLE_TOWER_BATTLE_ROOM_YOUNGSTER
	object_event  1,  6, SPRITE_RECEPTIONIST, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, -1
