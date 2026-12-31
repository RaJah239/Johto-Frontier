; rst vectors (called through the rst instruction)

SECTION "rst0", ROM0[$0000]
; Executing $0000 (or rst $00) is a crash, as is rst $38 ($ff: empty memory).
CrashRst0::
	di
	xor a ; ERR_RST_0
	jmp Crash

; The most-called home routines sit on rst vectors (as in Polished Crystal):
; `rst X` is 1 byte where `call X` is 3. Each vector jumps to its body, _X;
; tail calls and conditional calls use _X directly. Call a:hl with
; `call FarCall_hl` and jump tables with `call JumpTable`.
; Small routines fill the vectors' spare bytes, some falling through into the
; next vector (the vectors are ordered for that; `rst` takes their names).

SwitchToMapScriptsBank::
	ld a, [wMapScriptsBank]
	assert @ == Bankswitch, "cannot fall through to Bankswitch"
	; fallthrough

SECTION "rst8", ROM0[$0008]
Bankswitch::
	ldh [hROMBank], a
	ld [MBC3RomBank], a
	ret

_de_::
	push de
	ret

SECTION "rst10", ROM0[$0010]
BetterFarCall::
; Call the following dwb pointer (address, bank); farcall and farjp macros.
; Preserves af, bc, de, hl.
	dec sp ; push space for the return bank
	call _RstFarCall
	jmp _ReturnFarCall

SECTION "rst18", ROM0[$0018]
AddNTimes::
	jmp _AddNTimes

FarCopyColorWRAM::
; copy bc bytes from hl to de in WRAM bank "GBC Video"
	ld a, BANK("GBC Video")
	; fallthrough
FarCopyWRAM::
; copy bc bytes from hl to de in WRAM bank a
	call StackCallInWRAMBankA
	assert @ == CopyBytes, "cannot fall through to CopyBytes"
	; fallthrough

SECTION "rst20", ROM0[$0020]
CopyBytes::
	jmp _CopyBytes

SwapHLDE::
	push de
	ld d, h
	ld e, l
	pop hl
	ret

SECTION "rst28", ROM0[$0028]
ByteFill::
	jmp _ByteFill

SECTION "rst30", ROM0[$0030]
PlaceString::
	jmp _PlaceString

SECTION "rst38", ROM0[$0038]
CrashRst38::
	di
	ld a, ERR_RST_38
	jmp Crash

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

SECTION "Home Helpers", ROM0
PopAFBCDEHL::
	pop af
PopBCDEHL::
	pop bc
	pop de
	pop hl
DoNothing::
	ret

Crash::
; Stop the game on the crash screen with error a (ERR_*). Needs no RAM.
	di
	ld sp, wStackTop
	ld e, a
	ld a, BANK(CrashScreen)
	rst Bankswitch
	jmp CrashScreen

JumpTable::
; Jump to the a-th pointer of the table at hl. Preserves bc, de.
	push de
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop de
	jp hl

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
