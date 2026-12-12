; Complete M3d-1 Factory snapshots. Source live party/OT party is frozen,
; WRAM5 exclusively owned, selected SRAM image bank is A (0/1).
; Capture: B=0 static / 1 mapped species, C=team0/offers1, DE=live base.
; Destination image must be invalid. Preflight all six identities, moves,
; list consistency, uniqueness and bounded names before its first store.
; No source/working-party mutation, lookup allocation or PC healing.
IF DEF(STORAGE_SPLIT_DOMAINS)
DEF STORAGE_OWNER_INDEX EQU V2_BITMAP
DEF STORAGE_OWNER_LIVE EQU V2_BITMAP + 1
DEF STORAGE_OWNER_KIND EQU V2_BITMAP + 3
DEF STORAGE_OWNER_KEYS EQU V2_BITMAP + 4
DEF STORAGE_DIRECTORY_PTR EQU V2_BITMAP + 16
ELSE
DEF STORAGE_OWNER_INDEX EQU $d54e
DEF STORAGE_OWNER_LIVE EQU $d550
DEF STORAGE_OWNER_KIND EQU $d552
DEF STORAGE_OWNER_KEYS EQU $d554 ; six words, only during owner capture/check
ENDC
assert wPartyMonNicknamesEnd - wPartyCount == 428
assert wOTPartyDataEnd - wOTPartyCount == 428

StorageCaptureFactorySnapshot::
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_TARGET], a
	ld a, b
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_OWNER_MODE], a
	ld a, e
	ld [STORAGE_OWNER_LIVE], a
	ld a, d
	ld [STORAGE_OWNER_LIVE + 1], a
	ld a, d
	cp HIGH(wPartyCount)
	jr nz, .ot_source
	ld a, e
	cp LOW(wPartyCount)
	jr z, .source
.ot_source
	ld a, d
	cp HIGH(wOTPartyCount)
	jmp nz, StorageReferenceFailure
	ld a, e
	cp LOW(wOTPartyCount)
	jmp nz, StorageReferenceFailure
.source
	ld a, [STORAGE_TARGET]
	call StorageFactorySnapshotPointer
	ret c
	; Require the selected domain draft's marker to be invalid.
	ld a, [STORAGE_TARGET]
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld hl, sV2TFImageA + 19
	and a
	jr nz, .marker
	ld hl, sV2TFImageB + 19
ELSE
	ld hl, $a01f
	and a
	jr nz, .marker
	ld hl, $a61f
ENDC
.marker
	ld a, [hl]
	and a
	jmp nz, StorageReferenceFailure
	call StorageFactoryLivePointer
	call StorageReadLiveByte
	cp 6
	jmp nz, StorageReferenceFailure
	ld de, 7
	add hl, de
	call StorageReadLiveByte
	cp $ff
	jmp nz, StorageReferenceFailure
	xor a
	ld [STORAGE_OWNER_INDEX], a
.preflight
	call StorageFactoryLivePointer
	ld a, [STORAGE_OWNER_INDEX]
	inc a
	ld e, a
	ld d, 0
	add hl, de
	call StorageReadLiveByte
	push af
	call StorageFactoryLiveMemberPointer
	call StorageReadLiveByte
	ld d, a
	pop af
	cp d
	jmp nz, StorageReferenceFailure
	call StorageResolveSpeciesID
	ret c
	call StorageMemberCheck ; ordinary members, never empty/egg/end
	ret c
	call StorageFactoryRememberSpecies
	ret c
	call StorageFactoryLiveMemberPointer
	inc hl
	inc hl
	ld b, 4
.move
	call StorageReadLiveByte
IF DEF(DYNAMIC_MOVES)
	and a
	jr z, .move_ok ; no move
	push bc
	newfarcall MoveLiveWord ; a bound handle resolves to an installed word
	pop bc
	jmp c, StorageReferenceFailure
.move_ok
ELSE
	cp NUM_ATTACKS + 1
	jmp nc, StorageReferenceFailure
