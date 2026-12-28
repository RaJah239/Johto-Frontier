GyroBallPower::
; d = Gyro Ball's power: 25 x the target's Speed / the user's, + 1, at most 150.
; Preserves bc, e and hl. Use with newfarcall.
	push hl
	push bc
	push de
	ld hl, wBattleMonSpeed
	ld de, wEnemyMonSpeed
	ldh a, [hBattleTurn]
	and a
	jr z, .got_speeds
	ld hl, wEnemyMonSpeed
	ld de, wBattleMonSpeed
.got_speeds
	ld a, [hli]
	ld b, a
	ld c, [hl] ; bc = the user's Speed
	ld a, [de]
	inc de
	ld h, a
	ld a, [de]
	ld l, a ; hl = the target's

; The divisor is one byte: scale both Speeds down until the user's fits.
.scale
	ld a, b
	and a
	jr z, .scaled
	srl b
	rr c
	srl h
	rr l
	jr .scale
.scaled
	or c
	jr nz, .got_divisor
	inc c
.got_divisor

	xor a
	ldh [hMultiplicand + 0], a
	ld a, h
	ldh [hMultiplicand + 1], a
	ld a, l
	ldh [hMultiplicand + 2], a
	ld a, 25
	ldh [hMultiplier], a
	call Multiply
	ld a, c
	ldh [hDivisor], a
	ld b, 4
	call Divide

	ldh a, [hQuotient + 1]
	ld b, a
	ldh a, [hQuotient + 2]
	or b
	jr nz, .max
	ldh a, [hQuotient + 3]
	cp 150
	jr nc, .max
	inc a
	jr .done
.max
	ld a, 150
.done
	pop de
	ld d, a
	pop bc
	pop hl
	ret
