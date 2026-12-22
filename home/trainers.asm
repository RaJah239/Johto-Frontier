; CheckTrainerBattle (the sight check) is in engine/overworld/trainer_sight.asm.

TalkToTrainer::
	ld a, 1
	ld [wSeenTrainerDistance], a
	ld a, -1
	ld [wSeenTrainerDirection], a

LoadTrainer_continue::
	call GetMapScriptsBank
	ld [wSeenTrainerBank], a

	ldh a, [hLastTalked]
	call GetMapObject

	ld hl, MAPOBJECT_TYPE
	add hl, bc
	ld a, [hl]
	and MAPOBJECT_TYPE_MASK
	cp OBJECTTYPE_GENERICTRAINER
	push af

	ld hl, MAPOBJECT_SCRIPT_POINTER
	add hl, bc
	ld a, [wSeenTrainerBank]
	call GetFarWord
	ld de, wTempTrainer
	pop af
	push af
	ld bc, wGenericTempTrainerHeaderEnd - wTempTrainer
	jr z, .skipCopyingLossPtrAndScriptPtr
	ld bc, wTempTrainerEnd - wTempTrainer
.skipCopyingLossPtrAndScriptPtr
	ld a, [wSeenTrainerBank]
	call FarCopyBytes
	pop af
	jr nz, .notGenericTrainer
	call SwapHLDE
	; store 0 loss pointer
	xor a
	ld [hli], a
	ld [hli], a
	; store generic trainer script in script pointer
	ld a, LOW(.generic_trainer_script)
	ld [hli], a
	ld [hl], HIGH(.generic_trainer_script)
	; store after-battle text in wStashedTextPointer
	ld hl, wStashedTextPointer
	ld a, e
	ld [hli], a
	ld a, d
	ld [hl], a
.notGenericTrainer
	xor a
	ld [wRunningTrainerBattleScript], a
	scf
	ret
.generic_trainer_script
	endifjustbattled
	jumpstashedtext

PrintWinLossText::
	ld a, [wBattleResult]
	ld hl, wWinTextPointer
	and $f ; WIN?
	jr z, .ok
	ld hl, wLossTextPointer

.ok
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetMapScriptsBank
	call FarPrintText
	call WaitBGMap
	jmp WaitPressAorB_BlinkCursor
