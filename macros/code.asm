; Syntactic sugar macros

MACRO lb ; r, hi, lo
	ld \1, ((\2) & $ff) << 8 | ((\3) & $ff)
ENDM

MACRO ln ; r, hi, lo
	ld \1, ((\2) & $f) << 4 | ((\3) & $f)
ENDM

; Design patterns

MACRO jumptable
	ld a, [\2]
	ld e, a
	ld d, 0
	ld hl, \1
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl
ENDM

MACRO maskbits
; masks just enough bits to cover values 0 to \1 - 1
; \2 is an optional shift amount
; e.g. "maskbits 26" becomes "and %00011111" (since 26 - 1 = %00011001)
; and "maskbits 3, 2" becomes "and %00001100" (since "maskbits 3" becomes %00000011)
; example usage in rejection sampling:
; .loop
; 	call Random
; 	maskbits 26
; 	cp 26
; 	jr nc, .loop
	assert 0 < (\1) && (\1) <= $100, "bitmask must be 8-bit"
	DEF x = 1
	rept 8
		if x + 1 < (\1)
			DEF x = (x << 1) | 1
		endc
	endr
	if _NARG == 2
		and x << (\2)
	else
		and x
	endc
ENDM

MACRO calc_sine_wave
; input: a = a signed 6-bit value
; output: a = d * sin(a * pi/32)
	and %111111
	cp %100000
	jr nc, .negative\@
	call .apply\@
	ld a, h
	ret
.negative\@
	and %011111
	call .apply\@
	ld a, h
	cpl
	inc a
	ret
.apply\@
	ld e, a
	ld a, d
	ld d, 0
if _NARG == 1
	ld hl, \1
else
	ld hl, .sinetable\@
endc
	add hl, de
	add hl, de
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, 0
.multiply\@ ; factor amplitude
	srl a
	jr nc, .even\@
	add hl, de
.even\@
	sla e
	rl d
	and a
	jr nz, .multiply\@
	ret
if _NARG == 0
.sinetable\@
	sine_table 32
endc
ENDM

; Current-bank species cursor; saves a ROM0 entry and an extra call/return.
MACRO read_species
	ldh a, [hROMBank]
	call GetFarSpeciesID
	inc hl
	inc hl
ENDM

; Z only for the full reserved terminator word $ffff; source cursor unchanged.
MACRO far_species_end
	push hl
	ld a, \1
	call GetFarWord
	ld a, h
	and l
	inc a
	pop hl
ENDM

; Word state is little endian; PrintNum's big-endian boundary is explicit.
MACRO ld_word
	if STRCMP("\1", "hl") == 0
		ld a, [\2]
		ld l, a
		ld a, [\2 + 1]
		ld h, a
	elif STRCMP("\1", "bc") == 0
		ld a, [\2]
		ld c, a
		ld a, [\2 + 1]
		ld b, a
	elif STRCMP("\1", "de") == 0
		ld a, [\2]
		ld e, a
		ld a, [\2 + 1]
		ld d, a
	else
		fail "Unsupported word register"
	endc
ENDM
MACRO st_word
	if STRCMP("\2", "hl") == 0
		ld a, l
		ld [\1], a
		ld a, h
	elif STRCMP("\2", "bc") == 0
		ld a, c
		ld [\1], a
		ld a, b
	elif STRCMP("\2", "de") == 0
		ld a, e
		ld [\1], a
		ld a, d
	else
		fail "Unsupported word register"
	endc
	ld [\1 + 1], a
ENDM

; Wrapper for mainline dex routines with no HL return contract.
; No A input. Every early return restores SVBK; callee AF/BC/DE results survive.
MACRO dex_list_call
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDexOrderWords)
	ldh [rSVBK], a
	call \1
	push af
	pop hl
	pop af
	ldh [rSVBK], a
	push hl
	pop af
	ret
ENDM


