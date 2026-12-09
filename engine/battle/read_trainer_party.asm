GetNextTrainerDataByte:
	ld a, [wTrainerGroupBank]
	call GetFarByte
	inc hl
	ret

; A=type flags, HL=level; skip a complete word-species mon, preserving BC/DE.
SkipTrainerMon::
	push bc
	ld b, a
	ld c, 3 ; level byte + global species word
	bit TRAINERTYPE_NICKNAME_F, b
	jr z, .fields
	inc hl
	inc hl
	inc hl
.name
	call GetNextTrainerDataByte
	cp "@"
	jr nz, .name
	ld c, 0
.fields
	bit TRAINERTYPE_DVS_F, b
	jr z, .evs
	inc c
	inc c
.evs
	bit TRAINERTYPE_EVS_F, b
	jr z, .item
	ld a, c
	add NUM_STATS
	ld c, a
.item
	bit TRAINERTYPE_ITEM_F, b
	jr z, .moves
	inc c
.moves
	bit TRAINERTYPE_MOVES_F, b
	jr z, .advance
	ld a, c
	add 2 * NUM_MOVES ; move words
	ld c, a
.advance
	ld b, 0
	add hl, bc
	pop bc
	ret

; HL=trainer name; returns next trainer, with BC/DE preserved.
; Terminators are inspected only at name/record boundaries.
SkipTrainerEntry::
	push bc
.name
	call GetNextTrainerDataByte
	cp "@"
	jr nz, .name
	call GetNextTrainerDataByte
	ld b, a
	bit TRAINERTYPE_RANDOM_F, a
	jr z, .mon
	inc hl ; random party size
	inc hl ; pool number
	inc hl ; trainer end
	jr .done
.mon
	call GetNextTrainerDataByte
	cp $ff
	jr z, .done
	dec hl
	ld a, b
	call SkipTrainerMon
	jr .mon
.done
	pop bc
	ret

SelectRandomTrainerPool::
	push bc
	push de
	cp 3
	jr nc, .bad
	ld c, a
	ld b, 0
	ld hl, RandomTrainerPools
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, BANK(RandomTrainerPools)
	call GetFarByte
	ld d, a
	inc hl
	ld a, BANK(RandomTrainerPools)
	call GetFarWord
	ld a, d
	ld [wTrainerGroupBank], a
	pop de
	pop bc
	and a
	ret
.bad
	pop de
	pop bc
	ld hl, 0
	xor a
	scf
	ret

ReadTrainerParty:
	ld a, [wInBattleTowerBattle]
	bit 0, a
	ret nz

	ld a, [wLinkMode]
	and a
	ret nz

	call SetTeamMaxLevel

	ld a, [wOtherTrainerClass]

	dec a
	ld c, a
	ld b, 0
	ld hl, TrainerGroups
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld [wTrainerGroupBank], a	
	ld a, [hli]
	ld h, [hl]
	ld l, a

	ld a, [wOtherTrainerID]
	ld b, a
.skip_trainer
	dec b
	jr z, .got_trainer
.loop
	call SkipTrainerEntry
	jr .skip_trainer

.got_trainer
	call ApplyScaledTrainerParty
.skip_trainer_name
	call GetNextTrainerDataByte
	cp "@"
	jr nz, .skip_trainer_name ; Skip name.

	call GetNextTrainerDataByte
	push af
	call PreflightTrainerSpecies
	jr nc, .valid_team
	pop bc ; discard type without clearing carry
	ret
.valid_team
	; No party bytes, levels, nicknames or random choices change until
	; every fixed member (or every possible random candidate) is valid.
	push hl
	ld hl, wOTPartyCount
	xor a
	ld [hli], a
	dec a
	ld [hl], a
	ld hl, wOTPartyMons
	ld bc, PARTYMON_STRUCT_LENGTH * PARTY_LENGTH
	xor a
	call ByteFill
	pop hl
	pop af
	ld [wOtherTrainerType], a
	ld d, h
	ld e, l
	call ReadValidatedTrainerPartyPieces
	ret c
	call MaximizeOTPartyPP
	jmp ComputeTrainerReward

ApplyScaledTrainerParty:
; If this trainer has level-bracket parties, replace the trainer entry
; pointer (hl) and bank with the party that matches the player's highest
; party level (wTeamMaxLevel).
; If the level is above every bracket, the last bracket's party is used.
	push hl
	ld a, [wOtherTrainerClass]
	ld b, a
	ld a, [wOtherTrainerID]
	ld c, a
	ld hl, ScaledTrainerPartyTable
.find_trainer
	ld a, [hli]
	cp $ff
	jr z, .not_found
	cp b
	jr nz, .next_trainer
	ld a, [hli]
	cp c
	jr z, .found_trainer
	inc hl
	inc hl
	inc hl
	jr .find_trainer
.next_trainer
	inc hl
	inc hl
	inc hl
	inc hl
	jr .find_trainer

.found_trainer
	ld a, [hli]
	ld d, a ; bracket list bank
	ld a, [hli]
	ld e, a
	ld a, [hl]
	ld h, a
	ld l, e
	ld bc, $0000 ; address of the last bracket passed (0 = none yet)
.find_bracket
	ld a, d
	call GetFarByte
	cp $ff
	jr z, .use_last_bracket
	ld e, a ; highest level for this bracket
	ld a, [wTeamMaxLevel]
	cp e
	jr c, .read_entry
	jr z, .read_entry
	; Above this bracket: remember it and keep looking.
	ld b, h
	ld c, l
	inc hl
	inc hl
	inc hl
	inc hl
	jr .find_bracket

.use_last_bracket
	; No bracket matched, so use the last one that passed.
	ld a, b
	or c
	jr z, .not_found
	ld h, b
	ld l, c
.read_entry
	inc hl ; skip the max-level byte; point at the party bank
	ld a, d
	call GetFarByte
	ld [wTrainerGroupBank], a
	inc hl
	ld a, d
	call GetFarByte
	ld e, a
	inc hl
	ld a, d
	call GetFarByte
	ld h, a
	ld l, e
	pop bc ; discard the saved trainer pointer
	ret

.not_found
	pop hl
	ret

MaximizeOTPartyPP:
; every pokemon in the ot party maximum pp for each of its moves:
; base pp plus three pp-ups
; trainer battles copy these bytes into wenemymonpp at send-out
; wild pokemon and the cal mirror party do not go through here
	ld a, [wOTPartyCount]
	ld hl, wOTPartyMon1Moves
	jr MaximizePartyPP

MaximizePlayerPartyPP:
; same as above, but for the player's own party; used for copied teams
; (e.g. the Battle Factory rental team), so they fight with max pp
; like the opponent they were copied from
	ld a, [wPartyCount]
	ld hl, wPartyMon1Moves
	; fallthrough

MaximizePartyPP:
; hl = first mon's moves field, a = number of mons
	and a
	ret z
	ld b, a
.mon_loop
	push bc
; de = this mon's PP field; hl = its moves field
	ld d, h
	ld e, l
	ld a, MON_PP - MON_MOVES
	add a, e
	ld e, a
	jr nc, .got_pp_ptr
	inc d
.got_pp_ptr
	call .maximize_mon
	pop bc
; step hl to the next mon's moves field
	ld a, PARTYMON_STRUCT_LENGTH - NUM_MOVES
	add a, l
	ld l, a
	jr nc, .next_mon
	inc h
.next_mon
	dec b
	jr nz, .mon_loop
	ret

.maximize_mon
; hl = moves, de = PP; advances both by NUM_MOVES. Clobbers a, b, c.
rept NUM_MOVES
	ld a, [hli]
	and a
	jr nz, .got_move\@
	xor a ; empty moveslot: no PP
	jr .store_pp\@
.got_move\@
	push hl
	dec a
	move_field MOVE_PP
	pop hl
	ld c, a ; c = base PP
; each PP-Up adds base/5 PP (per-up amount capped at 7), as in ComputeMaxPP
	ldh [hDividend + 3], a
	xor a
	ldh [hDividend], a
	ldh [hDividend + 1], a
	ldh [hDividend + 2], a
	ld a, 5
	ldh [hDivisor], a
	ld b, 4
	call Divide ; preserves hl, de, bc
	ldh a, [hQuotient + 3]
	cp 8
	jr c, .bonus_ok\@
	ld a, 7
.bonus_ok\@
	ld b, a
	add a, a
	add a, b ; a = 3 x bonus
	add a, c ; a = base PP + 3 PP-Ups = max PP
	or PP_UP_MASK ; record all three PP-Ups
.store_pp\@
	ld [de], a
	inc de
endr
	ret

; A = type, HL = first level (or random size/pool). Nonallocating release
; preflight: validate whole words before destructive party publication.
; Preserve BC/DE/HL and the source bank, including random-pool rejection.
; This is not dynamic team acquisition: that needs six retained bindings.
PreflightTrainerSpecies:
	push bc
	push de
	push hl
	ld b, a
	ld a, [wTrainerGroupBank]
	push af
	ld c, PARTY_LENGTH + 1
	bit TRAINERTYPE_RANDOM_F, b
	jr z, .loop
	call GetNextTrainerDataByte
	and a
	jr z, .invalid
	cp PARTY_LENGTH + 1
	jr nc, .invalid
	ld d, a
	call GetNextTrainerDataByte
	call SelectRandomTrainerPool
	jr c, .invalid
	call GetNextTrainerDataByte
	cp d
	jr c, .invalid
	ld c, a
