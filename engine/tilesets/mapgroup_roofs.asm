LoadMapGroupRoof::
; These tilesets support dynamic per-mapgroup roof tiles.
	ld a, [wMapTileset]
	cp TILESET_JOHTO
	jr z, .load_roof
	cp TILESET_JOHTO_MODERN
	jr z, .load_roof
	cp TILESET_SAFARI_ROUTE
	jr z, .load_roof
	cp TILESET_BATTLE_TOWER_OUTSIDE
	ret nz

.load_roof
	ld a, [wMapGroup]
	ld e, a
	ld d, 0
	ld hl, MapGroupRoofs
	add hl, de
	ld a, [hl]
	cp -1
	ret z
	ld hl, Roofs
	ld bc, ROOF_LENGTH tiles
	call AddNTimes
	ld de, vTiles2 tile $0a
	ld bc, ROOF_LENGTH tiles
	jmp CopyBytes

INCLUDE "data/maps/roofs.asm"
