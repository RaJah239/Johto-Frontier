; One checked PC edit. BC is a zero-based visible slot (0..319), stage
; d4a7 contains an encoded record. A freshly built allocation map owns
; all committed/working references. Enter SRAM bank1 enabled, WRAM5.
; No source media or pointer is overwritten before complete validation.
; Caller publishes party/mail changes only after success. No concurrent
; directory reader/ISR or storage reentry may observe the two-byte handoff.
StorageCOWPutRecord::
	ld a, b
	cp 1
	jr c, .bounds
	jmp nz, .bad
	ld a, c
	cp 64
	jmp nc, .bad
.bounds
	push bc
	ld hl, STORAGE_STAGE
	call PackedPC_Decode
	jmp c, .invalid
	call StorageCheckStagedPCIdentities
	jmp c, .invalid
	ld hl, STORAGE_STAGE
	call PackedPC_Encode
	jmp c, .invalid
	call StorageReserveCOWEntry
	jr c, .invalid
	ld [STORAGE_POOL_SLOT], a
	ld a, e
	ld [STORAGE_POOL_BIT], a
	add 2
	ld [MBC3SRamBank], a
	call StoragePoolRecordPointer
	ld de, STORAGE_STAGE
	ld b, 47
.copy
	ld a, [de]
.write_record
	ld [hli], a
	inc de
	dec b
	jr nz, .copy
.verify_record
	call StoragePoolRecordPointer
	ld de, STORAGE_STAGE
	ld b, 47
.verify
	ld a, [de]
	cp [hl]
	jr nz, .failed_write
	inc de
	inc hl
	dec b
	jr nz, .verify
	ld a, 1
	ld [MBC3SRamBank], a
	pop bc
	call StorageWorkingSlotPointer
	; DE is the remainder within its box, HL points to its entry byte.
	push hl
	push de
	ld a, [STORAGE_CANDIDATE]
.publish_entry
	ld [hl], a
	pop de
	pop hl
	ld a, e
	ld c, a
	and 7
	ld e, a
	ld d, 0
	push hl
	ld hl, StorageReferenceBits
	add hl, de
	ld b, [hl]
	pop hl
	ld a, c
	ld e, a
	ld d, 0
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a ; box base
	ld a, c
	srl a
	srl a
	srl a
	add 20
	ld e, a
	add hl, de
	ld a, b
	cpl
	and [hl]
	ld c, a
	ld a, [STORAGE_TRIAL]
	and a
	ld a, c
	jr z, .selector
	or b
.selector
.publish_selector
	ld [hl], a
	ld a, [STORAGE_TRIAL]
	ld e, a
	ld a, [STORAGE_CANDIDATE]
	and a
	ret
.failed_write
	ld a, 1
	ld [MBC3SRamBank], a
	call StorageReleaseCOWReservation
.invalid
	pop bc
.bad
	scf
	ret

; BC=virtual slot -> HL=entry byte, DE=slot within box. Bounds checked.
StorageWorkingSlotPointer:
	ld h, b
	ld l, c
	ld c, 0
.divide
	ld a, h
	and a
	jr nz, .subtract
	ld a, l
	cp 20
	jr c, .remainder
.subtract
	ld a, l
	sub 20
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	inc c
	jr .divide
.remainder
	ld e, l
	ld d, 0
	push de
	ld l, c
	ld h, 0
	ld b, h
REPT 5
	add hl, hl
ENDR
	add hl, bc
	ld bc, $b84e
	add hl, bc
	pop de
	add hl, de
	ret

; Only the fresh, still-unpublished pair in CANDIDATE/TRIAL may be freed.
StorageReleaseCOWReservation:
	ld a, [STORAGE_CANDIDATE]
	dec a
	ld c, a
	and 7
	ld l, a
	ld h, 0
	ld de, StorageReferenceBits
	add hl, de
	ld b, [hl]
	ld a, c
	srl a
	srl a
	srl a
	ld e, a
	ld d, 0
	ld hl, STORAGE_ALLOCATION
	add hl, de
	ld a, [STORAGE_TRIAL]
	and a
	jr z, .clear
	ld de, 22
	add hl, de
.clear
	ld a, 2
	ldh [rSVBK], a
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	ld a, 5
	ldh [rSVBK], a
	ret
