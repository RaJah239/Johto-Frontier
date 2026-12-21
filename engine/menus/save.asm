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
	call SavePokemonData
	call SaveChecksum
	call SaveBackupPokemonData
	call SaveBackupChecksum
	farcall BackupPartyMonMail
	call SaveRTC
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
	call ResumeGameLogic
	and a
	ret

PauseGameLogic:
	ld a, TRUE
	ld [wGameLogicPaused], a
	ret

AddHallOfFameEntry:
; Only the first and the latest team are kept:
; slot 1 holds the very first, slot 0 the latest one.
	ld a, BANK(sHallOfFame)
	call OpenSRAM

	; Find the oldest stored team (slot 0 if there is at most one).
	ld b, NUM_HOF_TEAMS - 1
	ld hl, sHallOfFame + HOF_LENGTH * (NUM_HOF_TEAMS - 1)
	ld de, -HOF_LENGTH
.find
	ld a, [hl]
	and a
	jr nz, .found
	add hl, de
	dec b
	jr nz, .find
.found
	ld a, [hl]
	and a
	jr z, .write ; no team stored yet

	; Move it to slot 1 (unless it already is there), then free every
	; slot after that.
	ld de, sHallOfFame + HOF_LENGTH
	ld a, h
	cp d
	jr nz, .move
	ld a, l
	cp e
	jr z, .moved
.move
	ld bc, HOF_LENGTH
	call .CopyTeam
.moved
	ld hl, sHallOfFame + HOF_LENGTH * 2
	ld de, HOF_LENGTH
	ld b, NUM_HOF_TEAMS - 2
.clear
	ld [hl], 0
	add hl, de
	dec b
	jr nz, .clear

.write
	ld hl, wHallOfFamePokemonList
	ld de, sHallOfFame
	ld bc, wHallOfFamePokemonListEnd - wHallOfFamePokemonList + 1
	call .CopyTeam
	jmp CloseSRAM

.CopyTeam:
; Copy bc bytes from hl to de. The first byte (nonzero when a team is stored)
; is cleared first and written last, so a power loss mid-copy leaves the slot
; reading as empty instead of half old, half new.
	push de
	xor a
	ld [de], a
	ld a, [hli]
	push af
	inc de
	dec bc
	call CopyBytes
	pop af
	pop de
	ld [de], a
	ret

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

CompareLoadedAndSavedPlayerID:
	ld a, BANK(sPlayerData)
	call OpenSRAM
	ld hl, sPlayerData + (wPlayerID - wPlayerData)
	ld a, [hli]
	ld c, [hl]
	ld b, a
	call CloseSRAM
	ld a, [wPlayerID]
	cp b
	ret nz
	ld a, [wPlayerID + 1]
	cp c
	ret

SavedTheGame:
	call SaveGameData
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
	jmp WaitSFX

SaveGameData:
	ld a, TRUE
	ld [wSaveFileExists], a
	call StageRTCTimeForSave
	farcall SweepCooldowns
	call ValidateSave
	call SaveOptions
	call SavePlayerData
	call SavePokemonData
	ld a, BANK(sBattleTowerChallengeState)
	call OpenSRAM
	ld a, [sBattleTowerChallengeState]
	cp BATTLETOWER_RECEIVED_REWARD
	jr nz, .ok
	xor a
	ld [sBattleTowerChallengeState], a
.ok
	call CloseSRAM

	; At this point, there is no longer any harm in setting this. We can't set
	; it earlier, because it might confuse the load routine into using bad
	; box/mail data, and we can't set it later because we need to set it
	; before our main save copy is valid.
	ld a, 1
	call SetSavePhase

	call SaveChecksum
	call WriteBackupSave
	call SaveRTC
	jmp CloseSRAM ; just in case

WriteBackupSave:
; Runs after saving the main copy. Writes the "pseudo-WRAM" copies of storage
; and mail, then creates the backup save. This process is automatically run
; on game load if we have a valid main save but not a backup save.
	; Save storage and mail to backup
	farcall BackupPartyMonMail
	call SaveStorageSystem

	; Save the backup copy of game data.
	call ValidateBackupSave
	call SaveBackupOptions
	call SaveBackupPlayerData
	call SaveBackupPokemonData
	call SaveBackupChecksum

	; Finished saving.
	xor a
	call SetSavePhase
	jmp CloseSRAM

