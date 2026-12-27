; LCD handling

LCDGeneric::
	push af
; At this point it's assumed we're in BANK(wLYOverrides)!
	push bc
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	jr c, .continue
	xor a
.continue
	ld c, a
	ld b, HIGH(wLYOverrides)
	ld a, [bc]
	ld b, a
	ldh a, [hLCDCPointer]
	ld c, a
	ld a, b
	ldh [c], a
	pop bc
	pop af
	reti

LCDDexGrid::
; Grid Pokedex (engine/pokedex/pokedex_grid.asm): every row of minis has its
; own colors in OBJ palettes 0-4. On each HBlank from wDexGridLCDLine, set
; colors 1-2 of the next palette (from the second row: DexGrid_VBlankHook
; sets the top row's).
	push af
	push hl
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDexGridLCDLine)
	ldh [rSVBK], a
	ld hl, wDexGridLCDLine
	ldh a, [rLY]
	sub [hl]
	cp DEXGRID_LCD_SLACK
	jr nc, .done
	inc hl
	ld a, [hli]
	ldh [rOBPI], a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld c, LOW(rOBPD)
rept 2 * PAL_COLOR_SIZE
	ld a, [hli]
	ldh [c], a
endr
	; the next palette: the next column, else the next row, else the top
	ld b, h
	ld c, l
	ld hl, wDexGridLCDOBPI
	ld a, [hl]
	add 1 palettes
	cp (1 << rOBPI_AUTO_INCREMENT) | (DEXGRID_LCD_COLS palettes) | PAL_COLOR_SIZE
	jr nz, .same_row
	ld a, (1 << rOBPI_AUTO_INCREMENT) | PAL_COLOR_SIZE
	ld [hld], a
	; past the bottom row's palettes: idle until VBlank (the grid may start on
	; any line: DexGrid_VBlankHook, FieldGuide_VBlankHook)
	ld a, c
	cp LOW(wDexGridLCDPals + DEXGRID_LCD_CELLS * 2 * PAL_COLOR_SIZE)
	ld a, DEXGRID_LCD_IDLE_LINE
	jr z, .store
	ld a, [hl]
	add DEXGRID_LCD_ROW_H - (DEXGRID_LCD_COLS - 1)
	jr .store
.same_row
	ld [hld], a
	ld a, [hl]
	inc a
.store
	ld [hli], a
	inc hl
	ld a, c
	ld [hli], a
	ld [hl], b
.done
	pop af
	ldh [rSVBK], a
	pop bc
	pop hl
	pop af
	reti

; The VBlank hooks (hVBlankHookFunction) of the grids, each in a gap of ROM0
	PUSHS
SECTION "DexGrid_VBlankHook", ROM0
DexGrid_VBlankHook::
; Called at the start of VBlank while the grid Pokedex shows: the top row's
; mini palettes, then LCDDexGrid goes on from the second.
	ld e, DEXGRID_LCD_FIRST_LINE + DEXGRID_LCD_ROW_H
	jmp DexGrid_TopRowPals

SECTION "FieldGuide_VBlankHook", ROM0
FieldGuide_VBlankHook::
; The same for the Field Guide's grid (engine/pokedex/field_guide.asm), higher up
	ld e, GUIDE_LCD_FIRST_LINE + DEXGRID_LCD_ROW_H
	jmp DexGrid_TopRowPals
	POPS

DexGrid_TopRowPals::
; e = the second row's first line
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDexGridLCDPals)
	ldh [rSVBK], a
	ld hl, wDexGridLCDPals
	lb bc, (1 << rOBPI_AUTO_INCREMENT) | PAL_COLOR_SIZE, LOW(rOBPD)
	ld d, DEXGRID_LCD_COLS
.loop
	ld a, b
	ldh [rOBPI], a
rept 2 * PAL_COLOR_SIZE
	ld a, [hli]
	ldh [c], a
endr
	ld a, b
	add 1 palettes
	ld b, a
	dec d
	jr nz, .loop
	ld a, e
	ld [wDexGridLCDLine], a
	ld a, (1 << rOBPI_AUTO_INCREMENT) | PAL_COLOR_SIZE
	ld [wDexGridLCDOBPI], a
	ld a, l
	ld [wDexGridLCDPtr], a
	ld a, h
	ld [wDexGridLCDPtr + 1], a
	pop af
	ldh [rSVBK], a
	ret

