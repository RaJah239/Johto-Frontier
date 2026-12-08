CountSetBits::
; Count the number of set bits in b bytes starting from hl.
; Return in a, c and [wNumSetBits].
	ld c, 0
.next
	ld a, [hli]
	ld e, a
	ld d, 8

.count
	srl e
	ld a, 0
	adc c
	ld c, a
	dec d
	jr nz, .count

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
; C = live species byte - 1: flags are kept per stable word.
	ld a, c
	inc a
	newfarcall DynLiveToStatic
	jmp c, PokedexFlagInvalid
	dec a
	ld c, a
ENDC
	ld a, c
	cp NUM_POKEMON
	jmp nc, PokedexFlagInvalid
	ld d, 0
	newfarcall SmallFarFlagAction
	ld a, c
	and a
	ret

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
