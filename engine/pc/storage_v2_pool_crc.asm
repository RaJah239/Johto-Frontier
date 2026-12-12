; S2f Fixed-Slot GF(2) Incremental Pool CRC32, XOR Parity & Erasure Recovery.
; Built ONLY into tests/storage/storage_v2.gbc during S2f; never linked into production.
;
; Canonical logical pool streams (strict logical slot order 1..N_p):
;   Pool 0 (N_0 = 198): 1..182 (Bank 2), 183..188 (Bank 0 ov), 189..198 (Bank 1 ov) = 8,910 B
;   Pool 1 (N_1 = 182): 1..182 (Bank 3)                                             = 8,190 B
;   Slot e contributes raw_45_bytes(pool, e) if referenced by Dir(I), else 0x00^45.
;
; Requires INCLUDE "engine/pc/storage_crc32_matrices.asm" immediately preceding this file
; so Matrix 13 (shift by 8,192 zero bytes) extends StorageCRC32ShiftMatrices to 0..16,383 B!

INCLUDE "constants/storage_v2_constants.asm"

assert @ == StorageCRC32ShiftMatrices + 13 * 128
; Matrix 13: shift by 8,192 zero bytes (extends GF(2) shift range to 0..16,383 B for Pool 0 max tail 8,865 B)
	db $e2, $f6, $66, $b5, $85, $eb, $bc, $b1, $4b, $d1, $08, $b8, $d7, $a4, $60, $ab
	db $ef, $4f, $b0, $8d, $9f, $99, $11, $c0, $7f, $35, $52, $5b, $fe, $6a, $a4, $b6
	db $bd, $d3, $39, $b6, $3b, $a1, $02, $b7, $37, $44, $74, $b5, $2f, $8e, $99, $b1
	db $1f, $1a, $42, $b8, $7f, $32, $f5, $ab, $bf, $62, $9b, $8c, $3f, $c3, $47, $c2
	db $3f, $80, $fe, $5f, $7e, $00, $fd, $bf, $bd, $06, $8b, $a4, $3b, $0b, $67, $92
	db $37, $10, $bf, $ff, $2f, $26, $0f, $24, $5e, $4c, $1e, $48, $bc, $98, $3c, $90
	db $39, $37, $08, $fb, $33, $68, $61, $2d, $66, $d0, $c2, $5a, $cc, $a0, $85, $b5
	db $d9, $47, $7a, $b0, $f3, $89, $85, $bb, $a7, $15, $7a, $ac, $0f, $2d, $85, $83

StorageV2_PoolCRCStart::

; Preserve intended A until SRAM has been compared with it. BC/DE preserved.
StorageV2_WriteCheckedHLI:
	ld [hl], a
	cp [hl]
	jr nz, .bad
	inc hl
	and a
	ret
.bad
	ld a, V2_ERR_WRITE_VERIFY
	scf
	ret

; The legacy session fields are not used by this isolated engine. Preserve SVBK
; for InitBoxes; all other witness routines below require WRAM5 active.
StorageV2_ClearWorkingWitness:
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	xor a
	ld [V2_STREAM_MODE], a
	ld hl, V2_WORKING_WITNESS
	ld c, 8
	xor a
.clear
	ld [hli], a
	dec c
	jr nz, .clear
	pop af
	ldh [rSVBK], a
	ret

; Carry iff physical DE belongs to the active committed core. Preserve DE.
StorageV2_IsRefInActiveCore:
	ld a, [V2_DOM_D3_SEL]
	and 3
	ret z
	push de
	ld a, [V2_DOM_D3_SEL]
	rlca
	and 1
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld de, sV2CoreImageADirectory - sV2CoreImageA
	add hl, de
	pop de
	call StorageV2_IsRefInDirectory
	ld a, 1
	ld [MBC3SRamBank], a
	ret

