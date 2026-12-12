; V2-only four-register CRC32 update. IEEE reflected polynomial and table layout
; are unchanged. BC/DE hold all four CRC bytes; HL holds the source pointer.
; A source-pointer push/pop makes HL available for table lookup without per-byte
; CRC loads/stores. Chunk count and tail length live on the existing stack.
; No new RAM, interrupt mask, SRAM/ROM bank change, or checksum semantics.

MACRO storage_v2_crc32_step
	ld a, [hli]
	push hl
	xor b
	ld l, a
	ld h, HIGH(StorageCRC32Table)
	ld a, c
	xor [hl]
	ld b, a
	inc h
	ld a, d
	xor [hl]
	ld c, a
	inc h
	ld a, e
	xor [hl]
	ld d, a
	inc h
	ld e, [hl]
	pop hl
ENDM

MACRO storage_v2_crc32_update
\1::
	ld a, b
	or c
	ret z
	push hl ; original source pointer (discarded on return)
	ld a, c
	and (\2 - 1)
	push af ; tail byte count
	ld a, c
	swap a
	and $0f
	ld l, a
	ld a, b
	swap a
	ld h, a
	and $f0
	or l
	ld l, a
	ld a, h
	and $0f
	ld h, a ; HL = BC / 16
IF \2 == 32
	srl h
	rr l
ENDC
	push hl ; mutable chunk count
	ld a, h
	or l
	push af ; whether any complete chunks exist
	ld hl, sp + 6
	ld a, [hli]
	ld h, [hl]
	ld l, a ; restore original source without removing stack bookkeeping
	ld a, [STORAGE_CRC]
	ld b, a
	ld a, [STORAGE_CRC + 1]
	ld c, a
	ld a, [STORAGE_CRC + 2]
	ld d, a
	ld a, [STORAGE_CRC + 3]
	ld e, a
	pop af
	jmp z, .tail_check
.chunks
REPT \2
	storage_v2_crc32_step
ENDR
	push hl
	ld hl, sp + 2 ; decrement chunk count without disturbing CRC or source
	ld a, [hl]
	sub 1
	ld [hli], a
	ld a, [hl]
	sbc 0
	ld [hld], a
	or [hl]
	pop hl
	jmp nz, .chunks
.tail_check
	inc sp
	inc sp ; discard exhausted (or zero) chunk count
	pop af
	and a
	jr z, .done
.tail_loop
	push af
	storage_v2_crc32_step
	pop af
	dec a
	jr nz, .tail_loop
.done
	inc sp
	inc sp ; discard original source pointer
	ld a, b
	ld [STORAGE_CRC], a
	ld a, c
	ld [STORAGE_CRC + 1], a
	ld a, d
	ld [STORAGE_CRC + 2], a
	ld a, e
	ld [STORAGE_CRC + 3], a
	ld bc, 0
	ret
ENDM

; Long streams amortise stack bookkeeping over 32 bytes. Keep the 16-byte
; kernel for short updates so options/metadata paths do not pay a long tail.
StorageCRC32Update::
	ld a, b
	or c
	ret z
	ld a, b
	and a
	jr nz, StorageCRC32UpdateLarge
	ld a, c
	cp 32
	jmp c, StorageCRC32UpdateSmall
	; fall through
	storage_v2_crc32_update StorageCRC32UpdateLarge, 32
	storage_v2_crc32_update StorageCRC32UpdateSmall, 16
