LoadOpponentTrainerAndPokemon:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBT_OTTrainer)
	ldh [rSVBK], a

	; Fill wBT_OTTrainer with zeros
	xor a
	ld hl, wBT_OTTrainer
	ld bc, BATTLE_TOWER_STRUCT_LENGTH
	call ByteFill

	; Write $ff into the Item-Slots
	ld a, $ff
	ld [wBT_OTMon1Item], a
	ld [wBT_OTMon2Item], a
	ld [wBT_OTMon3Item], a

	; Set wBT_OTTrainer as start address to write the following data to
	ld de, wBT_OTTrainer

	ldh a, [hRandomAdd]
	ld b, a
.resample ; loop to find a random trainer
	call Random
	ldh a, [hRandomAdd]
	add b
	ld b, a ; b contains the nr of the trainer
	maskbits BATTLETOWER_NUM_UNIQUE_TRAINERS
	cp BATTLETOWER_NUM_UNIQUE_TRAINERS
	jr nc, .resample

	ld b, a
	ld a, BANK(sBTTrainers)
	call OpenSRAM

	ld c, BATTLETOWER_STREAK_LENGTH
	ld hl, sBTTrainers
.next_trainer
	ld a, [hli]
	cp b
	jr z, .resample
	dec c
	jr nz, .next_trainer ; c <= 7  initialise all 7 trainers?

	ld hl, sBTTrainers
	ld a, [sNrOfBeatenBattleTowerTrainers]
	ld c, a
	ld a, b
	ld b, 0
	add hl, bc
	ld [hl], a

	call CloseSRAM

	push af
; Copy name (10 bytes) and class (1 byte) of trainer
	ld hl, BattleTowerTrainers
	ld bc, NAME_LENGTH
	call AddNTimes
	ld bc, NAME_LENGTH
	call CopyBytes

	call LoadRandomBattleTowerMon
	jr nc, .loaded_party
	pop af ; trainer index
	pop af ; caller WRAM bank
	ldh [rSVBK], a
	scf
	ret
.loaded_party
	pop af

	ld hl, BattleTowerTrainerData
	ld bc, BATTLETOWER_TRAINERDATALENGTH
	call AddNTimes
	ld bc, BATTLETOWER_TRAINERDATALENGTH
.copy_bt_trainer_data_loop
	ld a, BANK(BattleTowerTrainerData)
	call GetFarByte
	ld [de], a
	inc hl
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .copy_bt_trainer_data_loop

	pop af
	ldh [rSVBK], a
	and a ; success independent of the incoming caller flags

	ret

LoadRandomBattleTowerMon:
	ld a, BATTLETOWER_ENEMY_PARTY_LENGTH
	ld c, a
.loop
	push bc
	ld a, BANK(sBTMonOfTrainers)
	call OpenSRAM

.FindARandomBattleTowerMon:
	; Pick a compact mon from the pools of the selected challenge.
	call PickRandomBattleTowerCompactMon
	jr c, .invalid_pool
IF !DEF(DYNAMIC_SPECIES)
	ld c, a ; selected species
ENDC

	; Ensure species uniqueness across the current generated team.
	push hl
	push de
	ld hl, wBT_OTMon1
.current_team_loop
	ld a, h
	cp d
	jr nz, .check_current_team_species
	ld a, l
	cp e
	jr z, .current_team_done

.check_current_team_species
	ld a, [hl]
IF DEF(DYNAMIC_SPECIES)
	call BattleTowerLiveIsCandidate ; compares stable words, never a byte
ELSE
	cp c
ENDC
	jr z, .current_team_duplicate
	push bc
	ld bc, NICKNAMED_MON_STRUCT_LENGTH
	add hl, bc
	pop bc
	jr .current_team_loop

.current_team_duplicate
	pop de
	pop hl
	jr .FindARandomBattleTowerMon

.current_team_done
	pop de
	pop hl

	; Also avoid species from the two previous trainer teams
	; (three tracked species each).
IF DEF(DYNAMIC_SPECIES)
	call BattleTowerCandidateInHistory ; the six remembered stable words
	jr c, .FindARandomBattleTowerMon
