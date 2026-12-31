CanLearnTMHMMove::
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData

	ld a, [wPutativeTMHMMove]
	call FindTMHMMove
	jr nc, .end

	ld hl, wBaseTMHM
	ld b, CHECK_FLAG
	push de
	ld d, 0
	farcall SmallFarFlagAction
	pop de
	ret

.end
	ld c, 0
	ret

FindTMHMMove:
; in: a = move ID
; out: carry and c = its position in TMHMMoves if it is listed; preserves de
; Compares as indexes, so the search allocates no IDs.
	push de
	call GetMoveIndexFromID
	ld d, h
	ld e, l
	ld c, 0
	ld hl, TMHMMoves
.loop
	ld a, [hli]
	ld b, a
	or [hl]
	jr z, .done ; end of the list (nc)
	ld a, b
	cp e
	ld a, [hli]
	jr nz, .next
	cp d
	jr z, .found
.next
	inc c
	jr .loop

.found
	scf
.done
	pop de
	ret

GetTMHMMove::
	ld a, [wTempTMHM]
	dec a
	ld hl, TMHMMoves
	ld b, 0
	ld c, a
	add hl, bc
	add hl, bc
	call GetMoveIDFromHL
	ld [wTempTMHM], a
	ret

INCLUDE "data/moves/tmhm_moves.asm"
