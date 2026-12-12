; Isolated Candidate D (S2b) experimental test cartridge driver.
SECTION "Storage Test Header", ROM0[$100]
	nop
	jr StorageV2Idle
	ds $150 - @, 0
StorageV2Idle::
	di
	ld sp, $c0ff
.loop
	jr .loop

SECTION "Storage Test VBlank Vector", ROM0[$40]
	jmp StorageV2VBlank
SECTION "Storage Test VBlank Handler", ROM0[$200]
StorageV2VBlank::
	push af
	push hl
	ld hl, wFrameCounter
	inc [hl]
	jr nz, .line
	inc hl
	inc [hl]
.line
	ldh a, [rLY]
	cp 144
	jr z, .done
	ld a, 1
	ldh [hDelayFrameLY], a
.done
	pop hl
	pop af
	reti

SECTION "Storage Test Code", ROMX[$4000], BANK[$75]
DEF STORAGE_FIXED_SECTION EQU 1
DEF STORAGE_V2_FAST_CRC EQU 1
INCLUDE "engine/pc/packed_codec45.asm"
INCLUDE "engine/pc/storage_v2_pools.asm"
INCLUDE "engine/pc/storage_v2_alloc.asm"
INCLUDE "engine/pc/storage_v2_dir.asm"
INCLUDE "engine/pc/storage_integrity.asm"
DEF STORAGE_STAGE EQU V2_STAGE
INCLUDE "engine/pc/storage_crc32_matrices.asm"
INCLUDE "engine/pc/storage_v2_pool_crc.asm"
INCLUDE "engine/pc/storage_v2_domains.asm"

; Test serializer for the actual captured-commit boundary. The intended byte
; is frozen in synthetic WRAM5 by the test, outside kernel scratch.
StorageV2_TestCoreCapture::
	call StorageV2_CoreOverlayBegin
	ret c
	ld a, [$d600]
	ld [V2_STAGE], a
	ld de, V2_CORE_HDR_SIZE
	ld bc, 1
	call StorageV2_CoreOverlayChunk
	ret c
	ld bc, V2_CORE_BODY_SIZE - 1
	jmp StorageV2_CoreOverlayFinish
StorageV2_TestCoreCaptureFail::
	ld a, V2_ERR_WRITE_VERIFY
	scf
	ret
StorageV2_TestTFCapture::
	ld hl, $d000
	ld de, V2_TF_HDR_SIZE
	ld bc, 856
	jmp StorageV2_CaptureTFWRAM1

SECTION "Storage Pointer Failure", ROM0[$300]
IndexFailure:
SpeciesPointerFailure:
	ld hl, 0
	xor a
	scf
	ret
_hl_::
	jp hl ; indirect call trampoline, as in home/call_regs.asm

SECTION "OAM DMA", HRAM
hTransferShadowOAM::
	ds 6
.wait
	ds 4
