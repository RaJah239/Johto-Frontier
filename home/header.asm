; rst vectors (called through the rst instruction)

SECTION "rst0", ROM0[$0000]
	di
	jmp Start

SECTION "rst8", ROM0[$0008]
FarCall::
	jmp FarCall_hl

SwapHLDE::
	push de
	ld d, h
	ld e, l
	pop hl
	ret

SECTION "rst10", ROM0[$0010]
Bankswitch::
	ldh [hROMBank], a
	ld [MBC3RomBank], a
	ret

SECTION "rst18", ROM0[$0018]
BetterFarCall::
; Call the following dwb pointer (address, bank); farcall and farjp macros.
; Preserves af, bc, de, hl.
	dec sp ; push space for the return bank
	call _RstFarCall
	jmp _ReturnFarCall

SECTION "rst20", ROM0[$0020]
	rst $38

SECTION "rst28", ROM0[$0028]
JumpTable::
	push de
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
; SECTION "rst30", ROM0[$0030]
	ld l, a
	pop de
	jp hl

SECTION "rst38", ROM0[$0038]
	rst $38

PopAFBCDEHL::
	pop af
PopBCDEHL::
	pop bc
	pop de
	pop hl
DoNothing::
	ret

; Game Boy hardware interrupts

SECTION "vblank", ROM0[$0040]
	jmp VBlank

SECTION "lcd", ROM0[$0048]
	jr hLCDInterruptFunction

SECTION "timer", ROM0[$0050]
; The music while the LCD is off (no VBlank comes), at the rate rTMA sets
; (Pokedex_StartLCDOffMusic): 0, as Init sets it, plays nothing.
	push af
	ldh a, [rTMA]
	and a
	jr nz, TimerMusic
	pop af
	reti

SECTION "serial", ROM0[$0058]
	jmp Serial

SECTION "timer music", ROM0[$005b]
TimerMusic:
	ld a, 2 ; VBlank2: sound only
	jmp VBlankMode

SECTION "joypad", ROM0[$0060]
	jmp Joypad


SECTION "Header", ROM0[$0100]

Start::
; Nintendo requires all Game Boy ROMs to begin with a nop ($00) and a jmp ($C3)
; to the starting address.
	nop ; no-optimize nops
	jr _Start

; The Game Boy cartridge header data is patched over by rgbfix.
; This makes sure it doesn't get used for anything else.

	ds $0150 - @, $00

ENDSECTION