LoadStorageSystem:
; Copy backup storage system to active.
	ld hl, sBackupNewBox1
	ld de, sNewBox1
	call CopyStorageSystem

	; Initialize allocation information.
	farjp FlushStorageSystem

SaveStorageSystem:
; Copy active storage system to backup.
	ld hl, sNewBox1
	ld de, sBackupNewBox1
	; fallthrough

CopyStorageSystem:
	ld a, BANK(sNewBox1)
	call OpenSRAM
	ld bc, sNewBoxEnd - sNewBox1
	call CopyBytes
	jmp CloseSRAM

EraseLinkBattleStats:
	ld a, BANK(sLinkBattleStats)
	call OpenSRAM
	ld hl, sLinkBattleStats
	ld bc, sLinkBattleStatsEnd - sLinkBattleStats
	xor a
	call ByteFill
	jmp CloseSRAM

EraseHallOfFame:
	ld a, BANK(sHallOfFame)
	call OpenSRAM
	ld hl, sHallOfFame
	ld bc, sHallOfFameEnd - sHallOfFame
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
	call EraseHallOfFame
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

ValidateSave:
	ld a, BANK(sCheckValue1) ; aka BANK(sCheckValue2)
	call OpenSRAM
	ld a, SAVE_CHECK_VALUE_1
	ld [sCheckValue1], a
	ld a, SAVE_CHECK_VALUE_2
	ld [sCheckValue2], a
	jmp CloseSRAM

SaveOptions:
	ld a, BANK(sOptions)
	call OpenSRAM
	ld hl, wOptions
	ld de, sOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	ld a, [wOptions]
	and ~(1 << NO_TEXT_SCROLL)
	ld [sOptions], a
	ld hl, sOptions5
	call SaveOptions5
	jmp CloseSRAM

SaveOptions5:
; Write wOptions5, a check byte (the value xor OPTIONS5_CHECK) and wAutoWildRun to the
; save slot at hl. The slot's SRAM bank must be open.
	ld a, [wOptions5]
	ld [hli], a
	xor OPTIONS5_CHECK
	ld [hli], a
	ld a, [wAutoWildRun]
	and a
	jr z, .store_run
	ld a, AUTOWILD_RUN_SAVED
.store_run
	ld [hl], a
	ret

LoadOptions5:
; Restore wOptions5 and wAutoWildRun from the save slot at hl, unless the check byte is
; wrong (a save from before this was stored: keep the default, all off).
	ld a, [hli]
	ld b, a
	xor OPTIONS5_CHECK
	cp [hl]
	ret nz
	ld a, b
	ld [wOptions5], a
	inc hl
	ld a, [hl]
	cp AUTOWILD_RUN_SAVED
	ld a, 0
	jr nz, .store_run
	inc a
.store_run
	ld [wAutoWildRun], a
	ret

SavePlayerData:
	ld a, BANK(sPlayerData)
	call OpenSRAM
	ld hl, wPlayerData
	ld de, sPlayerData
	ld bc, wPlayerDataEnd - wPlayerData
	call CopyBytes
	ld hl, wCurMapData
	ld de, sCurMapData
	ld bc, wCurMapDataEnd - wCurMapData
	call CopyBytes
	; commit the PRNG state while this bank is open
	ldh a, [hRandomState]
	ld [sRandomState], a
	ldh a, [hRandomState + 1]
	ld [sRandomState + 1], a
	ldh a, [hRandomState + 2]
	ld [sRandomState + 2], a
	ldh a, [hRandomState + 3]
	ld [sRandomState + 3], a
	callfar SaveMonPalOverridesToSRAM
	ld hl, sBagCursors
	call SaveBagCursors
	ld a, BANK(sGGBagStash)
	call OpenSRAM
	ld de, sGGBagStash
	farcall GGBagStash_SaveToSRAM
	jmp CloseSRAM

