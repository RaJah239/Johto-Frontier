; Dormant mainline adapters, same newfarcall / rIE=0 ABI as tables.asm.
; A = explicit owner (see SpeciesOwnerPointers), HL = ordinary global word.
; Never infer the owner from map/battle flags. Caller must root the result
; before another allocating call, including on a cache hit.
	index_api AcquireSpeciesHandle, _AcquireSpeciesHandle, 0
	index_api TryAcquireSpeciesHandle, _TryAcquireSpeciesHandle, 0
	index_api CollectSpeciesForOwner, _CollectSpeciesForOwner, 0
	index_api CheckSpeciesBinding, _CheckSpeciesBinding, 0
	index_api PinSpeciesHandle, _PinSpeciesHandle, 0
	index_api UnpinSpeciesHandle, _UnpinSpeciesHandle, 0

; Interruptible mainline only. The caller owns all roots and must not be
; in an ISR. No interrupt reads or writes the tables in this mode.
; Keep the original masked entry points for reset and exclusive contexts.
	index_api MainlineSpeciesIndex, .resolve, 0, SpeciesMainlineMode
.resolve
	call _GetPokemonIndexFromID
	jmp SpeciesCheckMembership
	index_api MainlineAcquireSpecies, _AcquireSpeciesHandle, 0, SpeciesMainlineMode
	index_api MainlineCollectSpecies, _CollectSpeciesForOwner, 0, SpeciesMainlineMode
	index_api MainlinePinSpecies, _PinSpeciesHandle, 0, SpeciesMainlineMode
	index_api MainlineUnpinSpecies, _UnpinSpeciesHandle, 0, SpeciesMainlineMode
	index_api MainlineBorrowSpecies, .borrow, 0, SpeciesMainlineMode
.borrow
	; Preflight a free pin before changing the table. Reserve no slot for
	; a failed request. No second mainline borrower can interleave.
	ld de, wPokemonIndexTableLockedEntries
	ld c, MON_TABLE_LOCKED_ENTRIES
.next
	ld a, [de]
	and a
	jr z, .available
	inc de
	dec c
	jr nz, .next
	jmp IndexFailure
.available
	push hl
	ld a, b
	call _AcquireSpeciesHandle
	pop hl
	jmp c, IndexFailure
	jmp _PinSpeciesHandle

; Z only for normal, hook-free VBlank0 with no bank-dependent transfers.
; LCDGeneric assumes bank 5. Never select a table bank under that handler.
; Check these same preconditions before dispatch from a banked caller.
SpeciesMainlineMode:
	ldh a, [rIE]
	and 1 << VBLANK
	jr z, .reject
	ldh a, [hVBlank]
	and a
	ret nz
	ldh a, [hVBlankHookFunction]
	and a
	ret nz
	ldh a, [hFunctionInstruction]
	cp RETI_INSTRUCTION
	ret nz
	ldh a, [hDMATransfer]
	and a
	ret nz
	ld a, [wRequested1bppSize]
	and a
	ret nz
	ld a, [wRequested2bppSize]
	and a
	ret nz
	ld a, [wLinkMode]
	and a
	ret nz
	ldh a, [rSC]
	and 1 << rSC_ON
	ret nz
	ldh a, [hSerialConnectionStatus]
	cp CONNECTION_NOT_ESTABLISHED
	ret
.reject
	inc a
	ret

; Selector is transient. The enclosing index_api clears the guard on return.
SpeciesSetOwner:
	and a
	jmp z, IndexFailure
	cp NUM_SPECIES_OWNERS + 1
	jmp nc, IndexFailure
	inc a
	ld [wIndexCollectionGuard], a
	and a
	ret

_CollectSpeciesForOwner:
	call SpeciesSetOwner
	ret c
	jmp _PokemonTableGarbageCollection

_AcquireSpeciesHandle:
	call SpeciesSetOwner
	ret c
	call SpeciesCheckMembership
	ret c
	jmp _CheckedGetPokemonIDFromIndex

; Same inputs and masking rules as AcquireSpeciesHandle, never collects.
; C + Z = rejected. C + NZ = no slot, leave the operation unpublished.
; Retain the stable word, collect with the then-current owner at a safe
; boundary and retry once. A hit still needs rooting before another call.
assert NUM_SPECIES_OWNERS + 1 < $80
_TryAcquireSpeciesHandle:
	call SpeciesSetOwner
	ret c
	call SpeciesCheckMembership
	ret c
	ld a, [wIndexCollectionGuard]
	set 7, a
	ld [wIndexCollectionGuard], a
	call _GetPokemonIDFromIndex
	ret nc
	ld hl, 0
	ld a, 1
	and a
	ld a, 0
	scf
	ret

