; Read-only single-erasure candidate proof. No media is repaired in place.
; A selected image bank, HL image base, E pool bit, C candidate entry.
; Exclusive WRAM5/SRAM; output is a verified encoded candidate at d4a7.
; Checks envelope, reference graph, reconstructed codec, full pool CRC
; and parity. Whole-owner/membership validation is an enclosing gate.
DEF STORAGE_CANDIDATE EQU $d553
DEF STORAGE_TRIAL EQU $d554
DEF STORAGE_SOLUTIONS EQU $d555
DEF STORAGE_WINNER EQU $d556

StorageRecoverPoolCandidate::
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_SOURCE], a
	ld a, e
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_POOL_BIT], a
	ld a, c
	and a
	jmp z, StorageReferenceFailure
	cp 175
	jmp nc, StorageReferenceFailure
	ld [STORAGE_CANDIDATE], a
	ld a, l
	ld [STORAGE_SOURCE_PTR], a
	ld a, h
	ld [STORAGE_SOURCE_PTR + 1], a
	call StorageCheckEnvelope
	ret c
	call StorageSourcePointer
	ld de, $e1c
	add hl, de
	call StorageCheckReferences
	ret c
StorageVerifyCandidate:
	call StorageReconstructCandidate
	ret c
	call StorageScanVirtualPool
	jmp StorageComparePoolIntegrity

StorageReconstructCandidate:
	ld a, [STORAGE_CANDIDATE]
	ld [STORAGE_POOL_SLOT], a
	call StoragePoolSlotMarked
	jmp z, StorageReferenceFailure
	call StorageSourcePointer
	ld de, $17f0
	add hl, de
	ld a, [STORAGE_POOL_BIT]
	and a
	jr z, .parity
	ld de, 47
	add hl, de
.parity
	ld de, STORAGE_STAGE
	ld b, 47
.initial
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .initial
	ld a, 1
	ld [STORAGE_POOL_SLOT], a
.next
	ld a, [STORAGE_CANDIDATE]
	ld b, a
	ld a, [STORAGE_POOL_SLOT]
	cp b
	jr z, .advance
	call StoragePoolSlotMarked
	jr z, .advance
	ld a, [STORAGE_POOL_BIT]
	add 2
	ld [MBC3SRamBank], a
	call StoragePoolRecordPointer
	ld de, STORAGE_STAGE
	ld b, 47
.xor
	ld a, [hli]
	ld c, a
	ld a, [de]
	xor c
	ld [de], a
	inc de
	dec b
	jr nz, .xor
.advance
	ld hl, STORAGE_POOL_SLOT
	inc [hl]
	ld a, [hl]
	cp 175
	jr c, .next
	ld a, [STORAGE_SOURCE]
	ld [MBC3SRamBank], a
	ld hl, STORAGE_STAGE
	call PackedPC_Decode
	ret c
	call StorageCheckStagedPCIdentities
	ret c
	ld hl, STORAGE_STAGE
	call PackedPC_Encode
	ret

StorageScanVirtualPool:
	ld hl, STORAGE_PARITY
	ld b, 47
	xor a
.clear
	ld [hli], a
	dec b
	jr nz, .clear
	call StorageCRC32Init
	ld a, 1
	ld [STORAGE_POOL_SLOT], a
.next
	call StoragePoolSlotMarked
	jr z, .advance
	ld a, [STORAGE_POOL_BIT]
	add 2
	ld [MBC3SRamBank], a
	call StoragePoolRecordPointer
	ld a, [STORAGE_CANDIDATE]
	ld b, a
	ld a, [STORAGE_POOL_SLOT]
	cp b
	jr nz, .record
	ld hl, STORAGE_STAGE
.record
	ld a, [STORAGE_POOL_SLOT]
	call StorageCRC32Byte
	ld de, STORAGE_PARITY
	ld c, 47
.byte
	ld a, [hli]
	ld b, a
	ld a, [de]
	xor b
	ld [de], a
	ld a, b
	call StorageCRC32Byte
	inc de
	dec c
	jr nz, .byte
.advance
	ld hl, STORAGE_POOL_SLOT
	inc [hl]
	ld a, [hl]
	cp 175
	jr c, .next
	call StorageCRC32Finish
	ld a, [STORAGE_SOURCE]
	ld [MBC3SRamBank], a
	and a
	ret

; Search each referenced erasure at most once. Source envelope/graph must
; already be validated, SOURCE/PTR and POOL_BIT identify the frozen image.
; On success A is its uniquely verified entry, stage contains encoded data.
; No SRAM store. Materializing the winning recipe is not a second trial.
StorageRecoverPoolUnique::
	xor a
	ld [STORAGE_SOLUTIONS], a
	ld a, 1
	ld [STORAGE_TRIAL], a
.trial
	ld [STORAGE_POOL_SLOT], a
	ld [STORAGE_CANDIDATE], a
	call StoragePoolSlotMarked
	jr z, .advance
	call StorageVerifyCandidate
	jr c, .advance
	ld hl, STORAGE_SOLUTIONS
	inc [hl]
	ld a, [hl]
	cp 2
	jmp nc, StorageReferenceFailure
	ld a, [STORAGE_TRIAL]
	ld [STORAGE_WINNER], a
.advance
	ld hl, STORAGE_TRIAL
	inc [hl]
	ld a, [hl]
	cp 175
	jr c, .trial
	ld a, [STORAGE_SOLUTIONS]
	and a
	jmp z, StorageReferenceFailure
	ld a, [STORAGE_WINNER]
	ld [STORAGE_CANDIDATE], a
	call StorageReconstructCandidate
	ret c
	; Preserve the winning encoded record in the other approved 47-byte
	; buffer while the normal codec checks every virtual pool member.
	ld hl, STORAGE_STAGE
	ld de, STORAGE_PARITY
	ld b, 47
.preserve
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .preserve
	ld a, [STORAGE_POOL_BIT]
	ld e, a
	ld a, [STORAGE_SOURCE]
	call StorageScanRecoveredPool
	ret c
	call StorageSourcePointer
	ld de, $14
	add hl, de
	ld a, [STORAGE_POOL_BIT]
	and a
	jr z, .compare
	ld de, 4
	add hl, de
.compare
	ld de, STORAGE_CRC
	ld b, 4
.crc
	ld a, [de]
	cp [hl]
	jmp nz, StorageReferenceFailure
	inc hl
	inc de
	dec b
	jr nz, .crc
	ld hl, STORAGE_PARITY
	ld de, STORAGE_STAGE
	ld b, 47
.restore
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .restore
	ld a, [STORAGE_WINNER]
	and a
	ret
