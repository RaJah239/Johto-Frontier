EvolvePokemon:
	ld hl, wEvolvableFlags
	xor a
	ld [hl], a
	ld a, [wCurPartyMon]
	ld c, a
	ld b, SET_FLAG
	call EvoFlagAction
EvolveAfterBattle:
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
IF DEF(DYNAMIC_SPECIES)
	newfarcall DynGetEvosAttacks
ELSE
	dec a
	ld b, 0
	ld c, a
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
ENDC

	push hl
	xor a
	ld [wMonType], a
	predef CopyMonToTempMon
	pop hl

.loop
	ld a, [hli]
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
	jr z, .item

	ld a, [wForceEvolution]
	and a
	jmp nz, .dont_evolve_2

	ld a, b
	cp EVOLVE_LEVEL
	jmp z, .level

	cp EVOLVE_HAPPINESS
	jr z, .happiness

; EVOLVE_STAT
	ld a, [wTempMonLevel]
	cp [hl]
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
	cp [hl]
	jr nz, .dont_evolve_2

	inc hl
	jr .proceed

.happiness
	ld a, [wTempMonHappiness]
	cp HAPPINESS_TO_EVOLVE
	jr c, .dont_evolve_2

	call IsMonHoldingEverstone
	jr z, .dont_evolve_2

	ld a, [hli]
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

	ld a, [hli]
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
	ld a, [hli]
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
	ld a, [hli]
	ld b, a
	ld a, [wTempMonLevel]
	cp b
	jr c, .dont_evolve_3
	call IsMonHoldingEverstone
	jr z, .dont_evolve_3

.proceed
	ldh a, [hROMBank]
IF DEF(DYNAMIC_SPECIES)
	; Any installed target word evolves; A = low | high byte, never zero.
	newfarcall GetFarSpeciesInstalled
	jr c, .invalid_target
	ld a, [hli]
	or [hl]
	dec hl
	ret
ELSE
	call GetFarSpeciesID
	jr c, .invalid_target
	cp NUM_POKEMON + 1
	jr nc, .invalid_target
	and a
	ret
ENDC
.invalid_target
	xor a
	ret

.dont_evolve_1
	inc hl
.dont_evolve_2
	inc hl
.dont_evolve_3
	inc hl
	inc hl
	jmp .loop

TryToEvolve:
; CheckHowToEvolve prepared wTempMon and hl. Return carry if cancelled.
	push hl

IF DEF(DYNAMIC_SPECIES)
	ld b, SPECIES_OWNER_FIELD
	ldh a, [hROMBank]
	newfarcall GetFarSpeciesLive
	jr c, .invalid_evolution_target
	jr .valid_target
.invalid_evolution_target
	pop hl
	scf
	ret
.valid_target
ELSE
	ldh a, [hROMBank]
	call GetFarSpeciesID
	jr c, .invalid_evolution_target
	and a
	jr z, .invalid_evolution_target
	cp NUM_POKEMON + 1
	jr c, .valid_target
.invalid_evolution_target
	pop hl
	scf
	ret
.valid_target
ENDC
	ld [wEvolutionNewSpecies], a
	ld a, [wTempMonLevel]
	ld [wCurPartyLevel], a
	ld a, $1
	ld [wMonTriedToEvolve], a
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

	; The animation used this validated, rooted target. Never reacquire or
	; reread the source after the animation has committed to that identity.
	ld a, [wEvolutionNewSpecies]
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

	call ClearTilemap
	call UpdateSpeciesNameIfNotNicknamed
	call GetBaseData

	ld hl, wTempMonExp + 2
	ld de, wTempMonMaxHP
	ld b, TRUE
	predef CalcMonStats

	ld a, [wCurPartyMon]
	ld hl, wPartyMons
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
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
	call CopyBytes

	ld a, [wCurSpecies]
	ld [wTempSpecies], a
	xor a
	ld [wMonType], a
	call LearnEvolutionMove
	call LearnLevelMoves

	ld a, [wTempSpecies]
	dec a
	call SetSeenAndCaughtMon

	ld a, [wTempSpecies]
	cp_species UNOWN
	jr nz, .skip_unown

	ld hl, wTempMonDVs
	predef GetUnownLetter
	callfar UpdateUnownDex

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
IF DEF(DYNAMIC_MOVES)
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
IF DEF(DYNAMIC_SPECIES)
	live_to_static ; EvolutionMoves has one row per static species, never per handle
	ret c
