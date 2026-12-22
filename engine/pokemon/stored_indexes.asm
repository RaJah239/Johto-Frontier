; Stored mons keep 16-bit species and move indexes: the low byte in place of
; the 8-bit ID, and the high bits packed in one byte (MON_INDEX_* in
; constants/pokemon_data_constants.asm). These convert between that form and IDs.

	assert NUM_POKEMON <= MAX_STORED_SPECIES_INDEX, "species index too big for stored mons"
	assert NUM_ATTACKS <= MAX_STORED_MOVE_INDEX, "move index too big for stored mons"
	assert wPokemonData == wPartyCount

PackMonIndexes::
; in: hl = a mon struct holding IDs (species at +0, moves at +2 to +5)
; out: they hold the low bytes of their indexes, a = the packed high bits;
;      preserves bc, de, hl
	push hl
	push de
	push bc
	ld a, [hl]
	push hl
	call GetPokemonIndexFromID
	ld a, h
	and MON_INDEX_SPECIES_MASK
	ld b, a
	ld a, l
	pop hl
	ld [hli], a
	inc hl ; item
	lb de, NUM_MOVES, 1 << MON_INDEX_MOVE1_F
.move
	ld a, [hl]
	push hl
	call GetMoveIndexFromID
	ld a, h
	rra ; carry = index bit 8
	ld a, l
	pop hl
	ld [hli], a
	jr nc, .next
	ld a, b
	or e
	ld b, a
.next
	sla e
	dec d
	jr nz, .move
	ld a, b
	jmp PopBCDEHL

UnpackMonIndexes::
; in: hl = a mon struct holding index low bytes, a = their packed high bits
; out: the species and moves hold IDs; preserves bc, de, hl
	push hl
	push de
	push bc
	ld b, a
	ld a, [hl]
	push hl
	ld l, a
	ld a, b
	call GetStoredSpeciesID
	pop hl
	ld [hli], a
	inc hl ; item
	ld a, b
	rept MON_INDEX_MOVE1_F
		rrca
	endr
	ld b, a
	ld c, NUM_MOVES
.move
	xor a
	srl b
	rla ; a = index bit 8
	push hl
	ld l, [hl]
	ld h, a
	call GetMoveIDFromIndex
	pop hl
	ld [hli], a
	dec c
	jr nz, .move
	jmp PopBCDEHL

GetStoredSpeciesID:
; in: l = species index low byte, a = packed high bits
; out: a = species ID; clobbers hl
	and MON_INDEX_SPECIES_MASK
	cp MON_INDEX_SPECIES_MASK
	jr nz, .got_high
	ld a, HIGH(-1) ; reserved index
.got_high
	ld h, a
	jmp GetPokemonIDFromIndex

PackSpeciesIndex:
; in: hl = a species ID
; out: it holds its index's low byte, a = the index's high bits
;      (MON_INDEX_SPECIES_MASK, as PackMonIndexes packs them); preserves bc, de, hl
	push bc
	ld b, h
	ld c, l
	ld a, [hl]
	call GetPokemonIndexFromID
	ld a, l
	ld [bc], a
	ld a, h
	and MON_INDEX_SPECIES_MASK
	ld h, b
	ld l, c
	pop bc
	ret

UnpackSpeciesIndex:
; in: hl = a species index low byte, a = its high bits (as PackSpeciesIndex)
; out: it holds the species ID; preserves bc, de, hl
	push bc
	ld b, h
	ld c, l
	ld l, [hl]
	call GetStoredSpeciesID
	ld [bc], a
	ld h, b
	ld l, c
	pop bc
	ret

