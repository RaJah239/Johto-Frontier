; Isolated storage target. No allocation, bank switching or interrupt mask.
; Caller owns source HL/BC and bank-5 scratch at $d542 (four LE bytes).
; CRC32 result is little endian there; HL/DE clobbered, BC becomes zero.
DEF STORAGE_CRC EQU $d542
StorageCRC32::
	ld a, $ff
	ld [STORAGE_CRC], a
	ld [STORAGE_CRC + 1], a
	ld [STORAGE_CRC + 2], a
	ld [STORAGE_CRC + 3], a
.byte
	ld a, b
	or c
	jr z, .finish
	ld a, [hli]
	push hl
	ld hl, STORAGE_CRC
	xor [hl]
	ld [hl], a
	ld d, 8
.bit
	ld hl, STORAGE_CRC + 3
	srl [hl]
	dec hl
	rr [hl]
	dec hl
	rr [hl]
	dec hl
	rr [hl]
	jr nc, .next
	ld a, [hl]
	xor $20
	ld [hli], a
	ld a, [hl]
	xor $83
	ld [hli], a
	ld a, [hl]
	xor $b8
	ld [hli], a
	ld a, [hl]
	xor $ed
	ld [hl], a
.next
	dec d
	jr nz, .bit
	pop hl
	dec bc
	jr .byte
.finish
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
	push hl
	ld de, $20
	add hl, de
	ld bc, $182e
	call StorageCRC32
	pop hl
	ld de, $10
	add hl, de
	ld de, STORAGE_CRC
	ld b, 4
.crc
	ld a, [de]
	cp [hl]
	jr nz, .invalid
	inc hl
	inc de
	dec b
	jr nz, .crc
	and a
	ret
.invalid_pop
	pop hl
.invalid
	scf
	ret
StorageHeaderPrefix:
	db $4a, $46, $31, $36, 1, 0, $4e, $18
