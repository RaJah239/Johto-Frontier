GiveDratini:
; if wScriptVar is 0 or 1, change the moveset of the last Dratini in the party.
;  0: give it a special moveset with Extremespeed.
;  1: give it the normal moveset of a level 15 Dratini.

	ld a, [wScriptVar]
	cp $2
	ret nc
	ld bc, wPartyCount
	ld a, [bc]
	ld hl, MON_SPECIES
	call .GetNthPartyMon
	ld a, [bc]
	ld c, a
	ld de, PARTYMON_STRUCT_LENGTH
.CheckForDratini:
; start at the end of the party and search backwards for a Dratini
	ld a, [hl]
	cp_species MAGIKARP
	jr z, .GiveMoveset
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	dec c
	jr nz, .CheckForDratini
	ret

.GiveMoveset:
	push hl
	ld a, [wScriptVar]
	ld hl, .Movesets
	ld bc, .Moveset1 - .Moveset0
	call AddNTimes

	; get address of mon's first move
	pop de
	inc de
	inc de

.GiveMoves:
IF DEF(DYNAMIC_MOVES)
	; Acquire every handle first so a failure leaves the moveset untouched.
	push de ; the first move slot
	ld de, wListMoves_MoveIndicesBuffer ; rooted staging
	xor a
	ld [de], a
	inc de
	ld [de], a
	inc de
	ld [de], a
	inc de
	ld [de], a
	ld de, wListMoves_MoveIndicesBuffer ; zeroed: a short list ends in 0
.acquire
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	jr z, .acquired
	push hl
	push de
	ld h, b
	ld l, c
	word_to_live_move
	pop de
	pop hl
	jr c, .fail
	ld [de], a
	inc de
	jr .acquire

.acquired
	pop de
	ld hl, wListMoves_MoveIndicesBuffer
	ld b, NUM_MOVES
.write
	ld a, [hli]
	and a
	ret z
	ld [de], a
	push hl
	push de
	dec a
	move_field MOVE_PP
	ld hl, MON_PP - MON_MOVES
	pop de
	push de
	add hl, de
	ld [hl], a
	pop de
	pop hl
	inc de
	dec b
	jr nz, .write
	ret

.fail
	pop de
	ret

ELSE
	ld a, [hli]
	ld b, a ; low byte of the move word
	ld a, [hli]
	and a
	ret nz ; an extended word has no static live byte: stop here
	ld a, b
	and a ; is the move 00?
	ret z ; if so, we're done here
	cp NUM_ATTACKS + 1
	ret nc

	push hl
	push de
	ld [de], a ; give the Pokémon the new move

	; get the PP of the new move
	dec a
	move_field MOVE_PP

	; get the address of the move's PP and update the PP
	ld hl, MON_PP - MON_MOVES
	add hl, de
	ld [hl], a

	pop de
	pop hl
	inc de
	jr .GiveMoves

ENDC

.Movesets:
.Moveset0:
; Dratini does not normally learn Extremespeed. This is a special gift.
	dw WRAP
	dw THUNDER_WAVE
	dw TACKLE
	dw EXTREMESPEED
	dw 0
.Moveset1:
; This is the normal moveset of a level 15 Dratini
	dw WRAP
	dw LEER
	dw THUNDER_WAVE
	dw TACKLE
	dw 0

.GetNthPartyMon:
; inputs:
; hl must be set to 0 before calling this function.
; a must be set to the number of Pokémon in the party.

; outputs:
; returns the address of the last Pokémon in the party in hl.
; sets carry if a is 0.

	ld de, wPartyMon1
	add hl, de
	and a
	jr z, .EmptyParty
	dec a
	ret z
	ld de, PARTYMON_STRUCT_LENGTH
.loop
	add hl, de
	dec a
	jr nz, .loop
	ret

.EmptyParty:
	scf
	ret
