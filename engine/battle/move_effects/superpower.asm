BattleCommand_Superpower:
; After a hit, lower the user's Defense and Speed (Contrary: raise them).
	ld a, [wAttackMissed]
	and a
	ret nz
	ld a, DEFENSE
	call .lower
	ld a, SPEED
.lower
	ld [wLoweredStat], a
	farcall LowerStatFar
	farcall BattleCommand_SwitchTurn
	farcall BattleCommand_StatDownMessage
	farcall ResetMiss
	farjp BattleCommand_SwitchTurn