.loop
	call GetNextTrainerDataByte
	cp $ff
	jr z, .end
	bit TRAINERTYPE_RANDOM_F, b
	jr nz, .species
	dec c
	jr z, .invalid
.species
	ld a, [wTrainerGroupBank]
IF DEF(DYNAMIC_SPECIES)
	newfarcall GetFarSpeciesInstalled
	jr c, .invalid
ELSE
	call GetFarSpeciesID
	jr c, .invalid
	and a
	jr z, .invalid
	cp EGG
	jr nc, .invalid
ENDC
	dec hl ; level, for the existing method-aware record skipper
	ld a, b
	call SkipTrainerMon
	bit TRAINERTYPE_MOVES_F, b
	jr z, .moves_ok
	; The explicit moves are the member's last four words: each must be a
	; static identity, or the whole party is refused before any insertion.
	push hl
	ld de, -2 * NUM_MOVES
	add hl, de
	ld e, NUM_MOVES
.check_move
	call GetNextTrainerDataByte ; low byte
	ld d, a
	call GetNextTrainerDataByte ; high byte
IF DEF(DYNAMIC_MOVES)
	push hl
	ld h, a
	ld l, d
	or d
	jr z, .move_ok ; an empty slot
	newfarcall GetMoveWordInstalled
	jr nc, .move_ok
	pop hl
	jr .bad_move
.move_ok
	pop hl
ELSE
	and a
	jr nz, .bad_move
	ld a, d
	cp NUM_ATTACKS + 1
	jr nc, .bad_move
ENDC
	dec e
	jr nz, .check_move
	pop hl
.moves_ok
	bit TRAINERTYPE_RANDOM_F, b
	jr z, .loop
	call GetNextTrainerDataByte
	cp $fe ; only a record boundary is a random-pool delimiter
	jr nz, .invalid
	dec c
	jr nz, .loop
	call GetNextTrainerDataByte
	cp $ff
	jr nz, .invalid
	jr .success
.bad_move
	pop hl
	jr .invalid
.end
	bit TRAINERTYPE_RANDOM_F, b
	jr nz, .invalid
.success
	and a
	jr .done
.invalid
	scf
.done
	pop de ; original source bank
	ld a, d
	ld [wTrainerGroupBank], a
	pop hl
	pop de
	pop bc
	ret

ReadTrainerPartyPieces:
	ld h, d
	ld l, e
	push af
	call PreflightTrainerSpecies
	jr nc, .valid
	pop bc
	ret
.valid
	pop af
ReadValidatedTrainerPartyPieces:
	ld h, d
	ld l, e
; Random?
	bit TRAINERTYPE_RANDOM_F, a
	jr z, .not_random
	call GetNextTrainerDataByte
	ld [wRandomTrainerNumPokemon], a
	call GetNextTrainerDataByte
	call SelectRandomTrainerPool
	ret c
.skipdone
	call GetNextTrainerDataByte
	ld [wRandomTrainerTotalPokemon], a
	push hl
.start_random
	ld hl, wRandomTrainerRandomNumbers
	ld a, [wRandomTrainerTotalPokemon]
	call RandomRange
	ld b, a
	ld a, [wOTPartyCount]
	ld c, a
	inc c
.repeats_loop
	dec c
	jr z, .no_repeats
	ld a, [hli]
	cp b
	jr z, .start_random
	jr .repeats_loop
.no_repeats
	ld [hl], b
	pop hl
	push hl
	; skip b $fe delimiters
.random_skiploop2
	ld a, b
	and a
	jr z, .skipdone2
.random_innerskiploop2
	ld a, [wOtherTrainerType]
	call SkipTrainerMon
	inc hl ; checked-format $fe delimiter
	dec b
	jr .random_skiploop2
.skipdone2
.not_random
.loop
; end?
	call GetNextTrainerDataByte
	cp -1
	jmp z, .shuffle_party

; level
	call SetDynamicLevel
	ld [wCurPartyLevel], a

; word species, converted only at the live-ID boundary
IF DEF(DYNAMIC_SPECIES)
	push bc
	ld b, SPECIES_OWNER_BATTLE
	ld a, [wTrainerGroupBank]
	newfarcall GetFarSpeciesLive
	pop bc
	jmp c, .invalid_species
	inc hl
	inc hl
	ld [wCurPartySpecies], a

; add to party
ELSE
	ld a, [wTrainerGroupBank]
	call GetFarSpeciesID
	jmp c, .invalid_species
	inc hl
	inc hl
	ld [wCurPartySpecies], a

; add to party
ENDC
	ld a, OTPARTYMON
	ld [wMonType], a
	push hl
	predef TryAddMonToParty
	pop hl

; nickname?
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_NICKNAME_F, a
	jr z, .no_nickname

	call GetNextTrainerDataByte
	cp "@"
	jr z, .no_nickname

	push de
	ld de, wStringBuffer2
	ld [de], a
	inc de
.copy_nickname
	call GetNextTrainerDataByte
	ld [de], a
	inc de
	cp "@"
	jr nz, .copy_nickname

	push hl
	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMonNicknames
	ld bc, MON_NAME_LENGTH
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, wStringBuffer2
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	pop hl
	pop de

.no_nickname
; dvs?
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_DVS_F, a
	jr z, .no_dvs

	push hl
	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMon1DVs
	call GetPartyLocation
	ld d, h
	ld e, l
	pop hl

; When reading DVs, treat PERFECT_DV as $ff
	call GetNextTrainerDataByte
	and a ; cp PERFECT_DV
	jr nz, .atk_def_dv_ok
	ld a, $ff
.atk_def_dv_ok
	ld [de], a
	inc de
	call GetNextTrainerDataByte
	and a ; cp PERFECT_DV
	jr nz, .spd_spc_dv_ok
	ld a, $ff
.spd_spc_dv_ok
	ld [de], a

.no_dvs
; evs?
	push hl
	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMon1EVs
	call GetPartyLocation
	ld d, h
	ld e, l

	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_EVS_F, a
	jr z, .auto_evs

	pop hl

	ld c, NUM_STATS
.evs_loop
	call GetNextTrainerDataByte
	ld [de], a
	inc de
	dec c
	jr nz, .evs_loop
	jr .evs_done

.auto_evs
	; check if in battle plaza and
	; give max evs to all trainer pokemon here
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	cp LANDMARK_BATTLE_PLAZA
	jr nz, .NotInBattlePlaza
	ld a, 252
	jr .write_evs

.NotInBattlePlaza
	push de
	push hl
	call GetOTPartyMaxLevel
	ld hl, .TrainerLevelEVValues
	ld c, a
	cp 9
	jr c, .no_scaled_evs ; under level 9, foes have no EVs
.loop_level_ev
	ld a, [hli]
	cp $ff
	jr z, .got_level_ev_last
	cp c
	jr c, .next_level_ev
	jr z, .next_level_ev
	jr .got_level_ev

.next_level_ev
	inc hl
	jr .loop_level_ev
.got_level_ev
	dec hl
	dec hl
	ld a, [hl]
	jr .got_level_ev_done

.no_scaled_evs
	pop hl
	pop de
	xor a
	jr .write_evs

.got_level_ev_last
	dec hl
	dec hl
	ld a, [hl]
.got_level_ev_done
	pop hl
	pop de

.write_evs
	rept 3
		ld [de], a
		inc de
		ld [de], a
		inc de
	endr

	pop hl
    ; fallthrough

.evs_done
; item?
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_ITEM_F, a
	jr z, .no_item

	push hl
	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMon1Item
	call GetPartyLocation
	ld d, h
	ld e, l
	pop hl

	call GetNextTrainerDataByte
	ld [de], a
.no_item
; moves?
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_MOVES_F, a
	jr z, .no_moves

	push hl
	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMon1Moves
	call GetPartyLocation
	ld d, h
	ld e, l
	pop hl

	ld b, NUM_MOVES
.copy_moves
	call GetNextTrainerDataByte ; low byte of the move word
	ld c, a
	call GetNextTrainerDataByte ; high byte
IF DEF(DYNAMIC_MOVES)
	; Acquire a handle for the checked word. The slot is rooted by the party
	; struct the moment it is stored; a refused word leaves the slot empty.
	push hl
	ld h, a
	ld l, c
	or c
	jr z, .store_move_hl ; empty slot
	newfarcall MainlineAcquireMove
	jr nc, .store_move_hl
	xor a
.store_move_hl
	pop hl
	jr .store_move
ENDC
	and a
	jr nz, .refuse_move ; an extended word has no static live byte
	ld a, c
	cp NUM_ATTACKS + 1
	jr c, .store_move
.refuse_move
	xor a ; empty slot: never truncated, substituted or published
.store_move
	ld [de], a
	inc de
	dec b
	jr nz, .copy_moves

	push hl

	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMon1
	call GetPartyLocation
	ld d, h
	ld e, l
	ld hl, MON_PP
	add hl, de

	push hl
	ld hl, MON_MOVES
	add hl, de
	pop de

	ld b, NUM_MOVES
