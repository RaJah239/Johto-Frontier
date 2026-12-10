SaveMenu:
	call LoadStandardMenuHeader
	farcall DisplaySaveInfoOnSave
	call SpeechTextbox
	call UpdateSprites
	farcall SaveMenu_CopyTilemapAtOnce
	call AskOverwriteSaveFile
	jr c, .refused
	call PauseGameLogic
	call SavedTheGame
	call ResumeGameLogic
	call ExitMenu
	jmp ReturnToMapFromSubmenu

.refused
	call ExitMenu
	call GSReloadPalettes
	farcall SaveMenu_CopyTilemapAtOnce
	scf
	ret

QuickSaveGame::
; Quick-save triggered by holding Start in the overworld
; asks before overwriting a different player's save file
	; never save while linked
	ld a, [wLinkMode]
	and a
	ret nz

	call AskOverwriteSaveFile
	ret c ; the player refused the overwrite
	call PauseGameLogic
	call SavedTheGame
	jr ResumeGameLogic

SaveAfterLinkTrade:
	call PauseGameLogic
	call StageRTCTimeForSave
	call SaveRTC
	newfarcall StorageProdSaveTrade
	; fallthrough

ResumeGameLogic:
	xor a ; FALSE
	ld [wGameLogicPaused], a
	ret

Link_SaveGame:
	call AskOverwriteSaveFile
	ret c
ForceGameSave:
	call PauseGameLogic
	call SavedTheGame
	push af
	call ResumeGameLogic
	pop af
	ret

PauseGameLogic:
	ld a, TRUE
	ld [wGameLogicPaused], a
	ret

SaveHallOfFameGame::
; The Champion save: the induction is committed with the game, atomically.
; GetHallOfFameParty has filled wHallOfFamePokemonList.
	ld hl, wHallOfFamePokemonList
	ld de, wOTPartyMons
	ld bc, HOF_LENGTH
	call CopyBytes
	call StageRTCTimeForSave
	call SaveRTC
	newfarcall StorageProdSaveHall
	ret c
	ld a, SAVE_FILE_VALID
	ld [wSaveFileExists], a
	ret

LoadPokemonData::
; The player's own party as last saved, after a Tower, Factory or link flow.
	farjp StorageProdLoadPokemonData

AskOverwriteSaveFile:
	ld a, [wSaveFileExists]
	and a
	jr z, .erase
	call CompareLoadedAndSavedPlayerID
	ret z ; pretend the player answered "Yes", but without asking

	ld hl, AnotherSaveFileText
	call SaveTheGame_yesorno
	jr z, .refused

	ld hl, AreYouReallyReallySureText
	call SaveTheGame_yesorno
	jr z, .refused

	ld hl, ThisCantBeUndoneText
	call SaveTheGame_yesorno
	jr z, .refused

.erase
	call ErasePreviousSave
	and a
	ret

.refused
	scf
	ret

SaveTheGame_yesorno:
	ld b, BANK(AnotherSaveFileText)
	call MapTextbox
	call LoadMenuTextbox
	lb bc, 0, 7
	call NoYesBox
	ld a, [wMenuCursorY]
	dec a
	call CloseWindow
	push af
	call GSReloadPalettes
	pop af
	and a
	ret

CompareLoadedAndSavedPlayerID::
; Returns z if the saved game belongs to the loaded player.
	newfarcall StorageProdCompareID
	sbc a
	ret

SavedTheGame:
	call SaveGameData
	jr nc, .ok
	call ResumeGameLogic
	ld hl, CouldntSaveTheGameText
	call PrintText
	scf
	ret
.ok
	; copy the original text speed setting to the stack
	ld a, [wOptions]
	push af
	; set text speed to fast
	ld a, TEXT_DELAY_FAST
	ld [wOptions], a
	; <PLAYER> saved the game!
	ld hl, SavedTheGameText
	call PrintText
	; restore the original text speed setting
	pop af
	ld [wOptions], a
	ld de, SFX_SAVE
	call WaitPlaySFX
	call WaitSFX
	and a
	ret

