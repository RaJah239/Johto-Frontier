; Used in most mandatory long texts, returns the result of the 'bit' operation,
; which determines if the dialogue option is set to Normal (z=0) or Minimum (z=1)
CheckDialogueMode::
	ld a, [wOptions2]
	bit MINIMAL_DIALOGUE, a
	ret

CheckStatusText::
	ld a, [wOptions3]
	bit STATUS_TEXT, a
	ret

CheckIntrosOutros::
	ld a, [wOptions4]
	bit INTRO_OUTROS, a
	ret

CheckNicknaming::
	ld a, [wOptions4]
	bit NICKNAMING, a
	ret

GetCurrentMon::
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonHP
	ld a, [wBattleMonSpecies]
	ret z
	ld hl, wEnemyMonHP
	ld a, [wEnemyMonSpecies]
	ret

GetOpposingMon::
    ldh a, [hBattleTurn]
	and a
	ld a, [wBattleMonSpecies]
	ret nz
	ld a, [wEnemyMonSpecies]
    ret

; This converts values out of 256 into a value
; out of 100. It achieves this by multiplying
; the value by 100 and dividing it by 256.
ConvertPercentages::

	; Overwrite the "hl" register.
	ld l, a
	ld h, 0
	push af

	; Multiplies the value of the "hl" register by 3.
	add hl, hl
	add a, l
	ld l, a
	adc h
	sub l
	ld h, a

	; Multiplies the value of the "hl" register
	; by 8. The value of the "hl" register
	; is now 24 times its original value.
	add hl, hl
	add hl, hl
	add hl, hl

	; Add the original value of the "hl" value to itself,
	; making it 25 times its original value.
	pop af
	add a, l
	ld l, a
	adc h
	sbc l
	ld h, a

	; Multiply the value of the "hl" register by
	; 4, making it 100 times its original value.
	add hl, hl
	add hl, hl

	; Set the "l" register to 0.5, otherwise the rounded
	; value may be lower than expected. Round the
	; high byte to nearest and drop the low byte.
	ld l, 0.5
	sla l
	sbc a
	and 1
	add a, h
	ret

StackJumpTable::
	pop hl
	push de
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	pop de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

ShowDefensiveAbilityBanner::
; Popup b:de over the target's HUD. Carry if Neutralizing Gas suppresses
; the ability (its popup shows instead).
	ldh a, [hBattleTurn]
	xor 1
	ld c, a
	; b = bank of text
	; de = text pointer
	farcall ShowAbilityPopup
	ret c
	ld a, [wOptions4]
	bit ABILITY_BANNERS, a
	ret z ; (nc)
	ld c, 30
	call DelayFrames
	and a
	ret

; =================================
; === Ability: Neutralizing Gas ===
; =================================
; (engine/abilities/neutralizing_gas.asm)

IsSideSuppressed::
; Carry if side a's (0: player, 1: enemy) mon has its ability suppressed by
; the other mon's Neutralizing Gas (while that mon is still standing).
; Preserves a, bc, de, hl. Only the carry flag is meaningful.
	push bc
	ld c, a
	ld a, [wNeutralizingGas]
	and a
	jr z, .no ; no Neutralizing Gas out (the usual case)
	ld b, a
	ld a, [wBattleMode]
	and a
	jr z, .no
	push hl
	ld a, c
	and a
	jr nz, .enemy
	bit 0, b
	jr z, .no_hl
	ld hl, wEnemyMonHP
	jr .check_hp
.enemy
	bit 1, b
	jr z, .no_hl
	ld hl, wBattleMonHP
.check_hp
	ld a, [hli]
	or [hl]
	pop hl
	jr z, .no
	ld a, c
	scf
	pop bc
	ret

.no_hl
	pop hl
.no
	ld a, c
	and a
	pop bc
	ret

IsSpeciesSuppressed::
; Carry if species a is the mon out on a side whose ability is suppressed by
; Neutralizing Gas. Preserves a, bc, de, hl. Only the carry flag is meaningful.
	push bc
	ld c, a
	ld a, [wNeutralizingGas]
	and a
	jr z, .no ; no Neutralizing Gas out (the usual case)
	ld a, [wBattleMonSpecies]
	cp c
	ld a, 0
	jr z, .side
	ld a, [wEnemyMonSpecies]
	cp c
	jr nz, .no
	ld a, 1
