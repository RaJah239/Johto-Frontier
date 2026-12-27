PlaceNextVWFChar::
; Place character a (just read from [de]) at hl with offset in c.
; Advances de to the next character.
; Returns z if the character is the string terminator.
	inc de
	cp "@"
	ret z

	push bc
	push de

	push hl
	sub FIRST_VWF_CHAR
	jr nc, .valid
	ld a, FAILSAFE_VWF_CHAR - FIRST_VWF_CHAR
.valid
	; get VWFWidths + a
	ld e, a
	ld d, 0
	ld hl, VWFWidths
	add hl, de
	ld b, [hl] ; b = width in pixels
	; get VWFCharacterGFX + a * LEN_1BPP_TILE
	ld h, d
	ld l, e
	add hl, hl ; * 2
	add hl, hl ; * 4
	add hl, hl ; * 8
	ld de, VWFCharacterGFX
	add hl, de
	ld d, h ; de = 1bpp tile gfx
	ld e, l
	pop hl

	push hl

	push bc
	; one tile is 16 bytes, advance hl by bc>>3 tiles
	ld b, 0
	ld a, c
	and %11111000
	add a
	rl b
	ld c, a
	add hl, bc
	pop bc

	push bc
	ld a, c
	and %00000111
	ld c, a
	ld a, 8
.insert_loop
	push af
	ld a, [de]
	inc de
	push de
	ld d, a
	ld e, 0
	push bc
	inc c
.shift_loop
	dec c
	jr z, .shift_done
	srl d
	rr e
	jr .shift_loop
.shift_done
	pop bc
	inc hl
	push hl
	ld a, d
	or [hl]
	ld [hld], a
	ld [hl], a
	ld a, e
	ld de, 1 tiles + 1
	add hl, de
	or [hl]
	ld [hld], a
	ld [hl], a
	pop hl
	pop de
	pop af
	inc hl
	dec a
	jr nz, .insert_loop
	pop bc

	ld a, b
	add c
	ld c, a

	pop hl
	pop de
	pop af ; from push bc

	ld b, a
	or 1
	ret

PlaceNextVWFCharInverted::
; Like PlaceNextVWFChar, but clears the character's pixels to color 0 instead
; of setting them to color 3: white text on a black (color 3) background.
	inc de
	cp "@"
	ret z

	push bc
	push de

	push hl
	sub FIRST_VWF_CHAR
	jr nc, .valid
	ld a, FAILSAFE_VWF_CHAR - FIRST_VWF_CHAR
.valid
	; get VWFWidths + a
	ld e, a
	ld d, 0
	ld hl, VWFWidths
	add hl, de
	ld b, [hl] ; b = width in pixels
	; get VWFCharacterGFX + a * LEN_1BPP_TILE
	ld h, d
	ld l, e
	add hl, hl ; * 2
	add hl, hl ; * 4
	add hl, hl ; * 8
	ld de, VWFCharacterGFX
	add hl, de
	ld d, h ; de = 1bpp tile gfx
	ld e, l
	pop hl

	push hl

	push bc
	; one tile is 16 bytes, advance hl by bc>>3 tiles
	ld b, 0
	ld a, c
	and %11111000
	add a
	rl b
	ld c, a
	add hl, bc
	pop bc

	push bc
	ld a, c
	and %00000111
	ld c, a
	ld a, 8
.insert_loop
	push af
	ld a, [de]
	inc de
	push de
	ld d, a
	ld e, 0
	push bc
	inc c
.shift_loop
	dec c
	jr z, .shift_done
	srl d
	rr e
	jr .shift_loop
.shift_done
	pop bc
	inc hl
	push hl
	; clear the character's pixels in each bitplane (leave the rest alone)
	ld a, d
	cpl
	ld d, a
	and [hl]
	ld [hld], a
	ld a, d
	and [hl]
	ld [hl], a
	ld a, e
	cpl
	ld de, 1 tiles + 1
	add hl, de
	ld d, a
	and [hl]
	ld [hld], a
	ld a, d
	and [hl]
	ld [hl], a
	pop hl
	pop de
	pop af
	inc hl
	dec a
	jr nz, .insert_loop
	pop bc

	ld a, b
	add c
	ld c, a

	pop hl
	pop de
	pop af ; from push bc

	ld b, a
	or 1
	ret

_GetNextVWFLength::
; Returns length of character a (just read from [de]) in c.
; Advances de to the next character.
	inc de
	cp "@"
	ret z

	push hl
	push de
	sub FIRST_VWF_CHAR
	jr nc, .valid
	ld a, FAILSAFE_VWF_CHAR - FIRST_VWF_CHAR
.valid
	; get VWFWidths + a
	ld e, a
	ld d, 0
	ld hl, VWFWidths
	add hl, de
	ld a, [hl] ; b = width in pixels
	add c
	ld c, a
	pop de
	pop hl
	or 1
	ret

PlaceVWFStringFast::
; Draw string de (in WRAM: this bank reads it) in colour 3 on a canvas of
; colour 0 at hl (a row of 2bpp tiles), from pixel c. As PlaceVWFString, but
; one far call for the whole string, and a row loop for each shift in the tile
; (rrca and fixed masks), so blank rows and empty spills cost next to nothing
; (the Field Guide's info box).
.char
	ld a, [de]
	inc de
	cp "@"
	ret z
	push de
	push hl
	sub FIRST_VWF_CHAR
	jr nc, .valid
	ld a, FAILSAFE_VWF_CHAR - FIRST_VWF_CHAR
.valid
	ld e, a
	; b = the next character's pixel
	add LOW(VWFWidths)
	ld l, a
	adc HIGH(VWFWidths)
	sub l
	ld h, a
	ld a, c
	add [hl]
	ld b, a
	pop hl
	push hl
	push bc
	; d = the shift in the tile, hl = the tile pixel c is in
	ld a, c
	and %00000111
	ld d, a
	xor c
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	push hl
	; bc = the shift's row loop
	ld a, d
	add a
	add LOW(.Shifts)
	ld l, a
	adc HIGH(.Shifts)
	sub l
	ld h, a
	ld a, [hli]
	ld b, [hl]
	ld c, a
	; de = the glyph
	ld l, e
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, VWFCharacterGFX
	add hl, de
	ld d, h
	ld e, l
	ld h, b
	ld l, c
	pop bc ; the tile
	call _hl_
	pop bc
	ld c, b
	pop hl
	pop de
	jr .char

.Shifts:
	for s, TILE_WIDTH
		dw .Shift{d:s}
	endr

MACRO vwf_shift_rows
; Glyph de in the tile at bc (and the next), shifted right \1 pixels.
.Shift\1:
	ld h, b
	ld l, c
	ld c, TILE_WIDTH
.row\@
	ld a, [de]
	inc de
	and a
	jr z, .next\@
	if \1
		rept \1
			rrca
		endr
		ld b, a
		and $ff >> \1
	endc
	; both bitplanes (colour 3)
	or [hl]
	ld [hli], a
	ld [hld], a
	if \1
		ld a, b
		and LOW(~($ff >> \1))
		jr z, .next\@
		; the spill, in the next tile
		ld b, a
		push hl
		ld a, l
		add LOW(1 tiles)
		ld l, a
		jr nc, .no_carry\@
		inc h
.no_carry\@
		ld a, b
		or [hl]
		ld [hli], a
		ld [hl], a
		pop hl
	endc
.next\@
	inc hl
	inc hl
	dec c
	jr nz, .row\@
	ret
ENDM

	for s, TILE_WIDTH
		vwf_shift_rows {d:s}
	endr
INCLUDE "gfx/vwf.asm"
