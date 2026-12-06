; Stable, one-based global indexes, never runtime handles.
; A = action, BC = number of valid bits, DE = index, HL = array.
; Returns A/C = checked bit (or zero for writes), carry on invalid input.
; Does not touch banks, interrupts, allocation state or bytes outside the array.
DexIndexFlagAction::
	push af
	ld a, d
	or e
	jr z, .invalid
	ld a, d
	cp $ff
	jr nz, .ordinary
	ld a, e
	cp $fe
	jr nc, .invalid
.ordinary
	dec de
	ld a, e
	sub c
	ld a, d
	sbc b
	jr nc, .invalid
	pop af
	ld b, a
	call FlagAction
	ld a, b
	cp CHECK_FLAG
	ld a, 0
	jr nz, .done
	ld a, c
.done
	and a
	ld c, a
	ret
.invalid
	pop af
	xor a
	ld c, a
	scf
	ret

; Legacy public flag callers supply a zero-based STATIC byte enum in C.
; This adapter stays static until M3d, so it needs no allocation or IE mask.
PokedexByteFlagAction::
	ld a, b
	ld e, c
	ld d, 0
	inc de
	ld bc, NUM_POKEMON
	jr DexIndexFlagAction

; BC = number of meaningful bits, HL = array -> DE = count (word).
; Ignore padding bits; BC=0 is safe. No WRAM scratch or allocation.
CountDexFlags::
	ld de, 0
.byte
	ld a, b
	or c
	ret z
	ld a, [hli]
	push hl
	ld h, 8
.bit
	rrca
	jr nc, .clear
	inc de
.clear
	dec bc
	ld l, a
	ld a, b
	or c
	ld a, l
	jr z, .last
	dec h
	jr nz, .bit
	pop hl
	jr .byte
.last
	pop hl
	ret

; BC = stable one-based global index. Preserve BC/DE/HL and WRAM bank.
CheckDexSeenIndex::
	push hl
	ld hl, wPokedexSeen
	jr CheckDexIndexFlag
CheckDexCaughtIndex::
	push hl
	ld hl, wPokedexCaught
CheckDexIndexFlag:
	push bc
	push de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ld d, b
	ld e, c
	ld bc, NUM_POKEMON
	ld a, CHECK_FLAG
	call DexIndexFlagAction
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	pop de
	pop bc
	pop hl
	ret

; DE = word count, HL = output, B/C = PrintNum options/digits.
; Bank 1 selected, wStringBuffer2 is transient formatting scratch.
PrintDexCountDE::
	ld a, d
	ld [wStringBuffer2], a
	ld a, e
	ld [wStringBuffer2 + 1], a
	ld de, wStringBuffer2
	jmp PrintNum