; cp against a species constant. Release: a plain cp of the static ID. Dynamic
; build: A is a live handle (or EGG); compare its stable global word instead.
; Z/C follow cp (word >= 256 is greater, an unresolved handle is neither).
; Preserves A, BC, DE, HL.
MACRO cp_species
IF DEF(DYNAMIC_SPECIES)
	push hl
	ld hl, \1
	newfarcall DynCpSpecies
	pop hl
ELSE
	cp \1
ENDC
ENDM

; Live species byte -> static species ID (A). Dynamic build: resolve the handle
; to its stable word and keep it only when it is an ordinary static ID; carry
; and A = 0 otherwise. Release: nothing. Preserves BC/DE/HL.
MACRO live_to_static
IF DEF(DYNAMIC_SPECIES)
	newfarcall DynLiveToStatic
ENDC
ENDM

; Static species ID (A) -> live species byte for \1 (a SPECIES_OWNER_*
; constant). Dynamic build: acquire a handle under that owner, collecting once
; for that owner when the table is full; carry and A = 0 on failure. The
; caller must have rooted every live handle it holds. Release: nothing.
; Preserves BC/DE/HL.
MACRO static_to_live
IF DEF(DYNAMIC_SPECIES)
	push bc
	ld b, \1
	newfarcall DynStaticToLive
	pop bc
ENDC
ENDM

; jr in the release; jmp in the dynamic build, where the species adapters
; stretch some branches beyond jr range.
MACRO jr_dyn
IF DEF(DYNAMIC_SPECIES)
	jmp \#
ELSE
	jr \#
ENDC
ENDM

; A = live species, HL = species list (ROM0 or this bank). Carry when listed.
; Release: IsInByteArray on the static ID. Dynamic build: static IDs are
; scanned in the caller's bank, words above NUM_POKEMON are matched in
; ExtendedSpeciesLists. Clobbers like IsInByteArray (A, BC, DE, HL).
MACRO is_live_in_list
IF DEF(DYNAMIC_SPECIES)
	ld c, a
	ldh a, [hROMBank]
	ld b, a
	ld a, c
	newfarcall IsLiveInListWord
	jr c, .done\@
	and a
	jr z, .done\@
	call IsInByteArray
.done\@
ELSE
	call IsInByteArray
ENDC
ENDM

; Read a ROM species word and (dynamic build) bind any installed word, static
; or extended, to a live handle held for owner \1. A failed read keeps its
; carry. Release: same as read_species.
MACRO read_species_live
IF DEF(DYNAMIC_SPECIES)
	push bc
	ld b, \1
	ldh a, [hROMBank]
	newfarcall GetFarSpeciesLive
	pop bc
	inc hl
	inc hl
ELSE
	read_species
ENDC
ENDM

; A = species -> HL = ROM address of field \1 (a BASE_* offset) in its BaseData
; record, like the release's dec a / AddNTimes sequence. Clobbers A, BC.
MACRO base_data_field_ptr
IF DEF(DYNAMIC_SPECIES)
	newfarcall DynGetBaseDataPtr
	ld bc, \1 - 1
	add hl, bc
ELSE
	dec a
	ld hl, BaseData + \1 - 1
	ld bc, BASE_DATA_ROM_SIZE
	call AddNTimes
ENDC
ENDM

; ROM species word -> species byte for the dex pages. Release: the static ID.
; Dynamic build: a live handle acquired for the dex owner, so the result
; compares with and indexes like every other live species cell.
MACRO call_far_species_live
IF DEF(DYNAMIC_SPECIES)
	call GetFarSpeciesIDLive
ELSE
	call GetFarSpeciesID
ENDC
ENDM

; jr in the production build; jmp in the fixtures build, whose extra table
; runs push a few species-table branches beyond jr range.
MACRO jr_fix
IF DEF(SPECIES_FIXTURES)
	jmp \#
ELSE
	jr \#
ENDC
ENDM