; A = borrowed handle, HL = expected stable word. Never accept a freed
; handle or a reallocated slot with a different identity. No allocation.
_CheckSpeciesBinding:
	push af
	call SpeciesCheckMembership
	jr c, .invalid
	pop af
	ld d, h
	ld e, l
	ld b, a
	call _GetPokemonIndexFromID
	ld a, h
	cp d
	jmp nz, IndexFailure
	ld a, l
	cp e
	jmp nz, IndexFailure
	ld a, b
	and a
	ret
.invalid
	pop af
	jmp IndexFailure

; A/HL as for CheckSpeciesBinding. Return A = handle and HL = lock
; position. Each borrower gets its own pin, even for a shared handle.
_PinSpeciesHandle:
	call _CheckSpeciesBinding
	ret c
	ld hl, wPokemonIndexTableLockedEntries
	ld c, MON_TABLE_LOCKED_ENTRIES
	xor a
.next
	cp [hl]
	jr z, .found
	inc hl
	dec c
	jr nz, .next
	jmp IndexFailure
.found
	ld [hl], b ; checked handle
	ld a, MON_TABLE_LOCKED_ENTRIES
	sub c
	ld l, a
	ld h, 0
	ld a, b
	ret

; A and HL from PinSpeciesHandle. A mismatched release never clears a pin.
_UnpinSpeciesHandle:
	and a
	jmp z, IndexFailure
	ld b, a
	ld a, h
	and a
	jmp nz, IndexFailure
	ld a, l
	cp MON_TABLE_LOCKED_ENTRIES
	jmp nc, IndexFailure
	ld de, wPokemonIndexTableLockedEntries
	add hl, de
	ld a, b
	cp [hl]
	jmp nz, IndexFailure
	ld [hl], 0
	ret

; Ordinary roster only. The installed dense base-data runs define membership.
; The wire limit is independent of the number of installed records.
SpeciesCheckMembership:
	ld a, h
	cp 2
	jr c, .lookup
	jmp nz, IndexFailure
	ld a, l
	and a
	jmp nz, IndexFailure
.lookup
	push hl
	ld b, h
	ld c, l
	call GetSpeciesBaseDataPointer
	jr c, .bad
	and a
	jr z, .bad
	cp $80
	jr nc, .bad
	ld a, h
	cp $40
	jr c, .bad
	ld de, BASE_DATA_ROM_SIZE - 1
	add hl, de
	bit 7, h
	jr nz, .bad
	pop hl
	and a
	ret
.bad
	pop hl
	jmp IndexFailure

; Count every byte even when unused, duplicated or stale. $fe chains to
; common roots. $ff ends the scan. No stack data or unrelated union arms.
MACRO species_root
	index_roots \1, \2, \3
	REDEF species_visits = species_visits + \2
ENDM

DEF species_visits = 0
SpeciesCommonRoots::
	species_root wPartyMon1Species, 6, PARTYMON_STRUCT_LENGTH
	species_root wPartySpecies, 6, 1
	species_root wBreedMon1Species, 1, 1
	species_root wBreedMon2Species, 1, 1
	species_root wEggMonSpecies, 1, 1
	species_root wRoamMon1Species, 3, wRoamMon2 - wRoamMon1
	species_root wContestMonSpecies, 1, 1
	species_root wBugContestSecondPartySpecies, 1, 1
	species_root wPokepicWildSpecies, 1, 1
	species_root wCurSpecies, 1, 1
	species_root wCurPartySpecies, 1, 1
	species_root wTempMonSpecies, 1, 1
	species_root wBaseDexNo, 1, 1
	species_root wNamedObjectIndex, 1, 1 ; also wTempSpecies, wTempIconSpecies
	species_root wCurIcon, 1, 1
	species_root wFollowerSpecies, 1, 1
	species_root wScriptVar, 1, 1
	species_root wPrevDexEntry, 1, 1
	species_root wPokeAnimSpecies, 1, 1 ; derived SpeciesOrUnown can be a letter
	db $ff
DEF SPECIES_COMMON_VISITS EQU species_visits
assert wTempSpecies == wNamedObjectIndex && wTempIconSpecies == wNamedObjectIndex
assert wBillsPC_QuickIcon - wBillsPC_PartyList == 27
assert wBT_OTTempMon1Species + 5 * NICKNAMED_MON_STRUCT_LENGTH < wBT_OTTemp + BATTLE_TOWER_STRUCT_LENGTH
assert wBT_OTMon1Species + 5 * NICKNAMED_MON_STRUCT_LENGTH < wIndexInfrastructure

MACRO species_owner
	REDEF species_visits = SPECIES_COMMON_VISITS
SpeciesRoots\1::
ENDM

MACRO end_species_owner
	db $fe
	assert species_visits + MON_TABLE_LOCKED_ENTRIES + MON_TABLE_SAVED_RECENT_INDEXES + 1 <= MON_TABLE_ENTRIES
ENDM

MACRO species_ot
	species_root wOTPartySpecies, 6, 1
	species_root wOTPartyMon1Species, 6, PARTYMON_STRUCT_LENGTH
ENDM

