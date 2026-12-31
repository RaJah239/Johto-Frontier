; Far calls to another bank

; farcall is a 4-byte call: `rst BetterFarCall` followed by the target's
; address and bank. It reaches any ROM bank and preserves af, bc, de and hl
; both ways, so the target can take arguments and return results in any
; register, flags included.
; farjp sets bit 15 of the address (ROM is below $8000) to jump instead:
; use it in place of `farcall` + `ret`.
; For a bank and address only known at run time, use `rst FarCall` (a:hl),
; `call FarCall_hl` or `call FarCall_de`.

MACRO farcall ; address
	assert !(\1 & $8000), "cannot `farcall \1` in RAM"
	rst BetterFarCall
	dwb \1, BANK(\1)
ENDM

MACRO farjp ; address
	assert !(\1 & $8000), "cannot `farjp \1` in RAM"
	rst BetterFarCall
	dwb \1 | $8000, BANK(\1)
ENDM

MACRO anonbankpush ; address
; Run the rest of the routine in BANK(\1); its `ret` restores the caller's bank.
; Preserves af, bc, de, hl. Push nothing before it that is popped after it.
	call AnonBankPush
	db BANK(\1)
	assert warn, BANK(\1) != 0, "unnecessary `anonbankpush \1`"
ENDM
