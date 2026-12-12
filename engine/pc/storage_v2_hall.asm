; A=Core bank, B=species mode, C=Hall slot, DE=frozen 104-byte live team.
; Reuses established live/payload validators and first/latest-only semantics.
StorageV2_CaptureHallTeam:
	ld hl, 104
	call StorageCheckLiveBuffer
	ret c
	call StorageSelectImage
	ret c
	ld a, b
	ld [STORAGE_OWNER_MODE], a
	ld a, e
	ld [STORAGE_OWNER_LIVE], a
	ld a, d
	ld [STORAGE_OWNER_LIVE + 1], a
	call StorageRequireInvalidImage
	ret c
	call StorageHallPointer
	ret c
	call StorageFactoryLivePointer
	call StorageReadLiveByte
	and a
	jr nz, .count_start
	call StorageFactorySnapshotBase
	ld d, h
	ld e, l
	call StorageV2_CoreOffsetFromDE
	ld bc, 110
	xor a
	farjp StorageV2_CaptureCoreFill
.count_start
	xor a
	ld [STORAGE_OWNER_INDEX], a
.count
	call StorageHallLiveMemberPointer
	call StorageReadLiveByte
	cp $ff
	jr z, .counted
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 7
	jmp nc, StorageReferenceFailure
	jr .count
.counted
	ld a, [STORAGE_OWNER_INDEX]
	and a
	jmp z, StorageReferenceFailure
	ld [STORAGE_GAME_COUNT], a
	newfarcall StorageV2_CoreOverlayBegin
	ret c
	call StorageFactoryLivePointer
	call StorageReadLiveByte
	ld [V2_STAGE], a
	call StorageFactorySnapshotBase
	ld bc, 1
	call StorageV2_CoreWriteStaged
	ret c
	xor a
	ld [STORAGE_OWNER_INDEX], a
.member
	call StorageHallMemberPointer
	push hl
	ld a, [STORAGE_OWNER_INDEX]
	ld b, a
	ld a, [STORAGE_GAME_COUNT]
	cp b
	jr z, .unused
	jr c, .unused
	call StorageHallLiveMemberPointer
	call StorageReadLiveByte
	call StorageResolveSpeciesID
	jr c, .reject
	call StorageMemberCheck
	jr c, .reject
	ld a, l
	ld [V2_STAGE], a
	ld a, h
	ld [V2_STAGE + 1], a
	call StorageHallLiveMemberPointer
	inc hl
	ld de, V2_STAGE + 2
	ld b, 16
.payload
	call StorageReadLiveByte
	ld [de], a
	inc de
	inc hl
	dec b
	jr nz, .payload
	jr .write_member
.unused
	ld hl, V2_STAGE
	ld b, 18
	xor a
.zero
	ld [hli], a
	dec b
	jr nz, .zero
.write_member
	pop hl
	ld bc, 18
	call StorageV2_CoreWriteStaged
	ret c
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
	jr c, .member
	call StorageFactorySnapshotBase
	ld de, 109
	add hl, de
	ld a, [STORAGE_GAME_COUNT]
	ld [V2_STAGE], a
	ld bc, 1
	call StorageV2_CoreWriteStaged
	ret c
	ld bc, V2_CORE_IMAGE_SIZE - (sV2CoreImageAHall - sV2CoreImageA) - 110
	ld a, [STORAGE_OWNER_KIND]
	and a
	jr z, .finish
	ld bc, V2_CORE_IMAGE_SIZE - (sV2CoreImageAHall - sV2CoreImageA) - 220
.finish
	newfarcall StorageV2_CoreOverlayFinish
	ld a, [STORAGE_OWNER_KIND]
	ld c, a
	jmp StorageCheckHallTeam
.reject
	pop hl
	jmp StorageReferenceFailure

; Hall first/latest relocation within the same unpublished Core. Source and
; destination use the staged draft; original source contributions stay in the
; expected CRC until the source slot is replaced, detecting late corruption.
; HL source, DE destination, BC length. No new RAM; descriptors STAGE+32..40.
StorageV2_CopyHallDraftSpan:
	ld a, b
	and a
	jmp nz, StorageReferenceFailure
	ld a, c
	cp 110
	jmp nz, StorageReferenceFailure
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
	call StorageV2_CoreOffsetFromDE
	ld a, LOW(V2_CORE_IMAGE_SIZE)
	sub e
	ld l, a
	ld a, HIGH(V2_CORE_IMAGE_SIZE)
	sbc d
	ld h, a
	ld a, l
	sub c
	ld [V2_STAGE + 38], a
	ld a, h
	sbc b
	ld [V2_STAGE + 39], a
	newfarcall StorageV2_CoreOverlayBegin
	ret c
.chunk
	ld a, [V2_STAGE + 36]
	cp 32
	jr c, .length
	ld a, 32
.length
	ld [V2_STAGE + 40], a
	ld c, a
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	ld a, [V2_STAGE + 32]
	ld l, a
	ld a, [V2_STAGE + 33]
	ld h, a
	ld de, V2_STAGE
	ld b, c
.read
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .read
	ld a, l
	ld [V2_STAGE + 32], a
	ld a, h
	ld [V2_STAGE + 33], a
	ld a, [V2_STAGE + 34]
	ld l, a
	ld a, [V2_STAGE + 35]
	ld h, a
	call StorageV2_CoreWriteStaged
	ret c
	ld a, [V2_STAGE + 40]
	ld c, a
	ld a, [V2_STAGE + 34]
	add c
	ld [V2_STAGE + 34], a
	jr nc, .next
	ld a, [V2_STAGE + 35]
	inc a
	ld [V2_STAGE + 35], a
.next
	ld a, [V2_STAGE + 36]
	sub c
	ld [V2_STAGE + 36], a
	ld c, a
	ld a, [V2_STAGE + 37]
	sbc 0
	ld [V2_STAGE + 37], a
	or c
	jr nz, .chunk
	ld a, [V2_STAGE + 38]
	ld c, a
	ld a, [V2_STAGE + 39]
	ld b, a
	farjp StorageV2_CoreOverlayFinish
