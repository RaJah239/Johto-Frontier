BattleCommand_Tickle:
; Lower the target's Attack, then its Defense. A miss stops both: it is
; checked once, so the Defense drop can't reset it as ResetMiss would.
	ld a, [wAttackMissed]
	push af
	farcall BattleCommand_AttackDown
	call .show
	pop af
	and a
	ret nz
	farcall ResetMiss
	farcall BattleCommand_DefenseDown
.show
	farcall BattleCommand_LowerSub
	farcall BattleCommand_StatDownAnim
	farcall BattleCommand_RaiseSub
	farcall BattleCommand_StatDownMessage
	farjp BattleCommand_StatDownFailText