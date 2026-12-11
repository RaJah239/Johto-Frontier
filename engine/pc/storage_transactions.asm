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

; Transaction-local token ($f0 | draft_bank) proving STORAGE_SOURCE was just
; validated by StorageSelectCommittedImage and copied into STORAGE_TARGET in
; this transaction. Aliases STORAGE_CANDIDATE ($d553, disjoint lifetime; $f0/$f1
; can never collide with 0 or valid slot numbers 1..174).
DEF STORAGE_TX_PC_VALID EQU $d553

; Select only fully valid images. Carry/A: 2 ambiguous generations/ties,
; 3 blank, 4 recognized interruption, 5 unsupported, 6 corrupt/unrecognized.
; Selection itself is read
; only and never trusts disposable working bytes or translation tables.
; Success A=bank, selected. Identical mirrors select A, so B is next draft.
StorageSelectCommittedImage::
	xor a
	ld [STORAGE_TX_PC_VALID], a
	call StorageSessionInvalidate
	call StorageCheckSupportedHeaders
	ret c
	; Fast path: if A and B are byte-for-byte identical, one envelope+payload
	; validation decides both images identically.
	call StorageCompareImages
	jr nz, .differ
	ld a, 1
	call StorageCheckImage
	jmp c, .none
	ld a, 1
	jmp StorageSelectImage
.differ
	; Images differ: validate 32-byte headers first (prefix, schema, CRC16,
	; guard, $a5 marker) so we can order newest-first without running two
	; full 6,190-byte CRC32 envelopes on a healthy ping-pong pair.
	xor a
	call StorageSelectImage
	call StorageImageBase
	call StorageCheckCommittedHeader
	ld b, 0
	jr c, .hdr_a
	inc b
.hdr_a
	push bc
	ld a, 1
	call StorageSelectImage
	call StorageImageBase
	call StorageCheckCommittedHeader
	pop bc
	jr c, .hdr_ready
	set 1, b
.hdr_ready
	ld a, b
	and a
	jmp z, .none
	cp 1
	jr z, .only_b_hdr
	cp 2
	jr z, .only_a_hdr
	; Both 32-byte headers are valid (and bytes already known to differ).
	; Compare validated generations into STORAGE_STAGE to order full checks.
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
	jr c, .check_both_ambig
	and a
	jr z, .check_both_ambig ; equal generation with differing bytes
	cp 1
	jr z, .try_b_first
	; A is strictly newer: validate A's full envelope+payload first.
	ld a, 1
	call StorageCheckImage
	jr nc, .choose_a
	xor a
	call StorageCheckImage
	jr nc, .choose_b
	jr .none
.try_b_first
	; B is strictly newer: validate B's full envelope+payload first.
	xor a
	call StorageCheckImage
	jr nc, .choose_b
	ld a, 1
	call StorageCheckImage
	jr nc, .choose_a
	jr .none
.check_both_ambig
	; Ambiguous generation or equal-generation mismatch: both full images must
	; be checked so a single valid image still wins while two valid return 2.
	xor a
	call StorageCheckImage
	ld b, 0
	jr c, .ambig_a
	inc b
.ambig_a
	push bc
	ld a, 1
	call StorageCheckImage
	pop bc
	jr c, .ambig_done
	set 1, b
.ambig_done
	ld a, b
	and a
	jr z, .none
	cp 1
	jr z, .choose_b
	cp 2
	jr z, .choose_a
	jr .ambiguous
.only_b_hdr
	xor a
	call StorageCheckImage
	jr nc, .choose_b
	jr .none
.only_a_hdr
	ld a, 1
	call StorageCheckImage
	jr nc, .choose_a
	jr .none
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

; Shared tie-breaker used by StorageRepairAndRecover (A = admitted mask 0..3).
StorageChooseAdmittedImages:
	and a
	jr z, .none
	cp 1
	jr z, .choose_b
	cp 2
	jr z, .choose_a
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