ENDC
	dec a
	ld c, a
	ld b, 0
	ld hl, EvolutionMoves
	add hl, bc
	add hl, bc
	push hl ; the move word
	ld a, [hli]
	ld h, [hl]
	ld l, a
	newfarcall GetMoveWordInstalled
	pop de ; the move word
	ret c ; absent or not installed: nothing is taught
	push de
	ld hl, wPartyMon1Moves
	ld a, [wCurPartyMon]
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld b, NUM_MOVES
.check_move
	ld a, [hli]
	push hl
	ld h, d
	ld l, e
	live_eq_word
	pop hl
	jr z, .has_move
	dec b
	jr nz, .check_move
	ld h, d
	ld l, e
	ld a, [hli]
	ld h, [hl]
	ld l, a
	word_to_live_move
	jr c, .has_move ; no handle: nothing is published
	ld [wPutativeTMHMMove], a
	ld [wNamedObjectIndex], a
	call GetMoveName
	call CopyName1
	predef LearnMove
	ld a, [wCurPartySpecies]
	ld [wTempSpecies], a
.has_move
	pop hl
	ret

ELSE
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
IF DEF(DYNAMIC_SPECIES)
	live_to_static ; EvolutionMoves has one row per static species, never per handle
	ret c
ENDC
	dec a
	ld c, a
	ld b, 0
	ld hl, EvolutionMoves
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld d, a ; low byte of the move word
	ld a, [hld]
	and a
	ret nz ; an extended word is never taught: refused at the static boundary
	ld a, d
	and a
	ret z
	cp NUM_ATTACKS + 1
	ret nc

	push hl
	ld hl, wPartyMon1Moves
	ld a, [wCurPartyMon]
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes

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
	call GetStaticMoveName
	call CopyName1
	predef LearnMove
	ld a, [wCurPartySpecies]
	ld [wTempSpecies], a

.has_move
	pop hl
	ret

