BattleCommand_SelfSpeedDownHit:
; After a hit, lower the user's Speed (Hammer Arm, Ice Hammer).
	ld a, SPEED
	jr LowerUserStatIfHit

BattleCommand_SelfSpAtkDown2Hit:
; After a hit, sharply lower the user's Sp. Atk (Overheat, Leaf Storm, Draco
; Meteor).
	ld a, $10 | SP_ATTACK
	; fallthrough

LowerUserStatIfHit:
; Lower the user's stat a after a hit (Contrary: raise it) and say so.
	ld b, a
	ld a, [wAttackMissed]
	and a
	ret nz
	ld a, b
	ld [wLoweredStat], a
	farcall LowerStatFar
	farcall BattleCommand_SwitchTurn
	farcall BattleCommand_StatDownMessage
	farcall ResetMiss
	farjp BattleCommand_SwitchTurn
