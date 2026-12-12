; S2d isolated 18-box / 360-slot PC directory & gameplay integration layer.
; Not linked into production ROM during S2d; built only into tests/storage/storage_v2.gbc.
;
; Builds on S2a (PackedPC45), S2b (380-record overflow pools), and S2c-R
; (SRAM-backed CRC16-guarded allocation bitmap + incremental COW + pre-write
; IsRefProtected guard).
;
; Entry conventions:
;   - Caller owns SRAM enable ($0a written to MBC3SRamEnable).
;   - Public routines preserve caller rSVBK and restore MBC3SRamBank = 1 on exit.
;   - Zero new linked SRAM, WRAM0, WRAMX, HRAM, or ROM0 allocations.

INCLUDE "constants/storage_v2_constants.asm"

StorageV2_DirStart::

; 18 default box themes: existing 16 type themes + THEME_STEEL (Box 17) + THEME_POKEDEX (Box 18).
StorageV2_DefaultBoxThemes::
	db THEME_GRASS
	db THEME_FIRE
	db THEME_WATER
	db THEME_ELECTRIC
	db THEME_FIGHTING
	db THEME_PSYCHIC
	db THEME_NORMAL
	db THEME_FLYING
	db THEME_BUG
	db THEME_POISON
	db THEME_GROUND
	db THEME_ROCK
	db THEME_ICE
	db THEME_GHOST
	db THEME_DRAGON
	db THEME_DARK
	db THEME_STEEL
	db THEME_POKEDEX
assert @ - StorageV2_DefaultBoxThemes == V2_NUM_BOXES

; Initialize all 18 working boxes (sV2NewBox1..sV2NewBox18, 594 B in SRAM Bank 1)
; with empty entry/bank tables, default names "BOX 1".."BOX 18", and default themes.
; Preserves rSVBK. Restores MBC3SRamBank = 1.
StorageV2_InitBoxes::
	call StorageV2_ClearWorkingWitness
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageDirectory
	ld de, StorageV2_DefaultBoxThemes
	ld b, 1 ; 1-based box number 1..18
.box_loop
	push bc
	push de
	; Zero 23 bytes (20 Entries + 3 Banks)
	ld c, 23
	xor a
.zero_slots
	ld [hli], a
	dec c
	jr nz, .zero_slots
	; Write 9-byte name "BOX n@" (padded with "@")
	push hl
	ld a, "B"
	ld [hli], a
	ld a, "O"
	ld [hli], a
	ld a, "X"
	ld [hli], a
	ld a, " "
	ld [hli], a
	ld a, b ; 1..18
	cp 10
	jr c, .single_digit
	ld c, a
	ld a, "1"
	ld [hli], a
	ld a, c
	sub 10
	add "0"
	ld [hli], a
	ld c, 3 ; remaining padding bytes out of 9
	jr .pad_name
.single_digit
	add "0"
	ld [hli], a
	ld c, 4 ; remaining padding bytes out of 9
.pad_name
	ld a, "@"
.pad_loop
	ld [hli], a
	dec c
	jr nz, .pad_loop
	pop hl
	; Advance HL by 9 (box name length) to box theme byte
	ld de, BOX_NAME_LENGTH
	add hl, de
	pop de ; theme table pointer
	ld a, [de]
	inc de
	ld [hli], a ; write default theme
	pop bc
	inc b
	ld a, b
	cp V2_NUM_BOXES + 1
	jr nz, .box_loop
	xor a
	ret

