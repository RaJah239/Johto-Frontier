; Durable single-erasure publication. Prefer any fully healthy committed
; image. Otherwise prove both candidates read-only, choose without merging,
; reconstruct only the selected recipes, COW them, and commit a new image.
DEF STORAGE_REPAIR_SOURCE EQU $d558
DEF STORAGE_REPAIR_POOL EQU $d55b
DEF STORAGE_REPAIR_B EQU $d55c ; two recipe bytes, zero means healthy pool
DEF STORAGE_REPAIR_A EQU $d55e

StorageCheckRecoverableImage:
	call StorageSelectImage
	ret c
	call StorageImageBase
	call StorageCheckEnvelope
	ret c
	call StorageCheckOwnerPayload
	ret c
	call StoragePreparePoolSource
	call StorageSourcePointer
	ld de, $e1c
	add hl, de
	call StorageCheckReferences
	ret c
	ld e, 0
	call .pool
	ret c
	push af ; first recipe, immune to all second-pool scratch
	ld e, 1
	call .pool
	ld c, a
	pop de ; D first recipe, E its flags
	ret c
	ld b, d
	and a
	ret
.pool
	ld a, [STORAGE_TARGET]
	call StorageScanPool
	jr c, .recover
	call StorageComparePoolIntegrity
	jr c, .recover
	xor a
	ret
.recover
	; The envelope, owner semantics and unique graph are already admitted.
	jmp StorageRecoverPoolUnique

StorageRepairAndRecover::
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	call StorageSelectCommittedImage
	jmp nc, .healthy
	cp 2
	jr z, .reject
	cp 5
	jr nz, .candidates
.reject
	scf
	ret
.candidates
	xor a
	call StorageCheckRecoverableImage
	ld d, 0
	jr c, .b_result
	inc d
.b_result
	push bc
	push de ; low byte irrelevant; D is candidate mask
	ld a, 1
	call StorageCheckRecoverableImage
	pop de
	jr c, .a_result
	set 1, d
.a_result
	ld a, c
	ld [STORAGE_REPAIR_A + 1], a
	ld a, b
	ld [STORAGE_REPAIR_A], a
	pop bc
	ld a, b
	ld [STORAGE_REPAIR_B], a
	ld a, c
	ld [STORAGE_REPAIR_B + 1], a
	ld a, d
	call StorageChooseAdmittedImages
	ret c
	ld [STORAGE_REPAIR_SOURCE], a
	and a
	jr z, .recipes
	ld a, [STORAGE_REPAIR_A]
	ld [STORAGE_REPAIR_B], a
	ld a, [STORAGE_REPAIR_A + 1]
	ld [STORAGE_REPAIR_B + 1], a
.recipes
	ld a, [STORAGE_REPAIR_SOURCE]
	call StorageCopySelectedToDraft
	ret c
	; Virtual records and all owners were proven before the first store.
	; Disposable working data is quiesced and not exposed on any failure.
	ld a, 1
	call StorageTransferWorking
	; Protect every original source reference; target was invalidated first.
	ld a, 2
	ldh [rSVBK], a
	ld hl, STORAGE_ALLOCATION
	ld b, 44
	xor a
.clear_map
	ld [hli], a
	dec b
	jr nz, .clear_map
	ld a, 5
	ldh [rSVBK], a
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sStorageDirectory
	call StorageCheckReferences
	jr c, .failure
	call StorageMergeAllocationBitmap
	ld a, $80
	ld [STORAGE_ALLOCATION_STATUS], a
	xor a
	ld [STORAGE_REPAIR_POOL], a
.pool
	ld a, [STORAGE_REPAIR_POOL]
	ld e, a
	ld d, 0
	ld hl, STORAGE_REPAIR_B
	add hl, de
	ld a, [hl]
	and a
	jr z, .next
	ld c, a
	ld a, [STORAGE_REPAIR_SOURCE]
	ld hl, $a600
	and a
	jr z, .base
	ld hl, $a000
.base
	ld [MBC3SRamBank], a
	call StorageRecoverPoolCandidate ; rematerialize known proven recipe
	jr c, .failure
	ld a, [STORAGE_CANDIDATE]
	ld c, a
	ld a, [STORAGE_REPAIR_POOL]
	ld e, a
	call StorageFindWorkingReference
	jr c, .failure
	call StorageCOWPutRecord
	jr c, .failure
.next
	ld hl, STORAGE_REPAIR_POOL
	inc [hl]
	ld a, [hl]
	cp 2
	jr c, .pool
	ld a, [STORAGE_TARGET]
	call StorageCaptureWorking
	jr c, .failure
	ld a, [STORAGE_TARGET]
	call StorageCommitDraft
	; Working owners came from the proven virtual source; COW changed only
	; this directory. That exact working body is now committed and mirrored,
	; and CommitDraft rebuilt its allocation map. Do not rewrite it again.
	ret
.failure
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	scf
	ret
.healthy
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld [STORAGE_TX_PC_VALID], a
	call StorageSelectCommittedImage
	ret c
	jmp StorageRestoreSelectedCommitted

; C=old entry, E=pool -> BC=visible slot, working bank selected.
; The encoded repair at stage0..57 remains intact throughout this search.
StorageFindWorkingReference:
	ld a, c
	ld [STORAGE_STAGE + 60], a
	ld a, e
	ld [STORAGE_STAGE + 61], a
	ld a, 1
	ld [MBC3SRamBank], a
	ld bc, 0
.slot
	push bc
	call StorageWorkingSlotPointer
	ld a, [STORAGE_STAGE + 60]
	cp [hl]
	jr nz, .next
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
	ld a, [hl]
	and b
	ld b, 0
	jr z, .compare
	inc b
.compare
	ld a, [STORAGE_STAGE + 61]
	cp b
	jr z, .found
.next
	pop bc
	inc bc
	ld a, b
	cp 1
	jr c, .slot
	ld a, c
	cp 64
	jr c, .slot
	jmp StorageReferenceFailure
.found
	pop bc
	and a
	ret
