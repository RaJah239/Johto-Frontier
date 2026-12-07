; Approved M3d-1 layout. This file is exclusive to storage_test.asm.
MACRO storage_image
\1::
\1Header:: ds $20
\1Options:: ds 7
\1Game:: ds 2934
\1Random:: ds 4
\1Palettes:: ds 354
\1Cursors:: ds 20
\1Stash:: ds 261
\1Directory:: ds 528
\1Mail:: ds 769
\1Factory:: ds 868
\1Tower:: ds 20
\1Hall:: ds 220
\1Link:: ds 96
\1Crystal:: ds 9
\1RTC:: ds 6
\1Parity:: ds 94
\1End::
assert \1Game - \1 == $27
assert \1Directory - \1 == $e1c
assert \1Factory - \1 == $132d
assert \1Tower - \1 == $1691
assert \1Parity - \1 == $17f0
assert \1End - \1 == $184e
ENDM

SECTION "Storage Graphics Scratch", SRAM[$a000], BANK[0]
sStorageGraphics:: ds $600
SECTION "Storage Image B", SRAM[$a600], BANK[0]
	storage_image sImageB
SECTION "Storage Working Team", SRAM[$be4e], BANK[0]
sStorageTeam:: ds 428
assert @ == $bffa

SECTION "Storage Image A", SRAM[$a000], BANK[1]
	storage_image sImageA
SECTION "Storage Working Data", SRAM[$b84e], BANK[1]
sStorageDirectory:: ds 528
sStorageMail:: ds 769
sStorageOffers:: ds 428
sStorageFactoryControls:: ds 12
sStorageTower:: ds 20
sStorageLink:: ds 96
sStorageCrystal:: ds 9
sStorageRTC:: ds 6
sStorageStack:: ds 2
assert @ == $bf9c

SECTION "Storage Pool 2", SRAM[$a000], BANK[2]
sStoragePool2:: ds 174 * 47
assert @ == $bff2
SECTION "Storage Pool 3", SRAM[$a000], BANK[3]
sStoragePool3:: ds 174 * 47
assert @ == $bff2
assert 8186 + 8092 + 8178 * 2 == 32634
