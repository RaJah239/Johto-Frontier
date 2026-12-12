; Intended D3 body CRC derives from the fully verified source, with fixed-position
; GF(2) deltas for overwritten fields. Final SRAM readback remains independent.
; Reuses existing STAGE/PARITY scratch and legacy session bytes; no linked RAM.

StorageV2_XorBodyCRC:
FOR s2g_byte, 0, 4
	ld a, [STORAGE_CRC + s2g_byte]
	ld b, a
	ld a, [V2_BODY_CRC + s2g_byte]
	xor b
	ld [V2_BODY_CRC + s2g_byte], a
ENDR
	ret

; Append the XOR contribution of generated/old parity at its body position.
; STAGE+58 = pool (0: 45 trailing bytes, 1: no trailing bytes).
StorageV2_PatchParityCRC:
	ld hl, V2_PARITY
	ld c, V2_RECORD_SIZE
	xor a
.nonzero
	or [hl]
	inc hl
	dec c
	jr nz, .nonzero
	and a
	ret z ; zero record has a zero-init contribution of zero
	xor a
FOR s2g_byte, 0, 4
	ld [STORAGE_CRC + s2g_byte], a
ENDR
	ld hl, V2_PARITY
	ld bc, V2_RECORD_SIZE
	call StorageCRC32Update
	ld a, [V2_STAGE + 58]
	and a
	jr nz, .xor
	ld bc, V2_RECORD_SIZE
	call StorageCRC32ShiftZeros
.xor
	jr StorageV2_XorBodyCRC

; Only changed pool membership can alter its parity. Avoid hashing identical
; old/new parity in the common unchanged/directory-only path.
StorageV2_PrepareParityDelta:
	xor a
	ld [V2_STAGE + 59], a
	ld a, [V2_STAGE + 58]
	and a
	ld hl, V2_BITMAP
	ld c, V2_POOL0_BITMAP_BYTES
	jr z, .scan
	ld hl, V2_BITMAP + V2_POOL0_BITMAP_BYTES
	ld c, V2_POOL1_BITMAP_BYTES
.scan
	xor a
.loop
	or [hl]
	inc hl
	dec c
	jr nz, .loop
	and a
	ret z
	ld a, 1
	ld [V2_STAGE + 59], a
	ld a, [V2_STREAM_MODE]
	bit 1, a
	ret z
	jr StorageV2_PatchParityCRC

; Compare old committed directory/mail with intended W in 32-byte chunks.
; STAGE holds intended bytes, PARITY holds old XOR new. Accumulate the delta
; before writing, skip zero-prefix arithmetic, and read back every SRAM write.
; Save the caller's pending generation/epoch (PARITY+8..15) on the existing stack.
StorageV2_WriteWorkingBodyDelta:
	ld hl, V2_PARITY + 8
REPT 4
	ld c, [hl]
	inc hl
	ld b, [hl]
	inc hl
	push bc
ENDR
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D3BankPtr
	ld [V2_DOM_SCRATCH1], a ; target bank
	ld de, sV2CoreImageADirectory - sV2CoreImageA
	add hl, de
	ld a, l
	ld [V2_DST_SLOT], a
	ld a, h
	ld [V2_DST_SLOT + 1], a
	ld a, [V2_DOM_D3_SEL]
	and 3
	ld a, $ff
	jr z, .source_ready
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D3BankPtr
	ld [V2_DOM_SCRATCH0], a
	ld de, sV2CoreImageADirectory - sV2CoreImageA
	add hl, de
	ld a, l
	ld [V2_SRC_SLOT], a
	ld a, h
	ld [V2_SRC_SLOT + 1], a
	ld a, [V2_DOM_SCRATCH0]
.source_ready
	ld [V2_DOM_SCRATCH0], a ; $ff denotes the fresh image's zero baseline
	xor a
FOR s2g_byte, 0, 4
	ld [STORAGE_CRC + s2g_byte], a
ENDR
	ld hl, sV2StorageDirectory
	ld bc, V2_DIR_SIZE + 769
.chunk
	ld a, b
	and a
	ld a, 32
	jr nz, .length_ready
	ld a, c
	cp 32
	jr c, .length_ready
	ld a, 32
.length_ready
	ld [V2_BOX_COUNT], a
	push bc
	push hl ; working cursor
	ld c, a
	ld a, [V2_DOM_SCRATCH0]
	cp $ff
	jr z, .old_zero
	ld [MBC3SRamBank], a
	ld a, [V2_SRC_SLOT]
	ld l, a
	ld a, [V2_SRC_SLOT + 1]
	ld h, a
	ld de, V2_PARITY
.old_read
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .old_read
	ld a, l
	ld [V2_SRC_SLOT], a
	ld a, h
	ld [V2_SRC_SLOT + 1], a
	jr .read_new
.old_zero
	ld hl, V2_PARITY
	xor a
.zero
	ld [hli], a
	dec c
	jr nz, .zero
.read_new
	pop hl
	ld a, 1
	ld [MBC3SRamBank], a
	ld de, V2_STAGE
	ld a, [V2_BOX_COUNT]
	ld c, a
.new_read
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .new_read
	push hl ; working cursor after this chunk
	ld hl, V2_STAGE
	ld de, V2_PARITY
	ld a, [V2_BOX_COUNT]
	ld c, a
	ld b, 0
.delta
	ld a, [de]
	xor [hl]
	ld [de], a
	or b
	ld b, a
	inc hl
	inc de
	dec c
	jr nz, .delta
	ld hl, STORAGE_CRC
	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	inc hl
	or [hl]
	or b
	jr z, .write
	ld hl, V2_PARITY
	ld a, [V2_BOX_COUNT]
	ld c, a
	ld b, 0
	call StorageCRC32Update
.write
	ld a, [V2_DOM_SCRATCH1]
	ld [MBC3SRamBank], a
	ld a, [V2_DST_SLOT]
	ld e, a
	ld a, [V2_DST_SLOT + 1]
	ld d, a
	ld hl, V2_STAGE
	ld a, [V2_BOX_COUNT]
	ld c, a
.wr
	ld a, [hl]
	ld [de], a
	ld a, [de]
	cp [hl]
	jr nz, .write_failed
	inc hl
	inc de
	dec c
	jr nz, .wr
	ld a, e
	ld [V2_DST_SLOT], a
	ld a, d
	ld [V2_DST_SLOT + 1], a
	pop hl
	pop bc
	ld a, [V2_BOX_COUNT]
	ld e, a
	ld a, c
	sub e
	ld c, a
	jr nc, .remaining
	dec b
.remaining
	ld a, b
	or c
	jmp nz, .chunk
	ld hl, STORAGE_CRC
	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	inc hl
	or [hl]
	jr z, .success
	ld bc, sV2CoreImageAParity - sV2CoreImageADirectory - V2_DIR_SIZE - 769 + V2_PARITY_SIZE
	call StorageCRC32ShiftZeros ; position directory/mail before inherited suffix + parity
	call StorageV2_XorBodyCRC
.success
	xor a
	jr .restore_metadata
.write_failed
	pop hl
	pop bc
	ld a, V2_ERR_WRITE_VERIFY
	scf
.restore_metadata
	push af
	pop de
	ld hl, V2_PARITY + 15
REPT 4
	pop bc
	ld [hl], b
	dec hl
	ld [hl], c
	dec hl
ENDR
	push de
	pop af
	ld a, 1
	ld [MBC3SRamBank], a
	ret nc
	ld a, V2_ERR_WRITE_VERIFY
	ret
