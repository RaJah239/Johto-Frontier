; Structural directory graph only. Does not validate record contents,
; names, themes or image CRCs. No allocation, SRAM stores or bank changes.
; HL = 528-byte directory in selected/open SRAM; WRAM bank 5 exclusively
; owned. Clobbers registers and the approved 44-byte per-image bitmap.
DEF STORAGE_BITMAP EQU $d516
DEF STORAGE_DIRECTORY_PTR EQU $d54c
DEF STORAGE_BOX_COUNT EQU $d54e
DEF STORAGE_ENTRY EQU $d550

StorageCheckReferences::
	ld a, h
	cp $a0
	jmp c, StorageReferenceFailure
	cp $c0
	jmp nc, StorageReferenceFailure
	push hl
	ld de, 527
	add hl, de
	ld a, h
	cp $c0
	pop hl
	jmp nc, StorageReferenceFailure
	push hl
	ld hl, STORAGE_BITMAP
	ld b, 44
	xor a
.clear
	ld [hli], a
	dec b
	jr nz, .clear
	pop hl
	ld a, 16
	ld [STORAGE_BOX_COUNT], a
.box
	; DE points to the 3 bank-bit bytes (box + 20..22); check reserved high nibble of byte 22.
	ld d, h
	ld e, l
	push hl
	ld bc, 22
	add hl, bc
	ld a, [hl]
	and $f0
	pop hl
	jmp nz, StorageReferenceFailure
	ld a, e
	add 20
	ld e, a
	jr nc, .bank_ptr_ok
	inc d
.bank_ptr_ok
	ld c, 8
	call .group
	ret c
	inc de
	ld c, 8
	call .group
	ret c
	inc de
	ld c, 4
	call .group
	ret c
	; HL is at box + 20; advance 13 bytes to next 33-byte box entry.
	ld de, 13
	add hl, de
	ld a, [STORAGE_BOX_COUNT]
	dec a
	ld [STORAGE_BOX_COUNT], a
	jr nz, .box
	and a
	ret
.group
	ld a, [de]
	ld b, a
.slot_loop
	ld a, [hli]
	and a
	jr nz, .occupied
	rrc b
	jr c, StorageReferenceFailure
	dec c
	jr nz, .slot_loop
	and a
	ret
.occupied
	rrc b
	push de
	ld e, 0
	rl e
	call StorageMarkReference
	pop de
	ret c
	dec c
	jr nz, .slot_loop
	and a
	ret

; A entry, E pool bit. Preserve BC/DE/HL, carry on invalid/duplicate.
StorageMarkReference:
	and a
	jr nz, .ordinary
	ld a, e
	and a
	ret z
	jr StorageReferenceFailure
.ordinary
	cp 175
	jr nc, StorageReferenceFailure
	push bc
	push de
	push hl
	dec a
	ld c, a
	and 7
	ld l, a
	ld h, 0
	ld a, c
	push af
	ld bc, StorageReferenceBits
	add hl, bc
	ld d, [hl]
	pop af
	srl a
	srl a
	srl a
	ld c, a
	ld b, 0
	ld hl, STORAGE_BITMAP
	add hl, bc
	ld a, e
	and a
	jr z, .mark
	ld bc, 22
	add hl, bc
.mark
	ld a, [hl]
	and d
	jr nz, .duplicate
	ld a, [hl]
	or d
	ld [hl], a
	and a
	jr .done
.duplicate
	scf
.done
	pop hl
	pop de
	pop bc
	ret
StorageReferenceFailure:
	scf
	ret
StorageReferenceBits:
	db 1, 2, 4, 8, 16, 32, 64, 128
