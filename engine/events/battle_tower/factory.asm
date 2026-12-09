; Six-Pokemon Battle Factory: persistent rentals and up to two exchanges.
; the player's save holds their own party,
; and exchanges offer the previous trainer's original sets, not fainted mons.

BattleFactory_Start::
	call ReanchorMap
	call FadeToMenu
	farcall BattleTower_GenerateRandomPlayerParty
	jr c, .failed
	call BattleFactory_SetRentalOTs
	; Entry owns no opponent yet. Retain the complete first team in the
	; Facility profile's OT roots while generating the six fresh offers.
	; Neither legacy snapshot changes until both generations succeed.
	ld hl, wPartyCount
	ld de, wOTPartyCount
	call BattleFactory_CopyInitialTeam
	; Generate exactly one fresh set of six. Revisiting Exchange never rerolls it.
	farcall BattleTower_GenerateRandomPlayerParty
	jr c, .failed
	call BattleFactory_SetRentalOTs
	call BattleFactory_SaveOffers
	ld hl, wOTPartyCount
	ld de, wPartyCount
	call BattleFactory_CopyInitialTeam
	call BattleFactory_SaveTeam
	xor a
	ld hl, sFactoryOfferKind
	call BattleFactory_WriteByte
	call BattleFactory_RunExchange
	ld a, TRUE
	ld [wScriptVar], a
	ret
.failed
	call BattleFactory_RestorePlayer
	xor a
	ld [wScriptVar], a
	ret

; Only initial entry, before any opponent or menu owns the OT union.
; Copy complete count/list/records/OTs/nicknames with no allocating gap.
; The generator's WRAM0 temporary and bank-3 originals do not alias it.
assert BANK(wPartyCount) == BANK(wOTPartyCount)
assert wOTPartyMons - wOTPartyCount == wPartyMons - wPartyCount
assert wOTPartyMonOTs - wOTPartyCount == wPartyMonOTs - wPartyCount
assert wOTPartyMonNicknames - wOTPartyCount == wPartyMonNicknames - wPartyCount
assert wOTPartyDataEnd - wOTPartyCount == BATTLE_FACTORY_PARTY_DATA_LENGTH
BattleFactory_CopyInitialTeam:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPartyCount)
	ldh [rSVBK], a
	ld bc, BATTLE_FACTORY_PARTY_DATA_LENGTH
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

BattleFactory_ExchangeDefeatedTeam::
	call ReanchorMap
	call FadeToMenu
	call BattleFactory_CopyOpponentParty
	call BattleFactory_SaveOffers
	ld a, 1
	ld hl, sFactoryOfferKind
	call BattleFactory_WriteByte
BattleFactory_RunExchange:
	call BattleFactory_LoadTeam
IF DEF(DYNAMIC_MOVES)
	ret c
ENDC
	farcall BattleFactory_Menu
BattleFactory_RestorePlayer:
	; Rentals are only live during battles and this menu, never on the map/save.
	farcall LoadPokemonData
	call CloseSubmenu
	jmp CloseText

BattleFactory_LoadBattleParty::
	; An older Random Battle save has no rental template yet.
	ld hl, sBattleFactoryCheck
	call BattleFactory_ReadByte
	cp BATTLE_FACTORY_CHECK
	jr nz, .initialize
	ld a, BANK(sBattleFactoryTeam)
	call OpenSRAM
	ld a, [sBattleFactoryTeam]
	call CloseSRAM
	cp PARTY_LENGTH
	jr z, .load
.initialize
	farcall BattleTower_GenerateRandomPlayerParty
	ret c
	call BattleFactory_SetRentalOTs
	call BattleFactory_SaveTeam
.load
	call BattleFactory_LoadTeam
IF DEF(DYNAMIC_MOVES)
	ret c
ENDC
	farcall HealParty
	farcall MaximizePlayerPartyPP
	and a
	ret

BattleFactory_SaveTeam::
	ld de, sBattleFactoryTeam
	ld a, BANK(sBattleFactoryTeam)
	call BattleFactory_SaveParty
	ld a, BATTLE_FACTORY_CHECK
	ld hl, sBattleFactoryCheck
	call BattleFactory_WriteByte
	farjp StorageProdSaveTowerFactory

