BattleCommand_PayDay:
; Scatter coins: twice the user's level, picked up after a won battle
; (CheckPayDay). Either side's Pay Day scatters them, as in Gold and Silver.
	ld a, [wAttackMissed]
	and a
	ret nz
	ldh a, [hBattleTurn]
	and a
	ld a, [wBattleMonLevel]
	jr z, .got_level
	ld a, [wEnemyMonLevel]
.got_level
	add a
	ld hl, wPayDayMoney + 2
	add [hl]
	ld [hld], a
	jr nc, .done
	inc [hl]
	jr nz, .done
	dec hl
	inc [hl]
.done
	ld hl, CoinsScatteredText
	jmp StdBattleTextbox