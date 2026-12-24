BattleCommand_AquaRing:
; Surround the user with water: it heals 1/16 of its max HP at the end of
; every turn (HandleLeftovers), and as chattycrystal's, it can't switch out
; or flee while it does. Fails if it already is.
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	bit SUBSTATUS_AQUA_RING, [hl]
	jr nz, .failed
	set SUBSTATUS_AQUA_RING, [hl]
	farcall AnimateCurrentMove
	ld hl, SurroundedByWaterText
	jmp StdBattleTextbox

.failed
	farcall BattleEffect_ButItFailed
	farjp EndMoveEffect