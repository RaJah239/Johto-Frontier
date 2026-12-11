; S2a isolated 45-byte packed PC record codec (Candidate D).
; Not linked into production ROM during S2a; built only into tests/storage/storage.gbc.
;
; Canonical 58-byte caller-owned WRAM staging buffer contract (HL = base):
;   0..46  = savemon_struct metadata with raw reversible Gen 2 name characters
;   47..56 = LE stable words: species (1..512) and 4 moves (0..4095)
;   57     = egg boolean (0 or 1)
;
; Packed 45-byte wire layout (HL+0..44):
;   0      = LOW(species - 1)
;   1      = HeldItem (8b)
;   2..5   = Moves[0..3] low bytes (32b)
;   6..7   = OT_ID (16b)
;   8..9   = EXP low 16 bits (SAVEMON_EXP+1..+2)
;   10..15 = EVs[0..5] (48b)
;   16..17 = Move high nibbles: (m0_hi | m1_hi<<4), (m2_hi | m3_hi<<4) (16b)
;   18..19 = DVs (16b)
;   20     = PP_Ups (8b)
;   21     = Happiness / Egg Cycles (8b)
;   22     = PokerusStatus (8b)
;   23..24 = CaughtData (16b)
;   25     = [7]: BIT0(HIGH(species - 1)) | [6..0]: Level (0..127)
;   26     = [7..5]: EXP_top[4..2]        | [4..0]: CaughtBallIdx (0..15; 16..31 reserved)
;   27     = [7]: Egg (0..1)              | [6..5]: EXP_top[1..0] | [4..0]: UnownForm (0..25; 26..31 reserved)
;   28..42 = 15 bytes: [6..0] = encoded text chars 0..14;
;            [7] of 28..34 = encoded char 15 bits 6..0 (MSB first);
;            [7] of 35..41 = encoded char 16 bits 6..0 (MSB first);
;            [7] of 42     = reserved bit (must be 0)
;   43..44 = CRC16-CCITT-FALSE (poly $1021, init $FFFF, no reflect, xorout 0, LE) over bytes 0..42
;
; Error codes (Carry set, A = code; staging buffer completely untouched on failure):
;   1 = invalid WRAM pointer
;   2 = invalid species (0 or >512) or move (>4095)
;   3 = invalid egg boolean (>1)
;   4 = invalid raw text character
;   5 = CRC16 mismatch
;   6 = invalid packed format / reserved bit or reserved ball/unown value
;   7 = SAVEMON_ALTSPECIES (byte 29) inconsistent with species/egg
;   8 = invalid EXP (>= 2^21), CaughtBall (not in ball table), UnownForm (>= 26), or Level (>= 128)
;
; Registers BC, DE, HL, all banks, IE and IME are preserved. Zero WRAM scratch used.

DEF PC45_PACKED_LENGTH  EQU 45
DEF PC45_PAYLOAD_LENGTH EQU 43
DEF PC45_STAGING_LENGTH EQU 58
DEF PC45_SPECIES_LIMIT  EQU 512
DEF PC45_MOVE_LIMIT     EQU $fff
DEF PC45_BALL_COUNT     EQU 16 ; 0 = unset, 1..15 = legal balls
DEF PC45_UNOWN_LIMIT    EQU 26 ; 0..25
DEF PC45_LEVEL_LIMIT    EQU 128 ; 0..127
DEF PC45_EXP_HI_LIMIT   EQU 32 ; 21-bit EXP => byte 8 < 32

MACRO pc45_read
	push hl
	ld de, \1
	add hl, de
	ld a, [hl]
	pop hl
ENDM

MACRO pc45_write
	push hl
	ld de, \1
	add hl, de
	ld [hl], a
	pop hl
ENDM

PackedPC45_Start::

; Table-driven CRC16-CCITT-FALSE (poly $1021, init $FFFF, unreflected, xorout 0).
; HL = source, BC = length -> DE = CRC16 (D = high, E = low). Clobbers A, BC, HL.
PackedPC45_CRC16::
	ld de, $ffff
	ld a, b
	or c
	ret z