; Convert 1-based (B = box 1..18, C = slot 1..20) -> 0-based virtual slot BC (0..359).
; Preserves DE, HL. On invalid box or slot: Carry set, A = V2_ERR_BAD_SLOT.
StorageV2_BoxSlotToVirtual::
	ld a, b
	and a
	jr z, .bad
	cp V2_NUM_BOXES + 1 ; 19
	jr nc, .bad
	ld a, c
	and a
	jr z, .bad
	cp V2_MONS_PER_BOX + 1 ; 21
	jr nc, .bad
	push hl
	push de
	dec b ; 0..17
	dec c ; 0..19
	; HL = b * 20 = b * 16 + b * 4
	ld l, b
	ld h, 0
	add hl, hl ; 2b
	add hl, hl ; 4b
	ld d, h
	ld e, l
	add hl, hl ; 8b
	add hl, hl ; 16b
	add hl, de ; 20b
	ld e, c
	ld d, 0
	add hl, de ; 20b + c (0..359)
	ld b, h
	ld c, l
	pop de
	pop hl
	xor a
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; Step 0-based current box A (0..17) by signed delta B (+1 forward, -1/$ff backward).
; Wraps cleanly: 17 + 1 -> 0; 0 - 1 -> 17. Rejects A >= 18 with Carry.
StorageV2_StepCurBox::
	cp V2_NUM_BOXES
	jr nc, .bad
	ld c, a
	ld a, b
	cp 1
	jr z, .fwd
	cp $ff
	jr z, .bwd
	jr .bad
.fwd
	ld a, c
	inc a
	cp V2_NUM_BOXES
	jr c, .ok
	xor a
.ok
	and a
	ret
.bwd
	ld a, c
	and a
	jr nz, .dec_box
	ld a, V2_NUM_BOXES - 1
	and a
	ret
.dec_box
	dec a
	and a
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; Compute HL = sV2StorageDirectory + A * 33 for checked 0-based box A (0..17).
; Clobbers A, DE, HL.
StorageV2_BoxBasePtr:
	ld l, a
	ld h, 0
	ld d, h
	ld e, l
REPT 5
	add hl, hl ; * 32
ENDR
	add hl, de ; * 33
	ld de, sV2StorageDirectory
	add hl, de
	ret

; Get theme of 0-based box A (0..17) -> A = theme (nc). Carry on invalid box.
StorageV2_GetBoxTheme::
	cp V2_NUM_BOXES
	jr nc, .bad
	push hl
	push de
	ld d, a
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, d
	call StorageV2_BoxBasePtr
	ld de, 32 ; theme offset in 33-byte newbox
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	and a
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; Set theme of 0-based box A (0..17) to C (0..NUM_BILLS_PC_THEMES-1).
; Carry on invalid box or theme. No SRAM mutation on error.
StorageV2_SetBoxTheme::
	cp V2_NUM_BOXES
	jr nc, .bad
	ld b, a
	ld a, c
	cp NUM_BILLS_PC_THEMES
	jr nc, .bad
	push hl
	push de
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, b
	call StorageV2_BoxBasePtr
	ld de, 32
	add hl, de
	ld [hl], c
	pop de
	pop hl
	xor a
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; Copy 9-byte name of 1-based box B (1..18) into WRAM buffer HL (writes 9 bytes + "@" at HL+9).
; Carry on invalid box.
StorageV2_GetBoxName::
	ld a, b
	and a
	jr z, .bad
	cp V2_NUM_BOXES + 1
	jr nc, .bad
	push bc
	push de
	push hl
	ld a, 1
	ld [MBC3SRamBank], a
	push hl ; dst
	ld a, b
	dec a
	call StorageV2_BoxBasePtr
	ld de, 23 ; name offset
	add hl, de
	pop de ; dst
	ld c, BOX_NAME_LENGTH
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	ld a, "@"
	ld [de], a
	pop hl
	pop de
	pop bc
	xor a
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; Copy 9-byte name from WRAM buffer HL into 1-based box B (1..18).
; Carry on invalid box.
StorageV2_SetBoxName::
	ld a, b
	and a
	jr z, .bad
	cp V2_NUM_BOXES + 1
	jr nc, .bad
	push bc
	push de
	push hl
	ld a, 1
	ld [MBC3SRamBank], a
	push hl ; src
	ld a, b
	dec a
	call StorageV2_BoxBasePtr
	ld de, 23
	add hl, de
	pop de ; src
	ld c, BOX_NAME_LENGTH