ENDC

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
	call AddNTimes
	push hl
	ld a, [wCurSpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	ld hl, wStringBuffer1
	pop de
	ld bc, MON_NAME_LENGTH
	jmp CopyBytes

CancelEvolution:
	ld hl, StoppedEvolvingText
	call PrintText
	jmp ClearTilemap

IsMonHoldingEverstone:
	push hl
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Item
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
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

LearnLevelMoves:
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
IF DEF(DYNAMIC_SPECIES)
	newfarcall DynGetEvosAttacks
ELSE
	dec a
	ld b, 0
	ld c, a
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
ENDC

.skip_evos
	ld a, BANK("Evolutions and Attacks")
	newfarcall SkipSpeciesEvolutions

.find_move
	ld a, [hli]
	and a
	jr z, .done

	ld b, a
	ld a, [hli]
	ld d, a ; low byte of the move word
	ld a, [hli]
	ld c, a ; high byte of the move word
	ld a, [wCurPartyLevel]
	cp b
	jr nz, .find_move
IF DEF(DYNAMIC_MOVES)
	; hl is past the word. Refuse an uninstalled word; skip a known move; else
	; acquire a handle for the word and learn it.
	push hl
	dec hl
	dec hl
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	newfarcall GetMoveWordInstalled
	pop hl ; the word
	jr c, .has_move
	ld d, h
	ld e, l
	ld hl, wPartyMon1Moves
	ld a, [wCurPartyMon]
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld b, NUM_MOVES
.check_move
	ld a, [hli]
	push hl
	ld h, d
	ld l, e
	live_eq_word
	pop hl
	jr z, .has_move
	dec b
	jr nz, .check_move
	ld h, d
	ld l, e
	ld a, [hli]
	ld h, [hl]
	ld l, a
	word_to_live_move
	jr c, .has_move
	ld [wPutativeTMHMMove], a
	ld [wNamedObjectIndex], a
	call GetMoveName
	call CopyName1
	predef LearnMove
.has_move
	pop hl
	jr .find_move
ELSE
	; Static live boundary: a word above NUM_ATTACKS has no one-byte form, so
	; it is refused (skipped) rather than truncated.
	ld a, c
	and a
	jr nz, .find_move
	ld a, d
	cp NUM_ATTACKS + 1
	jr nc, .find_move

	push hl
	ld d, a
	ld hl, wPartyMon1Moves
	ld a, [wCurPartyMon]
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes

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
	call GetStaticMoveName
	call CopyName1
	predef LearnMove
	pop hl
	jr .find_move

ENDC

.done
	ld a, [wCurPartySpecies]
	ld [wTempSpecies], a
	ret

FillMoves:
; Fill in moves at de for wCurPartySpecies at wCurPartyLevel

	push hl
	push de
	push bc
IF DEF(DYNAMIC_SPECIES)
	ld a, [wCurPartySpecies]
	newfarcall DynGetEvosAttacks
ELSE
	ld hl, EvosAttacksPointers
	ld b, 0
	ld a, [wCurPartySpecies]
	dec a
	add a
	rl b
	ld c, a
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
ENDC
.GoToAttacks:
	ld a, BANK("Evolutions and Attacks")
	newfarcall SkipSpeciesEvolutions
	jr .GetLevel

.NextMove:
	pop de
.GetMove:
	inc hl ; the entry's move word is two bytes
	inc hl
.GetLevel:
	ld a, [hli]
	and a
	jr_mv z, .done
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
IF DEF(DYNAMIC_MOVES)
	; Any installed word is learnable; an uninstalled one is skipped.
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	newfarcall GetMoveWordInstalled
	pop hl
	jr c, .GetMove
	push de
	ld c, NUM_MOVES
.CheckRepeat:
	ld a, [de]
	inc de
	live_eq_word
	jr z, .NextMove
ELSE
	; Static live boundary: refuse (skip) a word that is not a static ID.
	inc hl
	ld a, [hld]
	and a
	jr nz, .GetMove
	ld a, [hl]
	cp NUM_ATTACKS + 1
	jr nc, .GetMove
	push de
	ld c, NUM_MOVES
.CheckRepeat:
	ld a, [de]
	inc de
	cp [hl]
	jr z, .NextMove
ENDC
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
IF DEF(DYNAMIC_MOVES)
	; Acquire a handle for the word; the slot roots it the moment it is stored.
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push de
	word_to_live_move
	pop de
	pop hl
	jr nc, .acquired
	xor a
.acquired
	ld [de], a
	ld a, [wEvolutionOldSpecies]
	and a
	jr z, .NextMove
	push hl
	ld a, [de]
	ld hl, MON_PP - MON_MOVES
	add hl, de
	push hl
	dec a
	move_field MOVE_PP
	pop hl
	ld [hl], a
	pop hl
	jr_mv .NextMove
ELSE
	ld a, [hl]
	ld [de], a
	ld a, [wEvolutionOldSpecies]
	and a
	jr z, .NextMove
	push hl
	ld a, [hl]
	ld hl, MON_PP - MON_MOVES
	add hl, de
	push hl
	dec a
	move_field MOVE_PP
	pop hl
	ld [hl], a
	pop hl
	jr .NextMove
ENDC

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
	predef SmallFarFlagAction
	pop de
	ret

GetPreEvolution:
; Find the first mon to evolve into wCurPartySpecies.

; Return carry and the new species in wCurPartySpecies
; if a pre-evolution is found.

IF DEF(DYNAMIC_SPECIES)
; Scan every installed stable word (static or extended) and compare complete
; target words; the stack keeps the target word, DE the candidate word.
	ld a, [wCurPartySpecies]
	newfarcall SpeciesLiveWord
	jr nc, .resolved
	and a
	ret
.resolved
	push bc
	ld de, 0
.loop
	inc de
	ld a, e
	cp LOW(SPECIES_WORD_SCAN_MAX + 1)
	ld a, d
	sbc HIGH(SPECIES_WORD_SCAN_MAX + 1)
	jr nc, .not_found
	ld b, d
	ld c, e
	newfarcall GetSpeciesEvosAttacksPointer
	jr c, .loop ; a hole between installed words
.loop2 ; For each evolution...
	ld a, [hli]
	and a
	jr z, .loop
	cp EVOLVE_STAT
	jr nz, .not_tyrogue
	inc hl ; stat comparison
.not_tyrogue
	inc hl ; method parameter
	push hl
	ld hl, sp + 2 ; the target word below the saved cursor
	ld a, [hli]
	ld c, a
	ld b, [hl]
	pop hl
	ld a, [hli]
	cp c
	jr nz, .next_target
	ld a, [hli]
	cp b
	jr nz, .loop2
	pop bc
	push de
	pop hl
	ld b, SPECIES_OWNER_FIELD
	newfarcall DynAcquireWord
	jr c, .acquire_failed
	ld [wCurPartySpecies], a
	scf
	ret
.next_target
	inc hl ; skip the target's high byte
	jr .loop2
.acquire_failed
	and a
	ret
.not_found
	pop bc
	and a
	ret
ELSE
	ld c, 0
.loop ; For each Pokemon...
	ld hl, EvosAttacksPointers
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
.loop2 ; For each evolution...
	ld a, [hli]
	and a
	jr z, .no_evolve ; If we jump, this Pokemon does not evolve into wCurPartySpecies.
	cp EVOLVE_STAT ; This evolution type has the extra parameter of stat comparison.
	jr nz, .not_tyrogue
	inc hl ; stat comparison
.not_tyrogue
	inc hl ; method parameter
	read_species ; HL advances past the complete target
	jr c, .loop2
	ld b, a
	ld a, [wCurPartySpecies]
	cp b
	ld b, 0
	jr z, .found_preevo
	jr .loop2

.no_evolve
	inc c
	ld a, c
	cp NUM_POKEMON
	jr c, .loop
	and a
	ret

.found_preevo
	inc c
	ld a, c
	ld [wCurPartySpecies], a
	scf
	ret
ENDC