; XOR the intended/removed raw record at HL into pool D's independent witness.
; Preserve DE. SlotContribution may overwrite STAGE[0..3], not its input.
StorageV2_ToggleWorkingWitness:
	call StorageV2_SlotCRC32Contribution
	push de
	ld a, d
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, V2_WORKING_WITNESS
	add hl, de
	ld de, STORAGE_CRC
	ld c, 4
.xor
	ld a, [de]
	xor [hl]
	ld [hli], a
	inc de
	dec c
	jr nz, .xor
	pop de
	ret

V2_ZeroRecord45:
	ds V2_RECORD_SIZE, 0

V2_EmptyPool0CRC:
	db V2_EMPTY_POOL0_CRC_B0, V2_EMPTY_POOL0_CRC_B1, V2_EMPTY_POOL0_CRC_B2, V2_EMPTY_POOL0_CRC_B3
V2_EmptyPool1CRC:
	db V2_EMPTY_POOL1_CRC_B0, V2_EMPTY_POOL1_CRC_B1, V2_EMPTY_POOL1_CRC_B2, V2_EMPTY_POOL1_CRC_B3

; Verify 16-bit CRC16-CCITT-FALSE of 45-byte packed record at HL (bytes 0..42 vs LE 43..44).
; Preserves DE, HL. Returns nc if valid, c if CRC16 mismatch.
StorageV2_CheckRecord45CRC16::
	push hl
	push de
	ld bc, V2_RECORD_SIZE - 2 ; 43
	call PackedPC45_CRC16 ; DE = CRC16 (D=hi, E=lo)
	pop bc ; caller DE
	pop hl ; caller HL
	push hl
	push bc
	ld bc, V2_RECORD_SIZE - 2
	add hl, bc
	ld a, [hli]
	cp e
	jr nz, .bad
	ld a, [hl]
	cp d
	jr nz, .bad
	pop de
	pop hl
	and a
	ret
.bad
	pop de
	pop hl
	scf
	ret

; Compute GF(2) fixed-slot CRC32 contribution of a 45-byte record at HL
; for logical (D = pool 0..1, E = 1-based entry) into STORAGE_CRC ($d542..$d545):
;   STORAGE_CRC = CRC32_zeroinit(record[0..44] || 0^((N_p - e) * 45)).
; NOTE: StorageCRC32ShiftZeros uses V2_STAGE+0..3 ($d4a5..$d4a8) as scratch;
; callers should place the 45-byte record at V2_STAGE+4 ($d4a9..$d4d5) or elsewhere.
; Assumes WRAM5 active. Preserves DE. Clobbers A, BC, HL.
StorageV2_SlotCRC32Contribution::
	push de
	xor a
	ld [STORAGE_CRC], a
	ld [STORAGE_CRC + 1], a
	ld [STORAGE_CRC + 2], a
	ld [STORAGE_CRC + 3], a
	ld bc, V2_RECORD_SIZE
	call StorageCRC32Update ; consumes 45 bytes into STORAGE_CRC
	pop de
	push de
	; Compute tail_slots = N_p - E (0..197 for Pool 0, 0..181 for Pool 1)
	ld a, d
	and a
	ld a, V2_POOL0_TOTAL
	jr z, .got_lim
	ld a, V2_POOL1_TOTAL
.got_lim
	sub e ; A = tail_slots (0..197)
	; Note: StorageV2_Mul45 handles A = 0..181 safely, and 197 * 45 = 8,865 < 65,536!
	; Check StorageV2_Mul45: 3*197 = 591, 48*197 = 9,456 < 65,536 -> exact for ALL 0..197!
	call StorageV2_Mul45 ; HL = tail_bytes (0..8,865)
	ld b, h
	ld c, l
	call StorageCRC32ShiftZeros
	pop de
	ret

; Compute full reference Pool CRC32 (in STORAGE_CRC) and 45-byte XOR parity (in V2_PARITY)
; for logical pool A (0 or 1), using the 48-byte directory reference bitmap in V2_BITMAP.
; If C != 0, verifies PackedPC45_CRC16 on every referenced record (returning Carry on bad CRC16).
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_ComputeFullPoolIntegrity::
	ld b, a ; B = pool (0 or 1)
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, b
	ld [V2_STAGE + 58], a ; pool (0 or 1)
	ld a, c
	ld [V2_STAGE + 59], a ; verify_crc16 flag
	; Zero 45-byte V2_PARITY
	ld hl, V2_PARITY
	ld c, V2_RECORD_SIZE
	xor a
