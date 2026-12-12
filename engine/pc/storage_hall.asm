; First/latest only, as approved. Wire110 = win + 6*18 + count.
; Live display104 = win + 6*17 + end. No third durable team exists.
StorageHallPointer:
	ld a, c
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_OWNER_KIND], a
	ld de, $16a5
	call StorageOffsetPointer
	ld a, c
	ld bc, 110
	call AddNTimes
	ld a, l
	ld [STORAGE_DIRECTORY_PTR], a
	ld a, h
	ld [STORAGE_DIRECTORY_PTR + 1], a
	and a
	ret

StorageCheckHall::
	call StorageSelectImage
	ret c
	ld c, 0
	call StorageCheckHallTeam
	ret c
	ld c, 1
	call StorageCheckHallTeam
	ret c
	ld de, $16a5
	call StorageOffsetPointer
	ld a, [hl]
	cp 2
	ld b, 0
	jr c, .first
	inc b
.first
	ld de, $1713
	call StorageOffsetPointer
	ld a, [hl]
	cp b
	jmp nz, StorageReferenceFailure
	and a
	ret
StorageCheckHallTeam:
	call StorageHallPointer
	ret c
	ld a, [hl]
	and a
	jr nz, .active
	ld b, 110
.zero
	ld a, [hli]
	and a
	jmp nz, StorageReferenceFailure
	dec b
	jr nz, .zero
	ret
.active
	cp HOF_MASTER_COUNT + 1
	jmp nc, StorageReferenceFailure
	ld de, 109
	add hl, de
	ld a, [hl]
	and a
	jmp z, StorageReferenceFailure
	cp 7
	jmp nc, StorageReferenceFailure
	ld [STORAGE_GAME_COUNT], a
	xor a
	ld [STORAGE_OWNER_INDEX], a
.member
	call StorageHallMemberPointer
	ld a, [STORAGE_OWNER_INDEX]
	ld b, a
	ld a, [STORAGE_GAME_COUNT]
	cp b
	jr z, .unused
	jr c, .unused
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call StorageMemberCheck
	ret c
	jr .next
.unused
	ld b, 18
.empty
	ld a, [hli]
	and a
	jmp nz, StorageReferenceFailure
	dec b
	jr nz, .empty
.next
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
	jr c, .member
	and a
	ret

StorageHallMemberPointer:
	call StorageFactorySnapshotBase ; shared cursor, not a Factory format
	inc hl
	ld a, [STORAGE_OWNER_INDEX]
	ld bc, 18
	jmp AddNTimes
StorageHallLiveMemberPointer:
	call StorageFactoryLivePointer
	inc hl
	ld a, [STORAGE_OWNER_INDEX]
	ld bc, 17
	jmp AddNTimes

; A target, B species mode, C latest0/first1, DE frozen display104.
StorageCaptureHallTeam::
IF DEF(STORAGE_SPLIT_DOMAINS)
	jmp StorageV2_CaptureHallTeam
ELSE
	ld hl, 104
	call StorageCheckLiveBuffer
	ret c
	call StorageSelectImage
	ret c
	ld a, b
	ld [STORAGE_OWNER_MODE], a
	call StorageRequireInvalidImage
	ret c
	ld a, e
	ld [STORAGE_OWNER_LIVE], a
	ld a, d
	ld [STORAGE_OWNER_LIVE + 1], a
	call StorageHallPointer
	ret c
	push hl
	call StorageFactoryLivePointer
	call StorageReadLiveByte
	pop hl
	ld [hl], a
	and a
	jr nz, .count_start
	ld b, 110
.clear_team
	ld [hli], a
	dec b
	jr nz, .clear_team
	ret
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
	call StorageFactorySnapshotBase
	ld de, 109
	add hl, de
	ld a, [STORAGE_GAME_COUNT]
	ld [hl], a
	xor a
	ld [STORAGE_OWNER_INDEX], a
.member
	call StorageHallMemberPointer
	ld a, [STORAGE_OWNER_INDEX]
	ld b, a
	ld a, [STORAGE_GAME_COUNT]
	cp b
	jr z, .unused
	jr c, .unused
	push hl
	call StorageHallLiveMemberPointer
	call StorageReadLiveByte
	call StorageResolveSpeciesID
	jr c, .reject
	call StorageMemberCheck
	jr c, .reject
	pop de
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	inc de
	push de
	call StorageHallLiveMemberPointer
	inc hl
	pop de
	ld b, 16
.copy
	call StorageReadLiveByte
	ld [de], a
	inc hl
	inc de
	dec b
	jr nz, .copy
	jr .next
.unused
	ld b, 18
	xor a
.zero
	ld [hli], a
	dec b
	jr nz, .zero
