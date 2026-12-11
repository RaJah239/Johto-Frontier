; Development build only (DYNAMIC_MOVES). A live move byte is a runtime handle
; (1..MOVE_TABLE_ENTRIES) or 0 for no move. These adapters resolve it to its
; stable word without allocating and then use the M5a word readers. Resolution
; masks IE for the table read only and leaves IF and IME untouched. A word is
; never truncated and an unbound handle never substitutes another move.
; Failure is carry; outputs are zero.

; A = live move byte -> BC = word. Preserves A, DE, HL. Carry and BC = 0 for 0,
; an out-of-range handle or an unbound or freed slot.
MoveLiveWord::
	and a
	jr z, .fail_plain
	cp MOVE_TABLE_ENTRIES + 1
	jr nc, .fail_plain
	push de
	push hl
	ld e, a
	ldh a, [rIE]
	ld d, a
	xor a
	ldh [rIE], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wIndexActiveTables)
	ldh [rSVBK], a
	assert wIndexCollectionGuard == wIndexActiveTables + 1
	ld hl, wIndexActiveTables
	ld a, [hli]
	cp INDEX_TABLES_READY
	jr nz, .fail
	ld a, [hl]
	and a
	jr nz, .fail
	ld l, e
	ld h, 0
	add hl, hl
	ld bc, wMoveIndexTableEntries - 2
	add hl, bc
	ld a, [hli]
	ld c, a
	ld b, [hl]
	or b
	jr z, .fail
	pop af
	ldh [rSVBK], a
	ld a, d
	ldh [rIE], a
	ld a, e
	pop hl
	pop de
	and a
	ret

.fail
	pop af
	ldh [rSVBK], a
	ld a, d
	ldh [rIE], a
	ld a, e
	pop hl
	pop de
.fail_plain
	ld bc, 0
	scf
	ret

; cp_move backend. In: A = live move byte, L = static constant. Out: flags of
; cp (word vs constant; an unresolved handle is neither). A/BC/DE preserved.
DynCpMove::
	push bc
	push de
	push af
	ld d, l
	call MoveLiveWord
	ld e, 0
	jr c, .store
	ld a, b
	and a
	jr nz, .store
	ld a, c
	cp d
	push af
	pop de
.store
	ld hl, sp + 0
	ld [hl], e
	pop af
	pop de
	pop bc
	ret

; A = live move byte -> A = static ID (1..NUM_ATTACKS), nc. An extended, absent or
; unresolved move gives carry and A = 0. Preserves BC, DE, HL.
DynLiveMoveToStatic::
	push bc
	call MoveLiveWord
	jr c, .none
	ld a, b
	and a
	jr nz, .none
	ld a, c
	and a
	jr z, .none
	cp NUM_ATTACKS + 1
	jr nc, .none
	pop bc
	and a
	ret
.none
	xor a
	pop bc
	scf
	ret

; A = live move byte, C = MOVE_* offset -> A = field byte. Carry and A = 0 on an
; unresolved move. Preserves BC, DE, HL.
DynGetMoveField::
	push bc
	push de
	push hl
	push bc
	call MoveLiveWord
	pop de ; E = field offset (original C)
	jr c, .fail
	ld a, e
	cp MOVE_LENGTH
	jr nc, .fail
	ld a, b
	and a
	jr nz, .extended
	ld a, c
	dec a
	cp NUM_ATTACKS
	jr nc, .extended
	; Ordinary move fast path: HL = Moves + (id - 1) * 7 + field_offset
	assert MOVE_LENGTH == 7
	assert NUM_ATTACKS <= 255
	ld c, a ; C = index (0..NUM_ATTACKS - 1)
	ld l, a
	ld h, 0
	add hl, hl ; * 2
	add hl, hl ; * 4
	add hl, hl ; * 8
	ld a, l
	sub c ; * 7
	ld l, a
	jr nc, .no_borrow
	dec h
.no_borrow
	ld d, 0
	add hl, de ; + field offset
	ld bc, Moves
	add hl, bc
	ld a, BANK(Moves)
	call GetFarByte
	and a
	jr .done
.extended
	ld h, b
	ld l, c
	ld c, e
	call GetMoveWordField
	jr nc, .done
.fail
	xor a
	scf
