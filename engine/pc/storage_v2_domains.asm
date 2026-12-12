; S2e isolated 3-Domain A/B Save Engine (Candidate D):
;   - Domain 1 (D1): Options + RTC (32 B, Bank 0 sV2OptImageA / sV2OptImageB)
;   - Domain 2 (D2): Tower + Factory (916 B, Bank 1 sV2TFImageA / Bank 0 sV2TFImageB)
;   - Domain 3 (D3): Core + 18-Box Directory + Mail + Parity (5,381 B, Bank 1 A / Bank 0 B)
;   - Rollover-safe 32-bit modular comparison for Generation32 and CoreEpoch32
;   - M1 Clean-Start Schema v2: explicit M9 v1 ("JF16") detection & safe refusal (0 mutations)
;   - Comprehensive source-envelope verification retained as default
;   - Safe full-envelope atomic committed-image mirroring (G -> G-1, never committing W)
;   - Epoch-Gated 2PC for cross-domain Tower Reward commits (0 loss / 0 duplication)
;
; Built ONLY into tests/storage/storage_v2.gbc during S2e; never linked into production.

INCLUDE "constants/storage_v2_constants.asm"

StorageV2_DomainsStart::

V2_MagicD1: db $4a, $46, $32, $4f, V2_SCHEMA_MAJOR, V2_SCHEMA_MINOR ; "JF2O"
V2_MagicD2: db $4a, $46, $32, $54, V2_SCHEMA_MAJOR, V2_SCHEMA_MINOR ; "JF2T"
V2_MagicD3: db $4a, $46, $32, $43, V2_SCHEMA_MAJOR, V2_SCHEMA_MINOR, LOW(V2_CORE_IMAGE_SIZE), HIGH(V2_CORE_IMAGE_SIZE) ; "JF2C"
V2_MagicV1: db $4a, $46, $31, $36 ; "JF16" (M9 Schema v1)

; ---------------- Rollover-Safe 32-Bit Modular Arithmetic ----------------

; Compare two LE u32 values: A at [HL] vs B at [DE] (both in accessible RAM).
; Computes diff = (A - B) mod 2^32.
; Returns:
;   Z = 1, C = 0 : A == B
;   Z = 0, C = 0 : A > B  (0 < diff < 2^31)
;   Z = 0, C = 1 : A < B  (diff >= 2^31)
; Preserves HL, DE. Clobbers A, BC.
StorageV2_CompareU32Mod::
	push hl
	push de
	; Byte 0 (sub sets carry cleanly; NEVER touch flags before next sbc!)
	ld a, [de]
	ld b, a
	ld a, [hli]
	sub b
	ld [V2_DOM_SCRATCH0], a
	inc de
	; Byte 1
	ld a, [de]
	ld b, a
	ld a, [hli]
	sbc b
	ld [V2_DOM_SCRATCH1], a
	inc de
	; Byte 2
	ld a, [de]
	ld b, a
	ld a, [hli]
	sbc b
	ld c, a
	inc de
	; Byte 3 (MSB)
	ld a, [de]
	ld b, a
	ld a, [hl]
	sbc b
	ld b, a ; MSB of diff (bit 7 = sign)
	; Now check if all 4 bytes are zero
	or c
	ld hl, V2_DOM_SCRATCH0
	or [hl]
	inc hl
	or [hl]
	pop de
	pop hl
	ret z ; Z=1, C=0 (A == B)
	rl b ; Carry = bit 7 of diff (1 if A < B, 0 if A > B)
	jr c, .less
	; A > B: Z=0, C=0
	ld a, 1
	and a
	ret
.less
	; A < B: Z=0, C=1
	ld a, 1
	and a
	scf
	ret

; Increment LE u32 at [HL] in place (full 32-bit wrap $FFFFFFFF -> $00000000).
; Preserves BC, DE, HL. Clobbers A.
StorageV2_IncU32::
	push hl
	inc [hl]
	jr nz, .done
	inc hl
	inc [hl]
	jr nz, .done
	inc hl
	inc [hl]
	jr nz, .done
	inc hl
	inc [hl]
.done
	pop hl
	ret

; Compare 4-byte magic/prefix at [HL] (SRAM) against [DE] (ROM) for B bytes.
; Returns Z if equal, NZ if mismatch. Clobbers A, B, DE, HL.
StorageV2_CmpBytes:
	ld a, [de]
	cp [hl]
	ret nz
	inc hl
	inc de
	dec b
	jr nz, StorageV2_CmpBytes
	xor a
	ret

; Clean cross-bank SRAM copy (BC bytes from bank D:[HL] to bank E:[V2_DST_SLOT]).
; Uses V2_STAGE (64 B, single page $d4xx) in WRAM5. Restores MBC3SRamBank = 1.
StorageV2_CopySRAMBytes:
	; Save dst ptr in V2_DST_SLOT, banks in V2_DOM_SCRATCH0 (src) / V2_DOM_SCRATCH1 (dst)
	ld a, d
	ld [V2_DOM_SCRATCH0], a
	ld a, e
	ld [V2_DOM_SCRATCH1], a
.chunk_loop
	ld a, b
	or c
	jmp z, .done
	; Determine chunk size in E (1..64)
	ld a, b
	and a
	jr nz, .use64
	ld a, c
	cp 64
	jr c, .set_len
.use64
	ld a, 64
.set_len
	ld e, a ; E = chunk len (1..64)
	; Subtract E from BC
	ld a, c
	sub e
	ld c, a
	jr nc, .bc_ok
	dec b
.bc_ok
	push bc ; save remaining length
	; Read E bytes from src bank:[HL] -> V2_STAGE
	ld a, [V2_DOM_SCRATCH0]
	ld [MBC3SRamBank], a
	ld b, e
	ld de, V2_STAGE
	ld a, b
	and 7
	ld c, a
	ld a, b
	srl a
	srl a
	srl a
	ld b, a
	jr z, .read_tail
.rd
REPT 8
	ld a, [hli]
	ld [de], a
	inc e ; V2_STAGE is $d4a5..$d4e4 (single page)
ENDR
	dec b
	jr nz, .rd
.read_tail
	ld b, c
	ld a, b
	and a
	jr z, .read_done
.rd_tail
	ld a, [hli]
	ld [de], a
	inc e
	dec b
	jr nz, .rd_tail
.read_done
	; Compute chunk len = e - LOW(V2_STAGE)
	ld a, e
	sub LOW(V2_STAGE)
	ld b, a

	; Write B bytes from V2_STAGE -> dst bank:[V2_DST_SLOT]
	push hl ; save src ptr
	ld a, [V2_DOM_SCRATCH1]
	ld [MBC3SRamBank], a
	ld a, [V2_DST_SLOT]
	ld e, a
	ld a, [V2_DST_SLOT + 1]
	ld d, a
	ld hl, V2_STAGE
	ld a, b
	and 7
	ld c, a
	ld a, b
	srl a
	srl a
	srl a
	ld b, a
	jr z, .write_tail
.wr
REPT 8
	ld a, [hl]
	ld [de], a
	ld a, [de]
	cp [hl]
	jr nz, .write_failed
	inc hl
	inc de
ENDR
	dec b
	jr nz, .wr
.write_tail
	ld b, c
	ld a, b
	and a
	jr z, .write_done
.wr_tail
	ld a, [hl]
	ld [de], a
	ld a, [de]
	cp [hl]
	jr nz, .write_failed
	inc hl
	inc de
	dec b
	jr nz, .wr_tail
.write_done
	ld a, e
	ld [V2_DST_SLOT], a
	ld a, d
	ld [V2_DST_SLOT + 1], a
	pop hl ; restore src ptr
	pop bc ; restore remaining length
	jmp .chunk_loop
.done
	ld a, 1
	ld [MBC3SRamBank], a
	ret
.write_failed
	pop hl
	pop bc
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, V2_ERR_WRITE_VERIFY
	scf
	ret

INCLUDE "engine/pc/storage_v2_body.asm"
INCLUDE "engine/pc/storage_v2_overlay.asm"
INCLUDE "engine/pc/storage_v2_capture.asm"

; ---------------- M1 Clean-Start Schema v1 Detection & Safe Refusal ----------------

