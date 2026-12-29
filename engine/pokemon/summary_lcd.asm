; Summary screen H-Blank handlers (ported from Polished Crystal's home/lcd.asm).
; They show and hide the window on the lines in wSummaryScreenInterrupts, so
; the right-hand panel can be drawn on the window, and scroll the background
; for the bottom panel. ROM0 has no room for them and the LCD interrupt may
; come with any ROM bank, so SummaryScreen_InstallLCDCode copies them into
; WRAM0. Jumps between them are relative; the handler addresses they set in
; hFunctionTarget are those of the copy (SUMMARY_LCD).

	assert wSummaryScreenWindowBuffer == wBillsPC_Blank2bppTiles, \
		"wSummaryScreenWindowBuffer must start after the kept Bill's PC state"
	assert LOW(wSummaryScreenWindowBuffer) & $f == 0, \
		"wSummaryScreenWindowBuffer must be 16-byte aligned for HDMA"
	assert wSummaryScreenEnd <= wOverworldMapBlocksEnd, \
		"the summary screen RAM must not grow the Overworld Map union"
	assert HIGH(wSummaryScreenLCDCode) == HIGH(wSummaryScreenLCDCode + SUMMARY_LCD_CODE_SIZE - 1), \
		"_UpdateSound tells the summary's LCD code by its address's high byte"

DEF SUMMARY_LCD EQUS "wSummaryScreenLCDCode - SummaryScreen_LCDCode +"

SummaryScreen_InstallLCDCode:
; Copy the handlers to WRAM0 and make the window-hiding one the next.
	ld hl, SummaryScreen_LCDCode
	ld de, wSummaryScreenLCDCode
	ld bc, SummaryScreen_LCDCode.End - SummaryScreen_LCDCode
	call CopyBytes
	ld a, LOW(SUMMARY_LCD SummaryScreen_LCDCode.HideWindow)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(SUMMARY_LCD SummaryScreen_LCDCode.HideWindow)
	ldh [hFunctionTargetHi], a
	ret

SummaryScreen_LCDCode:
; Each step runs in the H-Blank of its line. Its interrupt comes a line early
; (rLYC is the line before) and waits, so one held up for up to a line is still
; on time: the window's line count only goes on while it shows, so a step a
; line out moved the rows after the next gap a line (the rows bounced). One held
; up longer runs up to 3 lines late (Polished's skipped it, showing the frame
; without that step and the steps after it: a flicker).
.HideWindow:
	push af
	call SUMMARY_LCD .Due
	jr c, .Done
	ld a, 200
	ldh [rWX], a
	jr .Progress

.ShowWindow:
	push af
	call SUMMARY_LCD .Due
	jr c, .Done
	ldh a, [hWX]
	ldh [rWX], a
	jr .Progress

.ScrollBackground:
	push af
	call SUMMARY_LCD .Due
	jr c, .Done
	ldh a, [rSCY]
	add 4
	ldh [rSCY], a
	jr .Progress

.Due:
; nc in the H-Blank of the step's line (rLYC + 1), or up to 3 lines after it
	push hl
	ld hl, rLYC
	ldh a, [rLY]
	sub [hl]
	jr z, .next_line
	dec a
	jr z, .wait_hblank
	pop hl
	cp 4
	ccf
	ret

.next_line
	ldh a, [rLY]
	cp [hl]
	jr z, .next_line
.wait_hblank
	pop hl
.wait_mode_0
	ldh a, [rSTAT]
	and %11 ; mode
	jr nz, .wait_mode_0
	ret ; nc

.Progress:
	push hl
	push bc
	ld b, 0
	ld a, [wSummaryScreenStep]
	ld c, a
	ld hl, wSummaryScreenInterrupts
	add hl, bc
	ld a, [hli]
	inc a
	jr nz, .continue
	; return to start of list
	ld [wSummaryScreenStep], a
	ld hl, wSummaryScreenInterrupts
	ld a, [hli]
	inc a
.continue
	sub 2 ; the line before the step's
	ldh [rLYC], a
	ld a, [hl]
	assert SUMMARY_LCD_SHOW_WINDOW == 1
	dec a
	ld hl, SUMMARY_LCD .ShowWindow
	jr z, .setupNext
	assert SUMMARY_LCD_SCROLL_BACKGROUND == 2
	dec a
	ld hl, SUMMARY_LCD .ScrollBackground
	jr z, .setupNext
	ld hl, SUMMARY_LCD .HideWindow
.setupNext
	ld a, l
	ldh [hFunctionTargetLo], a
	ld a, h
	ldh [hFunctionTargetHi], a

	; proceed to next step
	ld hl, wSummaryScreenStep
	inc [hl]
	inc [hl]
	pop bc
	pop hl
.Done:
	pop af
	reti
.End:
	assert .End - SummaryScreen_LCDCode == SUMMARY_LCD_CODE_SIZE, \
		"SUMMARY_LCD_CODE_SIZE must match the handlers' size"
