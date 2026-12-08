_FindPartyMonThatSpecies::
; Find species b in your party.
; If you have no Pokemon, returns c = -1 and z.
; If that species is in your party, returns its location in c, and nz.
; Otherwise, returns z.
	ld c, -1
	ld hl, wPartySpecies
.loop
	ld a, [hli]
	cp -1
	ret z
	inc c
	live_to_static ; the party holds live species; b is a static ID
	cp b
	jr nz, .loop
	ld a, $1
	and a
	ret
