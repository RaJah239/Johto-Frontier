; COW roots: validated A/B references plus working directory. Existing
; WRAM2 allocation bitmaps are reused; no linked RAM is added. Enter in
; WRAM5 with SRAM enabled/selected bank 1. No pending reservation may be
; discarded by rebuilding. Caller has admitted image owner semantics.
DEF STORAGE_ALLOCATION EQU $d1d2
DEF STORAGE_ALLOCATION_STATUS EQU $d560

StorageBuildAllocationMap::
	cp 4
	jmp nc, StorageReferenceFailure
	jr StorageBuildAllocationMapCommon
; Internal frozen-operation fast path. Both image bodies/graphs/records
; have ALREADY passed complete admission, and immutable PC media has not
; changed since. Never use this entry for boot selection or untrusted data.
StorageBuildAdmittedAllocationMap:
	cp 4
	jmp nc, StorageReferenceFailure
	or $40
StorageBuildAllocationMapCommon:
	ld [STORAGE_ALLOCATION_STATUS], a
	ld a, 2
	ldh [rSVBK], a
	ld hl, STORAGE_ALLOCATION
	ld b, 44
	xor a
.clear
	ld [hli], a
	dec b
	jr nz, .clear
	ld a, 5
	ldh [rSVBK], a
	ld a, [STORAGE_ALLOCATION_STATUS]
	bit 0, a
	jr z, .a
	xor a
	ld [MBC3SRamBank], a
	ld hl, $a600
	call StorageCheckAllocationImage
	jr c, .failure
	call StorageMergeAllocationBitmap
.a
	ld a, [STORAGE_ALLOCATION_STATUS]
	bit 1, a
	jr z, .working
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, $a000
	call StorageCheckAllocationImage
	jr c, .failure
	call StorageMergeAllocationBitmap
.working
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, $b84e
	call StorageCheckReferences
	jr c, .failure
	call StorageMergeAllocationBitmap
	ld hl, STORAGE_ALLOCATION_STATUS
	res 6, [hl]
	set 7, [hl]
	and a
	ret
.failure
	ld a, 1
	ld [MBC3SRamBank], a
	scf
	ret

; Fast path when Image A and Image B were JUST mirrored byte-for-byte in
; StorageCommitDraft and STORAGE_BITMAP still holds their validated 44-byte
; reference bitmap from StorageGeneratePoolMetadata. Merges working directory.
StorageBuildMirroredAllocationMap:
	ld a, 3
	ld [STORAGE_ALLOCATION_STATUS], a
	ld hl, STORAGE_BITMAP
	ld de, STORAGE_ALLOCATION
	ld c, 44
.copy
	ld b, [hl]
	ld a, 2
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	ld a, 5
	ldh [rSVBK], a
	inc hl
	inc de
	dec c
	jr nz, .copy
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, $b84e
	call StorageCheckReferences
	jr c, StorageBuildAllocationMapCommon.failure
	call StorageMergeAllocationBitmap
	ld hl, STORAGE_ALLOCATION_STATUS
	set 7, [hl]
	and a
	ret

IF !DEF(STORAGE_FIXED_SECTION)
; Commit-time 4-root allocation map builder (A = newly committed bank 0 or 1).
; Precondition: STORAGE_BITMAP holds the freshly validated 44-byte reference
; bitmap of bank A (just produced by StorageGeneratePoolMetadata in the same
; StorageCommitDraft call and untouched by header sealing or $a5 publication).
; Proves peer (A^1) and working (Bank 1:$b84e) directory equality via exact
; 528-byte comparison; falls back to full StorageCheckReferences + merge on
; any differing byte. Mathematically equivalent to StorageBuildAdmittedAllocationMap(3).
StorageBuildCommitAllocationMap:
	ld [STORAGE_SOURCE], a ; newly committed bank (0 or 1)
	ld a, 3
	ld [STORAGE_ALLOCATION_STATUS], a
	; Step 1: Seed STORAGE_ALLOCATION from G+1's freshly validated STORAGE_BITMAP.
	ld hl, STORAGE_BITMAP
	ld de, STORAGE_ALLOCATION
	ld c, 44