.copy_pp
	ld a, [hli]
	and a
	jr nz, .has_move
	inc de ; empty slot (also a refused word): no PP, later slots still get theirs
	dec b
	jr nz, .copy_pp
	jr .copied_pp
.has_move

	push hl
	push bc
	dec a
	move_field MOVE_PP
	pop bc
	pop hl

	ld [de], a
	inc de
	dec b
	jr nz, .copy_pp

.copied_pp
	pop hl
.no_moves
; Custom DVs or EVs affect stats, so recalculate them 
; after TryAddMonToParty
	push hl

	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMon1MaxHP
	call GetPartyLocation
	ld d, h
	ld e, l

	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMon1EVs - 1
	call GetPartyLocation

; recalculate stats
	ld b, TRUE
	push de
	predef CalcMonStats
	pop hl

; copy max HP to current HP
	inc hl
	ld c, [hl]
	dec hl
	ld b, [hl]
	dec hl
	ld [hl], c
	dec hl
	ld [hl], b

	pop hl

	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_RANDOM_F, a
	jmp z, .loop

.random_loop
	ld a, [wRandomTrainerNumPokemon]
	dec a
	ld [wRandomTrainerNumPokemon], a
	jmp nz, .start_random
	pop hl

.shuffle_party
; TRAINERTYPE_RANDOM_ORDER: put the party in a random order
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_RANDOM_ORDER_F, a
	jr z, .complete
	call ShuffleOTParty
.complete
	and a
	ret

.invalid_species
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_RANDOM_F, a
	jr z, .failed
	pop hl ; saved random pool cursor
.failed
	scf
	ret

.TrainerLevelEVValues:
	db  9,  31 ; lv  9-13
	db 14,  63 ; lv 14-18
	db 19,  95 ; lv 19-23
	db 24, 127 ; lv 24-29
	db 30, 159 ; lv 30-33
	db 34, 191 ; lv 34-37
	db 38, 223 ; lv 38-41
	db 42, 252 ; lv 42-50
	db $ff, 0

GetOTPartyMaxLevel:
	ld a, [wOTPartyCount]
	and a
	ret z
	ld d, a
	ld e, 0
	ld hl, wOTPartyMon1Level
	ld bc, PARTYMON_STRUCT_LENGTH
.loop
	ld a, [hl]
	cp e
	jr c, .next
	ld e, a
.next
	add hl, bc
	dec d
	jr nz, .loop
	ld a, e
	ret

ReadPlayerPartyAsTrainerParty:
    ; clear OT party count
	ld hl, wOTPartyCount
	xor a
	ld [hli], a
	dec a
	ld [hl], a

    ; clear OT party mons
	ld hl, wOTPartyMons
	ld bc, PARTYMON_STRUCT_LENGTH * PARTY_LENGTH
	xor a
	call ByteFill

; now get the trainer class and id so we can get the trainer name
	ld a, [wOtherTrainerClass]
	dec a
	ld c, a
	ld b, 0
	ld hl, TrainerGroups
	add hl, bc
	add hl, bc
    add hl, bc
	ld a, [hli]
	ld [wTrainerGroupBank], a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wOtherTrainerID]
	ld b, a
.skip_trainer
	dec b
	jr z, .got_trainer
.loop
	call SkipTrainerEntry
	jr .skip_trainer
.got_trainer

.skip_name
	call GetNextTrainerDataByte
	cp "@"
	jr nz, .skip_name

; here a is the trainer type eg TRAINERTYPE_ITEM_MOVES
	call GetNextTrainerDataByte
	ld [wOtherTrainerType], a

; hl is the trainer data from parties, copy it to de
	ld d, h
	ld e, l
	call ReadPlayerPartyAsTrainerPartyPieces
	call ShuffleOTParty

.done
	jmp ComputeTrainerReward

ShuffleOTParty:
; Put the OT party in a random order (Fisher-Yates), moving each mon's
; species, party struct, OT name and nickname together. Used by the Copy
; Trainer (CAL / CAL_F), whose party is a copy of the player's, and by
; trainers with TRAINERTYPE_RANDOM_ORDER.
	ld a, [wOTPartyCount]
	and a
	ret z
.loop
	dec a
	ret z ; i = 0: done
	ld d, a ; d = i
	inc a
	push de
	call RandomRange ; a = j, 0 <= j <= i
	pop de
	ld e, a ; e = j
	cp d
	call nz, .SwapMons
	ld a, d
	jr .loop

.SwapMons:
; Swap OT party mons d and e.
	ld hl, wOTPartySpecies
	ld c, 1
	call .SwapEntries
	ld hl, wOTPartyMons
	ld c, PARTYMON_STRUCT_LENGTH
	call .SwapEntries
	ld hl, wOTPartyMonOTs
	ld c, NAME_LENGTH
	call .SwapEntries
	ld hl, wOTPartyMonNicknames
	ld c, MON_NAME_LENGTH
	; fallthrough

.SwapEntries:
; Swap entries d and e (c bytes each) of the array at hl. Preserves de.
	push de
	push hl
	ld b, d
	call .Multiply
	add l
	ld l, a
	jr nc, .got_first
	inc h
.got_first
	ld b, e
	call .Multiply
	pop de ; array start
	add e
	ld e, a
	jr nc, .swap
	inc d
.swap
	ld a, [de]
	ld b, [hl]
	ld [hl], a
	ld a, b
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .swap
	pop de
	ret

.Multiply:
; a = b * c (fits in a byte: index < PARTY_LENGTH, entry <= $30 bytes)
	xor a
	inc b
.multiply_loop
	dec b
	ret z
	add c
	jr .multiply_loop

ReadPlayerPartyAsTrainerPartyPieces:
; copy de back to hl, why?
	ld h, d
	ld l, e

	ld a, [wPartyCount]
	ld c, a
	ld b, 1

.loop
; end?
; are we at the end of the trainer data, ret if so
    push bc

; level
    ld hl, wPartyMon1Level
    pop bc
    call IncrementToCurrentMon
    push bc
	ld a, [hl]
    ld [wCurPartyLevel], a

; species
	ld hl, wPartyMon1Species
    pop bc
    call IncrementToCurrentMon
    push bc
	ld a, [hl]
	ld [wCurPartySpecies], a

; add to party
	ld a, OTPARTYMON
	ld [wMonType], a
	predef TryAddMonToParty

; DVs and EVs
    pop bc
    ld a, b
    cp 1
    push bc
    jr z, .firstMon
    cp 2
    jr z, .secondMon
    cp 3
    jmp z, .thirdMon
    cp 4
    jmp z, .forthMon
    cp 5
    jmp z, .fifthMon
    cp 6
    jmp z, .sixthMon

.firstMon
; First Mon DVs
    ld a, [wPartyMon1DVs]
    ld [wOTPartyMon1DVs], a
    ld a, [wPartyMon1DVs + 1]
    ld [wOTPartyMon1DVs + 1], a
; First Mon EVs
    ld a, [wPartyMon1HPEV]
    ld [wOTPartyMon1HPEV], a
    ld a, [wPartyMon1HPEV + 1]
    ld [wOTPartyMon1HPEV + 1], a
    ld a, [wPartyMon1AtkEV]
    ld [wOTPartyMon1AtkEV], a
    ld a, [wPartyMon1AtkEV + 1]
    ld [wOTPartyMon1AtkEV + 1], a
    ld a, [wPartyMon1DefEV]
    ld [wOTPartyMon1DefEV], a
    ld a, [wPartyMon1DefEV + 1]
    ld [wOTPartyMon1DefEV + 1], a
    ld a, [wPartyMon1SpdEV]
    ld [wOTPartyMon1SpdEV], a
    ld a, [wPartyMon1SpdEV + 1]
    ld [wOTPartyMon1SpdEV + 1], a
    ld a, [wPartyMon1SpclAtkEV]
    ld [wOTPartyMon1SpclAtkEV], a
    ld a, [wPartyMon1SpclAtkEV + 1]
    ld [wOTPartyMon1SpclAtkEV + 1], a
    ld a, [wPartyMon1SpclDefEV]
    ld [wOTPartyMon1SpclDefEV], a
    ld a, [wPartyMon1SpclDefEV + 1]
    ld [wOTPartyMon1SpclDefEV + 1], a
    jmp .recalc

.secondMon
; Second Mon DVs
    ld a, [wPartyMon2DVs]
    ld [wOTPartyMon2DVs], a
    ld a, [wPartyMon2DVs + 1]
    ld [wOTPartyMon2DVs + 1], a