ENDC
	inc hl
	dec b
	jr nz, .move
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
	jr c, .preflight
	call StorageFactoryLivePointer
	ld de, 296
	add hl, de
	ld c, 12
.name
	ld b, 11
	ld d, 0
.character
	call StorageReadLiveByte
	cp "@"
	jr nz, .next_character
	ld d, 1
.next_character
	inc hl
	dec b
	jr nz, .character
	ld a, d
	and a
	jmp z, StorageReferenceFailure
	dec c
	jr nz, .name
	; All potentially rejecting source queries finished. Frozen word keys
	; survive even if the byte handle values are reused after this call.
IF DEF(STORAGE_SPLIT_DOMAINS)
	newfarcall StorageV2_TFOverlayBegin
	ret c
	ld hl, STORAGE_STAGE
ELSE
	call StorageFactorySnapshotBase
ENDC
	ld a, 6
.write_count
	ld [hli], a
	ld de, STORAGE_OWNER_KEYS + 1
	ld b, 6
.tag
	ld a, [de]
	ld [hli], a
	inc de
	inc de
	dec b
	jr nz, .tag
	ld [hl], $ff
IF DEF(STORAGE_SPLIT_DOMAINS)
	call StorageFactorySnapshotBase
	ld bc, 8
	call StorageV2_FactoryWriteStaged
	ret c
ENDC
	xor a
	ld [STORAGE_OWNER_INDEX], a
.member
	call StorageFactoryLiveMemberPointer
	ld de, STORAGE_STAGE
	ld b, 48
.stage
	call StorageReadLiveByte
	ld [de], a
	inc hl
	inc de
	dec b
	jr nz, .stage
	ld a, [STORAGE_OWNER_INDEX]
	add a
	ld e, a
	ld d, 0
	ld hl, STORAGE_OWNER_KEYS
	add hl, de
	ld a, [hli]
	ld [STORAGE_STAGE + 48], a
	ld a, [hl]
	ld [STORAGE_STAGE + 49], a
FOR storage_factory_move, 0, 4
IF DEF(DYNAMIC_MOVES)
	; The live byte is a handle: keep the stable word, never the handle.
	ld bc, 0
	ld a, [STORAGE_STAGE + 2 + storage_factory_move]
	and a
	jr z, .word_ok\@
	newfarcall MoveLiveWord
	jmp c, StorageReferenceFailure
.word_ok\@
	ld a, c
	ld [STORAGE_STAGE + 50 + storage_factory_move * 2], a
	ld a, b
	ld [STORAGE_STAGE + 51 + storage_factory_move * 2], a
ELSE
	ld a, [STORAGE_STAGE + 2 + storage_factory_move]
	ld [STORAGE_STAGE + 50 + storage_factory_move * 2], a
	xor a
	ld [STORAGE_STAGE + 51 + storage_factory_move * 2], a
ENDC
ENDR
	ld hl, STORAGE_STAGE
	call StorageFactoryEncodeMember
	ret c
	call StorageFactoryMediaMemberPointer
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld bc, 48
	call StorageV2_FactoryWriteStaged
	ret c
ELSE
	ld de, STORAGE_STAGE
	ld b, 48
.write_member
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .write_member
ENDC
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
IF DEF(DYNAMIC_MOVES)
	jmp c, .member
ELSE
	jr c, .member
ENDC
	call StorageFactorySnapshotBase
	ld de, 296
	add hl, de
	push hl
	call StorageFactoryLivePointer
	ld de, 296
	add hl, de
	pop de
	ld bc, 132
IF DEF(STORAGE_SPLIT_DOMAINS)
	call StorageV2_FactoryOffsetFromDE
	newfarcall StorageV2_AppendTFWRAM1
	ret c
	ld bc, V2_TF_IMAGE_SIZE - V2_TF_HDR_SIZE - 428
	ld a, [STORAGE_OWNER_KIND]
	and a
	jr z, .finish_snapshot
	ld bc, V2_TF_IMAGE_SIZE - V2_TF_HDR_SIZE - 856
.finish_snapshot
	farjp StorageV2_TFOverlayFinish
