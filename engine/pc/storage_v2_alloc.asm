; S2c isolated Candidate D SRAM-backed allocation bitmap, pool-agnostic
; copy-on-write allocator, and transaction reserve management.
; Not linked into production ROM during S2c; built only into tests/storage/storage_v2.gbc.
;
; Entry conventions:
;   - Caller owns SRAM enable ($0a written to MBC3SRamEnable).
;   - Public routines preserve caller rSVBK (switching to WRAM5 internally) and
;     restore MBC3SRamBank = 1 on every exit path (except CheckDirectoryReferences,
;     which reads from the caller-selected SRAM bank without switching it).
;   - sV2StorageAllocMap (SRAM Bank 1 $bdfe..$be2d, 48 B) is a reconstructible
;     cache guarded by V2_ALLOC_STATUS bit 7 AND V2_ALLOC_CRC (CRC16-CCITT-FALSE
;     over all 48 bytes) AND unused tail-bit checks (bytes 24 and 47 bits 6..7 == 0).
;   - Any CRC16 or tail-bit mismatch while bit 7 is set increments V2_CORRUPT_DETECTS
;     and automatically reconstructs sV2StorageAllocMap from validated G U G-1 U W
;     before permitting any reservation or count.

INCLUDE "constants/storage_v2_constants.asm"

StorageV2_AllocStart::

StorageV2_RefBits:
	db 1, 2, 4, 8, 16, 32, 64, 128

; Validate visible slot BC < V2_VISIBLE_SLOTS (360 = $0168).
; Preserves BC, DE, HL. Carry set, A = V2_ERR_BAD_SLOT on failure.
StorageV2_CheckVisibleSlot:
	ld a, b
	and a
	ret z
	cp HIGH(V2_VISIBLE_SLOTS) ; 1
	jr nz, .bad
	ld a, c
	cp LOW(V2_VISIBLE_SLOTS) ; 104
	jr nc, .bad
	and a
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; Compute bit mask in B and byte offset (0..47) in DE for physical (D=pool, E=entry).
; Caller must have already validated D < 2 and 1 <= E <= pool_limit.
; Returns: B = bit mask, DE = byte offset (0..24 for Pool 0, 25..47 for Pool 1).
; Preserves HL. Clobbers A, C.
StorageV2_PhysicalBitPos:
	push hl
	ld a, e
	dec a
	ld c, a
	and 7
	ld l, a
	ld h, 0
	push de
	ld de, StorageV2_RefBits
	add hl, de
	ld b, [hl]
	pop de
	ld a, c
	srl a
	srl a
	srl a
	ld c, a ; byte offset within pool
	ld a, d
	and a
	ld a, c
	jr z, .done
	add V2_POOL0_BITMAP_BYTES ; +25 for Pool 1
.done
	ld e, a
	ld d, 0
	pop hl
	ret

; Validate 594-byte 18-box directory at HL in the CURRENTLY SELECTED SRAM bank.
; Populates transient 48-byte V2_BITMAP ($d512..$d541) in WRAM5.
; Rejects out-of-SRAM pointers, reserved high nibble of Banks[2] ($f0),
; (entry==0 && pool==1), out-of-range entry (Pool 0 > 198, Pool 1 > 182),
; and duplicate physical references within the directory.
; Does NOT switch MBC3SRamBank or mutate SRAM. Preserves rSVBK.
; On error: Carry set, A = V2_ERR_DIR_INVALID.
StorageV2_CheckDirectoryReferences::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, h
	cp $a0
	jr c, .fail
	cp $c0
	jr nc, .fail
	push hl
	ld de, V2_DIR_SIZE - 1
	add hl, de
	ld a, h
	cp $c0
	pop hl
	jr nc, .fail
	; Zero transient 48-byte V2_BITMAP
	push hl
	ld hl, V2_BITMAP
	ld b, V2_ALLOC_BITMAP_SIZE
	xor a
.clear
	ld [hli], a
	dec b
	jr nz, .clear
	pop hl
	ld a, V2_NUM_BOXES
	ld [V2_BOX_COUNT], a
.box
	; Verify reserved high nibble of box + 22 (Banks[2]) is 0
	push hl
	ld bc, 22
	add hl, bc
	ld a, [hl]
	and $f0
	pop hl
	jr nz, .fail
	; DE = box + 20 (Banks[0])
	ld d, h
	ld e, l
	ld a, e
	add 20
	ld e, a
	jr nc, .bank_ptr_ok
	inc d
.bank_ptr_ok
	ld c, 8
	call .group
	jr c, .fail
	inc de
	ld c, 8
	call .group
	jr c, .fail
	inc de
	ld c, 4
	call .group
	jr c, .fail
	; HL is at box + 20; advance 13 bytes to next 33-byte box
	ld de, 13
	add hl, de
	ld a, [V2_BOX_COUNT]
	dec a
	ld [V2_BOX_COUNT], a
	jr nz, .box
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_DIR_INVALID
	scf
	ret

