GiveMoney::
	ld a, 3
	call AddMoney
	ld bc, MaxMoney
	ld a, 3
	call CompareMoney
	jr z, .not_maxed_out
	jr c, .not_maxed_out
	ld hl, MaxMoney
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	scf
	ret

.not_maxed_out
	and a
	ret

MaxMoney:
	dt MAX_MONEY

TakeMoney::
	ld a, 3
	call SubtractMoney
	jr nc, .okay
	; leave with 0 money
	xor a
	ld [de], a
	inc de
	ld [de], a
	inc de
	ld [de], a
	scf
	ret

.okay
	and a
	ret

CompareMoney::
	ld a, 3
CompareFunds:
; a: number of bytes
; bc: start addr of amount (big-endian)
; de: start addr of account (big-endian)
	push hl
	push de
	push bc
	ld h, b
	ld l, c
	ld c, 0
	ld b, a
.loop1
	dec a
	jr z, .done
	inc de
	inc hl
	jr .loop1

.done
	and a
.loop2
	ld a, [de]
	sbc [hl]
	jr z, .okay
	inc c

.okay
	dec de
	dec hl
	dec b
	jr nz, .loop2
	jr c, .set_carry
	ld a, c
	and a
	jr .skip_carry

.set_carry
	ld a, 1
	and a
	scf
.skip_carry
	jmp PopBCDEHL

SubtractMoney:
	ld a, 3
SubtractFunds:
; a: number of bytes
; bc: start addr of amount (big-endian)
; de: start addr of account (big-endian)
	push hl
	push de
	push bc
	ld h, b
	ld l, c
	ld b, a
	ld c, 0
.loop
	dec a
	jr z, .done
	inc de
	inc hl
	jr .loop

.done
	and a
.loop2
	ld a, [de]
	sbc [hl]
	ld [de], a
	dec de
	dec hl
	dec b
	jr nz, .loop2
	jmp PopBCDEHL

AddMoney:
	ld a, 3
AddFunds:
; a: number of bytes
; bc: start addr of amount (big-endian)
; de: start addr of account (big-endian)
	push hl
	push de
	push bc

	ld h, b
	ld l, c
	ld b, a
.loop1
	dec a
	jr z, .done
	inc de
	inc hl
	jr .loop1

.done
	and a
.loop2
	ld a, [de]
	adc [hl]
	ld [de], a
	dec de
	dec hl
	dec b
	jr nz, .loop2
	jmp PopBCDEHL

GiveCoins::
	ld a, 2
	ld de, wCoins
	call AddFunds
	ld a, 2
	ld bc, .maxcoins
	call CompareFunds
	jr c, .not_maxed
	ld hl, .maxcoins
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	scf
	ret

.not_maxed
	and a
	ret

.maxcoins
	bigdw MAX_COINS

TakeCoins::
	ld a, 2
	ld de, wCoins
	call SubtractFunds
	jr nc, .okay
	; leave with 0 coins
	xor a
	ld [de], a
	inc de
	ld [de], a
	scf
	ret

.okay
	and a
	ret

CheckCoins::
	ld a, 2
	ld de, wCoins
	jmp CompareFunds

GiveBP::
; Add 3-byte big-endian amount at bc to 3-byte little-endian wBattlePoints.
; Clamped at MAX_BP (9,999,999). Sets carry if clamped.
	push bc
	ld h, b
	ld l, c
	inc hl
	inc hl ; hl -> amount low byte
	ld de, wBattlePoints ; de -> wBattlePoints low byte
	ld a, [de]
	add [hl]
	ld [de], a
	inc de
	dec hl
	ld a, [de]
	adc [hl]
	ld [de], a
	inc de
	dec hl
	ld a, [de]
	adc [hl]
	ld [de], a
	pop bc
	jr c, .clamp
	push bc
	ld bc, MaxBP
	call CompareBP
	pop bc
	jr z, .not_maxed
	jr c, .not_maxed
.clamp
	ld hl, wBattlePoints
	ld a, LOW(MAX_BP)
	ld [hli], a
	ld a, HIGH(MAX_BP)
	ld [hli], a
	ld [hl], MAX_BP >> 16
	scf
	ret

.not_maxed
	and a
	ret

MaxBP:
	dt MAX_BP

TakeBP::
; Subtract 3-byte big-endian amount at bc from 3-byte little-endian wBattlePoints.
; Floors at 0 and sets carry on underflow.
	ld h, b
	ld l, c
	inc hl
	inc hl ; hl -> amount low byte
	ld de, wBattlePoints ; de -> wBattlePoints low byte
	ld a, [de]
	sub [hl]
	ld [de], a
	inc de
	dec hl
	ld a, [de]
	sbc [hl]
	ld [de], a
	inc de
	dec hl
	ld a, [de]
	sbc [hl]
	ld [de], a
	jr nc, .okay
	; leave with 0 BP
	xor a
	ld hl, wBattlePoints
	ld [hli], a
	ld [hli], a
	ld [hl], a
	scf
	ret

.okay
	and a
	ret

CompareBP::
; Compare 3-byte little-endian wBattlePoints with 3-byte big-endian amount at bc.
; Returns c/nz if wBattlePoints < [bc], nc/z if equal, nc/nz if wBattlePoints > [bc].
; Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld h, b
	ld l, c ; hl -> amount high byte
	ld de, wBattlePoints + 2 ; de -> wBattlePoints high byte
	ld a, [de]
	cp [hl]
	jr nz, .done
	dec de
	inc hl
	ld a, [de]
	cp [hl]
	jr nz, .done
	dec de
	inc hl
	ld a, [de]
	cp [hl]
.done
	jmp PopBCDEHL
