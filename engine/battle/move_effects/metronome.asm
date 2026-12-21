BattleCommand_Metronome:
	call ClearLastMove
	call CheckUserIsCharging
	jr nz, .charging

	ld a, [wBattleAnimParam]
	push af
	call BattleCommand_LowerSub
	pop af
	ld [wBattleAnimParam], a

.charging
	call LoadMoveAnim

.GetMove:
; A random move index (1 to NUM_ATTACKS).
	assert NUM_ATTACKS < $200
	call BattleRandom
	ld c, a
IF HIGH(NUM_ATTACKS)
	call BattleRandom
	and 1
ELSE
	xor a
ENDC
	ld b, a
	ld a, c
	sub LOW(NUM_ATTACKS + 1)
	ld a, b
	sbc HIGH(NUM_ATTACKS + 1)
	jr nc, .GetMove

; None of the moves in MetronomeExcepts (NO_MOVE included).
	ld de, 2
	ld hl, MetronomeExcepts
	call IsInWordArray
	jr c, .GetMove

	ld h, b
	ld l, c
	call GetMoveIDFromIndex
	ld b, a

; No moves the user already has.
	call CheckUserMove
	jr z, .GetMove

	ld a, BATTLE_VARS_MOVE
	call GetBattleVarAddr
	ld [hl], b
	call UpdateMoveData
	jr ResetTurn

INCLUDE "data/moves/metronome_exception_moves.asm"