; Second Mon EVs
    ld a, [wPartyMon2HPEV]
    ld [wOTPartyMon2HPEV], a
    ld a, [wPartyMon2HPEV + 1]
    ld [wOTPartyMon2HPEV + 1], a
    ld a, [wPartyMon2AtkEV]
    ld [wOTPartyMon2AtkEV], a
    ld a, [wPartyMon2AtkEV + 1]
    ld [wOTPartyMon2AtkEV + 1], a
    ld a, [wPartyMon2DefEV]
    ld [wOTPartyMon2DefEV], a
    ld a, [wPartyMon2DefEV + 1]
    ld [wOTPartyMon2DefEV + 1], a
    ld a, [wPartyMon2SpdEV]
    ld [wOTPartyMon2SpdEV], a
    ld a, [wPartyMon2SpdEV + 1]
    ld [wOTPartyMon2SpdEV + 1], a
    ld a, [wPartyMon2SpclAtkEV]
    ld [wOTPartyMon2SpclAtkEV], a
    ld a, [wPartyMon2SpclAtkEV + 1]
    ld [wOTPartyMon2SpclAtkEV + 1], a
    ld a, [wPartyMon2SpclDefEV]
    ld [wOTPartyMon2SpclDefEV], a
    ld a, [wPartyMon2SpclDefEV + 1]
    ld [wOTPartyMon2SpclDefEV + 1], a
    jmp .recalc

.thirdMon
; Third Mon DVs
    ld a, [wPartyMon3DVs]
    ld [wOTPartyMon3DVs], a
    ld a, [wPartyMon3DVs + 1]
    ld [wOTPartyMon3DVs + 1], a
; Third Mon EVs
    ld a, [wPartyMon3HPEV]
    ld [wOTPartyMon3HPEV], a
    ld a, [wPartyMon3HPEV + 1]
    ld [wOTPartyMon3HPEV + 1], a
    ld a, [wPartyMon3AtkEV]
    ld [wOTPartyMon3AtkEV], a
    ld a, [wPartyMon3AtkEV + 1]
    ld [wOTPartyMon3AtkEV + 1], a
    ld a, [wPartyMon3DefEV]
    ld [wOTPartyMon3DefEV], a
    ld a, [wPartyMon3DefEV + 1]
    ld [wOTPartyMon3DefEV + 1], a
    ld a, [wPartyMon3SpdEV]
    ld [wOTPartyMon3SpdEV], a
    ld a, [wPartyMon3SpdEV + 1]
    ld [wOTPartyMon3SpdEV + 1], a
    ld a, [wPartyMon3SpclAtkEV]
    ld [wOTPartyMon3SpclAtkEV], a
    ld a, [wPartyMon3SpclAtkEV + 1]
    ld [wOTPartyMon3SpclAtkEV + 1], a
    ld a, [wPartyMon3SpclDefEV]
    ld [wOTPartyMon3SpclDefEV], a
    ld a, [wPartyMon3SpclDefEV + 1]
    ld [wOTPartyMon3SpclDefEV + 1], a
    jmp .recalc

.forthMon
; Fourth Mon DVs
    ld a, [wPartyMon4DVs]
    ld [wOTPartyMon4DVs], a
    ld a, [wPartyMon4DVs + 1]
    ld [wOTPartyMon4DVs + 1], a
; Fourth Mon EVs
    ld a, [wPartyMon4HPEV]
    ld [wOTPartyMon4HPEV], a
    ld a, [wPartyMon4HPEV + 1]
    ld [wOTPartyMon4HPEV + 1], a
    ld a, [wPartyMon4AtkEV]
    ld [wOTPartyMon4AtkEV], a
    ld a, [wPartyMon4AtkEV + 1]
    ld [wOTPartyMon4AtkEV + 1], a
    ld a, [wPartyMon4DefEV]
    ld [wOTPartyMon4DefEV], a
    ld a, [wPartyMon4DefEV + 1]
    ld [wOTPartyMon4DefEV + 1], a
    ld a, [wPartyMon4SpdEV]
    ld [wOTPartyMon4SpdEV], a
    ld a, [wPartyMon4SpdEV + 1]
    ld [wOTPartyMon4SpdEV + 1], a
    ld a, [wPartyMon4SpclAtkEV]
    ld [wOTPartyMon4SpclAtkEV], a
    ld a, [wPartyMon4SpclAtkEV + 1]
    ld [wOTPartyMon4SpclAtkEV + 1], a
    ld a, [wPartyMon4SpclDefEV]
    ld [wOTPartyMon4SpclDefEV], a
    ld a, [wPartyMon4SpclDefEV + 1]
    ld [wOTPartyMon4SpclDefEV + 1], a
    jmp .recalc

.fifthMon
; Fifth Mon DVs
    ld a, [wPartyMon5DVs]
    ld [wOTPartyMon5DVs], a
    ld a, [wPartyMon5DVs + 1]
    ld [wOTPartyMon5DVs + 1], a
; Fifth Mon EVs
    ld a, [wPartyMon5HPEV]
    ld [wOTPartyMon5HPEV], a
    ld a, [wPartyMon5HPEV + 1]
    ld [wOTPartyMon5HPEV + 1], a
    ld a, [wPartyMon5AtkEV]
    ld [wOTPartyMon5AtkEV], a
    ld a, [wPartyMon5AtkEV + 1]
    ld [wOTPartyMon5AtkEV + 1], a
    ld a, [wPartyMon5DefEV]
    ld [wOTPartyMon5DefEV], a
    ld a, [wPartyMon5DefEV + 1]
    ld [wOTPartyMon5DefEV + 1], a
    ld a, [wPartyMon5SpdEV]
    ld [wOTPartyMon5SpdEV], a
    ld a, [wPartyMon5SpdEV + 1]
    ld [wOTPartyMon5SpdEV + 1], a
    ld a, [wPartyMon5SpclAtkEV]
    ld [wOTPartyMon5SpclAtkEV], a
    ld a, [wPartyMon5SpclAtkEV + 1]
    ld [wOTPartyMon5SpclAtkEV + 1], a
    ld a, [wPartyMon5SpclDefEV]
    ld [wOTPartyMon5SpclDefEV], a
    ld a, [wPartyMon5SpclDefEV + 1]
    ld [wOTPartyMon5SpclDefEV + 1], a
    jr .recalc

.sixthMon
; Sixth Mon DVs
    ld a, [wPartyMon6DVs]
    ld [wOTPartyMon6DVs], a
    ld a, [wPartyMon6DVs + 1]
    ld [wOTPartyMon6DVs + 1], a
; Sixth Mon EVs
    ld a, [wPartyMon6HPEV]
    ld [wOTPartyMon6HPEV], a
    ld a, [wPartyMon6HPEV + 1]
    ld [wOTPartyMon6HPEV + 1], a
    ld a, [wPartyMon6AtkEV]
    ld [wOTPartyMon6AtkEV], a
    ld a, [wPartyMon6AtkEV + 1]
    ld [wOTPartyMon6AtkEV + 1], a
    ld a, [wPartyMon6DefEV]
    ld [wOTPartyMon6DefEV], a
    ld a, [wPartyMon6DefEV + 1]
    ld [wOTPartyMon6DefEV + 1], a
    ld a, [wPartyMon6SpdEV]
    ld [wOTPartyMon6SpdEV], a
    ld a, [wPartyMon6SpdEV + 1]
	ld [wOTPartyMon6SpdEV + 1], a
    ld a, [wPartyMon6SpclAtkEV]
    ld [wOTPartyMon6SpclAtkEV], a
    ld a, [wPartyMon6SpclAtkEV + 1]
    ld [wOTPartyMon6SpclAtkEV + 1], a
    ld a, [wPartyMon6SpclDefEV]
    ld [wOTPartyMon6SpclDefEV], a
    ld a, [wPartyMon6SpclDefEV + 1]
    ld [wOTPartyMon6SpclDefEV + 1], a

.recalc
; Custom DVs and Effort Values affect stats,
; so recalculate them after TryAddMonToParty
	push hl

	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMon1MaxHP
	call GetPartyLocation
	ld d, h
	ld e, l

	ld a, [wOTPartyCount]
	dec a
	ld hl, wOTPartyMon1EVs - 1
	call GetPartyLocation

; recalculate stats
	ld b, TRUE
	push de
	predef CalcMonStats
	pop hl