.copy
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .copy
	pop hl
	pop de
	pop bc
	xor a
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; Return unreserved physical entries beyond V2_MIN_MONDB_SLACK (10), saturated at 255.
; Equivalent to M9 StorageProdFreeEntries. Returns 0 when free <= 10 or dir invalid.
; Preserves BC, HL, rSVBK. Restores MBC3SRamBank = 1.
StorageV2_FreeReserveEntries::
	push bc
	push de
	push hl
	call StorageV2_CountFreeSlots
	jr c, .zero
	; DE = total free (0..380)
	ld a, d
	and a
	jr z, .low_only
	; DE >= 256 -> DE - 10 >= 246; if DE >= 265, saturate to 255
	ld a, e
	cp 10
	jr c, .sub_high
	ld a, 255
	jr .done
.sub_high
	; (256 + e) - 10 = 246 + e
	add 246
	jr .done
.low_only
	ld a, e
	sub V2_MIN_MONDB_SLACK
	jr nc, .done
.zero
	xor a
.done
	pop hl
	pop de
	pop bc
	and a
	ret

; Count occupied logical slots (0..360) in sV2StorageDirectory -> DE.
; Preserves BC, HL. Restores MBC3SRamBank = 1.
StorageV2_CountOccupiedSlots::
	push bc
	push hl
	ld a, 1
	ld [MBC3SRamBank], a
	ld hl, sV2StorageDirectory
	ld de, 0
	ld b, V2_NUM_BOXES
.box
	ld c, V2_MONS_PER_BOX
.slot
	ld a, [hli]
	and a
	jr z, .empty
	inc de
.empty
	dec c
	jr nz, .slot
	ld a, l
	add 13
	ld l, a
	jr nc, .nb
	inc h
.nb
	dec b
	jr nz, .box
	pop hl
	pop bc
	xor a
	ret

; Exact 18-box equivalent of NewStorageBoxPointer:
; Input: A = 0-based active box (0..17).
; Searches active box first (slots 1..20), then wraps through all 18 boxes (18 -> 1).
; Returns exact 4-state contract:
;   nc | z  : active box has free slot (B=1..18, C=1..20) AND physical reserve > 10
;   nc | nz : active box full, free slot in another box (B, C) AND physical reserve > 10
;   c  | z  : logical PC completely full (360/360 occupied)
;   c  | nz : logical space exists at (B, C), but physical reserve exhausted (save required!)
StorageV2_FindFreeSlot::
	cp V2_NUM_BOXES
	jr c, .valid_start
	ld a, 1
	and a ; nz
	scf
	ret
.valid_start
	ld e, a ; active_box (0..17)
	ld d, V2_NUM_BOXES ; boxes remaining
	ld b, a ; cur_box_0 (0..17)
	ld a, 1
	ld [MBC3SRamBank], a
.box_loop
	push de
	push bc
	ld a, b
	call StorageV2_BoxBasePtr ; HL = box base
	ld c, 1 ; 1-based slot 1..20
.slot_loop
	ld a, [hli]
	and a
	jr z, .found_logical
	inc c
	ld a, c
	cp V2_MONS_PER_BOX + 1
	jr nz, .slot_loop
	pop bc
	pop de
	inc b
	ld a, b
	cp V2_NUM_BOXES
	jr c, .no_wrap
	ld b, 0
.no_wrap
	dec d
	jr nz, .box_loop
	; All 360 visible slots occupied -> c | z (logical PC full)
	xor a
	scf
	ret
.found_logical
	; C = 1-based slot (1..20), stack has BC (B = 0-based box) and DE (E = active_box)
	pop af ; discard saved C, keep B in A
	ld b, a
	inc b ; B = 1-based box (1..18)
	pop de ; E = active_box (0..17)
	push bc
	push de
	call StorageV2_FreeReserveEntries
	pop de
	pop bc
	and a
	jr nz, .reserve_ok
	; Logical space exists, but physical reserve exhausted -> c | nz (save required!)
	or 1 ; nz
	scf
	ret
.reserve_ok
	; nc | z if B == E + 1 (active box), else nc | nz
	ld a, e
	inc a
	cp b
	ret z ; nc | z (cp equal clears carry, sets Z)
	or 1 ; nz, clears carry
	ret