.done
	pop hl
	pop de
	pop bc
	ret

; A = live move byte, DE = destination. Copies MOVE_LENGTH record bytes; an
; unresolved move zero-fills them and sets carry. Preserves BC, DE, HL.
DynGetMoveData::
	push bc
	push de
	push hl
	call MoveLiveWord
	jr c, .zero
	ld a, b
	and a
	jr nz, .extended
	ld a, c
	dec a
	cp NUM_ATTACKS
	jr nc, .extended
	; Ordinary move fast path: HL = Moves + (id - 1) * 7
	assert MOVE_LENGTH == 7
	assert NUM_ATTACKS <= 255
	ld c, a ; C = index (0..NUM_ATTACKS - 1)
	ld l, a
	ld h, 0
	add hl, hl ; * 2
	add hl, hl ; * 4
	add hl, hl ; * 8
	ld a, l
	sub c ; * 7
	ld l, a
	jr nc, .no_borrow
	dec h
.no_borrow
	ld bc, Moves
	add hl, bc
	ld bc, MOVE_LENGTH
	ld a, BANK(Moves)
	call FarCopyBytes
	and a
	jr .done
.extended
	ld h, b
	ld l, c
	call GetMoveWordData
	jr nc, .done
.zero
	ld b, MOVE_LENGTH
	xor a
.fill
	ld [de], a
	inc de
	dec b
	jr nz, .fill
	scf
.done
	pop hl
	pop de
	pop bc
	ret

; GetMoveName backend: wNamedObjectIndex = live move byte. Name in
; wStringBuffer1, DE = wStringBuffer1. An unresolved move gives "?????".
DynGetMoveName::
	ld a, [wNamedObjectIndex]
	call MoveLiveWord
	ld h, b
	ld l, c
	jr c, .unknown
	call GetMoveWordName
	push af
	ld a, [wNamedObjectIndex]
	ld [wCurSpecies], a
	pop af
	ret nc
.unknown
	ld a, [wNamedObjectIndex]
	ld [wCurSpecies], a
	ld hl, .text
	ld de, wStringBuffer1
	ld bc, .text_end - .text
	call CopyBytes
	ld de, wStringBuffer1
	scf
	ret

.text
	db "?????@"
.text_end

; A = live move byte -> DE = description, B = bank. Unresolved: the first
; description string and carry.
DynGetMoveDescription::
	call MoveLiveWord
	ld h, b
	ld l, c
	jr nc, .ok
	ld hl, 1
.ok
	call GetMoveWordDescription
	ret

; A = live move byte -> wFXAnimID = its stable word. ResolveBattleAnimIndex then
; picks the script: a static move animates as itself, a fixture move through its
; record's animation byte, anything else BattleAnim_Dummy. An unresolved move
; stores 0 (the dummy). Preserves A, BC, DE, HL.
DynSetFXAnimMove::
	push bc
	call MoveLiveWord
	ld a, c
	ld [wFXAnimID], a
	ld a, b
	ld [wFXAnimID + 1], a
	pop bc
	ret

; A = static move ID -> A = live handle (allocating). 0 stays 0 without carry.
; An ID above NUM_ATTACKS fails. Preserves BC, DE, HL. Rooting rules as
; MainlineAcquireMove.
DynStaticMoveToLive::
	and a
	ret z
	push bc
	push de
	push hl
	ld l, a
	ld h, 0
	cp NUM_ATTACKS + 1
	jr nc, .fail
	call MainlineAcquireMove
	jr nc, .done
.fail
	xor a
	scf
.done
	pop hl
	pop de
	pop bc
	ret

; A = static move ID (1..NUM_ATTACKS), C = MOVE_* offset -> A = field byte. For
; values that come from static tables and menus and are not handles. 0 or an ID
; above NUM_ATTACKS (including the fixture words 254 and 255) gives carry and
; A = 0. Preserves BC, DE, HL.
DynStaticMoveField::
	and a
	jr z, .fail_plain
	cp NUM_ATTACKS + 1
	jr nc, .fail_plain
	push bc
	push de
	push hl
	ld l, a
	ld h, 0
	call GetMoveWordField
	pop hl
	pop de
	pop bc
	ret
.fail_plain
	xor a
	scf
	ret

