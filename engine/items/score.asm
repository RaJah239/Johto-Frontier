; wScore helpers: printing with thousands separators (trainer card) and
; increment/decrement from map scripts.

; ========================
; Score printing (with commas)
; ========================
PrintScoreRightAligned::
; Prints wScore with thousands separators so that its last
; tile sits just left of de (farcall clobbers hl). Used by
; the trainer card.
	push de
	call ScoreClamp
	ld hl, wStringBuffer1
	call PrintScoreWithCommas
	ld a, "@"
	ld [de], a
	; bc = -(string length); at most 9, so the low byte is enough
	ld a, e
	sub LOW(wStringBuffer1)
	cpl
	inc a
	ld c, a
	ld b, -1
	pop hl
	add hl, bc
	ld de, wStringBuffer1
	jmp PlaceString

PrintScoreWithCommas:
; Prints wScore at hl as a decimal string with thousands
; separators (e.g. "9,999,999"). Returns de = end of string.
	push hl                     ; screen position

	; wScoreValue = wScore
	ld hl, wScore
	ld de, wScoreValue
	ld bc, 3
	call CopyBytes

	; Split into 7 decimal digits, most significant first
	ld de, .places
	ld hl, wScoreDigits
	ld b, 7
.split_loop
	push bc
	push hl
	; wScorePlace = next power of ten
	ld a, [de]
	inc de
	ld [wScorePlace], a
	ld a, [de]
	inc de
	ld [wScorePlace + 1], a
	ld a, [de]
	inc de
	ld [wScorePlace + 2], a

	; Count how many times the place fits into wScoreValue
	ld c, 0
.sub_loop
	ld a, [wScoreValue + 2]
	ld hl, wScorePlace + 2
	cp [hl]
	jr c, .next_digit
	jr nz, .subtract
	ld a, [wScoreValue + 1]
	ld hl, wScorePlace + 1
	cp [hl]
	jr c, .next_digit
	jr nz, .subtract
	ld a, [wScoreValue]
	ld hl, wScorePlace
	cp [hl]
	jr c, .next_digit
.subtract
	ld a, [wScoreValue]
	ld hl, wScorePlace
	sub [hl]
	ld [wScoreValue], a
	ld a, [wScoreValue + 1]
	ld hl, wScorePlace + 1
	sbc a, [hl]
	ld [wScoreValue + 1], a
	ld a, [wScoreValue + 2]
	ld hl, wScorePlace + 2
	sbc a, [hl]
	ld [wScoreValue + 2], a
	inc c
	jr .sub_loop
.next_digit
	pop hl
	ld a, c
	ld [hli], a
	pop bc
	dec b
	jr nz, .split_loop

	; Find the first nonzero digit, skipping leading zeros.
	; c = 7 means the score is zero.
	ld hl, wScoreDigits
	ld c, 0
.find_first
	ld a, [hl]
	and a
	jr nz, .found
	inc hl
	inc c
	ld a, c
	cp 7
	jr c, .find_first

	; The score is zero: print a single "0"
	pop de
	ld a, "0"
	ld [de], a
	inc de
	ret

.found
	; hl -> first digit, c = its index
	ld a, 7
	sub c
	ld b, a                     ; digits left to print
	pop de                      ; screen position

	; The first digit never gets a separator
	ld a, [hli]
	add a, "0"
	ld [de], a
	inc de
	dec b
	ret z
	inc c                       ; index of the next digit
.emit_loop
	; Separator before digit c if (6 - c) % 3 == 2
	ld a, 6
	sub c
	cp 3
	jr c, .mod_ok
	sub 3
.mod_ok
	cp 2
	jr nz, .no_separator
	ld a, ","
	ld [de], a
	inc de
.no_separator
	ld a, [hli]
	add a, "0"
	ld [de], a
	inc de
	inc c
	dec b
	jr nz, .emit_loop
	ret

.places:
	db $40, $42, $0F ; 1000000
	db $A0, $86, $01 ; 100000
	db $10, $27, $00 ; 10000
	db $E8, $03, $00 ; 1000
	db $64, $00, $00 ; 100
	db $0A, $00, $00 ; 10
	db $01, $00, $00 ; 1

; ========================
; Score increment / decrement
; ========================
ScoreAddOne::
; Adds 1 to wScore, clamped at 9,999,999.
; Called from map scripts with callasm.
	ld a, [wScore + 2]
	cp $98
	jr c, .add
	jr nz, .clamp
	ld a, [wScore + 1]
	cp $96
	jr c, .add
	jr nz, .clamp
	ld a, [wScore]
	cp $7F
	jr nc, .clamp
.add
	ld hl, wScore
	inc [hl]
	ret nz
	inc hl
	inc [hl]
	ret nz
	inc hl
	inc [hl]
	ret
.clamp
	ld hl, wScore
	ld a, $7F
	ld [hli], a
	ld a, $96
	ld [hli], a
	ld [hl], $98
	ret

ScoreSubOne::
; Subtracts 1 from wScore, floored at 0.
; Called from map scripts with callasm.
	ld a, [wScore]
	or a
	jr nz, .low
	ld a, [wScore + 1]
	or a
	jr nz, .mid
	ld a, [wScore + 2]
	or a
	ret z
	dec a
	ld [wScore + 2], a
	ld a, $FF
	ld [wScore + 1], a
	ld [wScore], a
	ret
.low
	dec a
	ld [wScore], a
	ret
.mid
	dec a
	ld [wScore + 1], a
	ld a, $FF
	ld [wScore], a
	ret

ScoreSubThree::
; Subtracts 3 from wScore, floored at 0.
; Called from map scripts with callasm.
	ld hl, wScore
	ld a, [hl]
	sub 3
	ld [hli], a
	ret nc
	ld a, [hl]
	sub 1
	ld [hli], a
	ret nc
	ld a, [hl]
	sub 1
	ld [hl], a
	ret nc
	; went below 0
	xor a
	ld [hld], a
	ld [hld], a
	ld [hl], a
	ret

ScoreAddThree::
; Adds 3 to wScore, clamped at 9,999,999.
; Called from map scripts with callasm.
	ld hl, wScore
	ld a, [hl]
	add 3
	ld [hli], a
	jr nc, ScoreClamp
	inc [hl]
	jr nz, ScoreClamp
	inc hl
	inc [hl]
	jr z, ScoreClamp.clamp ; wrapped past $FFFFFF (garbage)
	; fallthrough

ScoreClamp:
; Ensures wScore is at most 9,999,999 (guards against
; garbage left in an old save file's padding).
	ld a, [wScore + 2]
	cp $98
	ret c
	jr nz, .clamp
	ld a, [wScore + 1]
	cp $96
	ret c
	jr nz, .clamp
	ld a, [wScore]
	cp $7F
	ret c
.clamp
	ld hl, wScore
	ld a, $7F
	ld [hli], a
	ld a, $96
	ld [hli], a
	ld [hl], $98
	ret