; Session verification helpers (WRAM5 active, SRAM open).
; Invalidated on boot/reset (ClearWRAM), preview, load, new-game, abort,
; repair, commit entry, and any validation mismatch.
StorageSessionInvalidate::
IF !DEF(STORAGE_FIXED_SECTION)
	xor a
	ld [wStorageSessionMagic], a
	ld [wStorageSessionMagic + 1], a
	ld [wStorageSessionFlags], a
ENDC
	ret

; Record Image A (bank 1, mirrored) as session-verified.
StorageSessionRecord::
	ld a, 1
	ld b, 3
; Record committed bank A (0=B or 1=A) with flags B (1=ping-pong, 3=mirrored).
; Returns A = committed bank, Carry clear.
StorageSessionRecordBank::
IF DEF(STORAGE_FIXED_SECTION)
	and a
	ret
ELSE
	push af
	push bc
	call StorageSelectImage
	call StorageImageBase
	ld de, 8
	add hl, de ; generation at $08..$0b
	ld de, wStorageSessionGen
	ld b, 4
.copy_gen
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copy_gen
	ld de, 4
	add hl, de ; body CRC32 at $10..$13
	ld de, wStorageSessionCRC
	ld b, 4
.copy_crc
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copy_crc
	pop bc
	pop af
	ld [wStorageSessionBank], a
	ld c, a
	ld a, b
	ld [wStorageSessionFlags], a
	ld a, $53 ; 'S'
	ld [wStorageSessionMagic], a
	ld a, $56 ; 'V'
	ld [wStorageSessionMagic + 1], a
	ld a, c
	and a
	ret
ENDC

; Warm-session source selection for StorageBeginTransaction / Incremental.
; Supports alternating committed bank 0 (B) or 1 (A). Verifies magic, PC-pool
; verified flag, full envelope (CRC16 + body CRC32), and generation/CRC match.
; Falls back to full StorageSelectCommittedImage on any mismatch.
StorageSelectSessionFast:
IF DEF(STORAGE_FIXED_SECTION)
	jmp StorageSelectCommittedImage
ELSE
	ld a, [wStorageSessionMagic]
	cp $53
	jr nz, .fallback
	ld a, [wStorageSessionMagic + 1]
	cp $56
	jr nz, .fallback
	ld a, [wStorageSessionFlags]
	bit 0, a ; PC pools verified
	jr z, .fallback
	ld a, [wStorageSessionBank]
	cp 2
	jr nc, .fallback
	; Select committed bank (0 or 1) and verify its complete envelope.
	call StorageSelectImage
	jr c, .fallback
	call StorageImageBase
	call StorageCheckEnvelope
	jr c, .fallback
	; Confirm generation ($08..$0b) matches session state.
	call StorageImageBase
	ld de, 8
	add hl, de
	ld de, wStorageSessionGen
	ld b, 4
.cmp_gen
	ld a, [de]
	cp [hl]
	jr nz, .fallback
	inc hl
	inc de
	dec b
	jr nz, .cmp_gen
	; Confirm body CRC32 ($10..$13) matches session state.
	ld de, 4
	add hl, de
	ld de, wStorageSessionCRC
	ld b, 4
.cmp_crc
	ld a, [de]
	cp [hl]
	jr nz, .fallback
	inc hl
	inc de
	dec b
	jr nz, .cmp_crc
	ld a, [wStorageSessionBank]
	and a
	ret
.fallback
	call StorageSessionInvalidate
	jmp StorageSelectCommittedImage
ENDC

; Incremental transaction start: selects committed source (warm session fast
; path with full Image A envelope check, or full fallback), copies to draft,
; and seeds wStorageDraftCRC from the validated source body CRC32 ($10..$13).
StorageBeginIncrementalTransaction::
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld [STORAGE_TX_PC_VALID], a
	call StorageSelectSessionFast
	ret c
	call StorageCopySelectedToDraft
	ret c
	call StorageImageBase
	ld de, $10
	add hl, de
	ld de, wStorageDraftCRC
	ld b, 4
