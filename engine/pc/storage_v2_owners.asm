; Offset compatibility for existing semantic owner readers. Inputs retain
; their historical offsets; the selected bank belongs to the relevant Core
; or TF domain, supplied explicitly by the adapter. BC/DE preserved.
StorageV2_OwnerOffsetPointer:
	push de
	ld a, e
	sub LOW($132d)
	ld a, d
	sbc HIGH($132d)
	jr c, .core_prefix
	ld a, e
	sub LOW($16a5)
	ld a, d
	sbc HIGH($16a5)
	jr nc, .core_suffix
	ld hl, (V2_TF_HDR_SIZE - $132d) & $ffff
	add hl, de
	ld d, h
	ld e, l
	ld hl, sV2TFImageA
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	and a
	jr nz, .add
	ld hl, sV2TFImageB
	jr .add
.core_prefix
	ld a, e
	sub LOW($102c)
	ld a, d
	sbc HIGH($102c)
	jr nc, .mail
	ld a, e
	sub LOW($d17)
	ld a, d
	sbc HIGH($d17)
	ld hl, -7 ; options removed before Game/RNG/palettes/bag cursors
	jr c, .core_delta
	ld hl, -9 ; Options5/check also moved before stash/directory
	jr .core_delta
.mail
	ld hl, sV2CoreImageADirectory - sV2CoreImageA + V2_DIR_SIZE - $102c
	jr .core_delta
.core_suffix
	ld hl, sV2CoreImageAHall - sV2CoreImageA - $16a5
.core_delta
	add hl, de
	ld d, h
	ld e, l
	call StorageImageBase
.add
	add hl, de
	pop de
	ret

; One intended CRC stream for all 354 palette bytes, not one shift per byte.
; Source keys/payload are frozen in WRAM5; unused entries are canonical zeros.
StorageV2_CapturePalettes:
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	ld a, [wMonPalOverrideCount]
	cp 33
	jmp nc, StorageReferenceFailure
	newfarcall StorageV2_CoreOverlayBegin
	ret c
	ld a, [wMonPalOverrideCount]
	ld [V2_STAGE], a
	ld a, SAVE_CHECK_VALUE_1
	ld [V2_STAGE + 1], a
	ld de, $ba1
	call StorageOffsetPointer
	ld bc, 2
	call StorageV2_CoreWriteStaged
	ret c
	xor a
	ld [STORAGE_OWNER_INDEX], a
.entry
	ld a, [STORAGE_OWNER_INDEX]
	ld b, a
	ld a, [wMonPalOverrideCount]
	cp b
	jr z, .unused
	jr c, .unused
	ld a, b
	add a
	ld e, a
	ld d, 0
	ld hl, wMonPalOverrideIndexKeys
	add hl, de
	ld a, [hli]
	ld [V2_STAGE], a
	ld a, [hl]
	ld [V2_STAGE + 1], a
	ld a, [STORAGE_OWNER_INDEX]
	ld hl, wMonPalOverrideEntries + 1
	ld bc, 10
	call AddNTimes
	ld de, V2_STAGE + 2
	ld b, 9
.payload
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .payload
	jr .write
.unused
	ld hl, V2_STAGE
	ld b, 11
	xor a
.zero
	ld [hli], a
	dec b
	jr nz, .zero
.write
	call StoragePalettePointer
	ld bc, 11
	call StorageV2_CoreWriteStaged
	ret c
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 32
	jr nz, .entry
	ld bc, V2_CORE_IMAGE_SIZE - (sV2CoreImageAPalettes - sV2CoreImageA) - 354
	newfarcall StorageV2_CoreOverlayFinish
	ld a, [STORAGE_TARGET]
	jr StorageCheckPalettes