.group
	ld a, [de]
	ld b, a
.slot_loop
	ld a, [hli]
	and a
	jr nz, .occupied
	rrc b
	jr c, .group_fail ; entry==0 with pool==1 is invalid
	dec c
	jr nz, .slot_loop
	and a
	ret
.occupied
	rrc b
	jr c, .occ_p1
	cp V2_POOL0_TOTAL + 1 ; 199
	jr nc, .group_fail
	dec a
	push hl
	push de
	push bc
	ld b, a ; idx = entry - 1
	and 7
	ld e, a
	ld d, 0
	ld hl, StorageV2_RefBits
	add hl, de
	ld c, [hl] ; bit mask
	ld a, b
	srl a
	srl a
	srl a
	ld e, a
	ld hl, V2_BITMAP
	add hl, de
	ld a, [hl]
	and c
	jr nz, .occ_dup
	ld a, [hl]
	or c
	ld [hl], a
	pop bc
	pop de
	pop hl
	dec c
	jr nz, .slot_loop
	and a
	ret
.occ_p1
	cp V2_POOL1_TOTAL + 1 ; 183
	jr nc, .group_fail
	dec a
	push hl
	push de
	push bc
	ld b, a ; idx = entry - 1
	and 7
	ld e, a
	ld d, 0
	ld hl, StorageV2_RefBits
	add hl, de
	ld c, [hl] ; bit mask
	ld a, b
	srl a
	srl a
	srl a
	ld e, a
	ld hl, V2_BITMAP + V2_POOL0_BITMAP_BYTES
	add hl, de
	ld a, [hl]
	and c
	jr nz, .occ_dup
	ld a, [hl]
	or c
	ld [hl], a
	pop bc
	pop de
	pop hl
	dec c
	jr nz, .slot_loop
	and a
	ret
.occ_dup
	pop bc
	pop de
	pop hl
.group_fail
	scf
	ret

; Fast O(360) probe: check if physical (D = pool 0..1, E = entry 1..198) appears
; anywhere in the 594-byte directory at HL in the CURRENTLY SELECTED SRAM bank.
; Preserves DE. Clobbers A, BC, HL. Returns Carry set if FOUND, Carry clear if absent.
StorageV2_IsRefInDirectory::
	ld b, V2_NUM_BOXES
.box
	ld c, V2_MONS_PER_BOX
.slot
	ld a, [hli]
	cp e
	jr z, .match
	dec c
	jr nz, .slot
.next_box
	ld a, l
	add 13
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	dec b
	jr nz, .box
	and a
	ret
.match
	; HL is at box_base + (20 - c) + 1; slot_in_box = 20 - c; box_base + 20 = HL + (c - 1).
	push hl
	push bc
	push de
	ld a, V2_MONS_PER_BOX
	sub c
	ld b, a ; slot_in_box (0..19)
	ld a, c
	dec a
	add l
	ld l, a
	jr nc, .m_nc1
	inc h
.m_nc1
	ld a, b
	srl a
	srl a
	srl a
	add l
	ld l, a
	jr nc, .m_nc2
	inc h
.m_nc2
	ld c, [hl] ; bank selector byte for this group
	ld a, b
	and 7
	ld e, a
	ld d, 0
	ld hl, StorageV2_RefBits
	add hl, de
	ld a, c
	and [hl]
	ld b, 0
	jr z, .m_got_pool
	inc b
.m_got_pool
	pop de ; D = target pool, E = target entry
	ld a, b
	cp d
	pop bc
	pop hl
	jr z, .found
	dec c
	jr nz, .slot
	jr .next_box
.found
	scf
	ret

; Independent ownership check across ALL active directories (G, G-1, and W).
; Input: D = pool (0..1), E = entry (1..198).
; Preserves DE, rSVBK. Restores MBC3SRamBank = 1.
; Returns Carry set if (D, E) is referenced by ANY active root or working dir.
StorageV2_IsRefProtected::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, [V2_ALLOC_STATUS]
	bit 0, a
	jr z, .check_a
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageBDirectory
	call StorageV2_IsRefInDirectory
	jr c, .protected
.check_a
	ld a, [V2_ALLOC_STATUS]
	bit 1, a
	jr z, .check_w
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageADirectory
	call StorageV2_IsRefInDirectory
	jr c, .protected
.check_w
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageDirectory
	call StorageV2_IsRefInDirectory
	jr c, .protected
	pop af
	ldh [rSVBK], a
	and a
	ret
.protected
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	scf
	ret