SaveBagCursors:
; Copy the bag's last pocket and per-pocket cursor / scroll positions
; (wBagCursors) to the save slot at hl: a SAVE_CHECK_VALUE_1 byte, then
; the data. The slot's SRAM bank must be open.
	ld a, SAVE_CHECK_VALUE_1
	ld [hli], a
	ld d, h
	ld e, l
	ld hl, wBagCursors
	ld bc, wBagCursorsEnd - wBagCursors
	jmp CopyBytes

LoadBagCursors:
; Restore wBagCursors from the save slot at hl, unless its check byte is
; missing (a save from before this was stored: keep the defaults).
	ld a, [hli]
	cp SAVE_CHECK_VALUE_1
	ret nz
	ld de, wBagCursors
	ld bc, wBagCursorsEnd - wBagCursors
	jmp CopyBytes

SavePokemonData:
	ld a, BANK(sPokemonData)
	call OpenSRAM
	ld hl, wPokemonData
	ld de, sPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call CopyBytes
	ld hl, sPokemonData
	newfarcall PackSavedPokemonData
	jmp CloseSRAM

SaveChecksum:
	ld hl, sGameData
	ld bc, sGameDataEnd - sGameData
	ld a, BANK(sGameData)
	call OpenSRAM
	call Checksum
	ld a, e
	ld [sChecksum + 0], a
	ld a, d
	ld [sChecksum + 1], a
	jmp CloseSRAM

ValidateBackupSave:
	ld a, BANK(sBackupCheckValue1) ; aka BANK(sBackupCheckValue2)
	call OpenSRAM
	ld a, SAVE_CHECK_VALUE_1
	ld [sBackupCheckValue1], a
	ld a, SAVE_CHECK_VALUE_2
	ld [sBackupCheckValue2], a
	jmp CloseSRAM

SaveBackupOptions:
	ld a, BANK(sBackupOptions)
	call OpenSRAM
	ld hl, wOptions
	ld de, sBackupOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	ld hl, sBackupOptions5
	call SaveOptions5
	jmp CloseSRAM

SaveBackupPlayerData:
	ld a, BANK(sBackupPlayerData)
	call OpenSRAM
	ld hl, wPlayerData
	ld de, sBackupPlayerData
	ld bc, wPlayerDataEnd - wPlayerData
	call CopyBytes
	ld hl, wCurMapData
	ld de, sBackupCurMapData
	ld bc, wCurMapDataEnd - wCurMapData
	call CopyBytes
	; commit the PRNG state to the backup slot while this bank is
	; open
	ldh a, [hRandomState]
	ld [sBackupRandomState], a
	ldh a, [hRandomState + 1]
	ld [sBackupRandomState + 1], a
	ldh a, [hRandomState + 2]
	ld [sBackupRandomState + 2], a
	ldh a, [hRandomState + 3]
	ld [sBackupRandomState + 3], a
	callfar SaveBackupMonPalOverridesToSRAM
	ld hl, sBackupBagCursors
	call SaveBagCursors
	ld a, BANK(sBackupGGBagStash)
	call OpenSRAM
	ld de, sBackupGGBagStash
	farcall GGBagStash_SaveToSRAM
	jmp CloseSRAM

SaveBackupPokemonData:
	ld a, BANK(sBackupPokemonData)
	call OpenSRAM
	ld hl, wPokemonData
	ld de, sBackupPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call CopyBytes
	ld hl, sBackupPokemonData
	newfarcall PackSavedPokemonData
	jmp CloseSRAM

SaveBackupChecksum:
	ld hl, sBackupGameData
	ld bc, sBackupGameDataEnd - sBackupGameData
	ld a, BANK(sBackupGameData)
	call OpenSRAM
	call Checksum
	ld a, e
	ld [sBackupChecksum + 0], a
	ld a, d
	ld [sBackupChecksum + 1], a
	jmp CloseSRAM

WasMidSaveAborted:
; Returns z if the system was reset mid-saving.
	ld a, BANK(sWritingBackup)
	call OpenSRAM
	ld a, [sWritingBackup]
	dec a
	jmp CloseSRAM

SetSavePhase:
; set current save phase: 1 (saving), 0 (not saving).
	push af
	ld a, BANK(sWritingBackup)
	call OpenSRAM
	pop af
	ld [sWritingBackup], a
	jmp CloseSRAM

