AI_PlayerLikelySwitches:
; Carry if the player will likely switch out this turn: it has switched out
; AI_SWITCHY_PLAYER times this battle, or it is stuck with a move that does
; little to the AI's mon (AI_PlayerLockedIntoWeakMove). Preserves bc, de, hl.
	ld a, [wAIPlayerSwitchCount]
	cp AI_SWITCHY_PLAYER
	jr c, AI_PlayerLockedIntoWeakMove
	scf
	ret

AI_PlayerLockedIntoWeakMove:
; Carry if the player's mon is locked into its last move (a Choice item or
; Encore) and that move is a status move, or one the AI's mon resists or is
; immune to (by type). Preserves bc, de, hl.
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .no
	ld a, [wLastPlayerMove]
	and a
	jr z, .no
	push hl
	push de
	push bc
	dec a
	ld hl, Moves
	ld bc, MOVE_LENGTH
	call AddNTimes
	push hl
	ld bc, MOVE_POWER
	add hl, bc
	ld a, BANK(Moves)
	call GetFarByte
	pop hl
	and a
	jr z, .yes ; a status move
	ld bc, MOVE_TYPE
	add hl, bc
	ld a, BANK(Moves)
	call GetFarByte
	and TYPE_MASK
	ld b, a
	ldh a, [hBattleTurn]
	push af
	xor a ; the player's move
	ldh [hBattleTurn], a
	ld a, b
	ld hl, wEnemyMonType1
	newfarcall CheckTypeMatchup
	pop af
	ldh [hBattleTurn], a
	ld a, [wTypeMatchup]
	cp EFFECTIVE
	jr c, .yes
	pop bc
	pop de
	pop hl
.no
	and a
	ret

.yes
	pop bc
	pop de
	pop hl
	scf
	ret