SaveGameData:
; Atomically commits everything to the older image. Returns c on failure.
	call StageRTCTimeForSave
	call SaveRTC
	newfarcall StorageProdSaveFull
	ret c
	ld a, SAVE_FILE_VALID
	ld [wSaveFileExists], a
	ret

SaveOptions::
	farjp StorageProdSaveOptions

EraseLinkBattleStats:
	ld a, BANK(sLinkBattleStats)
	call OpenSRAM
	ld hl, sLinkBattleStats
	ld bc, sLinkBattleStatsEnd - sLinkBattleStats
	xor a
	call ByteFill
	jmp CloseSRAM

EraseBattleTowerStatus:
	ld a, BANK(sBattleTowerChallengeState)
	call OpenSRAM
	xor a
	ld [sBattleTowerChallengeState], a
	jmp CloseSRAM

HallOfFame_InitSaveIfNeeded:
	ld a, [wSavedAtLeastOnce]
	and a
	ret nz
	; fallthrough

ErasePreviousSave:
; A new game starts with empty working state and an empty Hall of Fame
; in its first image, so only the working copies are reset here.
	call EraseLinkBattleStats
	call SaveData
	call EraseBattleTowerStatus
	ld a, BANK(sStackTop)
	call OpenSRAM
	xor a
	ld [sStackTop + 0], a
	ld [sStackTop + 1], a
	call CloseSRAM
	ld a, $1
	ld [wSavedAtLeastOnce], a
	ret

TryLoadSaveFile:
	newfarcall StorageProdLoad
	jr c, .corrupt
	ld a, SAVE_FILE_VALID
	ld [wSaveFileExists], a
	call LoadFakeRTC
	and a
	ret

.corrupt
	ld a, [wOptions]
	push af
	set NO_TEXT_SCROLL, a
	ld [wOptions], a
	ld hl, SaveFileCorruptedText
	call PrintText
	pop af
	ld [wOptions], a
	scf
	ret

TryLoadSaveData:
; Boot: admit a complete image, then expose only the options and the few
; fields the main menu needs. Anything else leaves the defaults.
	xor a ; SAVE_FILE_NONE
	ld [wSaveFileExists], a
	newfarcall StorageProdPreview
	jr c, .failed
	ld a, SAVE_FILE_VALID
	ld [wSaveFileExists], a
	ret

.failed
	cp 3 ; blank media
	jr z, .none
	ld a, SAVE_FILE_UNUSABLE
	ld [wSaveFileExists], a
.none
	ld hl, DefaultOptions
	ld de, wOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	xor a
	ld [wOptions5], a
	jmp ClearClock

INCLUDE "data/default_options.asm"

SaveData:
	; the process of erasing the save from a previous game file
	ld a, BANK(sCrystalData)
	call OpenSRAM
	ld hl, wCrystalData
	ld de, sCrystalData
	ld bc, wCrystalDataEnd - wCrystalData
	call CopyBytes
	jmp CloseSRAM

_LoadData:
	ld a, BANK(sCrystalData)
	call OpenSRAM
	ld hl, sCrystalData
	ld de, wCrystalData
	ld bc, wCrystalDataEnd - wCrystalData
	call CopyBytes
	jmp CloseSRAM

SavedTheGameText:
	text_far _SavedTheGameText
	text_end

AnotherSaveFileText:
	text_far _AnotherSaveFileText
	text_end

AreYouReallyReallySureText:
	text_far _AreYouReallyReallySureText
	text_end

ThisCantBeUndoneText:
	text_far _ThisCantBeUndoneText
	text_end

SaveFileCorruptedText:
	text_far _SaveFileCorruptedText
	text_end

CouldntSaveTheGameText:
	text_far _CouldntSaveTheGameText
	text_end
