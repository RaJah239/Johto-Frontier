; Stream disposable working SRAM separately from either save image.
; Table entry = image offset2, working bank1, address2, length2.
StorageWorkingSpans:
	dw $e1c
	db 1
	dw sStorageDirectory, 528
	dw $102c
	db 1
	dw sStorageMail, 769
	dw $132d
	db 0
	dw sStorageTeam, 428
	dw $14d9
	db 1
	dw sStorageOffers, 428
	dw $1685
	db 1
	dw sStorageFactoryControls, 12
	dw $1691
	db 1
	dw sStorageTower, 20
	dw $1781
	db 1
	dw sStorageLink, 96
	dw $17e1
	db 1
	dw sStorageCrystal, 9
	dw $17ea
	db 1
	dw sStorageRTC, 6
assert @ - StorageWorkingSpans == 9 * 7

; New-game disposable state only. Existing committed PC roots remain on
; media and must be included when allocation is rebuilt before any edit.
StorageInitializeWorking::
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	call StorageSessionInvalidate
	ld [MBC3SRamBank], a
	ld hl, sStorageTeam
	ld bc, 428
	call .zero
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sStorageDirectory
	ld bc, sStorageRTC + 6 - sStorageDirectory
	call .zero
	ld hl, sStorageDirectory + 23
	ld b, 16
	ld de, 33
.name
	ld [hl], "@"
	add hl, de
	dec b
	jr nz, .name
	and a
	ret
.zero
	xor a
.byte
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .zero
	ret

StorageCaptureWorking::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	xor a
	jr StorageTransferWorking
StorageRestoreWorking::
	call StorageCheckImage
	ret c
	ld a, 1
StorageTransferWorking:
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageWorkingSpans
	ld a, 9
StorageTransferWorkingSpans:
	ld [STORAGE_STAGE + 10], a
.span
	ld de, STORAGE_STAGE
	ld b, 7
.descriptor
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .descriptor
	push hl ; next descriptor; never a switched-out RAM pointer
	ld a, [STORAGE_STAGE]
	ld e, a
	ld a, [STORAGE_STAGE + 1]
	ld d, a
	call StorageOffsetPointer
	ld a, [STORAGE_STAGE + 3]
	ld e, a
	ld a, [STORAGE_STAGE + 4]
	ld d, a
	ld a, [STORAGE_STAGE + 5]
	ld c, a
	ld a, [STORAGE_STAGE + 6]
	ld b, a
	ld a, [STORAGE_STAGE + 9]
	and a
	jr nz, .restore
	ld a, [STORAGE_STAGE + 2]
	ld [STORAGE_STAGE + 7], a
	ld a, [STORAGE_TARGET]
	ld [STORAGE_STAGE + 8], a
	jr .copy
.restore
	push hl
	ld h, d
	ld l, e
	pop de
	ld a, [STORAGE_TARGET]
	ld [STORAGE_STAGE + 7], a
	ld a, [STORAGE_STAGE + 2]
	ld [STORAGE_STAGE + 8], a
.copy
	; Stream up to 48 bytes per bank switch via STORAGE_STAGE + 16..63.
	ld a, b
	and a
	jr nz, .full_chunk
	ld a, c
	cp 48
	jr c, .chunk_len
.full_chunk
	push bc
	ld a, [STORAGE_STAGE + 7]
	ld [MBC3SRamBank], a
	push hl
	ld hl, STORAGE_STAGE + 16
	ld b, 6
.read48
REPT 8
	ld a, [de]
	inc de
	ld [hl], a
	inc l ; STORAGE_STAGE+16..63 ($d4b7..$d4e6, single page)
ENDR
	dec b
	jr nz, .read48
	pop hl
	ld a, [STORAGE_STAGE + 8]
	ld [MBC3SRamBank], a
	push de
	ld de, STORAGE_STAGE + 16
	ld b, 6
.flush48
	ld a, [de]
	inc e
	ld [hli], a
REPT 7
	ld a, [de]
	inc e
	ld [hli], a
ENDR
	dec b
	jr nz, .flush48
	pop de
	pop bc
	ld a, 48
	jr .sub_len
.chunk_len
	push af
	push bc
	ld b, a
	ld a, [STORAGE_STAGE + 7]
	ld [MBC3SRamBank], a
	push hl
	ld hl, STORAGE_STAGE + 16
.read
	ld a, [de]
	inc de
	ld [hli], a
	dec b
	jr nz, .read
	pop hl
	pop bc
	pop af
	push af
	push bc
	ld b, a
	ld a, [STORAGE_STAGE + 8]
	ld [MBC3SRamBank], a
	push de
	ld de, STORAGE_STAGE + 16
.flush
	ld a, [de]
	inc de
.write
	ld [hli], a
	dec b
	jr nz, .flush
	pop de
	pop bc
	pop af
.sub_len
	; Remaining BC -= chunk length A.
	push hl
	ld l, a
	ld a, c
	sub l
	ld c, a
	ld a, b
	sbc 0
	ld b, a
	pop hl
	or c
	jmp nz, .copy
	pop hl
	ld a, [STORAGE_STAGE + 10]
	dec a
	ld [STORAGE_STAGE + 10], a
	jmp nz, .span
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	and a
	ret

; Independently verify A spans starting at table HL (StorageWorkingSpans format)
; in draft image STORAGE_TARGET against their working SRAM sources.
; Uses STORAGE_STAGE + 0..63; returns Carry on any byte mismatch.
StorageVerifyWorkingSpans::
	ld [STORAGE_STAGE + 10], a