; Check if D3 slot A (0=A, 1=B) has a structurally valid v2.0 header (magic, ver 2.0,
; size 5381, flags 0, CommitByte $a5, valid HeaderCRC16). Preserves WRAM5.
; Returns Z if valid v2.0 header, NZ otherwise.
StorageV2_HasValidV2Header:
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	push hl
	ld de, V2_MagicD3
	ld b, 8
	call StorageV2_CmpBytes
	pop hl
	ret nz
	push hl
	ld de, 30
	add hl, de
	ld a, [hli]
	and a
	jr nz, .bad_pop
	ld a, [hl]
	cp V2_COMMIT_BYTE
	jr nz, .bad_pop
	pop hl
	push hl
	ld bc, 28
	call PackedPC45_CRC16
	pop hl
	ld bc, 28
	add hl, bc
	ld a, [hli]
	cp e
	ret nz
	ld a, [hl]
	cp d
	ret
.bad_pop
	pop hl
	or 1
	ret

; Inspect Bank 1:$a000 and Bank 0:$a600 for M9 Schema v1 ("JF16") or unsupported future
; v2+ schema ("JF2C" with version != 2.0) without mutating SRAM.
; Returns:
;   nc (A = 0)                        : compatible v2.0 save or empty/corrupt SRAM
;   c  (A = V2_ERR_UNSUPPORTED_V1)    : M9 v1 ("JF16") detected, no valid v2.0 header
;   c  (A = V2_ERR_UNSUPPORTED_FUTURE): future "JF2C" version != 2.0 detected
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_CheckSchemaCompatibility::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	; If either slot has a valid v2.0 header, treat as v2 (compatible)
	xor a
	call StorageV2_HasValidV2Header
	jr z, .ok
	ld a, 1
	call StorageV2_HasValidV2Header
	jr z, .ok
	; No valid v2.0 header; check for M9 v1 "JF16"
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageA
	ld de, V2_MagicV1
	ld b, 4
	call StorageV2_CmpBytes
	jr z, .is_v1
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageB
	ld de, V2_MagicV1
	ld b, 4
	call StorageV2_CmpBytes
	jr z, .is_v1
	; Check for unsupported future "JF2C" version (magic matches "JF2C" but ver != 2.0)
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageA
	ld de, V2_MagicD3
	ld b, 4
	call StorageV2_CmpBytes
	jr nz, .chk_fut_b
	ld a, [sV2CoreImageA + 4]
	cp V2_SCHEMA_MAJOR
	jr nz, .is_future
	ld a, [sV2CoreImageA + 5]
	cp V2_SCHEMA_MINOR
	jr nz, .is_future
.chk_fut_b
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageB
	ld de, V2_MagicD3
	ld b, 4
	call StorageV2_CmpBytes
	jr nz, .ok
	ld a, [sV2CoreImageB + 4]
	cp V2_SCHEMA_MAJOR
	jr nz, .is_future
	ld a, [sV2CoreImageB + 5]
	cp V2_SCHEMA_MINOR
	jr nz, .is_future
.ok
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.is_v1
	ld a, V2_ERR_UNSUPPORTED_V1
	jr .refuse
.is_future
	ld a, V2_ERR_UNSUPPORTED_FUTURE
.refuse
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, b
	scf
	ret

; ---------------- Domain 1 (Options + RTC, 32 B, Bank 0) ----------------

; Return HL = sV2OptImageA (A=0) or sV2OptImageB (A=1) in Bank 0.
StorageV2_D1Ptr:
	and a
	ld hl, sV2OptImageA
	ret z
	ld hl, sV2OptImageB
	ret

; Compute D1 CRC32 over bytes 0..9 + 16..31 at HL (SRAM or intended WRAM).
; Result in STORAGE_CRC ($d542..$d545). Clobbers A, BC, DE, HL.
StorageV2_ComputeD1CRC32:
	push hl
	call StorageCRC32Init
	pop hl
	push hl
	ld bc, 10 ; bytes 0..9
	call StorageCRC32Update
	pop hl
	ld de, V2_OPT_HDR_SIZE
	add hl, de
	ld bc, V2_OPT_BODY_SIZE ; bytes 16..31
	call StorageCRC32Update
	jmp StorageCRC32Finish

; Validate D1 slot A (0=A, 1=B). Preserves rSVBK. Restores MBC3SRamBank = 1.
; Returns nc (A=0) if valid, c (A=V2_ERR_DOMAIN_CORRUPT) if invalid.
StorageV2_ValidateD1::
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	xor a
	ld [MBC3SRamBank], a
	ld a, b
	call StorageV2_D1Ptr
	push hl
	ld de, V2_MagicD1
	ld b, 6
	call StorageV2_CmpBytes
	pop hl
	jr nz, .bad
	; Check reserved byte 14 == 0 and CommitByte 15 == $a5
	push hl
	ld de, 14
	add hl, de
	ld a, [hli]
	and a
	jr nz, .bad_pop
	ld a, [hl]
	cp V2_COMMIT_BYTE
	jr nz, .bad_pop
	pop hl
	push hl
	call StorageV2_ComputeD1CRC32
	pop hl
	ld de, 10
	add hl, de
	ld de, STORAGE_CRC
	ld b, 4
	call StorageV2_CmpBytes
	jr nz, .bad
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.bad_pop
	pop hl
.bad
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_DOMAIN_CORRUPT
	scf
	ret

; Atomic A/B commit of Domain 1 (Options + RTC, 32 B) from 16-byte body at HL (WRAM).
; Comprehensive source check: if an active D1 exists, validates it BEFORE invalidating
; the inactive peer. Increments Generation32, invalidates peer $00, writes header+body,
; computes & read-back verifies CRC32, atomically writes CommitByte $a5.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_CommitD1::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	; Copy 16-byte caller body into V2_STAGE + 16..31 (so caller HL can be in any WRAM bank? Assume WRAM5 or C000..CFFF)
	ld de, V2_STAGE + 16
	ld c, V2_OPT_BODY_SIZE
.cp_body
	ld a, [hli]
	ld [de], a
	inc e
	dec c
	jr nz, .cp_body
	; Determine active D1 slot and verify it if valid
	ld a, [V2_DOM_D1_SEL]
	ld b, a
	and 3
	jr z, .fresh_d1
	; Active slot = bit 7 of V2_DOM_D1_SEL (0=A, 1=B)
	ld a, b ; retain the active bit discarded by AND 3
	rlca
	and 1
	ld c, a ; C = active slot
	push bc
	call StorageV2_ValidateD1
	pop bc
	jmp c, .fail ; comprehensive source verification caught corrupt active D1!
	; Read active Generation32 into V2_STAGE + 6..9 and increment
	xor a
	ld [MBC3SRamBank], a
	ld a, c
	call StorageV2_D1Ptr
	ld de, 6
	add hl, de
	ld de, V2_STAGE + 6
	ld b, 4
.rd_gen
	ld a, [hli]
	ld [de], a
	inc e
	dec b
	jr nz, .rd_gen
	ld hl, V2_STAGE + 6
	call StorageV2_IncU32
	ld a, c
	xor 1 ; target = inactive peer
	jr .have_target
.fresh_d1
	; Fresh save: Generation32 = 1, target = slot A (0)
	ld hl, V2_STAGE + 6
	ld a, 1
	ld [hli], a
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	xor a ; target = 0 (A)
.have_target
	ld [V2_DOM_SCRATCH0], a ; target slot (0 or 1)
	; Stage magic + version in V2_STAGE + 0..5
	ld hl, V2_MagicD1
	ld de, V2_STAGE
	ld b, 6
.cp_mag
	ld a, [hli]
	ld [de], a
	inc e
	dec b
	jr nz, .cp_mag
	xor a
	ld [V2_STAGE + 14], a ; reserved = 0
	ld [V2_STAGE + 15], a ; CommitByte = 0 during write
	; Freeze the intended checksum BEFORE destination writes. Computing it
	; from SRAM here would legitimise a fault after per-byte write checking.
	ld hl, V2_STAGE
	call StorageV2_ComputeD1CRC32
	ld hl, STORAGE_CRC
	ld de, V2_STAGE + 10
	ld b, 4
.stage_crc
	ld a, [hli]
	ld [de], a
	inc e
	dec b
	jr nz, .stage_crc
	; Select Bank 0, invalidate target CommitByte FIRST
	xor a
	ld [MBC3SRamBank], a
	ld a, [V2_DOM_SCRATCH0]
	call StorageV2_D1Ptr ; HL = target
	push hl
	ld de, 15
	add hl, de
	xor a
.invalidate_target
	ld [hl], a ; invalidate draft CommitByte = $00
	cp [hl]
	jmp nz, .fail_write_pop
	pop hl
	; Write header 0..9 + body 16..31
	push hl
	ld de, V2_STAGE
	ld c, 10
