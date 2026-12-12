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

; HL=16 stack bytes owned by CommitD3 until it returns. Capture expected
; generation/epoch from WRAM and inherited Pool CRCs from the verified source,
; before writing the draft. Callbacks later reuse the two pointer aliases.
StorageV2_InitHeaderShadow:
	ld a, l
	ld [V2_HEADER_SHADOW_LO], a
	ld a, h
	ld [V2_HEADER_SHADOW_HI], a
	ld de, V2_PARITY + 8
	ld b, 8
.generation
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .generation
	ld a, [V2_DOM_D3_SEL]
	and 3
	jr z, .empty
	push hl
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld bc, 20
	add hl, bc
	pop de
	ld b, 8
.inherited
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .inherited
	ret
.empty
	ld b, 8
	xor a
.zero
	ld [hli], a
	dec b
	jr nz, .zero
	ret

; Current pool's trusted CRC shadow. Only used before the owner callback.
StorageV2_HeaderPoolPointer:
	ld a, [V2_STAGE + 58]
	add a
	add a
	add 8
	ld c, a
	ld b, 0
	ld a, [V2_HEADER_SHADOW_LO]
	ld l, a
	ld a, [V2_HEADER_SHADOW_HI]
	ld h, a
	add hl, bc
	ret

StorageV2_SaveIntendedPoolCRC:
	ld a, [V2_STREAM_MODE]
	bit 2, a
	ret z
	call StorageV2_HeaderPoolPointer
	ld de, V2_STAGE + 50
	ld b, 4
.copy
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .copy
	ret

; HL=16-byte intended shadow; DE=result. Build the complete expected header
; in 28 temporary stack bytes, including the final independently derived body
; CRC. Never rebaseline metadata from a possibly damaged unpublished draft.
StorageV2_IntendedHeaderCRC16:
	ld b, h
	ld c, l
	add sp, -28
	ld hl, sp + 0
	push bc
	ld de, V2_MagicD3
	ld b, 8
.magic
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .magic
	pop de
	ld b, 8
.generation
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .generation
FOR s3_header_byte, 0, 4
	ld a, [V2_BODY_CRC + s3_header_byte]
	cpl
	ld [hli], a
ENDR
	ld b, 8
.pools
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .pools
	ld hl, sp + 0
	ld bc, 28
	call PackedPC45_CRC16
	add sp, 28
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
	jmp StorageV2_XorBodyCRC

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
; STAGE holds intended bytes, PARITY captures old XOR new before writing.
; Hash that captured delta after readback; skip leading/trailing zero arithmetic.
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
	ld [V2_STAGE + 60], a ; pending unchanged bytes after the last differing chunk
	ld [V2_STAGE + 61], a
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
	ld a, b
	ld [V2_STAGE + 63], a ; whether this chunk differs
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
	jmp nz, .write_failed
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
	ld a, [V2_STAGE + 63]
	and a
	jr z, .unchanged_chunk
	push hl
	push bc
	; Hash only differing chunks, advancing across interior zero gaps algebraically.
	; Do this after write/readback so GF(2) scratch cannot alter intended bytes.
	ld hl, STORAGE_CRC
	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	inc hl
	or [hl]
	jr z, .feed_delta
	ld a, [V2_STAGE + 60]
	ld c, a
	ld a, [V2_STAGE + 61]
	ld b, a
	call StorageCRC32ShiftZeros
.feed_delta
	ld hl, V2_PARITY
	ld a, [V2_BOX_COUNT]
	ld c, a
	ld b, 0
	call StorageCRC32Update
	xor a
	ld [V2_STAGE + 60], a
	ld [V2_STAGE + 61], a
	pop bc
	ld hl, sV2CoreImageAParity - sV2CoreImageADirectory - V2_DIR_SIZE - 769 + V2_PARITY_SIZE
	add hl, bc
	ld a, l
	ld [V2_STAGE + 58], a
	ld a, h
	ld [V2_STAGE + 59], a ; tail after the last differing chunk
	pop hl
	jr .next_chunk
.unchanged_chunk
	ld a, [V2_STAGE + 60]
	ld e, a
	ld a, [V2_BOX_COUNT]
	add e
	ld [V2_STAGE + 60], a
	jr nc, .next_chunk
	ld a, [V2_STAGE + 61]
	inc a
	ld [V2_STAGE + 61], a
