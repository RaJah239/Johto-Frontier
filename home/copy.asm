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
	; bankswitch to new bank
	ldh [hTempBank], a
	ldh a, [hROMBank]
	push af
	ldh a, [hTempBank]
	rst Bankswitch

	; get byte from new bank
	ld a, [hl]
	ldh [hFarByte], a

	; bankswitch to previous bank
	pop af
	rst Bankswitch

	; return retrieved value in a
	ldh a, [hFarByte]
	ret

GetFarWord::
; retrieve a word from a:hl, and return it in hl.
	; bankswitch to new bank
	ldh [hTempBank], a
	ldh a, [hROMBank]
	push af
	ldh a, [hTempBank]
	rst Bankswitch

	; get word from new bank, put it in hl
	ld a, [hli]
	ld h, [hl]
	ld l, a

	; bankswitch to previous bank and return
	pop af
	rst Bankswitch
	ret

FarCopyColorWRAM::
 	ld a, BANK("GBC Video")
 	; fallthrough
FarCopyWRAM::
	ldh [hTempBank], a
	ldh a, [rSVBK]
	push af
	ldh a, [hTempBank]
	ldh [rSVBK], a

	rst CopyBytes

	pop af
	ldh [rSVBK], a
	ret

GetFarWRAMByte::
	ldh [hTempBank], a
	ldh a, [rSVBK]
	push af
	ldh a, [hTempBank]
	ldh [rSVBK], a
	ld a, [hl]
	ldh [hFarByte], a
	pop af
	ldh [rSVBK], a
	ldh a, [hFarByte]
	ret
