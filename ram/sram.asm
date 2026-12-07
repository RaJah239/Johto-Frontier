DEF STORAGE_PRODUCTION EQU 1

; Graphics scratch retains its original address and 16-byte alignment.
SECTION "Scratch", SRAM[$a000], BANK[0]

UNION
sScratch:: ds $60 tiles

NEXTU
sEnemyFrontpicTileCount:: db
	ds 15 ; 16-byte aligned, so Get2bpp can copy the pic with GDMA
sPaddedEnemyFrontpic:: ds 7 * 7 tiles

NEXTU
; grid Pokedex: the picture's first tile column, for its sprites (past
; sPaddedEnemyFrontpic and the question mark pic at sScratch; 16-byte aligned)
	ds $330
sDexGridPicSprite:: ds 8 tiles
sDexGridLabel:: ds 4 tiles ; a type label being drawn on the grid
ENDU
assert @ <= $a600

; Approved M3d-1 layout: two complete images, disposable working data and
; two shared copy-on-write PC record pools (32,634 of 32,768 bytes).
INCLUDE "ram/storage_images.asm"
