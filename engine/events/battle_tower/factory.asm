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
	ld de, wPartyCount
	ld bc, BATTLE_FACTORY_PARTY_DATA_LENGTH
	ld a, BANK(wPartyCount)
	call FarCopyWRAM
	call CloseSRAM
IF DEF(DYNAMIC_SPECIES)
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
; list and the end byte. Live move handles become one-byte static IDs; a move
; without one is cleared rather than ever persisting a handle.
BattleFactory_MovesToStored:
	ld de, 1 + PARTY_LENGTH + 1
	add hl, de
	ld d, h
	ld e, l
	ld c, PARTY_LENGTH
.record
	push bc
	push de
	ld b, 0
	newfarcall DynLinkMoves
	pop de
	jr nc, .ok
	ld hl, MON_MOVES
	add hl, de
	xor a
	rept NUM_MOVES
		ld [hli], a
	endr
.ok
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	pop bc
	dec c
	jr nz, .record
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
	jr BattleFactory_StoredMovesToLive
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
; The stored records hold one-byte static move IDs, never handles. Reserve the
; handles for every move first (at most one collection), then bind them in
; place; a member that cannot be bound leaves no half-built team.
BattleFactory_StoredMovesToLive:
	ld hl, wPartyMons + MON_MOVES
	ld bc, PARTYMON_STRUCT_LENGTH
	ld d, PARTY_LENGTH
	ld e, 0
.count
	push hl
	rept NUM_MOVES
		ld a, [hli]
		and a
		jr z, .empty\@
		inc e
.empty\@
	endr
	pop hl
	add hl, bc
	dec d
	jr nz, .count
	ld a, e
	and a
	jr z, .moves_done
	newfarcall DynReserveMoves
	jr c, BattleFactory_StoredToLive.failed
.moves_done
	ld de, wPartyMons
	ld c, PARTY_LENGTH
.bind
	push bc
	push de
	ld b, 1
	newfarcall DynLinkMoves
	pop de
	pop bc
	jr c, BattleFactory_StoredToLive.failed
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	dec c
	jr nz, .bind
	ret
ENDC
ENDC
