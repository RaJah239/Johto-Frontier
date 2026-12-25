; DV colour variation, ported from Polished Crystal.
; Each mon's light and dark colours are nudged by its DVs: light red/green/blue
; by Atk/Def/Spe, dark red/green/blue by Spc/HP/(Atk xor Spc).
; Smeargle's dark colour is first replaced by a paint colour.
; Eggs keep their normal or shiny colours.
; The "#mon Colors" option (NO_COLOR_VARY set in wOptions3) turns it off.

_GetMonNormalOrShinyPalettePointer::
; a = species, bc = DVs (the shiny flag is in the Unown form byte before them).
; Returns hl = wMonPalBuffer, the normal or shiny colours varied by the DVs.
; It is in the WRAM bank of wBGPals1, like a palette override, so callers
; read it the same way. Preserves bc and de.
	push de
	push bc
	; Read the shiny flag and DVs while the caller's WRAM bank is mapped.
	ld h, b
	ld l, c
	dec hl
	ld c, [hl] ; MON_SHINY_F
	inc hl
	ld d, [hl] ; Atk, Def
	inc hl
	ld e, [hl] ; Spe, Spc
	ld b, a
	push bc
	newfarcall _GetMonPalettePointer ; hl = normal colours, then shiny; preserves de
	pop bc
	bit MON_SHINY_F, c
	jr z, .got_colors
rept 2 * PAL_COLOR_SIZE
	inc hl
endr
.got_colors
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMonPalBuffer)
	ldh [rSVBK], a
	push bc
	push de
	ld de, wMonPalBuffer
	ld bc, 2 * PAL_COLOR_SIZE
	ld a, BANK(PokemonPalettes) ; also reads a palette override in WRAM
	call FarCopyBytes
	pop de
	pop bc
	ld a, b
	call VaryMonPalBuffer
	pop af
	ldh [rSVBK], a
	ld hl, wMonPalBuffer
	pop bc
	pop de
	ret

	assert BANK(wMonPalBuffer) == BANK(wBGPals1)
	assert BANK(wMonPalBuffer) == BANK(wMonPalOverrideEntries)

VaryMonPalBuffer:
; a = species, d = Atk:Def DVs, e = Spe:Spc DVs.
; Varies the light and dark colours in wMonPalBuffer (its WRAM bank mapped).
	cp EGG
	ret z
	ld b, a
	ld a, [wOptions3]
	bit NO_COLOR_VARY, a
	ret nz
	ld a, b
	cpspecies SMEARGLE
	ld hl, wMonPalBuffer
	jr nz, .vary_light

; Smeargle: the dark colour is a paint picked by (Atk & %11) << 2 | (Def & %11).
; The light (body) colour stays as it is.
	ld a, d
	swap a
	and %11
	add a
	add a
	ld c, a
	ld a, d
	and %11
	or c
	add a ; * PAL_COLOR_SIZE
	add LOW(SmearglePaintColors)
	ld l, a
	adc HIGH(SmearglePaintColors)
	sub l
	ld h, a
	ld a, [hli]
	ld [wMonPalBuffer + PAL_COLOR_SIZE], a
	ld a, [hl]
	ld [wMonPalBuffer + PAL_COLOR_SIZE + 1], a
	jr .vary_dark

.vary_light
; light red ~ Atk
	ld a, d
	swap a
	and $f
	ld c, a
	call VaryRedByDV
; light green ~ Def
	ld a, d
	and $f
	ld c, a
	call VaryGreenByDV
; light blue ~ Spe
	ld a, e
	swap a
	and $f
	ld c, a
	call VaryBlueByDV

.vary_dark
	ld hl, wMonPalBuffer + PAL_COLOR_SIZE
; dark red ~ Spc
	ld a, e
	and $f
	ld c, a
	call VaryRedByDV
; dark green ~ HP: (Atk & 1) << 3 | (Def & 1) << 2 | (Spe & 1) << 1 | (Spc & 1)
	ld a, e
	and 1
	ld c, a
	ld a, e
	and $10
	swap a
	add a
	or c
	ld c, a
	ld a, d
	and 1
	add a
	add a
	or c
	ld c, a
	ld a, d
	and $10
	rrca
	or c
	ld c, a
	call VaryGreenByDV
; dark blue ~ Atk xor Spc
	ld a, d
	swap a
	xor e
	and $f
	ld c, a
	; fallthrough

VaryBlueByDV:
; hl = colour (gggr:rrrr, 0bbb:bbgg), c = DV. Preserves de and hl.
	inc hl
	ld a, [hl]
	and %01111100
	rrca
	rrca
	ld b, a
	call VaryChannelByDV
	add a
	add a
	ld b, a
	ld a, [hl]
	and %10000011
	or b
	ld [hld], a
	ret

SmearglePaintColors:
INCLUDE "gfx/pokemon/smeargle/paints.pal"
	assert @ - SmearglePaintColors == 16 * PAL_COLOR_SIZE

VaryChannelByDV:
; b = channel (0-31), c = DV (0-15)
; a <- b + (c & %11) - (c >> 2), with %0010 = +4 and %1000 = -4;
; a result outside 0-31 is moved 5 back inside. Clobbers c.
	ld a, c
	cp %0010
	jr z, .plus4
	cp %1000
	jr z, .minus4
	and %11
	add b
	srl c
	srl c
	sub c
.floor
	jr c, .up
.ceil
	cp 32
	ret c
	sub 5
	ret

.up
	add 5
	ret

.plus4
	ld a, b
	add 4
	jr .ceil

.minus4
	ld a, b
	sub 4
	jr .floor

VaryRedByDV:
; hl = colour (gggr:rrrr, 0bbb:bbgg), c = DV. Preserves de and hl.
	ld a, [hl]
	and %00011111
	ld b, a
	call VaryChannelByDV
	ld b, a
	ld a, [hl]
	and %11100000
	or b
	ld [hl], a
	ret

VaryGreenByDV:
; hl = colour, c = DV. Preserves de and hl.
	push de
	ld a, [hli]
	and %11100000
	swap a
	srl a
	ld b, a ; 00000ggg
	ld a, [hld]
	and %00000011
	swap a
	srl a
	or b
	ld b, a ; 000GGggg
	call VaryChannelByDV
	add a
	swap a ; ggg000GG
	ld d, a
	and %11100000
	ld e, a
	ld a, d
	and %00000011
	ld d, a
	ld a, [hl]
	and %00011111
	or e
	ld [hli], a
	ld a, [hl]
	and %11111100
	or d
	ld [hld], a
	pop de
	ret
