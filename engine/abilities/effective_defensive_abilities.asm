EffectiveDefensiveAbilities:
	call GetAttackerAbilityCache
	inc hl
	inc hl ; cat_lo
	bit ABCAT_EFF_DEF_ATK_F, [hl]
	call nz, HandleTintedLens

	call GetDefenderAbilityCache
	push hl
	inc hl
	inc hl ; cat_lo
	bit ABCAT_EFF_DEF_DEF_F, [hl]
	pop hl
	ret z

	ld a, [hli]
	ld b, [hl]
	push bc
	call .dispatch_def
	pop bc
	ld a, b
.dispatch_def
	cp ABILITY_SOLID_ROCK
	jr z, HandleSolidRock
	cp ABILITY_FUR_COAT
	jr z, HandleFurCoat
	ret

HandleTintedLens:
	ld a, [wTypeModifier]
	and EFFECTIVENESS_MASK
	cp NOT_VERY_EFFECTIVE + 1 ; (a double resist too)
	ret nc
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
	jr Hundred_PercentBoost

INCLUDE "data/abilities/attack_boosting_abilities/tinted_lens_mons.asm"

HandleSolidRock:
	ldh a, [hBattleTurn]
	xor 1
	call IsSideSuppressed
	ret c
	ld a, [wTypeModifier]
	and EFFECTIVENESS_MASK
	cp EXTREMELY_EFFECTIVE
	jr z, .nerf_damage
	cp SUPER_EFFECTIVE
	ret nz
	jr Half_Damage
.nerf_damage
	call Half_Damage
	jr Half_Damage

INCLUDE "data/abilities/defense_boosting_abilities/solid_rock_mons.asm"

HandleFurCoat:
	ldh a, [hBattleTurn]
	xor 1
	call IsSideSuppressed
	ret c
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp SPECIAL
	ret nc
	jr Fifty_PercentNerf

INCLUDE "data/abilities/defense_boosting_abilities/fur_coat_mons.asm"

Hundred_PercentBoost:
	ld a, 100
	; fallthrough

Finish_Boost:
	add 100
	ldh [hMultiplier], a
	call Multiply

	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	jmp Divide

Fifty_PercentNerf:
	ld a, 50
	ldh [hMultiplier], a
	call Multiply

	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	jmp Divide

Half_Damage:
	ld a, 2
	ldh [hDivisor], a
	ld b, 4
	jmp Divide