ELSE
	ld a, [sBTMonPrevTrainer1]
	cp c
	jr z, .FindARandomBattleTowerMon

	ld a, [sBTMonPrevTrainer2]
	cp c
	jr z, .FindARandomBattleTowerMon

	ld a, [sBTMonPrevTrainer3]
	cp c
	jr z, .FindARandomBattleTowerMon

	ld a, [sBTMonPrevPrevTrainer1]
	cp c
	jr z, .FindARandomBattleTowerMon

	ld a, [sBTMonPrevPrevTrainer2]
	cp c
	jr z, .FindARandomBattleTowerMon

	ld a, [sBTMonPrevPrevTrainer3]
	cp c
	jr z, .FindARandomBattleTowerMon
ENDC

	call ExpandBattleTowerCompactMon
	jr c, .invalid_pool
	pop bc
	dec c
	jr nz, .loop

	; Champ's final battle must feature a Mewtwo somewhere in the team.
	call MaybeForceChampFinalMewtwo
	jr c, .close_failed

IF DEF(DYNAMIC_SPECIES)
	; Three stable words move to the older slot; the first three opponents
	; are remembered by their complete words.
	ld hl, sBTMonPrevTrainer1
	ld de, sBTMonPrevPrevTrainer1
	ld bc, 3 * 2
	call CopyBytes
	ld hl, sBTMonPrevTrainer1
	ld a, [wBT_OTMon1]
	call BattleTowerStoreHistoryWord
	ld a, [wBT_OTMon2]
	call BattleTowerStoreHistoryWord
	ld a, [wBT_OTMon3]
	call BattleTowerStoreHistoryWord
ELSE
	ld a, [sBTMonPrevTrainer1]
	ld [sBTMonPrevPrevTrainer1], a
	ld a, [sBTMonPrevTrainer2]
	ld [sBTMonPrevPrevTrainer2], a
	ld a, [sBTMonPrevTrainer3]
	ld [sBTMonPrevPrevTrainer3], a
	ld a, [wBT_OTMon1]
	live_to_static ; the remembered opponents are persistent static IDs
	ld [sBTMonPrevTrainer1], a
	ld a, [wBT_OTMon2]
	live_to_static ; the remembered opponents are persistent static IDs
	ld [sBTMonPrevTrainer2], a
	ld a, [wBT_OTMon3]
	live_to_static ; the remembered opponents are persistent static IDs
	ld [sBTMonPrevTrainer3], a
ENDC
	and a ; explicit success for the caller
	jmp CloseSRAM

.invalid_pool
	pop bc
.close_failed
	call CloseSRAM
	scf
	ret

MaybeForceChampFinalMewtwo:
; The final battle of a Champ challenge always includes a Mewtwo,
; placed at a random slot of the already generated team (unless a
; Mewtwo was rolled naturally). The forced record itself is picked
; at random among the variant records grouped under
; BattleTowerMon_Mewtwo. Called with SRAM open on
; BANK(sBTMonOfTrainers) -- same section as sNrOfBeatenBattleTowerTrainers --
; and SVBK = BANK(wBT_OTTrainer). Preserves de, the caller's write cursor.
	push de
	call GetBattleTowerChallengeIndex
	cp BATTLETOWER_CHALLENGE_CHAMP ; 0 and 1 read as Elite, 2+ as Champ
	jr c, .done
	ld a, [sNrOfBeatenBattleTowerTrainers]
	cp BATTLETOWER_STREAK_LENGTH - 1 ; two wins in = pending final battle
	jr nz, .done

	; If the team already contains a Mewtwo, the requirement is met.
	ld hl, wBT_OTMon1
	ld c, BATTLETOWER_ENEMY_PARTY_LENGTH
.check_team
	ld a, [hl]
	cp_species MEWTWO
	jr z, .done
	ld de, NICKNAMED_MON_STRUCT_LENGTH
	add hl, de
	dec c
	jr nz, .check_team

	; Pick one of the Mewtwo variant records under the label at random,
	; then expand it over a random team slot (0 to 5), so every variant
	; has an equal chance at the guaranteed spot.
	ld a, (BattleTowerMon_MewtwoEnd - BattleTowerMon_Mewtwo) / BATTLETOWER_MON_STRUCT_LENGTH
	call RandomRange
	ld hl, BattleTowerMon_Mewtwo
	ld bc, BATTLETOWER_MON_STRUCT_LENGTH
	call AddNTimes
	push hl
	ld a, BATTLETOWER_ENEMY_PARTY_LENGTH
	call RandomRange
	ld hl, wBT_OTMon1
	ld bc, NICKNAMED_MON_STRUCT_LENGTH
	call AddNTimes
	ld d, h
	ld e, l
	pop hl
	ld b, BANK(BattleTowerMon_Mewtwo)
	call ExpandBattleTowerCompactMon
	jr c, .failed