BattleFactory_SaveOffers::
	ld de, sBattleFactoryOffers
	ld a, BANK(sBattleFactoryOffers)
BattleFactory_SaveParty:
; The stored list holds species high bytes (zero); records keep the low byte.
	call OpenSRAM
	push de
	ld hl, wPartyCount
	ld bc, BATTLE_FACTORY_PARTY_DATA_LENGTH
	ld a, BANK(wPartyCount)
	call FarCopyWRAM
	pop hl
	inc hl
	ld b, PARTY_LENGTH
IF DEF(DYNAMIC_SPECIES)
; Stored list = word high bytes, record = word low: stable global words, never handles.
	dec hl
IF DEF(DYNAMIC_MOVES)
	push hl
	call BattleFactory_LiveToStored
	pop hl
	call BattleFactory_MovesToStored
ELSE
	call BattleFactory_LiveToStored
ENDC
	jmp CloseSRAM
ELSE
	xor a
.high
	ld [hli], a
	dec b
	jr nz, .high
	jmp CloseSRAM
ENDC

BattleFactory_LoadTeam::
	ld hl, sBattleFactoryTeam
	ld a, BANK(sBattleFactoryTeam)
	jr BattleFactory_LoadParty

BattleFactory_LoadOffers::
	ld hl, sBattleFactoryOffers
	ld a, BANK(sBattleFactoryOffers)
BattleFactory_LoadParty:
	call OpenSRAM
IF DEF(DYNAMIC_MOVES)
	; Every stored move word must be installed, and a handle for each reserved
	; (one collection at most), before the live party is touched. The per-member
	; binding below then cannot fail, so a refusal leaves the party as it was.
	push hl
	call BattleFactory_CheckStoredMoves
	pop hl
	jr c, .moves_refused
	push hl
	call BattleFactory_ReserveStoredMoves
	pop hl
	jr c, .moves_refused
	; Acquire the six species handles too, into the live species list (a root, with
	; the originals saved), before the first write. Nothing after this can fail.
	push hl
	call BattleFactory_AcquireStoredSpecies
	pop hl
	jr nc, .moves_installed
.moves_refused
	call CloseSRAM
	scf
	ret
.moves_installed
	ld d, h
	ld e, l
	ld hl, wPartySpecies
	rept 3
		ld a, [hli]
		ld c, a
		ld a, [hli]
		ld b, a
		push bc ; the new handles survive the image copy
	endr
	ld h, d
	ld l, e
ENDC
	ld de, wPartyCount
	ld bc, BATTLE_FACTORY_PARTY_DATA_LENGTH
	ld a, BANK(wPartyCount)
	call FarCopyWRAM
	call CloseSRAM
IF DEF(DYNAMIC_MOVES)
	ld hl, wPartySpecies + PARTY_LENGTH - 1
	rept 3
		pop bc
		ld a, b
		ld [hld], a
		ld a, c
		ld [hld], a
	endr
	ld hl, wPartyMons
	ld de, wPartySpecies
	rept PARTY_LENGTH
		ld a, [de]
		ld [hl], a ; the record's species byte is the handle
		inc de
		ld a, l
		add PARTYMON_STRUCT_LENGTH
		ld l, a
		ld a, h
		adc 0
		ld h, a
	endr
	call BattleFactory_StoredMovesToLive
ELIF DEF(DYNAMIC_SPECIES)
	call BattleFactory_StoredToLive
ENDC
; Rebuild the live species list from the records.
	ld hl, wPartyMons
	ld de, wPartySpecies
	ld b, PARTY_LENGTH
.list
	ld a, [hl]
	ld [de], a
	inc de
	ld a, l
	add PARTYMON_STRUCT_LENGTH
	ld l, a
	jr nc, .next
	inc h
.next
	dec b
	jr nz, .list
IF DEF(DYNAMIC_MOVES)
	ld a, [wPartyCount]
	and a ; a bind failure emptied the party (reserved up front: not reachable)
	ret nz
	scf
ENDC
	ret

