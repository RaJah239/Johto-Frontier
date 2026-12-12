; Full-game serializers stage intended bytes in V2_STAGE, then stream their
; old XOR intended contribution before checked writing to an unpublished D3.
; Begin/Chunk/Finish operate on ONE contiguous span in increasing order.
; Caller owns WRAM5, SRAM enable and the prepared draft's V2_BODY_CRC.
; Do not call a CRC32-using routine between Begin and Finish. No linked RAM.
; Directory/mail must be updated through W before pool integrity is prepared.

StorageV2_TFOverlayBegin::
	call StorageV2_CheckTFOverlayTarget
	ret c
	jr StorageV2_CoreOverlayBegin.clear
StorageV2_CoreOverlayBegin::
	call StorageV2_CheckCoreOverlayTarget
	ret c
.clear
	xor a
FOR s3_byte, 0, 4
	ld [STORAGE_CRC + s3_byte], a
ENDR
	ret

; DE = image-relative offset, BC = length 1..32; V2_STAGE holds intended bytes.
; Body prefix and Hall/Link/Crystal only. Every call rechecks target ownership,
; marker and bounds BEFORE stores. Clobbers registers; restores SRAM bank 1.
StorageV2_TFOverlayChunk::
	ld a, 1
	jr StorageV2_CoreOverlayChunk.start
StorageV2_CoreOverlayChunk::
	xor a
.start
	ld [V2_OVERLAY_DOMAIN], a
	ld a, b
	and a
	jr nz, .bad
	ld a, c
	and a
	jr z, .bad
	cp 33
	jr nc, .bad
	ld a, [V2_OVERLAY_DOMAIN]
	and a
	jr z, .core_range
	call StorageV2_CheckTFOverlayRange
	jr .range_checked
.core_range
	call StorageV2_CheckCoreOverlayRange
.range_checked
	jr c, .bad
	push bc
	ld a, [V2_OVERLAY_DOMAIN]
	and a
	jr z, .core_target
	call StorageV2_CheckTFOverlayTarget
	jr .target_checked
.core_target
	call StorageV2_CheckCoreOverlayTarget
.target_checked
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
StorageV2_TFOverlayFinish::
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

; D2 snapshots only: body offsets 0..855, preserving the separately overlaid
; controls/Tower/RNG/epoch fields. Header/checksum/marker are never writable.
StorageV2_CheckTFOverlayRange:
	ld a, b
	or c
	jr z, .bad
	ld a, d
	and a
	jr nz, .body
	ld a, e
	cp V2_TF_HDR_SIZE
	jr c, .bad
.body
	ld h, d
	ld l, e
	add hl, bc
	jr c, .bad
	ld a, l
	sub LOW(V2_TF_HDR_SIZE + 856 + 1)
	ld a, h
	sbc HIGH(V2_TF_HDR_SIZE + 856 + 1)
	jr nc, .bad
	xor a
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; Preserve BC/DE. Candidate is 0=A/1=B, distinct from active committed image.
; Return HL=draft base, SRAM selected; failures leave bank 1, no stores.
StorageV2_CheckCoreOverlayTarget:
	xor a
	ld [V2_OVERLAY_DOMAIN], a
	ld a, [V2_DOM_D3_SEL]
	push af
	jr StorageV2_CheckTFOverlayTarget.check
StorageV2_CheckTFOverlayTarget:
	ld a, 1
	ld [V2_OVERLAY_DOMAIN], a
	ld a, [V2_DOM_D2_SEL]
	push af
.check
	ld a, [V2_CANDIDATE_ENTRY]
	cp 2
	jr nc, .bad_selector
	push bc
	ld c, a
	ld hl, sp + 3 ; pushed selector A, below saved BC
	ld a, [hl]
	and 3
	jr z, .marker
	ld a, [hl]
	rlca
	and 1
	cp c
	jr z, .bad_pop
.marker
	ld a, c
	push de
	ld a, [V2_OVERLAY_DOMAIN]
	and a
	ld a, c
	jr z, .core_ptr
	call StorageV2_D2BankPtr
	ld de, 19
	jr .pointer_ready
.core_ptr
	call StorageV2_D3BankPtr
	ld de, 31
.pointer_ready
	ld [MBC3SRamBank], a
	push hl
	add hl, de
	ld a, [hl]
	pop hl
	pop de
	and a
	pop bc
	inc sp
	inc sp ; discard selector without changing flags
	ret z
	jr .bad
.bad_pop
	pop bc
.bad_selector
	inc sp
	inc sp
.bad
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, V2_ERR_UNAVAILABLE
	scf
	ret
