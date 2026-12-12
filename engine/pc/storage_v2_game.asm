; Game owner adapter for the split-domain build. Reuses the established
; frozen-owner validation/load logic, with intended-byte draft overlays.
; Scratch lives outside persistent V2 selectors/allocator state/witnesses.
IF !DEF(STORAGE_STAGE)
DEF STORAGE_STAGE EQU V2_STAGE
ENDC
assert STORAGE_STAGE == V2_STAGE
DEF STORAGE_TARGET EQUS "wStorageSessionBank"
DEF STORAGE_OWNER_MODE EQUS "wStorageSessionMagic"

; HL=absolute selected Core draft address, A=intended byte. Preserve BC/DE/HL.
; Skip unchanged bytes; corrupted old draft data still cannot change the
; independently derived expected body CRC into a checksum of arbitrary SRAM.
StorageV2_GameWriteByte:
	cp [hl]
	ret z
	push bc
	push de
	push hl
	ld [V2_STAGE], a
	push hl
	call StorageImageBase
	pop de
	ld a, e
	sub l
	ld e, a
	ld a, d
	sbc h
	ld d, a ; image-relative offset
	push de
	ld a, LOW(V2_CORE_IMAGE_SIZE - 1)
	sub e
	ld c, a
	ld a, HIGH(V2_CORE_IMAGE_SIZE - 1)
	sbc d
	ld b, a
	push bc ; trailing body bytes
	newfarcall StorageV2_CoreOverlayBegin
	pop bc
	pop de
	jr c, .done
	push bc
	ld bc, 1
	newfarcall StorageV2_CoreOverlayChunk
	pop bc
	jr c, .done
	newfarcall StorageV2_CoreOverlayFinish
.done
	pop hl
	pop de
	pop bc
	ret

StorageReadLiveByte:
	push bc
	ld a, 1
	ldh [rSVBK], a
	ld a, [hl]
	ld b, a
	ld a, 5
	ldh [rSVBK], a
	ld a, b
	pop bc
	ret

StorageReferenceFailure:
	ld a, V2_ERR_DOMAIN_CORRUPT
	scf
	ret
