; Non-allocating move-word readers. Moves stay static 8-bit IDs in gameplay;
; nothing here binds a handle. Call through newfarcall.
;
; HL = stable move word. 0 means no move. $ffff is a list terminator, never an
; identity. 1..NUM_ATTACKS are the installed static IDs; the fixtures build also
; installs FixtureMoveWords. Holes, words above MOVE_WORD_MAX and anything else
; are not installed. A word is never truncated to its low byte.
;
; Failure: carry set, A = 0 (no move), 1 (not installed or malformed) or
; 2 ($ffff terminator). Nothing is written on failure. Success: carry clear.
; All public routines preserve BC, DE and HL except the outputs named below,
; rSVBK, rIE and the stack. They touch the HRAM far-copy temporaries, so they
; are mainline-only like the species readers.

; Zero-based record index of a word. In: HL. Out: nc, A = index, H = 0 (static
; table) or 1 (fixture table), L clobbered. BC and DE are preserved.
_ResolveMoveWord:
	ld a, h
	or l
	jr z, .absent
	ld a, h
	cp HIGH(MOVE_WORD_LIMIT)
	jr nc, .limit
	and a
	jr nz, .extended
	ld a, l
	cp NUM_ATTACKS + 1
	jr nc, .extended
	dec a
	ld h, 0
	and a
	ret

.limit
	inc a
	jr nz, .invalid
	ld a, l
	inc a
	jr nz, .invalid
	ld a, 2
	scf
	ret

.absent
	xor a
	scf
	ret

.extended
IF DEF(SPECIES_FIXTURES)
	push bc
	push de
	ld b, h
	ld c, l
	ld hl, FixtureMoveWords
	ld e, 0
.scan
	ld a, [hli]
	cp c
	jr nz, .low_differs
	ld a, [hli]
	cp b
	jr z, .found
	jr .next
.low_differs
	inc hl
.next
	inc e
	ld a, e
	cp FIXTURE_MOVE_COUNT
	jr c, .scan
	pop de
	pop bc
	jr .invalid
.found
	ld a, e
	pop de
	pop bc
	ld h, 1
	and a
	ret
ELSE
	; fall through to .invalid
ENDC

.invalid
	ld a, 1
	scf
	ret

; In: A = index, H = kind. Out: HL = record, D = kind. Clobbers A, BC, E.
MACRO move_record ; static table, fixture table, record size
	ld d, h
	ld e, a
IF DEF(SPECIES_FIXTURES)
	ld a, d
	and a
	ld hl, \1
	jr z, .select\@
	ld hl, \2
.select\@
ELSE
	ld hl, \1
ENDC
	ld bc, \3
	ld a, e
	call AddNTimes
ENDM

; Out: A = ROM bank of the table the kind in D selects.
MACRO move_bank ; static table, fixture table
	ld a, BANK(\1)
IF DEF(SPECIES_FIXTURES)
	ld e, a
	ld a, d
	and a
	ld a, e
	jr z, .bank\@
	ld a, BANK(\2)
.bank\@
ENDC
ENDM

GetMoveWordInstalled::
; HL = word. Carry clear if installed. Nothing else changes.
	push hl
	call _ResolveMoveWord
	pop hl
	ret

GetMoveWordData::
; HL = word, DE = destination for MOVE_LENGTH bytes (the Moves record layout).
	push bc
	push de
	push hl
	call _ResolveMoveWord
	jr c, .fail
	push de
	move_record Moves, FixtureMoveData, MOVE_LENGTH
	move_bank Moves, FixtureMoveData
	pop de
	ld bc, MOVE_LENGTH
	call FarCopyBytes
	xor a
.ok
	pop hl
	pop de
	pop bc
	ret
.fail
	pop hl
	pop de
	pop bc
	ret

GetMoveWordField::
; HL = word, C = MOVE_* field offset. A = that byte. Bad offset: carry, A = 1.
	push bc
	push de
	push hl
	ld a, c
	cp MOVE_LENGTH
	jr c, .field_ok
	ld a, 1
	scf
	jr .fail
.field_ok
	call _ResolveMoveWord
	jr c, .fail
	push bc
	move_record Moves, FixtureMoveData, MOVE_LENGTH
	pop bc
	ld b, 0
	add hl, bc
	move_bank Moves, FixtureMoveData
	call GetFarByte
	and a
.fail
	pop hl
	pop de
	pop bc
	ret

GetMoveWordName::
; HL = word. Name in wStringBuffer1, DE = wStringBuffer1. Like GetMoveName it
; writes wNamedObjectType and wCurSpecies for static moves.
	push bc
	push hl
	call _ResolveMoveWord
	jr c, .fail
IF DEF(SPECIES_FIXTURES)
	ld e, a
	ld a, h
	and a
	ld a, e
	jr nz, .fixture
ENDC
	ld e, a
	ld a, MOVE_NAME
	ld [wNamedObjectType], a
	ld a, e
	inc a
	ld [wCurSpecies], a
	call GetName
	jr .done
IF DEF(SPECIES_FIXTURES)
.fixture
	ld e, a
	ld hl, FixtureMoveNames
	ld bc, MOVE_NAME_LENGTH
	ld a, e
	call AddNTimes
	ld de, wStringBuffer1
	ld bc, MOVE_NAME_LENGTH
	ld a, BANK(FixtureMoveNames)
	call FarCopyBytes
