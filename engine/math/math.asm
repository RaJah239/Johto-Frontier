_Multiply::
; hMultiplier is one byte.
	ldh a, [hMultiplicand]
	and a
	jr z, .word
	ld e, a
	ldh a, [hMultiplicand + 1]
	ld h, a
	ldh a, [hMultiplicand + 2]
	ld l, a

	xor a
	ld d, a
	ldh [hProduct], a
	ldh [hProduct + 1], a
	ldh [hProduct + 2], a
	ldh [hProduct + 3], a
	ldh a, [hMultiplier]
	and a
	ret z
.loop
	rra
	jr nc, .next

	ld c, a ; store multiplier in c

	ldh a, [hProduct + 3]
	add l
	ldh [hProduct + 3], a
	ldh a, [hProduct + 2]
	adc h
	ldh [hProduct + 2], a
	ldh a, [hProduct + 1]
	adc e
	ldh [hProduct + 1], a
	ldh a, [hProduct]
	adc d
	ldh [hProduct], a

	ld a, c ; retrieve multiplier

.next
	add hl, hl
	rl e
	rl d
	and a
	jr nz, .loop
	ret

.word
; The usual case, a 2-byte multiplicand: the product (a:hl) shifts in as the
; multiplier shifts out of a.
	ld h, a
	ld l, a
	ldh a, [hMultiplicand + 1]
	ld d, a
	ldh a, [hMultiplicand + 2]
	ld e, a
	ldh a, [hMultiplier]
	ld b, 8
.bit
	add hl, hl
	rla
	jr nc, .no_add
	add hl, de
	adc 0
.no_add
	dec b
	jr nz, .bit
	ldh [hProduct + 1], a
	ld a, h
	ldh [hProduct + 2], a
	ld a, l
	ldh [hProduct + 3], a
	xor a
	ldh [hProduct], a
	ret

; (its own section: it fits between the joypad vector and the header)
SECTION "Division", ROM0

_Divide::
	ldh a, [hDivisor]
	and a
	ret z

	ld d, a
	ld c, LOW(hDividend)
	ld e, 0 ; remainder so far
.loop
	ldh a, [c]
	ld h, a
	; a zero byte with nothing left over divides to a zero byte
	or e
	jr z, .store
	ld a, e
	rept 8
	; shift the next dividend bit into the remainder; h's freed low bit
	; takes the quotient bit
	sla h
	rla
	jr c, .subtract\@ ; (9-bit remainder: more than the divisor)
	cp d
	jr c, .next\@
.subtract\@
	sub d
	inc h
.next\@
	endr
	ld e, a
.store
	ld a, c
	add hMathBuffer - hDividend
	ld l, c
	ld c, a
	ld a, h
	ldh [c], a
	ld c, l
	inc c
	dec b
	jr nz, .loop

	xor a
	ldh [hQuotient], a
	ldh [hQuotient + 1], a
	ldh [hQuotient + 2], a
	ldh [hQuotient + 3], a
	ld a, e
	ldh [hRemainder], a
	ld a, c
	sub LOW(hDividend)
	ld b, a
	ld a, c
	add hMathBuffer - hDividend - 1
	ld c, a
	ldh a, [c]
	ldh [hQuotient + 3], a
	dec b
	ret z
	dec c
	ldh a, [c]
	ldh [hQuotient + 2], a
	dec b
	ret z
	dec c
	ldh a, [c]
	ldh [hQuotient + 1], a
	dec b
	ret z
	dec c
	ldh a, [c]
	ldh [hQuotient], a
	ret
