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

IF DEF(DYNAMIC_MOVES)
CanLearnTMHMLive::
; The teaching flows' form of CanLearnTMHMMove: wPutativeTMHMMove is a live
; handle, matched by its full stable word against TMHMMoves (a word above 255 is
; never truncated). c = 1 if wCurPartySpecies can learn it, else 0.
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld a, [wPutativeTMHMMove]
	newfarcall MoveLiveWord
	jr c, .fail
	push de
	ld d, b
	ld e, c
	ld c, 0
	ld hl, TMHMMoves
.loop
	ld a, [hli]
	ld b, a
	ld a, [hli]
	cp d
	jr nz, .diff
	ld a, b
	cp e
	jr z, .found
.next
	inc c
	jr .loop
.diff
	and b
	inc a
	jr nz, .next ; not the $ffff terminator
	pop de
.fail
	ld c, 0
	ret

.found
	ld hl, wBaseTMHM
	ld b, CHECK_FLAG
	ld d, 0
	predef SmallFarFlagAction
	pop de
	ret

; wTempTMHM = a TM/HM/tutor number -> HL = its stable word; carry when the
; number is out of range or the word is not installed.
GetTMHMWord::
	ld a, [wTempTMHM]
	dec a
	cp NUM_TM_HM_TUTOR
	jr nc, .fail
	ld hl, TMHMMoves
	ld b, 0
	ld c, a
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	newfarcall GetMoveWordInstalled
	ret
.fail
	ld hl, 0
	scf
	ret

ENDC

INCLUDE "data/moves/tmhm_moves.asm"
