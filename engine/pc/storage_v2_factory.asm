; Snapshot writer for a frozen D2 callback. The callback initializes one
; zero-init XOR CRC stream before the header and finishes it after names.
; Codec operations and identity lookups between chunks never use CRC32.
; HL=absolute destination, BC=1..64 bytes intended in STAGE. Preserve BC/DE/HL.
StorageV2_FactoryWriteStaged:
	ld a, b
	and a
	jr nz, .bad
	ld a, c
	and a
	jr z, .bad
	cp 65
	jr nc, .bad
	push bc
	push de
	push hl
	ld d, h
	ld e, l
	call StorageV2_FactoryOffsetFromDE
	push bc
	push de
	ld a, c
	cp 33
	jr c, .first
	ld c, 32
.first
	newfarcall StorageV2_TFOverlayChunk
	pop de
	pop bc
	jr c, .done
	ld a, c
	cp 33
	jr c, .success
	sub 32
	ld c, a
	push bc
	push de
	ld hl, V2_STAGE + 32
	ld de, V2_STAGE
	ld b, c
.second_stage
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .second_stage
	pop de
	pop bc
	ld hl, 32
	add hl, de
	ld d, h
	ld e, l
	newfarcall StorageV2_TFOverlayChunk
	jr c, .done
.success
	xor a
.done
	pop hl
	pop de
	pop bc
	ret
.bad
	ld a, V2_ERR_BAD_SLOT
	scf
	ret

; DE absolute D2 address -> image-relative offset. Preserve BC/HL.
StorageV2_FactoryOffsetFromDE:
	push hl
	ld hl, sV2TFImageA
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	and a
	jr nz, .base
	ld hl, sV2TFImageB
.base
	ld a, e
	sub l
	ld e, a
	ld a, d
	sbc h
	ld d, a
	pop hl
	ret
