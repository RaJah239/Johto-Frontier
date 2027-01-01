GivePokerusAndConvertBerries:
; After every battle. Pokerus lives in MON_CAUGHTBALL bits 7-5 (see POKERUS_F).
	call ConvertBerriesToBerryJuice
	ld a, [wPartyCount]
	and a
	ret z
	ld b, a
	ld hl, wPartyMon1CaughtBall
	ld de, PARTYMON_STRUCT_LENGTH
; Check to see if any of your Pokemon already has Pokerus.
; If so, sample its spread through your party.
; This means that you cannot get Pokerus de novo while
; a party member has an active infection.
.loopMons
	ld a, [hl]
	and POKERUS_DAYS_MASK
	jr nz, .TrySpreadPokerus
	add hl, de
	dec b
	jr nz, .loopMons

	call Random
	and a
	ret nz ; 1/256 chance
	ld a, [wPartyCount]
	call RandomRange
	ld hl, wPartyMon1CaughtBall
	call GetPartyLocation ; a random party mon
	bit POKERUS_F, [hl]
	ret nz ; it has already had Pokerus: immune
	; fallthrough

.infectMon
; hl = a CaughtBall byte: infect it for 1-3 days
	call Random
	and POKERUS_DAYS_MASK
	jr z, .infectMon
	or 1 << POKERUS_F
	ld b, a
	ld a, [hl]
	and CAUGHT_BALL_MASK
	or b
	ld [hl], a
	ret

.TrySpreadPokerus:
; hl = the first infected mon; b = party mons from it to the end
	call Random
	cp 33 percent + 1
	ret nc ; 1/3 chance

	ld a, [wPartyCount]
	cp 2
	ret c ; only one mon, nothing to do

	ld a, b
	cp 2
	jr c, .checkPreviousMonsLoop ; no more mons after this one, go backwards

	call Random
	cp 50 percent + 1
	jr c, .checkPreviousMonsLoop ; 1/2 chance, go backwards
.checkFollowingMonsLoop
	add hl, de
	ld a, [hl]
	bit POKERUS_F, a
	jr z, .infectMon
	and POKERUS_DAYS_MASK
	ret z ; if mon has cured pokerus, stop searching
	dec b ; go on to next mon
	ld a, b
	cp 1
	jr nz, .checkFollowingMonsLoop ; no more mons left
	ret

.checkPreviousMonsLoop
	ld a, [wPartyCount]
	cp b
	ret z ; no more mons
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	ld a, [hl]
	bit POKERUS_F, a
	jr z, .infectMon
	and POKERUS_DAYS_MASK
	ret z ; if mon has cured pokerus, stop searching
	inc b ; go on to next mon
	jr .checkPreviousMonsLoop

ConvertBerriesToBerryJuice:
	call Random
	cp 1 out_of 16 ; 6.25% chance
	ret nc
	ld hl, wPartyMons
	ld a, [wPartyCount]
.partyMonLoop
	push af
	push hl
	ld a, [hl]
	cpspecies SHUCKLE
	jr nz, .loopMon
	ld bc, MON_ITEM
	add hl, bc
	ld a, [hl]
	cp BERRY
	jr z, .convertToJuice

.loopMon
	pop hl
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop af
	dec a
	jr nz, .partyMonLoop
	ret

.convertToJuice
	ld a, BERRY_JUICE
	ld [hl], a
	pop hl
	pop af
	ret