.wr_hdr
	ld a, [de]
	call StorageV2_WriteCheckedHLI
	jr c, .fail_write_pop
	inc e
	dec c
	jr nz, .wr_hdr
	; Skip 10..15 for now (write reserved 14 = 0, commit 15 = 0)
	ld de, 4
	add hl, de
	xor a
	call StorageV2_WriteCheckedHLI
	jr c, .fail_write_pop
	call StorageV2_WriteCheckedHLI
	jr c, .fail_write_pop
	ld de, V2_STAGE + 16
	ld c, V2_OPT_BODY_SIZE
.wr_body
	ld a, [de]
	call StorageV2_WriteCheckedHLI
	jr c, .fail_write_pop
	inc e
	dec c
	jr nz, .wr_body
	pop hl
	; Write the independently derived intended CRC to bytes 10..13.
	push hl
	ld de, 10
	add hl, de
	ld de, V2_STAGE + 10
	ld c, 4
.wr_crc
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .wr_crc
	; Read-back verify CRC32 from SRAM before publishing CommitByte
	pop hl
	push hl
	call StorageV2_ComputeD1CRC32
	pop hl
	push hl
	ld de, 10
	add hl, de
	ld de, STORAGE_CRC
	ld b, 4
	call StorageV2_CmpBytes
	pop hl
	jr nz, .fail_verify
	; Reserved byte is outside CRC coverage; check it again before publication.
	ld de, 14
	add hl, de
	ld a, [hli]
	and a
	jr nz, .fail_verify
	; Atomic single-byte CommitByte publication ($a5)
	ld a, V2_COMMIT_BYTE
	ld [hl], a
	cp [hl]
	jr nz, .fail_verify
	; Update V2_DOM_D1_SEL
	ld a, [V2_DOM_SCRATCH0]
	and a
	jr z, .sel_a
	ld a, [V2_DOM_D1_SEL]
	or $82 ; B valid + active=B
	jr .store_sel
.sel_a
	ld a, [V2_DOM_D1_SEL]
	and $7f ; active=A
	or $01 ; A valid
.store_sel
	ld [V2_DOM_D1_SEL], a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail_write_pop
	pop hl
.fail_verify
	ld a, V2_ERR_WRITE_VERIFY
	jr .fail_a
.fail
	ld a, V2_ERR_DOMAIN_CORRUPT
.fail_a
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, b
	scf
	ret

; ---------------- Domain 2 (Tower + Factory, 916 B, Bank 1 A / Bank 0 B) ----------------

; Return A = SRAM bank (1 for A, 0 for B), HL = base addr for D2 slot A (0=A, 1=B).
StorageV2_D2BankPtr:
	and a
	jr z, .is_a
	xor a ; Bank 0
	ld hl, sV2TFImageB
	ret
.is_a
	ld a, 1 ; Bank 1
	ld hl, sV2TFImageA
	ret

; Compute D2 CRC32 over bytes 0..13 + 20..915 of image at HL in currently selected SRAM bank.
StorageV2_ComputeD2CRC32:
	push hl
	call StorageCRC32Init
	pop hl
	push hl
	ld bc, 14 ; bytes 0..13 (magic, ver, gen, core_epoch)
	call StorageCRC32Update
	pop hl
	ld de, V2_TF_HDR_SIZE
	add hl, de
	ld bc, V2_TF_BODY_SIZE ; 896 B
	call StorageCRC32Update
	jmp StorageCRC32Finish

; Validate D2 slot A (0=A, 1=B). Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_ValidateD2::
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, b
	call StorageV2_D2BankPtr
	ld [MBC3SRamBank], a
	push hl
	ld de, V2_MagicD2
	ld b, 6
	call StorageV2_CmpBytes
	pop hl
	jr nz, .bad
	push hl
	ld de, 18
	add hl, de
	ld a, [hli]
	and $fe ; only bit 0 allowed in flags
	jr nz, .bad_pop
	ld a, [hl]
	cp V2_COMMIT_BYTE
	jr nz, .bad_pop
	pop hl
	push hl
	call StorageV2_ComputeD2CRC32
	pop hl
	ld de, 14
	add hl, de
	ld de, STORAGE_CRC
	ld b, 4
	call StorageV2_CmpBytes
	jr nz, .bad
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.bad_pop
	pop hl
.bad
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_DOMAIN_CORRUPT
	scf
	ret

; D2 Fallback Protection Invariant (S2e-R Section 2/3):
; Before overwriting an inactive D2 peer, if BOTH D3A & D3B are valid AND have
; different CoreEpoch32 values AND BOTH D2A & D2B are valid, atomically mirror
; D3_active -> D3_peer (without committing W!) so the retained D3 fallback is
; never orphaned from its only compatible D2 image.
; Fast path when D3A.CoreEpoch == D3B.CoreEpoch: ~300 cyc (0.002f).
; Assumes WRAM5 active. Restores MBC3SRamBank = 1.
StorageV2_EnsureD2FallbackSafe:
	ld a, [V2_DOM_D3_SEL]
	and 3
	cp 3
	jr nz, .safe ; only 0 or 1 D3 image exists
	ld a, [V2_DOM_D2_SEL]
	and 3
	cp 3
	jr nz, .safe ; not overwriting an existing D2 fallback
	; Compare 4-byte CoreEpoch32 of D3A (Bank 1) vs D3B (Bank 0)
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageA + 12
	ld de, V2_PARITY
	ld c, 4
.rd_a
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .rd_a
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageB + 12
	ld de, V2_PARITY
	ld b, 4
.cmp_ep
	ld a, [de]
	cp [hl]
	jr nz, .need_mirror
	inc hl
	inc de
	dec b
	jr nz, .cmp_ep
.safe
	ld a, 1
	ld [MBC3SRamBank], a
	and a
	ret
.need_mirror
	; D3_peer is at an older epoch than D3_active and D2_target may be its only match.
	; Atomically mirror D3_active -> D3_peer (never commits W) before overwriting D2_target!
	jmp StorageV2_MirrorCoreAtomic

; Atomic A/B commit of Domain 2 (Tower + Factory, 916 B).
; Input: A = flags (bit 0 = bump CoreEpoch32 by +1 from active D3 for 2PC Phase 1;
;                   0 = normal facility quick save keeping CoreEpoch == D3.CoreEpoch).
; Enforces D2 Fallback Protection Invariant before touching D2 target.
; Preserves existing Team/Offers from active D2 (if any), overlays live working
; sV2StorageFactoryControls (12 B) and sV2StorageTower (20 B), writes header+CRC32,
; read-back verifies, and atomically flips CommitByte $a5.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
; Optional same-bank frozen-snapshot serializer, with D3's callback contract.
; Runs after header/epoch construction, so PARITY scratch is then released.
StorageV2_CommitD2Captured::
	push hl
	jr StorageV2_CommitD2.start
StorageV2_CommitD2::
	ld hl, 0
	push hl
.start
	ld b, a
	push bc ; retain intended flags across owner callbacks
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	push bc
	call StorageV2_EnsureD2FallbackSafe
	pop bc
	jmp c, .fail_corrupt
	ld a, b
	ld [V2_BOX_COUNT], a ; save flags (bit 0 = epoch bump)
	; Read current CoreEpoch32 from active D3 (or 1 if fresh D3) into V2_PARITY + 10..13
	ld a, [V2_DOM_D3_SEL]
	and 3
	jr z, .fresh_epoch
	ld a, [V2_DOM_D3_SEL]
	rlca
	and 1
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld de, 12 ; D3 CoreEpoch32 offset
	add hl, de
	ld de, V2_PARITY + 10
	ld c, 4
.rd_ep
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .rd_ep
	jr .check_bump
.fresh_epoch
	ld hl, V2_PARITY + 10
	ld a, 1
	ld [hli], a
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
.check_bump
	ld a, [V2_BOX_COUNT]
	bit 0, a
	jr z, .no_bump
	ld hl, V2_PARITY + 10
	call StorageV2_IncU32
.no_bump
	; Check active D2 (comprehensive source verification before touching peer!)
	ld a, [V2_DOM_D2_SEL]
	and 3
	jmp z, .fresh_d2
	ld a, [V2_DOM_D2_SEL]
	rlca
	and 1
	ld [V2_CANDIDATE_POOL], a ; save active D2 slot
	call StorageV2_ValidateD2
	jmp c, .fail_corrupt
	; Read active D2 Generation32 -> V2_PARITY + 6..9 and increment
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D2BankPtr
	ld [MBC3SRamBank], a
	ld de, 6
	add hl, de
	ld de, V2_PARITY + 6
	ld c, 4
