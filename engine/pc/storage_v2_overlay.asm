; Full-game serializers stage intended bytes in V2_STAGE, then stream their
; old XOR intended contribution before checked writing to an unpublished D3.
; Begin/Chunk/Finish operate on ONE contiguous span in increasing order.
; Caller owns WRAM5, SRAM enable and the prepared draft's V2_BODY_CRC.
; Do not call a CRC32-using routine between Begin and Finish. No linked RAM.
; Directory/mail must be updated through W before pool integrity is prepared.

StorageV2_CoreOverlayBegin::
	call StorageV2_CheckCoreOverlayTarget
	ret c
	xor a
FOR s3_byte, 0, 4
	ld [STORAGE_CRC + s3_byte], a
ENDR
	ret

; DE = image-relative offset, BC = length 1..32; V2_STAGE holds intended bytes.
; Body prefix and Hall/Link/Crystal only. Every call rechecks target ownership,
; marker and bounds BEFORE stores. Clobbers registers; restores SRAM bank 1.
StorageV2_CoreOverlayChunk::
	ld a, b
	and a
	jr nz, .bad
	ld a, c
	and a
	jr z, .bad
	cp 33
	jr nc, .bad
	call StorageV2_CheckCoreOverlayRange
	jr c, .bad
	push bc
	call StorageV2_CheckCoreOverlayTarget
	jr c, .target_failed
	add hl, de
	push hl ; target start
	ld de, V2_PARITY
	ld b, c
.old
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .old
	ld hl, V2_STAGE
	ld de, V2_PARITY
	ld b, c
.delta
	ld a, [de]
	xor [hl]
	ld [de], a
	inc de
	inc hl
	dec b
	jr nz, .delta
	ld hl, V2_PARITY ; CRCUpdate doesn't use STAGE scratch
	call StorageCRC32Update
	pop de
	pop bc
	ld hl, V2_STAGE
.write
	ld a, [hl]
	ld [de], a
	ld a, [de]
	cp [hl]
	jr nz, .write_failed
	inc hl
	inc de
	dec c
	jr nz, .write
	xor a
	jr .restore_bank
.target_failed
	pop bc
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	jr .restore_bank
.write_failed
	ld a, V2_ERR_WRITE_VERIFY
	scf
.restore_bank
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, b
	ret

; BC = bytes following the complete streamed span in the D3 body.
; Finish after all chunks succeed, before the next Begin or final seal.
StorageV2_CoreOverlayFinish::
	call StorageCRC32ShiftZeros
	jmp StorageV2_XorBodyCRC

; DE=image-relative span start, BC=nonzero length. Preserve BC/DE, clobber HL.
StorageV2_CheckCoreOverlayRange:
	ld a, b
	or c
	jr z, .bad
	ld a, d
	and a
	jr nz, .body
	ld a, e
	cp V2_CORE_HDR_SIZE
	jr c, .bad
.body
	ld h, d
	ld l, e
	add hl, bc
	jr c, .bad
	ld a, l
	sub LOW(sV2CoreImageAParity - sV2CoreImageA + 1)
	ld a, h
	sbc HIGH(sV2CoreImageAParity - sV2CoreImageA + 1)
	jr nc, .bad
	ld a, l
	sub LOW(sV2CoreImageADirectory - sV2CoreImageA + 1)
	ld a, h
	sbc HIGH(sV2CoreImageADirectory - sV2CoreImageA + 1)
	jr c, .ok
	ld a, e
	sub LOW(sV2CoreImageADirectory - sV2CoreImageA + V2_DIR_SIZE + 769)
	ld a, d
	sbc HIGH(sV2CoreImageADirectory - sV2CoreImageA + V2_DIR_SIZE + 769)
	jr c, .bad
.ok
	xor a
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; Preserve BC/DE. Candidate is 0=A/1=B, distinct from active committed image.
; Return HL=draft base, SRAM selected; failures leave bank 1, no stores.
StorageV2_CheckCoreOverlayTarget:
	ld a, [V2_CANDIDATE_ENTRY]
	cp 2
	jr nc, .bad
	push bc
	ld c, a
	ld a, [V2_DOM_D3_SEL]
	and 3
	jr z, .marker
	ld a, [V2_DOM_D3_SEL]
	rlca
	and 1
	cp c
	jr z, .bad_pop
.marker
	ld a, c
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	push hl
	push de
	ld de, 31
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	and a
	pop bc
	ret z
	jr .bad
.bad_pop
	pop bc
.bad
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, V2_ERR_UNAVAILABLE
	scf
	ret
