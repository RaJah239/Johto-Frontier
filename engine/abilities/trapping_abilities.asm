TrapAbilities:
	call GetEnemyAbilityCache
	inc hl ; cat_hi
	bit ABCAT_TRAP_F, [hl]
	ret z

	ld a, 1 ; enemy side
	call IsSideSuppressed
	ret c

	inc hl ; ab1
	ld b, MAX_SPECIES_ABILITIES
.loop
	ld a, [hli]
	push hl
	push bc
	call .dispatch
	pop bc
	pop hl
	dec b
	jr nz, .loop
	ret
.dispatch:
	cp ABILITY_ARENA_TRAP
	jr z, ArenaTrap
	cp ABILITY_MAGNET_PULL
	jr z, MagnetPull
	cp ABILITY_SHADOW_TAG
	jr z, TrappedByOpponent
	ret

ArenaTrap:
	; check if player has a levitating pokemon
	; can't trap levitating pokemon
	call GetPlayerAbilityCache
	ld e, ABILITY_LEVITATE
	call CacheHasAbility
	jr nc, .not_levitating
	xor a ; player side
	call IsSideSuppressed
	ret nc ; player Levitate active -> can't trap
.not_levitating

	; check type
	ld de, wBattleMonType1

	; check if flying type
	ld a, [de]
	cp FLYING
	ret z
	inc de
	ld a, [de]
	cp FLYING
	ret z
	jr TrappedByOpponent

MagnetPull:
	; check type
	ld de, wBattleMonType1

	; check if steel type
	ld a, [de]
	cp STEEL
	jr z, TrappedByOpponent
	inc de
	ld a, [de]
	cp STEEL
	ret nz
	; fallthrough

TrappedByOpponent:
	ld hl, wEnemySubStatus5
	bit SUBSTATUS_CANT_RUN, [hl]
	ret nz
	set SUBSTATUS_CANT_RUN, [hl]
	ret