.rd_gen
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .rd_gen
	ld de, 4 ; source pointer is at +10; checksum is at +14
	add hl, de
FOR s2g_byte, 0, 4
	ld a, [hli]
	cpl
	ld [V2_BODY_CRC + s2g_byte], a
ENDR
	ld hl, V2_PARITY + 6
	call StorageV2_IncU32
	ld a, [V2_CANDIDATE_POOL]
	xor 1 ; target = inactive peer
	ld [V2_CANDIDATE_ENTRY], a
	; Invalidate target CommitByte FIRST
	call StorageV2_D2BankPtr
	ld [MBC3SRamBank], a
	ld de, 19
	add hl, de
	xor a
.invalidate_target
	ld [hl], a
	cp [hl]
	jmp nz, .fail_verify
	; Copy 896-byte body from active D2 -> target D2
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D2BankPtr ; A=dst bank, HL=dst base
	ld e, a
	ld bc, V2_TF_HDR_SIZE
	add hl, bc
	ld a, l
	ld [V2_DST_SLOT], a
	ld a, h
	ld [V2_DST_SLOT + 1], a
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D2BankPtr ; A=src bank, HL=src base
	ld d, a
	ld bc, V2_TF_HDR_SIZE
	add hl, bc
	ld bc, V2_TF_BODY_SIZE
	call StorageV2_CopySRAMBytes
	jmp c, .fail_a
	jr .overlay_working
.fresh_d2
	; Generation32 = 1, target = slot A (0), zero 896 B body
	ld hl, V2_PARITY + 6
	ld a, 1
	ld [hli], a
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	xor a
	ld [V2_CANDIDATE_ENTRY], a
	call StorageV2_D2BankPtr
	ld [MBC3SRamBank], a
	; Invalidate CommitByte + zero body
	ld bc, V2_TF_IMAGE_SIZE
.zero_d2
	xor a
	call StorageV2_WriteCheckedHLI
	jmp c, .fail_a
	dec bc
	ld a, b
	or c
	jr nz, .zero_d2
	; Raw CRC of 14 zero header bytes followed by 896 zero body bytes.
	assert V2_TF_BODY_SIZE + 14 == 910
	ld a, $a3
	ld [V2_BODY_CRC], a
	ld a, $ba
	ld [V2_BODY_CRC + 1], a
	ld a, $33
	ld [V2_BODY_CRC + 2], a
	ld a, $ba
	ld [V2_BODY_CRC + 3], a
.overlay_working
	call StorageV2_D2WorkingDelta
	jmp c, .fail_a
	call StorageV2_D2HeaderDelta
	; Write D2 header (0..13 + 18..19=0)
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D2BankPtr
	ld [MBC3SRamBank], a
	push hl
	ld de, V2_MagicD2
	ld c, 6
.wr_mag
	ld a, [de]
	call StorageV2_WriteCheckedHLI
	jmp c, .fail_write_pop
	inc de
	dec c
	jr nz, .wr_mag
	ld de, V2_PARITY + 6 ; Gen32 (4) + CoreEpoch32 (4)
	ld c, 8
.wr_ep
	ld a, [de]
	call StorageV2_WriteCheckedHLI
	jmp c, .fail_write_pop
	inc de
	dec c
	jr nz, .wr_ep
	ld de, 4 ; skip CRC32 14..17
	add hl, de
	ld a, [V2_BOX_COUNT]
	and 1
	call StorageV2_WriteCheckedHLI ; flags
	jmp c, .fail_write_pop
	xor a
	ld [hl], a ; CommitByte = 0
	cp [hl]
	jmp nz, .fail_write_pop
	pop hl
	; Optional intended snapshot overlays; header metadata is already durable
	; in the invalid draft, so callbacks may freely use PARITY scratch.
	ld hl, sp + 4
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, h
	or l
	jr z, .capture_done
	call _hl_
	jmp c, .fail_a
.capture_done
	call StorageV2_CheckTFOverlayTarget
	jmp c, .fail_a
	; Publish intended CRC, then independently verify the actual SRAM payload.
FOR s2g_byte, 0, 4
	ld a, [V2_BODY_CRC + s2g_byte]
	cpl
	ld [STORAGE_CRC + s2g_byte], a
ENDR
	push hl
	ld de, 14
	add hl, de
	ld de, STORAGE_CRC
	ld c, 4
.wr_crc
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .wr_crc
	pop hl
	push hl
	call StorageV2_ComputeD2CRC32
	pop hl
	push hl
	ld de, 14
	add hl, de
	ld de, STORAGE_CRC
	ld b, 4
	call StorageV2_CmpBytes
	pop hl
	jr nz, .fail_verify
	; Flags are outside CRC coverage; compare the exact intended value.
	push hl
	ld hl, sp + 5
	ld a, [hl]
	and 1
	ld b, a
	pop hl
	ld de, 18
	add hl, de
	ld a, [hli]
	cp b
	jr nz, .fail_verify
	; Atomic single-byte CommitByte publication ($a5)
	ld a, V2_COMMIT_BYTE
	ld [hl], a
	cp [hl]
	jr nz, .fail_verify
	; Update V2_DOM_D2_SEL
	ld a, [V2_CANDIDATE_ENTRY]
	and a
	jr z, .sel_a
	ld a, [V2_DOM_D2_SEL]
	or $82
	jr .store_sel
.sel_a
	ld a, [V2_DOM_D2_SEL]
	and $7f
	or $01
.store_sel
	ld [V2_DOM_D2_SEL], a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	pop de ; discard flags
	pop hl ; discard callback
	xor a
	ret
.fail_write_pop
	pop hl
.fail_verify
	ld a, V2_ERR_WRITE_VERIFY
	jr .fail_a
.fail_corrupt
	ld a, V2_ERR_DOMAIN_CORRUPT
.fail_a
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	pop de ; discard flags
	pop hl ; discard callback
	ld a, b
	scf
	ret

; ---------------- Domain 3 (Core + 18-Box Dir + Mail + Parity, 5,381 B) ----------------

; Return A = SRAM bank (1 for A, 0 for B), HL = base addr for D3 slot A (0=A, 1=B).
StorageV2_D3BankPtr:
	and a
	jr z, .is_a
	xor a ; Bank 0
	ld hl, sV2CoreImageB
	ret
.is_a
	ld a, 1 ; Bank 1
	ld hl, sV2CoreImageA
	ret

; Validate D3 slot A (0=A, 1=B): magic, version, size, CommitByte, HeaderCRC16,
; full 5,349-byte BodyCRC32, AND 18-box directory structural references.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_ValidateD3::
	ld b, a
	ld c, V2_COMMIT_BYTE
	jr StorageV2_ValidateD3Common
; Mirroring must validate the copied checksums, not recompute/reseal them from
; the destination. The copied marker remains zero until this succeeds.
StorageV2_ValidateUnpublishedD3:
	ld b, a
	ld c, 0
StorageV2_ValidateD3Common:
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, b
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	push hl
	ld de, V2_MagicD3
	ld b, 8
	call StorageV2_CmpBytes
	pop hl
	jr nz, .bad
	; Check Flags (byte 30 == 0) and CommitByte (byte 31 == $a5)
	push hl
	ld de, 30
	add hl, de
	ld a, [hli]
	and a
	jr nz, .bad_pop
	ld a, [hl]
	cp c
	jr nz, .bad_pop
	pop hl
	; Check HeaderCRC16 over bytes 0..27 against LE bytes 28..29
	push hl
	ld bc, 28
	call PackedPC45_CRC16 ; DE = CRC16
	pop hl
	push hl
	ld bc, 28
	add hl, bc
	ld a, [hli]
	cp e
	jr nz, .bad_pop
	ld a, [hl]
	cp d
	jr nz, .bad_pop
	pop hl
	; Full 5,349-byte source-envelope BodyCRC32 (bytes 32..5380)
	push hl
	ld de, V2_CORE_HDR_SIZE
	add hl, de
	ld bc, V2_CORE_BODY_SIZE
	call StorageCRC32
	pop hl
	push hl
	ld de, 16
	add hl, de
	ld de, STORAGE_CRC
	ld b, 4
	call StorageV2_CmpBytes
	pop hl
	jr nz, .bad
	; Structural 18-box directory validation (offset sV2CoreImageADirectory - sV2CoreImageA)
	ld de, sV2CoreImageADirectory - sV2CoreImageA
	add hl, de
	call StorageV2_CheckDirectoryReferences
	jr c, .bad
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.bad_pop
	pop hl
