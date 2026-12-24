BattleCommand_BellyDrum:
; Cut half the user's max HP to max out its Attack (Contrary: to -6). Fails at
; half HP or less, or when its Attack is already there.
	call GetCurrentMon
	newfarcall IsContrarySpecies
	ld b, MAX_STAT_LEVEL
	jr nc, .got_limit
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	jr c, .got_limit
	ld b, 1 ; -6
.got_limit
	ld hl, wPlayerAtkLevel
	ldh a, [hBattleTurn]
	and a
	jr z, .got_level
	ld hl, wEnemyAtkLevel
.got_level
	ld a, [hl]
	cp b
	jr z, .failed

	farcall GetHalfMaxHP ; bc
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
; fail unless HP > bc
	inc hl
	ld a, c
	sub [hl]
	dec hl
	ld a, b
	sbc [hl]
	jr nc, .failed

	push bc
	farcall AnimateCurrentMove
	pop bc
	farcall SubtractHPFromUser
; one raise shows Contrary's popup (and turns it around), then straight to
; the limit
	farcall BattleCommand_AttackUp2
	farcall ResetMiss
	ld a, [wContraryInverted]
	and a
	ld b, MAX_STAT_LEVEL
	ld hl, BellyDrumText
	jr z, .got_new_level
	ld b, 1 ; -6
	ld hl, BellyDrumContraryText
.got_new_level
	push hl
	ldh a, [hBattleTurn]
	and a
	ld a, b
	jr z, .player
	ld [wEnemyAtkLevel], a
	farcall CalcEnemyStats
	jr .text
.player
	ld [wPlayerAtkLevel], a
	farcall CalcPlayerStats
.text
	pop hl
	jmp StdBattleTextbox

.failed
	farcall BattleEffect_ButItFailed
	farjp EndMoveEffect
