; Frozen opaque Core fields only. Options/RTC belong to D1; facility resume
; RNG selection belongs to its caller. No new working SRAM or linked RAM.

; A=invalid Core bank, WRAM5 active. Preserve the two inherited GS Ball flags;
; authorised New Game initialisation clears them separately in its draft.
StorageV2_CaptureCoreExtras::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	; Reject invalid live stash before preparing any owner writes.
	ld a, 2
	ldh [rSVBK], a
	ld a, [wGGBagStash]
	ld b, a
	ld a, 5
	ldh [rSVBK], a
	ld a, b
	and a
	jr z, .stash_ok
	cp SAVE_CHECK_VALUE_1
	jmp nz, StorageReferenceFailure
.stash_ok
	ld hl, hRandomState
	ld de, V2_STAGE
	ld b, 4
.rng
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .rng
	ld de, $b9d
	call StorageOffsetPointer
	ld bc, 4
	call StorageV2_CaptureCoreStaged
	ret c
	ld a, SAVE_CHECK_VALUE_1
	ld [V2_STAGE], a
	ld hl, wBagCursors
	ld de, V2_STAGE + 1
	ld b, BAG_CURSORS_LENGTH
.cursors
	call StorageReadLiveByte
	ld [de], a
	inc hl
	inc de
	dec b
	jr nz, .cursors
	ld de, $d03
	call StorageOffsetPointer
	ld bc, 1 + BAG_CURSORS_LENGTH
	call StorageV2_CaptureCoreStaged
	ret c
	ld hl, wGGBagStash
	ld de, sV2CoreImageAStash - sV2CoreImageA
	ld bc, GG_BAG_STASH_LENGTH
	newfarcall StorageV2_CaptureCoreWRAM2
	ret c
	ld hl, wCrystalData
	ld de, sV2CoreImageACrystal + 1 - sV2CoreImageA
	ld bc, wCrystalDataEnd - wCrystalData
	farjp StorageV2_CaptureCoreWRAM1

; HL=absolute Core draft, BC=1..64 intended STAGE bytes. Start/finish one
; contiguous CRC stream. Save metadata on the existing stack across calls.
StorageV2_CaptureCoreStaged:
	push hl
	push bc
	ld d, h
	ld e, l
	call StorageV2_CoreOffsetFromDE
	ld a, LOW(V2_CORE_IMAGE_SIZE)
	sub e
	ld l, a
	ld a, HIGH(V2_CORE_IMAGE_SIZE)
	sbc d
	ld h, a
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	push hl ; trailing length
	newfarcall StorageV2_CoreOverlayBegin
	pop bc
	pop de ; staged length
	pop hl ; absolute destination
	ret c
	push bc
	ld b, d
	ld c, e
	call StorageV2_CoreWriteStaged
	pop bc
	ret c
	farjp StorageV2_CoreOverlayFinish

; A=Core bank. Semantic preflight only: the complete source envelope must
; already have been admitted by the cold-load/transaction coordinator.
StorageV2_CheckCoreExtras::
	call StorageSelectImage
	ret c
	ld de, $d03
	call StorageOffsetPointer
	ld a, [hl]
	cp SAVE_CHECK_VALUE_1
	jmp nz, StorageReferenceFailure
	ld de, $d17
	call StorageOffsetPointer
	ld a, [hl]
	and a
	ret z
	cp SAVE_CHECK_VALUE_1
	jmp nz, StorageReferenceFailure
	and a
	ret

; A=admitted Core bank, WRAM5 active. Complete semantic preflight before any
; live writes. Stable words are absent from these four opaque spans.
StorageV2_LoadCoreExtras::
	call StorageV2_CheckCoreExtras
	ret c
	ld hl, StorageV2_CoreExtraSpans
	ld a, 4
.span
	push af
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl
	ld a, [hli]
	ld [V2_STAGE], a ; live bank (HRAM is bank-independent)
	ld c, [hl]
	inc hl
	ld b, [hl]
	inc hl
	push bc ; live pointer
	ld c, [hl]
	inc hl
	ld b, [hl]
	inc hl
	push hl ; next descriptor
	call StorageOffsetPointer
	pop de
	ld a, e
	ld [V2_STAGE + 1], a
	ld a, d
	ld [V2_STAGE + 2], a
	pop de ; live pointer
.byte
	ld a, [hl]
	push af
	ld a, [V2_STAGE]
	ldh [rSVBK], a
	pop af
	ld [de], a
	ld a, 5
	ldh [rSVBK], a
	inc hl
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .byte
	ld a, [V2_STAGE + 1]
	ld l, a
	ld a, [V2_STAGE + 2]
	ld h, a
	pop af
	dec a
	jr nz, .span
	and a
	ret

StorageV2_CoreExtraSpans:
	dw $b9d
	db 1
	dw hRandomState, 4
	dw $d04
	db 1
	dw wBagCursors, BAG_CURSORS_LENGTH
	dw $d17
	db 2
	dw wGGBagStash, GG_BAG_STASH_LENGTH
	dw $17e2
	db 1
	dw wCrystalData, wCrystalDataEnd - wCrystalData
assert @ - StorageV2_CoreExtraSpans == 4 * 7
