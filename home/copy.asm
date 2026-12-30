_CopyBytes::
; copy bc bytes from hl to de
; Copies 4 bytes per loop pass (Polished Crystal): about 7 cycles per byte
; instead of 10. Returns bc = 0 and z, a = the last byte copied (unchanged
; if bc = 0); carry is not kept.
	inc b ; we bail the moment b hits 0, so include the last run

	srl c
	jr nc, .skip1
	ld a, [hli]
	ld [de], a
	inc de

.skip1
	srl c
	jr nc, .skip2
rept 2
	ld a, [hli]
	ld [de], a
	inc de
endr

.skip2
	jr z, .next
.loop
rept 4
	ld a, [hli]
	ld [de], a
	inc de
endr
	dec c
	jr nz, .loop

.next
	dec b
	ret z

	ld c, $40 ; 256 bytes, 4 per pass
	jr .loop

CopyBytesInBlocksOfEight::
; Same register results as CopyBytes, and keeps carry. The length in bc must be a multiple of eight.
	push af
rept 3
	srl b
	rr c
endr
	pop af
	inc b
	inc c
	jr .HandleLoop
.CopyBlock:
rept 8
	ld a, [hli]
	ld [de], a
	inc de
endr
.HandleLoop:
	dec c
	jr nz, .CopyBlock
	dec b
	jr nz, .CopyBlock
	ret

_ByteFill::
; fill bc bytes with the value of a, starting at hl
; Writes 8 bytes per loop pass (about twice as fast as one byte per pass:
; map changes clear ~1800 bytes with this). Preserves de; returns a = value
; and bc = 0, like before.
	push de
	ld d, a
	ld a, c
	and %111
	ld e, a ; leftover bytes
	; bc /= 8
	srl b
	rr c
	srl b
	rr c
	srl b
	rr c
	ld a, d
	inc b ; we bail the moment b hits 0, so include the last run
	inc c ; same thing; include last block
	jr .HandleLoop
.Put8Bytes:
rept 8
	ld [hli], a
endr
.HandleLoop:
	dec c
	jr nz, .Put8Bytes
	dec b
	jr nz, .Put8Bytes
	inc e
	jr .HandleLeftover
.PutByte:
	ld [hli], a
.HandleLeftover:
	dec e
	jr nz, .PutByte
	pop de
	ret

GetFarByte::
; retrieve a single byte from a:hl, and return it in a.
; Preserves bc, de, hl.
	push bc
	ld b, a
	ldh a, [hROMBank]
	ld c, a
	ld a, b
	rst Bankswitch
	ld b, [hl]
	ld a, c
	rst Bankswitch
	ld a, b
	pop bc
	ret

GetFarWord::
; retrieve a word from a:hl, and return it in hl.
; Preserves bc, de.
	push bc
	ld b, a
	ldh a, [hROMBank]
	ld c, a
	ld a, b
	rst Bankswitch
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, c
	rst Bankswitch
	pop bc
	ret

FarCopyColorWRAM::
; copy bc bytes from hl to de in WRAM bank "GBC Video"
	ld a, BANK("GBC Video")
	; fallthrough
FarCopyWRAM::
; copy bc bytes from hl to de in WRAM bank a
	call StackCallInWRAMBankA
	jmp _CopyBytes

GetFarWRAMByte::
; retrieve a single byte from WRAM bank a at hl, and return it in a.
; Preserves bc, de, hl.
	push bc
	ld b, a
	ldh a, [rSVBK]
	ld c, a
	ld a, b
	ldh [rSVBK], a
	ld b, [hl]
	ld a, c
	ldh [rSVBK], a
	ld a, b
	pop bc
	ret