ENDC
.done
	ld de, wStringBuffer1
	xor a
.fail
	pop hl
	pop bc
	ret

GetMoveWordDescription::
; HL = word. DE = description string, B = its ROM bank. Clobbers A, BC, DE.
	push hl
	call _ResolveMoveWord
	jr c, .fail
	ld d, h
	ld e, a
	ld hl, MoveDescriptions
	ld b, BANK(MoveDescriptions)
IF DEF(SPECIES_FIXTURES)
	ld a, d
	and a
	jr z, .selected
	ld hl, FixtureMoveDescriptions
	ld b, BANK(FixtureMoveDescriptions)
.selected
ENDC
	push bc
	ld bc, 2
	ld a, e
	call AddNTimes
	pop bc
	ld a, b
	push bc
	call GetFarWord
	pop bc
	ld d, h
	ld e, l
	xor a
.fail
	pop hl
	ret

GetStaticMoveID::
; HL = word. A = the existing static ID (1..NUM_ATTACKS), carry clear. An
; extended, absent or invalid word returns carry set, A = the failure code.
; Preserves BC, DE and HL. Same contract as GetStaticSpeciesID.
	push hl
	call _ResolveMoveWord
	jr c, .done
IF DEF(SPECIES_FIXTURES)
	ld l, a
	ld a, h
	and a
	ld a, l
	jr z, .static
	ld a, 1
	scf
	jr .done
.static
ENDC
	inc a
	and a
.done
	pop hl
	ret

GetMoveWordFromStaticID::
; A = static move ID. HL = the word, carry clear. 0 gives HL = 0. An ID above
; NUM_ATTACKS gives HL = 0, carry set. Preserves BC and DE.
	cp NUM_ATTACKS + 1
	jr nc, .bad
	ld l, a
	ld h, 0
	and a
	ret
.bad
	ld hl, 0
	scf
	ret

IF DEF(SPECIES_FIXTURES)
; Disposable fixture-only moves. Never part of the production roster.
DEF FIXTURE_MOVE_COUNT EQU 12

FixtureMoveWords:
	dw 254, 255, 256, 257, 511, 512, 4095
	; effect fixtures: each shares its low byte with TACKLE ($de), a different word apiece
	dw $09de, $0ade, $0bde, $0cde, $0dde

FixtureMoveData:
	; animation (an existing static animation), effect, power, type|category, accuracy, PP, effect chance
	move TACKLE, EFFECT_NORMAL_HIT, 91, NORMAL,   PHYSICAL, 100, 10,  0
	move FLAMETHROWER, EFFECT_NORMAL_HIT, 92, FIRE,     SPECIAL,   95, 15, 10
	move SURF, EFFECT_NORMAL_HIT, 93, WATER,    SPECIAL,   90, 20, 20
	move SOLARBEAM, EFFECT_NORMAL_HIT, 94, GRASS,    PHYSICAL,  85, 25, 30
	move THUNDERBOLT, EFFECT_NORMAL_HIT, 95, ELECTRIC, SPECIAL,   80, 30, 40
	move ICE_BEAM, EFFECT_NORMAL_HIT, 96, ICE,      PHYSICAL,  75, 35, 50
	move SHADOW_BALL, EFFECT_NORMAL_HIT, 97, DARK,     SPECIAL,   70, 40, 60
	; existing effects: status, stat change, recovery, priority and a Johto Frontier effect
	move SING, EFFECT_SLEEP, 0, NORMAL,   STATUS,   100, 15, 0
	move SWORDS_DANCE, EFFECT_ATTACK_UP_2, 0, NORMAL,   STATUS,   100, 20, 0
	move RECOVER, EFFECT_HEAL, 0, NORMAL,   STATUS,   100, 10, 0
	move QUICK_ATTACK, EFFECT_PRIORITY_HIT, 40, NORMAL,   PHYSICAL, 100, 30, 0
	move DRAGON_DANCE, EFFECT_DRAGON_DANCE, 0, DRAGON,   STATUS,   100, 20, 0

MACRO fixture_move_name
	db \1
	REPT MOVE_NAME_LENGTH - STRLEN(\1)
		db "@"
	ENDR
ENDM

FixtureMoveNames:
	fixture_move_name "FIXMOVE254"
	fixture_move_name "FIXMOVE255"
	fixture_move_name "FIXMOVE256"
	fixture_move_name "FIXMOVE257"
	fixture_move_name "FIXMOVE511"
	fixture_move_name "FIXMOVE512"
	fixture_move_name "FIXMOVE4095"
	fixture_move_name "FIXSLEEP"
	fixture_move_name "FIXATKUP"
	fixture_move_name "FIXHEAL"
	fixture_move_name "FIXPRIORITY"
	fixture_move_name "FIXDANCE"

FixtureMoveDescriptions:
	dw .d254, .d255, .d256, .d257, .d511, .d512, .d4095, .sleep, .atkup, .heal, .priority, .dance
.d254 db "Fixture move 254@"
.d255 db "Fixture move 255@"
.d256 db "Fixture move 256@"
.d257 db "Fixture move 257@"
.d511 db "Fixture move 511@"
.d512 db "Fixture move 512@"
.d4095 db "Fixture move 4095@"
.sleep db "Fixture sleep@"
.atkup db "Fixture attack up@"
.heal db "Fixture recovery@"
.priority db "Fixture priority@"
.dance db "Fixture dance@"
ENDC
