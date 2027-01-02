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
	add l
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
	add l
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
	add h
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
	ld a, 0 ; no-optimize a = 0 (flags used)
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

IsUltimateSpecies::
; Carry if species a has Ultimate (engine/abilities/ultimate.asm). Nothing
; suppresses it. Preserves a, bc, de, hl.
	push de
	ld e, ABILITY_ULTIMATE
	call SpeciesHasAbility
	pop de
	ret

InvalidateAbilityCaches::
; Clear both active-mon ability caches (WRAMX BANK[1] must be mapped).
; Preserves af, bc, de, hl.
	push af
	push hl
	push bc
	ld hl, wPlayerAbilityCache
	ld bc, 14
	xor a
	rst ByteFill
	pop bc
	pop hl
	pop af
	ret

GetAttackerAbilityCache::
; Out: hl = active attacker's cache + 1 (cat_lo, cat_hi, ab1..ab4). Preserves bc, de.
	ldh a, [hBattleTurn]
	and a
	jr z, GetPlayerAbilityCache
	jr GetEnemyAbilityCache

GetDefenderAbilityCache::
; Out: hl = active defender's cache + 1 (cat_lo, cat_hi, ab1..ab4). Preserves bc, de.
	ldh a, [hBattleTurn]
	and a
	jr z, GetEnemyAbilityCache
	; fallthrough

GetPlayerAbilityCache::
; Out: hl = wPlayerAbilityCache + 1 (cat_lo, cat_hi, ab1..ab4). Preserves bc, de.
	ld hl, wPlayerAbilityCache
	ld a, [wBattleMonSpecies]
	cp [hl]
	jr z, .hit
	call _RefreshAbilityCache
.hit
	inc hl
	ret

GetEnemyAbilityCache::
; Out: hl = wEnemyAbilityCache + 1 (cat_lo, cat_hi, ab1..ab4). Preserves bc, de.
	ld hl, wEnemyAbilityCache
	ld a, [wEnemyMonSpecies]
	cp [hl]
	jr z, GetPlayerAbilityCache.hit
	call _RefreshAbilityCache
	inc hl
	ret

CacheHasAbility::
; In: hl = cache + 1 (cat_lo, cat_hi, ab1..ab4), e = ABILITY_* (nonzero).
; Out: carry if e is in ab1..ab4. Preserves bc, de; clobbers a, hl.
	inc hl
	inc hl ; ab1
	ld a, [hli]
	cp e
	jr z, .yes
	ld a, [hli]
	cp e
	jr z, .yes
	ld a, [hli]
	cp e
	jr z, .yes
	ld a, [hl]
	cp e
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

_RefreshAbilityCache:
; Populate 7-byte cache at hl for species ID a. Preserves bc, de, hl.
	push hl
	push bc
	push de
	ld d, h
	ld e, l
	ld [de], a
	inc de
	call GetPokemonIndexFromID
	ld a, h
	cp HIGH(NUM_POKEMON + 1)
	jr c, .in_range
	jr nz, .zero
	ld a, l
	cp LOW(NUM_POKEMON + 1)
	jr c, .in_range
.zero
	ld hl, 0
.in_range
	add hl, hl
	add hl, hl
	add hl, hl ; index * 8
	ld bc, SpeciesAbilities
	add hl, bc
	ldh a, [hROMBank]
	push af
	ld a, BANK(SpeciesAbilities)
	rst Bankswitch
	ld bc, 6 ; cat_lo, cat_hi, ab1..ab4
	rst CopyBytes
	pop af
	rst Bankswitch
	pop de
	pop bc
	pop hl
	ret

SpeciesHasActiveAbility::
; Carry if species ID a has ability e (ABILITY_*) and isn't suppressed by
; Neutralizing Gas. Preserves a, bc, de, hl.
	call IsSpeciesSuppressed
	jr nc, SpeciesHasAbility
	and a
	ret

SpeciesHasAbility::
; Carry if species ID a has ability e (ABILITY_*). Preserves a, bc, de, hl.
	push hl
	push bc
	push af
	call GetPokemonIndexFromID
	ld a, h
	cp HIGH(NUM_POKEMON + 1)
	jr c, .in_range
	jr nz, .no
	ld a, l
	cp LOW(NUM_POKEMON + 1)
	jr c, .in_range
.no
	pop af
	and a
	pop bc
	pop hl
	ret
.in_range
	add hl, hl
	add hl, hl
	add hl, hl ; index * 8
	ld bc, SpeciesAbilities + SPECIES_ABILITY_1
	add hl, bc
	ldh a, [hROMBank]
	ld c, a
	ld a, BANK(SpeciesAbilities)
	rst Bankswitch
	ld a, [hli]
	cp e
	jr z, .yes
	ld a, [hli]
	cp e
	jr z, .yes
	ld a, [hli]
	cp e
	jr z, .yes
	ld a, [hl]
	cp e
	jr z, .yes
	ld a, c
	rst Bankswitch
	jr .no
.yes
	ld a, c
	rst Bankswitch
	pop af
	scf
	pop bc
	pop hl
	ret

IsInAbilityList::
; IsInSpeciesList for an ability's species list: no match for a mon whose
; ability Neutralizing Gas suppresses.
	call IsSpeciesSuppressed
	jmp nc, IsInSpeciesList
	and a
	ret

IsInAbilityListNG::
; IsInAbilityList where the ability would act right now: if it's in list hl
; but suppressed, Neutralizing Gas's popup shows (over the other side).
	call IsSpeciesSuppressed
	jmp nc, IsInSpeciesList
	call IsInSpeciesList
	ret nc
	; the suppressed mon's side: its popup is swapped for Neutralizing Gas's
	farjp NeutralizedAbilityPopup ; engine/abilities/neutralizing_gas.asm