.loop
	ld a, [hli]
	xor d
	push hl
	ld l, a
	ld h, HIGH(PackedPC45_CRC16TableHi)
	ld a, [hl]
	xor e
	ld d, a
	inc h ; PackedPC45_CRC16TableLo is immediately +$100
	ld e, [hl]
	pop hl
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

PackedPC45_CheckPointer:
	ld a, h
	cp $c0
	jr c, .bad
	cp $e0
	jr nc, .bad
	and $f
	cp $f
	jr nz, .ok
	ld a, l
	cp $100 - PC45_STAGING_LENGTH + 1
	jr nc, .bad
.ok
	and a
	ret
.bad
	ld a, 1
	scf
	ret

; Look up ball item ID in A -> index 0..15 in A (nc), or c if not a legal ball.
PackedPC45_BallToIndex:
	push hl
	push bc
	ld hl, PackedPC45_BallTable
	ld b, PC45_BALL_COUNT
	ld c, 0
.loop
	cp [hl]
	jr z, .found
	inc hl
	inc c
	dec b
	jr nz, .loop
	pop bc
	pop hl
	scf
	ret
.found
	ld a, c
	pop bc
	pop hl
	and a
	ret

; Encode raw Gen 2 char in A -> 7-bit value in A (0..127). Assumes already validated.
PackedPC45_EncodeChar:
	cp $7f
	jr nz, .at
	ld a, $46 ; $c6 & $7f
	ret
.at
	cp $50
	jr nz, .zero
	ld a, $47 ; $c7 & $7f
	ret
.zero
	and a
	jr nz, .mask
	ld a, $48 ; $c8 & $7f
	ret
.mask
	and $7f
	ret

; Decode 7-bit value in A (0..127) -> raw Gen 2 char in A.
PackedPC45_DecodeChar:
	or $80
	cp $c6
	jr nz, .at
	ld a, $7f
	ret
.at
	cp $c7
	jr nz, .zero
	ld a, $50
	ret
.zero
	cp $c8
	ret nz
	xor a
	ret

; Validate all fields of 58-byte staging buffer at HL without mutating anything.
; On success: nc, A = ball index (0..15). On failure: c, A = error code.
PackedPC45_ValidateInputs:
	; 1. Species word (47..48) in 1..512
	pc45_read 48
	cp 2
	jr c, .sp_lt512
	jmp nz, .err_index
	pc45_read 47
	and a
	jmp nz, .err_index
	jr .moves
.sp_lt512
	ld b, a
	pc45_read 47
	or b
	jmp z, .err_index
.moves
	; 2. Four move words (49..56) each in 0..4095
	push hl
	ld de, 50
	add hl, de
	ld b, 4
.move_loop
	ld a, [hli]
	cp $10
	jmp nc, .err_index_pop
	inc hl
	dec b
	jr nz, .move_loop
	pop hl
	; 3. Egg boolean (57) in 0..1
	pc45_read 57
	cp 2
	jr nc, .err_egg
	ld b, a
	; 4. SAVEMON_ALTSPECIES (29) matches EGG or LOW(species)
	pc45_read 47
	ld c, a
	ld a, b
	and a
	jr z, .normal_tag
	ld c, EGG
.normal_tag
	pc45_read 29
	cp c
	jr nz, .err_tag
	; 5. EXP high byte (8) < 32 (21-bit EXP)
	pc45_read 8
	cp PC45_EXP_HI_LIMIT
	jr nc, .err_range
	; 6. UnownForm (20) < 26
	pc45_read 20
	cp PC45_UNOWN_LIMIT
	jr nc, .err_range
	; 7. Level (28) < 128
	pc45_read 28
	cp PC45_LEVEL_LIMIT
	jr nc, .err_range
	; 8. CaughtBall (17) in legal ball table
	pc45_read 17
	call PackedPC45_BallToIndex
	jr c, .err_range
	push af ; save ball index (0..15)
	; 9. All 17 raw text bytes (30..46) in reversible alphabet
	push hl
	ld de, 30
	add hl, de
	ld b, 17
.text_loop
	ld a, [hli]
	cp $00
	jr z, .text_next
	cp $50
	jr z, .text_next
	cp $7f
	jr z, .text_next
	cp $80
	jr c, .err_text
	cp $c6
	jr c, .text_next
	cp $c9
	jr c, .err_text
