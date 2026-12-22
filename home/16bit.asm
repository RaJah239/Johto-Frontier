; 16-bit species/move index <-> 8-bit ID conversion (pokecrystal16 / CrystalShireEngine).
; Constants: constants/16_bit_translation_constants.asm. Table code: engine/16/table_functions.asm.

INCLUDE "engine/16/macros.asm"

if ID16_IDENTITY
	; identity IDs are the indexes' low bytes, so indexes must stay below the reserved IDs
	assert NUM_POKEMON < MON_TABLE_MINIMUM_RESERVED_INDEX, "species IDs overlap reserved IDs"
	assert NUM_ATTACKS < MOVE_TABLE_MINIMUM_RESERVED_INDEX, "move IDs overlap reserved IDs"
endc
	assert EGG == MON_TABLE_MINIMUM_RESERVED_INDEX, "EGG must be the first reserved species ID"
	; table IDs run 1 to _ENTRIES, so none can be EGG or the -1 list end
	assert MON_TABLE_ENTRIES < MON_TABLE_MINIMUM_RESERVED_INDEX, "species table IDs reach EGG"
	assert MOVE_TABLE_ENTRIES < MOVE_TABLE_MINIMUM_RESERVED_INDEX, "move table IDs reach -1"
	; stored and linked indexes never reach the reserved $ffxx range
	assert MAX_STORED_SPECIES_INDEX < $ff00 && MAX_STORED_MOVE_INDEX < $ff00

MACRO ___conversion_table_homecall
	; macro arguments: homecall type, function label
	; all functions clobber af and hl (except for outputs) and preserve bc and de
	; homecall types:
	; - read: index to ID conversion (in: a = 8-bit ID; out: hl = 16-bit index)
	; - write: ID to index conversion (in: hl = 16-bit index; out: a = 8-bit ID)
	; - lock: ID locking (in: a = ID (or zero to unlock), l = position; out: a = preserved)
	if strcmp("\1", "read") && strcmp("\1", "write") && strcmp("\1", "lock")
		fail "16-bit homecall: invalid call type"
	endc

	if (strcmp("\1", "write") != 0)
		ld h, a
	endc
	ldh a, [hROMBank]
	push af
	ld a, BANK(\2)
	rst Bankswitch
	if (strcmp("\1", "read") == 0)
		ld a, h
	endc
	call \2
	if (strcmp("\1", "read") != 0)
		ld l, a
	endc
	pop af
	rst Bankswitch
	if (strcmp("\1", "read") != 0)
		ld a, l
	endc
	ret
ENDM

MACRO ___conversion_table_homecall_readlocked
	; macro argument: table name
	; in: a = position
	; out: a = 8-bit index; everything else preserved
	push hl
	add LOW(\1LockedEntries)
	ld l, a
	ldh a, [rSVBK]
	ld h, a
	ld a, BANK(\1LockedEntries)
	ldh [rSVBK], a
	ld a, h
	ld h, HIGH(\1LockedEntries)
	ld l, [hl]
	ldh [rSVBK], a
	ld a, l
	pop hl
	ret
ENDM

if ID16_IDENTITY
; Identity mode: an ID is the low byte of its index. IDs at or above the
; reserved minimum convert to $ff00 + ID, the same as with the tables.

; in: a = 8-bit ID
; out: hl = 16-bit index; a clobbered
GetPokemonIndexFromID::
	ld l, a
	ld h, 0
	cp MON_TABLE_MINIMUM_RESERVED_INDEX
	ret c
	dec h
	ret

; in: hl = 16-bit index
; out: a = 8-bit ID, hl clobbered
GetPokemonIDFromIndex::
GetMoveIDFromIndex::
	ld a, l
	ret

; in: a = 8-bit ID
; out: hl = 16-bit index; a clobbered
GetMoveIndexFromID::
	ld l, a
	ld h, 0
	cp MOVE_TABLE_MINIMUM_RESERVED_INDEX
	ret c
	dec h
	ret

else

