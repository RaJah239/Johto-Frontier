; Complete isolated image admission. No preview/options/live owner may be
; published on envelope integrity alone. Entry points derive their bases.
StorageCheckImage::
	call StorageSelectImage
	ret c
	call StorageImageBase
	call StorageCheckEnvelope
	ret c
	jr StorageCheckImagePayload
StorageCheckDraft::
	call StorageSelectImage
	ret c
	call StorageImageBase
	call StorageCheckUncommittedEnvelope
	ret c
StorageCheckImagePayload:
	call StorageCheckOwnerPayload
	ret c
	call StoragePreparePoolSource
	jmp StorageCheckPCPayload

StorageCheckOwnerPayload:
	ld a, [STORAGE_TARGET]
	call StorageCheckGame
	ret c
	ld a, [STORAGE_TARGET]
	call StorageCheckPalettes
	ret c
	ld a, [STORAGE_TARGET]
	call StorageCheckMail
	ret c
	ld a, [STORAGE_TARGET]
	call StorageCheckFactoryOwners
	ret c
	ld a, [STORAGE_TARGET]
	call StorageCheckTower
	ret c
	ld a, [STORAGE_TARGET]
	call StorageCheckHall
	ret c
	call StorageCheckDirectoryMetadata
	ret c
	jmp StorageCheckExtras

StoragePreparePoolSource:
	ld a, [STORAGE_TARGET]
	ld [STORAGE_SOURCE], a
	ld [MBC3SRamBank], a
	call StorageImageBase
	ld a, l
	ld [STORAGE_SOURCE_PTR], a
	ld a, h
	ld [STORAGE_SOURCE_PTR + 1], a
	ret

; Select only fully valid images. Carry/A: 2 ambiguous generations/ties,
; 3 blank, 4 recognized interruption, 5 unsupported, 6 corrupt/unrecognized.
; Selection itself is read
; only and never trusts disposable working bytes or translation tables.
; Success A=bank, selected. Identical mirrors select A, so B is next draft.
StorageSelectCommittedImage::
	call StorageCheckSupportedHeaders
	ret c
	xor a
	call StorageCheckImage
	ld b, 0
	jr c, .a
	inc b
.a
	push bc
	ld a, 1
	call StorageCheckImage
	pop bc
	jr c, .ready
	set 1, b
.ready
	ld a, b
StorageChooseAdmittedImages:
	and a
	jr z, .none
	cp 1
	jr z, .choose_b
	cp 2
	jr z, .choose_a
	; Both usable. Copy only their generations into the 64-byte stage.
	ld hl, $a608
	ld de, STORAGE_STAGE
	ld b, 4
	xor a
	ld [MBC3SRamBank], a
.b_gen
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .b_gen
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, $a008
	ld b, 4
.a_gen
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .a_gen
	ld hl, STORAGE_STAGE
	ld de, STORAGE_STAGE + 4
	call StorageCompareGenerations
	jr c, .ambiguous
	and a
	jr z, .equal
	cp 1
	jr z, .choose_b
	jr .choose_a
.equal
	call StorageCompareImages
	jr nz, .ambiguous
.choose_a
	ld a, 1
	jmp StorageSelectImage
.none
	jmp StorageDescribeUnusableImages
.choose_b
	xor a
	jmp StorageSelectImage
.ambiguous
	ld a, 2
	scf
	ret

; Authorized save: freeze source generation, invalidate/read back the
; older target before streaming any bytes, then overlay explicit groups
; through the capture APIs. No auto-overwrite when selection fails.
StorageBeginTransaction::
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	call StorageSelectCommittedImage
	ret c
StorageCopySelectedToDraft:
	ld [STORAGE_SOURCE], a
	push af
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	pop af
	xor 1
	call StorageSelectImage
	call StorageImageBase
	ld d, h
	ld e, l
	ld a, [STORAGE_SOURCE]
	and a
	ld hl, $a000
	jr nz, .source
	ld hl, $a600
.source
	push hl
	push de
	ld h, d
	ld l, e
	ld de, $1f
	add hl, de
	xor a
.invalidate
	ld [hl], a
	cp [hl]
	pop de
	pop hl
	jmp nz, StorageReferenceFailure
	; Copy $00..$1e (31 bytes), skip $1f (commit marker stays 0), then $20..$184d ($182e = 96*64 + 46).
	ld c, 31
	call .chunk
	inc hl
	inc de
	ld a, 96
