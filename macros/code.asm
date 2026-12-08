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
