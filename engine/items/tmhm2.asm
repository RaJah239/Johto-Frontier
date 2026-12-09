CanLearnTMHMMove:
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld hl, wBaseTMHM
	push hl

	ld a, [wPutativeTMHMMove]
	ld b, a
	ld c, 0
	; wPutativeTMHMMove is a static identity here (TM/tutor/dex/menu values),
	; never a live handle, so nothing is allocated. Above NUM_ATTACKS: refuse.
	cp NUM_ATTACKS + 1
	jr nc, .end
	ld hl, TMHMMoves
.loop
	ld a, [hli]
	cp b
	jr z, .low_match
	inc a
	jr nz, .skip_high
	ld a, [hli]
	inc a
	jr z, .end ; $ffff terminator
	jr .next ; a word ending in $ff is not the terminator
.skip_high
	inc hl
.next
	inc c
	jr .loop

.low_match
	ld a, [hli]
	and a
	jr nz, .next ; an extended word never matches a static live move
.found
	pop hl
	ld b, CHECK_FLAG
	push de
	ld d, 0
	predef SmallFarFlagAction
	pop de
	ret

.end
	pop hl
	ld c, 0
	ret

GetTMHMMove:
	ld a, [wTempTMHM]
	dec a
	ld hl, TMHMMoves
	ld b, 0
	ld c, a
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hl]
	and a
	jr nz, .refuse ; an extended word has no static live byte
	ld a, c
	cp NUM_ATTACKS + 1
	jr c, .store
.refuse
	xor a ; absent: never a truncated or substituted move
.store
	ld [wTempTMHM], a
	ret

INCLUDE "data/moves/tmhm_moves.asm"
