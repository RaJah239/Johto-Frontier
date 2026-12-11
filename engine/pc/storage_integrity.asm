; Isolated storage target. No allocation, bank switching or interrupt mask.
; Caller owns source HL/BC and bank-5 scratch at $d542 (four LE bytes).
; CRC32 result is little endian there; HL/DE clobbered, BC becomes zero.
DEF STORAGE_CRC EQU $d542
StorageCRC32::
	call StorageCRC32Init
	call StorageCRC32Update
	jr StorageCRC32Finish
StorageCRC32Init::
	ld a, $ff
	ld [STORAGE_CRC], a
	ld [STORAGE_CRC + 1], a
	ld [STORAGE_CRC + 2], a
	ld [STORAGE_CRC + 3], a
	ret
; HL source, BC length. The running CRC lives in memory only between bytes
; of c1..c3; c0, the source pointer and the pass counters stay in registers.
; No stack use beyond one transient word, no interrupt mask. HL = source end,
; BC = 0, DE clobbered on return.
StorageCRC32Update::
	ld a, b
	or c
	ret z
	ld d, h
	ld e, l
	ld a, b
	inc c
	dec c
	jr z, .passes
	inc a
.passes
	push af
	ld a, [STORAGE_CRC]
	ld b, a
.byte
	ld a, [de]
	inc de
	xor b
	ld l, a
	ld h, HIGH(StorageCRC32Table)
	ld a, [STORAGE_CRC + 1]
	xor [hl]
	ld b, a
	inc h
	ld a, [STORAGE_CRC + 2]
	xor [hl]
	ld [STORAGE_CRC + 1], a
	inc h
	ld a, [STORAGE_CRC + 3]
	xor [hl]
	ld [STORAGE_CRC + 2], a
	inc h
	ld a, [hl]
	ld [STORAGE_CRC + 3], a
	dec c
	jr nz, .byte
	pop af
	dec a
	jr z, .done
	push af
	jr .byte
.done
	ld a, b
	ld [STORAGE_CRC], a
	ld b, c
	ld h, d
	ld l, e
	ret
StorageCRC32Finish::
	ld hl, STORAGE_CRC
	ld d, 4
.invert
	ld a, [hl]
	cpl
	ld [hli], a
	dec d
	jr nz, .invert
	ret

; CRC16/CCITT-FALSE, HL source, BC length -> DE result. Zero length = ffff.
StorageCRC16::
	ld de, $ffff
.byte
	ld a, b
	or c
	ret z
	ld a, [hli]
	xor d
	ld d, a
	push bc
	ld b, 8
.bit
	sla e
	rl d
	jr nc, .next
	ld a, d
	xor $10
	ld d, a
	ld a, e
	xor $21
	ld e, a
.next
	dec b
	jr nz, .bit
	pop bc
	dec bc
	jr .byte

; Envelope integrity only, NOT graph/record/owner validation. SRAM must
; already be open and selected by the exclusive caller, WRAM bank 5.
; HL = image base. No SRAM stores, banking or DI/EI. Registers clobbered.
; Carry set rejects. This cannot authorize gameplay load or reclamation.
StorageCheckEnvelope::
	ld b, $a5
	jr StorageCheckEnvelopeMarker
StorageCheckUncommittedEnvelope::
	ld b, 0
StorageCheckEnvelopeMarker:
	call StorageCheckHeaderCommon
	ret c
	push hl
	ld de, $20
	add hl, de
	ld bc, $182e
	call StorageCRC32
	pop hl
StorageCheckEnvelopeCRCBytes:
	ld de, $10
	add hl, de
	ld de, STORAGE_CRC
	ld b, 4
.crc
	ld a, [de]
	cp [hl]
	jr nz, StorageCheckHeaderCommon.invalid
	inc hl
	inc de
	dec b
	jr nz, .crc
	and a
	ret

; Verify an uncommitted 32-byte header (marker=0, prefix, schema, CRC16, guard)
; and read back its stored body CRC32 ($10..$13) against STORAGE_CRC already
; computed from the immutable body in SRAM during StorageSealDraft.
StorageCheckUncommittedHeader::
	ld b, 0
	call StorageCheckHeaderCommon
	ret c
	jr StorageCheckEnvelopeCRCBytes

