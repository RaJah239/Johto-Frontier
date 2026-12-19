ApplyWildAreaSpecialMove::
; Called from LoadEnemyMon (.WildMoves) right after FillMoves.
; If the current wild encounter matches an entry in WildAreaSpecialMoves for
; the current landmark and wCurPartySpecies, place that move as the last move
; in wEnemyMonMoves (shifting out slot 1 if all 4 slots are full).
	ld a, [wBattleMode]
	cp WILD_BATTLE
	ret nz

	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	ld d, a ; current landmark
	ld a, [wCurPartySpecies]
	ld e, a ; wild species

	ld hl, WildAreaSpecialMoves
.loop
	ld a, [hli]
	cp -1
	ret z
	cp d
	jr nz, .skip_entry
	ld a, [hli]
	cp e
	jr nz, .next_entry
	ld b, [hl] ; b = special move
	jr .apply_move

.skip_entry
	inc hl
.next_entry
	inc hl
	jr .loop

.apply_move
; Do not add a duplicate if the wild mon already knows the special move.
	ld hl, wEnemyMonMoves
	ld c, NUM_MOVES
.check_dup
	ld a, [hli]
	cp b
	ret z
	dec c
	jr nz, .check_dup

; Place the special move in the first empty slot, if any.
	ld hl, wEnemyMonMoves
	ld c, NUM_MOVES
.find_empty
	ld a, [hl]
	and a
	jr z, .write_move
	inc hl
	dec c
	jr nz, .find_empty

; All 4 slots are full: shift slots 2-4 into slots 1-3 and write slot 4.
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonMoves + 1
	ld c, NUM_MOVES - 1
.shift
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .shift

.write_move
	ld [hl], b
	ret
