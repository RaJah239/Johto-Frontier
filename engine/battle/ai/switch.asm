CheckPlayerMoveTypeMatchups:
; How well the player's damaging moves (the AI sees them all) hit the
; enemy's pokemon by type, in wEnemyAISwitchScore:
; BASE_AI_SWITCH_SCORE - 1: one is super effective
; BASE_AI_SWITCH_SCORE: the best is neutral
; BASE_AI_SWITCH_SCORE + 1: the best is not very effective
; BASE_AI_SWITCH_SCORE + 2: none affects it
	push hl
	push de
	push bc
	ld hl, wBattleMonMoves
	lb de, NUM_MOVES, 0 ; e: the best matchup so far (0 none, 1 resisted, 2 neutral)
.loop
	ld a, [hli]
	and a
	jr z, .exit
	push hl
	dec a
	ld hl, Moves + MOVE_POWER
	newfarcall GetMoveAttr
	and a
	jr z, .next

	inc hl ; MOVE_TYPE
	newfarcall GetMoveByte
	and TYPE_MASK
	ld hl, wEnemyMonType
	newfarcall CheckTypeMatchup
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	jr nc, .super_effective
	and a
	jr z, .next ; no effect
	cp EFFECTIVE
	jr nc, .neutral
	ld a, e
	and a
	jr nz, .next
	ld e, 1
	jr .next

.neutral
	ld e, 2
.next
	pop hl
	dec d
	jr nz, .loop

.exit
	ld a, BASE_AI_SWITCH_SCORE + 2
	sub e
	jr .done

.super_effective
	pop hl
	ld a, BASE_AI_SWITCH_SCORE - 1
.done
	ld [wEnemyAISwitchScore], a
	jmp PopBCDEHL

FindAliveEnemyMons:
; carry if the enemy has no other alive mon; else c = bit mask of them
	ld a, [wOTPartyCount]
	cp 2
	jr c, .only_one

	ld d, a
	ld e, 0
	lb bc, 1 << (PARTY_LENGTH - 1), 0
	ld hl, wOTPartyMon1HP

.loop
	ld a, [wCurOTMon]
	cp e
	jr z, .next

	push bc
	ld b, [hl]
	inc hl
	ld a, [hld]
	or b
	pop bc
	jr z, .next

	ld a, c
	or b
	ld c, a

.next
	srl b
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	inc e
	dec d
	jr nz, .loop

	ld a, c
	and a
	jr nz, .more_than_one

.only_one
	scf
	ret

.more_than_one
	and a
	ret