; copy max HP to current HP
	inc hl
	ld c, [hl]
	dec hl
	ld b, [hl]
	dec hl
	ld [hl], c
	dec hl
	ld [hl], b
	pop hl

    pop bc
    inc b
	dec c
    jmp nz, .loop

    ; items
    ld a, [wPartyMon1Item]
    ld [wOTPartyMon1Item], a
    ld a, [wPartyMon2Item]
    ld [wOTPartyMon2Item], a
    ld a, [wPartyMon3Item]
    ld [wOTPartyMon3Item], a
    ld a, [wPartyMon4Item]
    ld [wOTPartyMon4Item], a
    ld a, [wPartyMon5Item]
    ld [wOTPartyMon5Item], a
    ld a, [wPartyMon6Item]
    ld [wOTPartyMon6Item], a

    ; moves
    ld a, [wPartyMon1Moves]
    ld [wOTPartyMon1Moves], a
    ld a, [wPartyMon1Moves + 1]
    ld [wOTPartyMon1Moves + 1], a
    ld a, [wPartyMon1Moves + 2]
    ld [wOTPartyMon1Moves + 2], a
    ld a, [wPartyMon1Moves + 3]
    ld [wOTPartyMon1Moves + 3], a

    ld a, [wPartyMon2Moves]
    ld [wOTPartyMon2Moves], a
    ld a, [wPartyMon2Moves + 1]
    ld [wOTPartyMon2Moves + 1], a
    ld a, [wPartyMon2Moves + 2]
    ld [wOTPartyMon2Moves + 2], a
    ld a, [wPartyMon2Moves + 3]
    ld [wOTPartyMon2Moves + 3], a

    ld a, [wPartyMon3Moves]
    ld [wOTPartyMon3Moves], a
    ld a, [wPartyMon3Moves + 1]
    ld [wOTPartyMon3Moves + 1], a
    ld a, [wPartyMon3Moves + 2]
    ld [wOTPartyMon3Moves + 2], a
    ld a, [wPartyMon3Moves + 3]
    ld [wOTPartyMon3Moves + 3], a

    ld a, [wPartyMon4Moves]
    ld [wOTPartyMon4Moves], a
    ld a, [wPartyMon4Moves + 1]
    ld [wOTPartyMon4Moves + 1], a
    ld a, [wPartyMon4Moves + 2]
    ld [wOTPartyMon4Moves + 2], a
    ld a, [wPartyMon4Moves + 3]
    ld [wOTPartyMon4Moves + 3], a

    ld a, [wPartyMon5Moves]
    ld [wOTPartyMon5Moves], a
    ld a, [wPartyMon5Moves + 1]
    ld [wOTPartyMon5Moves + 1], a
    ld a, [wPartyMon5Moves + 2]
    ld [wOTPartyMon5Moves + 2], a
    ld a, [wPartyMon5Moves + 3]
    ld [wOTPartyMon5Moves + 3], a

    ld a, [wPartyMon6Moves]
    ld [wOTPartyMon6Moves], a
    ld a, [wPartyMon6Moves + 1]
    ld [wOTPartyMon6Moves + 1], a
    ld a, [wPartyMon6Moves + 2]
    ld [wOTPartyMon6Moves + 2], a
    ld a, [wPartyMon6Moves + 3]
    ld [wOTPartyMon6Moves + 3], a

    ; PP
    ld a, [wPartyMon1PP]
    ld [wOTPartyMon1PP], a
    ld a, [wPartyMon1PP + 1]
    ld [wOTPartyMon1PP + 1], a
    ld a, [wPartyMon1PP + 2]
    ld [wOTPartyMon1PP + 2], a
    ld a, [wPartyMon1PP + 3]
    ld [wOTPartyMon1PP + 3], a

    ld a, [wPartyMon2PP]
    ld [wOTPartyMon2PP], a
    ld a, [wPartyMon2PP + 1]
    ld [wOTPartyMon2PP + 1], a
    ld a, [wPartyMon2PP + 2]
    ld [wOTPartyMon2PP + 2], a
    ld a, [wPartyMon2PP + 3]
    ld [wOTPartyMon2PP + 3], a

    ld a, [wPartyMon3PP]
    ld [wOTPartyMon3PP], a
    ld a, [wPartyMon3PP + 1]
    ld [wOTPartyMon3PP + 1], a
    ld a, [wPartyMon3PP + 2]
    ld [wOTPartyMon3PP + 2], a
    ld a, [wPartyMon3PP + 3]
    ld [wOTPartyMon3PP + 3], a

    ld a, [wPartyMon4PP]
    ld [wOTPartyMon4PP], a
    ld a, [wPartyMon4PP + 1]
    ld [wOTPartyMon4PP + 1], a
    ld a, [wPartyMon4PP + 2]
    ld [wOTPartyMon4PP + 2], a
    ld a, [wPartyMon4PP + 3]
    ld [wOTPartyMon4PP + 3], a

    ld a, [wPartyMon5PP]
    ld [wOTPartyMon5PP], a
    ld a, [wPartyMon5PP + 1]
    ld [wOTPartyMon5PP + 1], a
    ld a, [wPartyMon5PP + 2]
    ld [wOTPartyMon5PP + 2], a
    ld a, [wPartyMon5PP + 3]
    ld [wOTPartyMon5PP + 3], a

    ld a, [wPartyMon6PP]
    ld [wOTPartyMon6PP], a
    ld a, [wPartyMon6PP + 1]
    ld [wOTPartyMon6PP + 1], a
    ld a, [wPartyMon6PP + 2]
    ld [wOTPartyMon6PP + 2], a
    ld a, [wPartyMon6PP + 3]
    ld [wOTPartyMon6PP + 3], a

    ret

IncrementToCurrentMon:
    ld a, b
.incrementLoop
    dec a
    ret z
rept 48
    inc hl
endr
    jr .incrementLoop
OverridePlayerParty:
	call ReadTrainerParty
	; fallthrough

ReadCopyOfTrainerParty:
	xor a
	ld [wPartyCount], a

	ld a, [wOTPartyCount]
	ld b, a

	; mon
	push bc
	ld a, [wOTPartyMon1Species]
	ld [wCurPartySpecies], a
	ld a, [wOTPartyMon1Level]
	ld [wCurPartyLevel], a
	ld a, PARTYMON
	ld [wMonType], a
	push hl
	predef TryAddMonToParty
	pop hl
	pop bc
	dec b
	jmp z, .items

	push bc
	ld a, [wOTPartyMon2Species]
	ld [wCurPartySpecies], a
	ld a, [wOTPartyMon2Level]
	ld [wCurPartyLevel], a
	ld a, PARTYMON
	ld [wMonType], a
	push hl
	predef TryAddMonToParty
	pop hl
	pop bc
	dec b
	jr z, .items

	push bc
	ld a, [wOTPartyMon3Species]
	ld [wCurPartySpecies], a
	ld a, [wOTPartyMon3Level]
	ld [wCurPartyLevel], a
	ld a, PARTYMON
	ld [wMonType], a
	push hl
	predef TryAddMonToParty
	pop hl
	pop bc
	dec b
	jr z, .items

	push bc
	ld a, [wOTPartyMon4Species]
	ld [wCurPartySpecies], a
	ld a, [wOTPartyMon4Level]
	ld [wCurPartyLevel], a
	ld a, PARTYMON
	ld [wMonType], a
	push hl
	predef TryAddMonToParty
	pop hl
	pop bc
	dec b
	jr z, .items

	push bc
	ld a, [wOTPartyMon5Species]
	ld [wCurPartySpecies], a
	ld a, [wOTPartyMon5Level]
	ld [wCurPartyLevel], a
	ld a, PARTYMON
	ld [wMonType], a
	push hl
	predef TryAddMonToParty
	pop hl
	pop bc
	dec b
	jr z, .items

	ld a, [wOTPartyMon6Species]
	ld [wCurPartySpecies], a
	ld a, [wOTPartyMon6Level]
	ld [wCurPartyLevel], a
	ld a, PARTYMON
	ld [wMonType], a
	push hl
	predef TryAddMonToParty
	pop hl

.items
	; items
	ld a, [wOTPartyMon1Item]
	ld [wPartyMon1Item], a
	ld a, [wOTPartyMon2Item]
	ld [wPartyMon2Item], a
	ld a, [wOTPartyMon3Item]
	ld [wPartyMon3Item], a
	ld a, [wOTPartyMon4Item]
	ld [wPartyMon4Item], a
	ld a, [wOTPartyMon5Item]
	ld [wPartyMon5Item], a
	ld a, [wOTPartyMon6Item]
	ld [wPartyMon6Item], a

	; dvs: the trainer's own DVs if it has them, else its class's DVs
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_DVS_F, a
	jr nz, .trainer_dvs
	push bc
	farcall GetTrainerDVs
	ld a, b
	ld [wPartyMon1DVs], a
	ld [wPartyMon2DVs], a
	ld [wPartyMon3DVs], a
	ld [wPartyMon4DVs], a
	ld [wPartyMon5DVs], a
	ld [wPartyMon6DVs], a
	ld a, c
	ld [wPartyMon1DVs + 1], a
	ld [wPartyMon2DVs + 1], a
	ld [wPartyMon3DVs + 1], a
	ld [wPartyMon4DVs + 1], a
	ld [wPartyMon5DVs + 1], a
	ld [wPartyMon6DVs + 1], a
	pop bc
	jr .dvs_done

.trainer_dvs
	ld a, [wOTPartyMon1DVs]
	ld [wPartyMon1DVs], a
	ld a, [wOTPartyMon1DVs + 1]
	ld [wPartyMon1DVs + 1], a
	ld a, [wOTPartyMon2DVs]
	ld [wPartyMon2DVs], a
	ld a, [wOTPartyMon2DVs + 1]
	ld [wPartyMon2DVs + 1], a
	ld a, [wOTPartyMon3DVs]
	ld [wPartyMon3DVs], a
	ld a, [wOTPartyMon3DVs + 1]
	ld [wPartyMon3DVs + 1], a
	ld a, [wOTPartyMon4DVs]
	ld [wPartyMon4DVs], a
	ld a, [wOTPartyMon4DVs + 1]
	ld [wPartyMon4DVs + 1], a
	ld a, [wOTPartyMon5DVs]
	ld [wPartyMon5DVs], a
	ld a, [wOTPartyMon5DVs + 1]
	ld [wPartyMon5DVs + 1], a
	ld a, [wOTPartyMon6DVs]
	ld [wPartyMon6DVs], a
	ld a, [wOTPartyMon6DVs + 1]
	ld [wPartyMon6DVs + 1], a

