SpeciesCheckMembership:
	ld a, h
	cp 2
	jr c, .lookup
	jmp nz, IndexFailure
	ld a, l
	and a
	jmp nz, IndexFailure
.lookup
	push hl
	ld b, h
	ld c, l
	call GetSpeciesBaseDataPointer
	jr c, .bad
	and a
	jr z, .bad
	cp $80
	jr nc, .bad
	ld a, h
	cp $40
	jr c, .bad
	ld de, BASE_DATA_ROM_SIZE - 1
	add hl, de
	bit 7, h
	jr nz, .bad
	pop hl
	and a
	ret
.bad
	pop hl
	jmp IndexFailure