.seed_crc
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .seed_crc
	ld hl, wStorageSessionFlags
	set 2, [hl] ; DRAFT_CRC_VALID
	ld a, [STORAGE_TARGET]
	or $f0
	ld [STORAGE_TX_PC_VALID], a
	ld a, [STORAGE_TARGET]
	and a
	ret

; Authorized save: freeze source generation, invalidate/read back the
; older target before streaming any bytes, then overlay explicit groups
; through the capture APIs. No auto-overwrite when selection fails.
StorageBeginTransaction::
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld [STORAGE_TX_PC_VALID], a
IF !DEF(STORAGE_FIXED_SECTION)
	ld hl, wStorageSessionFlags
	res 2, [hl]
ENDC
	call StorageSelectSessionFast
	ret c
	call StorageCopySelectedToDraft
	ret c
	ld a, [STORAGE_TARGET]
	or $f0
	ld [STORAGE_TX_PC_VALID], a
	ld a, [STORAGE_TARGET]
	and a
	ret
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
	call .chunk64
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
.chunk64
	ld a, [STORAGE_SOURCE]
	ld [MBC3SRamBank], a
	push de
	ld de, STORAGE_STAGE
	ld b, 8
.read8
REPT 8
	ld a, [hli]
	ld [de], a
	inc e ; STORAGE_STAGE is $d4a7..$d4e6 (single page)
ENDR
	dec b
	jr nz, .read8
	pop de
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	push hl
	ld hl, STORAGE_STAGE
	ld b, 8
.flush8
	ld a, [hli]
.write64
	ld [de], a
	inc de
REPT 7
	ld a, [hli]
	ld [de], a
	inc de
ENDR
	dec b
	jr nz, .flush8
	pop hl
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
	xor a
	ld [STORAGE_TX_PC_VALID], a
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
; When STORAGE_TX_PC_VALID proves the peer image was just validated and copied
; into this draft in the same transaction, any pool whose 22-byte reference
; bitmap, 4-byte CRC and 47-byte parity still match the peer can safely skip
; rescanning its immutable COW records.
StorageGeneratePoolMetadata:
	call StoragePreparePoolSource
	call StorageSourcePointer
	ld de, $e1c
	add hl, de
	call StorageCheckReferences
	ret c
	ld a, [STORAGE_TARGET]
	or $f0
	ld b, a
	ld a, [STORAGE_TX_PC_VALID]
	cp b
	ld a, 0
	ld [STORAGE_TX_PC_VALID], a ; reuse mask (bits 0/1) — also consumes the $f0/$f1 token
	jr nz, .scan_pools
	call StorageCheckReusablePools
.scan_pools
	ld e, 0
.pool
	ld a, e
	ld [STORAGE_POOL_BIT], a
	ld a, [STORAGE_TX_PC_VALID]
	inc e
	dec e
	jr z, .check_bit0
	bit 1, a
	jr nz, .next_pool
	jr .do_scan
.check_bit0
	bit 0, a
	jr nz, .next_pool
.do_scan
IF !DEF(STORAGE_FIXED_SECTION)
	ld hl, wStorageSessionFlags
	res 2, [hl] ; PC pool parity/CRC rewritten -> require full body CRC32
ENDC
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
.next_pool
	ld a, [STORAGE_POOL_BIT]
	and a
	ret nz
	ld e, 1
	jr .pool

