; Mainline dex scratch. All indexes/counts are words; no live handles stored.
Pokedex_InitWordState:
	ld hl, wDexWordState
	ld bc, wDexWordStateEnd - wDexWordState
	xor a
	call ByteFill
	ld a, $d3
	ld [wDexWordStateMagic], a
	ld a, $16
	ld [wDexWordStateMagic + 1], a
	ret

; BC = zero-based position -> BC = stable word, carry if outside counted list.
; DE preserved. Also reject zero/reserved words, never their low bytes alone.
Pokedex_ReadOrderWord::
	dex_list_call .Read
.Read
	push de
	ld a, b
	cp HIGH(DEX_ORDER_CAPACITY)
	jr c, .capacity_ok
	jr nz, .none
	ld a, c
	cp LOW(DEX_ORDER_CAPACITY)
	jr nc, .none
.capacity_ok
	ld_word de, wDexListingEnd16
	ld a, c
	sub e
	ld a, b
	sbc d
	jr nc, .none
	ld h, b
	ld l, c
	add hl, hl
	ld de, wDexOrderWords
	add hl, de
	ld c, [hl]
	inc hl
	ld b, [hl]
	ld a, b
	or c
	jr z, .none
	ld a, b
	cp $ff
	jr nz, .valid
	ld a, c
	cp $fe
	jr nc, .none
.valid
	pop de
	and a
	ret
.none
	ld bc, 0
	pop de
	scf
	ret

; BC = full global index -> display/live boundary. No dynamic allocation.
Pokedex_SetSelectedIndex:
IF DEF(DYNAMIC_SPECIES)
	; Bind the word to a live handle first. The cursor word and the live
	; cell are published together; an unavailable word publishes cell 0, as
	; the static bridge does.
	push bc
	ld h, b
	ld l, c
	ld b, SPECIES_OWNER_DEX
	newfarcall DynAcquireWord
	jr nc, .bound
	xor a
.bound
	pop bc
	ld [wTempSpecies], a
	st_word wDexSelectedIndex, bc
	ld a, [wTempSpecies]
	ret
ELSE
	st_word wDexSelectedIndex, bc
	ld h, b
	ld l, c
	newfarcall GetStaticSpeciesID
	ld [wTempSpecies], a
	ret
ENDC

; Print a little-endian word at DE with the original three-digit interface.
; A word above 999 is explicit overflow (???), not a truncated number.
Pokedex_PrintWordNumber:
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	ld [wDexDisplayNumber], a
	ld b, a
	ld a, c
	ld [wDexDisplayNumber + 1], a
	ld a, c
	sub LOW(1000)
	ld a, b
	sbc HIGH(1000)
	jr nc, .overflow
	ld de, wDexDisplayNumber
	lb bc, PRINTNUM_LEADINGZEROS | 2, 3
	jmp PrintNum
.overflow
	ld a, "?"
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ret

; Append a unique global index in BC to the current-area results.
Pokedex_AppendSearchIndex::
	dex_list_call .Append
.Append
	ld a, b
	or c
	ret z
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	ret nc
.ordinary
	ld_word de, wDexSearchResultCount16
	ld a, e
	sub LOW(DEX_ORDER_CAPACITY)
	ld a, d
	sbc HIGH(DEX_ORDER_CAPACITY)
	ret nc
	ld hl, wDexOrderWords
.scan
	ld a, d
	or e
	jr z, .append
	ld a, [hli]
	cp c
	jr nz, .next
	ld a, [hli]
	cp b
	ret z
	jr .advance
.next
	inc hl
.advance
	dec de
	jr .scan
.append
	ld [hl], c
	inc hl
	ld [hl], b
	ld_word hl, wDexSearchResultCount16
	inc hl
	st_word wDexSearchResultCount16, hl
	ret
