IsInByteArray::
	ld de, 1
; fallthrough

IsInArray::
; Find value a for every de bytes in array hl.
; Return index in b and carry if found.

	ld b, 0
	ld c, a
.loop
	ld a, [hl]
	cp -1
	jr z, .NotInArray
	cp c
	jr z, .InArray
	inc b
	add hl, de
	jr .loop

.NotInArray:
	and a
	ret

.InArray:
	scf
	ret

IsSpeciesInList:: ; (the Phase 2 name)
IsInSpeciesList::
; Carry if species ID a's 16-bit index is in the -1-terminated dw list hl.
; Preserves a, bc, de, hl. While the AI decides (wAbilityCacheOn), a list that
; starts with an AFLAG_* marker is answered from wAbilityFlags instead
; (engine/battle/ai/ability_flags.asm).
	push hl
	push de
	push bc
	push af
	ld c, a
	ld a, [wAbilityCacheOn]
	and a
	jr z, .search
	inc hl
	ld a, [hld]
	sub AFLAG_MARKER
	cp AFLAG_PAGES
	jr nc, .search ; (not marked)
	add HIGH(wAbilityFlags)
	ld b, a ; bc = the species' byte on the list's page
	ld e, [hl] ; its bit, shifted down one
	ldh a, [rSVBK]
	ld h, a
	ld a, BANK(wAbilityFlags)
	ldh [rSVBK], a
	ld a, [bc]
	ld d, a
	ld a, h
	ldh [rSVBK], a
	ld a, d
	rra ; carry: worked out
	jr nc, .miss
	and e
	add $ff ; carry if its bit is set
	jr _IsInIndexList.done
.miss
	; work out all its flags (c) for this decision; this once, search the list
	newfarcall WorkOutAbilityFlags
.search
	ld a, c
	call GetPokemonIndexFromID
	jr _IsInIndexList

IsInMoveList::
; Carry if move ID a's 16-bit index is in the -1-terminated dw list hl.
; Preserves a, bc, de, hl.
	push hl
	push de
	push bc
	push af
	call GetMoveIndexFromID
_IsInIndexList:
	ld b, h
	ld c, l
	ld hl, sp + 6
	ld a, [hli]
	ld h, [hl]
	ld l, a
.loop
	ld a, [hli]
	cp c
	ld a, [hli]
	jr z, .low_matches
.next
	inc a
	jr nz, .loop
	and a ; the end of the list
	jr .done
.low_matches
	cp b
	jr nz, .next
	cp -1 ; carry, unless that was the end of the list
.done
	pop bc
	ld a, b
	jmp PopBCDEHL

IsInFarSpeciesList::
; IsInSpeciesList for a list in bank d. Preserves a, bc, de, hl.
	push bc
	ld b, a
	ldh a, [hROMBank]
	ld c, a
	ld a, d
	rst Bankswitch
	ld a, b
	call IsInSpeciesList
	ld a, c
	rst Bankswitch ; (keeps the flags)
	ld a, b
	pop bc
	ret

CompareMoveIndex::
; z if move ID a's 16-bit index is hl (see the cpmove macro).
; Preserves a, bc, de, hl.
	push de
	push af
	ld d, h
	ld e, l
	call GetMoveIndexFromID
	ld a, l
	cp e
	jr nz, .done
	ld a, h
	cp d
.done
	ld h, d
	ld l, e
	pop de ; d = a
	ld a, d
	pop de
	ret

IsAegislash::
; z if species ID a is Aegislash (stance change; the AI's 1-on-1 plays it
; out too). Clobbers a, hl; preserves bc, de.
	call GetPokemonIndexFromID
	cphl16 AEGISLASH
	ret

IsInWordArray::
; IsInArray for words: carry if bc is in the -1-terminated array hl, with an
; entry every de bytes. Clobbers a, hl.
	ld a, [hli]
	and [hl]
	inc a
	ret z
	ld a, [hld]
	cp b
	jr nz, .next
	ld a, [hl]
	cp c
	jr nz, .next
	scf
	ret
.next
	add hl, de
	jr IsInWordArray

SkipNames::
; Skip a names.
	ld bc, NAME_LENGTH
	; fallthrough

AddNTimes::
; Add bc * a to hl. Preserves bc and de; a = 0 afterwards.
	cp 16
	jr nc, .shift_add
	and a
	ret z
.loop
	add hl, bc
	dec a
	jr nz, .loop
	ret

.shift_add
; Large a (move, item and species tables): one step per bit of a, not per
; unit (at most 8 steps instead of up to 255).
	push bc
.bit
	srl a
	jr nc, .no_add
	add hl, bc ; (keeps the zero flag from srl)
.no_add
	jr z, .done
	sla c
	rl b
	jr .bit
.done
	pop bc
	ret

FarFindCurSpeciesInSlots::
; Is [wCurSpecies] among the c wildmon (level, 16-bit species) slots whose
; first species index is at a:hl? a = 0 (z) if found, 1 (nz) if not. Switches
; banks once for the whole scan; compares indexes. Keeps de.
	ld b, a
	ldh a, [hROMBank]
	push af
	ld a, b
	rst Bankswitch
	push de
	push hl
	ld a, [wCurSpecies]
	call GetPokemonIndexFromID
	ld d, h
	ld e, l
	pop hl
	ld b, 1
.loop
	ld a, [hli]
	cp e
	ld a, [hli]
	jr nz, .next
	cp d
	jr z, .found
.next
	inc hl ; skip the next slot's level
	dec c
	jr nz, .loop
	jr .done
.found
	dec b
.done
	pop de
	pop af
	rst Bankswitch
	ld a, b
	and a
	ret

FarSumCurSpeciesChances::
; a:hl = (chance, 16-bit species, level) entries ending in -1 (TreeMons sets):
; b = the sum of the chances of the entries with [wCurSpecies]; hl = just past
; the -1. One bank switch for the whole list; compares indexes. Keeps de.
	push de
	ld b, a
	ldh a, [hROMBank]
	push af
	ld a, b
	rst Bankswitch
	push hl
	ld a, [wCurSpecies]
	call GetPokemonIndexFromID
	ld c, l
	ld e, h
	pop hl
	ld b, 0
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	ld d, a ; chance
	ld a, [hli]
	cp c
	ld a, [hli]
	inc hl ; skip level
	jr nz, .loop
	cp e
	jr nz, .loop
	ld a, b
	add d
	ld b, a
	jr .loop
.done
	pop af
	rst Bankswitch
	pop de
	ret

IsInFarByteList::
; Carry if a is in the $ff-terminated byte list at d:hl. Switches banks once
; instead of once per byte. Returns e = a = the value (z, carry) on a match,
; a = $ff (nz, no carry) otherwise; hl is past the byte that ended the
; search. Preserves bc and d.
	ld e, a
	ldh a, [hROMBank]
	push af
	ld a, d
	rst Bankswitch
.loop
	ld a, [hli]
	cp $ff
	jr z, .no
	cp e
	jr nz, .loop
	pop af
	rst Bankswitch
	ld a, e
	cp e ; z
	scf
	ret

.no
	pop af
	rst Bankswitch
	ld a, $ff
	and a ; nz, no carry
	ret
