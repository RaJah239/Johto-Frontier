GrassKnotPower::
; d = Grass Knot's power, from the target's weight (lb x10, as its Pokedex
; entry stores it): 20 up to 120. Preserves bc, e and hl. Use with newfarcall.
	push hl
	push bc
	push de
	ldh a, [hBattleTurn]
	and a
	ld a, [wEnemyMonSpecies]
	jr z, .got_species
	ld a, [wBattleMonSpecies]
.got_species
	ld b, a
	newfarcall GetDexEntryPointer ; b:de
	ld h, d
	ld l, e
.skip_name
	ld a, b
	call GetFarByte
	inc hl
	cp "@"
	jr nz, .skip_name
	inc hl
	inc hl ; (height)
	ld a, b
	call GetFarWord
	ld d, h
	ld e, l
	ld hl, GrassKnotPowers
	ld b, (GrassKnotPowers.end - GrassKnotPowers) / 3
.loop
	ld a, [hli]
	ld c, a
	ld a, [hli]
	sub e
	ld a, [hli]
	sbc d
	jr c, .got_power ; heavier than this
	dec b
	jr nz, .loop
	ld c, 20
.got_power
	pop de
	ld d, c
	pop bc
	pop hl
	ret

GrassKnotPowers:
; power, weight (lb x10) it must be heavier than
	dbw 120, 4407
	dbw 100, 2202
	dbw  80, 1100
	dbw  60, 550
	dbw  40, 218
.end
