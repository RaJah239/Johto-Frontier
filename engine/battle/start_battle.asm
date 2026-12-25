ShowLinkBattleParticipants:
; If we're not in a communications room,
; we don't need to be here.
	ld a, [wLinkMode]
	and a
	ret z

	call _ShowLinkBattleParticipants
	ld c, 150
	call DelayFrames
	call ClearTilemap
	jmp ClearSprites

SetBattleTint:
; wBattleTint = BATTLE_TINT_NIGHT in caves, and outside at night, otherwise
; BATTLE_TINT_DAY (indoors and in dungeons always). Weather tints override it
; while the weather lasts. The Battle Tint option turns all of it off.
; wBattleWeather shares its RAM with other screens, so clear it before it
; is read for the palettes (ClearBattleRAM clears it again).
	xor a
	ld [wBattleWeather], a
	ld [wBattleTint], a ; BATTLE_TINT_NONE
	ld [wBattleMoveBoxPal], a
	ld a, [wOptions5]
	bit NO_BATTLE_TINT, a
	ret nz
	ld a, BATTLE_TINT_DAY
	ld [wBattleTint], a
	call GetMapEnvironment
	cp CAVE
	jr z, .night
	cp INDOOR
	ret z
	cp DUNGEON
	ret z
	ld a, [wTimeOfDay]
	cp NITE_F
	ret nz
.night
	ld a, BATTLE_TINT_NIGHT
	ld [wBattleTint], a
	ret

FindFirstAliveMonAndStartBattle:
	call SetBattleTint
	xor a
	ldh [hMapAnims], a
	call DelayFrame
	predef DoBattleTransition
	call ClearSprites
	hlcoord 0, 0
	ld a, " "
	ld bc, wTilemapEnd - wTilemap
	call ByteFill
	xor a
	ldh [hBGMapMode], a
	ldh [hWY], a
	ldh [rWY], a
	ldh [hMapAnims], a
	ret

PlayBattleMusic:
	push hl
	push de
	push bc

	farcall SaveMusic
	xor a
	ld [wMusicFade], a
	ld e, MUSIC_NONE
	call PlayMusic
	call DelayFrame
	call MaxVolume

	; A track saved from the Music Player overrides the battle theme.
	ld a, [wPersistentBattleMusicOverride + 1]
	ld d, a
	ld a, [wPersistentBattleMusicOverride]
	ld e, a
	or d
	jr nz, .done

; Tower and Factory battles use their facility themes,
; regardless of the sampled trainer class
	ld a, [wInBattleTowerBattle]
	bit 0, a
	jr z, .standard_music
	ld a, [wBattleFactoryMode]
	and a
	ld e, MUSIC_TETRIS
	jr nz, .done
	ld e, MUSIC_GYM_LEADER_BATTLE_PRISM
	jr .done

.standard_music
	; Are we fighting a trainer?
	ld a, [wOtherTrainerClass]
	and a
	jr nz, .trainermusic

	call .legendary
	jr c, .done

	ld e, MUSIC_JOHTO_WILD_BATTLE
	ld a, [wTimeOfDay]
	cp NITE_F
	jr c, .done ; not NITE_F or EVE_F
	ld e, MUSIC_KANTO_WILD_BATTLE
	jr .done

.trainermusic
	ld a, [wOtherTrainerClass]
	cp RIVAL2
	jr nz, .othertrainer
	ld a, [wOtherTrainerID]
	cp RIVAL2_2_CHIKORITA ; Rival in Indigo Plateau
	jr c, .othertrainer
	ld e, MUSIC_CHAMPION_BATTLE ; (whichever starter he took)
	jr .done

.othertrainer
	ld a, [wOtherTrainerClass]
	ld hl, BattleMusic_Trainers
	call .loadfromarray
	jr c, .done

	ld e, MUSIC_KANTO_GYM_LEADER_BATTLE
	farcall IsKantoGymLeader
	jr c, .done

	ld e, MUSIC_JOHTO_GYM_LEADER_BATTLE
	farcall IsGymLeader
	jr c, .done

	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	cp LANDMARK_BATTLE_PLAZA
	ld e, MUSIC_GYM_LEADER_BATTLE_PRISM
	jr z, .done


	ld a, [wLinkMode]
	and a
	ld e, MUSIC_JOHTO_TRAINER_BATTLE
	jr nz, .done
	ld e, MUSIC_JOHTO_TRAINER_BATTLE

