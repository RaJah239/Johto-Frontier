EmptyAllSRAMBanks:
for x, NUM_SRAM_BANKS
	ld a, x
	call .EmptyBank
endr
	ret

.EmptyBank:
	call OpenSRAM
	ld hl, STARTOF(SRAM)
	ld bc, SIZEOF(SRAM)
	xor a
	rst ByteFill
	jmp SyncSRAMAccessCount ; and close SRAM: bank 0's count was emptied too
