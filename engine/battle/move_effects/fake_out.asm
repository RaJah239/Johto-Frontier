BattleCommand_FakeOut:
; Fake Out only works on its user's first turn out (doturn has counted this
; one).
	ld a, [wPlayerTurnsTaken]
	ld b, a
	ldh a, [hBattleTurn]
	and a
	jr z, .got_turns
	ld a, [wEnemyTurnsTaken]
	ld b, a
.got_turns
	dec b
	ret z
	farcall BattleEffect_ButItFailed
	farjp EndMoveEffect