; Safe incremental reclamation of ONE replaced/released physical ref (D, E).
; Clears (D, E) in sV2StorageAllocMap ONLY if StorageV2_IsRefProtected proves
; (D, E) is absent from G, G-1, AND W. Refreshes V2_ALLOC_CRC and increments
; V2_INCR_UPDATES. Assumes WRAM5 active. Restores MBC3SRamBank = 1.
StorageV2_TryReclaimOldRef:
	ld a, e
	and a
	ret z ; empty slot had nothing to reclaim
	; Remove a working-only contribution even if a failed draft still protects it.
	call StorageV2_IsRefInActiveCore
	jr c, .check_ownership
	ld hl, V2_STAGE + 4
	ld b, 1
	call StorageV2_ReadRecordRaw
	call StorageV2_ToggleWorkingWitness
.check_ownership
	call StorageV2_IsRefProtected
	jr c, .still_used
	call StorageV2_PhysicalBitPos ; B = mask, DE = byte offset 0..47
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageAllocMap
	add hl, de
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	call StorageV2_RefreshAllocCRC
.still_used
	ld hl, V2_INCR_UPDATES
	jr StorageV2_Inc16

; Merge WRAM5 V2_BITMAP (48 B) into SRAM Bank 1 sV2StorageAllocMap (48 B).
; Assumes WRAM5 active. Switches MBC3SRamBank to 1. Clobbers A, BC, DE, HL.
StorageV2_MergeBitmapToSRAM:
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, V2_BITMAP
	ld de, sV2StorageAllocMap
	ld c, V2_ALLOC_BITMAP_SIZE
.loop
	ld a, [de]
	or [hl]
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .loop
	ret

; Compute CRC16-CCITT-FALSE of SRAM Bank 1 sV2StorageAllocMap (48 B) -> DE.
; Assumes WRAM5 active, SRAM Bank 1 selected. Clobbers A, BC, HL.
StorageV2_ComputeAllocMapCRC:
	ld hl, sV2StorageAllocMap
	ld bc, V2_ALLOC_BITMAP_SIZE
	jmp PackedPC45_CRC16

; Update V2_ALLOC_CRC in WRAM5 from current SRAM Bank 1 sV2StorageAllocMap.
; Assumes WRAM5 active, SRAM Bank 1 selected. Clobbers A, BC, DE, HL.
StorageV2_RefreshAllocCRC:
	call StorageV2_ComputeAllocMapCRC
	ld a, e
	ld [V2_ALLOC_CRC], a
	ld a, d
	ld [V2_ALLOC_CRC + 1], a
	ret

; Increment 16-bit LE counter at HL in WRAM5. Clobbers A, HL.
StorageV2_Inc16:
	inc [hl]
	ret nz
	inc hl
	inc [hl]
	ret

; Reconstruct SRAM Bank 1 sV2StorageAllocMap (48 B) from validated G U G-1 U W.
; Input: A = root status mask (bits 0..3: b0=ImageB, b1=ImageA, b2=mirrored, b3=latestA).
; Clears any pending reservation, validates every active root directory + working
; directory, writes union into sV2StorageAllocMap, updates V2_ALLOC_CRC, sets bit 7
; of V2_ALLOC_STATUS, increments V2_REBUILD_COUNT.
; Preserves rSVBK. Always restores MBC3SRamBank = 1 on exit.
; On error: Carry set, A = V2_ERR_DIR_INVALID, V2_ALLOC_STATUS bit 7 = 0.
StorageV2_BuildAllocationMap::
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, b
	cp $10
	jr nc, .fail
	ld [V2_ALLOC_STATUS], a ; bit 7 cleared while building
	ld a, $ff
	ld [V2_PENDING_POOL], a
	; Clear 48-byte sV2StorageAllocMap in SRAM Bank 1
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageAllocMap
	ld b, V2_ALLOC_BITMAP_SIZE
	xor a
.clear
	ld [hli], a
	dec b
	jr nz, .clear
	; Root B (Image B directory in SRAM Bank 0)
	ld a, [V2_ALLOC_STATUS]
	bit 0, a
	jr z, .check_a
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageBDirectory
	call StorageV2_CheckDirectoryReferences
	jr c, .fail
	call StorageV2_MergeBitmapToSRAM
.check_a
	; Root A (Image A directory in SRAM Bank 1)
	ld a, [V2_ALLOC_STATUS]
	bit 1, a
	jr z, .check_working
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageADirectory
	call StorageV2_CheckDirectoryReferences
	jr c, .fail
	call StorageV2_MergeBitmapToSRAM
.check_working
	; Working directory W (SRAM Bank 1)
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageDirectory
	call StorageV2_CheckDirectoryReferences
	jr c, .fail
	call StorageV2_MergeBitmapToSRAM
	; Seal cache with CRC16 in WRAM5 and mark valid
	call StorageV2_RefreshAllocCRC
	ld hl, V2_ALLOC_STATUS
	set 7, [hl]
	ld hl, V2_REBUILD_COUNT
	call StorageV2_Inc16
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, V2_ALLOC_STATUS
	res 7, [hl]
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_DIR_INVALID
	scf
	ret

