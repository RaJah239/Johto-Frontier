; Remaining stable owners. All entry points are isolated-only and own
; WRAM5/SRAM exclusively. Serialized working buffers contain words, never
; handles. Live adapters freeze WRAM1 and its mapping for their duration.

StorageOffsetPointer:
IF DEF(STORAGE_SPLIT_DOMAINS)
	jmp StorageV2_OwnerOffsetPointer
ELSE
	call StorageImageBase
	add hl, de
	ret
ENDC

StorageCheckDirectoryMetadata:
	ld de, $e1c + 23
	call StorageOffsetPointer
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld c, V2_NUM_BOXES
ELSE
	ld c, 16
ENDC
.box
	push hl
	ld b, 9
.name
	ld a, [hli]
	cp "@"
	jr z, .name_ok
	dec b
	jr nz, .name
	pop hl
	jmp StorageReferenceFailure
.name_ok
	pop hl
	ld de, 9
	add hl, de
	ld a, [hli]
	cp NUM_BILLS_PC_THEMES
	jmp nc, StorageReferenceFailure
	ld de, 23
	add hl, de
	dec c
	jr nz, .box
	and a
	ret

StorageCapturePalettes::
IF DEF(STORAGE_SPLIT_DOMAINS)
	jmp StorageV2_CapturePalettes
ELSE
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	ld de, $ba1
	call StorageOffsetPointer
	ld a, [wMonPalOverrideCount]
	cp 33
	jmp nc, StorageReferenceFailure
.write_count
	ld [hli], a
.write_check
	ld [hl], SAVE_CHECK_VALUE_1
	xor a
	ld [STORAGE_OWNER_INDEX], a
.entry
	call StoragePalettePointer
	ld a, [STORAGE_OWNER_INDEX]
	ld b, a
	ld a, [wMonPalOverrideCount]
	cp b
	jr z, .unused
	jr c, .unused
	push hl
	ld a, b
	add a
	ld e, a
	ld d, 0
	ld hl, wMonPalOverrideIndexKeys
	add hl, de
	ld a, [hli]
	ld d, [hl]
	pop hl
	ld [hli], a
	ld [hl], d
	inc hl
	push hl
	ld a, [STORAGE_OWNER_INDEX]
	ld hl, wMonPalOverrideEntries + 1
	ld bc, 10
	call AddNTimes
	pop de
	ld b, 9
.payload
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .payload
	jr .next
.unused
	ld b, 11
	xor a
.zero
	ld [hli], a
	dec b
	jr nz, .zero
.next
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 32
	jr c, .entry
	ld a, [STORAGE_TARGET]
	jr StorageCheckPalettes
ENDC

StoragePalettePointer:
	ld de, $ba3
	call StorageOffsetPointer
	ld a, [STORAGE_OWNER_INDEX]
	ld bc, 11
	jmp AddNTimes

StorageCheckPalettes::
	call StorageSelectImage
	ret c
	ld de, $ba1
	call StorageOffsetPointer
	ld a, [hli]
	cp 33
	jmp nc, StorageReferenceFailure
	ld [STORAGE_GAME_COUNT], a
	ld a, [hl]
	cp SAVE_CHECK_VALUE_1
	jmp nz, StorageReferenceFailure
	xor a
	ld [STORAGE_OWNER_INDEX], a
.entry
	call StoragePalettePointer
	ld a, [STORAGE_OWNER_INDEX]
	ld b, a
	ld a, [STORAGE_GAME_COUNT]
	cp b
	jr z, .unused
	jr c, .unused
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hl]
	and $fc
	jmp nz, StorageReferenceFailure
	push de
	ld h, d
	ld l, e
	call StorageMemberCheck
	pop de
	ret c
	; Compare whole keys, including a low zero and equal-low pairs.
	ld a, [STORAGE_OWNER_INDEX]
	ld b, a
	ld hl, STORAGE_OWNER_INDEX
	push hl
	push af
	xor a
	ld [hl], a
.previous
	ld a, b
	and a
	jr z, .unique
	push bc
	push de
	call StoragePalettePointer
	pop de
	pop bc
	ld a, [hli]
	cp e
	ld a, [hl]
	jr nz, .different
	cp d
	jr z, .duplicate
.different
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	dec b
	jr .previous
.duplicate
	pop af
	pop hl
	ld [hl], a
	jmp StorageReferenceFailure
.unique
	pop af
	pop hl
	ld [hl], a
	jr .next
.unused
	ld b, 11
.zero
	ld a, [hli]
	and a
	jmp nz, StorageReferenceFailure
	dec b
	jr nz, .zero
.next
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 32
	jr c, .entry
	and a
	ret

StorageLoadPalettes::
	call StorageCheckPalettes
	ret c
