BattleTowerBattleRoom_MapEvents:
	def_warp_events
	warp_event  3,  7, BATTLE_TOWER_HALLWAY, 4
	warp_event  4,  7, BATTLE_TOWER_HALLWAY, 4

	def_coord_events

	def_bg_events

	def_object_events
	object_event  4,  0, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_BATTLE_TOWER_BATTLE_ROOM_YOUNGSTER
	object_event  1,  6, SPRITE_RECEPTIONIST, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, -1

	object_const_def
	const BATTLETOWERBATTLEROOM_YOUNGSTER
	const BATTLETOWERBATTLEROOM_RECEPTIONIST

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
	iffalse Script_BattleRoomLoop
	; resumed from a save: no heal, straight to the next opponent
	applymovement BATTLETOWERBATTLEROOM_RECEPTIONIST, MovementData_BattleTowerBattleRoomReceptionistWalksToPlayer
	applymovement PLAYER, MovementData_BattleTowerBattleRoomPlayerTurnsToFaceReceptionist
	opentext
	writetext Text_BattleFactoryNextUpOpponentNo
	promptbutton
	sjump Script_ContinueBattleRoomChallenge

; beat all 3 opponents in a row
Script_BattleRoomLoop:
	callasm MarkBattleTowerStreakAtStake
	setval BATTLETOWERBATTLEROOM_YOUNGSTER
	special LoadOpponentTrainerAndPokemonWithOTSprite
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
	ifnotequal $0, Script_FailedBattleTowerChallenge
	readmem wNrOfBeatenBattleTowerTrainers
	ifequal BATTLETOWER_STREAK_LENGTH, Script_BeatenAllTrainers
	applymovement BATTLETOWERBATTLEROOM_YOUNGSTER, MovementData_BattleTowerBattleRoomOpponentWalksOut
	warpsound
	disappear BATTLETOWERBATTLEROOM_YOUNGSTER
	callasm BattleFactory_SaveDefeatedOffers
	applymovement BATTLETOWERBATTLEROOM_RECEPTIONIST, MovementData_BattleTowerBattleRoomReceptionistWalksToPlayer
	applymovement PLAYER, MovementData_BattleTowerBattleRoomPlayerTurnsToFaceReceptionist
	opentext
	callasm SetBattleTowerVictoryBP
	callstd ReceiveBPScript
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
Script_ContinueBattleRoomChallenge:
	readmem wBattleFactoryMode
	iffalse Script_ContinueAndBattleNextOpponent
	writetext Text_BattleFactoryModifyTeam
	yesorno
	iffalse Script_ContinueAndBattleNextOpponent
	closetext
	callasm BattleFactory_ExchangeSavedOffers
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
	iffalse Script_ContinueBattleRoomChallenge
	setval BATTLETOWERACTION_CHALLENGECANCELED
	special BattleTowerAction
	closetext
	special FadeOutPalettes
	warpfacing UP, BATTLE_TOWER_1F, 7, 7
	opentext
	sjump Script_BattleTowerHopeToServeYouAgain

Script_FailedBattleTowerChallenge:
	pause 30
	special BattleTowerFade
	warpfacing UP, BATTLE_TOWER_1F, 7, 7

	callasm ResetBattleTowerPoints

	; give back player their party
	setval 0
	writemem wCopyEnemyParty

	opentext
	special TryQuickSave
	; cancel only once the zeroed streak is saved: a reset before this point
	; still finds the run in progress and forfeits it
	setval BATTLETOWERACTION_CHALLENGECANCELED
	special BattleTowerAction
	writetext Text_ThanksForVisiting
	waitendtext

ResetBattleTowerPoints:
	call GetBattleTowerPointsSlot
	ld e, a
	ld d, 0
	ld hl, wBattleTowerNormalPoints
	add hl, de
	ld [hl], d
	ret

Script_BeatenAllTrainers:
	pause 30
	special BattleTowerFade
	warpfacing UP, BATTLE_TOWER_1F, 7, 7
Script_BeatenAllTrainers2:
	opentext
	callasm SetBattleTowerVictoryBP
	callstd ReceiveBPScript
	writetext Text_CongratulationsYouveBeatenAllTheTrainers
	sjump Script_GivePlayerPointsThenPrize

SetBattleTowerVictoryBP:
	ld a, 1
	ld hl, wOptions2
	bit HARD_MODE, [hl]
	jr z, .store
	ld a, 3
.store
	ld [wScriptVar], a
	ret

Text_BattleFactoryNextUpOpponentNo:
	text "Next up, opponent"
	line "no.@"
	text_ram wStringBuffer3
	text "."
	done

Text_BattleFactoryModifyTeam:
	text "Modify your"
	line "present team?"
	done
