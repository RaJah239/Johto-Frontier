SECTION "Far Species Bridge", ROM0
; A:HL = ROM word. Same outputs, source HL unchanged, no bank side effects.
GetFarSpeciesID::
	push hl
	call GetFarWord
	newfarcall GetStaticSpeciesID
	pop hl
	ret

SECTION "Species Cursor Bridge", ROM0

; Current ROM bank, HL cursor; advances exactly one word even on failure.
ReadSpeciesID::
	ldh a, [hROMBank]
	call GetFarSpeciesID
	inc hl
	inc hl
	ret
