SECTION "Far Species Bridge", ROM0
; A:HL = ROM word. Same outputs, source HL unchanged, no bank side effects.
GetFarSpeciesID::
	push hl
	call GetFarWord
	newfarcall GetStaticSpeciesID
	pop hl
	ret

IF DEF(DYNAMIC_SPECIES)
SECTION "Far Species Bridge Live", ROM0
; As GetFarSpeciesID, then bind the static ID to a live handle for the dex
; owner. Carry and A = 0 when the word is unavailable.
GetFarSpeciesIDLive::
	call GetFarSpeciesID
	ret c
	static_to_live SPECIES_OWNER_DEX
	ret
ENDC