.bad
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_DOMAIN_CORRUPT
	scf
	ret

; Compute & write D3 BodyCRC32 (16..19) + HeaderCRC16 (28..29), read-back verify,
; and atomically publish CommitByte ($a5) for target slot in A (0=A, 1=B).
; Assumes WRAM5 active. Restores MBC3SRamBank = 1.
; The two deriving seal entries below are fixture setup helpers. Real D3
; transactions use SealStreamedD3Expected with independently retained metadata.
StorageV2_SealStreamedD3:
	push af
	xor a
	ld [V2_STREAM_MODE], a
	pop af
	jr StorageV2_SealStreamedD3Expected.body_crc
; DE=intended HeaderCRC16, derived from frozen header fields and body CRC.
StorageV2_SealStreamedD3Expected:
	push af
	ld a, e
	ld [V2_PARITY + 43], a
	ld a, d
	ld [V2_PARITY + 44], a
	ld a, 4
	ld [V2_STREAM_MODE], a
	pop af
.body_crc
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	push hl
FOR s2g_byte, 0, 4
	ld a, [V2_BODY_CRC + s2g_byte]
	cpl
	ld [STORAGE_CRC + s2g_byte], a
ENDR
	pop hl
	jr StorageV2_SealAndPublishD3.crc_ready
StorageV2_SealAndPublishD3:
	push af
	xor a
	ld [V2_STREAM_MODE], a
	pop af
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	; Compute BodyCRC32 over 5,349 B body
	push hl
	ld de, V2_CORE_HDR_SIZE
	add hl, de
	ld bc, V2_CORE_BODY_SIZE
	call StorageCRC32
	pop hl
.crc_ready
	push hl
	ld de, 16
	add hl, de
	ld de, STORAGE_CRC
	ld c, 4
.wr_bcrc
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .wr_bcrc
	pop hl
	; Compute HeaderCRC16 over bytes 0..27 -> bytes 28..29
	ld a, [V2_STREAM_MODE]
	bit 2, a
	jr z, .derive_header
	ld a, [V2_PARITY + 43]
	ld e, a
	ld a, [V2_PARITY + 44]
	ld d, a
	jr .header_ready
.derive_header
	push hl
	ld bc, 28
	call PackedPC45_CRC16
	pop hl
.header_ready
	push hl
	ld bc, 28
	add hl, bc
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	xor a
	call StorageV2_WriteCheckedHLI ; Flags = 0
	jr c, .verify_fail_pop
	ld [hl], a ; CommitByte = 0 until verified
	cp [hl]
	jr nz, .verify_fail_pop
	pop hl
	; Read-back verify BodyCRC32 from SRAM
	push hl
	ld de, V2_CORE_HDR_SIZE
	add hl, de
	ld bc, V2_CORE_BODY_SIZE
	call StorageCRC32
	pop hl
	push hl
	ld de, 16
	add hl, de
	ld de, STORAGE_CRC
	ld b, 4
	call StorageV2_CmpBytes
	pop hl
	jr nz, .verify_fail
	; Read-back verify HeaderCRC16
	push hl
	ld bc, 28
	call PackedPC45_CRC16
	pop hl
	push hl
	ld bc, 28
	add hl, bc
	ld a, [hli]
	cp e
	jr nz, .verify_fail_pop
	ld a, [hl]
	cp d
	jr nz, .verify_fail_pop
	pop hl
	; Flags are outside HeaderCRC16; reject late corruption before publication.
	ld de, 30
	add hl, de
	ld a, [hli]
	and a
	jr nz, .verify_fail
	; Atomic single-byte CommitByte publication ($a5)
	ld a, V2_COMMIT_BYTE
	ld [hl], a
	cp [hl]
	jr nz, .verify_fail
	ld a, 1
	ld [MBC3SRamBank], a
	xor a
	ret
.verify_fail_pop
	pop hl
.verify_fail
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, V2_ERR_WRITE_VERIFY
	scf
	ret

; Atomic A/B commit of Domain 3 (Core + 18-Box Directory + Mail + Parity, 5,381 B).
; Input: A = flags (bit 0 = bump CoreEpoch32 by +1, e.g., 2PC Phase 2 or New Game).
; Comprehensive source-envelope verification validates active D3 BEFORE touching peer.
; Overlays live sV2StorageDirectory (594 B) and sV2StorageMail (769 B), seals with
; BodyCRC32 + HeaderCRC16, read-back verifies, flips CommitByte $a5, and rebuilds
; sV2StorageAllocMap. Preserves rSVBK. Restores MBC3SRamBank = 1.
; Same-bank serializer callback in HL. It runs after verified draft/pool
; preparation and before final verification/publication. The caller freezes
; live sources and W. Callback owns STAGE/PARITY/CRC and released BITMAP[0..44];
; bitmap bytes 45..47 belong to staged/capture/overlay dispatch. Preserve selectors,
; candidate, expected body CRC except through overlay helpers, and WRAM bank 5.
; Full-game callbacks can be same-bank far-jump shims to owner serializers.
; Carry/A failure aborts without publication or clearing the working witness.
; Scoped saves inherit committed PC/mail/pool state, retaining unsaved W and
; its independent witness. Only explicit owner callbacks modify the body.
; Bit 0 retains the existing epoch-bump convention (e.g. a reward receipt).
StorageV2_CommitD3ScopedCaptured::
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, [V2_DOM_D3_SEL]
	and 3
	ld c, a
	pop af
	ldh [rSVBK], a
	ld a, c
	and a
	jr z, .unavailable
	ld a, b
	and 1
	or $80
	push hl
	jr StorageV2_CommitD3.start
.unavailable
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, V2_ERR_UNAVAILABLE
	scf
	ret
StorageV2_CommitD3Captured::
	and 1
	push hl
	jr StorageV2_CommitD3.start
StorageV2_CommitD3::
	and 1
	ld hl, 0
	push hl
.start
	push af ; bit7=scoped, bit0=epoch bump; survives scratch/owner callbacks
	ld b, a
	ldh a, [rSVBK]
	push af
	add sp, -16 ; intended generation/epoch/pool CRCs survive owner callbacks
	ld a, 5
	ldh [rSVBK], a
	ld a, b
	ld [V2_PARITY + 44], a
	; Pre-validate working directory W before touching any committed image
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageDirectory
	call StorageV2_CheckDirectoryReferences
	jmp c, .fail_dir
	; Check active D3 (comprehensive source-envelope verification!)
	ld a, [V2_DOM_D3_SEL]
	and 3
	jmp z, .fresh_d3
	ld a, [V2_DOM_D3_SEL]
	rlca
	and 1
	ld [V2_CANDIDATE_POOL], a ; active slot (0=A, 1=B)
	call StorageV2_ValidateD3
	jmp c, .fail_corrupt
	; Read active Gen32 (8..11) and CoreEpoch32 (12..15) into V2_PARITY + 8..15
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld de, 8
	add hl, de
	ld de, V2_PARITY + 8
	ld c, 8
.rd_meta
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .rd_meta
	; Reuse the fully verified source body's CRC; only overwritten bytes are patched.
FOR s2g_byte, 0, 4
	ld a, [hli]
	cpl
	ld [V2_BODY_CRC + s2g_byte], a
ENDR
	ld hl, V2_PARITY + 8
	call StorageV2_IncU32 ; Gen32++
	ld a, [V2_PARITY + 44]
	bit 0, a
	jr z, .no_ep_bump
	ld hl, V2_PARITY + 12
	call StorageV2_IncU32 ; CoreEpoch32++
.no_ep_bump
	ld a, [V2_CANDIDATE_POOL]
	xor 1 ; target = inactive peer
	ld [V2_CANDIDATE_ENTRY], a
	; Invalidate target CommitByte FIRST
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld de, 31
	add hl, de
	xor a
.invalidate_target
	ld [hl], a
	cp [hl]
	ld a, V2_ERR_WRITE_VERIFY
	jmp nz, .fail_a
	; Copy only inherited prefix. Directory/mail and parity are overwritten.
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D3BankPtr
	ld e, a
	ld bc, V2_CORE_HDR_SIZE
	add hl, bc
	ld a, l
	ld [V2_DST_SLOT], a
	ld a, h
	ld [V2_DST_SLOT + 1], a
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D3BankPtr
	ld d, a
	ld bc, V2_CORE_HDR_SIZE
	add hl, bc
	ld bc, sV2CoreImageADirectory - sV2CoreImageA - V2_CORE_HDR_SIZE
	call StorageV2_CopySRAMBytes
	jmp c, .fail_a
	jr .overlay_w