; Verify sV2StorageAllocMap cache integrity (validity bit 7, unused tail bits, CRC16).
; If invalid (cold boot) or corrupted (CRC16/tail mismatch while bit 7 set),
; automatically reconstructs sV2StorageAllocMap from G U G-1 U W before returning.
; Increments V2_CORRUPT_DETECTS when silent SRAM corruption is caught with bit 7 set.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
; On error (directory itself corrupt): Carry set, A = V2_ERR_DIR_INVALID.
StorageV2_VerifyOrRebuildAllocMap::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, [V2_ALLOC_STATUS]
	bit 7, a
	jr z, .do_rebuild
	; Cache claims valid: verify unused tail bits and CRC16 over SRAM Bank 1
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, [sV2StorageAllocMap + V2_POOL0_BITMAP_BYTES - 1]
	and $c0
	jr nz, .corrupt
	ld a, [sV2StorageAllocMap + V2_ALLOC_BITMAP_SIZE - 1]
	and $c0
	jr nz, .corrupt
	call StorageV2_ComputeAllocMapCRC
	ld a, [V2_ALLOC_CRC]
	cp e
	jr nz, .corrupt
	ld a, [V2_ALLOC_CRC + 1]
	cp d
	jr nz, .corrupt
	pop af
	ldh [rSVBK], a
	xor a
	ret
.corrupt
	ld hl, V2_CORRUPT_DETECTS
	call StorageV2_Inc16
.do_rebuild
	ld a, [V2_ALLOC_STATUS]
	and $0f
	call StorageV2_BuildAllocationMap
	jr c, .fail
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_DIR_INVALID
	scf
	ret

; Scan one pool in sV2StorageAllocMap (SRAM Bank 1 selected, WRAM5 active).
; Input: HL = pool bitmap start, B = pool capacity (198 or 182),
;        C = pool index (0 or 1), DE = running free count.
; Updates DE (free count) and records first free slot into V2_CANDIDATE_POOL/ENTRY
; when V2_CANDIDATE_ENTRY == 0. Advances HL past the pool bytes.
StorageV2_ScanPoolFree:
	push bc ; save B=limit, C=pool
	ld c, 1 ; current 1-based entry
.byte_loop
	ld a, [hli]
	push hl
	ld l, a ; byte value
	ld h, 8 ; bits remaining in byte
.bit_loop
	rr l
	jr c, .used
	inc de
	ld a, [V2_CANDIDATE_ENTRY]
	and a
	jr nz, .used
	ld a, c
	ld [V2_CANDIDATE_ENTRY], a
	; Recover pool index from stack: [sp] = saved HL, [sp+2] = saved BC (C = pool)
	push hl
	ld hl, sp + 4
	ld a, [hl] ; C = pool
	ld [V2_CANDIDATE_POOL], a
	pop hl
.used
	ld a, c
	cp b ; reached pool capacity?
	jr z, .done_pool
	inc c
	dec h
	jr nz, .bit_loop
	pop hl
	jr .byte_loop
.done_pool
	pop hl
	pop bc
	ret

; Verify/rebuild allocation cache and count total free physical slots (0..380).
; Returns DE = free slot count (0..380), and populates V2_CANDIDATE_POOL/ENTRY
; with first free physical slot (V2_CANDIDATE_ENTRY == 0 if none).
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_CountFreeSlots::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	call StorageV2_VerifyOrRebuildAllocMap
	jr c, .fail
	xor a
	ld [V2_CANDIDATE_ENTRY], a
	ld [V2_CANDIDATE_POOL], a
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageAllocMap
	ld de, 0
	ld b, V2_POOL0_TOTAL ; 198
	ld c, 0
	call StorageV2_ScanPoolFree
	ld b, V2_POOL1_TOTAL ; 182
	ld c, 1
	call StorageV2_ScanPoolFree
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_DIR_INVALID
	scf
	ret

; Reserve one unreferenced physical slot (pool-agnostic across 198+182=380),
; preserving V2_MIN_MONDB_SLACK (10).
; Auto-verifies (and auto-rebuilds on corruption) sV2StorageAllocMap before reserving.
; On success: nc, D = pool (0..1), E = 1-based entry, A = 0; bit marked in
;             sV2StorageAllocMap, V2_ALLOC_CRC updated, V2_PENDING_POOL/ENTRY set.
; On failure: c, A = error code (1=need save/reclaim, 2=unavailable, 3=dir invalid,
;             6=pending reservation already active).
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_ReserveCOWEntry::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, [V2_PENDING_POOL]
	cp $ff
	jr nz, .err_pending
	call StorageV2_CountFreeSlots
	jr c, .err_dir
	; Require DE > V2_MIN_MONDB_SLACK (10)
	ld a, d
	and a
	jr nz, .can_reserve
	ld a, e
	and a
	jr z, .err_unavail
	cp V2_MIN_MONDB_SLACK + 1
	jr nc, .can_reserve
	ld a, V2_ERR_NEED_RECLAIM
	jr .fail_a
.err_pending
	ld a, V2_ERR_PENDING_ACTIVE
	jr .fail_a
