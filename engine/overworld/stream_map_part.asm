; Walking streams only the entering screen edge (port of Polished Crystal's
; StreamMapPart). The edge is decoded straight from the map blocks and the
; decompressed metatile/attribute tables into the VBlank upload buffers
; (wBGMapBuffer, wBGMapPalBuffer), in the layout ScrollMap* queues: a row is
; two 20-tile scanlines, a column is 18 packed 2-tile scanlines.
; wTilemap/wAttrmap are NOT kept up to date while walking: the VRAM BG map is
; the screen. Anything that reads the whole overworld screen rebuilds them
; first with LoadOverworldTilemap(AndAttrmapPals), as map setup, OpenText,
; menus, battles and refreshmap/reloadmappart already do.

StreamOverworldEdge::
; Queue the edge the step in wPlayerStepDirection brings on screen. Call after
; UpdateOverworldMap has moved the anchor (as _LoadOverworldTilemap expects).
	ld a, [wMapBorderBlock]
	ldh [hMapBorderBlock], a
	ld a, [wMapWidth]
	add 3 * 2 ; surrounding tiles
	ldh [hMapWidthPlus6], a
	ldh a, [rSVBK]
	push af
	call .GetEdge
	push af
	; the anchor and metatile position are in WRAMX: read them before
	; switching to the tables' banks
	call StreamMapSetup
	pop af
	push de
	push bc
	push af
	ld a, BANK(wDecompressedMetatiles)
	ldh [rSVBK], a
	pop af
	push af
	ld hl, wBGMapBuffer
	jr c, .tile_column
	call StreamMapRow_Tiles
	jr .tiles_done
.tile_column
	call StreamMapColumn_Tiles
.tiles_done
	ld a, BANK(wDecompressedAttributes)
	ldh [rSVBK], a
	pop af
	pop bc
	pop de
	ld hl, wBGMapPalBuffer
	jr c, .attr_column
	call StreamMapRow_Attrs
	jr .done
.attr_column
	call StreamMapColumn_Attrs
.done
	pop af
	ldh [rSVBK], a
	ret

.GetEdge:
; Returns b, c = the edge's screen y, x in 2x2 units, a = its length in 2x2s,
; carry = a column (else a row).
	ld a, [wPlayerStepDirection]
	assert DOWN == 0
	and a ; clears carry
	lb bc, (SCREEN_HEIGHT - 2) / 2, 0
	jr z, .row
	cp UP
	lb bc, 0, 0
	jr z, .row
	cp LEFT
	jr z, .column
	assert RIGHT == LEFT + 1
	lb bc, 0, (SCREEN_WIDTH - 2) / 2
.column
	ld a, SCREEN_HEIGHT / 2
	scf
	ret

.row
	ld a, SCREEN_WIDTH / 2
	and a
	ret

StreamMapSetup:
; b, c: screen y, x in 2x2 units; a: number of 2x2s.
; Returns de = map block, c = the 2x2's offset in its 4x4 metatile,
; b = number of 2x2s. Clobbers hl.
	push af
	ld a, [wPlayerMetatileX]
	add c
	ld c, a
	ld a, [wPlayerMetatileY]
	add b
	ld b, a
	; quarter offset within a 4x4 metatile: (y & 1) * 8 + (x & 1) * 2
	and 1
	add a
	add a
	add a
	ld h, a
	ld a, c
	and 1
	add a
	or h
	push af
	ld hl, wOverworldMapAnchor
	ld a, [hli]
	ld h, [hl]
	ld l, a
	srl c
	ld e, c
	ld d, 0
	add hl, de
	srl b
	jr z, .got_block
	ldh a, [hMapWidthPlus6]
	ld e, a
.block_row
	add hl, de
	dec b
	jr nz, .block_row
.got_block
	ld d, h
	ld e, l
	pop af
	ld c, a
	pop af
	ld b, a
	ret

MACRO stream_map_quarters
; \1: row or column; \2: HIGH(the decompressed table)
; hl: destination; de, c, b: as StreamMapSetup returns them
	assert !STRCMP("\1", "row") || !STRCMP("\1", "column")
.quarter
	ld a, [de]
	and a ; block 0 is the border block, as in _LoadOverworldTilemap
	jr nz, .not_border
	ldh a, [hMapBorderBlock]
.not_border
	push de
	swap a
	ld d, a
	and $f0
	or c
	ld e, a
	ld a, d
	and $f
	add \2
	ld d, a
	ld a, [de]
	inc e
	ld [hli], a
	ld a, [de]
	inc e
	inc e
	inc e
	ld [hl], a
if !STRCMP("\1", "column")
	inc hl ; packed: the second scanline follows the first
else
	ld a, SCREEN_WIDTH - 1
	add l
	ld l, a
	adc h
	sub l
	ld h, a
endc
	ld a, [de]
	inc e
	ld [hli], a
	ld a, [de]
	ld [hl], a
	pop de
if !STRCMP("\1", "column") ; next two scanlines; the metatile's other vertical half
	inc hl
	ld a, c
	xor 8
	ld c, a
	and 8
	jr nz, .same_block
	ldh a, [hMapWidthPlus6]
	add e
	ld e, a
	adc d
	sub e
	ld d, a
else ; next two columns; the metatile's other horizontal half
	ld a, l
	sub SCREEN_WIDTH - 1
	ld l, a
	jr nc, .same_page
	dec h
.same_page
	ld a, c
	xor 2
	ld c, a
	and 2
	jr nz, .same_block
	inc de
endc
.same_block
	dec b
	jr nz, .quarter
	ret
ENDM

	assert LOW(wDecompressedMetatiles) == 0 && LOW(wDecompressedAttributes) == 0

StreamMapRow_Tiles:
	stream_map_quarters row, HIGH(wDecompressedMetatiles)

StreamMapColumn_Tiles:
	stream_map_quarters column, HIGH(wDecompressedMetatiles)

StreamMapRow_Attrs:
	stream_map_quarters row, HIGH(wDecompressedAttributes)

StreamMapColumn_Attrs:
	stream_map_quarters column, HIGH(wDecompressedAttributes)