.zero_par
	ld [hli], a
	dec c
	jr nz, .zero_par
	call StorageCRC32Init
	ld a, [V2_STAGE + 58]
	ld d, a ; D = pool
	and a
	ld a, V2_POOL0_TOTAL
	jr z, .set_lim
	ld a, V2_POOL1_TOTAL
.set_lim
	ld [V2_STAGE + 60], a ; N_p (198 or 182)
	ld e, 1 ; 1-based logical slot e = 1..N_p
.slot_loop
	push de
	; Test bit (D, E) in V2_BITMAP
	call StorageV2_PhysicalBitPos ; B = mask, DE = byte offset 0..47
	ld hl, V2_BITMAP
	add hl, de
	ld a, [hl]
	and b
	pop de
	jr z, .empty_slot
	; Occupied slot: read 45 bytes into V2_STAGE + 4 ($d4a9..$d4d5)
	push de
	ld hl, V2_STAGE + 4
	ld b, 1
	call StorageV2_ReadRecordRaw
	pop de
	jr c, .fail
	; Optional CRC16 check
	ld a, [V2_STAGE + 59]
	and a
	jr z, .skip_crc16
	push de
	ld hl, V2_STAGE + 4
	call StorageV2_CheckRecord45CRC16
	pop de
	jr c, .fail
.skip_crc16
	; XOR 45 bytes into V2_PARITY
	push de
	ld hl, V2_STAGE + 4
	ld de, V2_PARITY
	ld c, V2_RECORD_SIZE
.xor_par
	ld a, [de]
	xor [hl]
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .xor_par
	; Feed 45 bytes into running IEEE CRC32
	ld hl, V2_STAGE + 4
	ld bc, V2_RECORD_SIZE
	call StorageCRC32Update
	pop de
	jr .next_slot
.empty_slot
	push de
	ld hl, V2_ZeroRecord45
	ld bc, V2_RECORD_SIZE
	call StorageCRC32Update
	pop de
.next_slot
	ld a, [V2_STAGE + 60]
	cp e
	jr z, .done_slots
	inc e
	jr .slot_loop
.done_slots
	call StorageCRC32Finish
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_POOL_CORRUPT
	scf
	ret

; Incremental fixed-slot Pool CRC32 & XOR parity update for ONE pool A (0 or 1):
;   - V2_BITMAP (48 B) holds the symmetric difference Bitmap(old) XOR Bitmap(new).
;   - V2_STAGE + 50..53 ($d4d7..$d4da) holds the 4-byte running PoolCRC32 (updated in place!).
;   - V2_PARITY ($d4e5..$d511) holds the 45-byte running PoolParity (updated in place!).
; For EVERY set bit (pool, e) in V2_BITMAP:
;   1. Reads 45 B physical record into V2_STAGE + 4.
;   2. Verifies 16-bit PackedPC45_CRC16 (refuses to legitimize corrupt records!).
;   3. XORs 45 B into V2_PARITY.
;   4. Computes StorageV2_SlotCRC32Contribution and XORs 4 B into V2_STAGE + 50..53.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_IncrementalUpdatePool::
	ld b, a ; pool (0 or 1)
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld hl, V2_STAGE + 54 ; actual W-minus-G contribution, independent of expected witness
	ld c, 4
	xor a
.clear_actual
	ld [hli], a
	dec c
	jr nz, .clear_actual
	ld a, b
	ld [V2_STAGE + 58], a ; pool
	and a
	jr z, .setup_p0
	ld hl, V2_BITMAP + V2_POOL0_BITMAP_BYTES
	ld c, V2_POOL1_BITMAP_BYTES ; 23
	ld a, V2_POOL1_TOTAL
	jr .start_scan