.fresh_d3
	; Fresh save: Gen32 = 1, CoreEpoch32 = 1, target = slot A (0)
	ld hl, V2_PARITY + 8
	ld a, 1
	ld [hli], a
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld a, 1
	ld [hli], a
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	xor a
	ld [V2_CANDIDATE_ENTRY], a
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld bc, V2_CORE_IMAGE_SIZE
.zero_d3
	xor a
	call StorageV2_WriteCheckedHLI
	jmp c, .fail_a
	dec bc
	ld a, b
	or c
	jr nz, .zero_d3
	; Independently known raw CRC of the verified all-zero fresh body.
	assert V2_CORE_BODY_SIZE == 5349
	ld a, $c3
	ld [V2_BODY_CRC], a
	ld a, $15
	ld [V2_BODY_CRC + 1], a
	ld a, $21
	ld [V2_BODY_CRC + 2], a
	ld a, $4e
	ld [V2_BODY_CRC + 3], a
.overlay_w
	ld hl, sp + 19
	bit 7, [hl]
	jr z, .full_working
	call StorageV2_CopyScopedBodyTail
	jmp c, .fail_a
	jr .suffix_done
.full_working
	; Overlay working Directory (594 B) + working Mail (769 B) = 1,363 contiguous bytes
	call StorageV2_WriteWorkingBodyDelta
	jmp c, .fail_a
	ld a, [V2_DOM_D3_SEL]
	and 3
	jr z, .suffix_done
	; Hall, Link and Crystal are inherited, and follow directory/mail in the stream.
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D3BankPtr
	ld e, a
	ld bc, sV2CoreImageADirectory - sV2CoreImageA + V2_DIR_SIZE + 769
	add hl, bc
	ld a, l
	ld [V2_DST_SLOT], a
	ld a, h
	ld [V2_DST_SLOT + 1], a
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D3BankPtr
	ld d, a
	ld bc, sV2CoreImageADirectory - sV2CoreImageA + V2_DIR_SIZE + 769
	add hl, bc
	ld bc, sV2CoreImageAParity - sV2CoreImageADirectory - V2_DIR_SIZE - 769
	call StorageV2_CopySRAMBytes
	jmp c, .fail_a
.suffix_done
	ld hl, sp + 0
	call StorageV2_InitHeaderShadow
	; Write D3 header bytes 0..15 (magic+ver+size+Gen32+CoreEpoch32) & zero PoolCRCs 20..27
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld de, V2_MagicD3
	ld c, 8
.wr_m3
	ld a, [de]
	call StorageV2_WriteCheckedHLI
	jmp c, .fail_a
	inc de
	dec c
	jr nz, .wr_m3
	ld de, V2_PARITY + 8
	ld c, 8
.wr_g3
	ld a, [de]
	call StorageV2_WriteCheckedHLI
	jmp c, .fail_a
	inc de
	dec c
	jr nz, .wr_g3
	; S2f: Copy previous Pool0CRC32 & Pool1CRC32 (8 B at offset 20..27) if steady-state,
	; then apply exact GF(2) incremental Pool CRC32 & XOR Parity updates for Bitmap(src) XOR Bitmap(W)!
	ld a, [V2_DOM_D3_SEL]
	and 3
	jr z, .pools_fresh
	; Copy 8 bytes (hdr+20..27) from active source -> draft
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D3BankPtr
	ld e, a
	ld bc, 20
	add hl, bc
	ld a, l
	ld [V2_DST_SLOT], a
	ld a, h
	ld [V2_DST_SLOT + 1], a
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D3BankPtr
	ld d, a
	ld bc, 20
	add hl, bc
	ld bc, 8
	call StorageV2_CopySRAMBytes
	jmp c, .fail_a
	ld hl, sp + 19
	bit 7, [hl]
	jr nz, .do_seal_d3 ; inherited parity/Pool CRCs, W was not committed
	ld a, [V2_CANDIDATE_ENTRY]
	ld b, 1 ; steady-state
	ld a, [V2_CANDIDATE_POOL]
	ld c, a
	ld a, 6 ; parity delta and independent intended header
	ld [V2_STREAM_MODE], a
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_ApplyIncrementalPoolsToDraft
	jmp c, .fail_a
	jr .do_seal_d3
.pools_fresh
	ld a, 6
	ld [V2_STREAM_MODE], a
	ld a, [V2_CANDIDATE_ENTRY]
	ld b, 0 ; fresh save
	ld c, 0
	call StorageV2_ApplyIncrementalPoolsToDraft
	jr c, .fail_a
.do_seal_d3
	ld hl, sp + 20 ; callback below header shadow, saved SVBK and commit flags
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, h
	or l
	jr z, .capture_done
	call _hl_
	jr c, .fail_a
	call StorageV2_CheckCoreOverlayTarget
	jr c, .fail_a
.capture_done
	; Seal, verify, and atomically publish $a5
	ld hl, sp + 0
	call StorageV2_IntendedHeaderCRC16
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_SealStreamedD3Expected
	jr c, .fail_a
	; Update V2_DOM_D3_SEL and rebuild sV2StorageAllocMap
	ld a, [V2_CANDIDATE_ENTRY]
	and a
	jr z, .sel_a
	ld a, [V2_DOM_D3_SEL]
	or $82 ; B valid + active=B
	jr .store_sel
.sel_a
	ld a, [V2_DOM_D3_SEL]
	and $7f ; active=A
	or $01 ; A valid
.store_sel
	ld [V2_DOM_D3_SEL], a
	; Build V2_ALLOC_STATUS mask: b0=ImageB, b1=ImageA, b2=0(unmirrored), b3=latest(A=1/B=0)
	ld c, a
	ld b, 0
	bit 1, c ; D3_SEL bit1 = B valid -> ALLOC bit0
	jr z, .no_b
	set 0, b
.no_b
	bit 0, c ; D3_SEL bit0 = A valid -> ALLOC bit1
	jr z, .no_a
	set 1, b
.no_a
	bit 7, c ; D3_SEL bit7 = 0 if latest A -> ALLOC bit3 = 1
	jr nz, .latest_b
	set 3, b
.latest_b
	ld hl, sp + 19
	bit 7, [hl]
	jr z, .clear_witness
	set 2, b ; PC roots now identical; full envelopes may differ
	jr .rebuild_map
.clear_witness
	call StorageV2_ClearWorkingWitness
.rebuild_map
	ld a, b
	call StorageV2_BuildAllocationMap
	jr c, .fail_dir
	xor a
	ld [V2_STREAM_MODE], a
	add sp, 16
	pop af
	ldh [rSVBK], a
	pop de ; discard commit flags
	pop hl ; discard callback
	xor a
	ret
.fail_dir
	ld a, V2_ERR_DIR_INVALID
	jr .fail_a
.fail_corrupt
	ld a, V2_ERR_DOMAIN_CORRUPT
.fail_a
	ld b, a
	xor a
	ld [V2_STREAM_MODE], a ; stack header/pointer no longer owned after return
	ld a, 1
	ld [MBC3SRamBank], a
	add sp, 16
	pop af
	ldh [rSVBK], a
	pop de ; discard commit flags
	pop hl ; discard callback
	ld a, b
	scf
	ret

; Safe full-envelope atomic committed-image mirroring (G -> G-1, NEVER commits W).
; Replaces the S2c directory-only fixture with full 5,381 B atomic A/B mirroring:
;   1. Validates active committed G (full BodyCRC32 + HeaderCRC16 + dir refs).
;   2. Invalidates fallback G-1 CommitByte ($00).
;   3. Copies 5,380 bytes (0..30 + 32..5380) from G -> G-1 (same Gen32 & CoreEpoch32).
;   4. Read-back verifies G-1 BodyCRC32 & HeaderCRC16, then flips G-1 CommitByte $a5.
;   5. Sets mirrored bit 2 in V2_ALLOC_STATUS and rebuilds sV2StorageAllocMap = G U W.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_MirrorCoreAtomic::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, [V2_DOM_D3_SEL]
	and 3
	jmp z, .fail_corrupt
	ld a, [V2_DOM_D3_SEL]
	rlca
	and 1
	ld [V2_CANDIDATE_POOL], a ; src = active G (0=A, 1=B)
	call StorageV2_ValidateD3
	jmp c, .fail_corrupt
	ld a, [V2_CANDIDATE_POOL]
	xor 1
	ld [V2_CANDIDATE_ENTRY], a ; dst = fallback G-1
	; Invalidate G-1 CommitByte FIRST
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld de, 31
	add hl, de
	xor a