TryLoadSaveFile:
	call VerifyChecksum
	jr nz, .backup
	call LoadPlayerData
	call LoadPokemonData
	; If a mid-save was aborted but main save data is good, finish it.
	call WasMidSaveAborted
	call z, WriteBackupSave
	farcall RestorePartyMonMail
	call LoadStorageSystem
	call LoadFakeRTC
	farcall SweepCooldowns
	farcall SweepPhoneList

	; Just in case
	call WriteBackupSave
	and a
	ret

.backup
	call VerifyBackupChecksum
	jr nz, .corrupt
	call LoadBackupPlayerData
	call LoadBackupPokemonData
	farcall RestorePartyMonMail
	call LoadStorageSystem
	call LoadFakeRTC
	farcall SweepCooldowns
	farcall SweepPhoneList
	call SaveGameData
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
	xor a ; FALSE
	ld [wSaveFileExists], a
	call CheckPrimarySaveFile
	ld a, [wSaveFileExists]
	and a
	jr z, .backup

	ld a, BANK(sPlayerData)
	call OpenSRAM
	ld hl, sPlayerData + wStartDay - wPlayerData
	ld de, wStartDay
	ld bc, 8
	call CopyBytes
	ld hl, sPlayerData + wStatusFlags - wPlayerData
	ld de, wStatusFlags
	ld a, [hl]
	ld [de], a
	ld hl, sPlayerData + wNumKeyItems - wPlayerData
	ld de, wNumKeyItems
	ld bc, wNumBalls - wNumKeyItems
	call CopyBytes
	; Main-menu Options must honor the saved League difficulty lock.
	ld a, [sPlayerData + wEventFlags + EVENT_LEAGUE_HARD_MODE_LOCKED / 8 - wPlayerData]
	ld [wEventFlags + EVENT_LEAGUE_HARD_MODE_LOCKED / 8], a
	jmp CloseSRAM

.backup
	call CheckBackupSaveFile
	ld a, [wSaveFileExists]
	and a
	jr z, .corrupt

	ld a, BANK(sBackupPlayerData)
	call OpenSRAM
	ld hl, sBackupPlayerData + wStartDay - wPlayerData
	ld de, wStartDay
	ld bc, 8
	call CopyBytes
	ld hl, sBackupPlayerData + wStatusFlags - wPlayerData
	ld de, wStatusFlags
	ld a, [hl]
	ld [de], a
	ld hl, sBackupPlayerData + wNumKeyItems - wPlayerData
	ld de, wNumKeyItems
	ld bc, wNumBalls - wNumKeyItems
	call CopyBytes
	ld a, [sBackupPlayerData + wEventFlags + EVENT_LEAGUE_HARD_MODE_LOCKED / 8 - wPlayerData]
	ld [wEventFlags + EVENT_LEAGUE_HARD_MODE_LOCKED / 8], a
	jmp CloseSRAM

.corrupt
	ld hl, DefaultOptions
	ld de, wOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	xor a
	ld [wOptions5], a
	ld [wAutoWildRun], a
	jmp ClearClock

INCLUDE "data/default_options.asm"

CheckPrimarySaveFile:
	ld a, BANK(sCheckValue1) ; aka BANK(sCheckValue2)
	call OpenSRAM
	ld a, [sCheckValue1]
	cp SAVE_CHECK_VALUE_1
	jr nz, .nope
	ld a, [sCheckValue2]
	cp SAVE_CHECK_VALUE_2
	jr nz, .nope
	ld hl, sOptions
	ld de, wOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	ld hl, sOptions5
	call LoadOptions5
	call CloseSRAM
	ld a, TRUE
	ld [wSaveFileExists], a
.nope
	jmp CloseSRAM

CheckBackupSaveFile:
	ld a, BANK(sBackupCheckValue1) ; aka BANK(sBackupCheckValue2)
	call OpenSRAM
	ld a, [sBackupCheckValue1]
	cp SAVE_CHECK_VALUE_1
	jr nz, .nope
	ld a, [sBackupCheckValue2]
	cp SAVE_CHECK_VALUE_2
	jr nz, .nope
	ld hl, sBackupOptions
	ld de, wOptions
	ld bc, wOptionsEnd - wOptions
	call CopyBytes
	ld hl, sBackupOptions5
	call LoadOptions5
	ld a, $2
	ld [wSaveFileExists], a
