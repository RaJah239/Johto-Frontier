; Bosses switching against the player's likely switch-in.

DEF MSIM_SAVED_FIELD_LENGTH EQU 7 + NUM_BATTLE_STATS * 2 + 13 + 4 + 1 + 1 + 1 + 2
	assert wMSimSavedPreReset - wMSimSavedField == MSIM_SAVED_FIELD_LENGTH
DEF MSIM_SAVED_PLAYER_LENGTH EQU 33 ; wBattleMonSpecies .. wBattleMonStructEnd
	assert wBattleMonStructEnd - wBattleMonSpecies == MSIM_SAVED_PLAYER_LENGTH

MSim_DoubleSwitch:
; (AI_MatchupSwitch: the mon that's out beats the player's mon) Bosses only.
; The player will likely switch out (AI_PlayerLikelySwitches) and has a
; healthy mon that resists every attack of this one (AI_WallingSwitchIn). If
; this mon also loses the 1-on-1 to that mon, switch now to one that beats it
; (the two switches happen together: no hit on the way in) and also beats the
; player's mon that's out now (coming in to its hit, in case it stays).
; Return carry and a = the OT party index to switch to.
	newfarcall AI_IsBossTrainer
	ret nc
	farcall AI_PlayerLikelySwitches
	ret nc
	farcall AI_WallingSwitchIn ; c = that mon
	ret nc
	; (MSim_Begin keeps its saves on the stack: not across it)
	ld a, c
	ld [wAIPredictTypes], a
	call MSim_Begin
	; keep the player's mon and the field (MSim_SaveField will hold the
	; switch-in's)
	ld hl, wBattleMonSpecies
	ld de, wMSimSavedPlayerMon
	ld c, MSIM_SAVED_PLAYER_LENGTH
	call MSim_ToSaveBank
	ld hl, wPlayerStats
	ld c, NUM_BATTLE_STATS * 2
	call MSim_ToSaveBank
	ld hl, wPlayerSubStatus5
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wPlayerEncoreCount
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wPlayerToxicCount
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wMSimSavedField
	ld de, wMSimSavedFieldCopy
	ld c, MSIM_SAVED_FIELD_LENGTH
	call MSim_CopyInSaveBank
	ld a, [wAIPredictTypes]
	ld c, a
	call MSim_LoadPlayerMon
	call MSim_SaveField

	; does the mon that's out beat it too?
	call MSim_SetupActive
	call MSim_RunBest
	jr c, .stay
	xor a ; (no hit on the way in)
	ld [wMSimMode], a
	call MSim_FindBest
	ld a, [wMSimBestIndex]
	cp $ff
	jr z, .stay
	ld [wAIPredictTypes + 1], a
	call .PutBackPlayer
	; it must also beat the player's mon that's out now
	ld a, [wAIPredictTypes + 1]
	ld b, a
	ld a, 1 << MSIM_MODE_ENTRY_HIT_F
	ld [wMSimMode], a
	call MSim_TryCandidate
	sbc a ; $ff: it wins
	ld [wAIPredictTypes], a
	xor a
	ld [wMSimMode], a
	call MSim_End
	ld a, [wAIPredictTypes]
	and a
	ret z
	ld a, [wAIPredictTypes + 1]
	scf
	ret

.stay
	xor a
	ld [wMSimMode], a
	call .PutBackPlayer
	call MSim_End
	and a
	ret

.PutBackPlayer:
	xor a ; (no hits kept against the other mon)
	ld [wMSimHitsCached], a
	ld hl, wMSimSavedPlayerMon
	ld de, wBattleMonSpecies
	ld c, MSIM_SAVED_PLAYER_LENGTH
	call MSim_FromSaveBank
	ld de, wPlayerStats
	ld c, NUM_BATTLE_STATS * 2
	call MSim_FromSaveBank
	ld de, wPlayerSubStatus5
	ld c, 1
	call MSim_FromSaveBank
	ld de, wPlayerEncoreCount
	ld c, 1
	call MSim_FromSaveBank
	ld de, wPlayerToxicCount
	ld c, 1
	call MSim_FromSaveBank
	ld hl, wMSimSavedFieldCopy
	ld de, wMSimSavedField
	ld c, MSIM_SAVED_FIELD_LENGTH
	call MSim_CopyInSaveBank
	jmp MSim_RestoreField

MSim_LoadPlayerMon:
; c = a player party index: load that mon as the player's mon, as if it had
; just switched in (stat stages and battle substatus reset; as InitBattleMon,
; without the switch-out and popup effects).
	ld a, c
	ld hl, wPartyMon1Species
	call GetPartyLocation
	ld de, wBattleMonSpecies
	ld bc, MON_ID
	call CopyBytes
	ld bc, MON_UNOWN_FORM - MON_ID
	add hl, bc
	ld de, wBattleMonUnownForm
	ld bc, MON_POKERUS - MON_UNOWN_FORM
	call CopyBytes
	inc hl
	inc hl
	inc hl
	ld de, wBattleMonLevel
	ld bc, PARTYMON_STRUCT_LENGTH - MON_LEVEL
	call CopyBytes
	ld a, [wBattleMonSpecies]
	dec a
	ld hl, BaseData + BASE_TYPES
	ld bc, BASE_DATA_SIZE
	call AddNTimes
	ld de, wBattleMonType1
	ld bc, 2
	ld a, BANK(BaseData)
	call FarCopyBytes
	ld hl, wBattleMonAttack
	ld de, wPlayerStats
	ld bc, NUM_BATTLE_STATS * 2
	call CopyBytes
	ld hl, wPlayerStatLevels
	ld a, BASE_STAT_LEVEL
	ld c, MSIM_SAVED_LEVELS_LENGTH
.levels
	ld [hli], a
	dec c
	jr nz, .levels
	xor a
	ld hl, wPlayerSubStatus1
	ld c, 5
.substatus
	ld [hli], a
	dec c
	jr nz, .substatus
	ld [wPlayerEncoreCount], a
	ld [wPlayerToxicCount], a
	ld [wPlayerTauntCount], a
	; paralysis and burn change its stats, as in battle
	farjp ApplyStatusEffectOnPlayerStats

MSim_CopyInSaveBank:
; Copy c bytes from hl to de, both in the save bank.
	ldh a, [rSVBK]
	ld b, a
	di
	ld a, BANK(wMSimSavedStruct)
	ldh [rSVBK], a
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	ld a, b
	ldh [rSVBK], a
	ei
	ret
