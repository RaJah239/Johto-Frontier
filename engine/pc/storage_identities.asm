; Nonallocating storage identity adapters. These are isolated-only; the
; normal release still uses static IDs. An owner freezes its live fields
; and table for the entire capture. No ISR may use the shared stage.
IF !DEF(STORAGE_OWNER_MODE)
DEF STORAGE_OWNER_MODE EQU $d54f ; 0 static byte species, 1 frozen mapped IDs
ENDC
IF DEF(DYNAMIC_SPECIES)
DEF STORAGE_LIVE_MAPPED EQU 1 ; the dynamic build's live cells are handles
ENDC

; The predicate lives in the dormant index bank in production. Both helpers
; preserve the stable carry/A/HL failure contract of IndexFailure.
IF DEF(STORAGE_MAPPED_IDS)
StorageMemberCheck:
	jr SpeciesCheckMembership
ELSE
StorageMemberCheck:
	ld a, h
	and a
	jr nz, .far
	ld a, l
	and a
	jr z, .far
	cp NUM_POKEMON + 1
	jr nc, .far
	and a
	ret
.far
	farjp SpeciesCheckMembership
ENDC
; A live byte -> HL stable species/empty/egg/end word. BC/DE and banks
; preserved. Callers decide which contextual sentinels are legal.
StorageResolveSpeciesID::
	push bc
	push de
	ld c, a
	ld a, [STORAGE_OWNER_MODE]
	cp 2
	jr nc, .bad
	ld b, a
	ld a, c
	and a
	jr z, .empty
	cp EGG
	jr z, .egg
	cp $ff
	jr z, .end
	ld a, b
	and a
	jr nz, .mapped
	ld l, c
	ld h, 0
	jr .ordinary
.mapped
IF DEF(STORAGE_MAPPED_IDS) || DEF(STORAGE_LIVE_MAPPED)
	ld a, c
	cp MON_TABLE_ENTRIES + 1
	jr nc, .bad
	ldh a, [rSVBK]
	push af
	ld a, 3
	ldh [rSVBK], a
	ld a, [wIndexActiveTables]
	cp INDEX_TABLES_READY
	jr nz, .bank_bad
	ld a, [wIndexCollectionGuard]
	and a
	jr nz, .bank_bad
	ld a, c
	call StorageLoadMappedSpecies
	pop af
	ldh [rSVBK], a
ELSE
	jr .bad ; production gameplay IDs are static until activation is approved
ENDC
.ordinary
	call StorageMemberCheck
	jr c, .bad
	jr .success
.empty
	ld hl, 0
	jr .success
.egg
	ld hl, $fffe
	jr .success
.end
	ld hl, $ffff
.success
	xor a
	jr .done
.bank_bad
	pop af
	ldh [rSVBK], a
.bad
	ld hl, 0
	xor a
	scf
.done
	pop de
	pop bc
	ret

IF DEF(STORAGE_MAPPED_IDS) || DEF(STORAGE_LIVE_MAPPED)
StorageLoadMappedSpecies:
	___conversion_table_load wPokemonIndexTable, MON_TABLE
ENDC

StorageIndexFailure:
	ld hl, 0
	xor a
	scf
	ret

; Static live move IDs retain their global values in format 1. The wire
; codec keeps 12-bit packing; uninstalled future moves are not admitted.
StorageCheckMoveWord:
IF DEF(DYNAMIC_MOVES)
	; 0 (absent) and 1..NUM_ATTACKS are always installed in ROM; defer extended
	; words and out-of-range checks to GetMoveWordInstalled.
	ld a, h
	and a
	jr nz, .extended
	ld a, l
	cp NUM_ATTACKS + 1
	jr nc, .extended
	and a
	ret
.extended
	push hl
	newfarcall GetMoveWordInstalled
	pop hl
	jr c, StorageIndexFailure
	and a
	ret
ENDC
	ld a, h
	and a
	jr nz, StorageIndexFailure
	ld a, l
	cp NUM_ATTACKS + 1
	jr nc, StorageIndexFailure
	and a
	ret

StorageCheckStagedPCIdentities:
	ld a, [STORAGE_STAGE + 47]
	ld l, a
	ld a, [STORAGE_STAGE + 48]
	ld h, a
	call StorageMemberCheck
	ret c
FOR storage_identity_slot, 0, 4
	ld a, [STORAGE_STAGE + 49 + storage_identity_slot * 2]
	ld l, a
	ld a, [STORAGE_STAGE + 50 + storage_identity_slot * 2]
	ld h, a
	call StorageCheckMoveWord
	ret c
ENDR
	xor a
	ret
