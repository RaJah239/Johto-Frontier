BattleCommand_Magnitude:
; Roll the magnitude (4-10), which sets the move's power, and say it.
	call BattleRandom
	ld b, a
	ld hl, MagnitudePower
.loop
	ld a, [hli]
	cp b
	jr nc, .got_magnitude
	inc hl
	inc hl
	jr .loop

.got_magnitude
	ld a, [hli]
	ld b, a ; power
	ld a, [hl]
	ld [wTextDecimalByte], a
	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVarAddr
	ld [hl], b
	ld hl, MagnitudeText
	jmp StdBattleTextbox

MagnitudePower:
; up to this random byte, power, magnitude (MAGNITUDE_AVERAGE_POWER on average)
	db  13,  10,  4
	db  38,  30,  5
	db  89,  50,  6
	db 166,  70,  7
	db 217,  90,  8
	db 242, 110,  9
	db 255, 150, 10