.side
	call IsSideSuppressed
	ld a, c
	pop bc
	ret
.no
	ld a, c
	and a
	pop bc
	ret

IsInAbilityList::
; IsInByteArray for an ability's species list: no match for a mon whose
; ability Neutralizing Gas suppresses.
	call IsSpeciesSuppressed
IF DEF(DYNAMIC_SPECIES)
	jr nc, IsLiveInListROM0
	and a
	ret
ELSE
	jmp nc, IsInByteArray
	and a
	ret
ENDC

IsInAbilityListNG::
; IsInAbilityList where the ability would act right now: if it's in list hl
; but suppressed, Neutralizing Gas's popup shows (over the other side).
	call IsSpeciesSuppressed
IF DEF(DYNAMIC_SPECIES)
	jr nc, IsLiveInListROM0
	push hl
	push de
	push bc
	push af ; the live species survives the list scan
	call IsLiveInListROM0
	pop bc ; B = the live species; pop keeps the carry
	jr nc, .done
	ld a, [wBattleMonSpecies]
	cp b
ELSE
	jmp nc, IsInByteArray
	push hl
	push de
	push bc
	call IsInByteArray
	jr nc, .done
	; the suppressed mon's side: its popup is swapped for Neutralizing Gas's
	ld c, a
	ld a, [wBattleMonSpecies]
	cp c
ENDC
	ld c, 0
	jr z, .got_side
	inc c
.got_side
	ld b, BANK(NeutralizingGasPopupText)
	ld de, NeutralizingGasPopupText
	farcall ShowAbilityPopup
.done
	pop bc
	pop de
	pop hl
	and a
	ret

IF DEF(DYNAMIC_SPECIES)
; Fast ROM0 resolver for is_live_in_list / IsInAbilityList / IsInAbilityListNG.
; In: A = live species handle, HL = byte list in caller's ROM bank ([hROMBank]).
; Out: carry set if member (ordinary static ID in HL or extended word in
; ExtendedSpeciesLists), carry clear otherwise. Clobbers A, BC, DE, HL.
IsLiveInListROM0::
	dec a ; 0 -> $ff, 1..MON_TABLE_ENTRIES -> 0..99, EGG/$fd..$ff -> >= 100
	cp MON_TABLE_ENTRIES
	ret nc ; carry clear: 0, Egg, or out-of-range handle
	ld c, a
	push hl
	ldh a, [rIE]
	ld d, a
	xor a
	ldh [rIE], a
	ld b, a ; B = 0
	ldh a, [rSVBK]
	ld e, a
	ld a, BANK(wIndexActiveTables)
	ldh [rSVBK], a
	assert wIndexCollectionGuard == wIndexActiveTables + 1
	ld hl, wIndexActiveTables
	ld a, [hli]
	cp INDEX_TABLES_READY
	jr nz, .fail
	ld a, [hl]
	and a
	jr nz, .fail
	assert MON_TABLE_ENTRIES <= 127
	assert HIGH(wPokemonIndexTableEntries) == HIGH(wPokemonIndexTableEntriesEnd - 1)
	ld a, c
	add a
	add LOW(wPokemonIndexTableEntries)
	ld l, a
	ld h, HIGH(wPokemonIndexTableEntries)
	ld a, [hli]
	ld c, a
	ld b, [hl]
.restore
	ld a, e
	ldh [rSVBK], a
	ld a, d
	ldh [rIE], a
	pop hl
	ld a, b
	and a
	jr nz, .extended
	ld a, c
	and a
	ret z ; carry clear: unbound/freed slot or unavailable table
	cp NUM_POKEMON + 1
	jr nc, .extended
	jmp IsInByteArray
.fail
	ld c, b ; BC = 0
	jr .restore
.extended
	ldh a, [hROMBank]
	farjp IsExtendedWordInList
ENDC
