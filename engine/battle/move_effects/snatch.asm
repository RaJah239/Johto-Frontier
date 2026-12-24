BattleCommand_Snatch:
; Wait for the foe's move this turn, to snatch it if Snatch can steal it
; (SnatchCheck, engine/abilities/magic_bounce.asm). Fails if the foe has
; already moved.
	ld a, [wEnemyGoesFirst]
	ld b, a
	ldh a, [hBattleTurn]
	xor b
	jr nz, .failed
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVarAddr
	set SUBSTATUS_SNATCH, [hl]
	farcall AnimateCurrentMove
	ld hl, WaitForOpponentMoveText
	jmp StdBattleTextbox

.failed
	farcall BattleEffect_ButItFailed
	farjp EndMoveEffect