ELSE
	ld a, 1
	ldh [rSVBK], a
.write_names
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .write_names
	ld a, 5
	ldh [rSVBK], a
	xor a
	ret
ENDC

; A selected image bank, C snapshot, E member -> canonical word stage.
; No table dependency or writes to media/live party. Structural member
; decode is followed by installed-species/static-move admission.
StorageReadFactoryMember::
	ld b, a
	ld a, e
	cp 6
	jmp nc, StorageReferenceFailure
	ld [STORAGE_OWNER_INDEX], a
	ld a, b
	call StorageFactorySnapshotPointer
	ret c
	ld a, [hl]
	cp 6
	jmp nz, StorageReferenceFailure
	ld a, [STORAGE_OWNER_INDEX]
	inc a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ld [STORAGE_STAGE + 58], a
	call StorageFactoryMediaMemberPointer
	ld de, STORAGE_STAGE
	ld b, 48
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copy
	ld hl, STORAGE_STAGE
	call StorageFactoryDecodeMember
	ret c
	ld a, [STORAGE_STAGE + 48]
	ld l, a
	ld a, [STORAGE_STAGE + 49]
	ld h, a
	call StorageMemberCheck
	ret c
FOR storage_factory_move, 0, 4
	ld a, [STORAGE_STAGE + 50 + storage_factory_move * 2]
	ld l, a
	ld a, [STORAGE_STAGE + 51 + storage_factory_move * 2]
	ld h, a
	call StorageCheckMoveWord
	ret c
ENDR
	xor a
	ret

; Full snapshot preflight, including unused/empty canonical representation.
StorageCheckFactorySnapshot::
	call StorageFactorySnapshotPointer
	ret c
	ld a, [hl]
	and a
	jr nz, .active
	ld bc, 428
.empty
	ld a, [hli]
	and a
	jmp nz, StorageReferenceFailure
	dec bc
	ld a, b
	or c
	jr nz, .empty
	ret
.active
	cp 6
	jmp nz, StorageReferenceFailure
	ld de, 7
	add hl, de
	ld a, [hl]
	cp $ff
	jmp nz, StorageReferenceFailure
	xor a
	ld [STORAGE_OWNER_INDEX], a
.member
	ld a, [STORAGE_OWNER_KIND]
	ld c, a
	ld a, [STORAGE_OWNER_INDEX]
	ld e, a
	ld a, [STORAGE_TARGET]
	call StorageReadFactoryMember
	ret c
	ld a, [STORAGE_STAGE + 48]
	ld l, a
	ld a, [STORAGE_STAGE + 49]
	ld h, a
	call StorageFactoryRememberSpecies
	ret c
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
	jr c, .member
	call StorageFactorySnapshotBase
	ld de, 296
	add hl, de
	ld c, 12
.name
	ld b, 11
	ld d, 0
.character
	ld a, [hli]
	cp "@"
	jr nz, .next_character
	ld d, 1
.next_character
	dec b
	jr nz, .character
	ld a, d
	and a
	jmp z, StorageReferenceFailure
	dec c
	jr nz, .name
	and a
	ret

StorageFactorySnapshotPointer:
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_TARGET], a
	ld [MBC3SRamBank], a
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld hl, sV2TFImageA + V2_TF_HDR_SIZE
	and a
	jr nz, .base
	ld hl, sV2TFImageB + V2_TF_HDR_SIZE
ELSE
	ld hl, $b32d
	and a
	jr nz, .base
	ld hl, $b92d
ENDC
.base
	ld a, c
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_OWNER_KIND], a
	and a
	jr z, .store
	ld de, 428
	add hl, de
.store
	ld a, l
	ld [STORAGE_DIRECTORY_PTR], a
	ld a, h
	ld [STORAGE_DIRECTORY_PTR + 1], a
	and a
	ret

StorageFactorySnapshotBase:
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
ENDC
	ld a, [STORAGE_DIRECTORY_PTR]
	ld l, a
	ld a, [STORAGE_DIRECTORY_PTR + 1]
	ld h, a
	ret