.dvs_done
	; effort values

	; The borrowed party was created from wOTParty, so TryAddMonToParty left
	; its EV fields at zero. Copy the source EVs into the temporary party.
	ld hl, wOTPartyMon1HPEV
	ld de, wPartyMon1HPEV
	ld a, [wPartyCount]
	ld b, a
	and a
	jr z, .effort_values_done
.copy_effort_values
	ld c, NUM_STATS
.copy_effort_value_byte
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy_effort_value_byte
	dec b
	jr z, .effort_values_done
	ld a, PARTYMON_STRUCT_LENGTH - NUM_STATS
	add l
	ld l, a
	jr nc, .source_next_mon
	inc h
.source_next_mon
	ld a, PARTYMON_STRUCT_LENGTH - NUM_STATS
	add e
	ld e, a
	jr nc, .destination_next_mon
	inc d
.destination_next_mon
	jr .copy_effort_values

.effort_values_done
; First Mon EVs
	ld a, [wPartyMon1HPEV]
	ld [wOTPartyMon1HPEV], a
	ld a, [wPartyMon1HPEV + 1]
	ld [wOTPartyMon1HPEV + 1], a
	ld a, [wPartyMon1AtkEV]
	ld [wOTPartyMon1AtkEV], a
	ld a, [wPartyMon1AtkEV + 1]
	ld [wOTPartyMon1AtkEV + 1], a
	ld a, [wPartyMon1DefEV]
	ld [wOTPartyMon1DefEV], a
	ld a, [wPartyMon1DefEV + 1]
	ld [wOTPartyMon1DefEV + 1], a
	ld a, [wPartyMon1SpdEV]
	ld [wOTPartyMon1SpdEV], a
	ld a, [wPartyMon1SpdEV + 1]
	ld [wOTPartyMon1SpdEV + 1], a
	ld a, [wPartyMon1SpclAtkEV]
	ld [wOTPartyMon1SpclAtkEV], a
	ld a, [wPartyMon1SpclAtkEV + 1]
	ld [wOTPartyMon1SpclAtkEV + 1], a
	ld a, [wPartyMon1SpclDefEV]
	ld [wOTPartyMon1SpclDefEV], a
	ld a, [wPartyMon1SpclDefEV + 1]
	ld [wOTPartyMon1SpclDefEV + 1], a

; Second Mon EVs
	ld a, [wPartyMon2HPEV]
	ld [wOTPartyMon2HPEV], a
	ld a, [wPartyMon2HPEV + 1]
	ld [wOTPartyMon2HPEV + 1], a
	ld a, [wPartyMon2AtkEV]
	ld [wOTPartyMon2AtkEV], a
	ld a, [wPartyMon2AtkEV + 1]
	ld [wOTPartyMon2AtkEV + 1], a
	ld a, [wPartyMon2DefEV]
	ld [wOTPartyMon2DefEV], a
	ld a, [wPartyMon2DefEV + 1]
	ld [wOTPartyMon2DefEV + 1], a
	ld a, [wPartyMon2SpdEV]
	ld [wOTPartyMon2SpdEV], a
	ld a, [wPartyMon2SpdEV + 1]
	ld [wOTPartyMon2SpdEV + 1], a
	ld a, [wPartyMon2SpclAtkEV]
	ld [wOTPartyMon2SpclAtkEV], a
	ld a, [wPartyMon2SpclAtkEV + 1]
	ld [wOTPartyMon2SpclAtkEV + 1], a
	ld a, [wPartyMon2SpclDefEV]
	ld [wOTPartyMon2SpclDefEV], a
	ld a, [wPartyMon2SpclDefEV + 1]
	ld [wOTPartyMon2SpclDefEV + 1], a

; Third Mon EVs
	ld a, [wPartyMon3HPEV]
	ld [wOTPartyMon3HPEV], a
	ld a, [wPartyMon3HPEV + 1]
	ld [wOTPartyMon3HPEV + 1], a
	ld a, [wPartyMon3AtkEV]
	ld [wOTPartyMon3AtkEV], a
	ld a, [wPartyMon3AtkEV + 1]
	ld [wOTPartyMon3AtkEV + 1], a
	ld a, [wPartyMon3DefEV]
	ld [wOTPartyMon3DefEV], a
	ld a, [wPartyMon3DefEV + 1]
	ld [wOTPartyMon3DefEV + 1], a
	ld a, [wPartyMon3SpdEV]
	ld [wOTPartyMon3SpdEV], a
	ld a, [wPartyMon3SpdEV + 1]
	ld [wOTPartyMon3SpdEV + 1], a
	ld a, [wPartyMon3SpclAtkEV]
	ld [wOTPartyMon3SpclAtkEV], a
	ld a, [wPartyMon3SpclAtkEV + 1]
	ld [wOTPartyMon3SpclAtkEV + 1], a
	ld a, [wPartyMon3SpclDefEV]
	ld [wOTPartyMon3SpclDefEV], a
	ld a, [wPartyMon3SpclDefEV + 1]
	ld [wOTPartyMon3SpclDefEV + 1], a

; Fourth Mon EVs
	ld a, [wPartyMon4HPEV]
	ld [wOTPartyMon4HPEV], a
	ld a, [wPartyMon4HPEV + 1]
	ld [wOTPartyMon4HPEV + 1], a
	ld a, [wPartyMon4AtkEV]
	ld [wOTPartyMon4AtkEV], a
	ld a, [wPartyMon4AtkEV + 1]
	ld [wOTPartyMon4AtkEV + 1], a
	ld a, [wPartyMon4DefEV]
	ld [wOTPartyMon4DefEV], a
	ld a, [wPartyMon4DefEV + 1]
	ld [wOTPartyMon4DefEV + 1], a
	ld a, [wPartyMon4SpdEV]
	ld [wOTPartyMon4SpdEV], a
	ld a, [wPartyMon4SpdEV + 1]
	ld [wOTPartyMon4SpdEV + 1], a
	ld a, [wPartyMon4SpclAtkEV]
	ld [wOTPartyMon4SpclAtkEV], a
	ld a, [wPartyMon4SpclAtkEV + 1]
	ld [wOTPartyMon4SpclAtkEV + 1], a
	ld a, [wPartyMon4SpclDefEV]
	ld [wOTPartyMon4SpclDefEV], a
	ld a, [wPartyMon4SpclDefEV + 1]
	ld [wOTPartyMon4SpclDefEV + 1], a

; Fifth Mon EVs
	ld a, [wPartyMon5HPEV]
	ld [wOTPartyMon5HPEV], a
	ld a, [wPartyMon5HPEV + 1]
	ld [wOTPartyMon5HPEV + 1], a
	ld a, [wPartyMon5AtkEV]
	ld [wOTPartyMon5AtkEV], a
	ld a, [wPartyMon5AtkEV + 1]
	ld [wOTPartyMon5AtkEV + 1], a
	ld a, [wPartyMon5DefEV]
	ld [wOTPartyMon5DefEV], a
	ld a, [wPartyMon5DefEV + 1]
	ld [wOTPartyMon5DefEV + 1], a
	ld a, [wPartyMon5SpdEV]
	ld [wOTPartyMon5SpdEV], a
	ld a, [wPartyMon5SpdEV + 1]
	ld [wOTPartyMon5SpdEV + 1], a
	ld a, [wPartyMon5SpclAtkEV]
	ld [wOTPartyMon5SpclAtkEV], a
	ld a, [wPartyMon5SpclAtkEV + 1]
	ld [wOTPartyMon5SpclAtkEV + 1], a
	ld a, [wPartyMon5SpclDefEV]
	ld [wOTPartyMon5SpclDefEV], a
	ld a, [wPartyMon5SpclDefEV + 1]
	ld [wOTPartyMon5SpclDefEV + 1], a