.err_dir
	ld a, V2_ERR_DIR_INVALID
	jr .fail_a
.err_unavail
	ld a, V2_ERR_UNAVAILABLE
.fail_a
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, b
	scf
	ret
.can_reserve
	ld a, [V2_CANDIDATE_POOL]
	ld d, a
	ld a, [V2_CANDIDATE_ENTRY]
	ld e, a
	and a
	jr z, .err_unavail
	push de
	call StorageV2_PhysicalBitPos ; B = mask, DE = byte offset 0..47
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageAllocMap
	add hl, de
	ld a, [hl]
	and b
	jr nz, .conflict
	ld a, [hl]
	or b
	ld [hl], a
	call StorageV2_RefreshAllocCRC
	pop de
	ld a, d
	ld [V2_PENDING_POOL], a
	ld a, e
	ld [V2_PENDING_ENTRY], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.conflict
	pop de
	jr .err_unavail

; Release an unpublished COW reservation recorded in V2_PENDING_POOL/ENTRY.
; Safe no-op if V2_PENDING_POOL == $ff. Refreshes V2_ALLOC_CRC.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_ReleaseCOWReservation::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, [V2_PENDING_POOL]
	cp $ff
	jr z, .done
	ld d, a
	ld a, [V2_PENDING_ENTRY]
	ld e, a
	call StorageV2_PhysicalBitPos ; B = mask, DE = byte offset
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageAllocMap
	add hl, de
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	call StorageV2_RefreshAllocCRC
	ld a, $ff
	ld [V2_PENDING_POOL], a
.done
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret

; Compute working directory entry pointer for checked visible slot BC (0..359).
; Returns: HL = entry byte in sV2StorageDirectory, E = slot within box (0..19), D = 0.
; Clobbers A, BC.
StorageV2_WorkingSlotPointer:
	ld h, b
	ld l, c
	ld c, 0 ; box index 0..17
.divide
	ld a, h
	and a
	jr nz, .sub20
	ld a, l
	cp V2_MONS_PER_BOX
	jr c, .rem
.sub20
	ld a, l
	sub V2_MONS_PER_BOX
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	inc c
	jr .divide
.rem
	ld e, l
	ld d, 0
	push de
	; box_offset = box_index * 33 = box_index * 32 + box_index
	ld l, c
	ld h, 0
	ld b, h
REPT 5
	add hl, hl
ENDR
	add hl, bc
	ld bc, sV2StorageDirectory
	add hl, bc
	pop de
	add hl, de
	ret

; Given HL = entry byte in sV2StorageDirectory and E = slot within box (0..19),
; return HL = selector byte (box + 20..22) and B = bit mask for slot E.
; Clobbers A, C, DE.
StorageV2_WorkingSelector:
	ld a, e
	ld c, a
	and 7
	ld e, a
	ld d, 0
	push hl
	ld hl, StorageV2_RefBits
	add hl, de
	ld b, [hl]
	pop hl
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc 0
	ld h, a ; box base
	ld a, c
	srl a
	srl a
	srl a
	add V2_MONS_PER_BOX ; +20
	ld e, a
	ld d, 0
	add hl, de
	ret

; Read working directory pointer for visible slot BC (0..359) -> D = pool, E = entry.
; Preserves BC, rSVBK. Restores MBC3SRamBank = 1. Carry on bad slot.
StorageV2_GetWorkingPointer::
	call StorageV2_CheckVisibleSlot
	ret c
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	push bc
	ld a, 1
	ld [MBC3SRamBank], a
	call StorageV2_WorkingSlotPointer
	ld a, [hl]
	push af ; save entry
	call StorageV2_WorkingSelector
	ld a, [hl]
	and b
	ld d, 0
	jr z, .got_pool
	inc d
.got_pool
	pop af
	ld e, a
	pop bc
	pop af
	ldh [rSVBK], a
	ld a, e
	and a
	jr nz, .check_record
	ld a, d
	and a
	jr nz, .bad_ref ; empty entries must have pool zero
	xor a
	ret
.check_record
	call StorageV2_PoolRecordAddress
	jr c, .bad_ref
	xor a
	ret
.bad_ref
	ld a, V2_ERR_DIR_INVALID
	scf
	ret

; Publish (D = pool 0..1, E = entry 0..198) into sV2StorageDirectory at checked slot BC.
; Assumes SRAM Bank 1 selected, WRAM5 active. Preserves DE. Clobbers A, BC, HL.
StorageV2_PublishWorkingPointer:
	push de
	ld a, 1
	ld [MBC3SRamBank], a
	call StorageV2_WorkingSlotPointer ; HL = entry byte, E = slot_in_box
	pop bc ; B = pool, C = entry
	push bc
	ld a, c
	ld [hl], a ; publish entry byte
	push bc
	call StorageV2_WorkingSelector ; HL = selector byte, B = bit mask
	ld a, b
	cpl
	and [hl]
	ld c, a ; cleared bit
	pop de ; D = pool, E = entry
	ld a, d
	and a
	ld a, c
	jr z, .write_sel
	or b
