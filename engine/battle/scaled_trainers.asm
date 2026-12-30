; Scaled trainer auto-evolution (see engine/battle/read_trainer_party.asm).
; Regular trainer Pokemon evolve along ScaledTrainerEvolutions as far as
; wCurPartyLevel allows, including 3-stage lines and stage-based fallback
; levels for item/trade ([30, 36, 42]) and happiness ([15, 36, 42]) evolutions.

SECTION "Scaled Trainer Evolutions", ROMX

GetLevelCap::
; Return the current level cap in a:
; PRE_CHAMPION_LEVEL_CAP (50) before beating Lance (EVENT_BEAT_ELITE_FOUR),
; MAX_LEVEL (100) after. Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld de, EVENT_BEAT_ELITE_FOUR
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ld a, MAX_LEVEL
	jr nz, .done
	ld a, PRE_CHAMPION_LEVEL_CAP
.done
	pop bc
	pop de
	pop hl
	ret

GetAreaLevelBonus::
; Return the regional level bonus for the current map's landmark in a.
; Returns 0 if wMapGroup is 0 (no map loaded) or out of range.
; Preserves bc, de, hl.
	ld a, [wMapGroup]
	and a
	ret z
	push bc
	push hl
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	cp NUM_LANDMARKS
	jr c, .in_range
	xor a
	jr .done
.in_range
	ld c, a
	ld b, 0
	ld hl, LandmarkLevelBonuses
	add hl, bc
	ld a, [hl]
.done
	pop hl
	pop bc
	ret

ScaledTrainerEvolve::
; de = a 16-bit species index, evolved as far as wCurPartyLevel allows; where a
; species has several evolutions for the level, (wOtherTrainerID + wOTPartyCount)
; mod branch_count picks one deterministically.
; Returns carry if de changed (it evolved). Preserves hl.
	push hl
	push bc
	push de
.evolve
	ld b, 0 ; number of matching evolutions for this level
	ld hl, ScaledTrainerEvolutions
.count
	call .AtEnd
	jr z, .counted
	call .Match
	jr nc, .count
	inc b
	jr .count

.counted
	ld a, b
	and a
	jr z, .done
	ld a, [wOtherTrainerID]
	ld c, a
	ld a, [wOTPartyCount]
	add c
.mod
	sub b
	jr nc, .mod
	add b
	ld b, a ; branch index to take, 0 to count - 1
	ld hl, ScaledTrainerEvolutions
.find
	call .Match
	jr nc, .find
	ld a, b
	and a
	jr z, .take
	dec b
	jr .find

.take
	dec hl
	ld d, [hl]
	dec hl
	ld e, [hl]
	jr .evolve

.done
	pop bc ; original 16-bit species index
	ld a, e
	cp c
	jr nz, .evolved
	ld a, d
	cp b
	jr nz, .evolved
	pop bc
	pop hl
	and a
	ret

.evolved
	pop bc
	pop hl
	scf
	ret

.AtEnd:
; z if hl is at the end of ScaledTrainerEvolutions
	ld a, l
	cp LOW(ScaledTrainerEvolutions.End)
	ret nz
	ld a, h
	cp HIGH(ScaledTrainerEvolutions.End)
	ret

.Match:
; hl = the next 5-byte row (dw species, db level, dw target);
; returns carry if it evolves de at wCurPartyLevel. hl advances past the row.
	ld a, [hli]
	cp e
	jr nz, .no_match_4
	ld a, [hli]
	cp d
	jr nz, .no_match_3
	ld a, [wCurPartyLevel]
	cp [hl]
	inc hl
	inc hl
	inc hl
	ccf
	ret

.no_match_4
	inc hl
.no_match_3
	inc hl
	inc hl
	inc hl
	and a
	ret

TrainerLimitStatusMoves::
; Keep at most 1 STATUS move in the 4-move list at de (for [wCurPartySpecies]
; at [wCurPartyLevel]). Extra (older) status moves are replaced with the newest
; earlier damaging moves from the species' level-up learnset. Preserves hl.
	push hl
	push bc
	push de
	call .CountStatusMoves ; b = count, c = highest status slot (0..3)
	ld a, b
	cp 2
	jr c, .done ; 0 or 1 status moves: already fine

; Locate the species' learnset in bank [hEvosAttacksBank]
	ld a, [wCurPartySpecies]
	newfarcall GetEvosAttacksPointer
	call SkipEvolutions
	push hl ; save start of learnset

; Walk forward to the end of entries with level <= [wCurPartyLevel]
.scan_forward
	ldh a, [hEvosAttacksBank]
	call GetFarByte
	and a
	jr z, .scan_back
	ld b, a
	ld a, [wCurPartyLevel]
	cp b
	jr c, .scan_back
	inc hl
	inc hl
	inc hl
	jr .scan_forward

; Walk backwards through eligible learnset entries (3 bytes each: db lv, dw move)
.scan_back
	pop bc ; bc = start of learnset
.back_loop
	ld a, l
	cp c
	jr nz, .step_back
	ld a, h
	cp b
	jr z, .done
.step_back
	dec hl
	dec hl
	dec hl
	push bc
	push hl
	inc hl ; point to 16-bit move index
	ldh a, [hEvosAttacksBank]
	call GetFarMoveID ; a = 8-bit move ID
	pop hl
	pop bc
	and a
	jr z, .back_loop
	push bc
	ld b, a
	call .IsStatusMove
	jr z, .next_back ; skip status moves
	; Skip if already in [de..de+3]
	push hl
	ld h, d
	ld l, e
	ld c, NUM_MOVES
.dup_loop
	ld a, [hli]
	cp b
	jr z, .already_known
	dec c
	jr nz, .dup_loop
	; Replace the earliest status slot in [de..de+3]
	ld h, d
	ld l, e
	ld c, NUM_MOVES
.replace_loop
	ld a, [hl]
	call .IsStatusMove
	jr z, .do_replace
	inc hl
	dec c
	jr nz, .replace_loop
.already_known
	pop hl
	pop bc
	jr .back_loop

.do_replace
	ld [hl], b
	pop hl
	pop bc
	; Re-count status moves; stop once <= 1 remain
	push bc
	call .CountStatusMoves
	ld a, b
	pop bc
	cp 2
	jr nc, .back_loop

.done
	pop de
	pop bc
	pop hl
	ret

.next_back
	pop bc
	jr .back_loop

.CountStatusMoves:
; Returns b = number of STATUS moves in [de..de+3]. Preserves de, hl.
	push hl
	ld h, d
	ld l, e
	ld b, 0
	ld c, NUM_MOVES
.count_loop
	ld a, [hli]
	call .IsStatusMove
	jr nz, .not_status
	inc b
.not_status
	dec c
	jr nz, .count_loop
	pop hl
	ret

.IsStatusMove:
; Returns z if move a is a non-zero STATUS move. Preserves bc, de, hl.
	and a
	jr z, .not_a_status
	newfarcall MoveData_GetType
	and ~TYPE_MASK
	cp STATUS
	ret
.not_a_status
	or 1 ; nz
	ret

INCLUDE "data/trainers/landmark_level_bonuses.asm"
INCLUDE "data/trainers/scaled_evolutions.asm"
