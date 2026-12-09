KnowsMove:
	ld a, MON_MOVES
	call GetPartyParamLocation
	ld a, [wPutativeTMHMMove]
	ld b, a
	ld c, NUM_MOVES
.loop
	ld a, [hli]
IF DEF(DYNAMIC_MOVES)
	cp b ; a live handle on both sides: teaching flows acquire it first
ELSE
	cp_move_b ; wPutativeTMHMMove is a static identity here
ENDC
	jr z, .knows_move
	dec c
	jr nz, .loop
	and a
	ret

.knows_move
	ld hl, .KnowsMoveText
	call PrintText
	scf
	ret

.KnowsMoveText:
	text_far _KnowsMoveText
	text_end
