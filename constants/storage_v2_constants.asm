; Candidate D (S2b+) isolated storage layout constants.
IF !DEF(STORAGE_V2_CONSTANTS_INCLUDED)
DEF STORAGE_V2_CONSTANTS_INCLUDED EQU 1
DEF V2_NUM_BOXES          EQU 18
DEF V2_MONS_PER_BOX       EQU 20
DEF V2_VISIBLE_SLOTS      EQU V2_NUM_BOXES * V2_MONS_PER_BOX ; 360
DEF V2_RECORD_SIZE        EQU 45
DEF V2_POOL0_MAIN_COUNT   EQU 182
DEF V2_POOL0_OV_B0_COUNT  EQU 6
DEF V2_POOL0_OV_B1_COUNT  EQU 10
DEF V2_POOL0_TOTAL        EQU V2_POOL0_MAIN_COUNT + V2_POOL0_OV_B0_COUNT + V2_POOL0_OV_B1_COUNT ; 198
DEF V2_POOL1_TOTAL        EQU 182
DEF V2_PHYSICAL_SLOTS     EQU V2_POOL0_TOTAL + V2_POOL1_TOTAL ; 380
DEF V2_DIR_SIZE           EQU V2_NUM_BOXES * 33 ; 594
DEF V2_PARITY_SIZE        EQU V2_RECORD_SIZE * 2 ; 90
DEF V2_CORE_IMAGE_SIZE    EQU 32 + 2934 + 4 + 354 + 18 + 261 + V2_DIR_SIZE + 769 + 220 + 96 + 9 + V2_PARITY_SIZE ; 5381
DEF V2_OPT_IMAGE_SIZE     EQU 32  ; 16 Hdr + 7 Options + 2 Options5 + 6 RTC + 1 EpochLo
DEF V2_TF_IMAGE_SIZE      EQU 916 ; 20 Hdr + 428 Team + 428 Offers + 12 Controls + 20 Tower + 4 RNG + 4 CoreEpoch
DEF V2_ALLOC_BITMAP_SIZE  EQU 48  ; 25 B Pool 0 (1..198) + 23 B Pool 1 (1..182)
DEF V2_POOL0_BITMAP_BYTES EQU 25  ; ceil(198 / 8)
DEF V2_POOL1_BITMAP_BYTES EQU 23  ; ceil(182 / 8)
DEF V2_MIN_MONDB_SLACK    EQU 10  ; preserved transaction reserve

; S2c WRAM5 scratch layout inside existing Mon Palette Overrides padding ($d4a5..$d560, 188 B).
; Zero new linked WRAM; planned 44 B WRAM2 reclamation remains reserved.
DEF V2_STAGE              EQU $d4a5 ; 64 B ($d4a5..$d4e4, single page $d4xx)
DEF V2_PARITY             EQU $d4e5 ; 45 B ($d4e5..$d511)
DEF V2_BITMAP             EQU $d512 ; 48 B ($d512..$d541) transient per-dir bitmap
DEF V2_CRC                EQU $d542 ;  4 B ($d542..$d545)
DEF V2_ALLOC_CRC          EQU $d546 ;  2 B ($d546..$d547) LE CRC16-CCITT of sV2StorageAllocMap
DEF V2_BOX_COUNT          EQU $d548 ;  1 B
DEF V2_CANDIDATE_POOL     EQU $d549 ;  1 B
DEF V2_CANDIDATE_ENTRY    EQU $d54a ;  1 B
DEF V2_SRC_SLOT           EQU $d54b ;  2 B
DEF V2_DST_SLOT           EQU $d54d ;  2 B
DEF V2_PENDING_POOL       EQU $d54f ;  1 B ($ff = none)
DEF V2_PENDING_ENTRY      EQU $d550 ;  1 B
DEF V2_REBUILD_COUNT      EQU $d551 ;  2 B diagnostic counter
DEF V2_CORRUPT_DETECTS    EQU $d553 ;  2 B diagnostic counter
DEF V2_RECLAIM_COUNT      EQU $d555 ;  2 B diagnostic counter
DEF V2_INCR_UPDATES       EQU $d557 ;  2 B diagnostic counter (incremental bitmap updates)
DEF V2_OLD_POOL           EQU $d559 ;  1 B previous slot pool during COW put
DEF V2_OLD_ENTRY          EQU $d55a ;  1 B previous slot entry during COW put
DEF V2_ALLOC_STATUS       EQU $d560 ;  1 B: bit7=valid, bit3=latest(A=1/B=0), bit2=identical PC roots, bit1=A, bit0=B

