TryWildFleeBattle::
; Wild flee roll (restored from 3b836459, moved to its own bank).
; Input: hl = player speed address (wBattleMonSpeed or wPartyMon1Speed),
;        de = wEnemyMonSpeed.
; Output: carry = can flee, nc = cannot (CantEscape2 printed, USEITEM set).
	ld a, [wNumFleeAttempts]
	inc a
	ld [wNumFleeAttempts], a
	; the battle mon: the Speeds the turn order uses (stages, paralysis and
	; weather speed abilities: D10, docs/battle_audit.md)
	ld a, l
	cp LOW(wBattleMonSpeed)
	jr nz, .plain_speeds
	ld a, h
	cp HIGH(wBattleMonSpeed)
	jr nz, .plain_speeds
	newfarcall GetBattleSpeeds ; de = the player's, hl = the enemy's
	ld a, d
	ldh [hMultiplicand + 1], a
	ld a, e
	ldh [hMultiplicand + 2], a
	ld a, h
	ldh [hEnemyMonSpeed + 0], a
	ld a, l
	ldh [hEnemyMonSpeed + 1], a
	jr .got_speeds
.plain_speeds
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	ld a, [de]
	inc de
	ldh [hEnemyMonSpeed + 0], a
	ld a, [de]
	ldh [hEnemyMonSpeed + 1], a
.got_speeds
	call SafeLoadTempTilemapToTilemap
	ld de, hMultiplicand + 1
	ld hl, hEnemyMonSpeed
	ld c, 2
	call CompareBytes
	jr nc, .can
	xor a
	ldh [hMultiplicand + 0], a
	ld a, 32
	ldh [hMultiplier], a
	call Multiply
	ldh a, [hProduct + 2]
	ldh [hDividend + 0], a
	ldh a, [hProduct + 3]
	ldh [hDividend + 1], a
	ldh a, [hEnemyMonSpeed + 0]
	ld b, a
	ldh a, [hEnemyMonSpeed + 1]
	srl b
	rr a
	srl b
	rr a
	and a
	jr z, .can
	ldh [hDivisor], a
	ld b, 2
	call Divide
	ldh a, [hQuotient + 2]
	and a
	jr nz, .can
	ld a, [wNumFleeAttempts]
	ld c, a
.loop
	dec c
	jr z, .cant_escape_2
	ld b, 30
	ldh a, [hQuotient + 3]
	add b
	ldh [hQuotient + 3], a
	jr c, .can
	jr .loop

.cant_escape_2
	call BattleRandom
	ld b, a
	ldh a, [hQuotient + 3]
	cp b
	jr nc, .can
	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a
	ld hl, BattleText_CantEscape2
	call StdBattleTextbox
	ld a, TRUE
	ld [wFailedToFlee], a
	call LoadTilemapToTempTilemap
	and a
	ret

.can
	scf
	ret