BattleFactory_ReadByte::
; Read SRAM byte hl; preserve the other registers and WRAM bank.
	ld a, BANK(sBattleFactoryCheck)
	call OpenSRAM
	ld a, [hl]
	jmp CloseSRAM

BattleFactory_WriteByte::
; Write a to SRAM byte hl.
	push af
	ld a, BANK(sBattleFactoryCheck)
	call OpenSRAM
	pop af
	ld [hl], a
	jmp CloseSRAM

BattleFactory_SwapRentals::
; Reorder complete rental records without touching the player's saved mail.
	ld hl, sFactoryMoveSlot
	call BattleFactory_ReadByte
	ld [wSwitchMonFrom], a
	ld hl, sFactoryCursor
	call BattleFactory_ReadByte
	ld [wSwitchMonTo], a
	ld hl, wPartySpecies
	ld bc, 1
	call .Swap
	ld hl, wPartyMons
	ld bc, PARTYMON_STRUCT_LENGTH
	call .Swap
	ld hl, wPartyMonOTs
	ld bc, NAME_LENGTH
	call .Swap
	ld hl, wPartyMonNicknames
	ld bc, MON_NAME_LENGTH
	call .Swap
	jmp BattleFactory_SaveTeam

.Swap:
; Swap the two bc-byte records in the array at hl.
	push bc
	push hl
	ld a, [wSwitchMonTo]
	call AddNTimes
	ld d, h
	ld e, l
	pop hl
	push de
	ld a, [wSwitchMonFrom]
	call AddNTimes
	pop de
	pop bc
.loop
	ld a, [de]
	push af
	ld a, [hl]
	ld [de], a
	pop af
	ld [hli], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

BattleFactory_CopyOpponentParty::
; The six original full records in wBT_OTTrainer survive battle. Copy through
; WRAM0 so the source in bank 3 and the party in bank 1 never alias.
	ld a, PARTY_LENGTH
	ld [wPartyCount], a
	ld a, -1
	ld [wPartyEnd], a
	xor a
	ld [wCurPartyMon], a
.loop
	ld a, [wCurPartyMon]
	ld hl, wBT_OTMon1
	ld bc, NICKNAMED_MON_STRUCT_LENGTH
	call AddNTimes
	ld de, wBT_OTTempMon1
	ld bc, NICKNAMED_MON_STRUCT_LENGTH
	ld a, BANK(wBT_OTTrainer)
	call FarCopyWRAM
	call BattleFactory_CopyTempToParty
	ld hl, wCurPartyMon
	inc [hl]
	ld a, [hl]
	cp PARTY_LENGTH
	jr c, .loop
	farcall HealParty
	farcall MaximizePlayerPartyPP
	; fallthrough

BattleFactory_SetRentalOTs::
	ld de, wPartyMonOTs
	ld b, PARTY_LENGTH
.loop
	push bc
	ld hl, .RentalOT
	ld bc, NAME_LENGTH
	call CopyBytes
	pop bc
	dec b
	jr nz, .loop
	ret
.RentalOT
	db "Factory@@@@"
	assert @ - .RentalOT == NAME_LENGTH

BattleFactory_CopyTempToParty:
	ld a, [wCurPartyMon]
	ld hl, wPartySpecies
	ld e, a
	ld d, 0
	add hl, de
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
	jmp CopyBytes

BattleFactory_CommitExchange::
; Apply tentative selections to the live party. On failure restore the offer
; screen; the SRAM rental template is not changed until the whole team is legal.
	ld hl, sFactoryOutCount
	call BattleFactory_ReadByte
	and a
	jr z, .invalid
	cp BATTLE_FACTORY_MAX_EXCHANGES + 1
	jr nc, .invalid
	ld b, a
	ld hl, sFactoryInCount
	call BattleFactory_ReadByte
	cp b
	jr nz, .invalid
	call BattleFactory_LoadTeam
IF DEF(DYNAMIC_MOVES)
	jr c, .invalid
ENDC
	ld hl, sFactoryOutCount
	call BattleFactory_ReadByte
	ld b, a
	ld c, 0