; Compare draft's 44-byte STORAGE_BITMAP (and stored pool CRC/parity) per pool
; against the committed peer image (STORAGE_TARGET ^ 1). Sets bits 0/1 of
; STORAGE_STAGE + 44 for each unchanged pool, then restores STORAGE_BITMAP and
; STORAGE_TARGET bank.
StorageCheckReusablePools:
IF !DEF(STORAGE_FIXED_SECTION)
	; Fast exact 528-byte directory comparison between draft (STORAGE_TARGET)
	; and peer (STORAGE_TARGET ^ 1). If all 528 bytes match, both pool bitmaps
	; are mathematically identical without touching STORAGE_BITMAP.
	ld a, [STORAGE_TARGET]
	ld b, a
	call StorageDirBaseForBank
	ld a, b
	xor 1
	ld [STORAGE_STAGE + 45], a
	ld c, a
	push hl
	call StorageDirBaseForBank
	ld d, h
	ld e, l
	pop hl
	call StorageCompareDirectories
	jr nz, .full_compare
	; Both directories are byte-for-byte identical: verify stored pool CRC/parity.
	ld a, [STORAGE_TARGET]
	xor 1
	ld [STORAGE_STAGE + 45], a
	ld de, $14
	ld b, 4
	call .cmp_sram_span
	jr nz, .exact_p1
	ld de, $17f0
	ld b, 47
	call .cmp_sram_span
	jr nz, .exact_p1
	ld hl, STORAGE_TX_PC_VALID
	set 0, [hl]
.exact_p1
	ld de, $18
	ld b, 4
	call .cmp_sram_span
	jr nz, .exact_done
	ld de, $17f0 + 47
	ld b, 47
	call .cmp_sram_span
	jr nz, .exact_done
	ld hl, STORAGE_TX_PC_VALID
	set 1, [hl]
.exact_done
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	ret
.full_compare
ENDC
	; Save draft's 44-byte bitmap into STORAGE_STAGE + 0..43.
	ld hl, STORAGE_BITMAP
	ld de, STORAGE_STAGE
	ld b, 44
.save_bm
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .save_bm
	; Build peer's 44-byte bitmap in STORAGE_BITMAP.
	ld a, [STORAGE_TARGET]
	xor 1
	ld [STORAGE_STAGE + 45], a
	ld [MBC3SRamBank], a
	and a
	ld hl, $a000 + $e1c
	jr nz, .peer_dir
	ld hl, $a600 + $e1c
.peer_dir
	call StorageCheckReferences
	jr c, .restore
	; Check pool 0 (bitmap 0..21, CRC $14..$17, parity $17f0..$181e).
	ld hl, STORAGE_STAGE
	ld de, STORAGE_BITMAP
	ld b, 22
	call .cmp_mem
	jr nz, .check_p1
	ld de, $14
	ld b, 4
	call .cmp_sram_span
	jr nz, .check_p1
	ld de, $17f0
	ld b, 47
	call .cmp_sram_span
	jr nz, .check_p1
	ld hl, STORAGE_TX_PC_VALID
	set 0, [hl]
.check_p1
	; Check pool 1 (bitmap 22..43, CRC $18..$1b, parity $181f..$184d).
	ld hl, STORAGE_STAGE + 22
	ld de, STORAGE_BITMAP + 22
	ld b, 22
	call .cmp_mem
	jr nz, .restore
	ld de, $18
	ld b, 4
	call .cmp_sram_span
	jr nz, .restore
	ld de, $17f0 + 47
	ld b, 47
	call .cmp_sram_span
	jr nz, .restore
	ld hl, STORAGE_TX_PC_VALID
	set 1, [hl]
.restore
	; Restore draft's 44-byte bitmap and STORAGE_TARGET SRAM bank.
	ld hl, STORAGE_STAGE
	ld de, STORAGE_BITMAP
	ld b, 44
.rest_bm
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .rest_bm
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	ret

.cmp_mem
	ld a, [de]
	cp [hl]
	ret nz
	inc hl
	inc de
	dec b
	jr nz, .cmp_mem
	xor a
	ret

; Compare B bytes (<= 47) at image offset DE between peer (STORAGE_STAGE + 45)
; and draft (STORAGE_TARGET), using STORAGE_PARITY as scratch. Returns z if equal.
.cmp_sram_span
	push bc
	push de
	ld a, [STORAGE_STAGE + 45]
	ld [MBC3SRamBank], a
	and a
	ld hl, $a000
	jr nz, .peer_base
	ld hl, $a600
