EvolvePokemon:
	ld hl, wEvolvableFlags
	xor a
	ld [hl], a
	ld a, [wCurPartyMon]
	ld c, a
	ld b, SET_FLAG
	call EvoFlagAction
EvolveAfterBattle::
	xor a
	ld [wMonTriedToEvolve], a
	dec a
	ld [wCurPartyMon], a
	push hl
	push bc
	push de
	ld hl, wPartyCount

	push hl

EvolveAfterBattle_MasterLoop:
	ld hl, wCurPartyMon
	inc [hl]

	pop hl

	inc hl
	ld a, [hl]
	cp $ff
	jr z, EvolveAfterBattle_ReturnToMap

	ld [wEvolutionOldSpecies], a

	push hl
	ld a, [wCurPartyMon]
	ld c, a
	ld hl, wEvolvableFlags
	ld b, CHECK_FLAG
	call EvoFlagAction
	ld a, c
	and a
	jr z, EvolveAfterBattle_MasterLoop

	call CheckHowToEvolve
	jr z, EvolveAfterBattle_MasterLoop
	call TryToEvolve
	call c, CancelEvolution
	jr EvolveAfterBattle_MasterLoop

EvolveAfterBattle_ReturnToMap:
	pop de
	pop bc
	pop hl
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wBattleMode]
	and a
	ret nz
	ld a, [wMonTriedToEvolve]
	and a
	jmp nz, RestartMapMusic
	ret

CheckHowToEvolve:
; wCurPartyMon / wEvolutionOldSpecies identify the mon. Return z if it
; cannot evolve; otherwise hl points to its evolution's target species.
	ld a, [wEvolutionOldSpecies]
	assert BANK(GetEvosAttacksPointer) == BANK(@)
	call GetEvosAttacksPointer

	push hl
	xor a
	ld [wMonType], a
	farcall CopyMonToTempMon
	pop hl

.loop
	call GetEvosAttacksByteInc
	and a
	ret z

	ld b, a

	cp EVOLVE_TRADE
	jr z, .trade

	ld a, [wLinkMode]
	and a
	jmp nz, .dont_evolve_2

	ld a, b
	cp EVOLVE_ITEM
	jmp z, .item

	ld a, [wForceEvolution]
	and a
	jmp nz, .dont_evolve_2

	ld a, b
	cp EVOLVE_LEVEL
	jmp z, .level

	cp EVOLVE_HAPPINESS
	jr z, .happiness

; EVOLVE_STAT
	call GetEvosAttacksByte
	ld c, a
	ld a, [wTempMonLevel]
	cp c
	jmp c, .dont_evolve_1

	call IsMonHoldingEverstone
	jmp z, .dont_evolve_1

	push hl
	ld de, wTempMonAttack
	ld hl, wTempMonDefense
	ld c, 2
	call CompareBytes
	ld a, ATK_EQ_DEF
	jr z, .got_tyrogue_evo
	ld a, ATK_LT_DEF
	jr c, .got_tyrogue_evo
	ld a, ATK_GT_DEF
.got_tyrogue_evo
	pop hl

	inc hl
	ld c, a
	call GetEvosAttacksByte
	cp c
	jr nz, .dont_evolve_2

	inc hl
	jr .proceed

.happiness
	ld a, [wTempMonHappiness]
	cp HAPPINESS_TO_EVOLVE
	jr c, .dont_evolve_2

	call IsMonHoldingEverstone
	jr z, .dont_evolve_2

	call GetEvosAttacksByteInc
	cp TR_ANYTIME
	jr z, .proceed
	cp TR_MORNDAY
	jr z, .happiness_daylight

; TR_EVENITE
	ld a, [wTimeOfDay]
	cp NITE_F
	jr nz, .dont_evolve_3 ; MORN_F or DAY_F < NITE_F
	jr .proceed

.happiness_daylight
	ld a, [wTimeOfDay]
	cp NITE_F
	jr z, .dont_evolve_3 ; NITE_F or EVE_F >= NITE_F
	jr .proceed

.trade
	ld a, [wLinkMode]
	and a
	jr z, .dont_evolve_2

	call IsMonHoldingEverstone
	jr z, .dont_evolve_2

	call GetEvosAttacksByteInc
	ld b, a
	inc a
	jr z, .proceed

	ld a, [wTempMonItem]
	cp b
	jr nz, .dont_evolve_3

	xor a
	ld [wTempMonItem], a
	jr .proceed

