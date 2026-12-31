; These functions preserve all registers (a, bc, de, hl) unless otherwise stated.
; Functions that rely on "following" data access it via their return address on
; the stack, and update the return address to point past the data.
; All state lives on the stack, so they are reentrant (nesting, interrupts).

; In home/header.asm:
; BetterFarCall::
;     dec sp ; push space for the return bank
; ; Stack layout:
; ; +1 pointer to function address and bank followed by return location
; ; +0 nothing
;     call _RstFarCall
; ; Stack layout:
; ; +1 return address
; ; +0 return bank
;     jmp _ReturnFarCall

_RstFarCall::
; Call the following dwb pointer (address, bank).
; Bit 15 of the address means "jump, don't return" (farjp).
; Preserves af, bc, de, hl.
	dec sp ; push space for the target function pointer
	dec sp ; 'dec sp' preserves flags, unlike 'add sp, -2'
	push af
	push de
	push hl

; Stack layout:
; +11 pointer to dwb pointer followed by return location
; +10 nothing
; +8  after 'call _RstFarCall'
; +6  nothing
; +4  saved af
; +2  saved de
; +0  saved hl

; Write return bank to sp+10
	ld hl, sp + 10
	ldh a, [hROMBank]
	ld [hli], a

; Get function bank and address in a:de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hli] ; LOW(function address)
	ld e, a
	ld a, [hli] ; HIGH(function address)
	ld d, a
	add a ; set carry if farjp
	ld a, [hli] ; function bank
	rst Bankswitch ; preserves flags
	jr nc, .not_farjp
	res 7, d ; d has HIGH(function address), with the 'jump' flag bit cleared
	ld hl, DoNothing ; farjp is really a call and then a return to DoNothing's ret
.not_farjp

; Write function pointer to sp+6
	push hl
	ld hl, sp + 8
	ld a, e
	ld [hli], a
	ld [hl], d
	pop de

; Update sp+11 pointer to be actual return location
	ld hl, sp + 11
	ld a, e
	ld [hli], a
	ld [hl], d

; Stack layout:
; +11 return address
; +10 return bank
; +8  after 'call _RstFarCall'
; +6  target function
; +4  saved af
; +2  saved de
; +0  saved hl

; Restore registers and "return" to the target function
	pop hl
	pop de
	pop af
	ret

FarCall_hl::
; Call a:hl.
; Preserves other registers.
	and a ; clear carry (signal to call hl not de)
	; fallthrough

_DoFarCall:
	dec sp ; push space for the return bank
	push hl
	push af
; Stack layout:
; +5 return address
; +4 nothing
; +2 saved hl
; +0 saved af
; Write return bank to sp+4
	ldh a, [hROMBank]
	ld hl, sp + 4
	ld [hl], a
	pop af
	rst Bankswitch ; preserves flags
	pop hl
; Stack layout:
; +1 return address
; +0 return bank
	jr nc, .call_hl
	call _de_
	jr _ReturnFarCall
.call_hl
	call _hl_
	; fallthrough

_ReturnFarCall::
; Restore the bank on the stack and return past it.
; Preserves af, bc, de, hl.
	push af
	push hl
; Stack layout:
; +5 return address
; +4 return bank
; +2 saved af
; +0 saved hl
	ld hl, sp + 4
	ld a, [hl]
	rst Bankswitch
	pop hl
	pop af
	inc sp
	ret

FarCall_de::
; Call a:de.
; Preserves other registers.
	scf ; set carry (signal to call de not hl)
	jr _DoFarCall

AnonBankPush::
; Switch to the bank in the byte after `call AnonBankPush` and run the code
; after it; its `ret` returns through _ReturnFarCall to the caller's bank
; (Polished Crystal). Preserves af, bc, de, hl.
	dec sp ; push space for the return bank and _ReturnFarCall
	dec sp ; 'dec sp' preserves flags, unlike 'add sp, -3'
	dec sp
	push af
	push de
	push hl

; Stack layout:
; +11 caller's return address
; +9  pointer to bank number followed by the function
; +6  nothing
; +4  saved af
; +2  saved de
; +0  saved hl

	ld hl, sp + 9
	ld e, [hl]
	inc hl
	ld d, [hl]
	ldh a, [hROMBank]
	ld [hld], a
	ld a, HIGH(_ReturnFarCall)
	ld [hld], a
	ld a, LOW(_ReturnFarCall)
	ld [hld], a
	ld a, [de] ; bank number
	inc de
	ld [hl], d
	dec hl
	ld [hl], e
	rst Bankswitch

; Stack layout:
; +11 caller's return address
; +10 return bank
; +8  _ReturnFarCall
; +6  function
; +4  saved af
; +2  saved de
; +0  saved hl

	pop hl
	pop de
	pop af
	ret

StackCallInBankB::
; Call the following function in ROM bank b. Clobbers a.
	ld a, b
	; fallthrough

StackCallInBankA::
; Call the following function in ROM bank a, then return to the caller's
; caller in the current bank (Polished Crystal). The function gets a = bank;
; bc, de, hl and its returned af pass through. For far wrappers whose work
; dwarfs the ~60 extra cycles; hot single-byte reads switch banks inline.
	add sp, -3
	push de
	push hl

; Stack layout:
; +7 return location (the function)
; +6 nothing
; +4 nothing
; +2 saved de
; +0 saved hl

	ld hl, sp + 8
	ld d, [hl]
	ld e, a
	ldh a, [hROMBank]
	ld [hld], a
	ld a, e

	ld e, [hl]
	ld [hl], HIGH(_ReturnFarCall)
	dec hl
	ld [hl], LOW(_ReturnFarCall)
	dec hl

	ld [hl], d
	dec hl
	ld [hl], e

; Stack layout:
; +8 return bank
; +6 _ReturnFarCall
; +4 target function
; +2 saved de
; +0 saved hl

	pop hl
	pop de
	jmp Bankswitch

StackCallInWRAMBankA::
; Call the following function in WRAM bank a. Clobbers a.
	add sp, -3
	push de
	push hl

; Stack layout:
; +7 return location
; +6 nothing
; +4 nothing
; +2 saved de
; +0 saved hl

	ld hl, rSVBK
	ld e, [hl]
	ld [hl], a

	ld hl, sp + 8
	ld d, [hl]
	ld a, e
	ld [hld], a

	ld e, [hl]
	ld a, HIGH(.return)
	ld [hld], a
	ld a, LOW(.return)
	ld [hld], a

	ld a, d
	ld [hld], a
	ld [hl], e

; Stack layout:
; +8 saved wram bank
; +6 .return
; +4 target function
; +2 saved de
; +0 saved hl

	pop hl
	pop de
	ret

.return
	push hl
	push af
; Stack layout:
; +5 return address
; +4 saved wram bank
; +2 saved af
; +0 saved hl
	ld hl, sp + 4
	ld a, [hl]
	ldh [rSVBK], a
	pop af
	pop hl
	inc sp
	ret
