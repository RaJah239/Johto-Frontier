CrashScreen::
; Show which error stopped the game, then halt (Crash jumps here with
; interrupts off, sp reset and e = the error code, ERR_*). Uses no WRAM, so it
; works whatever state the game crashed in.
	xor a
	ldh [rNR52], a ; sound off

; turn the LCD off in VBlank
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr z, .lcd_off
.wait_vblank
	ldh a, [rLY]
	cp LY_VBLANK
	jr c, .wait_vblank
	xor a
	ldh [rLCDC], a
.lcd_off
	xor a
	ldh [rSCX], a
	ldh [rSCY], a

; attributes: palette 0, tiles from VRAM bank 0
	ld a, 1
	ldh [rVBK], a
	ld hl, vBGMap0
	ld bc, BG_MAP_WIDTH * BG_MAP_HEIGHT
	xor a
	rst ByteFill
	xor a
	ldh [rVBK], a

; the font at tiles $80-$ff, the space tile blank
	push de
	ld a, BANK(Font)
	ld hl, Font
	ld de, vTiles1
	ld bc, $80 * LEN_1BPP_TILE
	call FarCopyBytesDouble
	ld hl, vTiles2 tile " "
	ld bc, 1 tiles
	xor a
	rst ByteFill
	ld hl, vBGMap0
	ld bc, BG_MAP_WIDTH * BG_MAP_HEIGHT
	ld a, " "
	rst ByteFill
	pop de
	ld b, e ; the error code (.PlaceLines uses de)

; white text on blue
	ld a, 1 << rBGPI_AUTO_INCREMENT
	ldh [rBGPI], a
	ld hl, .Palette
	ld c, 1 palettes
.palette
	ld a, [hli]
	ldh [rBGPD], a
	dec c
	jr nz, .palette

	ld hl, .Message
	ld de, vBGMap0 + 2 * BG_MAP_WIDTH + 1
	call .PlaceLines

; the error number and name
	ld a, b
	cp NUM_ERR_CODES
	jr c, .known
	ld a, NUM_ERR_CODES
.known
	push af
	add "0"
	ld [vBGMap0 + 11 * BG_MAP_WIDTH + 8], a
	pop af
	add a
	ld c, a
	ld b, 0
	ld hl, .ErrorNames
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, vBGMap0 + 13 * BG_MAP_WIDTH + 1
	call .PlaceLines

	ld a, (1 << rLCDC_ENABLE) | (1 << rLCDC_BG_PRIORITY)
	ldh [rLCDC], a
.halt
	jr .halt

.PlaceLines:
; Copy the "@"-terminated lines at hl to the BG map at de, a line per BG row;
; "<NEXT>" starts a new row. Ends at "<DONE>".
	push de
.line
	ld a, [hli]
	cp "@"
	jr z, .next_line
	cp "<DONE>"
	jr z, .done
	ld [de], a
	inc de
	jr .line
.next_line
	pop de
	ld a, e
	add BG_MAP_WIDTH
	ld e, a
	adc d
	sub e
	ld d, a
	push de
	jr .line
.done
	pop de
	ret

.Palette:
	RGB 00, 00, 16
	RGB 00, 00, 16
	RGB 00, 00, 16
	RGB 31, 31, 31

.Message:
	db "  Johto Frontier@"
	db "------------------@"
	db "The game stopped@"
	db "because of an@"
	db "error.@"
	db "@"
	db "Please report it@"
	db "with this number.@"
	db "@"
	db "Error:<DONE>"

.ErrorNames:
	table_width 2
	dw .Rst0           ; ERR_RST_0
	dw .Rst38          ; ERR_RST_38
	dw .StackOverflow  ; ERR_STACK_OVERFLOW
	dw .StackUnderflow ; ERR_STACK_UNDERFLOW
	dw .SRAMMismatch   ; ERR_SRAM_MISMATCH
	assert_table_length NUM_ERR_CODES
	dw .Unknown

.Rst0:           db "rst 00h<DONE>"
.Rst38:          db "rst 38h<DONE>"
.StackOverflow:  db "Stack overflow<DONE>"
.StackUnderflow: db "Stack underflow<DONE>"
.SRAMMismatch:   db "SRAM mismatch: the@"
                 db "save was changed@"
                 db "outside the game.<DONE>"
.Unknown:        db "Unknown<DONE>"