.write_sel
	ld [hl], a ; publish selector bit
	pop de ; restore D = pool, E = entry
	ret

; Copy 594-byte directory across SRAM banks using WRAM5 V2_BITMAP (48 B) as staging.
; Never touches V2_STAGE ($d4a5).
; Input: B = src SRAM bank, HL = src dir, C = dst SRAM bank, DE = dst dir.
; Assumes WRAM5 active. Restores MBC3SRamBank = 1.
StorageV2_CopyDir594:
	; 12 * 48 + 18 = 594 bytes
	ld a, 12
.chunk_loop
	push af
	ld a, 48
	call .copy_chunk
	pop af
	dec a
	jr nz, .chunk_loop
	ld a, 18
	call .copy_chunk
	ld a, 1
	ld [MBC3SRamBank], a
	ret
.copy_chunk
	; A = chunk len (<= 48), B = src bank, C = dst bank, HL = src, DE = dst
	push bc
	push af ; save len
	ld a, b
	ld [MBC3SRamBank], a
	pop af
	push af ; keep len on stack
	ld b, a
	push de
	ld de, V2_BITMAP
.rd
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .rd
	pop de
	pop af ; len
	pop bc ; B=src bank, C=dst bank
	push bc
	ld b, a ; len
	ld a, c
	ld [MBC3SRamBank], a
	push hl
	ld hl, V2_BITMAP
.wr
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .wr
	pop hl
	pop bc
	ret

; Isolated S2c ping-pong slack reclamation fixture:
; If both committed roots A & B are active (status & 3 == 3) and NOT mirrored
; (bit 2 == 0), mirrors latest committed directory G -> fallback directory G-1
; WITHOUT touching or committing working directory W, sets mirrored bit 2,
; rebuilds sV2StorageAllocMap = G U W, and increments V2_RECLAIM_COUNT.
; Does NOT touch V2_STAGE ($d4a5).
; NOTE: Isolated S2c fixture only; production S2e domain commit will provide
; full atomic A/B envelope sealing for G -> G-1 mirroring.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
; On failure (already mirrored, single root, or corrupt dir): Carry set.
StorageV2_ReclaimPingPongSlack::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, [V2_ALLOC_STATUS]
	ld b, a
	and 3
	cp 3
	jr nz, .cannot
	bit 2, b
	jr nz, .cannot ; already mirrored; cannot retire G without player save
	; Determine latest root G (bit 3: 1=A in Bank 1, 0=B in Bank 0)
	bit 3, b
	jr nz, .latest_is_a
	; Latest is B (Bank 0) -> mirror to A (Bank 1)
	ld b, 0
	ld hl, sV2CoreImageBDirectory
	ld c, 1
	ld de, sV2CoreImageADirectory
	jr .do_mirror
.latest_is_a
	; Latest is A (Bank 1) -> mirror to B (Bank 0)
	ld b, 1
	ld hl, sV2CoreImageADirectory
	ld c, 0
	ld de, sV2CoreImageBDirectory
.do_mirror
	call StorageV2_CopyDir594
	ld a, [V2_ALLOC_STATUS]
	and $0f
	or $04 ; mark mirrored
	call StorageV2_BuildAllocationMap
	jr c, .fail_dir
	ld hl, V2_RECLAIM_COUNT
	call StorageV2_Inc16
	pop af
	ldh [rSVBK], a
	xor a
	ret
.cannot
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_NEED_RECLAIM
	scf
	ret
.fail_dir
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_DIR_INVALID
	scf
	ret

; Preserve the staged record across a full atomic mirror. The directory-only
; reclaim remains available solely for isolated pre-domain allocator fixtures.
; 64 B temporary stack use, within the existing 255 B stack; no linked RAM.
StorageV2_ReclaimForCOW:
	ld a, [V2_DOM_D3_SEL]
	and 3
	jr z, StorageV2_ReclaimPingPongSlack
	cp 3
	jr nz, .no_reclaim
	ld a, [V2_ALLOC_STATUS]
	bit 2, a
	jr nz, .no_reclaim
	ld hl, V2_STAGE
	ld d, 32
.save
	ld c, [hl]
	inc hl
	ld b, [hl]
	inc hl
	push bc
	dec d
	jr nz, .save
	call StorageV2_MirrorCoreAtomic
	push af
	pop bc
	ld a, b
	ld [V2_DOM_SCRATCH0], a
	ld a, c
	ld [V2_DOM_SCRATCH1], a
	ld hl, V2_STAGE + 63
	ld d, 32
.restore
	pop bc
	ld [hl], b
	dec hl
	ld [hl], c
	dec hl
	dec d
	jr nz, .restore
	ld a, [V2_DOM_SCRATCH0]
	ld b, a
	ld a, [V2_DOM_SCRATCH1]
	ld c, a
	push bc
	pop af
	ret