.done
	and a
.failed
	pop de
	ret

PickRandomBattleTowerCompactMon:
; Return a: species, b: bank, hl: compact bt_mon entry. Preserve de, since
; the caller keeps the wBT_OTTrainer write cursor there.
; The pools listed for a challenge act as one concatenated list (see
; data/battle_tower/parties.asm), so every mon is equally likely no
; matter which banks the pools are split across.
	push de
	call GetBattleTowerChallengePools
	ld a, [hli]
	ld c, a ; pool count for this challenge
	ld b, 0
	push bc ; save the pool count
	push hl ; -> first pool entry

; Sum the per-pool counts into the total number of mons (de).
	ld de, 0
.sum_pools_loop
	inc hl ; skip the pool's bank byte
	inc hl ; skip its address low byte
	inc hl ; skip its address high byte
	ld a, [hli] ; count low
	add e
	ld e, a
	ld a, [hli] ; count high
	adc d
	ld d, a
	dec c
	jr nz, .sum_pools_loop

	call BattleTowerRandomLessThanDE ; de = random mon index over the pools

	pop hl ; -> first pool entry
	pop bc ; c = pool count

.find_pool_loop
; hl -> the pool entry. The index lands in this pool iff it is smaller
; than the pool's count.
	inc hl ; skip the pool's bank byte
	inc hl ; skip its address low byte
	inc hl ; skip its address high byte
	ld a, [hli] ; count low
	ld b, a
	ld a, [hl] ; count high

; Compare the index (de) against the count (b:a): carry iff index < count.
	push hl ; -> count high
	ld h, a ; count high
	ld a, e
	sub b ; index low - count low
	ld a, d
	sbc h ; index high - count high
	pop hl ; -> count high
	jr c, .use_pool

.next_pool
; Drop this pool's count from the index and step to the next entry.
	ld a, e
	sub b
	ld e, a
	ld a, d
	sbc [hl]
	ld d, a
	inc hl ; -> next pool entry
	dec c
	jr nz, .find_pool_loop
; The index was summed from these very counts, so a pool always matches
; before the entries run out; treat the last entry as a graceful fallback.

.use_pool
; Found it: de = index within the pool, hl -> the pool's count high byte.
	dec hl
	dec hl
	dec hl
	dec hl ; -> the pool entry
; hl = de * BATTLETOWER_MON_STRUCT_LENGTH (11)
	push hl
	ld h, d
	ld l, e
	add hl, hl ; x2
	add hl, hl ; x4
	add hl, hl ; x8
	ld b, d
	ld c, e
	add hl, bc ; x9
	add hl, bc ; x10
	add hl, bc ; x11
	pop de ; de -> the pool entry
; hl += the pool's base address
	ld a, [de]
	ld b, a ; pool bank
	inc de
	ld a, [de] ; address low
	add l
	ld l, a
	inc de
	ld a, [de] ; address high
	adc h
	ld h, a

IF DEF(DYNAMIC_SPECIES)
	; Keep the complete stable word as the candidate: nothing here ever
	; narrows it to a byte. Availability is decided at expansion.
	ld a, b
	push hl
	call GetFarWord
	dec hl
	ld a, h
	cp (DEX_FLAG_CAPACITY + 255) / 256 ; word 1..DEX_FLAG_CAPACITY
	jr nc, .invalid_species
	inc hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBTCandidateWord)
	ldh [rSVBK], a
	ld a, l
	ld [wBTCandidateWord], a
	ld a, h
	ld [wBTCandidateWord + 1], a
	pop af
	ldh [rSVBK], a
	pop hl
	pop de
	ld a, 1
	and a
	ret
.invalid_species
	pop hl
	pop de
	xor a
	scf
	ret
ELSE
	ld a, b
	call GetFarSpeciesID
	pop de
	ret c
	and a
	jr z, .invalid_species
	cp NUM_POKEMON + 1
	jr nc, .invalid_species
	and a
	ret
.invalid_species
	xor a
	scf
	ret
ENDC