.setup_p0
	ld hl, V2_BITMAP
	ld c, V2_POOL0_BITMAP_BYTES ; 25
	ld a, V2_POOL0_TOTAL
.start_scan
	ld [V2_STAGE + 60], a ; N_p
	ld e, 1 ; 1-based entry
.byte_loop
	ld a, [hli]
	and a
	jr nz, .has_bits
	; Fast skip 8 clear bits!
	ld a, e
	add 8
	ld e, a
	dec c
	jr nz, .byte_loop
	jr .done_ok
.has_bits
	push hl
	push bc
	ld b, 8
.bit_loop
	rrca
	jr nc, .next_bit
	push af
	push bc
	; Check entry <= N_p
	ld a, [V2_STAGE + 60]
	cp e
	jr c, .skip_tail_bit
	ld a, [V2_STAGE + 58]
	ld d, a ; D = pool, E = entry
	push de
	ld hl, V2_STAGE + 4
	ld b, 1
	call StorageV2_ReadRecordRaw
	pop de
	jr c, .fail_pop4
	; Verify 16-bit CRC16 before legitimizing into PoolCRC32 & Parity!
	push de
	ld hl, V2_STAGE + 4
	call StorageV2_CheckRecord45CRC16
	pop de
	jr c, .fail_pop4
	; XOR 45 B into V2_PARITY
	push de
	ld hl, V2_STAGE + 4
	ld de, V2_PARITY
	ld c, V2_RECORD_SIZE
.xor_p
	ld a, [de]
	xor [hl]
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .xor_p
	pop de
	; Compute GF(2) fixed-slot CRC32 contribution & XOR into V2_STAGE + 50..53
	push de
	ld hl, V2_STAGE + 4
	call StorageV2_SlotCRC32Contribution
	call StorageV2_IsRefInActiveCore
	jr c, .not_added
	ld hl, STORAGE_CRC
	ld de, V2_STAGE + 54
	ld c, 4
.xor_added
	ld a, [de]
	xor [hl]
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .xor_added
.not_added
	ld hl, STORAGE_CRC
	ld de, V2_STAGE + 50
	ld c, 4
.xor_c
	ld a, [de]
	xor [hl]
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .xor_c
	pop de
.skip_tail_bit
	pop bc
	pop af
.next_bit
	inc e
	dec b
	jr nz, .bit_loop
	pop bc
	pop hl
	dec c
	jr nz, .byte_loop
.done_ok
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail_pop4
	pop bc
	pop af
	pop bc
	pop hl
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_POOL_CORRUPT
	scf
	ret

; Called by StorageV2_CommitD3 right before StorageV2_SealAndPublishD3.
; Input:
;   A = target draft D3 slot (0=A, 1=B)
;   B = 0 if fresh D3 save (no active source), 1 if steady-state (copied from active source C=0/1)
;   C = source D3 slot (0=A, 1=B, valid when B == 1)
; Updates draft's Pool0CRC32 (hdr+20), Pool1CRC32 (hdr+24), and Parity0/1 (90 B)
; using exact GF(2) incremental updates over symmetric difference Bitmap(src) XOR Bitmap(W).
; Assumes WRAM5 active. Restores MBC3SRamBank = 1.
StorageV2_ApplyIncrementalPoolsToDraft::
	ld [V2_STAGE + 61], a ; draft slot (0=A, 1=B)
	ld a, b
	ld [V2_STAGE + 62], a ; is_steady (0=fresh, 1=steady)
	ld a, c
	ld [V2_STAGE + 63], a ; src slot
	and a
	ld a, b
	and a
	jr z, .fresh_diff
	; Steady-state: compute Bitmap(src) -> copy to V2_STAGE[0..47] -> compute Bitmap(W) -> XOR!
	ld a, [V2_STAGE + 63]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld de, sV2CoreImageADirectory - sV2CoreImageA
	add hl, de
	call StorageV2_CheckDirectoryReferences
	ret c
	ld hl, V2_BITMAP
	ld de, V2_STAGE
	ld c, V2_ALLOC_BITMAP_SIZE