; in: a = 8-bit ID
; out: hl = 16-bit index; a clobbered
; (in Home, with no bank switch: the Bill's PC icons and the battle AI call it often)
GetPokemonIndexFromID::
	___conversion_table_load wPokemonIndexTable, MON_TABLE

; in: hl = 16-bit index
; out: a = 8-bit ID, hl clobbered
GetPokemonIDFromIndex::
	___conversion_table_homecall write, _GetPokemonIDFromIndex

; in: a = 8-bit ID
; out: hl = 16-bit index; a clobbered
GetMoveIndexFromID::
	___conversion_table_load wMoveIndexTable, MOVE_TABLE

; in: hl = 16-bit index
; out: a = 8-bit ID, hl clobbered
GetMoveIDFromIndex::
	___conversion_table_homecall write, _GetMoveIDFromIndex

endc

; Locks (_LockPokemonID, wPokemonIndexTableLockedEntries) have no home stubs:
; none is used yet, and ROM0 is full. Call _LockPokemonID with newfarcall.

; in: a = 8-bit species ID, de = table of entries for indexes 1 and up, bc = entry size
; out: hl = the species' entry; preserves bc, de
GetSpeciesTableEntry::
	call GetPokemonIndexFromID
	jr GetIndexedTableEntry

; in: a = 8-bit move ID
; out: hl = its entry in Moves (bank BANK(Moves)); preserves bc, de
GetMoveDataEntry::
	push de
	push bc
	ld de, Moves
	ld bc, MOVE_LENGTH
	call GetMoveTableEntry
	pop bc
	pop de
	ret

; in: a = 8-bit move ID, de = table of entries for indexes 1 and up, bc = entry size
; out: hl = the move's entry; preserves bc, de
GetMoveTableEntry::
	call GetMoveIndexFromID
	; fallthrough

; in: hl = 16-bit index, de = table, bc = entry size
; out: hl = de + bc * (hl - 1), signed; preserves bc, de
; As in CSE, index 0 and the reserved indexes ($ff00 + ID: -1, and EGG = -2) give
; the entries just above the table: 0 at de - bc, -1 at de - 2 * bc, EGG at de - 3 * bc.
GetIndexedTableEntry::
	dec hl
	bit 7, h
	jr nz, .above
	ld a, l
	push af
	ld a, h
	ld h, d
	ld l, e
	and a
	jr z, .low
	push bc ; add bc * 256 for each unit of the high byte
	ld b, c
	ld c, 0
	call AddNTimes
	pop bc
.low
	pop af
	jmp AddNTimes

.above
	; hl = -n (n = 1 to 3): de - n * bc
	ld a, l
	cpl
	inc a
	ld h, d
	ld l, e
.above_loop
	push af
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	pop af
	dec a
	jr nz, .above_loop
	ret

; in: hl = address of a 16-bit species index
; out: a = its 8-bit species ID; preserves bc, de, hl
GetSpeciesIDFromHL::
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetPokemonIDFromIndex
	pop hl
	ret

; in: a:hl = address of a 16-bit species index
; out: a = its 8-bit species ID; preserves bc, de, hl
GetFarSpeciesID::
	push hl
	call GetFarWord
	call GetPokemonIDFromIndex
	pop hl
	ret

; in: hl = address of a 16-bit move index
; out: a = its 8-bit move ID; preserves bc, de, hl
GetMoveIDFromHL::
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetMoveIDFromIndex
	pop hl
	ret

; in: a:hl = address of a 16-bit move index
; out: a = its 8-bit move ID; preserves bc, de, hl
GetFarMoveID::
	push hl
	call GetFarWord
	call GetMoveIDFromIndex
	pop hl
	ret

; in: hl = a mon's evolutions in BANK(EvosAttacks)
; out: hl = its learnset; preserves bc, de
; Steps entry by entry (4 bytes, 5 for EVOLVE_STAT): species index bytes may be 0.
SkipEvolutions::
	ld a, BANK(EvosAttacks)
	call GetFarByte
	inc hl
	and a
	ret z
	cp EVOLVE_STAT
	jr nz, .no_extra
	inc hl
.no_extra
	inc hl
	inc hl
	inc hl
	jr SkipEvolutions

; in: a = 8-bit species ID
; out: z if it is Unown (compared by index); preserves a, bc, de, hl
IsUnown::
	assert HIGH(UNOWN) == 0
	push hl
	push af
	call GetPokemonIndexFromID
	ld a, l
	xor LOW(UNOWN)
	or h
	pop hl ; h = a
	ld a, h
	pop hl
	ret

; in: a = 8-bit species ID, hl = address of a 16-bit species index
; out: z if the index is that species (compared as indexes: allocates no ID);
;      preserves bc, de, hl
IsSpeciesAtHL::
	push de
	push hl
	call GetPokemonIndexFromID
	ld d, h
	ld e, l
	pop hl
	ld a, [hli]
	cp e
	jr nz, .done
	ld a, [hl]
	cp d
.done
	dec hl
	pop de
	ret

; in: a:hl = address of a 16-bit species index
; out: z if the index is species [wCurSpecies]; preserves bc, de, hl
FarIsCurSpeciesAtHL::
	push bc
	ld b, a
	ldh a, [hROMBank]
	push af
	ld a, b
	rst Bankswitch
	ld a, [wCurSpecies]
	call IsSpeciesAtHL
	pop bc ; b = previous bank; keeps the flags
	ld a, b
	rst Bankswitch
	pop bc
	ret

PUSHS
SECTION "Species Index Words", ROMX

; Saved species fields hold the species' 16-bit index (little-endian; 0: none),
; never its 8-bit ID. From other banks, call these with newfarcall.

StoreSpeciesIndex::
; [hl] = species ID a's 16-bit index. Preserves bc, de, hl.
	push hl
	push de
	ld d, h
	ld e, l
	call GetPokemonIndexFromID
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	pop de
	pop hl
	ret

CompareSpeciesIndex::
; z if species ID a's 16-bit index is the word at hl. Preserves bc, de, hl.
	push hl
	push de
	ld d, h
	ld e, l
	call GetPokemonIndexFromID
	ld a, [de]
	cp l
	jr nz, .done
	inc de
	ld a, [de]
	cp h
.done
	pop de
	pop hl
	ret

POPS