BattleTowerRandomLessThanDE:
; Return a random 16-bit value in [0, de). Input de must be nonzero.
; The high byte is drawn from [0, de >> 8]; when it lands on the top
; value, the low byte is capped to the total's low byte, and anything
; at or above the total is rejected. Every value is then equally
; likely, even though 8-bit random ranges cannot divide a 16-bit
; total evenly.
.retry
	ld a, d
	and a
	jr z, .small_total ; fits in one byte: plain 8-bit range
	cp $ff
	jr z, .high_byte_any ; d + 1 would overflow; any byte is in range
	inc a
	call RandomRange ; a in [0, d]
	jr .have_high_byte
.high_byte_any
	call Random
.have_high_byte
	ld b, a ; candidate high byte
	cp d
	jr z, .limit_low_byte
	call Random ; below the top value: any low byte is in range
	jr .got_low_byte
.limit_low_byte
	call Random
	cp e
	jr nc, .retry ; at or above the total: roll again
.got_low_byte
	ld e, a ; low byte
	ld a, b
	ld d, a ; high byte
	ret
.small_total
	ld a, e
	call RandomRange
	ld e, a
	ret

GetBattleTowerChallengePools:
; Return hl at the BattleTowerChallengePools record for wBTChoiceOfLvlGroup.
	ld hl, BattleTowerChallengePools
	call GetBattleTowerChallengeIndex
	and a
	jr nz, .got_challenge
	ld a, BATTLETOWER_CHALLENGE_ELITE

.got_challenge
	cp NUM_BATTLETOWER_CHALLENGES + 1
	jr c, .challenge_ok
	ld a, BATTLETOWER_CHALLENGE_CHAMP

.challenge_ok
	dec a
	ld d, a
.skip_challenge
	ld a, d
	and a
	ret z
	ld a, [hli] ; pool count
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	add hl, bc
	add hl, bc
	add hl, bc
	dec d
	jr .skip_challenge

GetBattleTowerChallengeLevel:
; Battle Tower mons always fight at BATTLETOWER_LEVEL.
	ld a, BATTLETOWER_LEVEL
	ret

GetBattleTowerChallengeIndex:
; wBTChoiceOfLvlGroup lives in Battle Tower WRAMX, but these helpers also
; run with the party WRAMX bank selected, so bank-switch around the read.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBTChoiceOfLvlGroup)
	ldh [rSVBK], a
	ld a, [wBTChoiceOfLvlGroup]
	ld c, a
	pop af
	ldh [rSVBK], a
	ld a, c
	ret

ExpandBattleTowerCompactMon:
; Expand compact species/item/moves from b:hl into the full mon at de.
	push de
	call ExpandBattleTowerCompactMonToTemp
	pop de
	ret c
	ld hl, wBT_OTTempMon1
	ld bc, NICKNAMED_MON_STRUCT_LENGTH
	jmp CopyBytes

ExpandBattleTowerCompactMonToTemp:
; Materialize compact species/item/moves from b:hl in wBT_OTTempMon1.
; Stats are generated in WRAM0 scratch so CalcMonStats can read the
; bank-1 base data while writing the Battle Tower mon.
	; Every move word must be a static identity before anything is acquired
	; or written: otherwise the whole mon is refused (never truncated).
	push hl
	inc hl
	inc hl
	inc hl ; first move word, past the species word and item
	ld c, NUM_MOVES
.check_compact_moves
	ld a, b
	call GetFarByte ; low byte
	ld d, a
	inc hl
	ld a, b
	call GetFarByte ; high byte
	inc hl
IF DEF(DYNAMIC_MOVES)
	; Any installed stable word (zero is an empty slot) is admitted here.
	ld e, a
	or d
	jr z, .move_checked
	push hl
	push bc
	ld h, e
	ld l, d
	newfarcall GetMoveWordInstalled
	pop bc
	pop hl
	jr c, .invalid_move
.move_checked
ELSE
	and a
	jr nz, .invalid_move
	ld a, d
	cp NUM_ATTACKS + 1
	jr nc, .invalid_move
ENDC
	dec c
	jr nz, .check_compact_moves
	pop hl
	jr .moves_valid
.invalid_move
	pop hl
	xor a
	scf
	ret
.moves_valid
IF DEF(DYNAMIC_SPECIES)
	; Bind the complete stable word to a handle for the facility. An
	; unavailable word fails before the first write; it is never narrowed.
	push hl
	push bc
	ld a, b
	call GetFarWord
	ld b, SPECIES_OWNER_FACILITY
	newfarcall DynAcquireWord
	pop bc
	pop hl
	jr c, .invalid_species
	and a
	jr nz, .valid_species
.invalid_species
	xor a
	scf
	ret