; ---- Handle-aware moves (DYNAMIC_MOVES development build) ----
; Release and the normal dynamic-species build: moves are static 8-bit IDs and
; every macro below expands to the original code. DYNAMIC_MOVES: a live move
; byte is a handle; the macros resolve it to its stable word first.

; cp against a static move constant. A = live move. Flags follow cp (an
; extended word is greater; an unresolved handle is neither). Preserves A, BC,
; DE, HL.
MACRO cp_move
IF DEF(DYNAMIC_MOVES)
	push hl
	ld l, \1
	newfarcall DynCpMove
	pop hl
ELSE
	cp \1
ENDC
ENDM

; cp_move with the static identity in register b (a live move in A). Release: cp b.
MACRO cp_move_b
IF DEF(DYNAMIC_MOVES)
	push hl
	ld l, b
	newfarcall DynCpMove
	pop hl
ELSE
	cp b
ENDC
ENDM

; The same with the static identity in register d.
MACRO cp_move_d
IF DEF(DYNAMIC_MOVES)
	push hl
	ld l, d
	newfarcall DynCpMove
	pop hl
ELSE
	cp d
ENDC
ENDM

; The same with the static identity in register c.
MACRO cp_move_c
IF DEF(DYNAMIC_MOVES)
	push hl
	ld l, c
	newfarcall DynCpMove
	pop hl
ELSE
	cp c
ENDC
ENDM

; A = live move byte, HL -> a stable word in the caller's bank (ROM or RAM). The
; word is read here, before the bank switch: DynLiveEqWord would read the callee's
; bank. Z when the live move resolves to that word. Preserves BC, DE, HL. Release: nothing.
MACRO live_eq_word
	push hl
	push bc
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, b
	newfarcall DynLiveEqValue
	pop bc
	pop hl
ENDM

; Live move byte (A) -> static move ID (A); carry and A = 0 when the move is
; extended or unresolved. Release: nothing. Preserves BC, DE, HL.
MACRO live_move_to_static
IF DEF(DYNAMIC_MOVES)
	newfarcall DynLiveMoveToStatic
ENDC
ENDM

; wPutativeTMHMMove holds a static move chosen from a menu: replace it with a live
; handle for LearnMove (allocating), or jump to \1 when no handle is available so
; nothing is learned. Release: nothing.
MACRO acquire_putative_move
IF DEF(DYNAMIC_MOVES)
	ld a, [wPutativeTMHMMove]
	newfarcall DynStaticMoveToLive
	ld [wPutativeTMHMMove], a
	jr c, \1
ENDC
ENDM

; A = live move -> wFXAnimID (a word). Dynamic moves store the stable word and
; ResolveBattleAnimIndex dispatches it. Release: the move ID in the low byte and
; a zero high byte. Preserves A, BC, DE, HL.
MACRO set_fx_anim_move
IF DEF(DYNAMIC_MOVES)
	newfarcall DynSetFXAnimMove
ELSE
	ld [wFXAnimID], a
	push af
	xor a
	ld [wFXAnimID + 1], a
	pop af
ENDC
ENDM

; A = zero-based move index (the live move byte minus one, as every caller
; loads it) -> A = field \1 (a MOVE_* offset). Release: the original
; AddNTimes / GetFarByte sequence (clobbers A, BC, HL). Dynamic moves: the live
; byte is resolved to its word; an unresolved move returns carry and A = 0
; (clobbers A, C).
MACRO move_field
IF DEF(DYNAMIC_MOVES)
	inc a
	ld c, \1
	newfarcall DynGetMoveField
ELSE
	ld hl, Moves + \1
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
ENDC
ENDM

; A = live move, DE = destination: copy the move record (MOVE_LENGTH bytes).
MACRO get_move_record
IF DEF(DYNAMIC_MOVES)
	newfarcall DynGetMoveData
ELSE
	call GetMoveData
ENDC
ENDM