.text_next
	dec b
	jr nz, .text_loop
	pop hl
	pop af ; ball index
	and a
	ret
.err_text
	pop hl
	pop af
	ld a, 4
	scf
	ret
.err_index_pop
	pop hl
.err_index
	ld a, 2
	scf
	ret
.err_egg
	ld a, 3
	scf
	ret
.err_tag
	ld a, 7
	scf
	ret
.err_range
	ld a, 8
	scf
	ret

PackedPC45_Encode::
	push bc
	push de
	push hl
	call PackedPC45_CheckPointer
	jmp c, .done
	call PackedPC45_ValidateInputs
	jmp c, .done
	; A = validated ball index (0..15). Preserve on stack.
	push af
	; Compute (species - 1) -> write LOW to [0], save SpeciesHi (0/1) on stack.
	; Read both bytes before subtracting so add hl, de in pc45_read cannot clobber carry.
	pc45_read 47
	ld c, a
	pc45_read 48
	ld b, a
	ld a, c
	sub 1
	ld c, a
	ld a, b
	sbc 0
	ld b, a ; B = SpeciesHi (0 or 1), C = LOW(species - 1)
	ld a, c
	ld [hl], a
	push bc ; stack: [ball_idx, sp_hi_in_B]
	; Write Moves[0..3] low bytes to [2..5]
	pc45_read 49
	pc45_write 2
	pc45_read 51
	pc45_write 3
	pc45_read 53
	pc45_write 4
	pc45_read 55
	pc45_write 5
	; Save EXP top 5 bits (byte 8), UnownForm (byte 20), Level (byte 28), Egg (byte 57)
	pc45_read 8
	ld b, a ; B = EXP_top (0..31)
	pc45_read 20
	ld c, a ; C = UnownForm (0..25)
	push bc ; stack: [ball_idx, sp_hi, exp_top/unown]
	pc45_read 28
	ld b, a ; B = Level (0..127)
	pc45_read 57
	ld c, a ; C = Egg (0..1)
	push bc ; stack: [ball_idx, sp_hi, exp_top/unown, level/egg]
	; Shift EXP low 16 bits (9..10) + 6 EVs (11..16) down by 1 byte -> 8..15
	push hl
	ld de, 8
	add hl, de
	ld d, h
	ld e, l ; DE = HL+8
	inc hl  ; HL = HL+9
	ld b, 8
.shift_exp_evs
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .shift_exp_evs
	pop hl
	; Pack Move high nibbles into 16..17
	pc45_read 52
	swap a
	ld b, a
	pc45_read 50
	or b
	pc45_write 16
	pc45_read 56
	swap a
	ld b, a
	pc45_read 54
	or b
	pc45_write 17
	; Shift DVs..CaughtData (21..27, 7 bytes) down by 3 bytes -> 18..24
	push hl
	ld de, 18
	add hl, de
	ld d, h
	ld e, l ; DE = HL+18
	inc hl
	inc hl
	inc hl  ; HL = HL+21
	ld b, 7
.shift_dvs
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .shift_dvs
	pop hl
	; Pop saved sub-byte fields and pack bytes 25, 26, 27
	pop bc ; B = Level, C = Egg
	pop de ; D = EXP_top (5b), E = UnownForm (5b)
	pop af ; A = SpeciesHi in high byte (wait: pushed BC so B=sp_hi is in A!)
	; Wait: we pushed BC where B = sp_hi, so pop af puts B into A!
	and 1
	rrca ; bit 0 -> bit 7
	or b ; | Level (0..127)
	push bc ; save C = Egg
	push de ; save D = EXP_top, E = UnownForm
	pc45_write 25
	pop de
	pop bc
	pop af ; A = ball_idx (0..15)
	; Byte 26 = ((EXP_top & $1c) << 3) | ball_idx
	push bc
	push de
	ld b, a ; B = ball_idx
	ld a, d ; EXP_top
	and $1c
	rlca
	rlca
	rlca ; bits 4..2 -> bits 7..5
	or b
	pc45_write 26
	pop de
	pop bc
	; Byte 27 = (Egg << 7) | ((EXP_top & 3) << 5) | UnownForm
	ld a, c ; Egg (0/1)
	rrca ; -> bit 7
	ld b, a
	ld a, d ; EXP_top
	and 3
	swap a
	rlca ; bits 1..0 -> bits 6..5
	or b
	or e ; | UnownForm (0..25)
	pc45_write 27
	; Encode first 15 text chars (30..44) -> 28..42 (low 7 bits, bit 7 = 0)
	push hl
	ld de, 28
	add hl, de
	ld d, h
	ld e, l ; DE = HL+28
	inc hl
	inc hl  ; HL = HL+30
	ld b, 15
