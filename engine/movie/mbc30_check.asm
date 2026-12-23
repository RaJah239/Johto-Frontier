CheckMBC30::
; The ROM is 4 MB, so it needs an MBC30's 8-bit ROM bank register. An emulator or
; flashcart that treats it as a 2 MB MBC3 reads bank $7f for bank $ff. Return if
; the marker in bank $ff is there, else show a message forever (A turns its two
; pages): the save is not touched. Everything used here must be in banks $00-$7f.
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
	ld a, HIGH(vBGMap0)
	ldh [hBGMapAddress + 1], a
	xor a ; LOW(vBGMap0)
	ldh [hBGMapAddress], a

	ld de, Font
	ld hl, vTiles1
	lb bc, BANK(Font), $80
	call Get1bpp

.loop
	ld de, .Page1
	call .ShowPage
	ld de, .Page2
	call .ShowPage
	jr .loop

.ShowPage:
; Show the page at de until A is pressed.
	push de
	call ClearTilemap
	pop de
	hlcoord 1, 1
	call PlaceString
	call WaitBGMap
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call SetDefaultBGPAndOBP
.wait
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	and A_BUTTON
	jr z, .wait
	ret

.Page1:
	db   "This emulator or"
	next "flashcart does not"
	next "support the MBC30"
	next "cartridge type."
	next ""
	next "Please switch to"
	next "one that does."
	next ""
	next "A: Next page@"

.Page2:
	db   "Try SameBoy, mGBA,"
	next "BGB or any other"
	next "that supports"
	next "MBC30."
	next ""
	next "In RetroArch, use"
	next "the mGBA or"
	next "SameBoy core."
	next "A: Previous page@"