.valid_species
ELSE
	ld a, b
	call GetFarSpeciesID
	ret c ; reject before the first write; never truncate the global word
	and a
	jr z, .invalid_species
	cp NUM_POKEMON + 1
	jr c, .valid_species
.invalid_species
	xor a
	scf
	ret
.valid_species
ENDC
	ld de, wBT_OTTempMon1
	ld [de], a
	inc de
	inc hl
	inc hl ; the item byte follows the species word
	ld a, b
	call GetFarByte ; item
	ld [de], a
	inc hl
	inc de
	ld c, NUM_MOVES
IF DEF(DYNAMIC_MOVES)
.copy_compact_mon_loop
	; Each move word gets a handle; a failure refuses the whole mon (the scratch
	; mon is never published) and nothing is truncated.
	push bc
	push de
	push hl
	ld a, b
	call GetFarWord
	ld a, h
	or l
	jr z, .move_ready ; an empty slot stays empty
	word_to_live_move
	jr c, .move_failed
.move_ready
	pop hl
	pop de
	pop bc
	ld [de], a
	inc hl
	inc hl
	inc de
	dec c
	jr nz, .copy_compact_mon_loop
	jr .moves_copied
.move_failed
	pop hl
	pop de
	pop bc
	xor a
	scf
	ret
.moves_copied
ELSE
.copy_compact_mon_loop
	ld a, b
	call GetFarByte ; low byte of the move word
	ld [de], a
	inc hl
	inc hl ; skip the (zero) high byte
	inc de
	dec c
	jr nz, .copy_compact_mon_loop
ENDC

	ld h, d
	ld l, e
	xor a
	ld bc, PARTYMON_STRUCT_LENGTH - BATTLETOWER_MON_DECODED_PREFIX_LENGTH
	call ByteFill

	call GetBattleTowerChallengeLevel
	ld [wBT_OTTempMon1Level], a

	ldh a, [rSVBK]
	push af
	ld a, BANK(wCurPartyLevel)
	ldh [rSVBK], a

	ld a, [wBT_OTTempMon1]
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	call GetBaseData

	ld a, [wBT_OTTempMon1Level]
	ld [wCurPartyLevel], a
	ld d, a
	callfar CalcExpAtLevel
	ldh a, [hMultiplicand]
	ld [wBT_OTTempMon1Exp], a
	ldh a, [hMultiplicand + 1]
	ld [wBT_OTTempMon1Exp + 1], a
	ldh a, [hMultiplicand + 2]
	ld [wBT_OTTempMon1Exp + 2], a

	; All Battle Tower mons fight with maxed effort values (252 per stat).
	ld a, 252
	ld hl, wBT_OTTempMon1EVs
	ld c, NUM_STATS
.ev_loop
	ld [hli], a
	dec c
	jr nz, .ev_loop

	; Every generated mon then rolls its own DVs, the same way a mon caught
	; in the wild does (see GeneratePartyMonStats), so no two Battle Tower
	; mons share an identical stat spread. The ByteFill above cleared them.
	call Random
	ld [wBT_OTTempMon1DVs], a
	call Random
	ld [wBT_OTTempMon1DVs + 1], a

	ld hl, wBT_OTTempMon1Moves
	ld de, wBT_OTTempMon1PP
	predef FillPP
	ld a, 100
	ld [wBT_OTTempMon1Happiness], a

	ld de, wBT_OTTempMon1MaxHP
	ld hl, wBT_OTTempMon1EVs - 1
	ld b, TRUE
	predef CalcMonStats

	ld hl, wBT_OTTempMon1MaxHP
	ld de, wBT_OTTempMon1HP
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a

	ld a, [wNamedObjectIndex]
	push af
	ld a, [wBT_OTTempMon1]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	ld h, d
	ld l, e
	ld de, wBT_OTTempMon1Name
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	pop af
	ld [wNamedObjectIndex], a

	pop af
	ldh [rSVBK], a
	and a
	ret

BattleTower_GenerateRandomPlayerParty:
; Factory team/entry-offer generator. Replaces only the live WRAM party;
; the Factory stores templates separately and restores the player's save.
; Uses the same challenge pools as the enemy team.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPartyCount)
	ldh [rSVBK], a

	ld a, BATTLETOWER_ENEMY_PARTY_LENGTH
	ld [wPartyCount], a
	push af
	ld a, $ff
	ld hl, wPartySpecies
	ld bc, PARTY_LENGTH + 1
	call ByteFill

	xor a
	ld [wCurPartyMon], a
	pop af
	ld b, a

