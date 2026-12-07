; Compare two four-byte LE generations in caller-owned WRAM bank 5.
; HL first, DE second -> A=0 equal, 1 first newer, 2 second newer.
; Carry rejects the exactly-half-range ambiguity. Registers clobbered.
; Equal generations still require full image byte equality at selection.
StorageCompareGenerations::
	ld c, 0
	and a
FOR storage_generation_byte, 0, 4
	ld a, [de]
	ld [STORAGE_CRC], a ; transient operand, not a running CRC
	ld a, [hli]
	push hl
	ld hl, STORAGE_CRC
	sbc [hl]
	pop hl
	IF storage_generation_byte < 3
		push af
		or c
		ld c, a
		pop af
	ENDC
	inc de
ENDR
	; A is the high difference byte, C the OR of only the lower three.
	ld b, a
	or c
	ret z
	ld a, b
	cp $80
	jr nz, .ordered
	ld a, c
	and a
	jr z, .ambiguous
.ordered
	and a
	bit 7, b
	ld a, 1
	ret z
	inc a
	ret
.ambiguous
	scf
	ret
