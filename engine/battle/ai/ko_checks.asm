AI_AdjustDamage::
; (farcall) wCurDamage is the damage of the move in the move struct of the
; mon whose turn it is (hBattleTurn), a = its effect. Double it when the move
; would do so in battle; none if the target's ability makes it immune. Then
; the abilities BattleCommand_DamageVariation applies (Tinted Lens, Solid Rock,
; Fur Coat): none for Flail and Reversal, whose script has no damagevariation.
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
	call GetDefenderAbilityCache
	inc hl
	inc hl ; cat_lo
	bit ABCAT_TYPE_IMMUNE_F, [hl]
	jr nz, .check_immune
	ldh a, [hBattleTurn]
	and a
	jr nz, .not_immune
	inc hl ; cat_hi
	bit ABCAT_ULTIMATE_F, [hl]
	jr z, .not_immune
.check_immune
	farcall AI_IsTargetImmuneByAbility
	jr c, .immune_pop
.not_immune
	pop bc
	jr .after_immune
.immune_pop
	pop bc
	jr .immune
.after_immune
	ld a, c
	cp EFFECT_FLAIL
	jmp z, .restore
	cp EFFECT_HEX
	jr z, .hex
	cp EFFECT_VENOSHOCK
	jr z, .venoshock
	cp EFFECT_FACADE
	jr z, .facade
	cp EFFECT_ACROBATICS
	jr z, .acrobatics
	cp EFFECT_SNORE
	jr z, .snore
	cp EFFECT_FAKE_OUT
	jr z, .fake_out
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

.snore
; Snore fails unless its user sleeps through this turn
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and SLP_MASK
	cp 2
	jr c, .immune
	jr .done

.fake_out
; Fake Out fails after its user's first turn out
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerTurnsTaken]
	jr z, .got_turns
	ld a, [wEnemyTurnsTaken]
.got_turns
	and a
	jr z, .done

.immune
	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	jr .restore

.done
	call GetAttackerAbilityCache
	inc hl
	inc hl ; cat_lo
	bit ABCAT_EFF_DEF_ATK_F, [hl]
	jr nz, .do_eff_def
	call GetDefenderAbilityCache
	inc hl
	inc hl ; cat_lo
	bit ABCAT_EFF_DEF_DEF_F, [hl]
	jr z, .restore
.do_eff_def
	xor a
	ldh [hMultiplicand + 0], a
	ld hl, wCurDamage
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	farcall EffectiveDefensiveAbilities ; engine/abilities/effective_defensive_abilities.asm
	ldh a, [hMultiplicand + 0]
	and a
	ld a, $ff
	ld hl, wCurDamage + 1
	jr nz, .cap
	ldh a, [hMultiplicand + 2]
	ld [hld], a
	ldh a, [hMultiplicand + 1]
	ld [hl], a
	jr .restore

.cap
	ld [hld], a
	ld [hl], a
.restore
	pop hl
	pop de
	pop bc
	pop af
	ret

AI_PlayerSlotUnusable::
; (farcall) b = NUM_MOVES - slot. Carry if the player's mon can't use the
; move there: out of PP, Disabled, or locked into another one (Encore, a
; Choice item, a rampage, Rollout, a charged move). Preserves bc, de, hl.
	push hl
	push bc
	call .slot
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_CHARGED
	jr nz, .forced
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_ROLLOUT, a
	jr nz, .forced
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .free
	ld a, [wCurMoveNum]
	cp c
	jr nz, .unusable
.free
	ld hl, wBattleMonPP
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, .unusable
	ld hl, wBattleMonMoves
	add hl, bc
	ld a, [wDisabledMove]
	cp [hl]
	jr z, .unusable
.usable
	and a
	jr .done

.forced ; (the PP is already spent)
	ld a, [wCurMoveNum]
	cp c
	jr z, .usable
.unusable
	scf
.done
	pop bc
	pop hl
	ret

.slot
	ld a, NUM_MOVES
	sub b
	ld c, a
	ld b, 0
	ret

AI_EnemySlotUnusable::
; The same for the enemy's mon.
	push hl
	push bc
	call AI_PlayerSlotUnusable.slot
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .free
	ld a, [wCurEnemyMoveNum]
	cp c
	jr nz, AI_PlayerSlotUnusable.unusable
.free
	ld hl, wEnemyMonPP
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, AI_PlayerSlotUnusable.unusable
	ld hl, wEnemyMonMoves
	add hl, bc
	ld a, [wEnemyDisabledMove]
	cp [hl]
	jr z, AI_PlayerSlotUnusable.unusable
	jr AI_PlayerSlotUnusable.usable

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