.peer_base
	add hl, de
	ld de, STORAGE_PARITY
.read_peer
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .read_peer
	pop de
	pop bc
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	call StorageOffsetPointer
	ld de, STORAGE_PARITY
.cmp_draft
	ld a, [de]
	cp [hl]
	ret nz
	inc hl
	inc de
	dec b
	jr nz, .cmp_draft
	xor a
	ret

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
IF !DEF(STORAGE_FIXED_SECTION)
	ld a, [wStorageSessionFlags]
	bit 2, a
	jr z, .full_body_crc
	res 2, a
	ld [wStorageSessionFlags], a
	ld a, [wStorageDraftCRC]
	ld [STORAGE_CRC], a
	ld a, [wStorageDraftCRC + 1]
	ld [STORAGE_CRC + 1], a
	ld a, [wStorageDraftCRC + 2]
	ld [STORAGE_CRC + 2], a
	ld a, [wStorageDraftCRC + 3]
	ld [STORAGE_CRC + 3], a
	jr .write_body_crc_start
ENDC
.full_body_crc
	ld de, $20
	call StorageOffsetPointer
	ld bc, $182e
	call StorageCRC32
.write_body_crc_start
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
	; Owners, PC pools, and the 6,190-byte body CRC32 were just read directly
	; from SRAM above and untouched by header writes; verify all 32 header bytes
	; (marker=0, prefix, schema, CRC16, guard, and body CRC32 readback).
	call StorageImageBase
IF DEF(STORAGE_FIXED_SECTION)
	jmp StorageCheckUncommittedEnvelope
ELSE
	jmp StorageCheckUncommittedHeader
ENDC

; Carry/A: 1 precommit failure, 2 committed but degraded redundancy.
; A degraded result disables allocation until redundancy repair succeeds.
; Production uses alternating A/B ping-pong commits (with bounded auto-mirror);
; standalone storage test ROM retains eager mirroring for isolated mirror tests.
StorageCommitDraft::
IF DEF(STORAGE_FIXED_SECTION)
	push af
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	pop af
	call StorageSelectImage
	ret c
	call StorageSealDraft
	push af
	xor a
	ld [STORAGE_TX_PC_VALID], a
	pop af
	jr c, .precommit_failure
	call StorageImageBase
	ld de, $1f
	add hl, de
	ld a, $a5
.commit
	ld [hl], a
	cp [hl]
	jr nz, .precommit_failure
	ld a, [STORAGE_TARGET]
	call StorageMirrorAdmittedImage
	jr c, .degraded
	ld a, 1
	call StorageSelectImage
	call StorageBuildMirroredAllocationMap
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
ELSE
	push af
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld [wStorageSessionMagic], a
	ld [wStorageSessionMagic + 1], a
	ld hl, wStorageSessionFlags
	res 0, [hl]
	res 1, [hl]
	pop af
	call StorageSelectImage
	ret c
	call StorageSealDraft
	push af
	xor a
	ld [STORAGE_TX_PC_VALID], a
	pop af
	jr c, .precommit_failure
	call StorageImageBase
	ld de, $1f
	add hl, de
	ld a, $a5
.commit
	ld [hl], a
	cp [hl]
	jr nz, .precommit_failure
	; Save newly committed bank (0 or 1) across peer header check & allocation build.
	ld a, [STORAGE_TARGET]
	push af
	xor 1
	call StorageSelectImage
	call StorageImageBase
	call StorageCheckCommittedHeader
	jr c, .mirror_now
	pop af ; newly committed bank (0 or 1)
	push af
	call StorageBuildCommitAllocationMap
	jr c, .mirror_now
	call StorageCountTotalFreeSlots
	ld a, d
	and a
	jr nz, .keep_ping_pong
	ld a, e
	cp MIN_MONDB_SLACK + 5
	jr c, .mirror_now