.party_loop
	push bc
.find_unique_mon
	call PickRandomBattleTowerCompactMon
	jr c, .invalid_pool
IF !DEF(DYNAMIC_SPECIES)
	ld c, a ; selected species
ENDC
	call .SelectedSpeciesAlreadyInPlayerTeam
	jr c, .find_unique_mon

	call ExpandBattleTowerCompactMonToTemp
	jr c, .invalid_pool

	ld hl, wPartySpecies
	ld a, [wCurPartyMon]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [wBT_OTTempMon1]
	ld [hl], a

	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld d, h
	ld e, l
	ld hl, wBT_OTTempMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call CopyBytes

	ld hl, wPartyMonNicknames
	ld a, [wCurPartyMon]
	call SkipNames
	ld d, h
	ld e, l
	ld hl, wBT_OTTempMon1Name
	ld bc, MON_NAME_LENGTH
	call CopyBytes

	ld hl, wPartyMonOTs
	ld a, [wCurPartyMon]
	call SkipNames
	ld d, h
	ld e, l
	ld hl, wPlayerName
	ld bc, NAME_LENGTH
	call CopyBytes

	ld a, [wCurPartyMon]
	inc a
	ld [wCurPartyMon], a
	pop bc
	dec b
	jr nz, .party_loop

	; The random team fights with maxed PP (base PP plus three PP-Ups),
	; like the opponent's team; the party WRAMX bank is still selected here.
	farcall MaximizePlayerPartyPP

	pop af
	ldh [rSVBK], a
	and a
	ret

.invalid_pool
	pop bc ; loop count
	; The initial party size was popped before .party_loop.
	xor a
	ld [wPartyCount], a
	dec a
	ld [wPartySpecies], a
	pop af ; original WRAM bank
	ldh [rSVBK], a
	scf
	ret

.SelectedSpeciesAlreadyInPlayerTeam:
; Input c: selected species. Preserve b:hl so the compact pointer survives.
	push hl
	push bc
	ld a, [wCurPartyMon]
	and a
	jr z, .not_found
	ld b, a
	ld hl, wPartySpecies

.current_team_loop
	ld a, [hli]
IF DEF(DYNAMIC_SPECIES)
	call BattleTowerLiveIsCandidate
ELSE
	cp c
ENDC
	jr z, .found
	dec b
	jr nz, .current_team_loop

.not_found
	and a
	pop bc
	pop hl
	ret

.found
	scf
	pop bc
	pop hl
	ret

IF DEF(DYNAMIC_SPECIES)
BattleTowerLiveIsCandidate:
; A = live species byte. Z when its stable word is the candidate word kept by
; PickRandomBattleTowerCompactMon. Preserves BC/DE/HL.
	push de
	push bc
	push af
	call BattleTowerGetCandidate
	pop af
	newfarcall SpeciesLiveWord
	jr c, .no
	ld a, c
	cp e
	jr nz, .done
	ld a, b
	cp d
	jr .done
.no
	ld a, 1
	and a
.done
	pop bc
	pop de
	ret

BattleTowerCandidateInHistory:
; Carry when the candidate word is one of the six remembered words (SRAM open).
; Preserves BC/DE/HL.
	push de
	push bc
	push hl
	call BattleTowerGetCandidate
	ld hl, sBTMonPrevTrainer1
	ld b, 6
.loop
	ld a, [hli]
	cp e
	ld a, [hli]
	jr nz, .next
	cp d
	jr z, .found
.next
	dec b
	jr nz, .loop
	and a
	jr .done
.found
	scf
.done
	pop hl
	pop bc
	pop de
	ret

BattleTowerStoreHistoryWord:
; A = live species byte, HL = SRAM word slot. Stores its stable word (0 when it
; has none) and leaves HL at the next slot. Preserves DE.
	newfarcall SpeciesLiveWord
	jr nc, .store
	ld bc, 0
.store
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	ret

BattleTowerGetCandidate:
; DE = the candidate word. Preserves BC/HL.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBTCandidateWord)
	ldh [rSVBK], a
	ld a, [wBTCandidateWord]
	ld e, a
	ld a, [wBTCandidateWord + 1]
	ld d, a
	pop af
	ldh [rSVBK], a
	ret
ENDC

INCLUDE "data/battle_tower/classes.asm"
INCLUDE "data/battle_tower/parties.asm"