; Sixth Mon EVs
	ld a, [wPartyMon6HPEV]
	ld [wOTPartyMon6HPEV], a
	ld a, [wPartyMon6HPEV + 1]
	ld [wOTPartyMon6HPEV + 1], a
	ld a, [wPartyMon6AtkEV]
	ld [wOTPartyMon6AtkEV], a
	ld a, [wPartyMon6AtkEV + 1]
	ld [wOTPartyMon6AtkEV + 1], a
	ld a, [wPartyMon6DefEV]
	ld [wOTPartyMon6DefEV], a
	ld a, [wPartyMon6DefEV + 1]
	ld [wOTPartyMon6DefEV + 1], a
	ld a, [wPartyMon6SpdEV]
	ld [wOTPartyMon6SpdEV], a
	ld a, [wPartyMon6SpdEV + 1]
	ld [wOTPartyMon6SpdEV + 1], a
	ld a, [wPartyMon6SpclAtkEV]
	ld [wOTPartyMon6SpclAtkEV], a
	ld a, [wPartyMon6SpclAtkEV + 1]
	ld [wOTPartyMon6SpclAtkEV + 1], a
	ld a, [wPartyMon6SpclDefEV]
	ld [wOTPartyMon6SpclDefEV], a
	ld a, [wPartyMon6SpclDefEV + 1]

	; stats
	ld a, [wOTPartyMon1MaxHP]
	ld [wPartyMon1MaxHP], a
	ld a, [wOTPartyMon1MaxHP + 1]
	ld [wPartyMon1MaxHP + 1], a
	ld a, [wOTPartyMon1HP]
	ld [wPartyMon1HP], a
	ld a, [wOTPartyMon1HP + 1]
	ld [wPartyMon1HP + 1], a
	ld a, [wOTPartyMon1Attack]
	ld [wPartyMon1Attack], a
	ld a, [wOTPartyMon1Attack + 1]
	ld [wPartyMon1Attack + 1], a
	ld a, [wOTPartyMon1Defense]
	ld [wPartyMon1Defense], a
	ld a, [wOTPartyMon1Defense + 1]
	ld [wPartyMon1Defense + 1], a
	ld a, [wOTPartyMon1Speed]
	ld [wPartyMon1Speed], a
	ld a, [wOTPartyMon1Speed + 1]
	ld [wPartyMon1Speed + 1], a
	ld a, [wOTPartyMon1SpclAtk]
	ld [wPartyMon1SpclAtk], a
	ld a, [wOTPartyMon1SpclAtk + 1]
	ld [wPartyMon1SpclAtk + 1], a
	ld a, [wOTPartyMon1SpclDef]
	ld [wPartyMon1SpclDef], a
	ld a, [wOTPartyMon1SpclDef + 1]
	ld [wPartyMon1SpclDef + 1], a

	ld a, [wOTPartyMon2MaxHP]
	ld [wPartyMon2MaxHP], a
	ld a, [wOTPartyMon2MaxHP + 1]
	ld [wPartyMon2MaxHP + 1], a
	ld a, [wOTPartyMon2HP]
	ld [wPartyMon2HP], a
	ld a, [wOTPartyMon2HP + 1]
	ld [wPartyMon2HP + 1], a
	ld a, [wOTPartyMon2Attack]
	ld [wPartyMon2Attack], a
	ld a, [wOTPartyMon2Attack + 1]
	ld [wPartyMon2Attack + 1], a
	ld a, [wOTPartyMon2Defense]
	ld [wPartyMon2Defense], a
	ld a, [wOTPartyMon2Defense + 1]
	ld [wPartyMon2Defense + 1], a
	ld a, [wOTPartyMon2Speed]
	ld [wPartyMon2Speed], a
	ld a, [wOTPartyMon2Speed + 1]
	ld [wPartyMon2Speed + 1], a
	ld a, [wOTPartyMon2SpclAtk]
	ld [wPartyMon2SpclAtk], a
	ld a, [wOTPartyMon2SpclAtk + 1]
	ld [wPartyMon2SpclAtk + 1], a
	ld a, [wOTPartyMon2SpclDef]
	ld [wPartyMon2SpclDef], a
	ld a, [wOTPartyMon2SpclDef + 1]
	ld [wPartyMon2SpclDef + 1], a

	ld a, [wOTPartyMon3MaxHP]
	ld [wPartyMon3MaxHP], a
	ld a, [wOTPartyMon3MaxHP + 1]
	ld [wPartyMon3MaxHP + 1], a
	ld a, [wOTPartyMon3HP]
	ld [wPartyMon3HP], a
	ld a, [wOTPartyMon3HP + 1]
	ld [wPartyMon3HP + 1], a
	ld a, [wOTPartyMon3Attack]
	ld [wPartyMon3Attack], a
	ld a, [wOTPartyMon3Attack + 1]
	ld [wPartyMon3Attack + 1], a
	ld a, [wOTPartyMon3Defense]
	ld [wPartyMon3Defense], a
	ld a, [wOTPartyMon3Defense + 1]
	ld [wPartyMon3Defense + 1], a
	ld a, [wOTPartyMon3Speed]
	ld [wPartyMon3Speed], a
	ld a, [wOTPartyMon3Speed + 1]
	ld [wPartyMon3Speed + 1], a
	ld a, [wOTPartyMon3SpclAtk]
	ld [wPartyMon3SpclAtk], a
	ld a, [wOTPartyMon3SpclAtk + 1]
	ld [wPartyMon3SpclAtk + 1], a
	ld a, [wOTPartyMon3SpclDef]
	ld [wPartyMon3SpclDef], a
	ld a, [wOTPartyMon3SpclDef + 1]
	ld [wPartyMon3SpclDef + 1], a

	ld a, [wOTPartyMon4MaxHP]
	ld [wPartyMon4MaxHP], a
	ld a, [wOTPartyMon4MaxHP + 1]
	ld [wPartyMon4MaxHP + 1], a
	ld a, [wOTPartyMon4HP]
	ld [wPartyMon4HP], a
	ld a, [wOTPartyMon4HP + 1]
	ld [wPartyMon4HP + 1], a
	ld a, [wOTPartyMon4Attack]
	ld [wPartyMon4Attack], a
	ld a, [wOTPartyMon4Attack + 1]
	ld [wPartyMon4Attack + 1], a
	ld a, [wOTPartyMon4Defense]
	ld [wPartyMon4Defense], a
	ld a, [wOTPartyMon4Defense + 1]
	ld [wPartyMon4Defense + 1], a
	ld a, [wOTPartyMon4Speed]
	ld [wPartyMon4Speed], a
	ld a, [wOTPartyMon4Speed + 1]
	ld [wPartyMon4Speed + 1], a
	ld a, [wOTPartyMon4SpclAtk]
	ld [wPartyMon4SpclAtk], a
	ld a, [wOTPartyMon4SpclAtk + 1]
	ld [wPartyMon4SpclAtk + 1], a
	ld a, [wOTPartyMon4SpclDef]
	ld [wPartyMon4SpclDef], a
	ld a, [wOTPartyMon4SpclDef + 1]
	ld [wPartyMon4SpclDef + 1], a

	ld a, [wOTPartyMon5MaxHP]
	ld [wPartyMon5MaxHP], a
	ld a, [wOTPartyMon5MaxHP + 1]
	ld [wPartyMon5MaxHP + 1], a
	ld a, [wOTPartyMon5HP]
	ld [wPartyMon5HP], a
	ld a, [wOTPartyMon5HP + 1]
	ld [wPartyMon5HP + 1], a
	ld a, [wOTPartyMon5Attack]
	ld [wPartyMon5Attack], a
	ld a, [wOTPartyMon5Attack + 1]
	ld [wPartyMon5Attack + 1], a
	ld a, [wOTPartyMon5Defense]
	ld [wPartyMon5Defense], a
	ld a, [wOTPartyMon5Defense + 1]
	ld [wPartyMon5Defense + 1], a
	ld a, [wOTPartyMon5Speed]
	ld [wPartyMon5Speed], a
	ld a, [wOTPartyMon5Speed + 1]
	ld [wPartyMon5Speed + 1], a
	ld a, [wOTPartyMon5SpclAtk]
	ld [wPartyMon5SpclAtk], a
	ld a, [wOTPartyMon5SpclAtk + 1]
	ld [wPartyMon5SpclAtk + 1], a
	ld a, [wOTPartyMon5SpclDef]
	ld [wPartyMon5SpclDef], a
	ld a, [wOTPartyMon5SpclDef + 1]
	ld [wPartyMon5SpclDef + 1], a

	ld a, [wOTPartyMon6MaxHP]
	ld [wPartyMon6MaxHP], a
	ld a, [wOTPartyMon6MaxHP + 1]
	ld [wPartyMon6MaxHP + 1], a
	ld a, [wOTPartyMon6HP]
	ld [wPartyMon6HP], a
	ld a, [wOTPartyMon6HP + 1]
	ld [wPartyMon6HP + 1], a
	ld a, [wOTPartyMon6Attack]
	ld [wPartyMon6Attack], a
	ld a, [wOTPartyMon6Attack + 1]
	ld [wPartyMon6Attack + 1], a
	ld a, [wOTPartyMon6Defense]
	ld [wPartyMon6Defense], a
	ld a, [wOTPartyMon6Defense + 1]
	ld [wPartyMon6Defense + 1], a
	ld a, [wOTPartyMon6Speed]
	ld [wPartyMon6Speed], a
	ld a, [wOTPartyMon6Speed + 1]
	ld [wPartyMon6Speed + 1], a
	ld a, [wOTPartyMon6SpclAtk]
	ld [wPartyMon6SpclAtk], a
	ld a, [wOTPartyMon6SpclAtk + 1]
	ld [wPartyMon6SpclAtk + 1], a
	ld a, [wOTPartyMon6SpclDef]
	ld [wPartyMon6SpclDef], a
	ld a, [wOTPartyMon6SpclDef + 1]
	ld [wPartyMon6SpclDef + 1], a

	; happiness
	ld a, [wOTPartyMon1Happiness]
	ld [wPartyMon1Happiness], a
	ld a, [wOTPartyMon2Happiness]
	ld [wPartyMon2Happiness], a
	ld a, [wOTPartyMon3Happiness]
	ld [wPartyMon3Happiness], a
	ld a, [wOTPartyMon4Happiness]
	ld [wPartyMon4Happiness], a
	ld a, [wOTPartyMon5Happiness]
	ld [wPartyMon5Happiness], a
	ld a, [wOTPartyMon6Happiness]
	ld [wPartyMon6Happiness], a

	; moves
	ld a, [wOTPartyMon1Moves]
	ld [wPartyMon1Moves], a
	ld a, [wOTPartyMon1Moves + 1]
	ld [wPartyMon1Moves + 1], a
	ld a, [wOTPartyMon1Moves + 2]
	ld [wPartyMon1Moves + 2], a
	ld a, [wOTPartyMon1Moves + 3]
	ld [wPartyMon1Moves + 3], a
	ld a, [wOTPartyMon1PP]
	ld [wPartyMon1PP], a
	ld a, [wOTPartyMon1PP + 1]
	ld [wPartyMon1PP + 1], a
	ld a, [wOTPartyMon1PP + 2]
	ld [wPartyMon1PP + 2], a
	ld a, [wOTPartyMon1PP + 3]
	ld [wPartyMon1PP + 3], a

	ld a, [wOTPartyMon2Moves]
	ld [wPartyMon2Moves], a
	ld a, [wOTPartyMon2Moves + 1]
	ld [wPartyMon2Moves + 1], a
	ld a, [wOTPartyMon2Moves + 2]
	ld [wPartyMon2Moves + 2], a
	ld a, [wOTPartyMon2Moves + 3]
	ld [wPartyMon2Moves + 3], a
	ld a, [wOTPartyMon2PP]
	ld [wPartyMon2PP], a
	ld a, [wOTPartyMon2PP + 1]
	ld [wPartyMon2PP + 1], a
	ld a, [wOTPartyMon2PP + 2]
	ld [wPartyMon2PP + 2], a
	ld a, [wOTPartyMon2PP + 3]
	ld [wPartyMon2PP + 3], a

	ld a, [wOTPartyMon3Moves]
	ld [wPartyMon3Moves], a
	ld a, [wOTPartyMon3Moves + 1]
	ld [wPartyMon3Moves + 1], a
	ld a, [wOTPartyMon3Moves + 2]
	ld [wPartyMon3Moves + 2], a
	ld a, [wOTPartyMon3Moves + 3]
	ld [wPartyMon3Moves + 3], a
	ld a, [wOTPartyMon3PP]
	ld [wPartyMon3PP], a
	ld a, [wOTPartyMon3PP + 1]
	ld [wPartyMon3PP + 1], a
	ld a, [wOTPartyMon3PP + 2]
	ld [wPartyMon3PP + 2], a
	ld a, [wOTPartyMon3PP + 3]
	ld [wPartyMon3PP + 3], a

	ld a, [wOTPartyMon4Moves]
	ld [wPartyMon4Moves], a
	ld a, [wOTPartyMon4Moves + 1]
	ld [wPartyMon4Moves + 1], a
	ld a, [wOTPartyMon4Moves + 2]
	ld [wPartyMon4Moves + 2], a
	ld a, [wOTPartyMon4Moves + 3]
	ld [wPartyMon4Moves + 3], a
	ld a, [wOTPartyMon4PP]
	ld [wPartyMon4PP], a
	ld a, [wOTPartyMon4PP + 1]
	ld [wPartyMon4PP + 1], a
	ld a, [wOTPartyMon4PP + 2]
	ld [wPartyMon4PP + 2], a
	ld a, [wOTPartyMon4PP + 3]
	ld [wPartyMon4PP + 3], a

	ld a, [wOTPartyMon5Moves]
	ld [wPartyMon5Moves], a
	ld a, [wOTPartyMon5Moves + 1]
	ld [wPartyMon5Moves + 1], a
	ld a, [wOTPartyMon5Moves + 2]
	ld [wPartyMon5Moves + 2], a
	ld a, [wOTPartyMon5Moves + 3]
	ld [wPartyMon5Moves + 3], a
	ld a, [wOTPartyMon5PP]
	ld [wPartyMon5PP], a
	ld a, [wOTPartyMon5PP + 1]
	ld [wPartyMon5PP + 1], a
	ld a, [wOTPartyMon5PP + 2]
	ld [wPartyMon5PP + 2], a
	ld a, [wOTPartyMon5PP + 3]
	ld [wPartyMon5PP + 3], a

	ld a, [wOTPartyMon6Moves]
	ld [wPartyMon6Moves], a
	ld a, [wOTPartyMon6Moves + 1]
	ld [wPartyMon6Moves + 1], a
	ld a, [wOTPartyMon6Moves + 2]
	ld [wPartyMon6Moves + 2], a
	ld a, [wOTPartyMon6Moves + 3]
	ld [wPartyMon6Moves + 3], a
	ld a, [wOTPartyMon6PP]
	ld [wPartyMon6PP], a
	ld a, [wOTPartyMon6PP + 1]
	ld [wPartyMon6PP + 1], a
	ld a, [wOTPartyMon6PP + 2]
	ld [wPartyMon6PP + 2], a
	ld a, [wOTPartyMon6PP + 3]
	ld [wPartyMon6PP + 3], a

	; status
	ld a, [wOTPartyMon1Status]
	ld [wPartyMon1Status], a
	ld a, [wOTPartyMon2Status]
	ld [wPartyMon2Status], a
	ld a, [wOTPartyMon3Status]
	ld [wPartyMon3Status], a
	ld a, [wOTPartyMon4Status]
	ld [wPartyMon4Status], a
	ld a, [wOTPartyMon5Status]
	ld [wPartyMon5Status], a
	ld a, [wOTPartyMon6Status]
	ld [wPartyMon6Status], a
	ret

