; Explicit consistency groups. Unchanged fields originate in the selected
; serialized image through BeginTransaction, never incidental live WRAM.
StorageCaptureOptions::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	; Switching clock mode makes the staged fake clock/status part of this
	; group. Other option saves retain the selected serialized clock/PRNG.
	ld hl, wOptions5
	call StorageReadLiveByte
	ld b, a
	ld de, $d15
	call StorageOffsetPointer
	ld a, [hl]
	xor b
	and 1 << NO_RTC
	ld [STORAGE_GAME_CONTEXT], a
	xor a
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageExtraSpans
	ld a, 1
	call StorageTransferExtraSpans
	xor a
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageExtraSpans + 3 * 7
	ld a, 1
	call StorageTransferExtraSpans
	ld de, $20
	call StorageOffsetPointer
.write_options
	res NO_TEXT_SCROLL, [hl]
	ld de, $d15
	call StorageOffsetPointer
	ld a, [hli]
	xor OPTIONS5_CHECK
.write_options5
	ld [hl], a
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	ret z
	ld a, [STORAGE_TARGET]
	jr StorageCaptureClock

StorageCaptureClockAndRandom::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	xor a
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageExtraSpans + 7
	ld a, 1
	call StorageTransferExtraSpans
	ld a, [STORAGE_TARGET]
StorageCaptureClock::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	xor a
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageExtraSpans + 5 * 7
	ld a, 1
	call StorageTransferExtraSpans
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, [sStorageRTC]
	ld b, a
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	ld de, $17ea
	call StorageOffsetPointer
.write_status
	ld [hl], b
	and a
	ret

StorageCaptureLinkGroup::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	xor a
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageWorkingSpans + 6 * 7
	ld a, 1
	jmp StorageTransferWorkingSpans

; Inventory and original Gauntlet stash are one consistency group.
; Item IDs/quantities retain their byte format, including all TM/HM counts.
StorageCaptureInventoryGroup::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	ld hl, wTMsHMs
	call StorageGamePointer
	ld d, h
	ld e, l
	ld hl, wTMsHMs
	ld bc, GG_BAG_LENGTH
.bag
	call StorageReadLiveByte
.write_bag
	ld [de], a
	inc de
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .bag
	xor a
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageExtraSpans + 4 * 7
	ld a, 1
	call StorageTransferExtraSpans
	xor a
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageExtraSpans + 2 * 7
	ld a, 1
	call StorageTransferExtraSpans
	ld de, $d03
	call StorageOffsetPointer
.write_cursor_check
	ld [hl], SAVE_CHECK_VALUE_1
	and a
	ret

; Pair durable reward/challenge state with its resulting items/points.
; The live rental party is never captured as the saved player party.
StorageCaptureTowerRewardGroup::
	call StorageCaptureTowerFactoryGroup
	ret c
	ld a, [STORAGE_TARGET]
	call StorageCaptureInventoryGroup
	ret c
	ld hl, wBattlePoints
	call StorageReadLiveByte
	ld b, a
	call StorageGamePointer
.write_points
	ld [hl], b
	and a
	ret

; Canonical six-member templates + all menu controls + Tower state/history.
; The player game, PC, mail, inventory and Hall remain serialized source.
StorageCaptureTowerFactoryGroup::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	xor a
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageWorkingSpans + 2 * 7
	ld a, 4
	call StorageTransferWorkingSpans
	ld a, [STORAGE_TARGET]
	jmp StorageCaptureClockAndRandom

; Pair Tower/Factory state with current options for atomic quick-save & quit.
StorageCaptureTowerFactoryOptionsGroup::
	call StorageCaptureTowerFactoryGroup
	ret c
	ld a, [STORAGE_TARGET]
	jmp StorageCaptureOptions

; Link-trade local transaction: Pokemon block, its high fields and both
; flag sets, mail, staged clock and PRNG. Player/map bytes (including the
; independent Pokepic scalar) are retained from the immutable source.
; B species mode, C hidden context. Source must be a complete committed
; peer image; this group cannot be used to initialize an empty cartridge.
StorageCapturePokemonMailGroup::
	call StorageSelectImage
	ret c
	call StorageRequireInvalidImage
	ret c
	ld a, [STORAGE_TARGET]
	push af
	push bc
	xor 1
	call StorageCheckImage
	pop bc
	jr c, .bad_source
	pop af
	call StorageCaptureGame
	ret c
	; Preserve seen64 + high55 while restoring all other player/map bytes.
	ld hl, $27
	ld bc, STORAGE_GAME_SEEN - wPlayerData
	call .copy_source_span
	ld hl, $27 + $dbfc - wPlayerData
	ld bc, wPartyCount - $dbfc
	call .copy_source_span
	; High54 belongs with the saved Pokepic low, outside PokemonData.
	ld hl, $27 + STORAGE_GAME_HIGHS + 54 - wPlayerData
	ld bc, 1
	call .copy_source_span
	xor a
	ld [STORAGE_STAGE + 9], a
	ld hl, StorageWorkingSpans + 7
	ld a, 1
	call StorageTransferWorkingSpans
	ld a, [STORAGE_TARGET]
	jmp StorageCaptureClockAndRandom
.bad_source
	pop af
	scf
	ret
.copy_source_span
	push hl
	ld d, h
	ld e, l
	call StorageOffsetPointer
	pop de ; DE image-relative source offset
	push hl
	ld a, [STORAGE_TARGET]
	and a
	ld hl, $a600
	jr nz, .source_base
	ld hl, $a000
.source_base
	add hl, de
	pop de ; DE target, HL source
.byte
	ld a, [STORAGE_TARGET]
	xor 1
	ld [MBC3SRamBank], a
	ld a, [hli]
	push af
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	pop af
.write
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .byte
	ret