.no_reclaim
	ld a, V2_ERR_NEED_RECLAIM
	scf
	ret

; Complete copy-on-write put into visible slot BC (0..359) from 58B canonical
; mon staging buffer at V2_STAGE ($d4a5).
; Lifecycle:
;   1. Validate BC < 360.
;   2. Encode V2_STAGE via PackedPC45_Encode (in-place 58B -> 45B; untouched on fail).
;   3. Read existing slot pointer (old_p, old_e). If non-empty and its 45B packed
;      record is byte-identical to V2_STAGE, skip allocation & write (0 allocs!).
;   4. Reserve free physical record (D, E) via StorageV2_ReserveCOWEntry; if low slack
;      (A == 1) and unmirrored ping-pong, reclaim via StorageV2_ReclaimPingPongSlack
;      and retry once.
;   5. Independent pre-write ownership guard: call StorageV2_IsRefProtected(D, E).
;      If protected (e.g., CRC16 collision on sV2StorageAllocMap), increment
;      V2_CORRUPT_DETECTS, rebuild map from G U G-1 U W, and re-reserve safely.
;   6. Write + read-back verify 45B record at (D, E) via StorageV2_WriteRecordRaw;
;      on failure, release unpublished reservation (working dir untouched).
;   7. Publish (D, E) into sV2StorageDirectory at slot BC, clear pending state.
;   8. Safe incremental reclamation of (old_p, old_e) via StorageV2_TryReclaimOldRef.
; On success: nc, D = pool, E = entry, A = 0. Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_COWPutSlot::
	call StorageV2_CheckVisibleSlot
	ret c
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	push bc ; save visible slot
	ld hl, V2_STAGE
	call PackedPC45_Encode
	jmp c, .fail_pop
	; Inspect existing slot reference for unchanged-record skip & incremental reclaim
	pop bc
	push bc
	call StorageV2_GetWorkingPointer ; D = old_pool, E = old_entry
	jmp c, .fail_pop
	ld a, d
	ld [V2_OLD_POOL], a
	ld a, e
	ld [V2_OLD_ENTRY], a
	and a
	jr z, .do_reserve
	; Compare 45B packed V2_STAGE against existing physical record in V2_PARITY
	ld hl, V2_PARITY
	ld b, 1
	call StorageV2_ReadRecordRaw
	jr c, .do_reserve
	ld hl, V2_STAGE
	ld de, V2_PARITY
	ld c, V2_RECORD_SIZE
.cmp_same
	ld a, [de]
	cp [hl]
	jr nz, .do_reserve
	inc hl
	inc de
	dec c
	jr nz, .cmp_same
	; Byte-identical record already stored in this slot: 0 allocations, 0 SRAM writes!
	pop bc
	ld a, [V2_OLD_POOL]
	ld d, a
	ld a, [V2_OLD_ENTRY]
	ld e, a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.do_reserve
	call StorageV2_ReserveCOWEntry
	jr nc, .verify_unprotected
	cp V2_ERR_NEED_RECLAIM
	jr nz, .fail_pop
	; Mirror the committed envelope without committing W; retain staged bytes.
	call StorageV2_ReclaimForCOW
	jr c, .fail_pop
	call StorageV2_ReserveCOWEntry
	jr c, .fail_pop
.verify_unprotected
	; Independent pre-write guard (closes CRC16 collision destructive-reuse gap)
	call StorageV2_IsRefProtected
	jr nc, .reserved
	; Cache falsely marked a protected record as free! Catch, rebuild, and retry once.
	ld hl, V2_CORRUPT_DETECTS
	call StorageV2_Inc16
	ld a, $ff
	ld [V2_PENDING_POOL], a
	ld a, [V2_ALLOC_STATUS]
	and $0f
	call StorageV2_BuildAllocationMap
	jr c, .fail_pop
	call StorageV2_ReserveCOWEntry
	jr c, .fail_pop
	call StorageV2_IsRefProtected
	jr nc, .reserved
	call StorageV2_ReleaseCOWReservation
	ld a, V2_ERR_UNAVAILABLE
	jr .fail_pop
.reserved
	; D = pool, E = entry
	ld hl, V2_STAGE
	ld b, 1 ; restore SRAM Bank 1
	call StorageV2_WriteRecordRaw
	jr c, .write_failed
	; Capture intended bytes still in WRAM, independently of subsequent SRAM reads.
	; GF(2) scratch overwrites STAGE[0..3], so retain the packed record in PARITY.
	push de
	ld hl, V2_STAGE
	ld de, V2_PARITY
	ld c, V2_RECORD_SIZE
