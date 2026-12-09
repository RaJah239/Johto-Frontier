; Dormant API. There are deliberately no gameplay callers.
; Call through newfarcall (ordinary farcall destroys A and HL inputs).
; Preconditions: mainline only. Except for the explicitly gated Mainline*
; species entries in runtime_species.asm, rIE == 0 for the entire call.
; IME is not readable on the CPU. These routines never execute di/ei or
; modify rIE. No ISR may call either API. The mode gate cannot detect IME.
;
; All public calls preserve BC, DE, rSVBK, rIE and stack balance.
; newfarcall additionally restores the caller's ROM bank.
; Success: carry clear. Failure: carry set, A = 0, HL = 0.
; AF and HL otherwise clobbered except documented outputs.
; Get*IndexFromID: A = handle, HL = index (zero is a valid empty value).
; Get*IDFromIndex: HL = index, A = handle.
; Lock*ID: A = handle (zero unlocks), L = lock position, A preserved.
; GetLocked*ID: L = lock position, A = handle.
; InitIndexTables: explicitly resets both namespaces. Never called on boot.
; *TableGarbageCollection: scans the conservative root descriptors below.

INCLUDE "engine/index/table_macros.asm"

MACRO index_api
\1::
	push bc
	push de
	ld b, a
	if _NARG == 4
		call \4
	else
		ldh a, [rIE]
		and a
	endc
	jr nz, .reject_without_bank
	ldh a, [rSVBK]
	push af
	ld a, 3
	ldh [rSVBK], a
	ld a, [wIndexActiveTables]
	cp INDEX_TABLES_READY
	if \3 ; initialization may replace an uninitialized block
		jr nz, .enter
	else
		jr nz, .reject
	endc
	ld a, [wIndexCollectionGuard]
	and a
	jr nz, .reject
.enter
	ld a, 1
	ld [wIndexCollectionGuard], a
	ld a, b
	call \2
	; Save result flags across bank restoration without extra WRAM.
	push af
	xor a
	ld [wIndexCollectionGuard], a
	pop bc
	pop af
	ldh [rSVBK], a
	push bc
	pop af
	pop de
	pop bc
	ret
.reject
	pop af
	ldh [rSVBK], a
.reject_without_bank
	pop de
	pop bc
	ld hl, 0
	xor a
	scf
	ret
ENDM

; Shared rejection path, with no table mutation.
MACRO index_failure
IndexFailure:
	ld hl, 0
	xor a
	scf
	ret
ENDM

; Shared failure is reached using jmp below when wrappers grow beyond jr.
	index_api InitIndexTables, _InitIndexTables, 1
	index_failure

_InitIndexTables:
	; Keep the acquired guard set until the wrapper releases it.
	xor a
	ld hl, wIndexInfrastructure
	ld bc, wIndexCollectionGuard - wIndexInfrastructure
	call ByteFill
	ld a, INDEX_TABLES_READY
	ld [wIndexActiveTables], a
	xor a
	ret

MACRO index_domain
	index_api Get\1IndexFromID, _CheckedGet\1IndexFromID, 0
	index_api Get\1IDFromIndex, _CheckedGet\1IDFromIndex, 0
	index_api Lock\1ID, _CheckedLock\1ID, 0
	index_api GetLocked\1ID, _GetLocked\1ID, 0
	index_api \1TableGarbageCollection, _\1TableGarbageCollection, 0

_CheckedGet\1IndexFromID:
	ld b, a
	call _Get\1IndexFromID
	ld a, h
	or l
	jr nz, .ok
	ld a, b
	and a
	jmp nz, IndexFailure
.ok
	and a
	ret

_Get\1IndexFromID:
	___conversion_table_load w\1IndexTable, \2_TABLE

_CheckedGet\1IDFromIndex:
	call _Get\1IDFromIndex
	jmp c, IndexFailure
	and a
	ret

_Get\1IDFromIndex:
	___conversion_table_store w\1IndexTable, \2_TABLE
	; The allocation macro calls the immediately following collector.
_\1TableGarbageCollection:
	push de
	___conversion_bitmap_initialize w\1IndexTable, \2_TABLE, .mark
	ld hl, \1IndexRoots
	if !STRCMP("\1", "Pokemon")
		; Guard 1 selects the raw test API. Scoped calls install owner + 1
		; only after entering the same non-reentrant critical section.
		ld a, [wIndexCollectionGuard]
		dec a
		jr z, .descriptor
		dec a
		add a
		ld e, a
		ld d, 0
		ld hl, SpeciesOwnerPointers
		add hl, de
		ld a, [hli]
		ld h, [hl]
		ld l, a
	endc
.descriptor
	ld a, [hli]
	cp $ff
	jr z, .sweep
	if !STRCMP("\1", "Pokemon")
		cp $fe
		jr nz, .bank
		ld hl, SpeciesCommonRoots
		jr .descriptor
	.bank
	endc
	ldh [rSVBK], a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	push hl
.root
	push bc
	push de
	ld a, [de]
	call .mark
	pop de
	pop bc
	ld h, d
	ld l, e
	push bc
	ld b, 0
	add hl, bc
	pop bc
	ld d, h
	ld e, l
	dec b
	jr nz, .root
	pop hl
	jr .descriptor
.sweep
	ld a, 3
	ldh [rSVBK], a
	___conversion_bitmap_free_unused w\1IndexTable, \2_TABLE
	pop de
	and a
	ret
.mark
	; Roots may be in any WRAM bank. Restore their bank after marking.
	push de
	ld e, a
	ldh a, [rSVBK]
	push af
	ld a, 3
	ldh [rSVBK], a
	ld a, e
	call .set_bit
	pop af
	ldh [rSVBK], a
	pop de
	ret
.set_bit
	___conversion_bitmap_set \2_TABLE

_CheckedLock\1ID:
	ld b, a
	ld a, l
	cp \2_TABLE_LOCKED_ENTRIES
	jmp nc, IndexFailure
	push hl
	ld a, b
	and a
	jr z, .valid
	cp \2_TABLE_ENTRIES + 1
	jr nc, .bad
	call _Get\1IndexFromID
	ld a, h
	or l
	jr z, .bad
.valid
	pop hl
	ld h, b
	___conversion_table_lock_ID w\1IndexTable, \2_TABLE
.bad
	pop hl
	jmp IndexFailure

_GetLocked\1ID:
	ld a, l
	cp \2_TABLE_LOCKED_ENTRIES
	jmp nc, IndexFailure
	add LOW(w\1IndexTableLockedEntries)
	ld l, a
	ld h, HIGH(w\1IndexTableLockedEntries)
	ld a, [hl]
	cp \2_TABLE_ENTRIES + 1
	jmp nc, IndexFailure
	ld b, a
	call _CheckedGet\1IndexFromID
	ret c
	ld a, b
	and a
	ret
ENDM

	index_domain Pokemon, MON
	index_domain Move, MOVE

; bank, address, count, stride. Bank 0 addresses must be fixed WRAM.
; No SRAM roots: persistent IDs need a separate serialization design.
MACRO index_roots
	assert \2 > 0 && \2 <= $ff
	assert \3 > 0 && \3 <= $ff
	assert BANK(\1) <= 7
	db BANK(\1)
	if _NARG == 4
		dw \1 + \4
	else
		dw \1
	endc
	db \2, \3
ENDM

INCLUDE "engine/index/roots.asm"
INCLUDE "engine/index/runtime_species.asm"
IF DEF(DYNAMIC_MOVES)
INCLUDE "engine/index/runtime_moves.asm"
ENDC
