; HL = absolute position -> bounded word scroll + screen-local byte cursor.
Pokedex_SetListingPosition:
	ld_word de, wDexListingEnd16
	ld a, d
	or e
	jr z, .empty
	dec de
	ld a, e
	sub l
	ld a, d
	sbc h
	jr nc, .bounded
	ld h, d
	ld l, e
	jr .bounded
.empty
	ld hl, 0
.bounded
	push hl
	ld_word hl, wDexListingEnd16
	ld a, [wDexListingHeight]
	ld c, a
	ld b, 0
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	jr nc, .max_scroll
	ld hl, 0
.max_scroll
	pop de
	ld a, e
	sub l
	ld a, d
	sbc h
	jr nc, .store
	ld h, d
	ld l, e
.store
	st_word wDexListingScrollOffset16, hl
	ld a, e
	sub l
	ld [wDexListingCursor], a
	ret

Pokedex_ListingHandleDPadInput:
	ldh a, [hJoyLast]
	bit D_UP_F, a
	jr nz, Pokedex_ListingMoveCursorUp
	bit D_DOWN_F, a
	jr nz, Pokedex_ListingMoveCursorDown
	bit D_LEFT_F, a
	jr nz, Pokedex_ListingMoveUpOnePage
	bit D_RIGHT_F, a
	jmp nz, Pokedex_ListingMoveDownOnePage
	and a
	ret

Pokedex_ListingMoveCursorUp:
	ld hl, wDexListingCursor
	ld a, [hl]
	and a
	jr z, .scroll
	dec [hl]
	scf
	ret
.scroll
	ld_word hl, wDexListingScrollOffset16
	ld a, h
	or l
	ret z
	dec hl
	st_word wDexListingScrollOffset16, hl
	scf
	ret

Pokedex_ListingMoveCursorDown:
	ld_word hl, wDexListingScrollOffset16
	ld a, [wDexListingCursor]
	inc a
	ld c, a
	ld b, 0
	add hl, bc
	ld_word de, wDexListingEnd16
	ld a, l
	sub e
	ld a, h
	sbc d
	jr nc, Pokedex_ListingPosStayedSame
	ld a, [wDexListingHeight]
	cp c
	jr z, .scroll
	jr c, .scroll
	ld a, c
	ld [wDexListingCursor], a
	scf
	ret
.scroll
	ld_word hl, wDexListingScrollOffset16
	inc hl
	st_word wDexListingScrollOffset16, hl
	scf
	ret

Pokedex_ListingMoveUpOnePage:
	ld_word hl, wDexListingScrollOffset16
	ld a, h
	or l
	ret z
	ld a, [wDexListingHeight]
	ld c, a
	ld b, 0
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	jr nc, .store
	ld hl, 0
.store
	st_word wDexListingScrollOffset16, hl
	scf
	ret

Pokedex_ListingMoveDownOnePage:
	ld_word hl, wDexListingEnd16
	ld a, [wDexListingHeight]
	ld c, a
	ld b, 0
	ld a, l
	sub c
	ld e, a
	ld a, h
	sbc b
	ld d, a
	jr c, Pokedex_ListingPosStayedSame
	ld_word hl, wDexListingScrollOffset16
	add hl, bc
	ld a, l
	sub e
	ld a, h
	sbc d
	jr c, .store
	ld h, d
	ld l, e
.store
	st_word wDexListingScrollOffset16, hl
Pokedex_ListingPosChanged:
	scf
	ret
Pokedex_ListingPosStayedSame:
	and a
	ret
