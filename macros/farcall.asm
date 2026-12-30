; Far calls to another bank

; farcall, callfar and newfarcall are the same 4-byte call: `rst BetterFarCall`
; followed by the target's address and bank. They reach any ROM bank and
; preserve af, bc, de and hl both ways, so the target can take arguments and
; return results in any register, flags included.
; farjp sets bit 15 of the address (ROM is below $8000) to jump instead:
; use it in place of `farcall` + `ret`.
; For a bank and address only known at run time, use `rst FarCall` (a:hl),
; `call FarCall_hl` or `call FarCall_de`.

MACRO farcall ; address
	assert !(\1 & $8000), "cannot `farcall \1` in RAM"
	rst BetterFarCall
	dwb \1, BANK(\1)
ENDM

MACRO newfarcall ; address
	farcall \1
ENDM

MACRO farjp ; address
	assert !(\1 & $8000), "cannot `farjp \1` in RAM"
	rst BetterFarCall
	dwb \1 | $8000, BANK(\1)
ENDM

MACRO callfar ; address
	farcall \1
ENDM

MACRO homecall
	ldh a, [hROMBank]
	push af
	ld a, BANK(\1)
	rst Bankswitch
	call \1
	pop af
	rst Bankswitch
ENDM