.cp_src_bm
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_src_bm
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageDirectory
	call StorageV2_CheckDirectoryReferences
	ret c
	ld hl, V2_STAGE
	ld de, V2_BITMAP
	ld c, V2_ALLOC_BITMAP_SIZE
.xor_bm
	ld a, [de]
	xor [hl]
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .xor_bm
	jr .update_both_pools
.fresh_diff
	; Fresh save: compute full Pool 0 & Pool 1 CRC32 + Parity directly from Bitmap(W)
	; (instant if empty; 4x faster than 360 individual GF(2) shifts if bulk-seeded!)
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageDirectory
	call StorageV2_CheckDirectoryReferences
	ret c
	xor a
	call .full_one_pool
	ret c
	ld a, 1
	jr .full_one_pool
.full_one_pool
	; A = pool (0 or 1). Computes full Pool CRC32 + Parity (verifying CRC16 on all refs)
	; and stores into draft D3 slot [V2_STAGE + 61].
	ld [V2_STAGE + 58], a
	ld c, 1 ; verify_crc16 = 1
	call StorageV2_ComputeFullPoolIntegrity
	ret c
	; Copy STORAGE_CRC -> V2_STAGE + 50..53 and store into draft
	ld hl, STORAGE_CRC
	ld de, V2_STAGE + 50
	ld c, 4
.cp_fc
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_fc
	; Fresh image: CRC32(W) XOR CRC32(empty) is the zero-init contribution.
	ld a, [V2_STAGE + 58]
	and a
	ld de, V2_EmptyPool0CRC
	jr z, .empty_crc
	ld de, V2_EmptyPool1CRC
.empty_crc
	ld hl, STORAGE_CRC
	ld bc, V2_STAGE + 54
.fresh_actual
	ld a, [de]
	xor [hl]
	ld [bc], a
	inc hl
	inc de
	inc bc
	ld a, c
	cp LOW(V2_STAGE + 58)
	jr nz, .fresh_actual
	call StorageV2_CheckWorkingPoolWitness
	ret c
	jr .store_pool_meta
.update_both_pools
	; Pool 0 (pool=0, crc_off=20, par_off=sV2CoreImageAParity-sV2CoreImageA)
	xor a
	call .update_one_pool
	ret c
	; Pool 1 (pool=1, crc_off=24, par_off=sV2CoreImageAParity-sV2CoreImageA+45)
	ld a, 1
	call .update_one_pool
	ret

.update_one_pool
	; A = pool (0 or 1). Preserves V2_STAGE+61..63 and V2_BITMAP.
	ld [V2_STAGE + 58], a
	; Load draft Pool{p}CRC32 -> V2_STAGE + 50..53 and Parity{p} -> V2_PARITY
	ld a, [V2_STAGE + 61]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	push hl
	ld a, [V2_STAGE + 58]
	and a
	ld de, 20
	jr z, .c_off_ok
	ld de, 24
.c_off_ok
	add hl, de
	ld a, [V2_STREAM_MODE]
	bit 2, a
	jr z, .crc_source_ready
	call StorageV2_HeaderPoolPointer
.crc_source_ready
	ld de, V2_STAGE + 50
	ld c, 4
.ld_crc
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .ld_crc
	pop hl
	; The draft no longer receives an overwritten baseline-parity copy.
	; Read generation-specific parity directly from the validated source image.
	ld a, [V2_STAGE + 63]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld a, [V2_STAGE + 58]
	and a
	ld de, sV2CoreImageAParity - sV2CoreImageA
	jr z, .p_off_ok
	ld de, (sV2CoreImageAParity - sV2CoreImageA) + V2_RECORD_SIZE
.p_off_ok
	add hl, de
	ld de, V2_PARITY
	ld c, V2_RECORD_SIZE
