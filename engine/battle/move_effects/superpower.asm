BattleCommand_Superpower:
; After a hit, lower the user's Attack and Defense (Contrary: raise them).
	ld a, [wAttackMissed]
	and a
	ret nz
	ld a, ATTACK
	call .lower
	ld a, DEFENSE
.lower
	ld [wLoweredStat], a
	farcall LowerStatFar
	farcall BattleCommand_SwitchTurn
	farcall BattleCommand_StatDownMessage
	farcall ResetMiss
	farjp BattleCommand_SwitchTurn
