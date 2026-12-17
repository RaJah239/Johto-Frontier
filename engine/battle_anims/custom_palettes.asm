CopyCustomBattlePalette:
; Copy custom battle palette b (PAL_BTLCUSTOM_*) to de in WRAM "GBC Video".
; (Its own section, out of "Move Animations", which is full.)
	ld a, b
	ld hl, CustomBattlePalettes
	ld bc, 1 palettes
	call AddNTimes
	push de
	push hl
	call FarCopyColorWRAM
	pop hl
	pop de
; A white color 0 takes the battle's tint, like the palette it replaces
; (e.g. a stat change's colour over the user's picture).
	ld a, [hli]
	cp LOW(PALRGB_WHITE)
	ret nz
	ld a, [hl]
	cp HIGH(PALRGB_WHITE)
	ret nz
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	farcall WriteBattleColor0
	pop af
	ldh [rSVBK], a
	ret

CustomBattlePalettes:
INCLUDE "gfx/battle_anims/custom.pal"
