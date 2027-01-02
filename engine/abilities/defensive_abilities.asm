DefensiveAbilities:
	call GetDefenderAbilityCache
	bit ABCAT_TYPE_IMMUNE_F, [hl]
	ret z

	call GetDefensiveMoveType
	ld e, ABILITY_FLAME_WARD
	cp FIRE
	jr z, .check
	ld e, ABILITY_GROUNDED
	cp ELECTRIC
	jr z, .check
	ld e, ABILITY_IMMUNITY
	cp POISON
	jr z, .check
	ld e, ABILITY_LEVITATE
	cp GROUND
	jr z, .check
	ld e, ABILITY_WATERPROOF
	cp WATER
	ret nz
.check
	call CacheHasAbility
	ret nc
	ld a, e
	cp ABILITY_FLAME_WARD
	jr z, HandleFlameWard
	cp ABILITY_GROUNDED
	jr z, HandleGrounded
	cp ABILITY_IMMUNITY
	jr z, HandleImmunity
	cp ABILITY_LEVITATE
	jmp z, HandleLevitate
	; fallthrough

; ===========================
; === Ability: Waterproof === 
; ===========================
HandleWaterproof:
	farcall MoldBreakerBypass
	ret c
	showdefensiveability AbilityPopup_WaterproofText
	ld hl, WaterAbsorbText
	call StdBattleTextbox
	jmp AttackedMissed

AbilityPopup_WaterproofText:
	db "Waterproof@"

; ============================
; === Ability: Flame Guard === 
; ============================
HandleFlameWard:
	farcall MoldBreakerBypass
	ret c
	showdefensiveability AbilityPopup_FlameWardText
	ld hl, FlameWardText
	call StdBattleTextbox
	jmp AttackedMissed

AbilityPopup_FlameWardText:
	db "Flame Ward@"

; =========================
; === Ability: Grounded === 
; =========================
HandleGrounded:
	farcall MoldBreakerBypass
	ret c
	showdefensiveability AbilityPopup_GroundedText
	ld hl, GroundedText
	call StdBattleTextbox
	jr AttackedMissed

AbilityPopup_GroundedText:
	db "Grounded@"

; =========================
; === Ability: Immunity === 
; =========================
HandleImmunity:
	farcall MoldBreakerBypass
	ret c
	showdefensiveability AbilityPopup_ImmunityText
	ld hl, ImmunityText
	call StdBattleTextbox
	jr AttackedMissed

AbilityPopup_ImmunityText:
	db "Immunity@"

UserHasImmunity::
; Carry if the mon whose turn it is (hBattleTurn) has Immunity: Toxic Spikes
; and Toxic Orb can't poison it (silently). Neutralizing Gas: no.
; Use with farcall; preserves bc, de and hl.
	push hl
	push de
	call GetAttackerAbilityCache
	ld e, ABILITY_IMMUNITY
	call CacheHasAbility
	pop de
	pop hl
	ret nc
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ccf
	ret

; =========================
; === Ability: Levitate === 
; =========================
HandleLevitate:
	farcall MoldBreakerBypass
	ret c
	showdefensiveability AbilityPopup_LevitateText
	ld hl, LevitateText
	call StdBattleTextbox
	jr AttackedMissed

AbilityPopup_LevitateText:
	db "Levitate@"


; ===========================================================================
; Get the type of the move currently attacking.
; Returns: a = move type
; ===========================================================================
GetDefensiveMoveType:
	ldh a, [hBattleTurn]
	and a
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	jr nz, .got_type
	ld a, [wPlayerMoveStruct + MOVE_TYPE]

.got_type
	and TYPE_MASK
	ret

AttackedMissed:
	ld a, 1
	ld [wAttackMissed], a
	ret
