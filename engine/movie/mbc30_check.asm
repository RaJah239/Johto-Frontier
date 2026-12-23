CheckMBC30::
; The ROM is 4 MB, so it needs an MBC30's 8-bit ROM bank register. An emulator or
; flashcart that treats it as a 2 MB MBC3 reads bank $7f for bank $ff. Return if
; the marker in bank $ff is there, else show a message forever: the save is not
; touched. Everything used here must be in banks $00-$7f.
	ld a, BANK(MBC30Marker)
	ld hl, MBC30Marker
	call GetFarWord
	ld a, h
	cp HIGH(MBC30_MARKER)
	jr nz, .unsupported
	ld a, l
	cp LOW(MBC30_MARKER)
	ret z

.unsupported
	call ClearBGPalettes
	call ClearTilemap
	ld a, HIGH(vBGMap0)
	ldh [hBGMapAddress + 1], a
	xor a ; LOW(vBGMap0)
	ldh [hBGMapAddress], a

	ld de, Font
	ld hl, vTiles1
	lb bc, BANK(Font), $80
	call Get1bpp

	ld de, .Message
	hlcoord 1, 1
	call PlaceString
	call WaitBGMap
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call SetDefaultBGPAndOBP
.loop
	call DelayFrame
	jr .loop

.Message:
	db   "This emulator or"
	next "flashcart can't run"
	next "4 MB games."
	next "Please switch to"
	next "SameBoy, mGBA or"
	next "BGB. In RetroArch,"
	next "use the mGBA or"
	next "SameBoy core.@"