; A = static move ID -> DE = description, B = bank. 0 or an ID above NUM_ATTACKS
; gets the first description. Clobbers A, BC, DE, HL.
DynGetStaticMoveDescription::
	ld l, a
	ld h, 0
	and a
	jr z, .first
	cp NUM_ATTACKS + 1
	jr c, .go
.first
	ld l, 1
.go
	jmp GetMoveWordDescription

; A = static move ID (1..NUM_ATTACKS), DE = destination. Copies MOVE_LENGTH
; record bytes without allocating; an ID outside the range zero-fills and sets
; carry. Preserves BC, DE, HL.
DynGetStaticMoveData::
	push bc
	push de
	push hl
	and a
	jr z, .zero
	cp NUM_ATTACKS + 1
	jr nc, .zero
	ld l, a
	ld h, 0
	call GetMoveWordData
	jr nc, .done
.zero
	ld b, MOVE_LENGTH
	xor a
.fill
	ld [de], a
	inc de
	dec b
	jr nz, .fill
	scf
.done
	pop hl
	pop de
	pop bc
	ret

; A = live move byte, HL = a stable word value. Z when the live move resolves and its
; word equals HL; NZ otherwise (an empty or unresolved slot never matches). Preserves
; BC, DE, HL.
DynLiveEqValue::
	push bc
	push de
	push hl
	call MoveLiveWord
	jr c, .different
	ld a, b
	cp h
	jr nz, .different
	ld a, c
	cp l
	jr .done
.different
	or 1
.done
	pop hl
	pop de
	pop bc
	ret

; A = live move byte, HL -> a stable word in RAM or ROM0 (low, high; never banked ROM: use live_eq_word). Z when the live
; move resolves and its word equals it; NZ otherwise (an empty or unresolved slot
; never matches). Preserves BC, DE, HL.
DynLiveEqWord::
	push bc
	push de
	push hl
	ld e, [hl]
	inc hl
	ld d, [hl]
	call MoveLiveWord
	jr c, .ne
	ld a, c
	cp e
	jr nz, .done
	ld a, b
	cp d
	jr .done
.ne
	ld a, 1
	and a
.done
	pop hl
	pop de
	pop bc
	ret

; Storage-context acquisition (the PC and save adapters run in any interrupt
; state, as the species ones do): IE is masked for the table call only. The
; reserve guarantees A free handles with at most one collection; the acquire
; takes HL = installed word -> A = handle. Carry on failure. Preserve BC, DE.
DynReserveMoves::
	push de
	ld e, a
	ldh a, [rIE]
	ld d, a
	xor a
	ldh [rIE], a
	ld a, e
	newfarcall ReserveMoveHandles
	jr DynMaskedMoveReturn

DynAcquireMoveWord::
	push de
	ldh a, [rIE]
	ld d, a
	xor a
	ldh [rIE], a
	newfarcall AcquireMoveHandle
DynMaskedMoveReturn:
	push af
	ld a, d
	ldh [rIE], a
	pop af
	pop de
	ret

; Link boundary. The wire keeps the static-compatible one-byte move identities.
; DE = party struct, B = 0 outgoing (live handle -> static ID, in place in the
; send buffer) or nonzero incoming (static ID -> live handle, acquired here).
; Carry when a move has no static identity (a word above NUM_ATTACKS) or no
; handle could be acquired; the caller abandons the link before anything is
; published. Handles are never transmitted.
DynLinkMoves::
	ld hl, MON_MOVES
	add hl, de
	ld d, b
	ld c, NUM_MOVES
.loop
	ld a, [hl]
	and a
	jr z, .next
	push hl
	push bc
	ld a, d
	and a
	ld a, [hl]
	jr nz, .incoming
	newfarcall MoveLiveWord
	jr c, .bad
	ld a, b
	and a
	jr nz, .bad
	ld a, c
	cp NUM_ATTACKS + 1
	jr nc, .bad
	jr .store
.incoming
	cp NUM_ATTACKS + 1
	jr nc, .bad
	ld h, 0
	ld l, a
	newfarcall DynAcquireMoveWord
	jr c, .bad
.store
	pop bc
	pop hl
	ld [hl], a
.next
	inc hl
	dec c
	jr nz, .loop
	and a
	ret
.bad
	pop bc
	pop hl
	scf
	ret
