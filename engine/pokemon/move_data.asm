; Read one byte of a move's data (Moves) by the move's 16-bit index.
; in: a = move ID; out: a = the byte; preserves bc, de, hl
; From other banks, call with newfarcall (it passes a in and out).

MoveData_GetEffect::
	push bc
	ld c, MOVE_EFFECT
	jr MoveData_GetField

MoveData_GetPower::
	push bc
	ld c, MOVE_POWER
	jr MoveData_GetField

MoveData_GetType::
	push bc
	ld c, MOVE_TYPE
	jr MoveData_GetField

MoveData_GetAccuracy::
	push bc
	ld c, MOVE_ACC
	jr MoveData_GetField

MoveData_GetPP::
	push bc
	ld c, MOVE_PP
	jr MoveData_GetField

MoveData_GetChance::
	push bc
	ld c, MOVE_CHANCE
	; fallthrough

MoveData_GetField:
; c = field offset; the caller's bc is on the stack
	assert BANK(Moves) == BANK(@)
	push de
	push hl
	ld de, Moves
	push bc
	ld bc, MOVE_LENGTH
	call GetMoveTableEntry
	pop bc
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop hl
	pop de
	pop bc
	ret