.loop
	push bc
	ld b, 0
	ld hl, sFactoryOutSlots
	add hl, bc
	call BattleFactory_ReadByte
	ld [wCurPartyMon], a
	ld hl, sFactoryInSlots
	add hl, bc
	call BattleFactory_ReadByte
	ld c, a
	call BattleFactory_CopyOfferToParty
IF DEF(DYNAMIC_SPECIES)
	jr c, .no_offer_handle
ENDC
	pop bc
	inc c
	dec b
	jr nz, .loop
	call BattleFactory_CheckUniqueSpecies
	jr c, .invalid
	call BattleFactory_SetRentalOTs
	farcall HealParty
	farcall MaximizePlayerPartyPP
	call BattleFactory_SaveTeam
	and a
	ret
IF DEF(DYNAMIC_SPECIES)
.no_offer_handle
	pop bc
ENDC
.invalid
	call BattleFactory_LoadOffers
	scf
	ret

BattleFactory_CopyOfferToParty:
; c = offer slot; wCurPartyMon = outgoing rental slot. Copy only that mon.
	ld a, BANK(sBattleFactoryOffers)
	call OpenSRAM
	push bc
	ld a, c
	ld hl, sBattleFactoryOffers + (wPartyMons - wPartyCount)
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld de, wBT_OTTempMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call CopyBytes
	pop bc
IF DEF(DYNAMIC_SPECIES)
; The stored offer holds the stable word (list = high byte, record = low),
; not a handle: keep the high byte for the acquisition below.
	push bc
	ld b, 0
	ld hl, sBattleFactoryOffers + 1
	add hl, bc
	ld a, [hl]
	pop bc
	push af
ENDC
	ld a, c
	ld hl, sBattleFactoryOffers + (wPartyMonNicknames - wPartyCount)
	call SkipNames
	ld de, wBT_OTTempMon1Name
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	call CloseSRAM
IF DEF(DYNAMIC_SPECIES)
	pop af
	ld h, a
	ld a, [wBT_OTTempMon1]
	ld l, a
	ld b, SPECIES_OWNER_FIELD
	newfarcall DynAcquireWord
	jr c, .no_handle
	and a
	jr z, .no_handle
	ld [wBT_OTTempMon1], a
IF DEF(DYNAMIC_MOVES)
	ld de, wBT_OTTempMon1
	call BattleFactory_BindMemberMoves
	jr c, .no_handle
ENDC
	call BattleFactory_CopyTempToParty
	and a ; success
	ret
.no_handle
	scf
	ret
ELSE
	jmp BattleFactory_CopyTempToParty
ENDC

BattleFactory_CheckUniqueSpecies::
; Preserve the Factory's six-distinct-species rule after simultaneous trades.
	ld hl, wPartySpecies
	ld b, PARTY_LENGTH - 1
.outer
	ld a, [hli]
	ld c, b
	push hl
.inner
	cp [hl]
	jr z, .duplicate
	inc hl
	dec c
	jr nz, .inner
	pop hl
	dec b
	jr nz, .outer
	and a
	ret
.duplicate
	pop hl
	scf
	ret

IF DEF(DYNAMIC_SPECIES)
; HL = stored count byte, SRAM open, the live image just copied there. The
; copied handles are replaced by the stable word: list = high, record = low.
BattleFactory_LiveToStored:
	inc hl
	ld de, wPartySpecies
	ld b, PARTY_LENGTH
.high
	ld a, [de]
	inc de
	push bc
	newfarcall SpeciesLiveWord ; preserves DE/HL
	ld a, b
	jr nc, .h
	xor a
.h
	pop bc
	ld [hli], a
	dec b
	jr nz, .high
	inc hl ; wPartyEnd
	ld de, wPartySpecies
	ld b, PARTY_LENGTH
.low
	ld a, [de]
	inc de
	push bc
	newfarcall SpeciesLiveWord
	ld a, c
	jr nc, .l
	xor a
.l
	pop bc
	ld [hl], a
	ld a, l
	add PARTYMON_STRUCT_LENGTH
	ld l, a
	jr nc, .n
	inc h
.n
	dec b
	jr nz, .low
	ret

