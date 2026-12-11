; Candidate D (S2b) isolated SRAM layout — 32,743 / 32,768 bytes (25 B free).
; Exclusive to tests/storage/storage_v2.gbc during S2b; never linked into production.

INCLUDE "constants/storage_v2_constants.asm"

assert V2_VISIBLE_SLOTS == 360
assert V2_POOL0_TOTAL == 198
assert V2_POOL1_TOTAL == 182
assert V2_PHYSICAL_SLOTS == 380
assert V2_DIR_SIZE == 594
assert V2_CORE_IMAGE_SIZE == 5381

MACRO v2_core_image
\1::
\1Header::    ds 32
\1Game::      ds 2934
\1Random::    ds 4
\1Palettes::  ds 354
\1Cursors::   ds 18
\1Stash::     ds 261
\1Directory:: ds V2_DIR_SIZE
\1Mail::      ds 769
\1Hall::      ds 220
\1Link::      ds 96
\1Crystal::   ds 9
\1Parity::    ds V2_PARITY_SIZE
\1End::
assert \1End - \1 == V2_CORE_IMAGE_SIZE
ENDM

; ---------------- SRAM BANK 0 (8,187 / 8,192 B; 5 B free) ----------------
SECTION "V2 Graphics Scratch", SRAM[$a000], BANK[0]
sV2GraphicsScratch:: ds $600 ; 1,536 B, 16-byte aligned for GDMA
assert @ == $a600

SECTION "V2 Core Image B", SRAM[$a600], BANK[0]
	v2_core_image sV2CoreImageB
assert @ == $bb05

SECTION "V2 Options Domain A", SRAM[$bb05], BANK[0]
sV2OptImageA:: ds V2_OPT_IMAGE_SIZE
assert @ == $bb25

SECTION "V2 Options Domain B", SRAM[$bb25], BANK[0]
sV2OptImageB:: ds V2_OPT_IMAGE_SIZE
assert @ == $bb45

SECTION "V2 Tower Factory Domain B", SRAM[$bb45], BANK[0]
sV2TFImageB:: ds V2_TF_IMAGE_SIZE
assert @ == $bed9

SECTION "V2 Working Tower", SRAM[$bed9], BANK[0]
sV2StorageTower:: ds 20
assert @ == $beed

SECTION "V2 Pool 0 Overflow B0", SRAM[$beed], BANK[0]
sV2Pool0OverflowB0:: ds V2_POOL0_OV_B0_COUNT * V2_RECORD_SIZE ; 6 * 45 = 270 B (Pool 0 slots 183..188)
sV2Pool0OverflowB0End::
assert @ == $bffb
assert $c000 - @ == 5 ; 5 B free in Bank 0

; ---------------- SRAM BANK 1 (8,176 / 8,192 B; 16 B free) ----------------
SECTION "V2 Core Image A", SRAM[$a000], BANK[1]
	v2_core_image sV2CoreImageA
assert @ == $b505

SECTION "V2 Tower Factory Domain A", SRAM[$b505], BANK[1]
sV2TFImageA:: ds V2_TF_IMAGE_SIZE
assert @ == $b899

SECTION "V2 Working Data", SRAM[$b899], BANK[1]
sV2StorageDirectory::
for n, 1, V2_NUM_BOXES + 1
sV2NewBox{d:n}:: newbox sV2NewBox{d:n}
endr
assert @ - sV2StorageDirectory == V2_DIR_SIZE ; 594 B
assert @ == $baeb

sV2StorageMail::
sV2PartyMail::
for n, 1, PARTY_LENGTH + 1
sV2PartyMon{d:n}Mail:: mailmsg_sram sV2PartyMon{d:n}Mail
endr
sV2MailboxCount:: db
sV2Mailboxes::
for n, 1, MAILBOX_CAPACITY + 1
sV2Mailbox{d:n}:: mailmsg_sram sV2Mailbox{d:n}
endr
assert @ - sV2StorageMail == 769
assert @ == $bdec

sV2StorageFactoryControls:: ds 12
assert @ == $bdf8

sV2StorageRTC:: ds 6
assert @ == $bdfe

sV2StorageAllocMap:: ds V2_ALLOC_BITMAP_SIZE ; 25 B Pool 0 + 23 B Pool 1
assert @ == $be2e

SECTION "V2 Pool 0 Overflow B1", SRAM[$be2e], BANK[1]
sV2Pool0OverflowB1:: ds V2_POOL0_OV_B1_COUNT * V2_RECORD_SIZE ; 10 * 45 = 450 B (Pool 0 slots 189..198)
sV2Pool0OverflowB1End::
assert @ == $bff0
assert $c000 - @ == 16 ; 16 B free in Bank 1

; ---------------- SRAM BANK 2 (8,190 / 8,192 B; 2 B free) ----------------
SECTION "V2 Pool 0 Main", SRAM[$a000], BANK[2]
sV2Pool0Main:: ds V2_POOL0_MAIN_COUNT * V2_RECORD_SIZE ; 182 * 45 = 8,190 B (Pool 0 slots 1..182)
sV2Pool0MainEnd::
assert @ == $bffe
assert $c000 - @ == 2 ; 2 B free in Bank 2

; ---------------- SRAM BANK 3 (8,190 / 8,192 B; 2 B free) ----------------
SECTION "V2 Pool 1 Main", SRAM[$a000], BANK[3]
sV2Pool1Main:: ds V2_POOL1_TOTAL * V2_RECORD_SIZE ; 182 * 45 = 8,190 B (Pool 1 slots 1..182)
sV2Pool1MainEnd::
assert @ == $bffe
assert $c000 - @ == 2 ; 2 B free in Bank 3

assert 8187 + 8176 + 8190 + 8190 == 32743
assert 5 + 16 + 2 + 2 == 25
