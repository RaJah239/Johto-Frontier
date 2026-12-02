; Status moves the 1-on-1 (engine/battle/ai/matchup.asm) plays out from here:
; MSim_EvalSlotFree's 2nd pass calls MSim_SimMoveExtra.

DEF MSIM_TAUNT_TURNS   EQU 3 ; Taunt lands before the player moves: its next 3 actions
DEF MSIM_ENCORE_TURNS  EQU 3 ; the shortest Encore (3-6 turns)
DEF MSIM_DISABLE_TURNS EQU 4 ; Disable lasts 1-7 of the player's turns: about the middle

MSim_SimMoveExtra::
; (newfarcall, MSim_EvalSlotFree's 2nd pass) c = the effect of the enemy's
; status move (wEnemyMoveStruct). nz if it's played out here, with carry if
; it wins (the run's HP stay, for MSim_EvalKey); z if it isn't.
	ld a, c
	cp EFFECT_TAUNT
	jr z, MSim_TauntWins
	cp EFFECT_ENCORE
	jr z, MSim_EncoreWins
	cp EFFECT_DISABLE
	jr z, MSim_DisableWins
MSim_NotPlayedOut:
	xor a
	ret

MSim_TauntWins:
; The player's mon can't use status moves (set-up, heal, status) for its next
; MSIM_TAUNT_TURNS actions: not when Taunted already, or Oblivious.
	ld a, [wPlayerTauntCount]
	and a
	jr nz, MSim_NotPlayedOut
	ld a, [wBattleMonSpecies]
	newfarcall IsObliviousSpecies
	jr c, MSim_NotPlayedOut
	call MSim_HandicapLands
	jr nc, MSim_NotPlayedOut
	ld a, MSIM_TAUNT_TURNS
	ld [wPlayerTauntCount], a
	ld b, MSIM_TAUNT_TURNS
	call MSim_HandicapRun
	push af
	xor a
	ld [wPlayerTauntCount], a
	jr MSim_HandicapDone

MSim_EncoreWins:
; The player's mon is locked into its last move for MSIM_ENCORE_TURNS turns:
; an attack (a weak one against this mon), or a status move that does
; nothing to the 1-on-1.
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr nz, MSim_NotPlayedOut ; (Encored or Choice-locked already)
	ld a, [wLastPlayerMove]
	call MSim_PlayerMoveSlot
	jr nc, MSim_NotPlayedOut
	push bc
	call MSim_EncoreMoveOK
	pop bc
	jr nc, MSim_NotPlayedOut
	call MSim_HandicapLands
	jr nc, MSim_NotPlayedOut
	ld a, [wCurMoveNum]
	push af
	ld a, c
	ld [wCurMoveNum], a
	ld hl, wPlayerSubStatus5
	set SUBSTATUS_ENCORED, [hl]
	ld b, MSIM_ENCORE_TURNS
	call MSim_HandicapRun
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_ENCORED, [hl]
	pop bc
	push af
	ld a, b
	ld [wCurMoveNum], a
	jr MSim_HandicapDone

MSim_DisableWins:
; The player's last move can't be used for MSIM_DISABLE_TURNS turns.
	ld a, [wPlayerDisableCount]
	and a
	jr nz, MSim_NotPlayedOut
	ld a, [wLastPlayerCounterMove]
	cp STRUGGLE
	jr z, MSim_NotPlayedOut
	call MSim_PlayerMoveSlot
	jr nc, MSim_NotPlayedOut
	call MSim_HandicapLands
	jr nc, MSim_NotPlayedOut
	; its PP to 0 (the sim skips moves without PP)
	ld hl, wBattleMonPP
	ld b, 0
	add hl, bc
	ld a, [hl]
	push af
	push hl
	ld [hl], 0
	ld b, MSIM_DISABLE_TURNS
	call MSim_HandicapRun
	pop hl
	pop bc
	ld [hl], b
	push af
	; fallthrough

MSim_HandicapDone:
; (af pushed: the run's result) The player's mon's hits as they are again.
; nz, with carry if it won.
	newfarcall MSim_ComputeHits
	pop af
	ld a, 1
	jr c, .won
	and a
	ret
.won
	and a
	scf
	ret

MSim_HandicapLands:
; Carry if a move that handicaps the player's mon lands before it acts: the
; enemy's mon moves first, and no Magic Bounce.
	ld a, [wMSimFlags]
	and 1 << MSIM_E_FASTER_F
	ret z
	newfarcall AI_MagicBounceBlocksMove
	ccf
	ret

MSim_HandicapRun:
; The enemy's mon spends its first turn on the move, then the fight plays out
; with the player's mon handicapped. Carry if it wins within b turns.
	push bc
	newfarcall MSim_ComputeDamages
	ld a, MSIM_T1_STATUS
	ld [wMSimT1Kind], a
	xor a
	ld [wMSimT1Effect], a
	newfarcall MSim_RunVsSetup
	pop bc
	ret nc
	ld a, MSIM_MAX_TURNS + 1
	ld hl, wMSimTurns
	sub [hl] ; the turn it won on
	dec a
	cp b ; carry if within b turns
	ret

MSim_PlayerMoveSlot:
; a = a move: carry and c = its slot in the player's mon's moves, if it's
; there with PP left.
	and a
	ret z
	ld b, a
	ld hl, wBattleMonMoves
	ld c, 0
.loop
	ld a, [hli]
	cp b
	jr z, .found
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
	and a
	ret
.found
	ld hl, wBattleMonPP
	ld b, 0
	add hl, bc
	ld a, [hl]
	and PP_MASK
	ret z
	scf
	ret

MSim_EncoreMoveOK:
; c = slot: carry if the player's mon can be locked into that move in the
; sim: an attack (not Counter, Mirror Coat, U-turn / Volt Switch or
; Explosion), or a status move that changes nothing in the 1-on-1 (hazards,
; Safeguard...; a status move only when the enemy's mon has a status
; already).
	ld hl, wBattleMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	cp ENCORE
	jr z, .no
	dec a
	ld hl, Moves
	ld bc, MOVE_LENGTH
	call AddNTimes
	push hl
	ld bc, MOVE_EFFECT
	add hl, bc
	ld a, BANK(Moves)
	call GetFarByte
	ld e, a
	pop hl
	ld bc, MOVE_POWER
	add hl, bc
	ld a, BANK(Moves)
	call GetFarByte
	and a
	ld a, e
	jr z, .status
	ld hl, .BadAttacks
	call IsInByteArray
	ccf
	ret
.status
	ld hl, .HarmlessStatus
	push af
	call IsInByteArray
	pop de ; d = effect
	ret c
	ld a, [wEnemyMonStatus]
	and a
	jr z, .no
	ld a, d
	ld hl, .Statuses
	jmp IsInByteArray
.no
	and a
	ret

.BadAttacks:
	db EFFECT_COUNTER
	db EFFECT_MIRROR_COAT
	db EFFECT_HIT_AND_SWITCH
	db EFFECT_EXPLOSION
	db -1

.HarmlessStatus:
	db EFFECT_SPIKES
	db EFFECT_TOXIC_SPIKES
	db EFFECT_STEALTH_ROCK
	db EFFECT_STICKY_WEB
	db EFFECT_SAFEGUARD
	db EFFECT_MIST
	db EFFECT_FOCUS_ENERGY
	db EFFECT_SPLASH
	db EFFECT_FORESIGHT
	db EFFECT_MEAN_LOOK
	db EFFECT_HEAL_BELL
	db EFFECT_TAUNT
	db EFFECT_SPITE
	db EFFECT_DEFOG
	db -1

.Statuses:
; (they fail on a mon that has a status)
	db EFFECT_SLEEP
	db EFFECT_POISON
	db EFFECT_TOXIC
	db EFFECT_PARALYZE
	db EFFECT_BURN
	db -1
