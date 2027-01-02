AI_IsPlayerImmuneByAbility:
; b = move type. Return carry if the player's active mon's ability makes it
; immune to moves of that type: Levitate (Ground), Waterproof (Water),
; Flame Ward (Fire), Grounded (Electric) or Immunity (Poison), unless the
; enemy's mon (the attacker) has Mold Breaker. Preserves b.
	call GetPlayerAbilityCache
	call CheckCachedTypeImmunity
	ret nc
	xor a ; player side
	call IsSideSuppressed
	jr c, .no
	call GetEnemyAbilityCache
	inc hl
	inc hl ; cat_lo
	bit ABCAT_MOLD_BREAKER_F, [hl]
	jr z, .yes
	ld a, 1 ; enemy side
	call IsSideSuppressed
	ret c ; Mold Breaker suppressed -> immunity still holds
.no
	and a
	ret
.yes
	scf
	ret

AI_IsTargetImmuneByAbility:
; Same, for the mon being attacked this turn (hBattleTurn).
	ldh a, [hBattleTurn]
	and a
	jr nz, AI_IsPlayerImmuneByAbility

AI_IsEnemyImmuneByAbility:
; Same as AI_IsPlayerImmuneByAbility, for the opponent's active mon. Also
; carry for an attack Ultimate makes fail (wPlayerMoveStruct: Explosion,
; Counter, fixed damage...).
	call GetEnemyAbilityCache
	push hl
	inc hl
	inc hl
	inc hl ; cat_hi
	bit ABCAT_ULTIMATE_F, [hl]
	pop hl
	jr z, .not_ultimate
	push hl
	farcall AI_UltimateEnemyImmune ; engine/abilities/ultimate.asm
	pop hl
	ret c
.not_ultimate
	call CheckCachedTypeImmunity
	ret nc
	ld a, 1 ; enemy side
	call IsSideSuppressed
	jr c, AI_IsPlayerImmuneByAbility.no
	call GetPlayerAbilityCache
	inc hl
	inc hl ; cat_lo
	bit ABCAT_MOLD_BREAKER_F, [hl]
	jr z, AI_IsPlayerImmuneByAbility.yes
	xor a ; player side
	call IsSideSuppressed
	ret ; carry if Mold Breaker suppressed -> immunity holds

CheckCachedTypeImmunity:
; hl = defender ability cache + 1 (ab1, ab2, cat_lo, cat_hi), b = move type.
; Return carry if defender has the type-immunity ability for type b. Preserves b.
	push hl
	inc hl
	inc hl ; cat_lo
	bit ABCAT_TYPE_IMMUNE_F, [hl]
	pop hl
	jr z, .no
	ld a, b
	ld e, ABILITY_LEVITATE
	cp GROUND
	jr z, .check_ab
	ld e, ABILITY_WATERPROOF
	cp WATER
	jr z, .check_ab
	ld e, ABILITY_FLAME_WARD
	cp FIRE
	jr z, .check_ab
	ld e, ABILITY_GROUNDED
	cp ELECTRIC
	jr z, .check_ab
	ld e, ABILITY_IMMUNITY
	cp POISON
	jr nz, .no
.check_ab
	ld a, [hli]
	cp e
	jr z, .yes
	ld a, [hl]
	cp e
	jr z, .yes
.no
	and a
	ret
.yes
	scf
	ret
