BattleCommand_Snore:
; Snore only works while its user is asleep (CheckPlayerTurn and
; CheckEnemyTurn let it through).
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and SLP_MASK
	ret nz
	farcall BattleEffect_ButItFailed
	farjp EndMoveEffect