.copy_witness_record
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy_witness_record
	pop de
	ld hl, V2_PARITY
	call StorageV2_ToggleWorkingWitness
	pop bc ; visible slot
	call StorageV2_PublishWorkingPointer ; preserves DE
	ld a, $ff
	ld [V2_PENDING_POOL], a
	push de ; save returned (new_pool, new_entry)
	ld a, [V2_OLD_POOL]
	ld d, a
	ld a, [V2_OLD_ENTRY]
	ld e, a
	call StorageV2_TryReclaimOldRef
	pop de
	pop af
	ldh [rSVBK], a
	xor a
	ret
.write_failed
	push af
	call StorageV2_ReleaseCOWReservation
	pop af
.fail_pop
	pop bc
.fail_a
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, b
	scf
	ret

; Directory-only release of visible slot BC (0..359). Zero physical allocations.
; Uses safe incremental bitmap maintenance (StorageV2_TryReclaimOldRef) to clear
; the released ref ONLY if unreferenced across G, G-1, and W.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_ReleaseWorkingSlot::
	call StorageV2_CheckVisibleSlot
	ret c
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	push bc
	call StorageV2_VerifyOrRebuildAllocMap
	pop bc
	jr c, .fail
	call StorageV2_GetWorkingPointer ; D = old_pool, E = old_entry
	jr c, .fail
	ld a, e
	and a
	jr z, .done ; already empty
	push de
	ld de, 0 ; pool=0, entry=0 (empty)
	call StorageV2_PublishWorkingPointer
	pop de
	call StorageV2_TryReclaimOldRef
.done
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, b
	scf
	ret

; Directory-only move or swap of visible slots BC and DE (both 0..359).
; Zero physical allocations; works even at MIN_MONDB_SLACK.
; Preflights sV2StorageDirectory before mutating either endpoint.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_SwapWorkingSlots::
	call StorageV2_CheckVisibleSlot
	ret c
	push bc
	ld b, d
	ld c, e
	call StorageV2_CheckVisibleSlot
	pop bc
	ret c
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, c
	ld [V2_SRC_SLOT], a
	ld a, b
	ld [V2_SRC_SLOT + 1], a
	ld a, e
	ld [V2_DST_SLOT], a
	ld a, d
	ld [V2_DST_SLOT + 1], a
	; Preflight working directory before any store
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageDirectory
	call StorageV2_CheckDirectoryReferences
	jr c, .fail
	; Read both endpoints into V2_STAGE + 58..61 ($d4df..$d4e2)
	ld a, [V2_SRC_SLOT]
	ld c, a
	ld a, [V2_SRC_SLOT + 1]
	ld b, a
	call StorageV2_GetWorkingPointer
	ld a, d
	ld [V2_STAGE + 58], a
	ld a, e
	ld [V2_STAGE + 59], a
	ld a, [V2_DST_SLOT]
	ld c, a
	ld a, [V2_DST_SLOT + 1]
	ld b, a
	call StorageV2_GetWorkingPointer
	ld a, d
	ld [V2_STAGE + 60], a
	ld a, e
	ld [V2_STAGE + 61], a
	; Publish swapped endpoints (same physical reference set -> bitmap unchanged)
	ld a, [V2_SRC_SLOT]
	ld c, a
	ld a, [V2_SRC_SLOT + 1]
	ld b, a
	ld a, [V2_STAGE + 60]
	ld d, a
	ld a, [V2_STAGE + 61]
	ld e, a
	call StorageV2_PublishWorkingPointer
	ld a, [V2_DST_SLOT]
	ld c, a
	ld a, [V2_DST_SLOT + 1]
	ld b, a
	ld a, [V2_STAGE + 58]
	ld d, a
	ld a, [V2_STAGE + 59]
	ld e, a
	call StorageV2_PublishWorkingPointer
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, b
	scf
	ret

; Abort all unsaved working-directory edits: restore sV2StorageDirectory <- G_dir,
; cancel any pending reservation, and rebuild sV2StorageAllocMap.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_AbortWorking::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, $ff
	ld [V2_PENDING_POOL], a
	ld a, [V2_ALLOC_STATUS]
	ld b, a
	and 3
	jr z, .clear_working ; no committed root -> clear W
	bit 3, b
	jr nz, .from_a
	; Restore from Image B (Bank 0)
	bit 0, b
	jr z, .from_a
	ld b, 0
	ld hl, sV2CoreImageBDirectory
	ld c, 1
	ld de, sV2StorageDirectory
	call StorageV2_CopyDir594
	jr .rebuild
.from_a
	bit 1, b
	jr z, .clear_working
	ld b, 1
	ld hl, sV2CoreImageADirectory
	ld c, 1
	ld de, sV2StorageDirectory
	call StorageV2_CopyDir594
	jr .rebuild
.clear_working
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageDirectory
	ld bc, V2_DIR_SIZE
.zero_w
	xor a
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .zero_w
.rebuild
	call StorageV2_ClearWorkingWitness
	ld a, [V2_ALLOC_STATUS]
	and $0f
	call StorageV2_BuildAllocationMap
	jr c, .fail
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, b
	scf
	ret

StorageV2_AllocEnd::
