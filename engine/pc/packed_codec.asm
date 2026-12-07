; Dormant, allocation-free PC wire codec. No production caller.
; HL = caller-owned 58-byte staging record in one WRAM window.
; 0..46 = savemon metadata with raw reversible name characters.
; 47..56 = species + four move words (LE), 57 = egg boolean.
; Pack ignores identity lows/padding. Byte 29 must be the species low
; for a normal mon or EGG for an egg, consistent with byte 57.
; This explicit staging tag is never interpreted as a runtime handle.
; Unpack verifies first, emits words/egg, clears padding, restores the tag.
; A = 0 / carry clear on success. A = error / carry set on failure.
; BC/DE/HL, all banks, IE and IME preserved. No SRAM access, GC or allocation.
; Failure leaves the complete staging record unchanged. Caller owns its lifetime.
; Bounds validation is separate from ROM roster membership at integration.
DEF PC_CODEC_LENGTH EQU 58
DEF PC_CODEC_SPECIES_LIMIT EQU 512
DEF PC_CODEC_MOVE_LIMIT EQU $fff
assert SAVEMON_STRUCT_LENGTH == 47
assert SAVEMON_ALTSPECIES == 29
assert SAVEMON_NICKNAME == 30
assert SAVEMON_OT == 40
assert SAVEMON_CAUGHTBALL == 17
assert SAVEMON_UNOWN_FORM == 20
assert NUM_BOXES == 16 && MONS_PER_BOX == 20 && MONDB_ENTRIES == 174
assert NUM_POKEMON <= PC_CODEC_SPECIES_LIMIT
assert NUM_ATTACKS <= PC_CODEC_MOVE_LIMIT

MACRO pc_codec_read
	push hl
	ld de, \1
	add hl, de
	ld a, [hl]
	pop hl
ENDM
MACRO pc_codec_write
	push hl
	ld de, \1
	add hl, de
	ld [hl], a
	pop hl
ENDM

PackedPC_Encode::
	push bc
	push de
	push hl
	call PackedPC_CheckPointer
	jr c, .done
	call PackedPC_CheckWords
	jr c, .done
	pc_codec_read 57
	cp 2
	jr c, .egg_ok
	ld a, 3
	scf
	jr .done
.egg_ok
	ld b, a
	pc_codec_read 47
	ld c, a
	ld a, b
	and a
	jr z, .normal
	ld c, EGG
.normal
	pc_codec_read 29
	cp c
	jr z, .tag_ok
	ld a, 7
	scf
	jr .done
.tag_ok
	; Validate every raw name byte before any mutation.
	push hl
	ld de, 30
	add hl, de
	ld b, 17
.text
	ld a, [hli]
	cp $00
	jr z, .next
	cp $50
	jr z, .next
	cp $7f
	jr z, .next
	cp $80
	jr c, .bad_text
	cp $c6
	jr c, .next
	cp $c9
	jr c, .bad_text
.next
	dec b
	jr nz, .text
	pop hl
	call PackedPC_DoEncode
	xor a
.done
	pop hl
	pop de
	pop bc
	ret
.bad_text
	pop hl
	ld a, 4
	scf
	jr .done

PackedPC_CheckPointer:
	ld a, h
	cp $c0
	jr c, .bad
	cp $e0
	jr nc, .bad
	and $f
	cp $f
	jr nz, .ok
	ld a, l
	cp $100 - PC_CODEC_LENGTH + 1
	jr nc, .bad
.ok
	and a
	ret
.bad
	ld a, 1
	scf
	ret

PackedPC_CheckWords:
	pc_codec_read 48
	cp 2
	jr c, .species_nonzero
	jr nz, .bad
	pc_codec_read 47
	and a
	jr nz, .bad
	jr .moves
.species_nonzero
	ld b, a
	pc_codec_read 47
	or b
	jr z, .bad
.moves
	push hl
	ld de, 50
	add hl, de
	ld b, 4
.loop
	ld a, [hli]
	cp $10
	jr nc, .bad_pop
	inc hl
	dec b
	jr nz, .loop
	pop hl
	and a
	ret
.bad_pop
	pop hl
.bad
	ld a, 2
	scf
	ret

PackedPC_DoEncode:
	pc_codec_read 47
	pc_codec_write 0
	pc_codec_read 49
	pc_codec_write 2
	pc_codec_read 51
	pc_codec_write 3
	pc_codec_read 53
	pc_codec_write 4
	pc_codec_read 55
	pc_codec_write 5
	pc_codec_read 52
	swap a
	ld b, a
	pc_codec_read 50
	or b
	pc_codec_write 18
	pc_codec_read 56
	swap a
	ld b, a
	pc_codec_read 54
	or b
	pc_codec_write 19
	pc_codec_read 57
	swap a
	ld b, a
	pc_codec_read 48
	or b
	pc_codec_write 29
	push hl
	ld de, 30
	add hl, de
	ld b, 17