.next
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
	jr c, .member
	ld a, [STORAGE_OWNER_KIND]
	ld c, a
	jmp StorageCheckHallTeam
.reject
	pop de
	ret

; A image, C team, DE owned display104. Complete static preflight first.
ENDC
StorageLoadHallTeam::
	ld hl, 104
	call StorageCheckLiveBuffer
	ret c
	call StorageSelectImage
	ret c
	ld a, e
	ld [STORAGE_OWNER_LIVE], a
	ld a, d
	ld [STORAGE_OWNER_LIVE + 1], a
	call StorageCheckHallTeam
	ret c
	call StorageFactorySnapshotBase
	ld a, [hl]
	ld [STORAGE_GAME_CONTEXT], a
	and a
	jr nz, .active
	ld [STORAGE_GAME_COUNT], a
.active
	xor a
	ld [STORAGE_OWNER_INDEX], a
IF DEF(DYNAMIC_SPECIES)
	; Acquire and pin every member before any live byte changes.
	newfarcall DynPinsFree
	jmp c, StorageReferenceFailure
.preflight
	ld a, [STORAGE_GAME_COUNT]
	ld b, a
	ld a, [STORAGE_OWNER_INDEX]
	cp b
	jr nc, .preflight_done
	call StorageHallMemberPointer
	ld a, [hli]
	ld e, a
	ld h, [hl]
	ld l, e
	ld b, SPECIES_OWNER_HALL
	newfarcall DynWordToLivePinned
	jr nc, .preflight_next
	newfarcall DynClearPins
	jmp StorageReferenceFailure
.preflight_next
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	jr .preflight
.preflight_done
	xor a
	ld [STORAGE_OWNER_INDEX], a
ELSE
.preflight
	call StorageHallMemberPointer
	ld a, [hli]
	cp EGG
	jmp nc, StorageReferenceFailure
	ld a, [hl]
	and a
	jmp nz, StorageReferenceFailure
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
	jr c, .preflight
ENDC
	call StorageFactoryLivePointer
	ld d, h
	ld e, l
	ld b, 104
.clear
	xor a
	call StorageWriteLiveByte
	inc de
	dec b
	jr nz, .clear
	call StorageFactoryLivePointer
	ld d, h
	ld e, l
	ld a, [STORAGE_GAME_CONTEXT]
	call StorageWriteLiveByte
	xor a
	ld [STORAGE_OWNER_INDEX], a
.member
	ld a, [STORAGE_OWNER_INDEX]
	ld b, a
	ld a, [STORAGE_GAME_COUNT]
	cp b
	jr z, .end
	call StorageHallMemberPointer
	push hl
	call StorageHallLiveMemberPointer
	ld d, h
	ld e, l
	pop hl
IF DEF(DYNAMIC_SPECIES)
	ld a, [hli]
	ld c, a
	ld a, [hli]
	push hl
	ld h, a
	ld l, c
	ld b, SPECIES_OWNER_HALL
	newfarcall DynAcquireWord ; bound and pinned: no allocation
	pop hl
ELSE
	ld a, [hli]
	inc hl
ENDC
	call StorageWriteLiveByte
	inc de
	ld b, 16
.copy
	ld a, [hli]
	call StorageWriteLiveByte
	inc de
	dec b
	jr nz, .copy
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	jr .member
.end
	call StorageHallLiveMemberPointer
	ld d, h
	ld e, l
	ld a, $ff
	call StorageWriteLiveByte
IF DEF(DYNAMIC_SPECIES)
	newfarcall DynClearPins
ENDC
	and a
	ret

; Stage an induction in the same invalid image as the Champion game save.
; Preserve the first serialized team on the second induction, then keep it
; verbatim forever. The source image remains immutable until normal commit.
StorageStageHallInduction::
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
	call StorageFactoryLivePointer
	call StorageReadLiveByte
	and a
	jmp z, StorageReferenceFailure
	ld c, 1
	call StorageHallPointer
	ld a, [hl]
	and a
	jr nz, .latest
	push hl
	ld c, 0
	call StorageHallPointer
	ld a, [hl]
	and a
	pop de
	jr z, .latest
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld bc, 110
	call StorageV2_CopyHallDraftSpan
	ret c
ELSE
	ld b, 110
.first
	ld a, [hli]
.write_first
	ld [de], a
	inc de
	dec b
	jr nz, .first
ENDC
.latest
	call StorageFactoryLivePointer
	ld d, h
	ld e, l
	ld a, [STORAGE_OWNER_MODE]
	ld b, a
	ld c, 0
	ld a, [STORAGE_TARGET]
	jmp StorageCaptureHallTeam
