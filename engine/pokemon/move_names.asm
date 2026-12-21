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
	call GetNthString16
	jr .copy

.old_lookup
	ld a, c
	dec a
	call GetNthString
.copy
	ld de, wStringBuffer1
	ld bc, ITEM_NAME_LENGTH
	jmp CopyBytes

GetNthString16:
; Like GetNthString, but with a 16-bit count in bc (strings in this bank).
	inc b
	jr .handle_loop

.loop
	xor a
	call GetNthString.loop
.handle_loop
	dec b
	jr nz, .loop
	ld a, c
	jmp GetNthString
