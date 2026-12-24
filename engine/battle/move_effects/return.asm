BattleCommand_FrustrationPower:
; d = Frustration's power: from the user's unhappiness
	ld a, $ff
	jr HappinessPower

BattleCommand_HappinessPower:
; d = Return's power: from the user's happiness
	xor a
HappinessPower:
	push bc
	ld b, a
	ld hl, wBattleMonHappiness
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyMonHappiness
.ok
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	xor b
	ldh [hMultiplicand + 2], a
	ld a, 10
	ldh [hMultiplier], a
	call Multiply
	ld a, 25
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	and a
 	jr nz, .done
 	inc a
 .done	
	ld d, a
	pop bc
	ret