; Verify a committed 32-byte header (marker=$a5, prefix, schema, CRC16, guard)
; without running the 6,190-byte body CRC32. Used only by warm incremental
; transactions that never re-hash unchanged bytes.
StorageCheckCommittedHeader::
	ld b, $a5
	jr StorageCheckHeaderCommon

; Preserves HL on success; clobbers A, BC, DE. Carry set on header mismatch.
StorageCheckHeaderCommon:
	push hl
	ld de, $1f
	add hl, de
	ld a, [hl]
	cp b
	pop hl
	jr nz, .invalid
	push hl
	ld de, StorageHeaderPrefix
	ld b, 8
.prefix
	ld a, [de]
	cp [hl]
	jr nz, .invalid_pop
	inc de
	inc hl
	dec b
	jr nz, .prefix
	ld de, 4
	add hl, de ; schema at offset 0c
	ld a, [hli]
	dec a
	jr nz, .invalid_pop
	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	jr nz, .invalid_pop
	pop hl
	push hl
	ld bc, $1c
	call StorageCRC16
	ld a, [hli]
	cp e
	jr nz, .invalid_pop
	ld a, [hli]
	cp d
	jr nz, .invalid_pop
	ld a, [hl]
	cp $5a
	jr nz, .invalid_pop
	pop hl
	and a
	ret
.invalid_pop
	pop hl
.invalid
	scf
	ret
StorageHeaderPrefix:
	db $4a, $46, $31, $36, 1, 0, $4e, $18

; Four aligned byte planes avoid a multiply and any banked table dispatch.
IF DEF(STORAGE_FIXED_SECTION)
	ds (-@) & $ff, 0
ELSE
	ALIGN 8
ENDC
StorageCRC32Table:
FOR storage_plane, 0, 4
FOR storage_index, 0, 256
	DEF storage_low = storage_index
	DEF storage_high = 0
	REPT 8
		IF storage_low & 1
			REDEF storage_low = ((storage_low >> 1) | ((storage_high & 1) << 15)) ^ $8320
			REDEF storage_high = (storage_high >> 1) ^ $edb8
		ELSE
			REDEF storage_low = (storage_low >> 1) | ((storage_high & 1) << 15)
			REDEF storage_high = storage_high >> 1
		ENDC
	ENDR
	IF storage_plane < 2
		db (storage_low >> (storage_plane * 8)) & $ff
	ELSE
		db (storage_high >> ((storage_plane - 2) * 8)) & $ff
	ENDC
	PURGE storage_low, storage_high
ENDR
ENDR

; A byte into an initialized (not finalized) CRC, preserving BC/DE/HL.
StorageCRC32Byte:
	push hl
	push de
	ld e, a
	ld a, [STORAGE_CRC]
	xor e
	ld l, a
	ld h, HIGH(StorageCRC32Table)
FOR storage_byte, 0, 3
	ld e, [hl]
	ld a, [STORAGE_CRC + storage_byte + 1]
	xor e
	ld [STORAGE_CRC + storage_byte], a
	inc h
ENDR
	ld a, [hl]
	ld [STORAGE_CRC + 3], a
	pop de
	pop hl
	ret

; XOR raw GF(2) CRC32 contribution of draft SRAM span [DE, DE+BC) into
; wStorageDraftCRC. DE = image offset ($20..$184d), BC = length.
StorageCRC32DraftSpanXor::
	ld a, b
	or c
	ret z
	push de
	push bc
	ld h, d
	ld l, e
	add hl, bc
	ld a, LOW($184e)
	sub l
	ld c, a
	ld a, HIGH($184e)
	sbc h
	ld b, a
	pop hl
	pop de
	push bc
	push hl
	call StorageOffsetPointer
	xor a
	ld [STORAGE_CRC], a
	ld [STORAGE_CRC + 1], a
	ld [STORAGE_CRC + 2], a
	ld [STORAGE_CRC + 3], a
	pop bc
	call StorageCRC32Update
	pop bc
	newfarcall StorageCRC32ShiftZeros
	ld hl, wStorageDraftCRC
	ld de, STORAGE_CRC
	ld b, 4
.xor_loop
	ld a, [de]
	xor [hl]
	ld [hli], a
	inc de
	dec b
	jr nz, .xor_loop
	ret
