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
	ld a, l
	ld [STORAGE_DIRECTORY_PTR], a
	ld a, h
	ld [STORAGE_DIRECTORY_PTR + 1], a
	ld hl, STORAGE_BITMAP
	ld b, 44
	xor a
.clear
	ld [hli], a
	dec b
	jr nz, .clear
	ld a, 16
	ld [STORAGE_BOX_COUNT], a
.box
	ld c, 0
.slot
	call .pointer
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld [STORAGE_ENTRY], a
	call .pointer
	ld de, 20
	add hl, de
	ld a, c
	srl a
	srl a
	srl a
	ld e, a
	ld d, 0
	add hl, de
	ld e, [hl]
	ld a, c
	and 7
	inc a
	ld b, a
	ld a, e
.bank_bit
	rrca
	dec b
	jr nz, .bank_bit
	ld e, 0
	rl e
	ld a, [STORAGE_ENTRY]
	call StorageMarkReference
	ret c
	inc c
	ld a, c
	cp 20
	jr nz, .slot
	call .pointer
	ld de, 22
	add hl, de
	ld a, [hl]
	and $f0
	jr nz, StorageReferenceFailure
	call .pointer
	ld de, 33
	add hl, de
	ld a, l
	ld [STORAGE_DIRECTORY_PTR], a
	ld a, h
	ld [STORAGE_DIRECTORY_PTR + 1], a
	ld hl, STORAGE_BOX_COUNT
	dec [hl]
	jr nz, .box
	and a
	ret
.pointer
	ld a, [STORAGE_DIRECTORY_PTR]
	ld l, a
	ld a, [STORAGE_DIRECTORY_PTR + 1]
	ld h, a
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
