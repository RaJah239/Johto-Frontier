BattleCommand_CloseCombat:
	ld a, [wAttackMissed]
	and a
	ret nz

	ld a, DEFENSE
	farcall LowerStat
	farcall BattleCommand_SwitchTurn
	farcall BattleCommand_StatDownMessage
	farcall ResetMiss
	farcall BattleCommand_SwitchTurn
	ld a, SP_DEFENSE
	farcall LowerStat
	farcall BattleCommand_SwitchTurn
	farcall BattleCommand_StatDownMessage
	farcall ResetMiss
	farjp BattleCommand_SwitchTurn