; V2 owns these eight existing session bytes while the legacy engine is inactive.
; Two zero-initialized fixed-slot CRC32 contribution XORs for W minus active G.
; Never reconstructed from uncommitted SRAM; reset only on init/load/abort/commit.
DEF V2_WORKING_WITNESS    EQUS "wStorageSessionGen" ; 8 B through wStorageSessionCRC
assert wStorageSessionCRC == V2_WORKING_WITNESS + 4
DEF V2_STREAM_MODE       EQUS "wStorageSessionFlags" ; bit1=patch intended D3 parity, bit2=intended header active
DEF V2_BODY_CRC          EQUS "wStorageDraftCRC"     ; existing 4 B: unfinalised intended-body CRC
; Per-directory bitmap is released after pool preparation. Owner callbacks
; may use it as transient context until the post-publication map rebuild.
DEF V2_CAPTURE_DOMAIN   EQU V2_BITMAP + 46 ; raw capture: 0 Core, 1 TF
DEF V2_OVERLAY_DOMAIN   EQU V2_BITMAP + 47 ; chunk dispatcher: 0 Core, 1 TF
DEF V2_STAGED_DOMAIN    EQU V2_BITMAP + 45 ; staged owner writer: 0 Core, 1 TF
; Only during D3 pool preparation, before owner callbacks reuse these bytes.
; Points to the 16-byte intended generation/epoch/pool header on the stack.
DEF V2_HEADER_SHADOW_LO EQUS "wStorageSessionBank"
DEF V2_HEADER_SHADOW_HI EQUS "wStorageSessionMagic"

; S2c error codes (Carry set, A = code)
DEF V2_ERR_NEED_RECLAIM   EQU 1
DEF V2_ERR_UNAVAILABLE    EQU 2
DEF V2_ERR_DIR_INVALID    EQU 3
DEF V2_ERR_WRITE_VERIFY   EQU 4
DEF V2_ERR_BAD_SLOT       EQU 5
DEF V2_ERR_PENDING_ACTIVE EQU 6
DEF V2_ERR_UNSUPPORTED_V1 EQU 7
DEF V2_ERR_DOMAIN_CORRUPT     EQU 8
DEF V2_ERR_NO_VALID_IMAGE     EQU 9
DEF V2_ERR_UNSUPPORTED_FUTURE EQU 10
DEF V2_ERR_POOL_CORRUPT       EQU 11

; S2f Fixed-slot empty pool IEEE 802.3 CRC32 constants:
;   Pool 0: CRC32(0^(198 * 45)) = $9513d931
;   Pool 1: CRC32(0^(182 * 45)) = $6e72a5f3
DEF V2_EMPTY_POOL0_CRC_B0     EQU $31
DEF V2_EMPTY_POOL0_CRC_B1     EQU $d9
DEF V2_EMPTY_POOL0_CRC_B2     EQU $13
DEF V2_EMPTY_POOL0_CRC_B3     EQU $95
DEF V2_EMPTY_POOL1_CRC_B0     EQU $f3
DEF V2_EMPTY_POOL1_CRC_B1     EQU $a5
DEF V2_EMPTY_POOL1_CRC_B2     EQU $72
DEF V2_EMPTY_POOL1_CRC_B3     EQU $6e

; S2e Domain header constants & commit byte
DEF V2_COMMIT_BYTE        EQU $a5
DEF V2_SCHEMA_MAJOR       EQU 2
DEF V2_SCHEMA_MINOR       EQU 0
DEF V2_OPT_HDR_SIZE       EQU 16
DEF V2_OPT_BODY_SIZE      EQU 16
DEF V2_TF_HDR_SIZE        EQU 20
DEF V2_TF_BODY_SIZE       EQU 896
DEF V2_CORE_HDR_SIZE      EQU 32
DEF V2_CORE_BODY_SIZE     EQU V2_CORE_IMAGE_SIZE - V2_CORE_HDR_SIZE ; 5349

; S2e WRAM5 domain selection state inside existing $d55b..$d55f scratch (5 B, zero new linked WRAM)
DEF V2_DOM_D1_SEL         EQU $d55b ; bit0=A valid, bit1=B valid, bit7=active(0=A, 1=B)
DEF V2_DOM_D2_SEL         EQU $d55c ; bit0=A valid, bit1=B valid, bit7=active(0=A, 1=B)
DEF V2_DOM_D3_SEL         EQU $d55d ; bit0=A valid, bit1=B valid, bit7=active(0=A, 1=B)
DEF V2_DOM_SCRATCH0       EQU $d55e ; 1 B temp
DEF V2_DOM_SCRATCH1       EQU $d55f ; 1 B temp
ENDC