; A = live move -> carry when it is in a list of static move IDs at HL (like
; IsInByteArray). An extended or unresolved move is never listed.
MACRO is_move_in_list
IF DEF(DYNAMIC_MOVES)
	live_move_to_static
	jr nc, .listable\@
	and a ; never listed: carry clear
	jr .not_listed\@
.listable\@
	call IsInByteArray
.not_listed\@
ELSE
	call IsInByteArray
ENDC
ENDM

; Static move ID (A) -> live handle (A); carry and A = 0 on failure. 0 stays 0.
; Release: nothing. Dynamic moves allocate: the caller must have rooted every
; live move handle it holds and roots the result before another acquisition.
MACRO static_move_to_live
IF DEF(DYNAMIC_MOVES)
	newfarcall DynStaticMoveToLive
ENDC
ENDM

; HL = ROM stable move word -> A = live handle (allocating, checked).
MACRO word_to_live_move
IF DEF(DYNAMIC_MOVES)
	newfarcall MainlineAcquireMove
ELSE
	ld a, l
ENDC
ENDM

; Like move_field, for a static move ID (a table or menu value that is not a
; handle). A = zero-based static ID. Release: identical to move_field.
MACRO static_move_field
IF DEF(DYNAMIC_MOVES)
	inc a
	ld c, \1
	newfarcall DynStaticMoveField
ELSE
	ld hl, Moves + \1
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
ENDC
ENDM

; Copy a move record (MOVE_LENGTH bytes) to DE: A = zero-based live move index,
; DE loaded after move_record_begin and before move_record_end. Release: the
; original AddNTimes / FarCopyBytes sequence. Dynamic moves: the live byte is
; resolved to its word and the record copied (an unresolved move zero-fills).
MACRO move_record_begin
IF DEF(DYNAMIC_MOVES)
	inc a
ELSE
	ld hl, Moves
	ld bc, MOVE_LENGTH
	call AddNTimes
ENDC
ENDM

MACRO move_record_end
IF DEF(DYNAMIC_MOVES)
	newfarcall DynGetMoveData
ELSE
	ld a, BANK(Moves)
	call FarCopyBytes
ENDC
ENDM

; The tail-call form (the original ends in jmp FarCopyBytes).
MACRO move_record_tail
IF DEF(DYNAMIC_MOVES)
	farjp DynGetMoveData
ELSE
	ld a, BANK(Moves)
	jmp FarCopyBytes
ENDC
ENDM

; jmp in the release, jr in the development move build, whose smaller move readers
; bring some targets within jr range (the jmp macro warns when jr would do).
MACRO jmp_mv
IF DEF(DYNAMIC_MOVES)
	jr \#
ELSE
	jmp \#
ENDC
ENDM

; One-based forms of move_field / static_move_field: A = the move itself.
MACRO move_field_1
IF DEF(DYNAMIC_MOVES)
	ld c, \1
	newfarcall DynGetMoveField
ELSE
	ld bc, MOVE_LENGTH
	ld hl, (Moves + \1) - MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
ENDC
ENDM

MACRO static_move_field_1
IF DEF(DYNAMIC_MOVES)
	ld c, \1
	newfarcall DynStaticMoveField
ELSE
	ld bc, MOVE_LENGTH
	ld hl, (Moves + \1) - MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
ENDC
ENDM

; predef PrintMoveDescription for a static move ID (a table or menu value).
MACRO predef_static_move_desc
IF DEF(DYNAMIC_MOVES)
	predef PrintStaticMoveDescription
ELSE
	predef PrintMoveDescription
ENDC
ENDM

MACRO predef_jump_static_move_desc
IF DEF(DYNAMIC_MOVES)
	predef_jump PrintStaticMoveDescription
ELSE
	predef_jump PrintMoveDescription
ENDC
ENDM

; jr in the release; jmp in the development move build, where the handle-aware
; compares stretch some branches beyond jr range.
MACRO jr_mv
IF DEF(DYNAMIC_MOVES)
	jmp \#
ELSE
	jr \#
ENDC
ENDM