.enc_text15
	ld a, [hli]
	call PackedPC45_EncodeChar
	ld [de], a
	inc de
	dec b
	jr nz, .enc_text15
	; HL now points to base+45 (char 15) and base+46 (char 16)
	ld a, [hli]
	call PackedPC45_EncodeChar
	ld b, a ; B = t15 (7b)
	ld a, [hl]
	call PackedPC45_EncodeChar
	ld c, a ; C = t16 (7b)
	pop hl
	; Pack t15 (bits 6..0) into bit 7 of bytes 28..34, and t16 into bit 7 of bytes 35..41
	; Byte 42 bit 7 stays 0 (reserved bit).
	push hl
	ld de, 28
	add hl, de
	ld a, b
	call .pack7_hi
	ld a, c
	call .pack7_hi
	pop hl
	; Compute CRC16-CCITT-FALSE over bytes 0..42 (43 bytes) and store LE at 43..44
	push hl
	ld bc, PC45_PAYLOAD_LENGTH
	call PackedPC45_CRC16
	; HL now points to base+43!
	ld a, e
	ld [hli], a
	ld [hl], d
	pop hl
	xor a
.done
	pop hl
	pop de
	pop bc
	ret

; Pack 7 bits of A (bits 6..0, MSB first) into bit 7 of [HL..HL+6], advancing HL by 7.
.pack7_hi
	rlca ; shift bit 6 into bit 7
	ld d, 7
.p7_loop
	rlca ; bit -> carry
	jr nc, .p7_zero
	set 7, [hl]
.p7_zero
	inc hl
	dec d
	jr nz, .p7_loop
	ret

; Shared header/CRC16/format validation for Decode and ValidateStaged.
; HL = staging buffer. On success: nc (no bytes mutated). On failure: c, A = error code.
PackedPC45_CheckPacked:
	push hl
	ld bc, PC45_PAYLOAD_LENGTH
	call PackedPC45_CRC16
	; HL now points to base+43
	ld a, [hli]
	cp e
	jr nz, .bad_crc
	ld a, [hl]
	cp d
	jr nz, .bad_crc
	pop hl
	; Check reserved bit 7 of byte 42 == 0
	pc45_read 42
	bit 7, a
	jr nz, .bad_fmt
	; Check CaughtBallIdx (byte 26 low 5 bits) < PC45_BALL_COUNT (16)
	pc45_read 26
	and $1f
	cp PC45_BALL_COUNT
	jr nc, .bad_fmt
	; Check UnownForm (byte 27 low 5 bits) < PC45_UNOWN_LIMIT (26)
	pc45_read 27
	and $1f
	cp PC45_UNOWN_LIMIT
	jr nc, .bad_fmt
	and a
	ret
.bad_crc
	pop hl
	ld a, 5
	scf
	ret
.bad_fmt
	ld a, 6
	scf
	ret

PackedPC45_Decode::
	push bc
	push de
	push hl
	call PackedPC45_CheckPointer
	jmp c, .done
	call PackedPC45_CheckPacked
	jmp c, .done
	; --- All validation passed; unpack 45 bytes -> 58 bytes strictly in place ---
	; 1. Extract t15 (bit 7 of 28..34) and t16 (bit 7 of 35..41) -> decode to 45, 46
	push hl
	ld de, 28
	add hl, de
	call .unpack7_hi
	ld b, a ; t15
	call .unpack7_hi
	ld c, a ; t16
	pop hl
	ld a, b
	call PackedPC45_DecodeChar
	pc45_write 45
	ld a, c
	call PackedPC45_DecodeChar
	pc45_write 46
	; 2. Decode chars 14..0 backwards from 42..28 -> 44..30
	push hl
	ld de, 42
	add hl, de ; HL = base+42
	ld d, h
	ld e, l
	inc de
	inc de ; DE = base+44
	ld b, 15
