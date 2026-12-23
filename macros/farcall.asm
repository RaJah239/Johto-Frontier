; Far calls to another bank

; There is no difference between `farcall` and `callfar`, except the arbitrary
; order in which they set `a` and `hl` before calling `FarCall`.
; We use the more natural name "farcall" for the more common order.

MACRO farcall ; bank, address
	ld a, BANK(\1)
	ld hl, \1
	rst FarCall
ENDM

; BetterFarCall takes bit 7 of the bank as "jump, don't return" (farjp), so its
; targets must be in banks $00-$7f. farcall, callfar and homecall reach any bank.
MACRO newfarcall ; bank, address
	assert BANK(\1) < $80, "newfarcall target is past bank $7f: use farcall"
	; We can't replace previous farcalls because it breaks saves...
	rst BetterFarCall
	dbw BANK(\1), \1
ENDM

MACRO farjp
	assert BANK(\1) < $80, "farjp target is past bank $7f: use farcall and ret"
	rst BetterFarCall
	dbw BANK(\1) | $80, \1
ENDM

MACRO callfar ; address, bank
	ld hl, \1
	ld a, BANK(\1)
	rst FarCall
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
