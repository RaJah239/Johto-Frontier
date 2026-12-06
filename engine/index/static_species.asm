; Dormant-activation bridge: words are ROM identities, live fields stay bytes.
; HL = global index. A = existing static ID, carry clear; invalid/unavailable
; identity returns A=0/carry set. Zero is empty; $fffe is Egg. No allocation.
; Preserves BC/DE/HL, banks, IE and stack. Replace only at activation gate.
GetStaticSpeciesID::
	ld a, h
	and a
	jr nz, .reserved
	ld a, l
	cp NUM_POKEMON + 1
	jr nc, .invalid
	and a
	ret
.reserved
	cp $ff
	jr nz, .invalid
	ld a, l
	cp $fe
	ret z
.invalid
	xor a
	scf
	ret

