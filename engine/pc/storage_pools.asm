; Per-image bitmap has already passed StorageCheckReferences. SRAM is
; enabled, A is its selected image bank, E is pool bit (0/1). Exclusive
; WRAM5 scratch. Scan immutable referenced records in physical order.
; Output: finalized CRC32 at d542, XOR parity at d4e7. Structural codec
; failure or uninstalled identity rejects; caller still admits owner metadata.
; No SRAM stores. Restore selected image bank on success or failure.
DEF STORAGE_PARITY EQU $d4e7
DEF STORAGE_STAGE EQU $d4a7
DEF STORAGE_POOL_SLOT EQU $d551
DEF STORAGE_POOL_BIT EQU $d552
DEF STORAGE_SCAN_RECOVERED EQU $d557

StorageScanPool::
	ld b, a
	xor a
	ld [STORAGE_SCAN_RECOVERED], a
	ld a, b
	jr StorageScanPoolCommon
StorageScanRecoveredPool:
	ld b, a
	ld a, 1
	ld [STORAGE_SCAN_RECOVERED], a
	ld a, b
StorageScanPoolCommon:
	cp 2
	jr nc, StorageReferenceFailure
	ld [STORAGE_SOURCE], a
	ld a, e
	cp 2
	jr nc, StorageReferenceFailure
	ld [STORAGE_POOL_BIT], a
	ld a, [STORAGE_SCAN_RECOVERED]
	and a
	jr nz, .begin
	ld hl, STORAGE_PARITY
	ld b, 47
	xor a
.clear
	ld [hli], a
	dec b
	jr nz, .clear
.begin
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
	ld a, [STORAGE_SCAN_RECOVERED]
	and a
	jr z, .source
	ld a, [STORAGE_CANDIDATE]
	ld b, a
	ld a, [STORAGE_POOL_SLOT]
	cp b
	jr nz, .source
	ld hl, STORAGE_PARITY
.source
	ld de, STORAGE_STAGE
	ld b, 47
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copy
	ld a, [STORAGE_POOL_SLOT]
	ld [STORAGE_STAGE + 63], a
	ld hl, STORAGE_STAGE + 63
	ld bc, 1
	call StorageCRC32Update
	ld hl, STORAGE_STAGE
	ld bc, 47
	call StorageCRC32Update
	ld a, [STORAGE_SCAN_RECOVERED]
	and a
	jr nz, .decode
	ld hl, STORAGE_PARITY
	ld de, STORAGE_STAGE
	ld b, 47
.xor
	ld a, [de]
	xor [hl]
	ld [hli], a
	inc de
	dec b
	jr nz, .xor
.decode
	ld hl, STORAGE_STAGE
	call PackedPC_ValidateStaged
	jr c, .failure
	call StorageCheckStagedPCIdentities
	jr c, .failure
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
.failure
	ld a, [STORAGE_SOURCE]
	ld [MBC3SRamBank], a
	scf
	ret

StoragePoolRecordPointer:
	ld a, [STORAGE_POOL_SLOT]
	dec a
	ld l, a
	ld h, 0
	ld e, a
	ld d, h
	; 47*n = 48*n - n. Bounded arithmetic, not n address additions for
	; every record in every erasure trial. Internal callers clobber BC/DE.
REPT 4
	add hl, hl
ENDR
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	ld de, $a000
	add hl, de
	ret

StoragePoolSlotMarked:
	ld a, [STORAGE_POOL_SLOT]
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
	ld c, a
	ld hl, STORAGE_BITMAP
	ld a, [STORAGE_POOL_BIT]
	and a
	jr z, .first
	ld de, 22
	add hl, de
.first
	ld e, c
	ld d, 0
	add hl, de
	ld a, [hl]
	and b
	ret

; Compare a completed pool scan with its image's stored CRC and parity.
; SOURCE_PTR identifies the image; source bank is selected. No SRAM writes.
StorageComparePoolIntegrity:
	call StorageSourcePointer
	ld de, $14
	add hl, de
	ld a, [STORAGE_POOL_BIT]
	and a
	jr z, .crc
	ld de, 4
	add hl, de
.crc
	ld de, STORAGE_CRC
	ld b, 4
.crc_byte
	ld a, [de]
	cp [hl]
	jr nz, .bad
	inc hl
	inc de
	dec b
	jr nz, .crc_byte
	call StorageSourcePointer
	ld de, $17f0
	add hl, de
	ld a, [STORAGE_POOL_BIT]
	and a
	jr z, .parity
	ld de, 47
	add hl, de
.parity
	ld de, STORAGE_PARITY
	ld b, 47
.parity_byte
	ld a, [de]
	cp [hl]
	jr nz, .bad
	inc hl
	inc de
	dec b
	jr nz, .parity_byte
	and a
	ret
.bad
	scf
	ret

StorageSourcePointer:
	ld a, [STORAGE_SOURCE_PTR]
	ld l, a
	ld a, [STORAGE_SOURCE_PTR + 1]
	ld h, a
	ret

; PC integrity only. Does not admit other owners or directory names/themes.
; A = selected image bank 0/1, HL = its base; WRAM5/SRAM owned by caller.
StorageCheckPCIntegrity::
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_SOURCE], a
	ld a, l
	ld [STORAGE_SOURCE_PTR], a
	ld a, h
	ld [STORAGE_SOURCE_PTR + 1], a
	call StorageCheckEnvelope
	ret c
StorageCheckPCPayload:
	call StorageSourcePointer
	ld de, $e1c
	add hl, de
	call StorageCheckReferences
	ret c
	ld e, 0
.pool
	ld a, [STORAGE_SOURCE]
	call StorageScanPool
	ret c
	call StorageComparePoolIntegrity
	ret c
	ld a, [STORAGE_POOL_BIT]
	and a
	ret nz
	ld e, 1
	jr .pool