.invalidate_target
	ld [hl], a
	cp [hl]
	jmp nz, .fail_write
	; Copy bytes 0..30 (header except CommitByte)
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D3BankPtr
	ld e, a
	ld a, l
	ld [V2_DST_SLOT], a
	ld a, h
	ld [V2_DST_SLOT + 1], a
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D3BankPtr
	ld d, a
	ld bc, 31
	call StorageV2_CopySRAMBytes
	jr c, .fail_a
	; Copy 5,349 B body
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D3BankPtr
	ld e, a
	ld bc, V2_CORE_HDR_SIZE
	add hl, bc
	ld a, l
	ld [V2_DST_SLOT], a
	ld a, h
	ld [V2_DST_SLOT + 1], a
	ld a, [V2_CANDIDATE_POOL]
	call StorageV2_D3BankPtr
	ld d, a
	ld bc, V2_CORE_HDR_SIZE
	add hl, bc
	ld bc, V2_CORE_BODY_SIZE
	call StorageV2_CopySRAMBytes
	jr c, .fail_a
	; Verify against inherited source checksums, then publish. Never reseal a
	; damaged copy into a new valid envelope.
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_ValidateUnpublishedD3
	jr c, .fail_a
	ld a, [V2_CANDIDATE_ENTRY]
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	ld de, 31
	add hl, de
	ld a, V2_COMMIT_BYTE
	ld [hl], a
	cp [hl]
	jr nz, .fail_write
	; Both A and B are now valid & mirrored
	ld a, [V2_DOM_D3_SEL]
	or $03
	ld [V2_DOM_D3_SEL], a
	ld b, $07 ; b0=B, b1=A, b2=mirrored
	bit 7, a
	jr nz, .latest_b
	set 3, b
.latest_b
	ld a, b
	call StorageV2_BuildAllocationMap
	jr c, .fail_corrupt
	ld hl, V2_RECLAIM_COUNT
	call StorageV2_Inc16
	pop af
	ldh [rSVBK], a
	xor a
	ret
.fail_corrupt
	ld a, V2_ERR_DOMAIN_CORRUPT
	jr .fail_a
.fail_write
	ld a, V2_ERR_WRITE_VERIFY
.fail_a
	ld b, a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, b
	scf
	ret

; ---------------- Epoch-Gated 2PC Tower Reward Commit ----------------

; Atomic cross-domain reward commit (D2 + D3):
;   Phase 1: Commit D2' with CoreEpoch = E + 1 (updated Tower reward state).
;   Phase 2: Commit D3' with CoreEpoch = E + 1 (updated Core Bag / BP).
; On any power cut after Phase 1 before Phase 2, cold load sees D2'.CoreEpoch > D3.CoreEpoch
; and automatically ignores D2', restoring D2_old (0 reward loss, 0 duplication).
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_CommitTowerReward2PC::
	ld a, 1 ; bit 0 = bump CoreEpoch32 by +1
	call StorageV2_CommitD2
	ret c
StorageV2_CommitTowerReward2PC_Phase2::
	ld a, 1 ; bit 0 = bump CoreEpoch32 by +1
	jmp StorageV2_CommitD3

; ---------------- Cold-Load Selection & Cross-Domain Recovery ----------------

; Complete cold-boot recovery across all 3 domains:
;   1. M1 Schema v1 check (refuses "JF16" with V2_ERR_UNSUPPORTED_V1, 0 SRAM mutations).
;   2. Validate D3A & D3B -> select highest modular Gen32 -> load W dir/mail + rebuild alloc map.
;   3. Validate D2A & D2B -> select highest modular Gen32 with D2.CoreEpoch <= D3.CoreEpoch
;      (rollover-safe modular <=) -> load sV2StorageFactoryControls & sV2StorageTower.
;   4. Validate D1A & D1B -> select highest modular Gen32.
; Returns: nc (A=0) if at least one valid D3 exists; c (A=V2_ERR_UNSUPPORTED_V1 or
;          V2_ERR_NO_VALID_IMAGE) otherwise. Preserves rSVBK. Restores MBC3SRamBank = 1.
; Verify (and recover single-record erasure in) BOTH Pool 0 and Pool 1 for D3 slot A (0=A, 1=B).
; Assumes WRAM5 active. Returns nc if both pools verified/recovered, c if unrecoverable.
StorageV2_VerifyBothPools:
	push af
	ld b, 0
	call StorageV2_VerifyAndRecoverPool
	jr c, .fail_pop
	pop af
	ld b, 1
	jmp StorageV2_VerifyAndRecoverPool
.fail_pop
	pop af
	scf
	ret

StorageV2_ColdLoadSelect::
	call StorageV2_CheckSchemaCompatibility
	ret c
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	xor a
	ld [V2_DOM_D1_SEL], a
	ld [V2_DOM_D2_SEL], a
	ld [V2_DOM_D3_SEL], a

	; --- Step 1: Validate D3A (0) and D3B (1) ---
	xor a
	call StorageV2_ValidateD3
	jr c, .d3_a_bad
	ld hl, V2_DOM_D3_SEL
	set 0, [hl]
.d3_a_bad
	ld a, 1
	call StorageV2_ValidateD3
	jr c, .d3_b_bad
	ld hl, V2_DOM_D3_SEL
	set 1, [hl]
.d3_b_bad
	ld a, [V2_DOM_D3_SEL]
	and 3
	jmp z, .no_valid_d3
	cp 1
	jr z, .d3_pick_a
	cp 2
	jr z, .d3_pick_b
	; Both D3A and D3B valid: compare Gen32 (offset 8) via modular CompareU32Mod
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageA + 8
	ld de, V2_PARITY
	ld c, 4
.cp_d3a_g
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_d3a_g
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2CoreImageB + 8
	ld de, V2_PARITY + 4
	ld c, 4
.cp_d3b_g
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_d3b_g
	ld hl, V2_PARITY     ; A.Gen32
	ld de, V2_PARITY + 4 ; B.Gen32
	call StorageV2_CompareU32Mod
	jr c, .d3_pick_b ; A < B -> pick B
.d3_pick_a
	ld hl, V2_DOM_D3_SEL
	res 7, [hl] ; active = A
	jr .d3_verify_pools
.d3_pick_b
	ld hl, V2_DOM_D3_SEL
	set 7, [hl] ; active = B
.d3_verify_pools
	; S2f-R integrated cold-load pool verification & automatic D3 fallback:
	; Verify/recover both pools of selected D3; if unrecoverable, fall back to peer D3!
	ld a, [V2_DOM_D3_SEL]
	rlca
	and 1 ; primary slot (0=A, 1=B)
	call StorageV2_VerifyBothPools
	jr nc, .d3_selected
	; Primary D3 has unrecoverable pool corruption -> clear its valid bit & try peer!
	ld a, [V2_DOM_D3_SEL]
	bit 7, a
	jr nz, .drop_b
	res 0, a
	set 7, a ; switch to peer B
	ld [V2_DOM_D3_SEL], a
	bit 1, a
	jmp z, .no_valid_d3
	ld a, 1
	jr .try_peer
.drop_b
	res 1, a
	res 7, a ; switch to peer A
	ld [V2_DOM_D3_SEL], a
	bit 0, a
	jmp z, .no_valid_d3
	xor a
.try_peer
	call StorageV2_VerifyBothPools
	jr nc, .d3_selected
	xor a
	ld [V2_DOM_D3_SEL], a
	jmp .no_valid_d3
.d3_selected
	call StorageV2_ClearWorkingWitness
	; Copy active D3 CoreEpoch32 -> V2_PARITY + 32..35 (kept safe across D2 selection!)
	ld a, [V2_DOM_D3_SEL]
	rlca
	and 1
	call StorageV2_D3BankPtr
	ld [MBC3SRamBank], a
	push hl
	ld de, 12
	add hl, de
	ld de, V2_PARITY + 32
	ld c, 4
