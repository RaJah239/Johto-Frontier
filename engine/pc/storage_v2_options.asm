; D1 owner/coordinator. SRAM enabled and WRAM5 required throughout. Never
; cold-load the PC to save options: W, its witness and D2/D3 selectors survive.
; All writing entries perform schema refusal before the first SRAM mutation.

; Admit both complete D1 envelopes and their semantic bodies, then select the
; newest supported generation (modular ordering, deterministic A on equality).
StorageV2_AdmitOptions::
	newfarcall StorageV2_CheckSchemaCompatibility
	ret c
	xor a
	ld [V2_DOM_D1_SEL], a
	newfarcall StorageV2_ValidateD1
	jr c, .a_bad
	xor a
	call StorageV2_CheckOptionsBody
	jr c, .a_bad
	ld hl, V2_DOM_D1_SEL
	set 0, [hl]
.a_bad
	ld a, 1
	newfarcall StorageV2_ValidateD1
	jr c, .b_bad
	ld a, 1
	call StorageV2_CheckOptionsBody
	jr c, .b_bad
	ld hl, V2_DOM_D1_SEL
	set 1, [hl]
.b_bad
	ld a, [V2_DOM_D1_SEL]
	and 3
	jr z, .missing
	cp 1
	jr z, .done
	cp 2
	jr z, .pick_b
	xor a
	ld [MBC3SRamBank], a
	ld hl, sV2OptImageA + 6
	ld de, sV2OptImageB + 6
	newfarcall StorageV2_CompareU32Mod
	jr nc, .done
.pick_b
	ld hl, V2_DOM_D1_SEL
	set 7, [hl]
.done
	ld a, 1
	ld [MBC3SRamBank], a
	xor a
	ret
.missing
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, V2_ERR_NO_VALID_IMAGE
	scf
	ret

; A=slot. Called only after full envelope validation. Select SRAM 0.
StorageV2_CheckOptionsBody:
	call StorageV2_OptionsBodyPointer
	bit NO_TEXT_SCROLL, [hl]
	jmp nz, StorageReferenceFailure
	ld de, 7
	add hl, de
	ld a, [hli]
	xor OPTIONS5_CHECK
	cp [hl]
	jmp nz, StorageReferenceFailure
	and a
	ret

StorageV2_OptionsBodyPointer:
	and a
	ld hl, sV2OptImageA + V2_OPT_HDR_SIZE
	jr z, .bank
	ld hl, sV2OptImageB + V2_OPT_HDR_SIZE
.bank
	xor a
	ld [MBC3SRamBank], a
	ret

; Selected body -> STAGE[0..15]. EpochLo is opaque existing metadata: inherit
; it rather than invent a new cross-domain meaning; fresh D1 initializes zero.
StorageV2_ReadOptionsBody:
	ld a, [V2_DOM_D1_SEL]
	rlca
	and 1
	call StorageV2_OptionsBodyPointer
	ld de, V2_STAGE
	ld b, V2_OPT_BODY_SIZE
.read
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .read
	ret

; A bit0=force clock capture (manual/clock save); 0=options-only. Options-only
; retains committed RTC unless the NO_RTC mode changes, matching live semantics.
StorageV2_SaveOptions::
	and 1
	push af
	call StorageV2_AdmitOptions
	jr nc, .existing
	cp V2_ERR_NO_VALID_IMAGE
	jr nz, .fail_pop
	ld hl, V2_STAGE
	ld b, V2_OPT_BODY_SIZE
	xor a
.zero
	ld [hli], a
	dec b
	jr nz, .zero
	pop af
	ld c, 1 ; first options image also captures a clock
	jr .prepare
.existing
	call StorageV2_ReadOptionsBody
	pop af
	ld c, a
.prepare
	ld hl, wOptions5
	call StorageReadLiveByte
	ld b, a
	ld a, [V2_STAGE + 7]
	xor b
	and 1 << NO_RTC
	or c
	ld c, a ; frozen decision survives live byte reads
	ld a, b
	ld [V2_STAGE + 7], a
	xor OPTIONS5_CHECK
	ld [V2_STAGE + 8], a
	ld hl, wOptions
	ld de, V2_STAGE
	ld b, 7
.options
	call StorageReadLiveByte
	ld [de], a
	inc hl
	inc de
	dec b
	jr nz, .options
	ld hl, V2_STAGE
	res NO_TEXT_SCROLL, [hl]
	ld a, c
	and a
	jr z, .commit
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, [sV2StorageRTC]
	ld [V2_STAGE + 9], a
	ld hl, hRTCDayHi
	ld de, V2_STAGE + 10
	ld b, 5
.clock
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .clock
.commit
	ld hl, V2_STAGE
	farjp StorageV2_CommitD1
.fail_pop
	pop bc ; preserve refusal A, discard force flag
	scf
	ret

; Preview loads options only. Full restore separately restores the working RTC
; and merges this boot's status flags before publishing any option bytes.
StorageV2_LoadOptions::
	xor a
	jr StorageV2_LoadOptionsClock.start
StorageV2_LoadOptionsClock::
	ld a, 1
.start
	push af
	call StorageV2_AdmitOptions
	jr c, StorageV2_SaveOptions.fail_pop
	call StorageV2_ReadOptionsBody
	pop af
	and a
	jr z, .publish
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, [sV2StorageRTC]
	and $e0
	ld hl, V2_STAGE + 9
	or [hl]
	ld [hl], a
	ld de, V2_STAGE + 9
	ld hl, sV2StorageRTC
	ld b, 6
.rtc
	ld a, [de]
	ld [hl], a
	cp [hl]
	jr nz, .write_failed
	inc hl
	inc de
	dec b
	jr nz, .rtc
.publish
	ld hl, V2_STAGE
	ld de, wOptions
	ld b, 7
.live
	ld a, [hli]
	ld c, a
	ld a, 1
	ldh [rSVBK], a
	ld a, c
	ld [de], a
	ld a, 5
	ldh [rSVBK], a
	inc de
	dec b
	jr nz, .live
	; STAGE and live options occupy different WRAM banks.
	ld a, [V2_STAGE + 7]
	ld b, a
	ld a, 1
	ldh [rSVBK], a
	ld a, b
	ld [wOptions5], a
	ld a, 5
	ldh [rSVBK], a
	ld a, 1
	ld [MBC3SRamBank], a
	xor a
	ret
.write_failed
	ld a, V2_ERR_WRITE_VERIFY
	scf
	ret