MACRO species_battle
	species_root wBattleMonSpecies, 1, 1
	species_root wEnemyMonSpecies, 1, 1
	species_root wWildMon, 1, 1
	species_root wTempWildMonSpecies, 1, 1
	species_root wTempBattleMonSpecies, 1, 1
	species_root wTempEnemyMonSpecies, 1, 1
	species_root wMSimMoveWinsVs, 1, 1
	species_root wAILastWinsVs, 1, 1
	species_root wAISwitchedVs, 1, 1
	species_root wAIProtectMon, 1, 1
	species_root wMSimSavedStruct, 1, 1
	species_root wMSimSavedPlayerMon, 1, 1
ENDM

MACRO species_buffer
	species_root wBufferMonSpecies, 1, 1
	species_root wBufferMonAltSpecies, 1, 1
ENDM

MACRO species_owner_pointer
	assert @ - SpeciesOwnerPointers == (\1 - 1) * 2
	dw SpeciesRoots\2
ENDM

SpeciesOwnerPointers::
	species_owner_pointer SPECIES_OWNER_FIELD, Field
	species_owner_pointer SPECIES_OWNER_PC, PC
	species_owner_pointer SPECIES_OWNER_DEX, Dex
	species_owner_pointer SPECIES_OWNER_BATTLE, Battle
	species_owner_pointer SPECIES_OWNER_FACILITY, Facility
	species_owner_pointer SPECIES_OWNER_LINK, Link
	species_owner_pointer SPECIES_OWNER_HALL, Hall
	species_owner_pointer SPECIES_OWNER_CONTEST, Contest
	species_owner_pointer SPECIES_OWNER_MAIL, Mail
	species_owner_pointer SPECIES_OWNER_ODDEGG, OddEgg
	species_owner_pointer SPECIES_OWNER_CAPTURE, Capture
	species_owner_pointer SPECIES_OWNER_PALETTE, Palette
	species_owner_pointer SPECIES_OWNER_TUTORIAL, Tutorial
	species_owner_pointer SPECIES_OWNER_PREVIEW, Preview
	assert @ - SpeciesOwnerPointers == NUM_SPECIES_OWNERS * 2

	species_owner Field
	species_root wTempWildMonSpecies, 1, 1
	species_root wOverworldMoveSpecies, 1, 1
	species_root wEvolutionOldSpecies, 1, 1
	species_root wEvolutionNewSpecies, 1, 1
	species_root wTempEnemyMonSpecies, 1, 1
	species_root wTempBattleMonSpecies, 1, 1
	end_species_owner

	species_owner PC
	species_root wBillsPC_PartyList, 28, 1
	species_buffer
	end_species_owner

	species_owner Dex
	species_root wDexGridCellMon, 15, 1
	species_root wDexGridSpecies, 1, 1
	species_root wDexGridCellSpecies, 1, 1
	species_root wPrevDexEntryBackup, 1, 1
	end_species_owner

	species_owner Battle
	species_ot
	species_battle
	species_root wBT_OTMon1Species, 6, NICKNAMED_MON_STRUCT_LENGTH
	end_species_owner

	species_owner Facility
	species_ot
	species_root wBT_OTMon1Species, 6, NICKNAMED_MON_STRUCT_LENGTH
	species_root wBT_OTTempMon1Species, 6, NICKNAMED_MON_STRUCT_LENGTH
	end_species_owner

	species_owner Link
	species_ot
	species_root wLinkPartySpecies, 6, 1
	species_root wLinkPlayerPartyMon1Species, 6, PARTYMON_STRUCT_LENGTH
	species_root wPlayerTrademonSpecies, 1, 1
	species_root wOTTrademonSpecies, 1, 1
	species_root wLinkTradeSendmonSpecies, 2, 1
	end_species_owner

	species_owner Hall
	species_root wHallOfFamePokemonListMon1Species, 6, HOF_MON_LENGTH
	species_root wHallOfFameTempMon1Species, 6, HOF_MON_LENGTH
	end_species_owner

	species_owner Contest
	species_root wBugContestFirstPlaceMon, 4, wBugContestSecondPlaceMon - wBugContestFirstPlaceMon
	species_root wTempEnemyMonSpecies, 1, 1
	end_species_owner

	species_owner Mail
	species_root wTempMailSpecies, 1, 1
	end_species_owner

	species_owner OddEgg
	species_root wOddEggSpecies, 1, 1
	end_species_owner

	species_owner Capture
	species_ot
	species_battle
	species_buffer
	end_species_owner

	species_owner Palette
	species_root wDebugColorCurMon, 1, 1
	species_root wTempEnemyMonSpecies, 1, 1
	end_species_owner

	species_owner Tutorial
	species_battle
	end_species_owner

	species_owner Preview
	species_buffer
	species_root wTempEnemyMonSpecies, 1, 1
	species_root wTempBattleMonSpecies, 1, 1
	end_species_owner