.nope
	jmp CloseSRAM

LoadPlayerData:
	ld a, BANK(sPlayerData)
	call OpenSRAM
	ld hl, sPlayerData
	ld de, wPlayerData
	ld bc, wPlayerDataEnd - wPlayerData
	call CopyBytes
	ld hl, sCurMapData
	ld de, wCurMapData
	ld bc, wCurMapDataEnd - wCurMapData
	call CopyBytes
	; restore the PRNG state; an old save leaves it zero, and
	; Random reseeds itself on the next call
	ld a, [sRandomState]
	ldh [hRandomState], a
	ld a, [sRandomState + 1]
	ldh [hRandomState + 1], a
	ld a, [sRandomState + 2]
	ldh [hRandomState + 2], a
	ld a, [sRandomState + 3]
	ldh [hRandomState + 3], a
	callfar LoadMonPalOverridesFromSRAM
	ld hl, sBagCursors
	call LoadBagCursors
	ld a, BANK(sGGBagStash)
	call OpenSRAM
	ld de, sGGBagStash
	farcall GGBagStash_LoadFromSRAM
	call CloseSRAM
	ld a, BANK(sBattleTowerChallengeState)
	call OpenSRAM
	ld a, [sBattleTowerChallengeState]
	cp BATTLETOWER_RECEIVED_REWARD
	jr nz, .not_4
	ld a, BATTLETOWER_WON_CHALLENGE
	ld [sBattleTowerChallengeState], a
.not_4
	jmp CloseSRAM

LoadPokemonData:
	ld a, BANK(sPokemonData)
	call OpenSRAM
	ld hl, sPokemonData
	ld de, wPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call CopyBytes
	call CloseSRAM
	farjp UnpackSavedPokemonData

VerifyChecksum:
	ld hl, sGameData
	ld bc, sGameDataEnd - sGameData
	ld a, BANK(sGameData)
	call OpenSRAM
	call Checksum
	ld a, [sChecksum + 0]
	cp e
	jr nz, .fail
	ld a, [sChecksum + 1]
	cp d
.fail
	push af
	call CloseSRAM
	pop af
	ret

LoadBackupPlayerData:
	ld a, BANK(sBackupPlayerData)
	call OpenSRAM
	ld hl, sBackupPlayerData
	ld de, wPlayerData
	ld bc, wPlayerDataEnd - wPlayerData
	call CopyBytes
	ld hl, sBackupCurMapData
	ld de, wCurMapData
	ld bc, wCurMapDataEnd - wCurMapData
	call CopyBytes
	; restore the PRNG state from the backup slot
	ld a, [sBackupRandomState]
	ldh [hRandomState], a
	ld a, [sBackupRandomState + 1]
	ldh [hRandomState + 1], a
	ld a, [sBackupRandomState + 2]
	ldh [hRandomState + 2], a
	ld a, [sBackupRandomState + 3]
	ldh [hRandomState + 3], a
	callfar LoadBackupMonPalOverridesFromSRAM
	ld hl, sBackupBagCursors
	call LoadBagCursors
	ld a, BANK(sBackupGGBagStash)
	call OpenSRAM
	ld de, sBackupGGBagStash
	farcall GGBagStash_LoadFromSRAM
	jmp CloseSRAM

LoadBackupPokemonData:
	ld a, BANK(sBackupPokemonData)
	call OpenSRAM
	ld hl, sBackupPokemonData
	ld de, wPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call CopyBytes
	call CloseSRAM
	farjp UnpackSavedPokemonData

VerifyBackupChecksum:
	ld hl, sBackupGameData
	ld bc, sBackupGameDataEnd - sBackupGameData
	ld a, BANK(sBackupGameData)
	call OpenSRAM
	call Checksum
	ld a, [sBackupChecksum + 0]
	cp e
	jr nz, .fail
	ld a, [sBackupChecksum + 1]
	cp d
.fail
	push af
	call CloseSRAM
	pop af
	ret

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

Checksum:
	ld de, 0
.loop
	ld a, [hli]
	add e
	ld e, a
	ld a, 0
	adc d
	ld d, a
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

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
