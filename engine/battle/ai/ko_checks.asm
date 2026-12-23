AI_AdjustDamage::
; (newfarcall) wCurDamage is the damage of the move in the move struct of the
; mon whose turn it is (hBattleTurn), a = its effect. Double it when the move
; would do so in battle; none if the target's ability makes it immune.
; Preserves a, bc, de, hl.
	push af
	push bc
	push de
	push hl
	ld c, a
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	jr z, .got_type
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
.got_type
	and TYPE_MASK
	ld b, a
	push bc
	farcall AI_IsTargetImmuneByAbility
	pop bc
	jr c, .immune
	ld a, c
	cp EFFECT_HEX
	jr z, .hex
	cp EFFECT_VENOSHOCK
	jr z, .venoshock
	cp EFFECT_FACADE
	jr z, .facade
	cp EFFECT_ACROBATICS
	jr z, .acrobatics
	cp EFFECT_AVALANCHE
	jr nz, .done
; Avalanche doubles after taking a hit. Respect the player's when the enemy
; moves first; the enemy's own isn't sure to be doubled.
	ldh a, [hBattleTurn]
	and a
	jr nz, .done
	farcall DoesAIOutSpeedPlayer
	jr nc, .done
	farcall DoubleDamage
	jr .done

.hex
	farcall BattleCommand_Hex
	jr .done

.venoshock
	farcall BattleCommand_Venoshock
	jr .done

.facade
	farcall BattleCommand_Facade
	jr .done

.acrobatics
	farcall BattleCommand_Acrobatics
	jr .done

.immune
	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
.done
	pop hl
	pop de
	pop bc
	pop af
	ret

AI_FixedDamage::
; wCurDamage = the fixed damage of the move of the mon whose turn it is
; (hBattleTurn): none if the target's types are immune to it.
	farcall BattleCommand_ConstantDamage
	farcall BattleCheckTypeMatchup
	ld a, [wTypeMatchup]
	and a
	ret nz
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ret

AI_MinRollKOsPlayerMaxHP:
; AI_MinRollKOsPlayer from the player's mon's max HP.
	ld de, wBattleMonMaxHP
	jr AI_MinRollCheckHP

AI_MinRollKOsPlayer:
; Return carry if wCurDamage at its lowest damage roll still KOs the
; player's mon (damage >= current HP). BattleCommand_DamageVariation
; multiplies damage by (85 percent + 1) to 100 percent, divided by 100 percent,
; so the lowest roll is wCurDamage * (85 percent + 1) / (100 percent).
; Fixed damage doesn't vary. Used by CanAIKO, so the AI only counts on KOs
; that are guaranteed.
	ld de, wBattleMonHP
AI_MinRollCheckHP:
	xor a
	ldh [hMultiplicand + 0], a
	ld a, [wCurDamage]
	ldh [hMultiplicand + 1], a
	ld a, [wCurDamage + 1]
	ldh [hMultiplicand + 2], a
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_SUPER_FANG
	jr z, .fixed
	cp EFFECT_STATIC_DAMAGE
	jr z, .fixed
	cp EFFECT_LEVEL_DAMAGE
	ld a, 85 percent + 1
	jr nz, .got_roll
.fixed
	ld a, 100 percent
.got_roll
	ldh [hMultiplier], a
	call Multiply
	ld a, 100 percent
	ldh [hDivisor], a
	ld b, 4
	call Divide

	; lowest roll - HP: no borrow means it KOs
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	ld c, a
	ldh a, [hQuotient + 3]
	sub c
	ldh a, [hQuotient + 2]
	sbc b
	ccf
	ret
