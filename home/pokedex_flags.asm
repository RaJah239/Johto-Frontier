CountSetBits::
; Count the number of set bits in b bytes starting from hl.
; Return in a, c and [wNumSetBits].
	ld c, 0
.next
	ld a, [hli]
	ld e, a
	ld d, 8

IF DEF(DYNAMIC_SPECIES)
.count
	srl e
	jr nc, .next_bit
	inc c
	jr nz, .next_bit
	dec c ; saturate: the count is one byte, the sets hold up to 512 bits
.next_bit
	dec d
	jr nz, .count
ELSE
.count
	srl e
	ld a, 0
	adc c
	ld c, a
	dec d
	jr nz, .count
ENDC

	dec b
	jr nz, .next

	ld a, c
	ld [wNumSetBits], a
	ret

GetWeekday::
	ld a, [wCurDay]
.mod
	sub 7
	jr nc, .mod
	add 7
	ret

SetSeenAndCaughtMon::
	push af
	ld c, a
	ld hl, wPokedexCaught
	ld b, SET_FLAG
	call PokedexFlagAction
	pop af
	; fallthrough

SetSeenMon::
	ld c, a
	ld hl, wPokedexSeen
	ld b, SET_FLAG
	jr PokedexFlagAction

CheckCaughtMon::
	ld c, a
	ld hl, wPokedexCaught
	ld b, CHECK_FLAG
	jr PokedexFlagAction

CheckSeenMon::
	ld c, a
	ld hl, wPokedexSeen
	ld b, CHECK_FLAG
	; fallthrough

PokedexFlagAction::
; Dormant activation: zero-based static byte, original HL/B/E and A/C results.
IF DEF(DYNAMIC_SPECIES)
; C = live species byte - 1: flags are kept per stable word 1..512, so the
; word, not the one-byte static ID, selects the bit.
	push de
	push bc
	ld a, c
	inc a
	newfarcall SpeciesLiveWord ; DE/HL preserved
	ld d, b
	ld e, c
	pop bc
	jr c, .invalid
	ld a, b
	ld bc, DEX_FLAG_CAPACITY
	newfarcall DexIndexFlagAction
	jr c, .invalid
	pop de
	ld d, 0
	ld a, c
	and a
	ret
.invalid
	pop de
	jmp PokedexFlagInvalid
ELSE
	ld a, c
	cp NUM_POKEMON
	jmp nc, PokedexFlagInvalid
	ld d, 0
	newfarcall SmallFarFlagAction
	ld a, c
	and a
	ret
ENDC

; Keep the cold failure path out of the nearly full Home section.
PUSHS
SECTION "Dex Flag Failure", ROM0
PokedexFlagInvalid:
	xor a
	ld c, a
	ld d, 0
	scf
	ret
POPS