.span
	ld de, STORAGE_STAGE
	ld b, 7
.desc
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .desc
	push hl
	ld a, [STORAGE_STAGE]
	ld e, a
	ld a, [STORAGE_STAGE + 1]
	ld d, a
	call StorageOffsetPointer ; HL = draft ptr
	ld a, [STORAGE_STAGE + 3]
	ld e, a
	ld a, [STORAGE_STAGE + 4]
	ld d, a ; DE = working ptr
	ld a, [STORAGE_STAGE + 5]
	ld c, a
	ld a, [STORAGE_STAGE + 6]
	ld b, a ; BC = length
.chunk
	ld a, b
	and a
	jr nz, .full
	ld a, c
	cp 48
	jr c, .len
.full
	ld a, 48
.len
	push af
	push bc
	ld b, a
	ld a, [STORAGE_STAGE + 2]
	ld [MBC3SRamBank], a
	push hl
	ld hl, STORAGE_STAGE + 16
.read_src
	ld a, [de]
	inc de
	ld [hli], a
	dec b
	jr nz, .read_src
	pop hl
	pop bc
	pop af
	push af
	push bc
	ld b, a
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	push de
	ld de, STORAGE_STAGE + 16
.cmp_dst
	ld a, [de]
	cp [hl]
	jr nz, .mismatch
	inc de
	inc hl
	dec b
	jr nz, .cmp_dst
	pop de
	pop bc
	pop af
	push hl
	ld l, a
	ld a, c
	sub l
	ld c, a
	ld a, b
	sbc 0
	ld b, a
	pop hl
	or c
	jr nz, .chunk
	pop hl
	ld a, [STORAGE_STAGE + 10]
	dec a
	ld [STORAGE_STAGE + 10], a
	jr nz, .span
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	and a
	ret
.mismatch
	pop de
	pop bc
	pop af
	pop hl
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	scf
	ret

; Frozen opaque fields. The live clock bytes have already been sampled by
; the caller; hardware RTC reconciliation belongs to production cutover.
StorageExtraSpans:
	dw $20
	db 1
	dw wOptions, 7
	dw $b9d
	db 1
	dw hRandomState, 4
	dw $d04
	db 1
	dw wBagCursors, BAG_CURSORS_LENGTH
	dw $d15
	db 1
	dw wOptions5, 1
	dw $d17
	db 2
	dw wGGBagStash, GG_BAG_STASH_LENGTH
	dw $17eb
	db 1
	dw hRTCDayHi, 5
assert @ - StorageExtraSpans == 6 * 7

StorageCaptureExtras::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	xor a
	call StorageTransferExtras
	ld de, $20
	call StorageOffsetPointer
.normalize
	res NO_TEXT_SCROLL, [hl]
	ld de, $d03
	call StorageOffsetPointer
.cursor_check
	ld [hl], SAVE_CHECK_VALUE_1
	ld de, $d15
	call StorageOffsetPointer
	ld a, [hli]
	xor OPTIONS5_CHECK
.options5_check
	ld [hl], a
	jr StorageCheckExtras

StorageLoadExtras::
	call StorageCheckImage ; no options trusted before complete admission
	ret c
	ld a, 1
StorageTransferExtras:
	ld [STORAGE_STAGE + 9], a
	ld a, 6
	ld hl, StorageExtraSpans
StorageTransferExtraSpans:
	ld [STORAGE_STAGE + 10], a
.span
	ld de, STORAGE_STAGE
	ld b, 7
.descriptor
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .descriptor
	push hl
	ld a, [STORAGE_STAGE]
	ld e, a
	ld a, [STORAGE_STAGE + 1]
	ld d, a
	call StorageOffsetPointer
	ld a, [STORAGE_STAGE + 3]
	ld e, a
	ld a, [STORAGE_STAGE + 4]
	ld d, a
	ld a, [STORAGE_STAGE + 5]
	ld c, a
	ld a, [STORAGE_STAGE + 6]
	ld b, a
.byte
	ld a, [STORAGE_STAGE + 9]
	and a
	jr nz, .restore
	ld a, [STORAGE_STAGE + 2]
	ldh [rSVBK], a
	ld a, [de]
	push af
	ld a, 5
	ldh [rSVBK], a
	pop af
.write_capture
	ld [hl], a
	jr .next
.restore
	ld a, [hl]
	push af
	ld a, [STORAGE_STAGE + 2]
	ldh [rSVBK], a
	pop af
	ld [de], a
	ld a, 5
	ldh [rSVBK], a
.next
	inc hl
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .byte
	pop hl
	ld a, [STORAGE_STAGE + 10]
	dec a
	ld [STORAGE_STAGE + 10], a
	jr nz, .span
	and a
	ret

StorageCheckExtras:
	ld de, $20
	call StorageOffsetPointer
	bit NO_TEXT_SCROLL, [hl]
	jmp nz, StorageReferenceFailure
	ld de, $d03
	call StorageOffsetPointer
	ld a, [hl]
	cp SAVE_CHECK_VALUE_1
	jmp nz, StorageReferenceFailure
	ld de, $d15
	call StorageOffsetPointer
	ld a, [hli]
	xor OPTIONS5_CHECK
	cp [hl]
	jmp nz, StorageReferenceFailure
	inc hl ; stash validity marker (not an identity)
	ld a, [hl]
	and a
	ret z
	cp SAVE_CHECK_VALUE_1
	jmp nz, StorageReferenceFailure
	and a
	ret
