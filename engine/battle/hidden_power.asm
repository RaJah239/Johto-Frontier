HiddenPowerDamage:
; Override Hidden Power's type based on the user's stored Hidden Power type.

	ld hl, wBattleMonHiddenPowerType
	ldh a, [hBattleTurn]
	and a
	jr z, .got_type
	ld hl, wEnemyMonHiddenPowerType

.got_type
	ld a, [hl]

; Overwrite the current move type, keeping its category (Hidden Power is
; special, Hidden Force physical).
	and TYPE_MASK
	ld b, a
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr ; (a = the type byte)
	and ~TYPE_MASK
	or b
	ld [hl], a

; Get the rest of the damage formula variables
; based on the new type.
	farjp BattleCommand_DamageStats ; damagestats
