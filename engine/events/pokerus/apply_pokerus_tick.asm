ApplyPokerusTick:
; Take b days off every party mon's Pokerus days (MON_CAUGHTBALL bits 6-5),
; stopping at 0. POKERUS_F stays set, so a cured mon is immune for good.
	ld hl, wPartyMon1CaughtBall
	ld a, [wPartyCount]
	and a
	ret z ; make sure it's not wasting time on an empty party
	ld c, a
.loop
	ld a, [hl]
	and POKERUS_DAYS_MASK
	jr z, .next ; not infected
	rlca
	rlca
	rlca ; days in bits 1-0
	assert POKERUS_DAYS_MASK == %01100000
	sub b
	jr nc, .ok ; max(result, 0)
	xor a
.ok
	rrca
	rrca
	rrca ; back to bits 6-5
	ld d, a
	ld a, [hl]
	and ~POKERUS_DAYS_MASK & $ff
	or d
	ld [hl], a
.next
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de
	dec c
	jr nz, .loop
	ret
