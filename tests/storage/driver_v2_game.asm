; S3 Game-owner fixture: real serializers, catalog predicate and far-call code.
; Does not replace the full game or claim its ISR/UI integration is complete.
DEF STORAGE_SPLIT_DOMAINS EQU 1
INCLUDE "tests/storage/driver_v2.asm"

SECTION "S3 Game Capture Shim", ROMX, BANK[$75]
StorageV2_TestGameCapture::
	ld a, [$d601] ; frozen fixture species mode (not production state)
	ld b, a
	ld a, [$d602] ; frozen fixture hidden-contest length
	ld c, a
	ld a, [V2_CANDIDATE_ENTRY]
	xor 1 ; owner convention is SRAM bank 1=A, 0=B
	farjp StorageCaptureGame
StorageV2_TestFactoryCapture::
	ld de, wPartyCount
	ld a, [$d605]
	and a
	jr z, .source
	ld de, wOTPartyCount
.source
	ld a, [$d604]
	ld b, a
	ld a, [$d603]
	ld c, a
	ld a, [V2_CANDIDATE_ENTRY]
	xor 1
	farjp StorageCaptureFactorySnapshot
StorageV2_TestPaletteCapture::
	ld a, [V2_CANDIDATE_ENTRY]
	xor 1
	farjp StorageCapturePalettes
StorageV2_TestCoreExtrasCapture::
	ld a, [V2_CANDIDATE_ENTRY]
	xor 1
	farjp StorageV2_CaptureCoreExtras
StorageV2_TestHallCapture::
	ld a, [$d604]
	ld b, a
	ld a, [$d603]
	ld c, a
	ld de, wOTPartyMons
	ld a, [V2_CANDIDATE_ENTRY]
	xor 1
	farjp StorageCaptureHallTeam
StorageV2_TestHallInduction::
	ld a, [$d604]
	ld b, a
	ld de, wOTPartyMons
	ld a, [V2_CANDIDATE_ENTRY]
	xor 1
	farjp StorageStageHallInduction

SECTION "S3 Far Call Vector", ROM0[$8]
FarCall::
	jmp FarCall_hl
SECTION "S3 Bank Switch Vector", ROM0[$10]
Bankswitch::
	ldh [hROMBank], a
	ld [MBC3RomBank], a
	ret
SECTION "S3 Better Far Call Vector", ROM0[$18]
BetterFarCall::
	jmp RstBetterFarCall
SECTION "S3 Production Far Calls", ROM0[$400]
INCLUDE "home/farcall.asm"
_de_::
	push de
	ret

SECTION "S3 Game Owner", ROMX[$4000], BANK[$76]
DEF STORAGE_MAPPED_IDS EQU 1
INCLUDE "home/add_n_times.asm"
INCLUDE "macros/species_tables.asm"
INCLUDE "engine/index/species_indirect.asm"
INCLUDE "engine/index/species_base_pointer.asm"
	ds 16, 0 ; same disposable catalog-extension reservation as legacy fixture
INCLUDE "engine/index/species_membership.asm"
INCLUDE "engine/index/table_macros.asm"
INCLUDE "engine/pc/storage_v2_game.asm"
INCLUDE "engine/pc/storage_identities.asm"
INCLUDE "engine/pc/storage_game.asm"
INCLUDE "engine/pc/storage_factory.asm"
INCLUDE "engine/pc/storage_v2_factory.asm"
INCLUDE "engine/pc/storage_factory_snapshots.asm"
INCLUDE "engine/pc/storage_v2_owners.asm"
INCLUDE "engine/pc/storage_other_owners.asm"
INCLUDE "engine/pc/storage_v2_hall.asm"
INCLUDE "engine/pc/storage_hall.asm"
INCLUDE "engine/pc/storage_v2_extras.asm"
INCLUDE "engine/pc/storage_v2_options.asm"
