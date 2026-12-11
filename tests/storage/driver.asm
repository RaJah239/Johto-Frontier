SECTION "Storage Test Header", ROM0[$100]
	nop
	jr StorageTestIdle
	ds $150 - @, 0
StorageTestIdle::
	di
	ld sp, $c0ff
.loop
	jr .loop

SECTION "Storage Test VBlank Vector", ROM0[$40]
	jmp StorageTestVBlank
SECTION "Storage Test VBlank Handler", ROM0[$200]
StorageTestVBlank::
	push af
	push hl
	ld hl, wFrameCounter ; existing WRAM0 byte, no bank-dependent ISR data
	inc [hl]
	jr nz, .line
	inc hl
	inc [hl] ; existing wFrameCounter2, 16-bit observed interrupt count
.line
	ldh a, [rLY]
	cp 144
	jr z, .done
	ld a, 1
	ldh [hDelayFrameLY], a ; existing HRAM scratch: late-service evidence
.done
	pop hl
	pop af
	reti

SECTION "Storage Test Code", ROMX[$4000], BANK[$75]
DEF STORAGE_FIXED_SECTION EQU 1
DEF STORAGE_FAST_CHECKSUM EQU 1
DEF STORAGE_MAPPED_IDS EQU 1
INCLUDE "engine/pc/packed_codec.asm"
INCLUDE "engine/pc/packed_codec45.asm"
INCLUDE "engine/pc/storage_integrity.asm"
INCLUDE "engine/pc/storage_mirror.asm"
INCLUDE "engine/pc/storage_generation.asm"
INCLUDE "engine/pc/storage_factory.asm"
INCLUDE "engine/pc/storage_references.asm"
INCLUDE "engine/pc/storage_pools.asm"
INCLUDE "engine/pc/storage_recovery.asm"
INCLUDE "engine/pc/storage_allocation.asm"
INCLUDE "engine/pc/storage_cow.asm"

; Reuse the production nonallocating installed-data predicate and lookup.
INCLUDE "home/add_n_times.asm"
INCLUDE "macros/species_tables.asm"
INCLUDE "engine/index/species_indirect.asm"
INCLUDE "engine/index/species_base_pointer.asm"
	ds 16, 0 ; disposable fixtures can install high-index dense runs
INCLUDE "engine/index/species_membership.asm"
INCLUDE "engine/index/table_macros.asm"
INCLUDE "engine/pc/storage_identities.asm"
INCLUDE "engine/pc/storage_factory_snapshots.asm"
INCLUDE "engine/pc/storage_game.asm"
INCLUDE "engine/pc/storage_other_owners.asm"
INCLUDE "engine/pc/storage_hall.asm"
INCLUDE "engine/pc/storage_working.asm"
INCLUDE "engine/pc/storage_transactions.asm"
INCLUDE "engine/pc/storage_repair.asm"
INCLUDE "engine/pc/storage_static_load.asm"
INCLUDE "engine/pc/storage_scoped.asm"
INCLUDE "engine/pc/storage_edits.asm"

; Composite static probes exercise complete frozen save/consistency groups
; in one interruptible call. Production dispatch remains unchanged.
StorageTestSaveFrozenAll::
	call StorageBeginTransaction
	ret c
	call StorageCaptureWorking
	ret c
	ld a, [STORAGE_TARGET]
	ld bc, 0
	call StorageCaptureGame
	ret c
	ld a, [STORAGE_TARGET]
	call StorageCapturePalettes
	ret c
	ld a, [STORAGE_TARGET]
	call StorageCaptureExtras
	ret c
	ld a, [STORAGE_TARGET]
	jmp StorageCommitDraft
StorageTestCommitFacility::
	call StorageBeginTransaction
	ret c
	call StorageCaptureTowerFactoryGroup
	ret c
	ld a, [STORAGE_TARGET]
	jmp StorageCommitDraft
StorageTestForcedOptions::
	call StorageBeginTransaction
	ret c
	call StorageCaptureOptions
	ret c
	ld a, [STORAGE_TARGET]
	jmp StorageCommitDraft

SECTION "Storage Pointer Failure", ROM0[$300]
IndexFailure:
SpeciesPointerFailure:
	ld hl, 0
	xor a
	scf
	ret

SECTION "OAM DMA", HRAM
hTransferShadowOAM::
	ds 6
.wait
	ds 4
