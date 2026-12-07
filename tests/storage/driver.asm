SECTION "Storage Test Header", ROM0[$100]
	nop
	jr StorageTestIdle
	ds $150 - @, 0
StorageTestIdle::
	di
	ld sp, $c0ff
.loop
	jr .loop

SECTION "Storage Test Code", ROMX[$4000], BANK[$75]
INCLUDE "engine/pc/packed_codec.asm"
INCLUDE "engine/pc/storage_integrity.asm"
INCLUDE "engine/pc/storage_mirror.asm"
INCLUDE "engine/pc/storage_generation.asm"
INCLUDE "engine/pc/storage_factory.asm"
INCLUDE "engine/pc/storage_references.asm"

SECTION "OAM DMA", HRAM
hTransferShadowOAM::
	ds 6
.wait
	ds 4
