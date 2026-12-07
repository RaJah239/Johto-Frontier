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
	jmp nc, .reject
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
	call StorageCheckEnvelope
	jr c, .restore_failure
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
	ld bc, $184e
.copy
	; Commit remains invalid, including while its neighbors are copied.
	ld a, b
	cp $18
	jr nz, .byte
	ld a, c
	cp $2f
	jr z, .advance
.byte
	ld a, [STORAGE_SOURCE]
	ld [MBC3SRamBank], a
	ld a, [hl]
	push af
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	pop af
.write
	ld [de], a
.advance
	inc hl
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .copy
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