.cp_d3_ep
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_d3_ep
	pop hl
	; Restore working Directory (594 B) + Mail (769 B) from active D3
	ld a, [V2_DOM_D3_SEL]
	rlca
	and 1
	call StorageV2_D3BankPtr
	ld d, a
	ld bc, sV2CoreImageADirectory - sV2CoreImageA
	add hl, bc
	ld e, BANK(sV2StorageDirectory)
	ld a, LOW(sV2StorageDirectory)
	ld [V2_DST_SLOT], a
	ld a, HIGH(sV2StorageDirectory)
	ld [V2_DST_SLOT + 1], a
	ld bc, V2_DIR_SIZE + 769
	call StorageV2_CopySRAMBytes
	jmp c, .no_valid_d3
	; Rebuild sV2StorageAllocMap from validated D3A U D3B U W
	ld a, [V2_DOM_D3_SEL]
	ld c, a
	ld b, 0
	bit 1, c
	jr z, .al_nb
	set 0, b
.al_nb
	bit 0, c
	jr z, .al_na
	set 1, b
.al_na
	bit 7, c
	jr nz, .al_lb
	set 3, b
.al_lb
	ld a, b
	call StorageV2_BuildAllocationMap
	jmp c, .no_valid_d3

	; --- Step 2: Validate D2A & D2B with Epoch-Gated Filter (D2.CoreEpoch <= D3.CoreEpoch) ---
	; Disposable working controls are never a fallback when both envelopes fail.
	ld a, BANK(sV2StorageFactoryControls)
	ld [MBC3SRamBank], a
	ld hl, sV2StorageFactoryControls
	ld c, 12
.clear_factory
	xor a
	call StorageV2_WriteCheckedHLI
	jmp c, .no_valid_d3
	dec c
	jr nz, .clear_factory
	ld a, BANK(sV2StorageTower)
	ld [MBC3SRamBank], a
	ld hl, sV2StorageTower
	ld c, 20
.clear_tower
	xor a
	call StorageV2_WriteCheckedHLI
	jmp c, .no_valid_d3
	dec c
	jr nz, .clear_tower
	xor a
	call StorageV2_ValidateD2
	jr c, .d2_a_bad
	; Check D2A.CoreEpoch (Bank 1, sV2TFImageA + 10) <= D3.CoreEpoch (V2_PARITY + 32)
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2TFImageA + 10
	ld de, V2_PARITY + 8
	ld c, 4
.cp_d2a_ep
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_d2a_ep
	ld hl, V2_PARITY + 32 ; D3.CoreEpoch
	ld de, V2_PARITY + 8  ; D2A.CoreEpoch
	call StorageV2_CompareU32Mod
	jr c, .d2_a_bad ; D3.CoreEpoch < D2A.CoreEpoch => D2A is from uncommitted 2PC -> reject!
	ld hl, V2_DOM_D2_SEL
	set 0, [hl]
.d2_a_bad
	ld a, 1
	call StorageV2_ValidateD2
	jr c, .d2_b_bad
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2TFImageB + 10
	ld de, V2_PARITY + 8
	ld c, 4
.cp_d2b_ep
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_d2b_ep
	ld hl, V2_PARITY + 32 ; D3.CoreEpoch
	ld de, V2_PARITY + 8  ; D2B.CoreEpoch
	call StorageV2_CompareU32Mod
	jr c, .d2_b_bad ; D3.CoreEpoch < D2B.CoreEpoch => reject!
	ld hl, V2_DOM_D2_SEL
	set 1, [hl]
.d2_b_bad
	ld a, [V2_DOM_D2_SEL]
	and 3
	jmp z, .d2_done ; no eligible D2 (e.g., fresh save)
	cp 1
	jr z, .d2_pick_a
	cp 2
	jr z, .d2_pick_b
	; Both eligible: pick highest modular Gen32 (offset 6)
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2TFImageA + 6
	ld de, V2_PARITY
	ld c, 4
.cp_d2a_g
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_d2a_g
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2TFImageB + 6
	ld de, V2_PARITY + 4
	ld c, 4
.cp_d2b_g
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_d2b_g
	ld hl, V2_PARITY
	ld de, V2_PARITY + 4
	call StorageV2_CompareU32Mod
	jr c, .d2_pick_b
.d2_pick_a
	ld hl, V2_DOM_D2_SEL
	res 7, [hl]
	jr .d2_restore
.d2_pick_b
	ld hl, V2_DOM_D2_SEL
	set 7, [hl]
.d2_restore
	; Restore working FactoryControls (12 B) and StorageTower (20 B) from active D2
	ld a, [V2_DOM_D2_SEL]
	rlca
	and 1
	call StorageV2_D2BankPtr
	ld d, a
	ld bc, V2_TF_HDR_SIZE + 856
	add hl, bc
	ld e, BANK(sV2StorageFactoryControls)
	ld a, LOW(sV2StorageFactoryControls)
	ld [V2_DST_SLOT], a
	ld a, HIGH(sV2StorageFactoryControls)
	ld [V2_DST_SLOT + 1], a
	ld bc, 12
	call StorageV2_CopySRAMBytes
	jmp c, .no_valid_d3
	ld a, [V2_DOM_D2_SEL]
	rlca
	and 1
	call StorageV2_D2BankPtr
	ld d, a
	ld bc, V2_TF_HDR_SIZE + 868
	add hl, bc
	ld e, BANK(sV2StorageTower)
	ld a, LOW(sV2StorageTower)
	ld [V2_DST_SLOT], a
	ld a, HIGH(sV2StorageTower)
	ld [V2_DST_SLOT + 1], a
	ld bc, 20
	call StorageV2_CopySRAMBytes
	jr c, .no_valid_d3
	; Epoch advances only after a reward receipt or authorised New Game. An
	; older claimable facility state cannot reopen a prize in the newer Core.
	call StorageV2_SuppressReplayedReward
	jr c, .no_valid_d3
.d2_done

	; --- Step 3: Validate D1A (0) and D1B (1) ---
	xor a
	call StorageV2_ValidateD1
	jr c, .d1_a_bad
	ld hl, V2_DOM_D1_SEL
	set 0, [hl]
.d1_a_bad
	ld a, 1
	call StorageV2_ValidateD1
	jr c, .d1_b_bad
	ld hl, V2_DOM_D1_SEL
	set 1, [hl]
.d1_b_bad
	ld a, [V2_DOM_D1_SEL]
	and 3
	jr z, .d1_done
	cp 1
	jr z, .d1_pick_a
	cp 2
	jr z, .d1_pick_b
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2OptImageA + 6
	ld de, V2_PARITY
	ld c, 4
.cp_d1a_g
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_d1a_g
	ld hl, sV2OptImageB + 6
	ld de, V2_PARITY + 4
	ld c, 4
.cp_d1b_g
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .cp_d1b_g
	ld hl, V2_PARITY
	ld de, V2_PARITY + 4
	call StorageV2_CompareU32Mod
	jr c, .d1_pick_b
.d1_pick_a
	ld hl, V2_DOM_D1_SEL
	res 7, [hl]
	jr .d1_done
.d1_pick_b
	ld hl, V2_DOM_D1_SEL
	set 7, [hl]
.d1_done
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	xor a
	ret
.no_valid_d3
	xor a
	ld [V2_DOM_D3_SEL], a
	ld [V2_ALLOC_STATUS], a
	ld a, 1
	ld [MBC3SRamBank], a
	pop af
	ldh [rSVBK], a
	ld a, V2_ERR_NO_VALID_IMAGE
	scf
	ret

; Cold-load only: PARITY+32 holds the selected, fully validated Core epoch.
; Retains the approved D2 <= Core selection rule and all committed bytes.
; Strictly older active/claimable states are stale: Core has already advanced
; through a receipt/New Game. Preserve history, closing resume/claim paths.
StorageV2_SuppressReplayedReward:
	ld a, [V2_DOM_D2_SEL]
	rlca
	and 1
	call StorageV2_D2BankPtr
	ld [MBC3SRamBank], a
	ld de, 10
	add hl, de
	ld de, V2_PARITY + 8
	ld c, 4
.epoch
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .epoch
	ld hl, V2_PARITY + 32
	ld de, V2_PARITY + 8
	call StorageV2_CompareU32Mod
	ret c ; impossible after the compatibility filter; refuse if it changes
	jr z, .done
	ld a, BANK(sV2StorageTower)
	ld [MBC3SRamBank], a
	ld hl, sV2StorageTower
	ld a, [hl]
	cp BATTLETOWER_SAVED_AND_LEFT
	jr c, .done
	cp BATTLETOWER_RECEIVED_REWARD
	jr nc, .done
	ld a, BATTLETOWER_RECEIVED_REWARD
	call StorageV2_WriteCheckedHLI
	ret c
.done
	ld a, 1
	ld [MBC3SRamBank], a
	xor a
	ret

StorageV2_DomainsEnd::
