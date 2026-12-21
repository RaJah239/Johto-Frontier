SimpleMultiply::
; Return a * c.
	and a
	ret z

	push bc
	ld b, a
	xor a
.loop
	add c
	dec b
	jr nz, .loop
	pop bc
	ret

SimpleDivide::
; Divide a by c. Return quotient b and remainder a.
	ld b, 0
.loop
	inc b
	sub c
	jr nc, .loop
	dec b
	add c
	ret

Multiply::
; Multiply hMultiplicand (3 bytes) by hMultiplier. Result in hProduct.
; All values are big endian.
	push hl
	push de
	push bc

	call _Multiply

	jmp PopBCDEHL

Divide::
; Divide hDividend length b (max 4 bytes) by hDivisor. Result in hQuotient.
; All values are big endian.
	push hl
	push de
	push bc
	call _Divide
	jmp PopBCDEHL

MSim_ScaleWord::
; (the matchup AI's; in home for AI Matchup bank space)
; The big-endian word at hl *= d / e (at most $ffff). Preserves bc, de, hl.
	ld a, d
	cp e
	ret z
	push hl
	push de
	push bc
	xor a
	ldh [hMultiplicand], a
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hld]
	ldh [hMultiplicand + 2], a
	ld a, d
	ldh [hMultiplier], a
	call Multiply
	pop bc
	pop de
	push de
	push bc
	ld a, e
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 1]
	and a
	jr nz, .max
	ldh a, [hQuotient + 2]
	ld [hli], a
	ldh a, [hQuotient + 3]
	ld [hl], a
	jr .done
.max
	ld a, $ff
	ld [hli], a
	ld [hl], a
.done
	pop bc
	pop de
	pop hl
	ret
