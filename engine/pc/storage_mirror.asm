; Isolated mirror primitive; caller has ALREADY validated the complete
; source image graph/owners/records. Envelope checks alone are insufficient.
; A = selected source SRAM bank 0 (B) or 1 (A), SRAM enabled, WRAM bank 5
; exclusively owned. Interrupts may run only if they do not access SRAM
; or this scratch. Return to the same selected/enabled SRAM and WRAM bank.
; Registers clobbered, carry reports failure. Never samples live owners.
DEF STORAGE_SOURCE EQU $d546
DEF STORAGE_TARGET EQU $d547
DEF STORAGE_SOURCE_PTR EQU $d548
DEF STORAGE_TARGET_PTR EQU $d54a

StorageMirrorVerifiedImage::
	cp 2
	jr nc, .reject
	call StorageMirrorSetup
	call StorageCheckEnvelope
	jr c, .restore_failure
.copy_body
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	call .target_pointer
	ld de, $1f
	add hl, de
	xor a
.invalidate
	ld [hl], a
	cp [hl]
	jr nz, .restore_failure
	call .target_pointer
	ld d, h
	ld e, l
	ld a, [STORAGE_SOURCE_PTR]
	ld l, a
	ld a, [STORAGE_SOURCE_PTR + 1]
	ld h, a
	; Copy $00..$1e (31 bytes), skip $1f (commit marker stays 0), then $20..$184d ($182e = 96*64 + 46).
	ld c, 31
	call .chunk
	inc hl
	inc de
	ld a, 96
.chunks
	push af
	ld c, 64
	call .chunk
	pop af
	dec a
	jr nz, .chunks
	ld c, 46
	call .chunk
	call .target_pointer
	call StorageCheckUncommittedEnvelope
	jr c, .restore_failure
	call .target_pointer
	ld de, $1f
	add hl, de
	ld a, $a5
.commit
	ld [hl], a
	cp [hl]
	jr nz, .restore_failure
	ld a, [STORAGE_SOURCE]
	ld [MBC3SRamBank], a
	and a
	ret
.restore_failure
	ld a, [STORAGE_SOURCE]
	ld [MBC3SRamBank], a
.reject
	scf
	ret
.target_pointer
	ld a, [STORAGE_TARGET_PTR]
	ld l, a
	ld a, [STORAGE_TARGET_PTR + 1]
	ld h, a
	ret
; Copy C bytes (1..64) from STORAGE_SOURCE:[HL] to STORAGE_TARGET:[DE] via STORAGE_STAGE.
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

; Internal entry when the caller JUST verified the source image's envelope and
; payload within the same frozen operation. Destination still undergoes full
; uncommitted envelope verification before committing $a5.
StorageMirrorAdmittedImage::
	cp 2
	jr nc, StorageMirrorVerifiedImage.reject
	call StorageMirrorSetup
	jmp StorageMirrorVerifiedImage.copy_body

StorageMirrorSetup:
	ld [STORAGE_SOURCE], a
	xor 1
	ld [STORAGE_TARGET], a
	ld hl, $a000
	ld de, $a600
	and a
	jr z, .pointers
	ld hl, $a600
	ld de, $a000
.pointers
	ld a, l
	ld [STORAGE_SOURCE_PTR], a
	ld a, h
	ld [STORAGE_SOURCE_PTR + 1], a
	ld a, e
	ld [STORAGE_TARGET_PTR], a
	ld a, d
	ld [STORAGE_TARGET_PTR + 1], a
	ret

; Compare all $184e bytes of Image A (bank 1:$a000) and Image B (bank 0:$a600)
; in 64-byte chunks via STORAGE_STAGE (97*64 + 14 = 6222). Returns z if identical.
StorageCompareImages::
	ld hl, $a000
	ld de, $a600
	ld a, 97
.chunks
	push af
	call .chunk64
	jr nz, .mismatch_pop
	pop af
	dec a
	jr nz, .chunks
	ld c, 14
	jr .chunk
.mismatch_pop
	pop af
	or 1 ; nz
	ret
.chunk64
	ld a, 1
	ld [MBC3SRamBank], a
	push de
	ld de, STORAGE_STAGE
	ld b, 16
.read4
REPT 4
	ld a, [hli]
	ld [de], a
	inc de
ENDR
	dec b
	jr nz, .read4
	pop de
	xor a
	ld [MBC3SRamBank], a
	push hl
	ld hl, STORAGE_STAGE
	ld b, 16
.cmp4
REPT 4
	ld a, [de]
	cp [hl]
	jr nz, .diff
	inc hl
	inc de
ENDR
	dec b
	jr nz, .cmp4
	pop hl
	xor a ; z
	ret
.chunk
	ld a, 1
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
	xor a
	ld [MBC3SRamBank], a
	push hl
	ld hl, STORAGE_STAGE
	ld b, c
.cmp
	ld a, [de]
	cp [hl]
	jr nz, .diff
	inc hl
	inc de
	dec b
	jr nz, .cmp
	pop hl
	xor a ; z
	ret
.diff
	pop hl
	or 1 ; nz
	ret
