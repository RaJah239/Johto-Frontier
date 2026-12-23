AI_PlayerLikelySwitches:
; Carry if the player will likely switch out this turn. By its habits this
; battle (AI_UpdatePlayerHabits): it stayed in losing 1-on-1s 2 more times
; than it left them: no; it left them at least twice and more often than it
; stayed, and its mon loses this one (wMSimMoveWinsVs): yes. Otherwise: it has
; switched out AI_SWITCHY_PLAYER times this battle. Also yes when it is stuck
; with a move that does little to the AI's mon (AI_PlayerLockedIntoWeakMove).
; Preserves bc, de, hl.
	push bc
	ld a, [wAIBadSwitched]
	ld c, a
	ld a, [wAIBadStayed]
	ld b, a
	ld a, c
	add 2
	jr c, .not_stayer
	cp b
	jr z, .stayer
	jr c, .stayer
.not_stayer
	ld a, c
	cp 2
	jr c, .by_count
	cp b
	jr c, .by_count
	jr z, .by_count
	ld a, [wBattleMonSpecies]
	ld b, a
	ld a, [wMSimMoveWinsVs]
	cp b
	jr nz, .by_count
	pop bc
	scf
	ret
.stayer
	pop bc
	jr AI_PlayerLockedIntoWeakMove
.by_count
	pop bc
	ld a, [wAIPlayerSwitchCount]
	cp AI_SWITCHY_PLAYER
	jr c, AI_PlayerLockedIntoWeakMove
	scf
	ret

AI_UpdatePlayerHabits:
; (AIChooseMove, before the 1-on-1 check) If the player's mon lost last
; turn's 1-on-1 (wAILastWinsVs): count whether the player switched it out
; from the menu, or stayed in (the same mon still out). wMSimMoveWinsVs (last
; turn's, until the new check) means nothing for a mon that just came in.
	ld a, [wEnemyTurnsTaken]
	and a
	jr nz, .not_new
	ld [wMSimMoveWinsVs], a
.not_new
	call AI_NotePlayerProtect
	ld a, [wAILastWinsVs]
	and a
	ret z
	ld b, a
	xor a
	ld [wAILastWinsVs], a
	ld a, [wAILastSwitchCount]
	ld c, a
	ld a, [wAIPlayerSwitchCount]
	cp c
	ld hl, wAIBadSwitched
	jr nz, .count
	ld a, [wBattleMonSpecies]
	cp b
	ret nz ; (it fainted and was replaced)
	ld hl, wAIBadStayed
.count
	inc [hl]
	ret nz
	dec [hl]
	ret

AI_NotePlayerProtect:
; Shift whether the player's mon protected itself last turn (wPlayerProtectCount
; is still set: only a Protect that worked sets it) into wAIProtectHist. A new
; mon out starts with nothing known.
	ld a, [wBattleMonSpecies]
	ld hl, wAIProtectMon
	cp [hl]
	ld [hl], a
	ld hl, wAIProtectHist
	jr z, .same
	ld [hl], 0
	ret
.same
	ld a, [wPlayerProtectCount]
	cp 1
	ccf
	rl [hl]
	ret

AI_PlayerLikelyProtects:
; Carry if the player's mon will likely protect itself this turn: it didn't
; last turn (Protect fails twice in a row), and it did two and four turns ago
; (every other turn, e.g. to stall out poison or Leftovers turns).
	ld a, [wPlayerProtectCount]
	and a
	ret nz
	ld a, [wAIProtectHist]
	and %1011
	cp %1010
	scf
	ret z
	and a
	ret

AI_NotePlayerMatchup:
; (AIChooseMove, after the 1-on-1 check) Keep whether the player's mon loses
; the 1-on-1 this turn, for AI_UpdatePlayerHabits next turn.
	ld a, [wMSimMoveWinsVs]
	ld [wAILastWinsVs], a
	ld a, [wAIPlayerSwitchCount]
	ld [wAILastSwitchCount], a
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
	call GetMoveDataEntry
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