.chunks
	push af
	ld c, 64
	call .chunk
	pop af
	dec a
	jr nz, .chunks
	ld c, 46
	call .chunk
	; No allocation while a transaction owns the invalid destination.
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	and a
	ret
.chunk
	ld a, [STORAGE_SOURCE]
	ld [MBC3SRamBank], a
	push de
	ld de, STORAGE_STAGE
	ld b, c
.read
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .read
	pop de
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	push hl
	ld hl, STORAGE_STAGE
	ld b, c
.flush
	ld a, [hli]
.write
	ld [de], a
	inc de
	dec b
	jr nz, .flush
	pop hl
	ret

; Explicit first-save/new-game overwrite. Authorization is supplied by
; the caller. Retain any compatible complete source even if its peer is
; unsupported or generations are ambiguous; reset only the invalid target.
; All new-game owners (including Hall) start empty, with source generation
; retained for the normal +1 commit. No erase of PC media or both images.
StorageInitializeAuthorizedDraft::
	call StorageSelectCommittedImage
	jr nc, .source
	ld a, 1
	call StorageCheckImage
	ld a, 1
	jr nc, .source
	xor a
	call StorageCheckImage
	ld a, 0
	jr nc, .source
	ld a, $ff
.source
	ld [STORAGE_SOURCE], a
	inc a
	ld a, 1
	jr z, .target
	ld a, [STORAGE_SOURCE]
	xor 1
.target
	call StorageSelectImage
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	call StorageImageBase
	ld de, $1f
	add hl, de
	xor a
.invalidate
	ld [hl], a
	cp [hl]
	jmp nz, StorageReferenceFailure
	call StorageImageBase
	ld bc, $184e
.clear
	xor a
.write
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .clear
	; Identify an interrupted first save as soon as its signature exists.
	call StorageImageBase
	ld de, StorageHeaderPrefix
	ld b, 8
.prefix
	ld a, [de]
.write_prefix
	ld [hli], a
	inc de
	dec b
	jr nz, .prefix
	ld a, [STORAGE_SOURCE]
	cp $ff
	jr z, .first_generation
	call StorageImageBase
	ld de, 8
	add hl, de
	push hl
	ld a, [STORAGE_SOURCE]
	and a
	ld hl, $a008
	jr nz, .source_generation
	ld hl, $a608
.source_generation
	pop de
	ld b, 4
.copy_generation
	ld a, [STORAGE_SOURCE]
	ld [MBC3SRamBank], a
	ld a, [hli]
	push af
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	pop af
.write_generation
	ld [de], a
	inc de
	dec b
	jr nz, .copy_generation
	jr .done
.first_generation
	call StorageImageBase
	ld de, 8
	add hl, de
	ld b, 4
	ld a, $ff
.generation
	ld [hli], a
	dec b
	jr nz, .generation
.done
	ld a, [STORAGE_TARGET]
	and a
	ret

; Generate CRC/parity only from the frozen, structurally checked directory
; and installed checked records. Unreferenced/free garbage is excluded.
StorageGeneratePoolMetadata:
	call StoragePreparePoolSource
	call StorageSourcePointer
	ld de, $e1c
	add hl, de
	call StorageCheckReferences
	ret c
	ld e, 0
.pool
	ld a, [STORAGE_TARGET]
	call StorageScanPool
	ret c
	ld de, $14
	call StorageOffsetPointer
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
.write_crc
	ld [hli], a
	inc de
	dec b
	jr nz, .crc_byte
	ld de, $17f0
	call StorageOffsetPointer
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
.write_parity
	ld [hli], a
	inc de
	dec b
	jr nz, .parity_byte
	ld a, [STORAGE_POOL_BIT]
	and a
	ret nz
	ld e, 1
	jr .pool

StorageSealDraft:
	call StorageRequireInvalidImage
	ret c
	call StorageCheckOwnerPayload
	ret c
	call StorageGeneratePoolMetadata
	ret c
	call StorageImageBase
	ld de, StorageHeaderPrefix
	ld b, 8
.prefix
	ld a, [de]
.write_prefix
	ld [hli], a
	inc de
	dec b
	jr nz, .prefix
	ld b, 4
.increment
	inc [hl]
	jr nz, .schema
	inc hl
	dec b
	jr nz, .increment
.schema
	ld de, $c
	call StorageOffsetPointer
.write_schema
	ld [hl], 1
	inc hl
	ld b, 3
	xor a
.schema_zero
	ld [hli], a
	dec b
	jr nz, .schema_zero
	ld de, $20
	call StorageOffsetPointer
	ld bc, $182e
	call StorageCRC32
	ld de, $10
	call StorageOffsetPointer
	ld de, STORAGE_CRC
	ld b, 4