; 1-based gameplay read: (B = box 1..18, C = slot 1..20) -> decode 58B mon into HL (WRAM).
; Returns nc | nz if occupied & decoded, nc | z if slot empty, c on invalid slot/corrupt record.
StorageV2_ReadBoxSlot::
	call StorageV2_BoxSlotToVirtual
	ret c
	push hl
	call StorageV2_GetWorkingPointer ; D = pool, E = entry
	pop hl
	ret c
	ld a, e
	and a
	ret z ; nc | z = empty slot
	ld b, 1 ; restore SRAM Bank 1
	call StorageV2_ReadRecordDecoded
	ret c
	or 1 ; nc | nz = occupied & decoded
	ret

; 1-based gameplay write: (B = box 1..18, C = slot 1..20) from 58B canonical V2_STAGE ($d4a5).
; Delegates directly to S2c-R StorageV2_COWPutSlot (preserves pre-write guard & incremental map).
StorageV2_WriteBoxSlot::
	call StorageV2_BoxSlotToVirtual
	ret c
	jmp StorageV2_COWPutSlot

; 1-based gameplay swap/move: (B = box1, C = slot1) <-> (D = box2, E = slot2).
; Zero physical allocations; works even at MIN_MONDB_SLACK.
StorageV2_SwapBoxSlots::
	call StorageV2_BoxSlotToVirtual
	ret c
	push bc
	ld b, d
	ld c, e
	call StorageV2_BoxSlotToVirtual
	ld d, b
	ld e, c
	pop bc
	ret c
	jmp StorageV2_SwapWorkingSlots

; 1-based gameplay release: (B = box 1..18, C = slot 1..20). Zero physical allocations.
StorageV2_ReleaseBoxSlot::
	call StorageV2_BoxSlotToVirtual
	ret c
	jmp StorageV2_ReleaseWorkingSlot

; Search all 18 boxes x 20 slots (360 visible slots) for a Pokémon matching:
;   DE = 16-bit target species (1..512, NO 8-bit truncation!)
;   BC = 16-bit big-endian OT ID (B = high byte, C = low byte)
; Uses WRAM5 V2_STAGE ($d4a5) as decode buffer.
; Returns: Carry set if found (B = 1-based box 1..18, C = 1-based slot 1..20);
;          Carry clear if not found.
StorageV2_SearchOwnedSpecies::
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	ld a, e
	ld [V2_SRC_SLOT], a     ; target species LO
	ld a, d
	ld [V2_SRC_SLOT + 1], a ; target species HI
	ld a, c
	ld [V2_DST_SLOT], a     ; target OT_ID LO (savemon byte 7)
	ld a, b
	ld [V2_DST_SLOT + 1], a ; target OT_ID HI (savemon byte 6)
	ld b, 1 ; box 1..18
.box_loop
	ld c, 1 ; slot 1..20
.slot_loop
	push bc
	ld hl, V2_STAGE
	call StorageV2_ReadBoxSlot
	jr c, .next_slot
	jr z, .next_slot ; empty
	; Reject eggs (V2_STAGE + 57 != 0)
	ld a, [V2_STAGE + 57]
	and a
	jr nz, .next_slot
	; Compare 16-bit species at V2_STAGE + 47..48 (LE)
	ld a, [V2_STAGE + 47]
	ld hl, V2_SRC_SLOT
	cp [hl]
	jr nz, .next_slot
	ld a, [V2_STAGE + 48]
	inc hl
	cp [hl]
	jr nz, .next_slot
	; Compare 16-bit OT ID at V2_STAGE + 6..7 (BE)
	ld a, [V2_STAGE + 6]
	ld hl, V2_DST_SLOT + 1
	cp [hl]
	jr nz, .next_slot
	ld a, [V2_STAGE + 7]
	dec hl
	cp [hl]
	jr nz, .next_slot
	; Found match! Return Carry set, BC = (box 1..18, slot 1..20)
	pop bc
	pop af
	ldh [rSVBK], a
	scf
	ret
.next_slot
	pop bc
	inc c
	ld a, c
	cp V2_MONS_PER_BOX + 1
	jr nz, .slot_loop
	inc b
	ld a, b
	cp V2_NUM_BOXES + 1
	jr nz, .box_loop
	pop af
	ldh [rSVBK], a
	and a
	ret

StorageV2_DirEnd::