.done
	call PlayMusic
	jmp PopBCDEHL

.legendary
; carry and e = the music if wTempEnemyMonSpecies is in BattleMusic_Legendaries
	ld hl, BattleMusic_Legendaries
.legendary_loop
	ld a, [hli]
	and [hl]
	inc a
	ret z ; nc: end of list
	dec hl
	ld a, [wTempEnemyMonSpecies]
	call IsSpeciesAtHL
	inc hl
	inc hl
	jr z, .legendary_found
	inc hl
	jr .legendary_loop

.legendary_found
	ld e, [hl]
	scf
	ret

.loadfromarray
	ld de, 2
	call IsInArray
	ret nc
	inc hl
	ld e, [hl]
	ld d, 0
	ret

INCLUDE "data/battle/music.asm"

InitBattleTypeTrickRoom:
; A Trick Room battle (Battle Tower) has it up from start to end.
	ld a, [wBattleType]
	sub BATTLETYPE_TRICK_ROOM
	jr nz, .none
	ld a, TRICK_ROOM_PERMANENT
	jr .set
.none
	xor a
.set
	ld [wTrickRoomCount], a
	ret

InitLentItems:
; No items lent yet (ReturnLentItems), except in a trainer battle (not linked):
; it lends every party slot, so all held items come back after it, used up,
; knocked off, stolen or swapped.
	ldh a, [rSVBK]
	push af
	ld b, 0
	ld a, [wLinkMode]
	and a
	jr nz, .got_slots
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .got_slots
	ld hl, wPartyMon1Item
	ld de, wPartyItemsBefore
	ld c, PARTY_LENGTH
.copy
	ld a, BANK(wPartyMon1Item)
	ldh [rSVBK], a
	ld b, [hl]
	ld a, BANK(wPartyItemsBefore)
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	inc de
	ld a, c
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	ld c, a
	dec c
	jr nz, .copy
	ld b, (1 << PARTY_LENGTH) - 1
.got_slots
	ld a, BANK(wPartyItemsLent)
	ldh [rSVBK], a
	ld a, b
	ld [wPartyItemsLent], a
	pop af
	ldh [rSVBK], a
	ret

ClearBattleRAM:
	xor a
	ld [wBattlePlayerAction], a
	ld [wBattleResult], a
	ld [wBattleLastEnemyMove], a

	ld hl, wPartyMenuCursor
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a

	ld [wMenuScrollPosition], a
	ld [wCriticalHit], a
	ld [wBattleMonSpecies], a
	ld [wBattleParticipantsNotFainted], a
	ld [wCurBattleMon], a
	ld [wForcedSwitch], a
	ld [wTimeOfDayPal], a
	ld [wPlayerTurnsTaken], a
	ld [wEnemyTurnsTaken], a
	ld [wBattleTurnCount], a
	ld [wBattleTurnCount + 1], a
	ld [wBattleTurnCountOver9999], a
	ld [wRegeneratorShown], a
	ld [wEvolvableFlags], a

	call InitLentItems
	xor a

	ld hl, wPlayerHPPal
	ld [hli], a
	ld [hl], a

	ld hl, wBattleMonDVs
	ld [hli], a
	ld [hl], a

	ld hl, wEnemyMonDVs
	ld [hli], a
	ld [hl], a

; Clear the entire BattleMons area
	ld hl, wBattle
	ld bc, wBattleEnd - wBattle
	xor a
	call ByteFill
	call InitBattleTypeTrickRoom

	callfar ResetEnemyStatLevels

	call ClearWindowData

	ld hl, hBGMapAddress
	xor a ; LOW(vBGMap0)
	ld [hli], a
	ld [hl], HIGH(vBGMap0)
	ret