.ld_par
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .ld_par
	call StorageV2_PrepareParityDelta
	; Run incremental GF(2) update
	ld a, [V2_STAGE + 58]
	call StorageV2_IncrementalUpdatePool
	ret c
	call StorageV2_CheckWorkingPoolWitness
	ret c
.store_pool_meta
	call StorageV2_SaveIntendedPoolCRC
	; Store updated Pool{p}CRC32 (V2_STAGE+50..53) and Parity{p} (V2_PARITY) back into draft
	ld a, [V2_STAGE + 61]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	push hl
	ld a, [V2_STAGE + 58]
	and a
	ld de, 20
	jr z, .sc_off_ok
	ld de, 24
.sc_off_ok
	add hl, de
	ld de, V2_STAGE + 50
	ld c, 4
.st_crc
	ld a, [de]
	call StorageV2_WriteCheckedHLI
	jr c, .store_fail_pop
	inc de
	dec c
	jr nz, .st_crc
	pop hl
	ld a, [V2_STAGE + 58]
	and a
	ld de, sV2CoreImageAParity - sV2CoreImageA
	jr z, .sp_off_ok
	ld de, (sV2CoreImageAParity - sV2CoreImageA) + V2_RECORD_SIZE
.sp_off_ok
	add hl, de
	ld a, [V2_STREAM_MODE]
	bit 1, a
	jr z, .parity_crc_done
	ld a, [V2_STAGE + 59]
	and a
	jr z, .parity_crc_done
	; Patch intended new parity while still in WRAM, never from the draft.
	push hl
	call StorageV2_PatchParityCRC
	pop hl
.parity_crc_done
	ld de, V2_PARITY
	ld c, V2_RECORD_SIZE
.st_par
	ld a, [de]
	call StorageV2_WriteCheckedHLI
	ret c
	inc de
	dec c
	jr nz, .st_par
	ld a, 1
	ld [MBC3SRamBank], a
	xor a
	ret
.store_fail_pop
	pop hl
	scf
	ret

; Compare actual new contributions from the existing save pass with the values
; captured from intended WRAM bytes during COW. No additional record scan.
; Called before sealing/publication; a failure leaves the active G unchanged.
StorageV2_CheckWorkingPoolWitness:
	ld a, [V2_STAGE + 58]
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, V2_WORKING_WITNESS
	add hl, de
	ld de, V2_STAGE + 54
	ld b, 4
	call StorageV2_CmpBytes
	jr nz, .bad
	xor a
	ret
.bad
	ld a, V2_ERR_POOL_CORRUPT
	scf
	ret

; Verify logical pool B (0 or 1) of committed D3 slot A (0=A, 1=B), and if EXACTLY ONE
; referenced physical record has a bad 16-bit CRC16, reconstruct it via XOR parity,
; verify BOTH reconstructed CRC16 AND reconstructed PoolCRC32 == stored Pool{p}CRC32,
; and write+verify the repaired record back to SRAM (even in a 100% saturated pool or overflow).
; Returns:
;   nc, A = 0 : pool verified healthy (0 repairs)
;   nc, A = 1 : 1 damaged record reconstructed & verified
;   c,  A = V2_ERR_POOL_CORRUPT : unrecoverable (0 SRAM writes!)
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_VerifyAndRecoverPool::
	ld c, a ; D3 slot (0=A, 1=B)
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, c
	ld [V2_STAGE + 61], a ; D3 slot
	ld a, b
	ld [V2_STAGE + 58], a ; pool (0 or 1)
	; Validate D3 directory into V2_BITMAP
	ld a, [V2_STAGE + 61]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld de, sV2CoreImageADirectory - sV2CoreImageA
	add hl, de
	call StorageV2_CheckDirectoryReferences
	jmp c, .unrec
	; Fast path: if this pool has 0 referenced records in V2_BITMAP, verify directly
	; against V2_EmptyPool{p}CRC and 0^45 parity (mathematically identical, ~800 cyc!)
	ld a, [V2_STAGE + 58]
	and a
	jr z, .chk_e0
	ld hl, V2_BITMAP + V2_POOL0_BITMAP_BYTES
	ld c, V2_POOL1_BITMAP_BYTES
	jr .chk_empty_bm