PackSavedPokemonData::
; in: hl = a copy of wPokemonData (its SRAM bank open), still holding IDs
; out: the copy's party, Day-Care, egg, contest and roaming mons are stored as
;      indexes. The egg, contest and roaming mons hold IDs the table keeps (or
;      zeros) whatever the game's state, so they are always packed.
	push hl
	call PackPartyImage
	pop hl
	ld a, [wDayCareMan]
	ld bc, wBreedMon1 - wPokemonData
	ld de, wBreedMonIndexHigh - wPokemonData
	call .breed_mon
	ld a, [wDayCareLady]
	ld bc, wBreedMon2 - wPokemonData
	ld de, wBreedMonIndexHigh + 1 - wPokemonData
	call .breed_mon
	ld bc, wEggMon - wPokemonData
	ld de, wEggMonIndexHigh - wPokemonData
	call .mon
	ld bc, wContestMon - wPokemonData
	ld de, wContestMonIndexHigh - wPokemonData
	call .mon
	ld bc, wBugContestSecondPartySpecies - wPokemonData
	ld de, wBugContestSecondSpeciesHigh - wPokemonData
	call .species
	ld bc, wRoamMon1Species - wPokemonData
	ld de, wRoamMonSpeciesHigh - wPokemonData
	call .species
	ld bc, wRoamMon2Species - wPokemonData
	ld de, wRoamMonSpeciesHigh + 1 - wPokemonData
	call .species
	ld bc, wRoamMon3Species - wPokemonData
	ld de, wRoamMonSpeciesHigh + 2 - wPokemonData
.species
	push hl
	add hl, de
	ld d, h
	ld e, l
	pop hl
	push hl
	add hl, bc
	call PackSpeciesIndex
	jr .store

.breed_mon
	rra ; bit 0: in the Day-Care
	ret nc
.mon
	push hl
	add hl, de
	ld d, h
	ld e, l
	pop hl
	push hl
	add hl, bc
	call PackMonIndexes
.store
	ld [de], a
	pop hl
	ret

UnpackSavedPokemonData::
; Converts the mons PackSavedPokemonData packed, just loaded into wPokemonData,
; back to IDs.
	call UnpackPartyImage
	ld a, [wDayCareMan]
	ld hl, wBreedMon1
	ld de, wBreedMonIndexHigh
	call .breed_mon
	ld a, [wDayCareLady]
	ld hl, wBreedMon2
	ld de, wBreedMonIndexHigh + 1
	call .breed_mon
	ld a, [wEggMonIndexHigh]
	ld hl, wEggMon
	call UnpackMonIndexes
	ld a, [wContestMonIndexHigh]
	ld hl, wContestMon
	call UnpackMonIndexes
	ld a, [wBugContestSecondSpeciesHigh]
	ld hl, wBugContestSecondPartySpecies
	call UnpackSpeciesIndex
	ld a, [wRoamMonSpeciesHigh]
	ld hl, wRoamMon1Species
	call UnpackSpeciesIndex
	ld a, [wRoamMonSpeciesHigh + 1]
	ld hl, wRoamMon2Species
	call UnpackSpeciesIndex
	ld a, [wRoamMonSpeciesHigh + 2]
	ld hl, wRoamMon3Species
	jmp UnpackSpeciesIndex

.breed_mon
	rra ; bit 0: in the Day-Care
	ret nc
	ld a, [de]
	jmp UnpackMonIndexes

PackPartyImage::
; in: hl = a copy of wPartyCount to wPartyMonIndexHighEnd (its RAM bank
;     open), still holding the party's IDs
; out: its mons hold index low bytes, and its wPartyMonIndexHigh their high bits
	ld a, [hl]
	cp PARTY_LENGTH + 1
	ret nc
	and a
	ret z
	ld c, a
	ld d, h
	ld e, l
	ld hl, wPartyMonIndexHigh - wPartyCount
	add hl, de
	push hl
	ld hl, wPartyMons - wPartyCount
	add hl, de
	pop de
.loop
	call PackMonIndexes
	ld [de], a
	inc de
	ld a, c
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	ld c, a
	dec c
	jr nz, .loop
	ret

UnpackPartyImage::
; Converts the party just loaded into wPartyCount to wPartyMonIndexHighEnd
; back to IDs. Eggs keep EGG in wPartySpecies.
	ld a, [wPartyCount]
	cp PARTY_LENGTH + 1
	ret nc
	and a
	ret z
	ld b, a
	ld de, 0
	ld hl, wPartyMons
