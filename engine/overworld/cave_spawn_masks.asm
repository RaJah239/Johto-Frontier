CheckCaveSpawnMask::
; IsSpawnGround in a cave or dungeon: z if the player can reach spot d, e (map
; object coordinates, in the map), or if the map has no mask
; (data/maps/cave_spawn_masks.asm). Preserves de.
	ld hl, CaveSpawnMasks
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
.find
	ld a, [hli]
	cp -1
	jr z, .reachable
	cp b
	ld a, [hli]
	jr nz, .next
	cp c
	jr z, .found
.next
	inc hl
	inc hl
	jr .find

.reachable
	xor a
	ret

.found
	ld a, [hli]
	ld h, [hl]
	ld l, a
; hl += y * (2 * width + 7) / 8 + x / 8
	ld a, [wMapWidth]
	add a
	add 7
	rrca
	rrca
	rrca
	and %11111
	ld c, a
	ld b, 0
	ld a, e
	sub 4
	jr z, .got_row
.row
	add hl, bc
	dec a
	jr nz, .row
.got_row
	ld a, d
	sub 4
	ld b, a
	rrca
	rrca
	rrca
	and %11111
	add l
	ld l, a
	adc h
	sub l
	ld h, a
; bit 7 - x % 8, into carry
	ld a, b
	and %111
	inc a
	ld b, a
	ld a, [hl]
.bit
	rlca
	dec b
	jr nz, .bit
	sbc a ; $ff if reachable
	inc a ; z if reachable
	ret

INCLUDE "data/maps/cave_spawn_masks.asm"
