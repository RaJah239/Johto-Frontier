; S2b isolated Candidate D physical record address translation & access fixtures.
; Not linked into production ROM during S2b; built only into tests/storage/storage_v2.gbc.
;
; Logical-to-physical mapping (45-byte records, 380 total physical records):
;   Pool 0 (D=0):
;     E = 1..182   -> SRAM Bank 2, sV2Pool0Main       + (E - 1)   * 45 ($a000..$bfd0)
;     E = 183..188 -> SRAM Bank 0, sV2Pool0OverflowB0 + (E - 183) * 45 ($beed..$bfce)
;     E = 189..198 -> SRAM Bank 1, sV2Pool0OverflowB1 + (E - 189) * 45 ($be2e..$bfc3)
;   Pool 1 (D=1):
;     E = 1..182   -> SRAM Bank 3, sV2Pool1Main       + (E - 1)   * 45 ($a000..$bfd0)
;
; Error codes (Carry set, A = code; SRAM untouched on failure):
;   1 = invalid pool selector (D >= 2)
;   2 = zero record ID (E == 0)
;   3 = out-of-range record ID (Pool 0: E >= 199; Pool 1: E >= 183)
;   4 = SRAM write-verify mismatch

INCLUDE "constants/storage_v2_constants.asm"

StorageV2_PoolsStart::

; Compute HL = A * 45 (A = 0..181; max 181 * 45 = 8,145 < 65,536).
; Constant-time bounded arithmetic: 45*n = 48*n - 3*n = (16*n)*3 - (2*n + n).
; Clobbers A, BC, HL. Preserves DE.
StorageV2_Mul45:
	ld l, a
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl ; 2*n
	add hl, bc ; 3*n
	push hl    ; save 3*n
	; Compute 48*n = (3*n) << 4
REPT 4
	add hl, hl
ENDR
	pop bc     ; BC = 3*n
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a    ; HL = 48*n - 3*n = 45*n
	ret

; Translate logical (D = pool 0..1, E = 1-based entry) -> (A = SRAM bank 0..3, HL = addr).
; Does NOT touch MBC3SRamBank or SRAM. Preserves BC, DE, rSVBK, IE, IME.
; On error: Carry set, A = error code (1..3), HL = 0.
StorageV2_PoolRecordAddress::
	push bc
	ld a, d
	cp 2
	jr nc, .err_pool
	ld a, e
	and a
	jr z, .err_zero
	ld a, d
	and a
	jr nz, .pool1
	; Pool 0 (1..198)
	ld a, e
	cp V2_POOL0_MAIN_COUNT + 1 ; 183
	jr c, .p0_main
	cp V2_POOL0_MAIN_COUNT + V2_POOL0_OV_B0_COUNT + 1 ; 189
	jr c, .p0_ov_b0
	cp V2_POOL0_TOTAL + 1 ; 199
	jr nc, .err_range
	; Pool 0 overflow Bank 1: E = 189..198
	sub V2_POOL0_MAIN_COUNT + V2_POOL0_OV_B0_COUNT + 1 ; 0..9
	call StorageV2_Mul45
	ld bc, sV2Pool0OverflowB1
	add hl, bc
	ld a, BANK(sV2Pool0OverflowB1)
	pop bc
	and a
	ret
.p0_ov_b0
	; Pool 0 overflow Bank 0: E = 183..188
	sub V2_POOL0_MAIN_COUNT + 1 ; 0..5
	call StorageV2_Mul45
	ld bc, sV2Pool0OverflowB0
	add hl, bc
	ld a, BANK(sV2Pool0OverflowB0)
	pop bc
	and a
	ret
.p0_main
	; Pool 0 main Bank 2: E = 1..182
	dec a ; 0..181
	call StorageV2_Mul45
	ld bc, sV2Pool0Main
	add hl, bc
	ld a, BANK(sV2Pool0Main)
	pop bc
	and a
	ret
.pool1
	; Pool 1 main Bank 3: E = 1..182
	ld a, e
	cp V2_POOL1_TOTAL + 1 ; 183
	jr nc, .err_range
	dec a ; 0..181
	call StorageV2_Mul45
	ld bc, sV2Pool1Main
	add hl, bc
	ld a, BANK(sV2Pool1Main)
	pop bc
	and a
	ret
.err_pool
	ld a, 1
	jr .fail
.err_zero
	ld a, 2
	jr .fail
.err_range
	ld a, 3
.fail
	ld hl, 0
	pop bc
	scf
	ret

; Read 45 raw bytes from logical (D = pool, E = entry) into WRAM buffer HL.
; B = caller SRAM bank (0..3) to restore on return. Caller owns SRAM enable.
; Preserves BC, DE, HL, rSVBK, IE, IME. Zero buffer mutation on invalid (D, E).
StorageV2_ReadRecordRaw::
	push bc
	push de
	push hl
	push hl ; save WRAM dst
	call StorageV2_PoolRecordAddress
	jr c, .fail_pop
	; A = target SRAM bank, HL = SRAM src
	ld [MBC3SRamBank], a
	pop de ; DE = WRAM dst
	ld c, V2_RECORD_SIZE
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	ld a, b
	ld [MBC3SRamBank], a
	xor a
	pop hl
	pop de
	pop bc
	ret
.fail_pop
	pop hl ; discard saved WRAM dst
	pop hl
	pop de
	pop bc
	scf
	ret

; Write 45 raw bytes from WRAM buffer HL into logical (D = pool, E = entry) and read-back verify.
; B = caller SRAM bank (0..3) to restore on return. Caller owns SRAM enable.
; Preserves BC, DE, HL, rSVBK, IE, IME. Zero SRAM mutation on invalid (D, E).
StorageV2_WriteRecordRaw::
	push bc
	push de
	push hl
	push hl ; save WRAM src
	call StorageV2_PoolRecordAddress
	jr c, .fail_pop
	; A = target SRAM bank, HL = SRAM dst
	ld [MBC3SRamBank], a
	pop de ; DE = WRAM src
	push hl ; save SRAM dst for verify
	push de ; save WRAM src for verify
	ld c, V2_RECORD_SIZE
.copy
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .copy
	pop de ; WRAM src
	pop hl ; SRAM dst
	ld c, V2_RECORD_SIZE
.verify
	ld a, [de]
	cp [hl]
	jr nz, .verify_fail
	inc hl
	inc de
	dec c
	jr nz, .verify
	ld a, b
	ld [MBC3SRamBank], a
	xor a
	pop hl
	pop de
	pop bc
	ret
.verify_fail
	ld a, b
	ld [MBC3SRamBank], a
	ld a, 4
	pop hl
	pop de
	pop bc
	scf
	ret
.fail_pop
	pop hl
	pop hl
	pop de
	pop bc
	scf
	ret

; S2b isolated codec integration fixture: encode 58B staging at HL -> write 45B to (D, E).
; Validates (D, E) BEFORE encoding so invalid address never mutates staging or SRAM.
StorageV2_WriteRecordEncoded::
	push hl
	call StorageV2_PoolRecordAddress
	pop hl
	ret c
	call PackedPC45_Encode
	ret c
	jr StorageV2_WriteRecordRaw

; S2b isolated codec integration fixture: read 45B from (D, E) -> decode into 58B staging at HL.
StorageV2_ReadRecordDecoded::
	call StorageV2_ReadRecordRaw
	ret c
	jmp PackedPC45_Decode

StorageV2_PoolsEnd::
