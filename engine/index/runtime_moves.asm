; Development build only (DYNAMIC_MOVES). Mainline allocation adapter for move
; handles. Same newfarcall ABI, mainline gate and rooting rules as the species
; adapters. HL = stable move word. Success: A = live handle (1..MOVE_TABLE_ENTRIES).
; Failure: carry, A = 0, HL = 0. The word must be installed. A full table is
; collected once by the allocator against the MoveIndexRoots, so the caller must
; have rooted every live move handle it holds before this call and must root the
; result before the next allocating call.
; The unmasked entry for reset and exclusive contexts (rIE == 0), also used by
; the development tests.
	index_api AcquireMoveHandle, _AcquireMoveHandle, 0
	index_api MainlineAcquireMove, _AcquireMoveHandle, 0, SpeciesMainlineMode

_AcquireMoveHandle:
	push hl
	call _ResolveMoveWord
	pop hl
	jmp c, IndexFailure
	jmp _CheckedGetMoveIDFromIndex

; Guarantee A free handles before an atomic restore. One collection against
; MoveIndexRoots at most; carry when still short. The restore then acquires
; with no further collection possible, so a failure never leaves a partial set.
	index_api MainlineReserveMoves, _ReserveMoves, 0, SpeciesMainlineMode
	index_api ReserveMoveHandles, _ReserveMoves, 0

_ReserveMoves:
	ld c, a
	call .short
	ret nc
	push bc
	call _MoveTableGarbageCollection
	pop bc
.short
	ld a, MOVE_TABLE_ENTRIES
	ld hl, wMoveIndexTableUsedSlots
	sub [hl]
	cp c ; carry when fewer than C are free
	ret