.seed
	ld b, [hl]
	ld a, 2
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	ld a, 5
	ldh [rSVBK], a
	inc hl
	inc de
	dec c
	jr nz, .seed
	; Step 2: Peer (A^1) directory vs G+1 (A) directory — exact 528B compare.
	ld a, [STORAGE_SOURCE]
	ld b, a
	call StorageDirBaseForBank ; HL = G+1 dir
	ld a, b
	xor 1
	ld c, a
	push hl
	call StorageDirBaseForBank ; HL = peer dir
	ld d, h
	ld e, l
	pop hl
	call StorageCompareDirectories
	jr z, .check_working
	ld a, [STORAGE_SOURCE]
	xor 1
	ld [MBC3SRamBank], a
	call StorageDirBaseForBank
	call StorageCheckReferences
	jmp c, StorageBuildAllocationMapCommon.failure
	call StorageMergeAllocationBitmap
.check_working
	; Step 3: Working directory (Bank 1:$b84e) vs G+1 (A) directory — exact 528B compare.
	ld a, [STORAGE_SOURCE]
	ld b, a
	call StorageDirBaseForBank ; HL = G+1 dir
	ld c, 1
	ld de, $b84e
	call StorageCompareDirectories
	jr z, .done
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, $b84e
	call StorageCheckReferences
	jmp c, StorageBuildAllocationMapCommon.failure
	call StorageMergeAllocationBitmap
.done
	ld hl, STORAGE_ALLOCATION_STATUS
	set 7, [hl]
	and a
	ret

; A = bank (0 or 1) -> HL = $a600+$e1c (bank 0) or $a000+$e1c (bank 1). Preserves B, C, DE.
StorageDirBaseForBank:
	and a
	ld hl, $a000 + $e1c
	ret nz
	ld hl, $a600 + $e1c
	ret

; Exact 528-byte (8*64 + 16) comparison of bank B:[HL] vs bank C:[DE].
; Returns z if all 528 bytes match, nz on first mismatch. Uses STORAGE_STAGE (64B)
; and STORAGE_PARITY (2B). Preserves STORAGE_BITMAP and STORAGE_SOURCE.
StorageCompareDirectories:
	ld a, b
	cp c
	jr z, .same_bank
	ld [STORAGE_PARITY], a ; bank A
	ld a, c
	ld [STORAGE_PARITY + 1], a ; bank B
	ld a, 8
.chunks
	push af
	call .chunk64
	jr nz, .diff_pop
	pop af
	dec a
	jr nz, .chunks
	ld c, 16
	jr .chunk_n
.diff_pop
	pop af
	or 1
	ret
.same_bank
	ld [MBC3SRamBank], a
	ld c, 132 ; 132 * 4 = 528 bytes
.same4
REPT 4
	ld a, [de]
	cp [hl]
	ret nz
	inc de
	inc hl
ENDR
	dec c
	jr nz, .same4
	xor a
	ret
.chunk64
	ld a, [STORAGE_PARITY]
	ld [MBC3SRamBank], a
	push de
	ld de, STORAGE_STAGE
	ld b, 16
.read4
REPT 4
	ld a, [hli]
	ld [de], a
	inc e ; STORAGE_STAGE is $d4a7..$d4e6 (single page)
ENDR
	dec b
	jr nz, .read4
	pop de
	ld a, [STORAGE_PARITY + 1]
	ld [MBC3SRamBank], a
	push hl
	ld hl, STORAGE_STAGE
	ld b, 16
.cmp4
REPT 4
	ld a, [de]
	cp [hl]
	jr nz, .cmp_diff
	inc de
	inc l
ENDR
	dec b
	jr nz, .cmp4
	pop hl
	xor a
	ret
.cmp_diff
	pop hl
	or 1
	ret
.chunk_n
	ld a, [STORAGE_PARITY]
	ld [MBC3SRamBank], a
	push de
	ld de, STORAGE_STAGE
	ld b, c
.read_n
	ld a, [hli]
	ld [de], a
	inc e
	dec b
	jr nz, .read_n
	pop de
	ld a, [STORAGE_PARITY + 1]
	ld [MBC3SRamBank], a
	push hl
	ld hl, STORAGE_STAGE
	ld b, c
.cmp_n
	ld a, [de]
	cp [hl]
	jr nz, .cmp_diff
	inc de
	inc l
	dec b
	jr nz, .cmp_n
	pop hl
	xor a
	ret
ENDC

