AI_IsPlayerImmuneByAbility:
; b = move type. Return carry if the player's active mon's ability makes it
; immune to moves of that type: Levitate (Ground), Waterproof (Water),
; Flame Ward (Fire), Grounded (Electric) or Immunity (Poison), unless the
; enemy's mon (the attacker) has Mold Breaker. Reads each table from its
; own bank, so it works from any bank (call with farcall; b and carry
; survive).
	ld a, [wEnemyMonSpecies]
	call IsMoldBreakerSpecies
	ccf
	ret nc
	ld a, [wBattleMonSpecies]
	jr IsSpeciesImmuneByAbility

AI_IsTargetImmuneByAbility:
; Same, for the mon being attacked this turn (hBattleTurn).
	ldh a, [hBattleTurn]
	and a
	jr nz, AI_IsPlayerImmuneByAbility

AI_IsEnemyImmuneByAbility:
; Same as AI_IsPlayerImmuneByAbility, for the opponent's active mon. Also
; carry for an attack Ultimate makes fail (wPlayerMoveStruct: Explosion,
; Counter, fixed damage...).
	newfarcall AI_UltimateEnemyImmune ; engine/abilities/ultimate.asm
	ret c
	ld a, [wBattleMonSpecies]
	call IsMoldBreakerSpecies
	ccf
	ret nc
	ld a, [wEnemyMonSpecies]
	jr IsSpeciesImmuneByAbility

IsMoldBreakerSpecies:
; Carry if species a has Mold Breaker. Keeps b.
	ld e, a
	ld hl, MoldBreakerPokemon
	ld d, BANK(MoldBreakerPokemon)
	jr IsSpeciesImmuneByAbility.check

IsSpeciesImmuneByAbility:
; a = species, b = move type.
	ld e, a
	ld a, b
	ld hl, LevitatePokemon
	ld d, BANK(LevitatePokemon)
	cp GROUND
	jr z, .check
	ld hl, WaterproofPokemon
	ld d, BANK(WaterproofPokemon)
	cp WATER
	jr z, .check
	ld hl, FlameWardPokemon
	ld d, BANK(FlameWardPokemon)
	cp FIRE
	jr z, .check
	ld hl, GroundedPokemon
	ld d, BANK(GroundedPokemon)
	cp ELECTRIC
	jr z, .check
	ld hl, ImmunityPokemon
	ld d, BANK(ImmunityPokemon)
	cp POISON
	jr z, .check
	and a
	ret

.check
	; no ability while Neutralizing Gas suppresses it
	ld a, e
	call IsSpeciesSuppressed
	jr c, .no
.loop
	ld a, d
	call GetFarByte
	inc hl
	cp -1
	jr z, .no
	cp e
	jr nz, .loop
	scf
	ret

.no
	and a
	ret