.chk_e0
	ld hl, V2_BITMAP
	ld c, V2_POOL0_BITMAP_BYTES
.chk_empty_bm
	xor a
.ebm_loop
	or [hl]
	inc hl
	dec c
	jr nz, .ebm_loop
	and a
	jr nz, .non_empty_pool
	; Pool is completely empty -> compare stored PoolCRC32 against V2_EmptyPool{p}CRC and Parity == 0^45
	ld a, [V2_STAGE + 61]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	push hl
	ld a, [V2_STAGE + 58]
	and a
	jr z, .ep0
	ld de, 24
	add hl, de
	ld de, V2_EmptyPool1CRC
	jr .ep_cmp
.ep0
	ld de, 20
	add hl, de
	ld de, V2_EmptyPool0CRC
.ep_cmp
	ld b, 4
	call StorageV2_CmpBytes
	pop hl
	jmp nz, .unrec
	ld a, [V2_STAGE + 58]
	and a
	ld de, sV2CoreImageAParity - sV2CoreImageA
	jr z, .ep_par
	ld de, (sV2CoreImageAParity - sV2CoreImageA) + V2_RECORD_SIZE
.ep_par
	add hl, de
	ld c, V2_RECORD_SIZE
.ep_z
	ld a, [hli]
	and a
	jmp nz, .unrec
	dec c
	jr nz, .ep_z
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.non_empty_pool
	; Zero V2_PARITY (will accumulate XOR of all GOOD referenced records)
	ld hl, V2_PARITY
	ld c, V2_RECORD_SIZE
	xor a
.zp
	ld [hli], a
	dec c
	jr nz, .zp
	xor a
	ld [V2_STAGE + 56], a ; bad_count = 0
	ld [V2_STAGE + 57], a ; bad_entry = 0
	call StorageCRC32Init
	ld a, [V2_STAGE + 58]
	ld d, a
	and a
	ld a, V2_POOL0_TOTAL
	jr z, .lim_ok
	ld a, V2_POOL1_TOTAL
.lim_ok
	ld [V2_STAGE + 60], a ; N_p
	ld e, 1
.scan_loop
	push de
	call StorageV2_PhysicalBitPos
	ld hl, V2_BITMAP
	add hl, de
	ld a, [hl]
	and b
	pop de
	jr z, .scan_empty
	; Read referenced record into V2_STAGE + 4
	push de
	ld hl, V2_STAGE + 4
	ld b, 1
	call StorageV2_ReadRecordRaw
	pop de
	jmp c, .unrec
	push de
	ld hl, V2_STAGE + 4
	call StorageV2_CheckRecord45CRC16
	pop de
	jr nc, .scan_good
	; Damaged record!
	ld a, [V2_STAGE + 56]
	inc a
	ld [V2_STAGE + 56], a
	cp 2
	jmp nc, .unrec ; >= 2 damaged records -> unrecoverable!
	ld a, e
	ld [V2_STAGE + 57], a ; save bad_entry
	; Feed 0^45 placeholder into running CRC32 so we can XOR in reconstructed slot contribution!
	jr .scan_empty
.scan_good
	; XOR into V2_PARITY and feed into running CRC32
	push de
	ld hl, V2_STAGE + 4
	ld de, V2_PARITY
	ld c, V2_RECORD_SIZE
.xg
	ld a, [de]
	xor [hl]
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .xg
	ld hl, V2_STAGE + 4
	ld bc, V2_RECORD_SIZE
	call StorageCRC32Update
	pop de
	jr .scan_next
.scan_empty
	push de
	ld hl, V2_ZeroRecord45
	ld bc, V2_RECORD_SIZE
	call StorageCRC32Update
	pop de
.scan_next
	ld a, [V2_STAGE + 60]
	cp e
	jr z, .scan_done
	inc e
	jr .scan_loop