.keep_ping_pong
	pop af ; newly committed bank (0 or 1)
	ld b, 1 ; bit 0: PC pools verified, ping-pong alternating
	jmp StorageSessionRecordBank
.mirror_now
	pop af ; newly committed bank (0 or 1)
	push af
	call StorageMirrorAdmittedImage
	jr c, .degraded_pop
	ld a, 3
	call StorageBuildAdmittedAllocationMap
	jr c, .mirror_now
	pop af
	ld b, 3 ; mirrored
	jmp StorageSessionRecordBank
.degraded_pop
	pop af
.degraded
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld a, 2
	scf
	ret
.precommit_failure
	ld a, 1
	scf
	ret
ENDC

StorageRecoverCommitted::
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld [STORAGE_TX_PC_VALID], a
	call StorageSelectCommittedImage
	ret c
	ld hl, StorageWorkingSpans + 14 ; preserve live working PC dir (span 0) and mail (span 1)
	ld b, 7
	jr StorageRestoreSelectedSpans
StorageRestoreSelectedCommitted:
	ld hl, StorageWorkingSpans
	ld b, 9
StorageRestoreSelectedSpans:
	push bc
	push hl
	push af
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld [STORAGE_TX_PC_VALID], a
	pop af
	call StorageMirrorAdmittedImage
	pop hl
	pop bc
	ret c
	push bc
	push hl
	ld a, 1
	call StorageSelectImage
	ld a, 1
	ld [STORAGE_STAGE + 9], a
	pop hl
	pop bc
	ld a, b
	call StorageTransferWorkingSpans
	ret c
	ld a, 3
	call StorageBuildAdmittedAllocationMap
	ret c
	ld a, 1
	and a
	ret

; Healthy cold-load restore for a valid ping-pong A/B pair (G in A, G-1 in A^1).
; Restores working SRAM directly from A without overwriting G-1, builds the
; 4-root union allocation map (A U B U Working), and records session bank A.
StorageRestorePingPongCommitted:
	push af
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld [STORAGE_TX_PC_VALID], a
	pop af
	push af
	call StorageSelectImage
	ld a, 1
	call StorageTransferWorking
	jr c, .fail_pop
	ld a, 3
	call StorageBuildAdmittedAllocationMap
	jr c, .fail_pop
	pop af
	ld b, 1
	jmp StorageSessionRecordBank
.fail_pop
	pop af
	scf
	ret

IF !DEF(STORAGE_FIXED_SECTION)
; Pre-allocation ping-pong slack reclamation: mirrors the ALREADY-COMMITTED
; newest image G onto G-1 (never commits unsaved working state W), then
; rebuilds STORAGE_ALLOCATION = G U W so all unsaved COW records remain
; protected. Returns nc on success; c with A=1 if not in unmirrored ping-pong
; state, or c with A=2 if mirroring/rebuild failed (degraded).
StorageReclaimPingPongSlack:
	ld a, [STORAGE_ALLOCATION_STATUS]
	cp $83
	jr nz, .not_applicable
	ld a, [wStorageSessionMagic]
	cp $53
	jr nz, .not_applicable
	ld a, [wStorageSessionMagic + 1]
	cp $56
	jr nz, .not_applicable
	ld a, [wStorageSessionFlags]
	bit 1, a
	jr nz, .not_applicable
	ld a, [wStorageSessionBank]
	cp 2
	jr nc, .not_applicable
	push af
	call StorageMirrorAdmittedImage
	jr c, .mirror_fail
	ld a, 3
	call StorageBuildAdmittedAllocationMap
	jr c, .mirror_fail
	pop af
	ld b, 3 ; mirrored, PC pools verified
	jmp StorageSessionRecordBank
.mirror_fail
	pop af
	call StorageSessionInvalidate
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	ld a, 2
	scf
	ret
.not_applicable
	ld a, 1
	scf
	ret
ENDC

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
