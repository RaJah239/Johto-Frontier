OpenSRAM::
; if invalid bank, sram is disabled
	cp NUM_SRAM_BANKS
	jr nc, CloseSRAM

.valid:
; switch to sram bank a
	push af
; latch clock data
	ld a, 1
	ld [MBC3LatchClock], a
; enable sram/clock write
	ld a, SRAM_ENABLE
	ld [MBC3SRamEnable], a
; Crash if this is not the SRAM this session wrote (Polished Crystal): every
; open adds 1 to both counts, so wSRAMAccessCount = sSRAMAccessCount + 1.
	ld a, BANK(sSRAMAccessCount)
	ld [MBC3SRamBank], a
	push hl
	ld hl, sSRAMAccessCount
	inc [hl]
	ld a, [wSRAMAccessCount]
	cp [hl]
	pop hl
	jr nz, .mismatch
	inc a
	ld [wSRAMAccessCount], a
; select sram bank
	pop af
	ld [MBC3SRamBank], a
	ret

.mismatch
	pop af
	call CloseSRAM
	ld a, ERR_SRAM_MISMATCH
	jmp Crash

SyncSRAMAccessCount::
; Set sSRAMAccessCount to match wSRAMAccessCount: at boot, and after code that
; rewrites the whole of its bank (EmptyAllSRAMBanks).
	ld a, SRAM_ENABLE
	ld [MBC3SRamEnable], a
	ld a, BANK(sSRAMAccessCount)
	ld [MBC3SRamBank], a
	ld a, [wSRAMAccessCount]
	dec a
	ld [sSRAMAccessCount], a
	; fallthrough

CloseSRAM::
	push af
	ld a, SRAM_DISABLE
; reset clock latch for next time
	ld [MBC3LatchClock], a
; disable sram/clock write
	ld [MBC3SRamEnable], a
	pop af
	ret