.item
	call GetEvosAttacksByteInc
	ld b, a
	ld a, [wCurItem]
	cp b
	jr nz, .dont_evolve_3

	ld a, [wForceEvolution]
	and a
	jr z, .dont_evolve_3
	ld a, [wLinkMode]
	and a
	jr nz, .dont_evolve_3
	jr .proceed

.level
	call GetEvosAttacksByteInc
	ld b, a
	ld a, [wTempMonLevel]
	cp b
	jr c, .dont_evolve_3
	call IsMonHoldingEverstone
	jr z, .dont_evolve_3

.proceed
	or 1 ; nz: hl points to the 16-bit target species
	ret

.dont_evolve_1
	inc hl
.dont_evolve_2
	inc hl
.dont_evolve_3
	inc hl ; the species is 2 bytes
	inc hl
	jmp .loop

GetEvosAttacksByteInc:
; a = the byte at hl in bank [hEvosAttacksBank], and hl++; preserves bc, de
	call GetEvosAttacksByte
	inc hl
	ret

GetEvosAttacksByte:
; a = the byte at hl in bank [hEvosAttacksBank]; preserves bc, de, hl
	ldh a, [hEvosAttacksBank]
	jmp GetFarByte

TryToEvolve:
; CheckHowToEvolve prepared wTempMon and hl. Return carry if cancelled.
	ld a, [wTempMonLevel]
	ld [wCurPartyLevel], a
	ld a, $1
	ld [wMonTriedToEvolve], a

	push hl

	ldh a, [hEvosAttacksBank]
	call GetFarSpeciesID
	ld [wEvolutionNewSpecies], a
	ld a, [wCurPartyMon]
	ld hl, wPartyMonNicknames
	call GetNickname
	call CopyName1
	ld hl, EvolvingText
	call PrintText

	ld c, 50
	call DelayFrames

	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	lb bc, 12, 20
	call ClearBox

	ld a, $1
	ldh [hBGMapMode], a
	call ClearSprites

	farcall EvolutionAnimation

	push af
	call ClearSprites
	pop af
	jr nc, .evolved
	pop hl ; the evolution target pointer
	scf
	ret

.evolved

	ld hl, CongratulationsYourPokemonText
	call PrintText

	pop hl

	ldh a, [hEvosAttacksBank]
	call GetFarSpeciesID
	ld [wCurSpecies], a
	ld [wTempMonSpecies], a
	ld [wEvolutionNewSpecies], a
	ld [wNamedObjectIndex], a
	call GetPokemonName

	push hl
	ld hl, EvolvedIntoText
	call PrintTextboxText

	ld e, MUSIC_NONE
	call PlayMusic
	ld de, SFX_CAUGHT_MON
	call PlaySFX
	call WaitSFX

	ld c, 40
	call DelayFrames

	call ClearScreen ; also clears the spotlight's attributes
	ld a, 2 ; BG Map 0 attributes
	call WaitBGMapInMode
	call UpdateSpeciesNameIfNotNicknamed
	call GetBaseData

	ld hl, wTempMonExp + 2
	ld de, wTempMonMaxHP
	ld b, TRUE
	farcall CalcMonStats

	ld a, [wCurPartyMon]
	ld hl, wPartyMons
	ld bc, PARTYMON_STRUCT_LENGTH
	rst AddNTimes
	ld e, l
	ld d, h
	ld bc, MON_MAXHP
	add hl, bc
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld hl, wTempMonMaxHP + 1
	ld a, [hld]
	sub c
	ld c, a
	ld a, [hl]
	sbc b
	ld b, a
	ld hl, wTempMonHP + 1
	ld a, [hl]
	add c
	ld [hld], a
	ld a, [hl]
	adc b
	ld [hl], a

	ld hl, wTempMonSpecies
	ld bc, PARTYMON_STRUCT_LENGTH
	rst CopyBytes

	ld a, [wCurSpecies]
	ld [wTempSpecies], a
	xor a
	ld [wMonType], a
	call LearnEvolutionMove
	call LearnLevelMoves

	ld a, [wTempSpecies]
	call SetSeenAndCaughtMon

	ld a, [wTempSpecies]
	call IsUnown
	jr nz, .skip_unown

	ld hl, wTempMonDVs
	farcall GetUnownLetter
	farcall UpdateUnownDex

