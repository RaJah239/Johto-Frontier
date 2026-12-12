; Frozen WRAM1/WRAM2 byte spans -> intended D3 draft. Called by game serializers
; with SRAM enabled and WRAM5 active. HL=source in $d000..$dfff, DE=image
; offset, BC=nonzero length. Complete source/destination bounds checked before
; writes. 32 temporary stack bytes avoid per-byte WRAM bank switching.
; This byte-copy helper does not canonicalise identities. Owner serializers
; must replace all live handles with stable words before permitting publication.

StorageV2_CaptureCoreFill::
	ld [V2_STAGE + 42], a ; intended constant, e.g. zeroed canonical high bytes
	xor a
	ld [V2_CAPTURE_DOMAIN], a
	ld [V2_STAGE + 41], a ; source mode 0 = constant
	ld hl, 0
	push hl
	jr StorageV2_CaptureCoreWRAM1.source_ok
StorageV2_CaptureTFWRAM1::
	ld a, 1
	ld [V2_CAPTURE_DOMAIN], a
	jr StorageV2_CaptureCoreWRAM1.start
StorageV2_AppendTFWRAM1::
	ld a, $81 ; retain the caller's ongoing zero-init XOR stream
	ld [V2_CAPTURE_DOMAIN], a
	ld a, 1
	jr StorageV2_CaptureCoreWRAM1.start
StorageV2_CaptureCoreWRAM2::
	xor a
	ld [V2_CAPTURE_DOMAIN], a
	ld a, 2
	jr StorageV2_CaptureCoreWRAM1.start
StorageV2_CaptureCoreWRAM1::
	xor a
	ld [V2_CAPTURE_DOMAIN], a
	ld a, 1
.start
	ld [V2_STAGE + 41], a
	ld a, h
	cp $d0
	jmp c, .bad
	push hl
	add hl, bc
	jmp c, .bad_pop
	ld a, h
	cp $e0
	jr c, .source_ok
	jmp nz, .bad_pop
	ld a, l
	and a
	jmp nz, .bad_pop
.source_ok
	ld a, [V2_CAPTURE_DOMAIN]
	and a
	jr z, .core_range
	call StorageV2_CheckTFOverlayRange
	jr .range_checked
.core_range
	call StorageV2_CheckCoreOverlayRange
.range_checked
	jmp c, .bad_pop
	; HL now holds the exclusive target end. Tail includes generation parity.
	ld a, [V2_CAPTURE_DOMAIN]
	and a
	jr z, .core_tail
	ld a, LOW(V2_TF_IMAGE_SIZE)
	sub l
	ld [V2_STAGE + 38], a
	ld a, HIGH(V2_TF_IMAGE_SIZE)
	sbc h
	jr .tail_high
.core_tail
	ld a, LOW(V2_CORE_IMAGE_SIZE)
	sub l
	ld [V2_STAGE + 38], a
	ld a, HIGH(V2_CORE_IMAGE_SIZE)
	sbc h
.tail_high
	ld [V2_STAGE + 39], a
	pop hl
	ld a, l
	ld [V2_STAGE + 32], a
	ld a, h
	ld [V2_STAGE + 33], a
	ld a, e
	ld [V2_STAGE + 34], a
	ld a, d
	ld [V2_STAGE + 35], a
	ld a, c
	ld [V2_STAGE + 36], a
	ld a, b
	ld [V2_STAGE + 37], a
	ld a, [V2_CAPTURE_DOMAIN]
	bit 7, a
	jr nz, .begun
	and a
	jr z, .core_begin
	call StorageV2_TFOverlayBegin
	jr .begun
.core_begin
	call StorageV2_CoreOverlayBegin
.begun
	ret c
.chunk
	ld a, [V2_STAGE + 37]
	and a
	ld a, 32
	jr nz, .length
	ld a, [V2_STAGE + 36]
	cp 32
	jr c, .length
	ld a, 32
.length
	ld [V2_STAGE + 40], a
	ld c, a
	ld a, [V2_STAGE + 41]
	and a
	jr nz, .from_wram
	ld a, [V2_STAGE + 42]
	ld hl, V2_STAGE
	ld b, c
.fill
	ld [hli], a
	dec b
	jr nz, .fill
	jr .staged
.from_wram
	ld a, [V2_STAGE + 32]
	ld l, a
	ld a, [V2_STAGE + 33]
	ld h, a
	add sp, -32
	push hl
	ld hl, sp + 2
	ld d, h
	ld e, l
	pop hl
	ld a, [V2_STAGE + 41]
	ldh [rSVBK], a
	ld b, c
.read
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .read
	ld a, 5
	ldh [rSVBK], a
	ld a, l
	ld [V2_STAGE + 32], a
	ld a, h
	ld [V2_STAGE + 33], a
	ld hl, sp + 0
	ld de, V2_STAGE
	ld b, c
.stage
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .stage
	add sp, 32
.staged
	ld a, [V2_STAGE + 34]
	ld e, a
	ld a, [V2_STAGE + 35]
	ld d, a
	; B=0, C=chunk length. CRC state continues across chunks.
	ld a, [V2_CAPTURE_DOMAIN]
	and a
	jr z, .core_chunk
	call StorageV2_TFOverlayChunk
	jr .chunk_written
.core_chunk
	call StorageV2_CoreOverlayChunk
.chunk_written
	ret c
	ld a, [V2_STAGE + 40]
	ld e, a
	ld a, [V2_STAGE + 34]
	add e
	ld [V2_STAGE + 34], a
	jr nc, .target_advanced
	ld a, [V2_STAGE + 35]
	inc a
	ld [V2_STAGE + 35], a
.target_advanced
	ld a, [V2_STAGE + 36]
	sub e
	ld [V2_STAGE + 36], a
	ld c, a
	ld a, [V2_STAGE + 37]
	sbc 0
	ld [V2_STAGE + 37], a
	or c
	jmp nz, .chunk
	ld a, [V2_CAPTURE_DOMAIN]
	bit 7, a
	jr nz, .append_done
	ld a, [V2_STAGE + 38]
	ld c, a
	ld a, [V2_STAGE + 39]
	ld b, a
	jmp StorageV2_CoreOverlayFinish
.append_done
	xor a
	ret
.bad_pop
	pop hl
.bad
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, V2_ERR_BAD_SLOT
	scf
	ret