.next_chunk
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
	ld a, [V2_STAGE + 58]
	ld c, a
	ld a, [V2_STAGE + 59]
	ld b, a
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

; Scoped Core commits inherit all directory/mail/suffix/parity bytes. The
; active committed directory is the baseline, never the uncommitted W copy.
StorageV2_CopyScopedBodyTail:
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D3BankPtr
	ld e, a
	ld bc, sV2CoreImageADirectory - sV2CoreImageA
	add hl, bc
	ld a, l
	ld [V2_DST_SLOT], a
	ld a, h
	ld [V2_DST_SLOT + 1], a
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D3BankPtr
	ld d, a
	ld bc, sV2CoreImageADirectory - sV2CoreImageA
	add hl, bc
	ld bc, V2_CORE_IMAGE_SIZE - (sV2CoreImageADirectory - sV2CoreImageA)
	jmp StorageV2_CopySRAMBytes

; D2 has two small overwrite spans. Compare old and intended data in STAGE's
; two halves, then patch the verified source CRC. Metadata in PARITY is untouched.
StorageV2_D2WorkingDelta:
	ld a, [V2_DOM_D2_SEL]
	and 3
	jr z, .zero_old
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D2BankPtr
	ld [MBC3SRamBank], a
	ld de, V2_TF_HDR_SIZE + 856
	add hl, de
	ld de, V2_STAGE
	ld c, 32
.old
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .old
	jr .working
.zero_old
	ld hl, V2_STAGE
	ld c, 32
	xor a
.zero
	ld [hli], a
	dec c
	jr nz, .zero
.working
	ld a, BANK(sV2StorageFactoryControls)
	ld [MBC3SRamBank], a
	ld hl, sV2StorageFactoryControls
	ld de, V2_STAGE + 32
	ld c, 12
.controls
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .controls
	ld a, BANK(sV2StorageTower)
	ld [MBC3SRamBank], a
	ld hl, sV2StorageTower
	ld c, 20
.tower
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .tower
	ld bc, 32
	ld de, 8 ; inherited RNG and body epoch follow the working fields
	call StorageV2_D2PatchStage
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D2BankPtr
	ld [MBC3SRamBank], a
	ld de, V2_TF_HDR_SIZE + 856
	add hl, de
	ld de, V2_STAGE + 32
	ld c, 32
.write
	ld a, [de]
	call StorageV2_WriteCheckedHLI
	ret c
	inc de
	dec c
	jr nz, .write
	xor a
	ret

StorageV2_D2HeaderDelta:
	ld a, [V2_DOM_D2_SEL]
	and 3
	jr z, .zero_old
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D2BankPtr
	ld [MBC3SRamBank], a
	ld de, V2_STAGE
	ld c, 14
.old
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .old
	jr .new
.zero_old
	ld hl, V2_STAGE
	ld c, 14
	xor a
.zero
	ld [hli], a
	dec c
	jr nz, .zero
.new
	ld hl, V2_MagicD2
	ld de, V2_STAGE + 32
	ld c, 6
.magic
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .magic
	ld hl, V2_PARITY + 6
	ld c, 8
.metadata
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .metadata
	ld bc, 14
	ld de, V2_TF_BODY_SIZE
	; fall through to patch the header before the 896-byte body

; BC length <=32, DE trailing length; STAGE old, STAGE+32 intended new.
StorageV2_D2PatchStage:
	push de
	push bc
	ld hl, V2_STAGE
	ld de, V2_STAGE + 32
	ld b, 0
.xor
	ld a, [de]
	xor [hl]
	ld [hli], a
	or b
	ld b, a
	inc de
	dec c
	jr nz, .xor
	ld a, b
	and a
	pop bc
	jr z, .unchanged
	push bc
	xor a
FOR s2g_byte, 0, 4
	ld [STORAGE_CRC + s2g_byte], a
ENDR
	pop bc
	ld hl, V2_STAGE
	call StorageCRC32Update
	pop bc ; trailing length
	call StorageCRC32ShiftZeros
	jmp StorageV2_XorBodyCRC
.unchanged
	pop de
	ret