StorageFactoryLivePointer:
	ld a, [STORAGE_OWNER_LIVE]
	ld l, a
	ld a, [STORAGE_OWNER_LIVE + 1]
	ld h, a
	ret
StorageFactoryLiveMemberPointer:
	call StorageFactoryLivePointer
	jr StorageFactoryMemberOffset
StorageFactoryMediaMemberPointer:
	call StorageFactorySnapshotBase
StorageFactoryMemberOffset:
	ld de, 8
	add hl, de
	ld a, [STORAGE_OWNER_INDEX]
	ld bc, 48
	jmp AddNTimes

IF !DEF(STORAGE_SPLIT_DOMAINS)
StorageReadLiveByte:
	push bc
	ld a, 1
	ldh [rSVBK], a
	ld a, [hl]
	ld b, a
	ld a, 5
	ldh [rSVBK], a
	ld a, b
	pop bc
	ret
ENDC

; HL stable species; reject any duplicate among previous owner members.
StorageFactoryRememberSpecies:
	ld d, h
	ld e, l
	ld hl, STORAGE_OWNER_KEYS
	ld a, [STORAGE_OWNER_INDEX]
	ld b, a
	and a
	jr z, .store
.previous
	ld a, [hli]
	cp e
	ld a, [hli]
	jr nz, .next
	cp d
	jmp z, StorageReferenceFailure
.next
	dec b
	jr nz, .previous
.store
	ld a, e
	ld [hli], a
	ld [hl], d
	and a
	ret

; Full static publication. Reject every unavailable word before touching
; the destination. DE is an exclusively owned party or OT-party buffer.
; A mapped snapshot remains readable through StorageReadFactoryMember,
; but publishing dynamic handles belongs to the later activation gate.
StorageLoadFactorySnapshot::
	ld b, a
	ld a, d
	cp HIGH(wPartyCount)
	jr nz, .ot
	ld a, e
	cp LOW(wPartyCount)
	jr z, .destination
.ot
	ld a, d
	cp HIGH(wOTPartyCount)
	jmp nz, StorageReferenceFailure
	ld a, e
	cp LOW(wOTPartyCount)
	jmp nz, StorageReferenceFailure
.destination
	ld a, e
	ld [STORAGE_OWNER_LIVE], a
	ld a, d
	ld [STORAGE_OWNER_LIVE + 1], a
	ld a, b
	call StorageCheckFactorySnapshot
	ret c
	call StorageFactorySnapshotBase
	ld a, [hl]
	cp 6
	jmp nz, StorageReferenceFailure
	xor a
	ld [STORAGE_OWNER_INDEX], a
.preflight
	call .read
	ret c
	ld a, [STORAGE_STAGE + 49]
	and a
	jmp nz, StorageReferenceFailure
	ld a, [STORAGE_STAGE + 48]
	cp EGG
	jmp nc, StorageReferenceFailure
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
	jr c, .preflight
	xor a
	ld [STORAGE_OWNER_INDEX], a
.member
	call .read
	ret c ; frozen, preflighted source
	call StorageFactoryLiveMemberPointer
	ld de, STORAGE_STAGE
	ld b, 48
.copy
	ld a, [de]
	call .write_live
	inc de
	inc hl
	dec b
	jr nz, .copy
	call StorageFactoryLivePointer
	ld a, [STORAGE_OWNER_INDEX]
	inc a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [STORAGE_STAGE + 48]
	call .write_live
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
	jr c, .member
	call StorageFactorySnapshotBase
	ld de, 296
	add hl, de
	push hl
	call StorageFactoryLivePointer
	ld de, 296
	add hl, de
	pop de
	ld b, 132
.names
	ld a, [de]
	call .write_live
	inc de
	inc hl
	dec b
	jr nz, .names
	call StorageFactoryLivePointer
	ld a, 6
	call .write_live
	ld de, 7
	add hl, de
	ld a, $ff
	call .write_live
	and a
	ret
.read
	ld a, [STORAGE_OWNER_KIND]
	ld c, a
	ld a, [STORAGE_OWNER_INDEX]
	ld e, a
	ld a, [STORAGE_TARGET]
	jmp StorageReadFactoryMember
