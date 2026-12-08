DefensiveAbilities:
	call HandleFlameWard
	call HandleGrounded
	call HandleImmunity
	call HandleLevitate
	; fallthrough

; ===========================
; === Ability: Waterproof === 
; ===========================
HandleWaterproof:
	call GetDefensiveMoveType
	cp WATER
	ret nz

	call GetDefensiveSpecies
	live_to_static
	ld hl, WaterproofPokemon
	call IsInByteArray
	ret nc
	newfarcall MoldBreakerBypass
	ret c

	showdefensiveability AbilityPopup_WaterproofText
	ld hl, WaterAbsorbText
	call StdBattleTextbox
	jmp AttackedMissed

AbilityPopup_WaterproofText:
	db "Waterproof@"

WaterproofPokemon:
INCLUDE "data/abilities/defensive_abilities/waterproof_mons.asm"


; ============================
; === Ability: Flame Guard === 
; ============================
HandleFlameWard:
	call GetDefensiveMoveType
	cp FIRE
	ret nz

	call GetDefensiveSpecies
	live_to_static
	ld hl, FlameWardPokemon
	call IsInByteArray
	ret nc
	newfarcall MoldBreakerBypass
	ret c

	showdefensiveability AbilityPopup_FlameWardText
	ld hl, FlameWardText
	call StdBattleTextbox
	jmp AttackedMissed

AbilityPopup_FlameWardText:
	db "Flame Ward@"

FlameWardPokemon:
INCLUDE "data/abilities/defensive_abilities/flame_ward_mons.asm"


; =========================
; === Ability: Grounded === 
; =========================
HandleGrounded:
	call GetDefensiveMoveType
	cp ELECTRIC
	ret nz

	call GetDefensiveSpecies
	live_to_static
	ld hl, GroundedPokemon
	call IsInByteArray
	ret nc
	newfarcall MoldBreakerBypass
	ret c

	showdefensiveability AbilityPopup_GroundedText
	ld hl, GroundedText
	call StdBattleTextbox
	jmp AttackedMissed

AbilityPopup_GroundedText:
	db "Grounded@"

GroundedPokemon:
INCLUDE "data/abilities/defensive_abilities/grounded_mons.asm"


; =========================
; === Ability: Immunity === 
; =========================
HandleImmunity:
	call GetDefensiveMoveType
	cp POISON
	ret nz

	call GetDefensiveSpecies
	live_to_static
	ld hl, ImmunityPokemon
	call IsInByteArray
	ret nc
	newfarcall MoldBreakerBypass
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
; Use with newfarcall; preserves bc, de and hl.
	push hl
	push de
	push bc
	call GetCurrentMon
	ld hl, ImmunityPokemon
	call IsInAbilityList
	jmp PopBCDEHL

ImmunityPokemon:
INCLUDE "data/abilities/defensive_abilities/immunity_mons.asm"


; =========================
; === Ability: Levitate === 
; =========================
HandleLevitate:
	call GetDefensiveMoveType
	cp GROUND
	ret nz

	call GetDefensiveSpecies
	live_to_static
	ld hl, LevitatePokemon
	call IsInByteArray
	ret nc
	newfarcall MoldBreakerBypass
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

; ===========================================================================
; Get the species being attacked.
; Returns: a = defending Pokémon species
; ===========================================================================
GetDefensiveSpecies:
	ldh a, [hBattleTurn]
	and a
	ld a, [wEnemyMonSpecies]
	ret z
	ld a, [wBattleMonSpecies]
	ret

AttackedMissed:
	ld a, 1
	ld [wAttackMissed], a
	ret
