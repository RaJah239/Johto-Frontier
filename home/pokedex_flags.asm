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

; These take a = species ID (not ID - 1). Checks return nz (a and c nonzero)
; if the flag is set. They clobber bc, d and hl, and preserve e.

SetSeenAndCaughtMon::
	push af
	ld hl, wPokedexCaught
	ld d, SET_FLAG
	call MonPokedexFlagAction
	pop af
	; fallthrough

SetSeenMon::
	ld d, SET_FLAG
	jr SeenMonFlagAction

CheckCaughtMon::
	ld hl, wPokedexCaught
	ld d, CHECK_FLAG
	jr MonPokedexFlagAction

CheckSeenMon::
	ld d, CHECK_FLAG
SeenMonFlagAction:
	ld hl, wPokedexSeen
	; fallthrough

MonPokedexFlagAction::
; a = species ID, hl = flag array, d = action
	push hl
	call GetPokemonIndexFromID
	ld b, h
	ld c, l
	pop hl
	; fallthrough

PokedexFlagAction::
; Perform action d (RESET_FLAG, SET_FLAG, CHECK_FLAG) on the flag for 16-bit
; species index bc (1 and up) in flag array hl (wPokedexCaught/wPokedexSeen).
; Index 0 and indexes past the flags (such as EGG's) are never set.
	assert LOW(MAX_DEX_ORDER_LENGTH) == 0
	assert BANK(wPokedexCaught) == BANK(wPokedexSeen)
	dec bc
	ld a, b
	cp HIGH(MAX_DEX_ORDER_LENGTH)
	jr nc, .none
	push de
	ld e, c
	ld b, d
	ld d, a
	call FlagAction
	pop de
	ld a, c
	and a
	ret

.none
	xor a
	ld c, a
	ret
