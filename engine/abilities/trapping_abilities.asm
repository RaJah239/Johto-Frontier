TrapAbilities:
	call GetEnemyAbilityCache
	push hl
	inc hl
	inc hl
	inc hl ; cat_hi
	bit ABCAT_TRAP_F, [hl]
	pop hl
	ret z

	ld a, 1 ; enemy side
	call IsSideSuppressed
	ret c

	ld a, [hli]
	ld c, [hl]
	push bc
	call .dispatch
	pop bc
	ld a, c
.dispatch:
	cp ABILITY_ARENA_TRAP
	jr z, ArenaTrap
	cp ABILITY_MAGNET_PULL
	jr z, MagnetPull
	cp ABILITY_SHADOW_TAG
	jr z, TrappedByOpponent
	ret

ShadowTagPokemon:
INCLUDE "data/abilities/trapping_abilities/shadow_tag_mons.asm"

ArenaTrap:
	; check if player has a levitating pokemon
	; can't trap levitating pokemon
	call GetPlayerAbilityCache
	ld a, [hli]
	cp ABILITY_LEVITATE
	jr z, .check_lev_ng
	ld a, [hl]
	cp ABILITY_LEVITATE
	jr nz, .not_levitating
.check_lev_ng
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

ArenaTrapPokemon:
INCLUDE "data/abilities/trapping_abilities/arena_trap_mons.asm"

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

MagnetPullPokemon:
INCLUDE "data/abilities/trapping_abilities/magnet_pull_mons.asm"