ComputeTrainerReward:
	ld hl, hProduct
	xor a
	ld [hli], a
	ld [hli], a ; hMultiplicand + 0
	ld [hli], a ; hMultiplicand + 1
	ld a, [wEnemyTrainerBaseReward]
	ld [hli], a ; hMultiplicand + 2
	ld a, [wCurPartyLevel]
	ld [hl], a ; hMultiplier
	call Multiply
	ld hl, wBattleReward
	xor a
	ld [hli], a
	ldh a, [hProduct + 2]
	ld [hli], a
	ldh a, [hProduct + 3]
	ld [hl], a
	ret

Battle_GetTrainerName::
	ld a, [wInBattleTowerBattle]
	bit 0, a
	ld hl, wOTPlayerName
	ld a, BANK(Battle_GetTrainerName)
	ld [wTrainerGroupBank], a
	jr nz, CopyTrainerName

	ld a, [wOtherTrainerID]
	ld b, a
	ld a, [wOtherTrainerClass]
	ld c, a

GetTrainerName::
	ld a, c
	ld hl, wRivalName
	cp RIVAL1
	jr z, CopyTrainerName
	cp RIVAL2
	jr z, CopyTrainerName

	dec c
	push bc
	ld b, 0
	ld hl, TrainerGroups
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld [wTrainerGroupBank], a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop bc

.loop
	dec b
	jr z, CopyTrainerName

.skip
	call SkipTrainerEntry
	jr .loop

CopyTrainerName:
	ld de, wStringBuffer1
	push de
	ld bc, NAME_LENGTH
	ld a, [wTrainerGroupBank]
	call FarCopyBytes
	pop de
	ret

INCLUDE "data/trainers/party_pointers.asm"

SetTrainerBattleLevel:
	ld a, 255
	ld [wCurPartyLevel], a
 
	ld a, [wInBattleTowerBattle]
	bit 0, a
	ret nz
 
	ld a, [wLinkMode]
	and a
	ret nz
 
	ld a, [wOtherTrainerClass]
	dec a
	ld c, a
	ld b, 0
	ld hl, TrainerGroups
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld [wTrainerGroupBank], a
	ld a, [hli]
	ld h, [hl]
	ld l, a
 
	ld a, [wOtherTrainerID]
	ld b, a
.skip_trainer
	dec b
	jr z, .got_trainer
.skip_party
	call SkipTrainerEntry
	jr .skip_trainer
.got_trainer
 
.skip_name
	call GetNextTrainerDataByte
	cp "@"
	jr nz, .skip_name
 
	call GetNextTrainerDataByte ; type
	call GetNextTrainerDataByte ; first level
	call SetDynamicLevel
	ld [wCurPartyLevel], a
	ret


SetTeamMaxLevel:
	ld a, [wPartyCount]
	ld b, a
	ld hl, wPartyMon1Level
	ld a, [hl]
	dec b
	jr z, .SetLevel
	ld de, PARTYMON_STRUCT_LENGTH
	ld c, a

.LoopPartyLevel
	add hl, de
	ld a, [hl]
	cp c
	jr c, .Continue
	ld c, a
.Continue
	dec b
	jr nz, .LoopPartyLevel
	ld a, c
.SetLevel
	ld b, a
	ld a, [wInBattleTowerBattle]
	and a
	ret nz
	ld a, b
	ld [wTeamMaxLevel], a
	; fallthrough

SetDynamicLevel:
	cp MAX_LEVEL + 1
	ret c

	sub PARTY_LV
	ld b, a

	ld a, [wTeamMaxLevel]
	add b
	cp MAX_LEVEL
	ret c
; cap overflow at MAX_LEVEL
	ld a, MAX_LEVEL
	ret

INCLUDE "data/trainers/scaled_parties.asm"