.dec_text15
	ld a, [hld]
	and $7f
	call PackedPC45_DecodeChar
	ld [de], a
	dec de
	dec b
	jr nz, .dec_text15
	pop hl
	; 3. Read packed bytes 25, 26, 27 before shifting DVs..CaughtData over them
	pc45_read 25
	ld b, a ; B = b25 (SpeciesHi | Level)
	pc45_read 26
	ld c, a ; C = b26 (ExpTopHi3 | BallIdx)
	push bc
	pc45_read 27
	push af ; A = b27 (Egg | ExpTopLo2 | UnownForm)
	; 4. Shift DVs..CaughtData (18..24, 7 bytes) UP by +3 -> 21..27 (backwards)
	push hl
	ld de, 24
	add hl, de ; HL = base+24
	ld d, h
	ld e, l
	inc de
	inc de
	inc de ; DE = base+27
	ld b, 7
.unshift_dvs
	ld a, [hld]
	ld [de], a
	dec de
	dec b
	jr nz, .unshift_dvs
	pop hl
	; 5. Unpack 4 Move words into 49..56 (reading 2..5 and 16..17 before overwriting 16..17)
	pc45_read 2
	pc45_write 49
	pc45_read 16
	and $0f
	pc45_write 50
	pc45_read 3
	pc45_write 51
	pc45_read 16
	swap a
	and $0f
	pc45_write 52
	pc45_read 4
	pc45_write 53
	pc45_read 17
	and $0f
	pc45_write 54
	pc45_read 5
	pc45_write 55
	pc45_read 17
	swap a
	and $0f
	pc45_write 56
	; 6. Clear SAVEMON padding bytes 18..19
	xor a
	pc45_write 18
	pc45_write 19
	; 7. Shift EVs (10..15) + EXP low 16b (8..9) UP by +1 -> 11..16 and 9..10 (backwards)
	push hl
	ld de, 15
	add hl, de ; HL = base+15
	ld d, h
	ld e, l
	inc de ; DE = base+16
	ld b, 8
.unshift_evs
	ld a, [hld]
	ld [de], a
	dec de
	dec b
	jr nz, .unshift_evs
	pop hl
	; 8. Restore sub-byte fields from saved b27, b26, b25
	pop af ; A = b27 (Egg | ExpTopLo2 | UnownForm)
	pop bc ; B = b25 (SpeciesHi | Level), C = b26 (ExpTopHi3 | BallIdx)
	push bc
	push af
	; UnownForm -> byte 20
	and $1f
	pc45_write 20
	; Egg -> byte 57
	pop af
	push af
	rlca
	and 1
	pc45_write 57
	; EXP_top = ((b26 & $e0) >> 3) | ((b27 & $60) >> 5) -> byte 8
	pop af ; b27
	and $60
	rlca
	rlca
	rlca ; bits 6..5 -> bits 1..0
	ld d, a
	ld a, c ; b26
	and $e0
	rrca
	rrca
	rrca ; bits 7..5 -> bits 4..2
	or d
	pc45_write 8
	; CaughtBall = BallTable[b26 & $1f] -> byte 17
	ld a, c
	and $1f
	push hl
	ld hl, PackedPC45_BallTable
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	pop hl
	pc45_write 17
	; Level = b25 & $7f -> byte 28
	pop bc ; B = b25
	ld a, b
	and $7f
	pc45_write 28
	; Species = ((SpeciesHi << 8) | byte[0]) + 1 -> 47..48, byte[0] = LOW(species)
	ld a, b
	rlca
	and 1
	ld d, a ; D = SpeciesHi (0 or 1)
	ld a, [hl]
	add 1
	ld e, a
	ld a, d
	adc 0
	ld b, a ; B = HIGH(species), preserve across pc45_write (which clobbers DE)
	ld a, e
	ld c, a ; C = LOW(species), preserve across pc45_write/pc45_read
	ld [hl], a
	pc45_write 47
	ld a, b
	pc45_write 48
	; Reconstruct SAVEMON_ALTSPECIES (byte 29): EGG if egg==1 else LOW(species)
	pc45_read 57
	and a
	ld a, c
	jr z, .store_tag
	ld a, EGG
