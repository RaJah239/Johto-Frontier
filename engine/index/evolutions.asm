; A=bank, HL=method boundary. Return HL=first level/move pair after zero.
; Only methods are tested for terminators. BC/DE, banks and stack preserved.
SkipSpeciesEvolutions::
	push bc
	push de
	ld e, a
.loop
	ld a, e
	call GetFarByte
	inc hl
	and a
	jr z, .done
	cp EVOLVE_STAT
	jr nz, .ordinary
	inc hl ; stat comparison parameter
.ordinary
	inc hl ; method parameter
	inc hl ; target low
	inc hl ; target high
	jr .loop
.done
	pop de
	pop bc
	ret
