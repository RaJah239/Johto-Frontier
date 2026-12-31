PrintMoveDescription::
	push hl
	ld a, [wCurSpecies]
	ld de, MoveDescriptions
	ld bc, 2
	call GetMoveTableEntry
	ld a, [hli]
	ld e, a
	ld d, [hl]
	pop hl
	jmp _PlaceString

INCLUDE "data/moves/descriptions.asm"
