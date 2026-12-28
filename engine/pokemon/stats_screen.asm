; Helpers the summary screen (engine/pokemon/summary_screen.asm) and others
; share, from the old stats screen.


; Stop a looping idle (ANIM_MON_MENU) before leaving the mon, so the
; frontpic is back to its base pic and the next page is not overwritten
StatsScreen_StopIdleAnim:
	ld hl, wStatsScreenFlags
	bit 6, [hl]
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokeAnimLoopStop)
	ldh [rSVBK], a
	ld a, TRUE
	ld [wPokeAnimLoopStop], a
	pop af
	ldh [rSVBK], a
.loop
	farcall SetUpPokeAnim
	jr nc, .loop
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokeAnimLoopStop)
	ldh [rSVBK], a
	xor a
	ld [wPokeAnimLoopStop], a
	pop af
	ldh [rSVBK], a
	ld hl, wStatsScreenFlags
	res 6, [hl]
	ret

StatsScreen_CopyToTempMon:
	ld a, [wMonType]
	cp BUFFERMON
	jr nz, .not_tempmon
	ld a, [wBufferMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld hl, wBufferMon
	ld de, wTempMon
	ld bc, PARTYMON_STRUCT_LENGTH
	call CopyBytes
	jr .done

.not_tempmon
	farcall CopyMonToTempMon
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .done
	ld a, [wMonType]
	cp BOXMON
	jr c, .done
	farcall CalcTempmonStats
.done
	and a
	ret

CopyNatureName::
; Copy nature name (e = 0..NUM_NATURES-1) to wStringBuffer1.
	ld a, e
	cp NUM_NATURES
	jr c, .valid
	xor a
.valid
	ld hl, NatureNamePointers
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wStringBuffer1
	jmp CopyName2

NatureNamePointers:
	table_width 2
	dw .Hardy
	dw .Lonely
	dw .Brave
	dw .Adamant
	dw .Naughty
	dw .Bold
	dw .Docile
	dw .Relaxed
	dw .Impish
	dw .Lax
	dw .Timid
	dw .Hasty
	dw .Serious
	dw .Jolly
	dw .Naive
	dw .Modest
	dw .Mild
	dw .Quiet
	dw .Bashful
	dw .Rash
	dw .Calm
	dw .Gentle
	dw .Sassy
	dw .Careful
	dw .Quirky
	assert_table_length NUM_NATURES

.Hardy:   db "Hardy@"
.Lonely:  db "Lonely@"
.Brave:   db "Brave@"
.Adamant: db "Adamant@"
.Naughty: db "Naughty@"
.Bold:    db "Bold@"
.Docile:  db "Docile@"
.Relaxed: db "Relaxed@"
.Impish:  db "Impish@"
.Lax:     db "Lax@"
.Timid:   db "Timid@"
.Hasty:   db "Hasty@"
.Serious: db "Serious@"
.Jolly:   db "Jolly@"
.Naive:   db "Naive@"
.Modest:  db "Modest@"
.Mild:    db "Mild@"
.Quiet:   db "Quiet@"
.Bashful: db "Bashful@"
.Rash:    db "Rash@"
.Calm:    db "Calm@"
.Gentle:  db "Gentle@"
.Sassy:   db "Sassy@"
.Careful: db "Careful@"
.Quirky:  db "Quirky@"

StatsScreen_LoadTextboxSpaceGFX:
	push hl
	push de
	push bc
	push af
	call DelayFrame
	ldh a, [rVBK]
	push af
	ld a, $1
	ldh [rVBK], a
	ld de, TextboxSpaceGFX
	lb bc, BANK(TextboxSpaceGFX), 1
	ld hl, vTiles2 tile " "
	call Get2bpp
	pop af
	ldh [rVBK], a
	jmp PopAFBCDEHL

CheckFaintedFrzSlp:
	ld hl, MON_HP
	add hl, bc
	ld a, [hli]
	or [hl]
	jr z, .fainted_slp
	ld hl, MON_STATUS
	add hl, bc
	ld a, [hl]
	and SLP_MASK
	jr nz, .fainted_slp
	and a
	ret

.fainted_slp
	scf
	ret