IF DEF(DYNAMIC_MOVES)
; HL = stored count byte (SRAM open). Records follow the count, the six-byte
; list and the end byte. Each live move handle becomes its stable word in the
; existing Factory member form (storage_factory.asm): the low byte stays in the
; move slot, the high nibble goes to the spare bytes 18 and 19. A move without a
; word is cleared rather than ever persisting a handle.
BattleFactory_MovesToStored:
	ld de, 1 + PARTY_LENGTH + 1
	add hl, de
	ld d, h
	ld e, l
	ld c, PARTY_LENGTH
.record
	push bc
	ld hl, 18
	add hl, de
	xor a
	ld [hli], a
	ld [hl], a
FOR factory_move, 0, NUM_MOVES
	ld bc, 0
	ld hl, MON_MOVES + factory_move
	add hl, de
	ld a, [hl]
	and a
	jr z, .store\@
	push hl
	push de
	newfarcall MoveLiveWord
	pop de
	pop hl
	jr nc, .store\@
	ld bc, 0
.store\@
	ld [hl], c
	ld hl, 18 + factory_move / 2
	add hl, de
	ld a, b
	and $f
IF factory_move & 1
	swap a
ENDC
	or [hl]
	ld [hl], a
ENDR
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	pop bc
	dec c
	jmp nz, .record
	ret
ENDC

; The stored image was just copied to WRAM: list = word high bytes, record =
; low byte. Acquire a handle per member and write it to both places.
BattleFactory_StoredToLive:
	ld hl, wPartyMons
	ld de, wPartySpecies
	rept PARTY_LENGTH
		ld a, [de]
		ld b, a
		ld a, [hl]
		ld c, a
		push bc
		xor a
		ld [de], a
		ld [hl], a
		inc de
		ld a, l
		add PARTYMON_STRUCT_LENGTH
		ld l, a
		ld a, h
		adc 0
		ld h, a
	endr
	ld hl, wPartyMons + (PARTY_LENGTH - 1) * PARTYMON_STRUCT_LENGTH
	ld de, wPartySpecies + PARTY_LENGTH - 1
	rept PARTY_LENGTH
		pop bc
		push de
		push hl
		ld h, b
		ld l, c
		ld a, h
		or l
		ld a, 0
		jr z, .set\@
		ld b, SPECIES_OWNER_FIELD
		newfarcall DynAcquireWord
.set\@
		pop hl
		pop de
		ld [hl], a
		ld [de], a
		dec de
		ld bc, -PARTYMON_STRUCT_LENGTH
		add hl, bc
	endr
; Fail closed: a member without a handle leaves no half-built team.
	ld a, [wPartyCount]
	and a
	ret z
	ld b, a
	ld hl, wPartySpecies
.check
	ld a, [hli]
	and a
	jr z, .failed
	dec b
	jr nz, .check
IF DEF(DYNAMIC_MOVES)
	jmp BattleFactory_StoredMovesToLive
ELSE
	ret
ENDC
.failed
	xor a
	ld [wPartyCount], a
	dec a
	ld [wPartySpecies], a
	ld [wPartyMon1Species], a ; the list is rebuilt from the records
	ret

IF DEF(DYNAMIC_MOVES)
; HL = stored count byte, SRAM open. Carry when a stored move word is not an
; installed identity; nothing is written.
BattleFactory_CheckStoredMoves:
	ld de, 1 + PARTY_LENGTH + 1
	add hl, de
	ld d, h
	ld e, l
	ld a, PARTY_LENGTH
.member
	push af
	ld bc, 0
.slot
	call BattleFactory_StoredMoveWord
	ld a, h
	or l
	jr z, .installed
	push bc
	push de
	newfarcall GetMoveWordInstalled
	pop de
	pop bc
	jr c, .bad
.installed
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .slot
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	pop af
	dec a
	jr nz, .member
	and a
	ret
.bad
	pop af
	scf
	ret

; HL = stored count byte, SRAM open. Reserve one handle per stored move word of
; the whole team (at most PARTY_LENGTH * NUM_MOVES, within the free handles that
; one collection guarantees) before anything is written. Carry when short.
BattleFactory_ReserveStoredMoves:
	ld de, 1 + PARTY_LENGTH + 1
	add hl, de
	ld d, h
	ld e, l
	ld bc, PARTY_LENGTH ; B = words counted, C = members left