.skip_unown
	pop hl
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [wEvolutionNewSpecies]
	ld [hl], a
	and a
	ret

LearnEvolutionMove:
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	ld de, EvolutionMoves
	ld bc, 2
	call GetSpeciesTableEntry
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ret z ; NO_MOVE
	call GetMoveIDFromIndex

	push hl
	ld d, a
	ld hl, wPartyMon1Moves
	ld a, [wCurPartyMon]
	ld bc, PARTYMON_STRUCT_LENGTH
	rst AddNTimes

	ld b, NUM_MOVES
.check_move
	ld a, [hli]
	cp d
	jr z, .has_move
	dec b
	jr nz, .check_move

	ld a, d
	ld [wPutativeTMHMMove], a
	ld [wNamedObjectIndex], a
	call GetMoveName
	call CopyName1
	farcall LearnMove
	ld a, [wCurPartySpecies]
	ld [wTempSpecies], a

.has_move
	pop hl
	ret

UpdateSpeciesNameIfNotNicknamed:
	ld a, [wCurSpecies]
	push af
	ld a, [wBaseDexNo]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	pop af
	ld [wCurSpecies], a
	ld hl, wStringBuffer1
	ld de, wStringBuffer2
.loop
	ld a, [de]
	inc de
	cp [hl]
	inc hl
	ret nz
	cp "@"
	jr nz, .loop

	ld a, [wCurPartyMon]
	ld bc, MON_NAME_LENGTH
	ld hl, wPartyMonNicknames
	rst AddNTimes
	push hl
	ld a, [wCurSpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	ld hl, wStringBuffer1
	pop de
	ld bc, MON_NAME_LENGTH
	jmp _CopyBytes

CancelEvolution:
	ld hl, StoppedEvolvingText
	call PrintText
	jmp ClearTilemap

IsMonHoldingEverstone:
	push hl
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Item
	ld bc, PARTYMON_STRUCT_LENGTH
	rst AddNTimes
	ld a, [hl]
	cp EVERSTONE
	pop hl
	ret

CongratulationsYourPokemonText:
	text_far _CongratulationsYourPokemonText
	text_end

EvolvedIntoText:
	text_far _EvolvedIntoText
	text_end

StoppedEvolvingText:
	text_far _StoppedEvolvingText
	text_end

EvolvingText:
	text_far _EvolvingText
	text_end

LearnLevelMoves::
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	call GetEvosAttacksPointer
	call SkipEvolutions

.find_move
	call GetEvosAttacksByteInc
	and a
	jr z, .done

	ld b, a
	ld a, [wCurPartyLevel]
	cp b
	jr z, .level_match
	inc hl ; the move is 2 bytes
	inc hl
	jr .find_move

.level_match
	call GetEvosAttacksByteInc
	ld c, a
	call GetEvosAttacksByteInc

	push hl
	ld h, a
	ld l, c
	call GetMoveIDFromIndex
	ld d, a
	ld hl, wPartyMon1Moves
	ld a, [wCurPartyMon]
	ld bc, PARTYMON_STRUCT_LENGTH
	rst AddNTimes

	ld b, NUM_MOVES
.check_move
	ld a, [hli]
	cp d
	jr z, .has_move
	dec b
	jr nz, .check_move
	jr .learn
.has_move

	pop hl
	jr .find_move

.learn
	ld a, d
	ld [wPutativeTMHMMove], a
	ld [wNamedObjectIndex], a
	call GetMoveName
	call CopyName1
	farcall LearnMove
	pop hl
	jr .find_move

.done
	ld a, [wCurPartySpecies]
	ld [wTempSpecies], a
	ret

FillMoves::
; Fill in moves at de for wCurPartySpecies at wCurPartyLevel

	push hl
	push de
	push bc
	ld a, [wCurPartySpecies]
	call GetEvosAttacksPointer
	call SkipEvolutions
	jr .GetLevel

.NextMove:
	pop de
.GetMove:
	inc hl ; the move is 2 bytes
	inc hl
.GetLevel:
	call GetEvosAttacksByteInc
	and a
	jr z, .done
	ld b, a
	ld a, [wCurPartyLevel]
	cp b
	jr c, .done
	ld a, [wSkipMovesBeforeLevelUp]
	and a
	jr z, .CheckMove
	ld a, [wPrevPartyLevel]
	cp b
	jr nc, .GetMove

.CheckMove:
	push de
	ldh a, [hEvosAttacksBank]
	call GetFarMoveID
	ld b, a
	ld c, NUM_MOVES
.CheckRepeat:
	ld a, [de]
	inc de
	cp b
	jr z, .NextMove
	dec c
	jr nz, .CheckRepeat
	pop de
	push de
	ld c, NUM_MOVES
.CheckSlot:
	ld a, [de]
	and a
	jr z, .LearnMove
	inc de
	dec c
	jr nz, .CheckSlot
	pop de
	push de
	push hl
	ld h, d
	ld l, e
	call ShiftMoves
	ld a, [wEvolutionOldSpecies]
	and a
	jr z, .ShiftedMove
	push de
	ld bc, wPartyMon1PP - (wPartyMon1Moves + NUM_MOVES - 1)
	add hl, bc
	ld d, h
	ld e, l
	call ShiftMoves
	pop de

.ShiftedMove:
	pop hl

.LearnMove:
	ldh a, [hEvosAttacksBank]
	call GetFarMoveID
	ld [de], a
	ld a, [wEvolutionOldSpecies]
	and a
	jr z, .NextMove
	push hl
	ldh a, [hEvosAttacksBank]
	call GetFarMoveID
	ld hl, MON_PP - MON_MOVES
	add hl, de
	push hl
	assert BANK(MoveData_GetPP) == BANK(@)
	call MoveData_GetPP
	pop hl
	ld [hl], a
	pop hl
	jr .NextMove

.done
	jmp PopBCDEHL

ShiftMoves:
	ld c, NUM_MOVES - 1
.loop
	inc de
	ld a, [de]
	ld [hli], a
	dec c
	jr nz, .loop
	ret

EvoFlagAction:
	push de
	ld d, $0
	farcall SmallFarFlagAction
	pop de
	ret

GetPreEvolution:
; Find the first mon to evolve into wCurPartySpecies.

; Return carry and the new species in wCurPartySpecies
; if a pre-evolution is found.

; Walks EvosAttacksPointers by 16-bit index and compares indexes, so it
; allocates an ID only for the pre-evolution it finds.
	ld a, [wCurPartySpecies]
	call GetPokemonIndexFromID
	ld d, h
	ld e, l ; de = index to find
	assert BANK(EvosAttacksPointers) == BANK(@)
	ld bc, EvosAttacksPointers
.loop ; For each Pokemon...
	ld a, [bc] ; dba: bank, then address
	inc bc
	ldh [hEvosAttacksBank], a
	ld a, [bc]
	inc bc
	ld l, a
	ld a, [bc]
	inc bc
	ld h, a
.loop2 ; For each evolution...
	call GetEvosAttacksByteInc
	and a
	jr z, .no_evolve ; If we jump, this Pokemon does not evolve into wCurPartySpecies.
	cp EVOLVE_STAT ; This evolution type has the extra parameter of stat comparison.
	jr nz, .not_tyrogue
	inc hl

.not_tyrogue
	inc hl
	call GetEvosAttacksByteInc ; the species is 2 bytes
	cp e
	jr nz, .skip_high
	call GetEvosAttacksByteInc
	cp d
	jr nz, .loop2
	; bc is past the entry, so (bc - EvosAttacksPointers) / 3 is the index
	ld hl, -EvosAttacksPointers
	add hl, bc
	ld bc, -3
	ld de, 0
.divide
	inc de
	add hl, bc
	ld a, h
	or l
	jr nz, .divide
	ld h, d
	ld l, e
	call GetPokemonIDFromIndex
	ld [wCurPartySpecies], a
	scf
	ret

.skip_high
	inc hl
	jr .loop2

.no_evolve
	ld a, c
	cp LOW(EvosAttacksPointers + 3 * NUM_POKEMON)
	jr nz, .loop
	ld a, b
	cp HIGH(EvosAttacksPointers + 3 * NUM_POKEMON)
	jr nz, .loop
	and a
	ret