IF !DEF(DYNAMIC_SPECIES)
	xor a
	ld [STORAGE_OWNER_INDEX], a
.preflight
	call StoragePalettePointer
	ld a, [hli]
	cp EGG
	jmp nc, StorageReferenceFailure
	ld a, [hl]
	and a
	jmp nz, StorageReferenceFailure
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 32
	jr c, .preflight
ENDC
	xor a
	ld [STORAGE_OWNER_INDEX], a
.entry
	call StoragePalettePointer
	ld a, [STORAGE_OWNER_INDEX]
	add a
	ld e, a
	ld d, 0
	push hl
	ld hl, wMonPalOverrideIndexKeys
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	push hl
	ld a, [STORAGE_OWNER_INDEX]
	ld hl, wMonPalOverrideEntries
	ld bc, 10
	call AddNTimes
	ld d, h
	ld e, l
	pop hl
	dec hl
	dec hl
	ld a, [hli]
	ld [de], a ; compatibility byte; full key was restored above
	inc de
	inc hl
	ld b, 9
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copy
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 32
	jr c, .entry
	ld a, [STORAGE_GAME_COUNT]
	ld [wMonPalOverrideCount], a
	and a
	ret

; C=0..15 (six party, then ten mailbox messages); the mailbox count byte
; is between the groups. Each record is exactly legacy47 + species high.
StorageMailPointer:
	ld a, c
	cp 16
	jmp nc, StorageReferenceFailure
	ld [STORAGE_OWNER_INDEX], a
	ld de, $102c
	call StorageOffsetPointer
	ld a, c
	push af
	ld bc, 48
	call AddNTimes
	pop af
	cp 6
	jr c, .done
	inc hl
.done
	and a
	ret

StorageCheckMail::
	call StorageSelectImage
	ret c
	ld de, $102c + 288
	call StorageOffsetPointer
	ld a, [hl]
	cp 11
	jmp nc, StorageReferenceFailure
	ld [STORAGE_GAME_COUNT], a
	ld c, 0
.message
	call StorageCheckMailMessage
	ret c
	ld a, [STORAGE_OWNER_INDEX]
	inc a
	ld c, a
	cp 16
	jr c, .message
	and a
	ret

StorageCheckMailMessage:
	call StorageMailPointer
	ret c
	push hl
	ld de, 46
	add hl, de
	ld a, [hli]
	and a
	jr z, .empty
	ld b, a
	ld a, [STORAGE_OWNER_INDEX]
	cp 6
	jr c, .owned
	sub 6
	ld c, a
	ld a, [STORAGE_GAME_COUNT]
	cp c
	jr z, .bad
	jr c, .bad
.owned
	; Only real mail item IDs are valid, without widening the item field.
	ld hl, StorageMailItems
.item
	ld a, [hli]
	cp $ff
	jr z, .bad
	cp b
	jr nz, .item
	pop hl
	push hl
	ld de, 45
	add hl, de
	ld a, [hli]
	ld e, a
	inc hl
	ld h, [hl]
	ld l, e
	call StorageMemberCheck
	jr c, .bad
	pop hl
	push hl
	ld de, 32
	add hl, de
	ld a, [hli]
	cp "@"
	jr nz, .bad
	ld b, 8
.author
	ld a, [hli]
	cp "@"
	jr z, .good
	dec b
	jr nz, .author
.bad
	pop hl
	jmp StorageReferenceFailure
.empty
	pop hl
	ld b, 48
.zero
	ld a, [hli]
	and a
	jmp nz, StorageReferenceFailure
	dec b
	jr nz, .zero
	ret
.good
	pop hl
	and a
	ret
StorageMailItems:
	INCLUDE "data/items/mail_item_list.asm"

; A image, B species mode, C message, DE frozen 47-byte live buffer.
; V2 mail producers update the working mail before the D3 transaction; the
; post-pool Core overlay API intentionally excludes directory/mail writes.
IF !DEF(STORAGE_SPLIT_DOMAINS)
StorageCaptureMailMessage::
	ld hl, 47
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
	call StorageMailPointer
	ret c
	push hl
	call StorageFactoryLivePointer
	ld de, 46
	add hl, de
	call StorageReadLiveByte
	and a
	jr nz, .active
	pop hl
	ld b, 48
.empty
	ld [hli], a
	dec b
	jr nz, .empty
	ret
.active
	call StorageFactoryLivePointer
	ld de, 45
	add hl, de
	call StorageReadLiveByte
	call StorageResolveSpeciesID
	jr c, .reject
	ld d, h
	ld e, l
	ld a, h
	or l
	jr z, .resolved
	push de
	call StorageMemberCheck
	pop de
	jr c, .reject
.resolved
	pop hl
	push de
	push hl
	call StorageFactoryLivePointer
	pop de
	ld b, 47