LCDBillsPC1::
	; Write boxmon palettes
	push af
	ldh a, [rSTAT]
	bit rSTAT_LYC_CMP, a
	jr z, .donepc
	push hl
	push bc
	ld c, LOW(rBGPD)
	ld hl, wBillsPC_CurMonPals + 4

	; start of VRAM writes
	; second box mon
	ld a, $80 | $2a
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr

	; third box mon
	ld a, $80 | $32
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr

	; fourth box mon
	ld a, $80 | $3a
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr
	; end of VRAM writes

	; prepare for partymon write
	ld a, LOW(LCDBillsPC2)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDBillsPC2)
	ldh [hFunctionTargetHi], a
	ld a, JP_INSTRUCTION
	ldh [hFunctionInstruction], a
	pop bc
	pop hl
.donepc
	pop af
	reti

LCDBillsPC2::
	push af
	push hl
	push bc
	ld c, LOW(rBGPD)
	ld hl, wBillsPC_CurPartyPals

	; start of VRAM writes
	; first party mon
	ld a, $80 | $12
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr

	; second party mon
	ld a, $80 | $1a
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr

	; first box mon
	ld a, $80 | $22
	ldh [rBGPI], a
rept 4
	ld a, [hli]
	ldh [c], a
endr
	; end of VRAM writes

	; prepare for next write
	push de
	ldh a, [rLYC]
	cp 135
	jr nz, .increase_lyc
	sub 16 * 5
.increase_lyc
	add 16
	ldh [rLYC], a

	; Since we write the next palette at the bottom row, we actually want to
	; copy not the upcoming palette, but the one after that.
	sub 55
	cp $50
	jr c, .got_result
	xor a
.got_result
	rrca
	ld c, a
	add a
	add c
	ld c, a
	ld b, 0

	; Copies party+mon palettes
	ld hl, wBillsPC_PalList
	add hl, bc
	ld de, wBillsPC_CurPals
	ld c, 24
	call CopyBytes
	ld a, LOW(LCDBillsPC3)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDBillsPC3)
	ldh [hFunctionTargetHi], a
	ld a, JP_INSTRUCTION
	ldh [hFunctionInstruction], a
	pop de
	pop bc
	pop hl
	pop af
	reti

LCDBillsPC3:
; Writes white or box background to color0 for BG3
	push af
	push hl
	push bc
	push de
	ldh a, [rSVBK]
	push af
	ld a, BANK("GBC Video")
	ldh [rSVBK], a

	ld c, LOW(rBGPD)
	ldh a, [rLY]
	cp $8a
	ld hl, wBGPals1
	jr nc, .got_pal
	ld hl, wBGPals1 palette $4
.got_pal

	; start of VRAM writes
	; BG3 color 0
	ld a, $80 | $18
	ldh [rBGPI], a
rept 2
	ld a, [hli]
	ldh [c], a
endr
	; end of VRAM writes

	pop af
	ldh [rSVBK], a
	ld a, LOW(LCDBillsPC1)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDBillsPC1)
	ldh [hFunctionTargetHi], a
	ld a, JP_INSTRUCTION
	ldh [hFunctionInstruction], a
	pop de
	pop bc
	pop hl
	pop af
	reti

DisableLCD::
; Turn the LCD off

; Don't need to do anything if the LCD is already off
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	ret z

	xor a
	ldh [rIF], a
	ldh a, [rIE]
	ld b, a

; Disable VBlank
	res VBLANK, a
	ldh [rIE], a

.wait
; Wait until VBlank would normally happen
	ldh a, [rLY]
	cp LY_VBLANK + 1
	jr nz, .wait

	ldh a, [rLCDC]
	and ~(1 << rLCDC_ENABLE)
	ldh [rLCDC], a

	xor a
	ldh [rIF], a
	ld a, b
	ldh [rIE], a
	ret

EnableLCD::
	ldh a, [rLCDC]
	set rLCDC_ENABLE, a
	ldh [rLCDC], a
	ret
