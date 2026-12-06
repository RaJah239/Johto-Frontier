SECTION "Far Species Bridge", ROM0
; A:HL = ROM word. Same outputs, source HL unchanged, no bank side effects.
GetFarSpeciesID::
	push hl
	call GetFarWord
	newfarcall GetStaticSpeciesID
	pop hl
	ret