StorageCheckAllocationImage:
	push af
	ld a, [STORAGE_ALLOCATION_STATUS]
	bit 6, a
	jr nz, .admitted
	pop af
	jmp StorageCheckPCIntegrity
.admitted
	pop af
	ld de, $e1c
	add hl, de
	jmp StorageCheckReferences

StorageMergeAllocationBitmap:
	ld hl, STORAGE_BITMAP
	ld de, STORAGE_ALLOCATION
	ld c, 44
.byte
	ld b, [hl]
	ld a, 2
	ldh [rSVBK], a
	ld a, [de]
	or b
	ld [de], a
	ld a, 5
	ldh [rSVBK], a
	inc hl
	inc de
	dec c
	jr nz, .byte
	ret

; Reserve one unreferenced physical slot, preserving MIN_MONDB_SLACK.
; A=entry/E=pool bit, carry clear. On carry A=1 needs save, A=2 unavailable.
; Bitmap changes only on success; no SRAM store or bank change. Publish
; the new checked record before transferring the reservation into working
; roots. Never rebuild while an unpublished reservation is outstanding.
StorageReserveCOWEntry::
	ld a, [STORAGE_ALLOCATION_STATUS]
	bit 7, a
	jr z, .unavailable
	xor a
	ld [STORAGE_CANDIDATE], a
	ld a, 2
	ldh [rSVBK], a
	ld hl, STORAGE_ALLOCATION
	ld de, 0
	call StorageCountPoolFree
	call StorageCountPoolFree
	ld a, 5
	ldh [rSVBK], a
	ld a, d
	and a
	jr nz, .reserve
	ld a, e
	and a
	jr z, .unavailable
	cp MIN_MONDB_SLACK + 1
	jr nc, .reserve
	ld a, 1
	scf
	ret
.unavailable
	ld a, 2
	scf
	ret
.reserve
	ld a, [STORAGE_CANDIDATE]
	dec a
	ld c, a
	and 7
	ld l, a
	ld h, 0
	ld de, StorageReferenceBits
	add hl, de
	ld b, [hl]
	ld a, c
	srl a
	srl a
	srl a
	ld e, a
	ld d, 0
	ld hl, STORAGE_ALLOCATION
	add hl, de
	ld a, [STORAGE_TRIAL]
	and a
	jr z, .mark
	ld de, 22
	add hl, de
.mark
	ld a, 2
	ldh [rSVBK], a
	ld a, [hl]
	and b
	jr nz, .conflict
	ld a, [hl]
	or b
	ld [hl], a
	ld a, 5
	ldh [rSVBK], a
	ld a, [STORAGE_TRIAL]
	ld e, a
	ld a, [STORAGE_CANDIDATE]
	and a
	ret
.conflict
	ld a, 5
	ldh [rSVBK], a
	jr .unavailable

; HL advances one 22-byte map, DE accumulates free entries. WRAM2 only.
; First free candidate is bridged explicitly to WRAM5 through registers.
StorageCountPoolFree:
	ld c, 1
.byte
	ld a, [hl]
	ld b, 8
.bit
	rra
	push af
	jr c, .used
	inc de
	ld a, d
	and a
	jr nz, .used
	ld a, e
	cp 1
	jr nz, .used
	ld a, 5
	ldh [rSVBK], a
	ld a, c
	ld [STORAGE_CANDIDATE], a
	ld a, l
	cp LOW(STORAGE_ALLOCATION + 22)
	ld a, 0
	adc 0
	xor 1
	ld [STORAGE_TRIAL], a
	ld a, 2
	ldh [rSVBK], a
.used
	pop af
	inc c
	push af
	ld a, c
	cp 175
	jr z, .done
	pop af
	dec b
	jr nz, .bit
	inc hl
	jr .byte
.done
	pop af
	inc hl
	ret

; Count total free physical slots across Pool 0 + Pool 1 in STORAGE_ALLOCATION.
; Enter/exit in WRAM5. Returns DE = free slot count (0..348). Clobbers A, BC, HL.
StorageCountTotalFreeSlots::
	ld a, 2
	ldh [rSVBK], a
	ld hl, STORAGE_ALLOCATION
	ld de, 0
	call StorageCountPoolFree
	call StorageCountPoolFree
	ld a, 5
	ldh [rSVBK], a
	ret
