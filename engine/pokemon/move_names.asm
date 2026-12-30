_GetMoveNameByIndex::
; Copy the name of move [wCurSpecies] to wStringBuffer1, finding it by its
; 16-bit index. ID 0 and reserved IDs ($ff00 + ID) keep the 8-bit lookup.
	assert BANK(MoveNames) == BANK(@)
	ld a, [wCurSpecies]
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	ld hl, MoveNames
	inc b
	jr z, .old_lookup
	dec b
	ld a, b
	or c
	jr z, .old_lookup
	dec bc
	; from the nearest name before it in MoveNameSkips
	assert MOVE_NAME_SKIP_STRIDE == 64
	assert BANK(MoveNameSkips) == BANK(@)
	ld a, c
	and MOVE_NAME_SKIP_STRIDE - 1
	push af
	ld a, c
	rla
	rl b
	rla
	rl b ; b = bc / 64
	ld l, b
	ld h, 0
	add hl, hl
	ld bc, MoveNameSkips
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	call GetNthString
	jr .copy

.old_lookup
	ld a, c
	dec a
	call GetNthString
.copy
	ld de, wStringBuffer1
	ld bc, ITEM_NAME_LENGTH
	jmp _CopyBytes

