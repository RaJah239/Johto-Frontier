; Working-directory moves, swaps and release. No committed pointer/record
; is mutated and no allocation root is released here. Rebuild the map only
; after the complete exclusive handoff, with no unpublished reservations.
StorageCheckVisibleSlot:
	ld a, b
	and a
	ret z
	cp 1
	jmp nz, StorageReferenceFailure
	ld a, c
	cp 64
	jmp nc, StorageReferenceFailure
	and a
	ret
StorageCheckWorkingEdit:
	ld a, [STORAGE_ALLOCATION_STATUS]
	bit 7, a
	jmp z, StorageReferenceFailure
	jmp StorageCheckVisibleSlot

StorageReleaseWorkingSlot::
	call StorageCheckWorkingEdit
	ret c
	ld e, 0
	xor a
	jmp StoragePublishWorkingPointer

; BC and DE are zero-based source/destination. An empty endpoint makes a
; move; two occupied endpoints swap. The original graph is preflighted and
; both new pointers are frozen before the first working SRAM store.
StorageSwapWorkingSlots::
	call StorageCheckWorkingEdit
	ret c
	push bc
	ld b, d
	ld c, e
	call StorageCheckVisibleSlot
	pop bc
	ret c
	ld a, c
	ld [STORAGE_SOURCE_PTR], a
	ld a, b
	ld [STORAGE_SOURCE_PTR + 1], a
	ld a, e
	ld [STORAGE_TARGET_PTR], a
	ld a, d
	ld [STORAGE_TARGET_PTR + 1], a
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sStorageDirectory
	call StorageCheckReferences
	ret c
	call .first_slot
	call StorageGetWorkingPointer
	ld [STORAGE_STAGE + 58], a
	ld a, e
	ld [STORAGE_STAGE + 59], a
	call .second_slot
	call StorageGetWorkingPointer
	ld [STORAGE_STAGE + 60], a
	ld a, e
	ld [STORAGE_STAGE + 61], a
	call .first_slot
	ld a, [STORAGE_STAGE + 61]
	ld e, a
	ld a, [STORAGE_STAGE + 60]
	call StoragePublishWorkingPointer
	call .second_slot
	ld a, [STORAGE_STAGE + 59]
	ld e, a
	ld a, [STORAGE_STAGE + 58]
	jmp StoragePublishWorkingPointer
.first_slot
	ld a, [STORAGE_SOURCE_PTR]
	ld c, a
	ld a, [STORAGE_SOURCE_PTR + 1]
	ld b, a
	ret
.second_slot
	ld a, [STORAGE_TARGET_PTR]
	ld c, a
	ld a, [STORAGE_TARGET_PTR + 1]
	ld b, a
	ret

StorageGetWorkingPointer:
	push bc
	call StorageWorkingSlotPointer
	ld a, [hl]
	ld [STORAGE_STAGE + 62], a
	call StorageWorkingSelector
	ld a, [hl]
	and b
	ld e, 0
	jr z, .done
	inc e
.done
	ld a, [STORAGE_STAGE + 62]
	pop bc
	ret

; BC checked slot, A entry, E pool. No failure or lookup after publication.
StoragePublishWorkingPointer:
	ld [STORAGE_CANDIDATE], a
	ld a, e
	ld [STORAGE_TRIAL], a
	ld a, 1
	ld [MBC3SRamBank], a
	call StorageWorkingSlotPointer
	ld a, [STORAGE_CANDIDATE]
.publish_entry
	ld [hl], a
	call StorageWorkingSelector
	ld a, b
	cpl
	and [hl]
	ld c, a
	ld a, [STORAGE_TRIAL]
	and a
	ld a, c
	jr z, .publish_selector
	or b
.publish_selector
	ld [hl], a
	and a
	ret

; HL entry byte, DE slot remainder -> HL selector byte, B mask.
StorageWorkingSelector:
	ld a, e
	ld c, a
	and 7
	ld e, a
	ld d, 0
	push hl
	ld hl, StorageReferenceBits
	add hl, de
	ld b, [hl]
	pop hl
	ld e, c
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	ld a, c
	srl a
	srl a
	srl a
	add 20
	ld e, a
	add hl, de
	ret