.store_tag
	pc45_write 29
	xor a
.done
	pop hl
	pop de
	pop bc
	ret

; Unpack 7 bits from bit 7 of [HL..HL+6] (MSB first) into A (0..127), advancing HL by 7.
.unpack7_hi
	xor a
	ld d, 7
.u7_loop
	sla a
	bit 7, [hl]
	jr z, .u7_zero
	inc a
.u7_zero
	inc hl
	dec d
	jr nz, .u7_loop
	ret

; Validation-only fast path (for StorageScanPool):
; Checks pointer, CRC16-CCITT, reserved bit 7 of byte 42, BallIdx < 16, UnownForm < 26.
; Writes ONLY the 5 identity words to HL+47..56 without unpacking bytes 0..44 or text.
; Preserves BC, DE, HL. Returns A=0/nc on success, A=err/c on failure.
PackedPC45_ValidateStaged::
	push bc
	push de
	push hl
	call PackedPC45_CheckPointer
	jmp c, .done
	call PackedPC45_CheckPacked
	jmp c, .done
	; Extract Species = ((b25[7] << 8) | b0) + 1 -> 47..48
	pc45_read 25
	rlca
	and 1
	ld d, a
	ld a, [hl]
	add 1
	ld e, a
	ld a, d
	adc 0
	ld b, a ; preserve HIGH(species) across pc45_write 47
	ld a, e
	pc45_write 47
	ld a, b
	pc45_write 48
	; Extract 4 Move words -> 49..56
	pc45_read 2
	pc45_write 49
	pc45_read 16
	and $0f
	pc45_write 50
	pc45_read 3
	pc45_write 51
	pc45_read 16
	swap a
	and $0f
	pc45_write 52
	pc45_read 4
	pc45_write 53
	pc45_read 17
	and $0f
	pc45_write 54
	pc45_read 5
	pc45_write 55
	pc45_read 17
	swap a
	and $0f
	pc45_write 56
	xor a
.done
	pop hl
	pop de
	pop bc
	ret

; 16-entry legal CaughtBall item table (index 0 = unset, 1..15 = CaughtBallTiles).
PackedPC45_BallTable:
	db 0
	db POKE_BALL
	db GREAT_BALL
	db ULTRA_BALL
	db MASTER_BALL
	db LEVEL_BALL
	db LURE_BALL
	db MOON_BALL
	db FRIEND_BALL
	db FAST_BALL
	db HEAVY_BALL
	db LOVE_BALL
	db PARK_BALL
	db SHINY_BALL
	db PREMIER_BALL
	db GAUNTLET_BALL
assert @ - PackedPC45_BallTable == PC45_BALL_COUNT

; 256-byte aligned CRC16-CCITT-FALSE lookup tables (high byte plane, then low byte plane).
IF DEF(STORAGE_FIXED_SECTION)
	ds (-@) & $ff, 0
ELSE
	ALIGN 8
ENDC
PackedPC45_CRC16TableHi:
FOR pc45_i, 0, 256
	DEF pc45_c = pc45_i << 8
	REPT 8
		IF pc45_c & $8000
			REDEF pc45_c = ((pc45_c << 1) ^ $1021) & $ffff
		ELSE
			REDEF pc45_c = (pc45_c << 1) & $ffff
		ENDC
	ENDR
	db (pc45_c >> 8) & $ff
	PURGE pc45_c
ENDR
PackedPC45_CRC16TableLo:
FOR pc45_i, 0, 256
	DEF pc45_c = pc45_i << 8
	REPT 8
		IF pc45_c & $8000
			REDEF pc45_c = ((pc45_c << 1) ^ $1021) & $ffff
		ELSE
			REDEF pc45_c = (pc45_c << 1) & $ffff
		ENDC
	ENDR
	db pc45_c & $ff
	PURGE pc45_c
ENDR

PackedPC45_End::

PURGE pc45_read, pc45_write