.scan_done
	call StorageCRC32Finish ; STORAGE_CRC = full CRC (or CRC with 0^45 at bad_entry)
	; Save computed CRC32 into V2_STAGE + 50..53
	ld hl, STORAGE_CRC
	ld de, V2_STAGE + 50
	ld c, 4
.sv_c
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .sv_c
	ld a, [V2_STAGE + 56]
	and a
	jr nz, .try_recover
	; 0 bad records: verify BOTH PoolCRC32 AND Parity match stored D3 image!
	ld a, [V2_STAGE + 61]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	push hl
	ld a, [V2_STAGE + 58]
	and a
	ld de, 20
	jr z, .vc_ok
	ld de, 24
.vc_ok
	add hl, de
	ld de, V2_STAGE + 50
	ld b, 4
	call StorageV2_CmpBytes
	pop hl
	jmp nz, .unrec
	ld a, [V2_STAGE + 58]
	and a
	ld de, sV2CoreImageAParity - sV2CoreImageA
	jr z, .vp_ok
	ld de, (sV2CoreImageAParity - sV2CoreImageA) + V2_RECORD_SIZE
.vp_ok
	add hl, de
	ld de, V2_PARITY
	ld b, V2_RECORD_SIZE
	call StorageV2_CmpBytes
	jmp nz, .unrec
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a ; A = 0 (healthy)
	ret
.try_recover
	; Exactly 1 damaged record at (pool, bad_entry):
	; Reconstruct R_rec = stored_Parity XOR V2_PARITY -> V2_STAGE + 4
	ld a, [V2_STAGE + 61]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld a, [V2_STAGE + 58]
	and a
	ld de, sV2CoreImageAParity - sV2CoreImageA
	jr z, .rp_ok
	ld de, (sV2CoreImageAParity - sV2CoreImageA) + V2_RECORD_SIZE
.rp_ok
	add hl, de
	ld de, V2_PARITY
	ld c, V2_RECORD_SIZE
	ld b, 0
.rec_loop
	ld a, [hli]
	push hl
	ld l, a
	ld a, [de]
	xor l ; reconstructed byte
	ld hl, V2_STAGE + 4
	push bc
	ld c, b
	ld b, 0
	add hl, bc
	ld [hl], a
	pop bc
	pop hl
	inc de
	inc b
	dec c
	jr nz, .rec_loop
	; Step 1: Verify reconstructed record's 16-bit CRC16!
	ld hl, V2_STAGE + 4
	call StorageV2_CheckRecord45CRC16
	jr c, .unrec
	; Step 2: Verify reconstructed PoolCRC32 == stored Pool{p}CRC32!
	ld a, [V2_STAGE + 58]
	ld d, a
	ld a, [V2_STAGE + 57]
	ld e, a
	ld hl, V2_STAGE + 4
	call StorageV2_SlotCRC32Contribution ; STORAGE_CRC = contrib(R_rec)
	ld hl, STORAGE_CRC
	ld de, V2_STAGE + 50
	ld c, 4
.xc_rec
	ld a, [de]
	xor [hl]
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .xc_rec
	; Compare V2_STAGE + 50..53 against stored header Pool{p}CRC32
	ld a, [V2_STAGE + 61]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld a, [V2_STAGE + 58]
	and a
	ld de, 20
	jr z, .rc_ok
	ld de, 24
.rc_ok
	add hl, de
	ld de, V2_STAGE + 50
	ld b, 4
	call StorageV2_CmpBytes
	jr nz, .unrec
	; Step 3: Write + read-back verify R_rec back to physical (pool, bad_entry)!
	ld a, [V2_STAGE + 58]
	ld d, a
	ld a, [V2_STAGE + 57]
	ld e, a
	ld hl, V2_STAGE + 4
	ld b, 1
	call StorageV2_WriteRecordRaw
	jr c, .unrec
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, 1 ; A = 1 (repaired 1 record!)
	and a
	ret
.unrec
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_POOL_CORRUPT
	scf
	ret

StorageV2_PoolCRCEnd::