.write_live
	push bc
	ld c, a
	ld a, 1
	ldh [rSVBK], a
	ld [hl], c
	ld a, 5
	ldh [rSVBK], a
	pop bc
	ret

; A selected image bank. Check both snapshots plus the associated menu
; state. Inactive ownership is explicit and canonical across all 868 bytes.
StorageCheckFactoryOwners::
	ld c, 0
	call StorageCheckFactorySnapshot
	ret c
	ld a, [STORAGE_TARGET]
	ld c, 1
	call StorageCheckFactorySnapshot
	ret c
	call StorageFactorySnapshotBase ; offers
	ld de, 428
	add hl, de
	ld de, STORAGE_STAGE
	ld b, 12
.controls
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .controls
	ld a, [STORAGE_STAGE]
	and a
	jr nz, .active
	ld hl, STORAGE_STAGE + 1
	ld b, 11
.inactive
	ld a, [hli]
	and a
	jmp nz, StorageReferenceFailure
	dec b
	jr nz, .inactive
	ld b, 0
	jmp .counts
.active
	cp BATTLE_FACTORY_CHECK
	jmp nz, StorageReferenceFailure
	ld a, [STORAGE_STAGE + 1]
	cp 4
	jmp nc, StorageReferenceFailure
	ld b, 8
	cp FACTORY_REVIEW_FINAL_TEAM
	jr nz, .cursor
	dec b
.cursor
	ld a, [STORAGE_STAGE + 2]
	cp b
	jmp nc, StorageReferenceFailure
	ld a, [STORAGE_STAGE + 9]
	cp 2
	jmp nc, StorageReferenceFailure
	ld a, [STORAGE_STAGE + 10]
	cp 4
	jmp nc, StorageReferenceFailure
	ld a, [STORAGE_STAGE + 11]
	cp $ff
	jr z, .selections
	cp 6
	jmp nc, StorageReferenceFailure
	ld a, [STORAGE_STAGE + 1]
	and a
	jr z, .selections
	cp FACTORY_REVIEW_FINAL_TEAM
	jmp nz, StorageReferenceFailure
.selections
	ld a, [STORAGE_STAGE + 3]
	cp 3
	jmp nc, StorageReferenceFailure
	ld b, a
	ld a, [STORAGE_STAGE + 4]
	cp 3
	jmp nc, StorageReferenceFailure
	ld c, a
	ld a, [STORAGE_STAGE + 1]
	cp FACTORY_SELECT_REPLACEMENTS
	jr z, .replacements
	ld a, c
	and a
	jmp nz, StorageReferenceFailure
	ld a, [STORAGE_STAGE + 1]
	cp FACTORY_SELECT_OUTGOING
	jr z, .slots
	ld a, b
	and a
	jmp nz, StorageReferenceFailure
	jr .slots
.replacements
	ld a, b
	and a
	jmp z, StorageReferenceFailure
	; During selection incoming may exceed outgoing; the UI reports wrong
	; count at confirmation, and preserves this valid tentative state.
.slots
	ld hl, STORAGE_STAGE + 5
	call .pair
	ret c
	ld b, c
	ld hl, STORAGE_STAGE + 7
	call .pair
	ret c
	ld b, 6
.counts
	ld a, [STORAGE_TARGET]
	ld c, 0
	call StorageFactorySnapshotPointer
	ld a, [hl]
	cp b
	jmp nz, StorageReferenceFailure
	ld a, [STORAGE_TARGET]
	ld c, 1
	call StorageFactorySnapshotPointer
	ld a, [hl]
	cp b
	jmp nz, StorageReferenceFailure
	and a
	ret
.pair
	ld a, b
	and a
	ret z
	ld a, [hli]
	cp 6
	jmp nc, StorageReferenceFailure
	dec b
	jr nz, .second
	and a
	ret
.second
	ld d, a
	ld a, [hl]
	cp 6
	jmp nc, StorageReferenceFailure
	cp d
	jmp z, StorageReferenceFailure
	and a
	ret