.member
	push bc
	ld bc, 0
.slot
	call BattleFactory_StoredMoveWord
	ld a, h
	or l
	jr z, .empty
	ld hl, sp + 1
	inc [hl] ; the pushed B
.empty
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .slot
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	pop bc
	dec c
	jr nz, .member
	ld a, b
	and a
	ret z
	newfarcall DynReserveMoves
	ret

; HL = stored count byte, SRAM open. Acquire a species handle for each stored
; member (list = word high bytes, record = low byte) into wPartySpecies, which roots
; it. The original list is kept on the stack: any refusal restores it and returns
; carry with nothing else touched; success drops it. Members past the stored count
; may be refused (they stay empty).
BattleFactory_AcquireStoredSpecies:
	ld d, h
	ld e, l
	ld hl, wPartySpecies
	rept 3
		ld a, [hli]
		ld c, a
		ld a, [hli]
		ld b, a
		push bc
	endr
	ld c, 0 ; member index
.member
	ld b, 0
	ld hl, 1
	add hl, bc
	add hl, de
	ld a, [hl] ; word high byte (the list)
	push af
	push bc
	ld hl, 1 + PARTY_LENGTH + 1
	add hl, de
	ld a, c
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	pop bc
	ld a, [hl] ; word low byte (the record)
	ld l, a
	pop af
	ld h, a
	or l
	jr z, .refused
	push bc
	push de
	ld b, SPECIES_OWNER_FIELD
	newfarcall DynAcquireWord
	pop de
	pop bc
	jr c, .refused
	and a
	jr nz, .store
.refused
	ld a, c
	inc a
	ld b, a
	ld a, [de]
	cp b
	jr nc, .restore ; a stored member without a handle
	xor a
.store
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld [hl], a
	inc c
	ld a, c
	cp PARTY_LENGTH
	jr c, .member
	add sp, 6
	and a
	ret
.restore
	ld hl, wPartySpecies + PARTY_LENGTH - 1
	rept 3
		pop bc
		ld a, b
		ld [hld], a
		ld a, c
		ld [hld], a
	endr
	scf
	ret

; Bind every member's stored move words to handles, one member at a time; a
; member that cannot be bound leaves no half-built team.
BattleFactory_StoredMovesToLive:
	ld de, wPartyMons
	ld c, PARTY_LENGTH
.bind
	push bc
	call BattleFactory_BindMemberMoves
	pop bc
	jmp c, BattleFactory_StoredToLive.failed
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	dec c
	jr nz, .bind
	ret

; DE = member record in the current WRAM bank, moves in the stored form. The
; handles for its moves are reserved first (at most one collection, so no later
; acquisition can collect), then bound in place. Records already built hold
; rooted handles; this one holds raw low bytes until it is bound. Carry on
; failure. Preserves DE.
BattleFactory_BindMemberMoves:
	ld bc, 0
.count
	call BattleFactory_StoredMoveWord
	ld a, h
	or l
	jr z, .counted
	inc b
.counted
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .count
	ld a, b
	and a
	jr z, .clear
	newfarcall DynReserveMoves
	ret c
	ld bc, 0
.next
	call BattleFactory_StoredMoveWord
	ld a, h
	or l
	jr z, .skip
	push bc
	push de
	newfarcall DynAcquireMoveWord
	pop de
	pop bc
	ret c
	ld hl, MON_MOVES
	add hl, de
	add hl, bc
	ld [hl], a
.skip
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .next
.clear
	ld hl, 18
	add hl, de
	xor a
	ld [hli], a
	ld [hl], a
	ret

; DE = member record, C = move slot (B = 0) -> HL = stored word. Preserves BC, DE.
BattleFactory_StoredMoveWord:
	push bc
	push de
	ld hl, MON_MOVES
	add hl, de
	add hl, bc
	ld a, [hl]
	push af
	ld hl, 18
	add hl, de
	ld a, c
	srl a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	bit 0, c
	jr z, .low_nibble
	swap a
.low_nibble
	and $f
	ld h, a
	pop af
	ld l, a
	pop de
	pop bc
	ret
ENDC
ENDC