.text
	ld a, [hl]
	cp $7f
	jr nz, .at
	ld a, $c6
	jr .store
.at
	cp $50
	jr nz, .start
	ld a, $c7
	jr .store
.start
	and a
	jr nz, .store
	ld a, $c8
.store
	and $7f
	ld [hli], a
	dec b
	jr nz, .text
	pop hl
	call PackedPC_Checksum
	; DE = weighted sum. Store MSB first in the 17 character high bits.
	push hl
	ld bc, 30
	add hl, bc
	ld b, 17
.bits
	ld a, [hl]
	sla e
	rl d
	jr nc, .zero
	or $80
.zero
	ld [hli], a
	dec b
	jr nz, .bits
	pop hl
	ret

; Same seed/weight sequence as ChecksumBufferMon. Read-only.
; First 30 weights 1..30, text weights 32..48, text bit 7 excluded.
PackedPC_Checksum:
	push hl
	ld d, h
	ld e, l
	ld hl, 127
	ld b, 0
	ld c, 1
.loop
	ld a, [de]
	inc de
	push de
	ld e, a
	ld d, 0
	ld a, c
	cp 32
	jr c, .sum
	res 7, e
.sum
	push bc
	ld b, a
IF DEF(STORAGE_FAST_CHECKSUM)
	; Same exact weighted sum; six bits cover every weight (1..48).
	; Keep the reviewed release bytes unchanged until storage cutover.
	cp 16
	jr c, .add
FOR pc_sum_bit, 0, 6
	srl b
	jr nc, .skip_sum{d:pc_sum_bit}
	add hl, de
.skip_sum{d:pc_sum_bit}
	IF pc_sum_bit < 5
		sla e
		rl d
	ENDC
ENDR
	jr .summed
ENDC
.add
	add hl, de
	dec b
	jr nz, .add
IF DEF(STORAGE_FAST_CHECKSUM)
.summed
ENDC
	pop bc
	pop de
	inc c
	ld a, c
	cp 31
	jr nz, .limit
	inc c
.limit
	cp 49
	jr nz, .loop
	ld d, h
	ld e, l
	pop hl
	ret

PackedPC_Decode::
	push bc
	push de
	push hl
	call PackedPC_CheckPointer
	jmp c, .done
	call PackedPC_Checksum
	push hl
	ld bc, 30
	add hl, bc
	ld b, 17
.bits
	ld a, [hli]
	and $80
	sla e
	rl d
	ld c, 0
	jr nc, .zero
	ld c, $80
.zero
	cp c
	jmp nz, .checksum_bad
	dec b
	jr nz, .bits
	pop hl
	pc_codec_read 29
	and $e0
	jmp nz, .format_bad
	; Validate species bounds without touching caller's word output.
	pc_codec_read 29
	and $f
	cp 2
	jr c, .nonzero
	jmp nz, .index_bad
	pc_codec_read 0
	and a
	jmp nz, .index_bad
	jr .valid
.nonzero
	ld b, a
	pc_codec_read 0
	or b
	jmp z, .index_bad
.valid
	pc_codec_read 0
	pc_codec_write 47
	pc_codec_read 29
	and $f
	pc_codec_write 48
	pc_codec_read 2
	pc_codec_write 49
	pc_codec_read 18
	and $f
	pc_codec_write 50
	pc_codec_read 3
	pc_codec_write 51
	pc_codec_read 18
	swap a
	and $f
	pc_codec_write 52
	pc_codec_read 4
	pc_codec_write 53
	pc_codec_read 19
	and $f
	pc_codec_write 54
	pc_codec_read 5
	pc_codec_write 55
	pc_codec_read 19
	swap a
	and $f
	pc_codec_write 56
	pc_codec_read 29
	swap a
	and 1
	pc_codec_write 57
	ld b, a
	pc_codec_read 0
	ld c, a
	ld a, b
	and a
	jr z, .normal
	ld c, EGG
.normal
	ld a, c
	pc_codec_write 29
	xor a
	pc_codec_write 18
	pc_codec_write 19
	push hl
	ld de, 30
	add hl, de
	ld b, 17
.text
	ld a, [hl]
	or $80
	cp $c6
	jr nz, .at
	ld a, $7f
	jr .store
.at
	cp $c7
	jr nz, .start
	ld a, $50
	jr .store
.start
	cp $c8
	jr nz, .store
	xor a
.store
	ld [hli], a
	dec b
	jr nz, .text
	pop hl
	xor a
.done
	pop hl
	pop de
	pop bc
	ret
.checksum_bad
	pop hl
	ld a, 5
	scf
	jr .done
.format_bad
	ld a, 6
	scf
	jr .done
.index_bad
	ld a, 2
	scf
	jr .done

PURGE pc_codec_read, pc_codec_write