.copy
	call StorageReadLiveByte
	ld [de], a
	inc de
	inc hl
	dec b
	jr nz, .copy
	pop bc
	ld a, b
	ld [de], a
	ld hl, -2
	add hl, de
	ld [hl], c
	ld de, $102c + 288
	call StorageOffsetPointer
	ld a, [hl]
	ld [STORAGE_GAME_COUNT], a
	ld a, [STORAGE_OWNER_INDEX]
	ld c, a
	jmp StorageCheckMailMessage
.reject
	pop hl
	ret
ENDC

StorageLoadMailMessage::
	ld hl, 47
	call StorageCheckLiveBuffer
	ret c
	call StorageSelectImage
	ret c
	ld a, e
	ld [STORAGE_OWNER_LIVE], a
	ld a, d
	ld [STORAGE_OWNER_LIVE + 1], a
	ld de, $102c + 288
	call StorageOffsetPointer
	ld a, [hl]
	ld [STORAGE_GAME_COUNT], a
	call StorageCheckMailMessage
	ret c
	ld a, [STORAGE_OWNER_INDEX]
	ld c, a
	call StorageMailPointer
	push hl
	ld de, 45
	add hl, de
	ld a, [hli]
	cp EGG
	jr nc, .unavailable
	inc hl
	ld a, [hl]
	pop hl
	and a
	jmp nz, StorageReferenceFailure
	push hl
	call StorageFactoryLivePointer
	ld d, h
	ld e, l
	pop hl
	ld b, 47
.copy
	ld a, [hli]
	call StorageWriteLiveByte
	inc de
	dec b
	jr nz, .copy
	and a
	ret
.unavailable
	pop hl
	jmp StorageReferenceFailure

; Tower canonical payload: eight unchanged control bytes, six stable words.
StorageCheckTower::
	call StorageSelectImage
	ret c
	ld de, $1699
	call StorageOffsetPointer
	ld b, 6
.word
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	push bc
	ld h, d
	ld l, e
	ld a, h
	or l
	jr z, .empty
	call StorageMemberCheck
.empty
	pop bc
	pop hl
	ret c
	dec b
	jr nz, .word
	and a
	ret

; A image, B species mode, DE frozen legacy 14-byte Tower payload.
; V2 gameplay uses the retained 20-byte canonical working Tower state.
IF !DEF(STORAGE_SPLIT_DOMAINS)
StorageCaptureTower::
	ld hl, 14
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
	ld de, $1691
	call StorageOffsetPointer
	ld d, h
	ld e, l
	call StorageFactoryLivePointer
	ld b, 8
.controls
	call StorageReadLiveByte
	ld [de], a
	inc hl
	inc de
	dec b
	jr nz, .controls
	ld b, 6
.word
	call StorageReadLiveByte
	push hl
	call StorageResolveSpeciesID
	jr c, .reject
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	inc de
	pop hl
	inc hl
	dec b
	jr nz, .word
	ld a, [STORAGE_TARGET]
	jr StorageCheckTower
.reject
	pop hl
	ret

StorageLoadTower::
	ld hl, 14
	call StorageCheckLiveBuffer
	ret c
	call StorageSelectImage
	ret c
	ld a, e
	ld [STORAGE_OWNER_LIVE], a
	ld a, d
	ld [STORAGE_OWNER_LIVE + 1], a
	ld a, [STORAGE_TARGET]
	call StorageCheckTower
	ret c
	ld de, $1699
	call StorageOffsetPointer
	ld b, 6
.preflight
	ld a, [hli]
	cp EGG
	jmp nc, StorageReferenceFailure
	ld a, [hli]
	and a
	jmp nz, StorageReferenceFailure
	dec b
	jr nz, .preflight
	ld de, $1691
	call StorageOffsetPointer
	push hl
	call StorageFactoryLivePointer
	ld d, h
	ld e, l
	pop hl
	ld b, 8
.controls
	ld a, [hli]
	call StorageWriteLiveByte
	inc de
	dec b
	jr nz, .controls
	ld b, 6
.species
	ld a, [hli]
	inc hl
	call StorageWriteLiveByte
	inc de
	dec b
	jr nz, .species
	and a
	ret

; DE points into frozen WRAM1; HL is the complete bounded byte length.
ENDC
; Preserve BC/DE. SRAM, ROM and fixed/other banks are never live buffers.
StorageCheckLiveBuffer:
	push bc
	ld b, a
	ld a, d
	cp $d0
	jr c, .bad
	cp $e0
	jr nc, .bad
	add hl, de
	ld a, h
	cp $e0
	jr c, .valid
	jr nz, .bad
	ld a, l
	and a
	jr nz, .bad
.valid
	ld a, b
	pop bc
	and a
	ret
.bad
	ld a, b
	pop bc
	scf
	ret