.loop
	push hl
	ld hl, wPartyMonIndexHigh
	add hl, de
	ld a, [hl]
	pop hl
	call UnpackMonIndexes
	push hl
	ld a, [hl]
	ld hl, wPartySpecies
	add hl, de
	ld c, a
	ld a, [hl]
	cp EGG
	jr z, .egg
	ld [hl], c
.egg
	pop hl
	ld a, b
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	ld b, a
	inc e
	dec b
	jr nz, .loop
	ret

EncodeBufferMonIndexes::
; Stores wEncodedBufferMon's species and moves as index low bytes, and their
; high bits (bit 7 set for an Egg) in wEncodedBufferMonAltSpecies.
; wBufferMonAltSpecies must still be intact.
	ld a, [wBufferMonAltSpecies]
	cp EGG
	push af
	ld hl, wEncodedBufferMon
	call PackMonIndexes
	ld b, a
	pop af
	ld a, b
	jr nz, .got_alt
	set SAVEMON_EGG_F, a
.got_alt
	ld [wEncodedBufferMonAltSpecies], a
	ret

DecodeBufferMonIndexes::
; wBufferMon holds index low bytes and wBufferMonAltSpecies their high bits,
; as EncodeBufferMonIndexes stored them: convert to IDs, and set
; wBufferMonAltSpecies to EGG or the species.
	ld a, [wBufferMonAltSpecies]
	push af
	ld hl, wBufferMon
	call UnpackMonIndexes
	pop af
	add a ; carry = SAVEMON_EGG_F
	assert SAVEMON_EGG_F == 7
	ld a, EGG
	jr c, .got_alt
	ld a, [hl]
.got_alt
	ld [wBufferMonAltSpecies], a
	ret

GetStorageIconSpecies::
; in: hl = a newbox entry (its SRAM bank open)
; out: wBufferMonAltSpecies = its species ID, or EGG; preserves bc, de, hl
	push hl
	push de
	ld a, [hl]
	ld de, SAVEMON_ALTSPECIES
	add hl, de
	ld d, [hl]
	ld l, a
	ld a, EGG
	bit SAVEMON_EGG_F, d
	jr nz, .got_species
	ld a, d
	call GetStoredSpeciesID
.got_species
	ld [wBufferMonAltSpecies], a
	pop de
	pop hl
	ret

GetHallOfFameParty::
; Fills wHallOfFamePokemonList from the party (Eggs skipped). Each hof_mon
; stores its species as a 16-bit index, high byte first, so the -1 list end
; never matches a species.
	ld hl, wHallOfFamePokemonList
	ld bc, wHallOfFamePokemonListEnd - wHallOfFamePokemonList + 1
	xor a
	call ByteFill
	ld a, [wHallOfFameCount]
	ld de, wHallOfFamePokemonList
	ld [de], a
	inc de
	ld hl, wPartySpecies
	ld c, 0
.next
	ld a, [hli]
	cp -1
	jr z, .done
	cp EGG
	jr nz, .mon
	inc c
	jr .next

.mon
	push hl
	push de
	push bc

	ld a, c
	ld hl, wPartyMons
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld c, l
	ld b, h

	assert MON_SPECIES == 0
	ld a, [bc]
	call GetPokemonIndexFromID
	ld a, h
	ld [de], a
	inc de
	ld a, l
	ld [de], a
	inc de

	ld hl, MON_ID
	add hl, bc
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	inc de

	ld hl, MON_UNOWN_FORM
	add hl, bc
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	inc de

	ld hl, MON_LEVEL
	add hl, bc
	ld a, [hl]
	ld [de], a
	inc de

	pop bc
	push bc
	ld a, c
	ld hl, wPartyMonNicknames
	ld bc, MON_NAME_LENGTH
	call AddNTimes
	ld bc, MON_NAME_LENGTH - 1
	call CopyBytes

	pop bc
	inc c
	pop de
	ld hl, wHallOfFamePokemonListMon1End - wHallOfFamePokemonListMon1
	add hl, de
	ld e, l
	ld d, h
	pop hl
	jr .next

.done
	ld a, -1
	ld [de], a
	ret