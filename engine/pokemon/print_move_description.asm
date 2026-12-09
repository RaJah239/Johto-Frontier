PrintMoveDescription:
; wCurSpecies = a live move byte (a static ID except in the DYNAMIC_MOVES build).
IF DEF(DYNAMIC_MOVES)
	push hl
	ld a, [wCurSpecies]
	newfarcall DynGetMoveDescription
	pop hl
	ld a, b
	jmp PlaceFarString

PrintStaticMoveDescription:
; wCurSpecies = a static move ID from a table or menu.
	push hl
	ld a, [wCurSpecies]
	newfarcall DynGetStaticMoveDescription
	pop hl
	ld a, b
	jmp PlaceFarString
ELSE
	push hl
	ld hl, MoveDescriptions
	ld a, [wCurSpecies]
	dec a
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld e, a
	ld d, [hl]
	pop hl
	jmp PlaceString
ENDC

INCLUDE "data/moves/descriptions.asm"
