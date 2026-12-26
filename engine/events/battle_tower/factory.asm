; Six-Pokemon Battle Factory: persistent rentals and up to two exchanges.
; the player's save holds their own party,
; and exchanges offer the previous trainer's original sets, not fainted mons.

BattleFactory_Start::
; wScriptVar = TRUE for a challenge resumed from a save: its rentals and
; offers are kept, and wStringBuffer3 holds the next opponent's number.
	ld a, BANK(sNrOfBeatenBattleTowerTrainers)
	call OpenSRAM
	ld a, [sNrOfBeatenBattleTowerTrainers]
	call CloseSRAM
	and a
	ld [wScriptVar], a
	jr z, .new
	ld hl, wStringBuffer3
	add "1"
	ld [hli], a
	ld [hl], "@"
	ld a, TRUE
	ld [wScriptVar], a
	ret

.new
	call ReanchorMap
	call FadeToMenu
	farcall BattleTower_GenerateRandomPlayerParty
	call BattleFactory_SetRentalOTs
	call BattleFactory_SaveTeam
	; Generate exactly one fresh set of six. Revisiting Exchange never rerolls it.
	farcall BattleTower_GenerateRandomPlayerParty
	call BattleFactory_SetRentalOTs
	xor a
	call BattleFactory_SaveNewOffers
	jr BattleFactory_RunExchange

BattleFactory_SaveDefeatedOffers::
; After each Factory win: the beaten team becomes the saved offers, so an
; exchange after resuming a saved challenge still offers it.
	ld a, [wBattleFactoryMode]
	and a
	ret z
	call BattleFactory_CopyOpponentParty
	ld a, 1
	call BattleFactory_SaveNewOffers
	farjp LoadPokemonData

BattleFactory_SaveNewOffers:
; Save the party as offers of kind a; the round's exchanges start over.
	push af
	call BattleFactory_SaveOffers
	ld a, BANK(sFactoryOfferKind)
	call OpenSRAM
	pop af
	ld [sFactoryOfferKind], a
	xor a
	ld [sFactoryNewMask], a
	ld [sFactoryGaveMask], a
	jmp CloseSRAM

BattleFactory_ExchangeSavedOffers::
	call ReanchorMap
	call FadeToMenu
BattleFactory_RunExchange:
	call BattleFactory_LoadExchange
	farcall BattleFactory_Menu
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
	ld hl, sBattleFactoryTeam
	call BattleFactory_ReadByte
	cp PARTY_LENGTH
	jr z, .load
.initialize
	farcall BattleTower_GenerateRandomPlayerParty
	call BattleFactory_SetRentalOTs
	call BattleFactory_SaveTeam
.load
	call BattleFactory_LoadTeam
	call BattleFactory_MaxRentalHappiness
	farcall HealParty
	farjp MaximizePlayerPartyPP

BattleFactory_MaxRentalHappiness:
; Ensure rental mons (including older saves) fight at max happiness.
	ld hl, wPartyMon1Happiness
	ld de, PARTYMON_STRUCT_LENGTH
	ld b, PARTY_LENGTH
	ld a, $ff
.loop
	ld [hl], a
	add hl, de
	dec b
	jr nz, .loop
	ret

BattleFactory_SaveTeam::
	ld de, sBattleFactoryTeam
	call BattleFactory_SaveParty
	ld a, BATTLE_FACTORY_CHECK
	ld hl, sBattleFactoryCheck
	jmp BattleFactory_WriteByte

BattleFactory_SaveOffers::
	ld de, sBattleFactoryOffers
BattleFactory_SaveParty:
	ld a, BANK(sBattleFactoryTeam)
	call OpenSRAM
	push de
	ld hl, wPartyCount
	ld bc, BATTLE_FACTORY_PARTY_DATA_LENGTH
	ld a, BANK(wPartyCount)
	call FarCopyWRAM
	pop hl
	newfarcall PackPartyImage
	jmp CloseSRAM

BattleFactory_LoadExchange::
; The exchange screen's teams: the offers in wOTPartyCount onward (garbage
; collection keeps their IDs), the rentals in the party, the round's
; exchanges so far in wFactoryNewMask and wFactoryGaveMask.
	call BattleFactory_LoadOffers
	ld hl, wPartyCount
	ld de, wOTPartyCount
	ld bc, wPartyMonNicknamesEnd - wPartyCount
	call CopyBytes
	call BattleFactory_LoadTeam
	ld a, BANK(sFactoryNewMask)
	call OpenSRAM
	ld a, [sFactoryNewMask]
	ld b, a
	ld a, [sFactoryGaveMask]
	ld c, a
	call CloseSRAM
	; a mask from an older layout must not lend swaps
	ld a, b
	or c
	and $ff ^ ((1 << PARTY_LENGTH) - 1)
	jr nz, .reset
	ld a, b
	newfarcall FactoryMenu_CountBits
	cp BATTLE_FACTORY_MAX_EXCHANGES + 1
	jr nc, .reset
	ld d, a
	ld a, c
	newfarcall FactoryMenu_CountBits
	cp d
	jr z, .store
.reset
	lb bc, 0, 0
.store
	ld a, b
	ld [wFactoryNewMask], a
	ld a, c
	ld [wFactoryGaveMask], a
	ret

BattleFactory_SaveExchange::
; The exchange screen's Yes to "Finished?": save both teams and the masks.
	call BattleFactory_SetRentalOTs
	farcall HealParty
	farcall MaximizePlayerPartyPP
	call BattleFactory_SaveTeam
	ld hl, wOTPartyCount
	ld de, wPartyCount
	ld bc, wPartyMonNicknamesEnd - wPartyCount
	call CopyBytes
	call BattleFactory_SaveOffers
	ld a, BANK(sFactoryNewMask)
	call OpenSRAM
	ld a, [wFactoryNewMask]
	ld [sFactoryNewMask], a
	ld a, [wFactoryGaveMask]
	ld [sFactoryGaveMask], a
	jmp CloseSRAM

BattleFactory_LoadTeam::
	ld hl, sBattleFactoryTeam
	jr BattleFactory_LoadParty

BattleFactory_LoadOffers::
	ld hl, sBattleFactoryOffers
BattleFactory_LoadParty:
	ld a, BANK(sBattleFactoryTeam)
	call OpenSRAM
	ld de, wPartyCount
	ld bc, BATTLE_FACTORY_PARTY_DATA_LENGTH
	ld a, BANK(wPartyCount)
	call FarCopyWRAM
	call CloseSRAM
	farjp UnpackPartyImage

BattleFactory_ReadByte::
; Read SRAM byte hl; preserve the other registers and WRAM bank.
	ld a, BANK(sBattleFactoryTeam)
	call OpenSRAM
	ld a, [hl]
	jmp CloseSRAM

BattleFactory_WriteByte::
; Write a to SRAM byte hl.
	push af
	ld a, BANK(sBattleFactoryTeam)
	call OpenSRAM
	pop af
	ld [hl], a
	jmp CloseSRAM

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

assert wOTPartyDataEnd - wOTPartyCount == wPartyMonNicknamesEnd - wPartyCount