.body_crc
	ld a, [de]
.write_body_crc
	ld [hli], a
	inc de
	dec b
	jr nz, .body_crc
	call StorageImageBase
	ld bc, $1c
	call StorageCRC16
.write_header_crc_low
	ld [hl], e
	inc hl
.write_header_crc_high
	ld [hl], d
	inc hl
.write_guard
	ld [hl], $5a
	ld a, [STORAGE_TARGET]
	jmp StorageCheckDraft

; Carry/A: 1 precommit failure, 2 committed but degraded redundancy.
; A degraded result disables allocation until redundancy repair succeeds.
StorageCommitDraft::
	push af
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	pop af
	call StorageSelectImage
	ret c
	call StorageSealDraft
	jr c, .precommit_failure
	call StorageImageBase
	ld de, $1f
	add hl, de
	ld a, $a5
.commit
	ld [hl], a
	cp [hl]
	jr nz, .precommit_failure
	; The complete invalid image was just reread/admitted. Only its marker
	; changed, and readback succeeded. Keep that proof within this freeze.
	ld a, [STORAGE_TARGET]
	call StorageMirrorVerifiedImage
	jr c, .degraded
	ld a, 1
	call StorageSelectImage
	ld a, 3
	call StorageBuildAdmittedAllocationMap
	jr c, .degraded
	ld a, 1
	and a
	ret
.precommit_failure
	ld a, 1
	scf
	ret
.degraded
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld a, 2
	scf
	ret

StorageRecoverCommitted::
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	call StorageSelectCommittedImage
	ret c
StorageRestoreSelectedCommitted:
	push af
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	pop af
	call StorageMirrorVerifiedImage
	ret c
	ld a, 1
	call StorageSelectImage
	ld a, 1
	call StorageTransferWorking
	ret c
	ld a, 3
	call StorageBuildAdmittedAllocationMap
	ret c
	ld a, 1
	and a
	ret

; A recognizable committed future format/schema must not be erased by
; repairing an older compatible mirror. Invalid drafts are not authority.
StorageCheckSupportedHeaders:
	ld c, 0
.image
	ld a, c
	call StorageSelectImage
	call StorageImageBase
	push hl
	ld de, $1f
	add hl, de
	ld a, [hl]
	pop hl
	cp $a5
	jr nz, .next
	push hl
	ld de, StorageHeaderPrefix
	ld b, 4
.magic
	ld a, [de]
	cp [hl]
	jr nz, .not_recognized
	inc de
	inc hl
	dec b
	jr nz, .magic
	ld b, 4
.format
	ld a, [de]
	cp [hl]
	jr nz, .unsupported
	inc de
	inc hl
	dec b
	jr nz, .format
	ld de, 4
	add hl, de
	ld a, [hli]
	dec a
	jr nz, .unsupported
	ld a, [hli]
	or [hl]
	inc hl
	or [hl]
	jr nz, .unsupported
.not_recognized
	pop hl
.next
	inc c
	ld a, c
	cp 2
	jr c, .image
	and a
	ret
.unsupported
	pop hl
	ld a, 5
	scf
	ret

; Neither candidate is usable: 3 blank, 4 recognized interrupted write,
; 6 corrupt/unrecognized. No bytes are written or silently initialized.
StorageDescribeUnusableImages:
	ld c, 0
	ld b, 3
.image
	ld a, c
	call StorageSelectImage
	call StorageImageBase
	push bc
	push hl
	ld a, [hl]
	and a
	jr z, .blank_value
	inc a
	jr nz, .nonblank
	ld a, $ff
.blank_value
	ld d, a
	ld bc, $184e
.scan
	ld a, [hli]
	cp d
	jr nz, .nonblank
	dec bc
	ld a, b
	or c
	jr nz, .scan
	pop hl
	pop bc
	jr .next
.nonblank
	pop hl
	pop bc
	ld a, b
	cp 6
	jr z, .next
	ld b, 6
	ld de, StorageHeaderPrefix
	push bc
	ld b, 4
.magic
	ld a, [de]
	cp [hl]
	jr nz, .corrupt
	inc de
	inc hl
	dec b
	jr nz, .magic
	ld de, $1b
	add hl, de
	ld a, [hl]
	and a
	jr nz, .corrupt
	pop bc
	ld b, 4
	jr .next
.corrupt
	pop bc
.next
	inc c
	ld a, c
	cp 2
	jr c, .image
	ld a, b
	scf
	ret
