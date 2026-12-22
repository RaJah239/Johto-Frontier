CountSetBits::
	farjp _CountSetBits

PUSHS
SECTION "Count Set Bits", ROMX
_CountSetBits:
; Count the set bits in the b bytes (1 to 255) at hl. Return the count in bc
; and, big-endian, in [wNumSetBitsHigh] and [wNumSetBits]; a = the count
; capped at 255. hl = wNumSetBits. Clobbers d; preserves e.
	ld d, b
	ld bc, 0
.next
	ld a, [hli]
.count
	srl a
	jr nc, .zero
	inc bc
.zero
	jr nz, .count ; z from srl: no bits left
	dec d
	jr nz, .next
	ld hl, wNumSetBitsHigh
	assert wNumSetBits == wNumSetBitsHigh + 1
	ld [hl], b
	inc hl
	ld [hl], c
	ld a, c
	inc b
	dec b
	ret z
	ld a, $ff
	ret
POPS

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
