; The Field Guide (a key item): the wild Pokemon of the map the player is on,
; one tab for each way they are met (constants/field_guide_constants.asm).
; The grid is the grid Pokedex's (engine/pokedex/pokedex_grid.asm): 5 x 3 minis
; as 8x16 sprites from VRAM bank 1, every row in its own colours (LCDDexGrid),
; a gray silhouette if never seen. Below the grid, the selected one's name, the
; tab's caught/total, its chance now (by rod when fishing) and the times of day
; it is met. A plays its cry once seen.
;
; The lists come from the wild tables themselves (no swarms). Surfing and
; fishing count only if the map has water.
;
; The screen is built with the LCD off and shown at once. A tab change reloads
; only the minis (hidden for the frame they change in) and the rows that
; change; a cursor move pushes only its cells and the info. Nothing waits for
; WaitBGMap's four frames.

DEF GUIDE_COLS EQU 5
DEF GUIDE_ROWS EQU 3
	assert GUIDE_COLS * GUIDE_ROWS == GUIDE_CELLS
	assert GUIDE_COLS == DEXGRID_LCD_COLS && GUIDE_ROWS == DEXGRID_LCD_ROWS

DEF GUIDE_CELL_W  EQU 4 ; tiles
DEF GUIDE_CELL_H  EQU 3
DEF GUIDE_GRID_Y  EQU 4 ; the first row of cells; each mini is a tile in
	assert GUIDE_GRID_Y * TILE_WIDTH == GUIDE_LCD_FIRST_LINE
	assert GUIDE_CELL_H * TILE_WIDTH == DEXGRID_LCD_ROW_H
DEF GUIDE_TAB_Y   EQU 2
DEF GUIDE_INFO_Y  EQU GUIDE_GRID_Y + GUIDE_ROWS * GUIDE_CELL_H + 1 ; name, chance, times
DEF GUIDE_INFO_ROWS EQU 3
	assert GUIDE_INFO_Y + GUIDE_INFO_ROWS + 1 == SCREEN_HEIGHT
DEF GUIDE_INFO_W EQU SCREEN_WIDTH - 2 ; tiles
DEF GUIDE_INFO_TILE EQU 0 ; its tiles: vTiles2, VRAM bank 1
DEF GUIDE_INFO_TILES EQU GUIDE_INFO_ROWS * GUIDE_INFO_W
DEF GUIDE_INFO_CANVAS EQUS "wDexGridIcons" ; drawn here (WRAMX), then sent by GDMA
	assert GUIDE_INFO_TILES * LEN_2BPP_TILE <= 15 * 4 tiles
DEF GUIDE_CHANCE_X EQU 36 ; pixels: the % after "Chance"
DEF GUIDE_ROD_W    EQU 48 ; pixels: "Old 85%", "Good 35%", "Super 100%"
; The GDMA keeps interrupts off for a line every 3 tiles: send them when it
; delays neither LCDDexGrid's palettes nor the VBlank interrupt: after the
; grid's last palettes and well before VBlank, or from VBlank (its interrupt
; has run) to well before the second row's palettes
DEF GUIDE_SEND_LINES EQU (GUIDE_INFO_TILES + 2) / 3
DEF GUIDE_SEND_FIRST_LINE EQU GUIDE_LCD_FIRST_LINE + (GUIDE_ROWS - 1) * DEXGRID_LCD_ROW_H + GUIDE_COLS + DEXGRID_LCD_SLACK + 1
DEF GUIDE_SEND_LAST_LINE  EQU SCREEN_HEIGHT_PX - GUIDE_SEND_LINES - 4
DEF GUIDE_SEND_EARLY_LAST_LINE EQU GUIDE_LCD_FIRST_LINE + DEXGRID_LCD_ROW_H - GUIDE_SEND_LINES - 4
	assert GUIDE_SEND_EARLY_LAST_LINE > 0
DEF GUIDE_EMPTY_Y EQU 7

DEF GUIDE_SCRATCH_PAL EQU 5 ; OBJ palette: each mini's palette is made here
DEF PALRGB_GUIDE_SILHOUETTE EQU palred 14 + palgreen 14 + palblue 14
DEF PAL_GUIDE_CURSOR  EQU 1 ; BG palette of the selected cell

FieldGuide::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ldh a, [hInMenu]
	push af
	ldh a, [hMapAnims]
	push af
	ldh a, [hSCX]
	push af
	ldh a, [hSCY]
	push af
	ldh a, [hWY]
	push af
	ld a, TRUE
	ldh [hInMenu], a
	xor a
	ldh [hMapAnims], a
	ldh [hBGMapMode], a
	call Guide_BuildLists
	call Guide_InitScreen
.loop
	call JoyTextDelay
	ldh a, [hJoyPressed]
	bit B_BUTTON_F, a
	jr nz, .done
	bit SELECT_F, a
	jr nz, .next_method
	bit A_BUTTON_F, a
	call nz, Guide_Cry
	ldh a, [hJoyLast]
	and D_PAD
	jr nz, .dpad
	call Guide_ClearCanvas
	jr .delay

.dpad
	call Guide_HandleDPad
.delay
	call DelayFrame
	jr .loop

.next_method
	ld c, 1
	call Guide_ChangeMethod
	jr .loop

.done
	call Guide_Close
	pop af
	ldh [hWY], a
	pop af
	ldh [hSCY], a
	pop af
	ldh [hSCX], a
	pop af
	ldh [hMapAnims], a
	pop af
	ldh [hInMenu], a
	pop af
	ldh [rSVBK], a
	ret

Guide_Close:
; White at once, minis included, then back to 8x8 sprites, no sprites and
; plain attributes for the screen the caller redraws.
	newfarcall DexGrid_StopLCD
	call ClearPalettes
	call DelayFrame
	call ClearSprites
	ldh a, [rLCDC]
	res rLCDC_SPRITE_SIZE, a
	ldh [rLCDC], a
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	call ByteFill
	ld de, SFX_READ_TEXT_2
	jmp PlaySFX

Guide_Cry:
; the selected species' cry, once seen
	ld a, [wGuideCursor]
	call Guide_CellSpecies
	ld a, d
	or e
	ret z
	call Guide_IndexSeen
	ret z
	xor a ; as PlayMonCry2
	ld [wStereoPanningMask], a
	ld [wCryTracks], a
	dec de ; its PokemonCries row
	jmp PlayCry

; The lists

Guide_BuildLists:
; wGuideEntries: up to GUIDE_CELLS species of each method, wGuideCounts of each
	ld hl, wGuideCounts
	ld bc, NUM_GUIDE_METHODS
	xor a
	call ByteFill

	call Guide_FindSafariArea
	jmp c, Guide_AddSafariMons
	newfarcall GrassWildmonsForGuide
	jr nc, .no_grass
	ld de, wGuideBuffer
	ld bc, GRASS_WILDDATA_LENGTH
	ld a, BANK(JohtoGrassWildMons)
	call FarCopyBytes
	ld hl, wGuideBuffer + 2 + 3 ; past the map and the morning, day and night rates
	lb bc, GUIDE_GRASS, NUM_GRASSMON * 3
	call Guide_AddSlots
.no_grass

	call Guide_HasWater
	jr nc, .no_water
	newfarcall WaterWildmonsForGuide
	jr nc, .no_surf
	ld de, wGuideBuffer
	ld bc, WATER_WILDDATA_LENGTH
	ld a, BANK(JohtoWaterWildMons)
	call FarCopyBytes
	ld hl, wGuideBuffer + 2 + 1 ; past the map and the rate
	lb bc, GUIDE_SURF, NUM_WATERMON
	call Guide_AddSlots
.no_surf
	call Guide_AddFish
.no_water

	ld hl, TreeMonMaps
	newfarcall GetTreeMonSet
	jr nc, .no_trees
	newfarcall GetTreeMons
	ld b, GUIDE_TREE
	call c, Guide_AddTreeMons
.no_trees
	ld hl, RockMonMaps
	newfarcall GetTreeMonSet
	ret nc
	newfarcall GetRockMons
	ret nc
	ld b, GUIDE_ROCK
	assert BANK(RockSmashMons) == BANK(TreeMons)
	; fallthrough

Guide_AddTreeMons:
; Add the species of the TreeMons or RockSmashMons set at hl (chance, species,
; level; -1 ends it) to method b.
	ld a, BANK(TreeMons)
	call GetFarByte
	cp -1
	ret z
	inc hl
	push hl
	ld a, BANK(TreeMons)
	call GetFarWord
	ld d, h
	ld e, l
	call Guide_Add
	pop hl
	inc hl
	inc hl
	inc hl ; the level
	jr Guide_AddTreeMons

Guide_AddSlots:
; Add the species of the c wildmon slots (level, species) at hl to method b.
	inc hl ; the level
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	push bc
	call Guide_Add
	pop bc
	pop hl
	dec c
	jr nz, Guide_AddSlots
	ret

Guide_AddFish:
; The species of all three rods of the map's fishing group
	call GetFishingGroup
	and a
	ret z
	dec a
	ld hl, FishGroups + 1 ; past the chance of a bite
	ld bc, FISHGROUP_DATA_LENGTH
	call AddNTimes
	ld c, 3 ; old, good and super
.rod
	push bc
	push hl
	ld a, BANK(FishGroups)
	call GetFarWord
.slot
	; chance, species (0: TimeFishGroups), level (or TimeFishGroups index)
	ld a, BANK(FishGroups)
	call GetFarByte
	push af ; the last slot's is 100 percent
	inc hl
	push hl
	ld a, BANK(FishGroups)
	call GetFarWord
	ld d, h
	ld e, l
	pop hl
	inc hl
	inc hl
	ld a, d
	or e
	jr nz, .add
	; one species by day, another at night
	push hl
	ld a, BANK(FishGroups)
	call GetFarByte
	ld hl, TimeFishGroups
	ld bc, 2 * 3 ; day species, level, night species, level
	call AddNTimes
	push hl
	ld a, BANK(TimeFishGroups)
	call GetFarWord
	ld d, h
	ld e, l
	ld b, GUIDE_FISH
	call Guide_Add
	pop hl
	inc hl
	inc hl
	inc hl
	ld a, BANK(TimeFishGroups)
	call GetFarWord
	ld d, h
	ld e, l
	pop hl
.add
	push hl
	ld b, GUIDE_FISH
	call Guide_Add
	pop hl
	inc hl ; the level
	pop af
	cp 100 percent
	jr c, .slot
	pop hl
	inc hl
	inc hl
	pop bc
	dec c
	jr nz, .rod
	ret

Guide_FindSafariArea:
; carry if the map is a Safari Zone area, with its SafariZoneMons list
; pointers (SAFARI_LIST_* order) in wGuideBuffer
	ld hl, SafariZoneMons
.find
	ld a, BANK(SafariZoneMons)
	call GetFarByte
	cp -1
	ret z ; (no carry)
	inc hl
	ld b, a
	ld a, BANK(SafariZoneMons)
	call GetFarByte
	inc hl
	ld c, a
	ld a, [wMapGroup]
	cp b
	jr nz, .next
	ld a, [wMapNumber]
	cp c
	jr z, .found
.next
	ld de, NUM_SAFARI_LISTS * 2
	add hl, de
	jr .find

.found
	ld de, wGuideBuffer
	ld bc, NUM_SAFARI_LISTS * 2
	ld a, BANK(SafariZoneMons)
	call FarCopyBytes
	scf
	ret

Guide_SafariList:
; hl = the area's list a (SAFARI_LIST_*) from wGuideBuffer; z (and a = 0) if
; it has none
	add a
	add LOW(wGuideBuffer)
	ld l, a
	adc HIGH(wGuideBuffer)
	sub l
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ret

Guide_AddSafariMons:
; The species of all the area's lists: its times of day's to GUIDE_GRASS, the
; surf list's to GUIDE_SURF and the rods' to GUIDE_FISH
	assert SAFARI_LIST_NITE + 1 == SAFARI_LIST_SURF && SAFARI_LIST_SURF + 1 == SAFARI_LIST_OLD_ROD
	ld c, 0
.list
	ld b, GUIDE_GRASS
	ld a, c
	cp SAFARI_LIST_SURF
	jr c, .got_method
	ld b, GUIDE_SURF
	jr z, .got_method
	ld b, GUIDE_FISH
.got_method
	push bc
	call Guide_SafariList
	call nz, .AddList
	pop bc
	inc c
	ld a, c
	cp NUM_SAFARI_LISTS
	jr c, .list
	ret

.AddList:
; the species of list hl (chance, species, min and max level; the chances add
; up to 100) to method b
	ld c, 0 ; the chances so far
.mon
	ld a, BANK(SafariZoneMons)
	call GetFarByte
	add c
	ld c, a
	inc hl
	push hl
	push bc
	ld a, BANK(SafariZoneMons)
	call GetFarWord
	ld d, h
	ld e, l
	call Guide_Add
	pop bc
	pop hl
	ld de, 2 + 2 ; the species and levels
	add hl, de
	ld a, c
	cp 100
	jr c, .mon
	ret

Guide_SafariChance:
; a = the chance (%) of wGuideSpecies in the area's list a (SAFARI_LIST_*;
; Guide_FindSafariArea first), 0 if it has none
	call Guide_SafariList
	ret z
	lb bc, 0, 0 ; b = its chance, c = the chances so far
.mon
	ld a, BANK(SafariZoneMons)
	call GetFarByte
	ld e, a
	add c
	ld c, a
	inc hl
	push hl
	ld a, BANK(SafariZoneMons)
	call GetFarWord
	call Guide_IsSpeciesHL
	pop hl
	jr nz, .next
	ld a, b
	add e
	ld b, a
.next
	ld de, 2 + 2 ; the species and levels
	add hl, de
	ld a, c
	cp 100
	jr c, .mon
	ld a, b
	ret

Guide_Add:
; Add species index de to method b's list, unless it is there or full.
; Preserves b, de.
	ld a, d
	or e
	ret z
	ld a, b
	add LOW(wGuideCounts)
	ld l, a
	adc HIGH(wGuideCounts)
	sub l
	ld h, a
	push hl ; the count
	ld a, [hl]
	push af
	ld c, 0
	ld a, b
	call Guide_MethodEntryAddress
	pop af
	ld c, a
	inc c
.find
	dec c
	jr z, .new
	ld a, [hli]
	cp e
	ld a, [hli]
	jr nz, .find
	cp d
	jr nz, .find
	pop hl
	ret

.new
	pop hl
	ld a, [hl]
	cp GUIDE_CELLS
	ret nc
	inc [hl]
	ld c, a
	ld a, b
	call Guide_MethodEntryAddress
	ld [hl], e
	inc hl
	ld [hl], d
	ret

Guide_HasWater:
; carry if a block of the map has water to surf or fish on. Each block is
; looked at once.
	ld hl, wGuideBlocks
	ld bc, 256 / 8
	xor a
	call ByteFill
	ld a, [wMapWidth]
	add 2 * MAP_CONNECTION_PADDING_WIDTH
	ld e, a
	ld d, 0
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH
rept MAP_CONNECTION_PADDING_WIDTH
	add hl, de
endr
	ld a, [wMapHeight]
	ld b, a
.row
	push hl
	ld a, [wMapWidth]
	ld c, a
.block
	ld a, [hli]
	push hl
	push bc
	push de
	call .Check
	pop de
	pop bc
	pop hl
	jr c, .water
	dec c
	jr nz, .block
	pop hl
	add hl, de
	dec b
	jr nz, .row
	and a
	ret

.water
	pop hl
	ret

.Check:
; carry if block a has water (nc if it was looked at before)
	ld e, a
	srl a
	srl a
	srl a
	add LOW(wGuideBlocks)
	ld l, a
	adc HIGH(wGuideBlocks)
	sub l
	ld h, a
	ld a, e
	and 7
	ld b, a
	inc b
	ld a, $80 ; rotated b times: 1 << (block & 7)
.bit
	rlca
	dec b
	jr nz, .bit
	ld b, a
	and [hl]
	ret nz ; (and clears the carry)
	ld a, b
	or [hl]
	ld [hl], a
	; the block's four collisions
	ld l, e
	ld h, 0
	add hl, hl
	add hl, hl
	ld a, [wTilesetCollisionAddress]
	ld c, a
	ld a, [wTilesetCollisionAddress + 1]
	ld b, a
	add hl, bc
	ld c, 4
.tile
	ld a, [wTilesetCollisionBank]
	call GetFarByte
	inc hl
	call GetTilePermission
	cp WATER_TILE
	scf
	ret z
	dec c
	jr nz, .tile
	and a
	ret

Guide_MethodEntryAddress:
; a = method, c = cell -> hl = its entry. Preserves bc, de.
	push bc
	ld b, a
	swap a
	sub b
	assert GUIDE_CELLS == 15 && NUM_GUIDE_METHODS * GUIDE_CELLS * 2 <= $100
	add c
	add a
	pop bc
	add LOW(wGuideEntries)
	ld l, a
	adc HIGH(wGuideEntries)
	sub l
	ld h, a
	ret

Guide_Count:
; a = the number of species of the current method. Preserves bc, de, hl.
	push hl
	ld a, [wGuideMethod]
	add LOW(wGuideCounts)
	ld l, a
	adc HIGH(wGuideCounts)
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	ret

Guide_CellSpecies:
; a = cell -> de = its species index (0 if none). Preserves bc.
	ld e, a
	call Guide_Count
	cp e
	ld a, e
	ld de, 0
	ret z
	ret c
	push bc
	ld c, a
	ld a, [wGuideMethod]
	call Guide_MethodEntryAddress
	pop bc
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ret

Guide_IndexSeen:
; nz if species index de is seen. Preserves de.
	push de
	ld b, d
	ld c, e
	ld hl, wPokedexSeen
	ld d, CHECK_FLAG
	jr Guide_IndexFlag

Guide_IndexCaught:
; nz if species index de is caught. Preserves de.
	push de
	ld b, d
	ld c, e
	ld hl, wPokedexCaught
	ld d, CHECK_FLAG
Guide_IndexFlag:
	call PokedexFlagAction
	pop de
	ret

; The tabs and the cursor

Guide_StepMethod:
; wGuideMethod = the next method in direction c (1 or -1) with species, of the
; next b. nc if none has any.
	ld a, [wGuideMethod]
.next
	add c
	cp -1
	jr nz, .not_below
	ld a, NUM_GUIDE_METHODS - 1
.not_below
	cp NUM_GUIDE_METHODS
	jr c, .got_method
	xor a
.got_method
	ld e, a
	ld d, 0
	ld hl, wGuideCounts
	add hl, de
	ld a, [hl]
	and a
	ld a, e
	jr nz, .found
	dec b
	jr nz, .next
	and a
	ret

.found
	ld [wGuideMethod], a
	scf
	ret

Guide_ChangeMethod:
; c = 1 or -1: the next or previous method with species
	ld b, NUM_GUIDE_METHODS - 1
	call Guide_StepMethod
	ret nc
	jmp Guide_ShowMethod

Guide_HandleDPad:
; a = the directions pressed
	ld b, a
	call Guide_Count
	ld c, a
	ld a, [wGuideCursor]
	bit D_RIGHT_F, b
	jr nz, .right
	bit D_LEFT_F, b
	jr nz, .left
	bit D_DOWN_F, b
	jr nz, .down
; up
	sub GUIDE_COLS
	ret c
	jr .move

.down
	add GUIDE_COLS
	cp c
	ret nc
	jr .move

.right
	inc a
	cp c
	jr c, .move
	ld c, 1
	jr Guide_ChangeMethod

.left
	dec a
	cp -1
	jr nz, .move
	ld c, -1
	jr Guide_ChangeMethod

.move
	ld hl, wGuideCursor
	ld c, [hl]
	ld [hl], a
	; the cursor first (shown in this frame), then the info (sent in the lines
	; after the grid)
	ld a, c
	ld b, 0
	call Guide_SetCellAttr
	ld a, [wGuideCursor]
	ld b, PAL_GUIDE_CURSOR
	call Guide_SetCellAttr
	; fallthrough

Guide_ShowInfo:
	call Guide_DrawInfo
	jmp Guide_SendInfo

Guide_SetCellAttr:
; a = cell, b = BG palette: its attributes, pushed to the screen
	call Guide_CellCoords
	call Guide_Coord
	push de
	ld de, wAttrmap - wTilemap
	add hl, de
	ld de, SCREEN_WIDTH - GUIDE_CELL_W
	ld c, GUIDE_CELL_H
.row
	ld a, b
rept GUIDE_CELL_W
	ld [hli], a
endr
	add hl, de
	dec c
	jr nz, .row
	pop de
	lb bc, GUIDE_CELL_H, GUIDE_CELL_W
	ld a, TRUE
	jr Guide_PushRect.attrs_only

Guide_CellCoords:
; a = cell -> d = its first tile row, e = its first tile column. Preserves bc.
	ld d, GUIDE_GRID_Y - GUIDE_CELL_H
.row
	ld e, a
	ld a, d
	add GUIDE_CELL_H
	ld d, a
	ld a, e
	sub GUIDE_COLS
	jr nc, .row
	ld a, e
	add a
	add a
	assert GUIDE_CELL_W == 4
	ld e, a
	ret

Guide_Coord:
; hl = wTilemap + d * SCREEN_WIDTH + e. Preserves bc, de.
	push bc
	ld l, d
	ld h, 0
	add hl, hl
	add hl, hl
	ld b, h
	ld c, l
	add hl, hl
	add hl, hl
	add hl, bc
	ld c, e
	ld b, 0
	add hl, bc
	ld bc, wTilemap
	add hl, bc
	pop bc
	ret

Guide_PushRect:
; Copy rows d to d + b - 1, columns e to e + c - 1 of wTilemap and wAttrmap to
; the BG map at hBGMapAddress. Each write waits for VRAM, so the LCD may be on
; (and LCDDexGrid running: interrupts are off only for a write).
; .attrs_only with a = TRUE: wAttrmap's alone (half the writes).
	xor a
.attrs_only
	ld [wGuideRectAttrs], a
	ld a, b
	ld [wGuideRectH], a
	ld a, c
	ld [wGuideRectW], a
	call Guide_Coord
	push hl
	ld l, d
	ld h, 0
rept 5 ; BG_MAP_WIDTH
	add hl, hl
endr
	assert BG_MAP_WIDTH == 1 << 5
	ld d, 0
	add hl, de
	ldh a, [hBGMapAddress]
	ld e, a
	ldh a, [hBGMapAddress + 1]
	ld d, a
	add hl, de
	ld d, h
	ld e, l
	pop hl
.row
	push hl
	push de
	ld a, [wGuideRectAttrs]
	and a
	jr nz, .attrs
	call .Copy ; (a = 0: VRAM bank 0)
	pop de
	pop hl
	push hl
	push de
.attrs
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld a, 1
	call .Copy
	pop de
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld a, e
	add BG_MAP_WIDTH
	ld e, a
	jr nc, .no_carry
	inc d
.no_carry
	ld a, [wGuideRectH]
	dec a
	ld [wGuideRectH], a
	jr nz, .row
	ret

.Copy:
; [wGuideRectW] bytes from hl to de in VRAM bank a
	ldh [rVBK], a
	ld a, [wGuideRectW]
	ld c, a
.byte
	di
.wait
	ldh a, [rSTAT]
	and rSTAT_MODE_2 ; modes 2 and 3 (mode 2 lasts long enough for the write)
	jr nz, .wait
	ld a, [hli]
	ld [de], a
	ei
	inc de
	dec c
	jr nz, .byte
	xor a
	ldh [rVBK], a
	ret

; The screen

Guide_InitScreen:
	call ClearSprites
	call DisableLCD
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	call LoadStandardFont ; (fast with the LCD off)
	call LoadFontsExtra

	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, " "
	call ByteFill
	hlcoord 0, 0
	lb bc, GUIDE_TAB_Y, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 0, GUIDE_INFO_Y - 1
	lb bc, GUIDE_INFO_ROWS, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	call ByteFill

	; the info box shows its own tiles (VRAM bank 1), drawn in the VWF font
	hlcoord 1, GUIDE_INFO_Y
	ld a, GUIDE_INFO_TILE
	ld c, GUIDE_INFO_ROWS
.info_row
	ld b, GUIDE_INFO_W
.info_tile
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], VRAM_BANK_1
	pop hl
	ld [hli], a
	inc a
	dec b
	jr nz, .info_tile
	inc hl
	inc hl ; the box's sides
	dec c
	jr nz, .info_row

	; the place's name
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	ld e, a
	farcall GetLandmarkName
	hlcoord 1, 1
	ld de, wStringBuffer1
	call PlaceString

	ld hl, .Palettes
	ld de, wBGPals1
	ld bc, 2 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM

	; the first method with species
	ld a, NUM_GUIDE_METHODS - 1
	ld [wGuideMethod], a
	lb bc, NUM_GUIDE_METHODS, 1
	call Guide_StepMethod
	jr c, .got_method
	xor a
	ld [wGuideMethod], a
	hlcoord 2, GUIDE_EMPTY_Y
	ld de, .NoneText
	call PlaceString
	hlcoord 2, GUIDE_EMPTY_Y + 2
	ld de, .NoneText2
	call PlaceString
.got_method
	xor a
	ld [wGuideCursor], a
	ld [wGuideCanvasClean], a
	call Guide_ShowMethod

	ldh a, [rLCDC]
	set rLCDC_SPRITE_SIZE, a
	set rLCDC_SPRITES_ENABLE, a
	ldh [rLCDC], a
	ld b, 0 ; tiles and attributes, straight to the BG map (the LCD is off)
	newfarcall _SafeCopyTilemapAtOnce
	call Guide_StartLCD
	jmp EnableLCD

.NoneText:  db "No wild #mon@"
.NoneText2: db "live here.@"

.Palettes:
; 0: the page
	RGB 31, 31, 31
	RGB 21, 21, 21
	RGB 10, 10, 10
	RGB 00, 00, 00
; PAL_GUIDE_CURSOR: the selected cell
	RGB 21, 27, 31
	RGB 21, 21, 21
	RGB 10, 10, 10
	RGB 00, 00, 00

Guide_ShowMethod:
; Show the current method's tab, with the cursor on its first species. With
; the LCD on, the minis are hidden for the frame they change in.
	ld a, [wGuideCursor]
	ld b, 0
	call Guide_SetCellAttr
	xor a
	ld [wGuideCursor], a
	call Guide_HideMinis
	call DelayFrame ; (none with the LCD off)
	; the info first: its canvas is where the minis are staged, and it is sent
	; in this frame's lines after the grid
	call Guide_CaughtCount ; (once a tab: the cursor moves leave it)
	ld [wGuideCaught], a
	call Guide_ShowInfo
	call Guide_LoadMinis
	call Guide_DrawTab
	call Guide_Count
	and a
	jr z, .no_cursor
	xor a
	ld b, PAL_GUIDE_CURSOR
	call Guide_SetCellAttr
.no_cursor
	lb de, GUIDE_TAB_Y, 1
	lb bc, 1, SCREEN_WIDTH - 2
	call Guide_PushRect
	; fallthrough

Guide_ShowMinis:
; Two 8x16 sprites for each species of the current method; palette = column
; (LCDDexGrid sets every row's colours). The rest stay hidden.
	ld a, TRUE
	ldh [hOAMUpdate], a ; (not half updated in a VBlank)
	call Guide_Count
	ld b, a
	ld c, 0
	ld hl, wShadowOAM
.loop
	ld a, c
	cp b
	jr nc, .done
	push bc
	call Guide_CellCoords
	ld a, e
	srl a
	srl a
	or VRAM_BANK_1
	ld b, a
	; the mini is in the cell's second and third tiles of its second row
	ld a, d
	inc a
	add a
	add a
	add a
	add 16 ; OAM y
	ld d, a
	ld a, e
	inc a
	add a
	add a
	add a
	add 8 ; OAM x
	ld e, a
	ld a, c
	add a
	add a
	ld c, a ; tiles 4n to 4n + 3
	ld [hl], d
	inc hl
	ld [hl], e
	inc hl
	ld [hl], c
	inc hl
	ld [hl], b
	inc hl
	ld [hl], d
	inc hl
	ld a, e
	add TILE_WIDTH
	ld [hli], a
	ld a, c
	add 2
	ld [hli], a
	ld [hl], b
	inc hl
	pop bc
	inc c
	jr .loop

.done
	xor a
	ldh [hOAMUpdate], a
	ret

Guide_HideMinis:
	ld hl, wShadowOAM
	ld b, GUIDE_CELLS * 2
	xor a
.loop
	ld [hli], a
	inc hl
	inc hl
	inc hl
	dec b
	jr nz, .loop
	ret

Guide_DrawTab:
	hlcoord 1, GUIDE_TAB_Y
	ld bc, SCREEN_WIDTH - 2
	ld a, " "
	call ByteFill
	ld a, "←"
	ldcoord_a 1, GUIDE_TAB_Y
	ld a, "→"
	ldcoord_a SCREEN_WIDTH - 2, GUIDE_TAB_Y
	ld a, [wGuideMethod]
	add a
	ld e, a
	ld d, 0
	ld hl, .Names
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 3, GUIDE_TAB_Y
	jmp PlaceString

.Names:
; entries correspond to GUIDE_* constants
	table_width 2, Guide_DrawTab.Names
	dw .Land
	dw .Surf
	dw .Fish
	dw .Tree
	dw .Rock
	assert_table_length NUM_GUIDE_METHODS

.Land: db "Land@"
.Surf: db "Surfing@"
.Fish: db "Fishing@"
.Tree: db "Headbutt@"
.Rock: db "Rock Smash@"

Guide_DrawInfo:
; The box below the grid, in the VWF font: the selected species' name ("?????"
; if never seen) and the tab's caught/total; its chance now (by rod when
; fishing); the times of day it is met.
	call Guide_ClearCanvas
	ld a, [wGuideCursor]
	call Guide_CellSpecies
	ld a, d
	or e
	ret z
	xor a
	ld [wGuideCanvasClean], a
	ld a, e
	ld [wGuideSpecies], a
	ld a, d
	ld [wGuideSpecies + 1], a

	; the chances (in wGuideBuffer, before wGuideText is written)
	ld a, [wGuideMethod]
	ld e, a
	ld d, 0
	ld hl, .Chances
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	xor a
	ld [wGuideNow], a
	ld [wGuideTimes], a
	call _hl_

	; the name
	ld de, wGuideSpecies
	ld a, [de]
	inc de
	ld b, a
	ld a, [de]
	ld d, a
	ld e, b
	call Guide_IndexSeen
	jr nz, .seen
	ld de, .Unseen
	jr .place_name

.seen
	ld h, d
	ld l, e
	ld de, PokemonNames
	ld bc, MON_NAME_LENGTH - 1
	call GetIndexedTableEntry
	ld de, wGuideName
	ld bc, MON_NAME_LENGTH - 1
	ld a, BANK(PokemonNames)
	call FarCopyBytes
	ld a, "@"
	ld [de], a
	ld de, wGuideName
.place_name
	lb bc, 0, 0
	call Guide_Text

	; caught/total, at the right
	ld hl, wGuideText
	ld de, wGuideCaught
	lb bc, PRINTNUM_LEFTALIGN | 1, 2
	call PrintNum
	ld [hl], "/"
	inc hl
	ld a, [wGuideMethod]
	add LOW(wGuideCounts)
	ld e, a
	adc HIGH(wGuideCounts)
	sub e
	ld d, a
	lb bc, PRINTNUM_LEFTALIGN | 1, 2
	call PrintNum
	ld [hl], "@"
	ld de, wGuideText
	call GetVWFLength
	cpl
	add GUIDE_INFO_W * TILE_WIDTH + 1 ; - the length
	ld c, a
	ld b, 0
	call Guide_Text

	ld a, [wGuideMethod]
	cp GUIDE_FISH
	jr z, .rods
	ld de, .ChanceText
	lb bc, 1, 0
	call Guide_Text
	ld hl, wGuideText
	ld de, wGuideNow
	call Guide_PercentText
	ld de, wGuideText
	lb bc, 1, GUIDE_CHANCE_X
	call Guide_Text
	jr .times

.rods
	; "Old 85%", "Good 35%", "Super --"
	xor a
.rod
	ld [wGuideCell], a ; (free: the minis are loaded)
	add a
	ld e, a
	ld d, 0
	ld hl, .RodNames
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wGuideText
	call CopyName2
	dec hl
	ld [hl], " "
	inc hl
	ld a, [wGuideCell]
	add LOW(wGuideChance)
	ld e, a
	adc HIGH(wGuideChance)
	sub e
	ld d, a
	call Guide_PercentText
	ld a, [wGuideCell]
	ld c, a
	add a
	add c
	swap a
	assert GUIDE_ROD_W == 3 * 16
	ld c, a
	ld b, 1
	ld de, wGuideText
	call Guide_Text
	ld a, [wGuideCell]
	inc a
	cp 3
	jr c, .rod

.times
	ld a, [wGuideTimes]
	cp MORN | DAY | NITE
	ld de, .AnyTimeText
	jr z, .place_times
	ld hl, wGuideText
	bit MORN_F, a
	ld de, .MornText
	call nz, .Word
	ld a, [wGuideTimes]
	bit DAY_F, a
	ld de, .DayText
	call nz, .Word
	ld a, [wGuideTimes]
	bit NITE_F, a
	ld de, .NiteText
	call nz, .Word
	dec hl
	ld [hl], "@" ; over the last space
	ld de, wGuideText
.place_times
	lb bc, 2, 0
	jr Guide_Text

.Word:
	call CopyName2
	dec hl
	ld [hl], " "
	inc hl
	ret

.Chances:
; entries correspond to GUIDE_* constants
	table_width 2, Guide_DrawInfo.Chances
	dw Guide_GrassChances
	dw Guide_SurfChances
	dw Guide_FishChances
	dw Guide_TreeChances
	dw Guide_RockChances
	assert_table_length NUM_GUIDE_METHODS

.RodNames:
	dw .OldText
	dw .GoodText
	dw .SuperText

.Unseen:      db "?????@"
.ChanceText:  db "Chance@"
.AnyTimeText: db "Any time@"
.MornText:    db "Morn@"
.DayText:     db "Day@"
.NiteText:    db "Nite@"
.OldText:     db "Old@"
.GoodText:    db "Good@"
.SuperText:   db "Super@"

Guide_Text:
; Draw string de in the VWF font in row b of the info box, from pixel c.
	ld hl, wGuideLine ; (where PlaceVWFStringFast's bank can read it)
	push bc
	call CopyName2
	pop bc
	ld hl, GUIDE_INFO_CANVAS
	ld a, b
	push bc
	ld bc, GUIDE_INFO_W tiles
	call AddNTimes
	pop bc
	ld de, wGuideLine
	ld a, BANK(wDexGridIcons)
	ldh [rSVBK], a
	newfarcall PlaceVWFStringFast
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ret

Guide_PercentText:
; [de] percent at hl as "85%@", or "--@" if 0
	ld a, [de]
	and a
	jr z, .none
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	ld [hl], "<%>"
	inc hl
	ld [hl], "@"
	ret

.none
	ld a, "-"
	ld [hli], a
	ld [hli], a
	ld [hl], "@"
	ret

Guide_ClearCanvas:
; Clear the info box's canvas, if it is not (the main loop does it in a frame
; with no cursor move, so a move need not)
	ld a, [wGuideCanvasClean]
	and a
	ret nz
	ld a, TRUE
	ld [wGuideCanvasClean], a
	ld a, BANK(wDexGridIcons)
	ldh [rSVBK], a
	ld hl, GUIDE_INFO_CANVAS
	ld bc, GUIDE_INFO_TILES tiles
	xor a
	call ByteFill
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ret

Guide_SendInfo:
; The info box's tiles to VRAM bank 1 by GDMA (at once with the LCD off)
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr z, .send
.wait
	ldh a, [rLY]
	cp GUIDE_SEND_EARLY_LAST_LINE + 1
	jr c, .send
	cp SCREEN_HEIGHT_PX
	jr nc, .send
	sub GUIDE_SEND_FIRST_LINE
	cp GUIDE_SEND_LAST_LINE - GUIDE_SEND_FIRST_LINE + 1
	jr nc, .wait
.send
	ld a, BANK(wDexGridIcons)
	ldh [rSVBK], a
	ld a, 1
	ldh [rVBK], a
	ld de, GUIDE_INFO_CANVAS
	ld hl, vTiles2 tile GUIDE_INFO_TILE
	lb bc, BANK(@), GUIDE_INFO_TILES
	call SafeHDMATransfer
	xor a
	ldh [rVBK], a
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ret

Guide_CaughtCount:
; a = how many of the current method's species are caught
	ld bc, 0 ; b = caught, c = cell
.loop
	call Guide_Count
	cp c
	ld a, b
	ret z
	ld a, c
	push bc
	call Guide_CellSpecies
	call Guide_IndexCaught
	pop bc
	jr z, .next
	inc b
.next
	inc c
	jr .loop

; The chances of wGuideSpecies. wGuideNow = its % now, wGuideTimes = when
; (MORN | DAY | NITE: evening is part day, part night, so not shown).

Guide_GrassChances:
; by morning, day and night; now (the evening: 60% day, 40% night, as
; GetTimeOfDayNotEve; a Safari Zone area's day list)
	call Guide_FindSafariArea
	jr c, .safari
	newfarcall GrassWildmonsForGuide
	ld de, wGuideBuffer
	ld bc, GRASS_WILDDATA_LENGTH
	ld a, BANK(JohtoGrassWildMons)
	call FarCopyBytes
	ld hl, wGuideBuffer + 2 + 3 + 1 ; the first slot's species
	ld de, wGuideChance
	assert MORN_F == 0 && DAY_F == 1 && NITE_F == 2
	ld c, 1 << MORN_F
.time
	push bc
	push de
	ld de, GrassMonProbTable
	ld b, NUM_GRASSMON
	call Guide_SlotChance
	pop de
	pop bc
	ld [de], a
	inc de
	and a
	jr z, .not_met
	ld a, [wGuideTimes]
	or c
	ld [wGuideTimes], a
.not_met
	sla c
	bit NITE_F + 1, c
	jr z, .time

	ld a, [wTimeOfDay]
	maskbits NUM_DAYTIMES
	cp EVE_F
	jr z, .evening
.now
	ld e, a
	ld d, 0
	ld hl, wGuideChance
	add hl, de
	ld a, [hl]
	ld [wGuideNow], a
	ret

.safari
	assert SAFARI_LIST_MORN == MORN_F && SAFARI_LIST_DAY == DAY_F && SAFARI_LIST_NITE == NITE_F
	ld de, wGuideChance
	ld c, 1 << MORN_F
	xor a ; SAFARI_LIST_MORN
.safari_time
	push af
	push bc
	push de
	call Guide_SafariChance
	pop de
	pop bc
	ld [de], a
	inc de
	and a
	jr z, .safari_not_met
	ld a, [wGuideTimes]
	or c
	ld [wGuideTimes], a
.safari_not_met
	sla c
	pop af
	inc a
	cp SAFARI_LIST_NITE + 1
	jr c, .safari_time
	ld a, [wTimeOfDay]
	maskbits NUM_DAYTIMES
	cp EVE_F
	jr nz, .now
	ld a, DAY_F ; as ChooseWildEncounter_Safari
	jr .now

.evening
	ld a, [wGuideChance + DAY_F]
	ld c, 60 * $100 / 100 + 1 ; 154
	call Guide_Multiply
	push hl
	ld a, [wGuideChance + NITE_F]
	ld c, $100 - (60 * $100 / 100 + 1) ; 102
	call Guide_Multiply
	pop de
	add hl, de
	ld de, $80 ; rounded
	add hl, de
	ld a, h
	ld [wGuideNow], a
	ret

Guide_SurfChances:
	call Guide_FindSafariArea
	jr nc, .not_safari
	ld a, SAFARI_LIST_SURF
	call Guide_SafariChance
	ld [wGuideNow], a
	jr Guide_AnyTime

.not_safari
	newfarcall WaterWildmonsForGuide
	ld de, wGuideBuffer
	ld bc, WATER_WILDDATA_LENGTH
	ld a, BANK(JohtoWaterWildMons)
	call FarCopyBytes
	ld hl, wGuideBuffer + 2 + 1 + 1 ; the first slot's species
	ld de, WaterMonProbTable
	ld b, NUM_WATERMON
	call Guide_SlotChance
	ld [wGuideNow], a
	; fallthrough

Guide_AnyTime:
	ld a, MORN | DAY | NITE
	ld [wGuideTimes], a
	ret

Guide_TreeChances:
	ld hl, TreeMonMaps
	newfarcall GetTreeMonSet
	newfarcall GetTreeMons
	jr Guide_SetChances

Guide_RockChances:
	ld hl, RockMonMaps
	newfarcall GetTreeMonSet
	newfarcall GetRockMons
	; fallthrough

Guide_SetChances:
; the TreeMons or RockSmashMons set at hl (chance in %, species, level; -1
; ends it)
	ld a, BANK(TreeMons)
	call GetFarByte
	cp -1
	jr z, Guide_AnyTime
	ld c, a
	inc hl
	push hl
	ld a, BANK(TreeMons)
	call GetFarWord
	call Guide_IsSpeciesHL
	pop hl
	jr nz, .next
	ld a, [wGuideNow]
	add c
	ld [wGuideNow], a
.next
	inc hl
	inc hl
	inc hl ; the level
	jr Guide_SetChances

Guide_FishChances:
; by rod, now, given a bite (Fish: a random byte picks the first slot whose
; chance is at least it); when it bites on any rod (TimeFishGroups: a day
; species, else a night one). A Safari Zone area's rod lists instead.
	call Guide_FindSafariArea
	jmp c, .safari
	call GetFishingGroup
	dec a
	ld hl, FishGroups + 1 ; past the chance of a bite
	ld bc, FISHGROUP_DATA_LENGTH
	call AddNTimes
	ld de, wGuideChance
.rod
	push hl
	push de
	ld a, BANK(FishGroups)
	call GetFarWord
	xor a
	ld [wGuideSum], a
	ld [wGuideSum + 1], a
	ld c, -1 ; the previous slot's chance
.slot
	; chance, species (0: TimeFishGroups), level (or TimeFishGroups index)
	ld a, BANK(FishGroups)
	call GetFarByte
	inc hl
	ld b, a ; the slot's chance
	push hl
	ld a, BANK(FishGroups)
	call GetFarWord
	ld a, h
	or l
	jr z, .by_time
	call Guide_IsSpeciesHL
	pop hl
	inc hl
	inc hl
	jr nz, .next
	ld a, MORN | DAY | NITE
	jr .met

.by_time
	pop hl
	inc hl
	inc hl
	call Guide_TimeFish
	jr nz, .next
	xor a ; (Guide_TimeFish added the times)
.met
	ld e, a
	ld a, [wGuideTimes]
	or e
	ld [wGuideTimes], a
	; met now: b - c (256 if 0: one slot of $ff)
	ld a, b
	sub c
	ld e, a
	ld a, [wGuideSum]
	add e
	ld [wGuideSum], a
	ld a, [wGuideSum + 1]
	adc 0
	ld [wGuideSum + 1], a
	ld a, e
	and a
	jr nz, .next
	ld a, [wGuideSum + 1]
	inc a
	ld [wGuideSum + 1], a
.next
	inc hl ; the level
	ld c, b
	ld a, b
	cp 100 percent
	jr c, .slot
	; % = (sum * 100 + 128) / 256
	ld a, [wGuideSum + 1]
	and a
	ld a, 100
	jr nz, .got_percent
	ld a, [wGuideSum]
	ld c, 100
	call Guide_Multiply
	ld de, $80
	add hl, de
	ld a, h
.got_percent
	pop de
	ld [de], a
	inc de
	pop hl
	inc hl
	inc hl
	ld a, e
	cp LOW(wGuideChance + 3)
	jmp nz, .rod
	ret

.safari
	assert SAFARI_LIST_GOOD_ROD == SAFARI_LIST_OLD_ROD + 1 && SAFARI_LIST_SUPER_ROD == SAFARI_LIST_OLD_ROD + 2
	ld de, wGuideChance
	ld a, SAFARI_LIST_OLD_ROD
.safari_rod
	push af
	push de
	call Guide_SafariChance
	pop de
	ld [de], a
	inc de
	and a
	jr z, .safari_next
	ld a, MORN | DAY | NITE
	ld [wGuideTimes], a
.safari_next
	pop af
	inc a
	cp SAFARI_LIST_SUPER_ROD + 1
	jr c, .safari_rod
	ret

Guide_TimeFish:
; Species 0 at hl - 2 of a fish slot: the TimeFishGroups entry its level byte
; (at hl) names. Adds to wGuideTimes when wGuideSpecies is either; z if it is
; the one biting now (night and evening: the night one). Preserves bc, hl.
	push bc
	push hl
	ld a, BANK(FishGroups)
	call GetFarByte
	ld hl, TimeFishGroups
	ld bc, 2 * 3 ; day species, level, night species, level
	call AddNTimes
	ld a, [wTimeOfDay]
	maskbits NUM_DAYTIMES
	cp NITE_F
	sbc a ; $ff by day, 0 at night
	ld c, a
	ld b, 1 ; nz: not biting now
	push hl
	ld a, BANK(TimeFishGroups)
	call GetFarWord
	call Guide_IsSpeciesHL
	jr nz, .not_day
	ld a, MORN | DAY
	call .Met
	ld a, c
	and a
	jr z, .not_day
	ld b, 0
.not_day
	pop hl
	inc hl
	inc hl
	inc hl
	ld a, BANK(TimeFishGroups)
	call GetFarWord
	call Guide_IsSpeciesHL
	jr nz, .done
	ld a, NITE
	call .Met
	ld a, c
	and a
	jr nz, .done
	ld b, 0
.done
	ld a, b
	and a
	pop hl
	pop bc
	ret

.Met:
	ld hl, wGuideTimes
	or [hl]
	ld [hl], a
	ret

Guide_SlotChance:
; a = the chance (%) of wGuideSpecies in the b wildmon slots (level, species)
; from hl (at the first one's species), by the mon_prob table at de (in
; percent, cumulative). hl = past them.
	assert BANK(GrassMonProbTable) == BANK(WaterMonProbTable)
	xor a
	ld [wGuideSum], a
	ld c, a ; the previous slot's cumulative chance
.slot
	push hl
	ld h, d
	ld l, e
	ld a, BANK(GrassMonProbTable)
	call GetFarByte
	pop hl
	inc de
	inc de
	push af
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call Guide_IsSpeciesHL
	pop hl
	jr nz, .next
	pop af
	push af
	sub c
	ld c, a
	ld a, [wGuideSum]
	add c
	ld [wGuideSum], a
.next
	pop af
	ld c, a
	inc hl
	inc hl
	inc hl
	dec b
	jr nz, .slot
	ld a, [wGuideSum]
	ret

Guide_IsSpeciesHL:
; z if species index hl is wGuideSpecies. Preserves bc, de, hl.
	ld a, [wGuideSpecies]
	cp l
	ret nz
	ld a, [wGuideSpecies + 1]
	cp h
	ret

Guide_Multiply:
; hl = a * c. Preserves b.
	ld e, a
	ld d, 0
	ld h, d
	ld l, d
	push bc
	ld b, 8
.loop
	srl c
	jr nc, .skip
	add hl, de
.skip
	sla e
	rl d
	dec b
	jr nz, .loop
	pop bc
	ret

; The minis

Guide_LoadMinis:
; The current method's minis: their tiles to VRAM bank 1 (cell n: tiles 4n to
; 4n + 3), their palettes to wDexGridLCDPals (for LCDDexGrid) and the top
; row's to OBJ palettes 0-4. A gray silhouette for a species never seen.
	xor a
	ld [wGuideCanvasClean], a ; (the minis are staged there)
	call Guide_Count
	and a
	jmp z, Guide_ApplyPals
	xor a
.tiles
	ld [wGuideCell], a
	call Guide_CellSpecies
	call Guide_IndexSeen
	push af
	; the mini (3-byte table entries: bank, pointer; the first is index 0's)
	ld h, d
	ld l, e
	ld de, MiniIconPointers + 3
	ld bc, 3
	call GetIndexedTableEntry
	ld a, BANK(MiniIconPointers)
	call GetFarByte
	ld b, a
	inc hl
	ld a, BANK(MiniIconPointers)
	call GetFarWord
	; to wDexGridIcons + cell * 4 tiles, reordered for 8x16 sprites
	push hl
	ld a, [wGuideCell]
	ld l, a
	ld h, 0
rept 6 ; 4 tiles
	add hl, hl
endr
	ld de, wDexGridIcons
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld a, BANK(wDexGridIcons)
	ldh [rSVBK], a
	ld c, 0
	call .Tile ; top left
	ld c, 2
	call .Tile ; bottom left
	ld c, 1
	call .Tile ; top right
	ld c, 3
	call .Tile ; bottom right
	pop af
	jr nz, .next
	; never seen: colours 1 and 2 to 2, the outline (3) stays
	ld hl, -4 tiles
	add hl, de
	ld c, 4 tiles / 2
.silhouette
	ld a, [hli]
	ld b, a
	ld a, [hld]
	ld d, a
	and b
	ld [hli], a
	ld a, d
	or b
	ld [hli], a
	dec c
	jr nz, .silhouette
.next
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ld a, [wGuideCell]
	inc a
	ld b, a
	call Guide_Count
	cp b
	ld a, b
	jr nz, .tiles

	; to VRAM bank 1 (a GDMA in HBlanks with the LCD on)
	add a
	add a
	ld c, a
	ld a, BANK(wDexGridIcons)
	ldh [rSVBK], a
	ld a, 1
	ldh [rVBK], a
	ld de, wDexGridIcons
	ld hl, vTiles0
	ld b, BANK(@)
	call Get2bpp
	xor a
	ldh [rVBK], a
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	; fallthrough

Guide_LoadMiniPals:
	; black outlines for all five columns (LCDDexGrid sets colours 1-2 only)
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, wOBPals1
	ld bc, GUIDE_COLS palettes
	xor a
	call ByteFill
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	xor a
.loop
	ld [wGuideCell], a
	call Guide_CellSpecies
	call Guide_IndexSeen
	jr z, .unseen
	ld h, d
	ld l, e
	ld e, GUIDE_SCRATCH_PAL
	newfarcall LoadDexMiniPalette
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	jr .colors

.unseen
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, wOBPals1 palette GUIDE_SCRATCH_PAL + PAL_COLOR_SIZE
	ld a, LOW(PALRGB_GUIDE_SILHOUETTE)
	ld [hli], a
	ld a, HIGH(PALRGB_GUIDE_SILHOUETTE)
	ld [hli], a
	ld a, LOW(PALRGB_GUIDE_SILHOUETTE)
	ld [hli], a
	ld [hl], HIGH(PALRGB_GUIDE_SILHOUETTE)

.colors
	; a black outline (else, for a silhouette, whatever the palette held)
	ld hl, wOBPals1 palette GUIDE_SCRATCH_PAL + 3 * PAL_COLOR_SIZE
	xor a
	ld [hli], a
	ld [hl], a
	; the top row: the whole palette, in its column's
	ld a, [wGuideCell]
	cp GUIDE_COLS
	jr nc, .lcd
	add a
	add a
	add a
	add LOW(wOBPals1)
	ld e, a
	adc HIGH(wOBPals1)
	sub e
	ld d, a
	ld hl, wOBPals1 palette GUIDE_SCRATCH_PAL
	ld bc, 1 palettes
	call CopyBytes
.lcd
	; colours 1-2 to wDexGridLCDPals + cell * 4
	ld hl, wOBPals1 palette GUIDE_SCRATCH_PAL + PAL_COLOR_SIZE
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, [wGuideCell]
	add a
	add a
	add LOW(wDexGridLCDPals)
	ld l, a
	adc HIGH(wDexGridLCDPals)
	sub l
	ld h, a
	ld a, BANK(wDexGridLCDPals)
	ldh [rSVBK], a
	ld [hl], b
	inc hl
	ld [hl], c
	inc hl
	ld [hl], d
	inc hl
	ld [hl], e
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ld a, [wGuideCell]
	inc a
	ld b, a
	call Guide_Count
	cp b
	ld a, b
	jr nz, .loop
	; fallthrough

Guide_ApplyPals:
; all palettes out at the next VBlank (the minis are hidden until then)
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 16 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

Guide_LoadMinis.Tile:
; copy tile c of the mini at b:hl to de, advancing de. Preserves bc, hl.
	push hl
	push bc
	swap c ; * 16
	ld a, c
	ld c, b
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, c
	ld bc, 1 tiles
	call FarCopyBytes
	pop bc
	pop hl
	ret

Guide_StartLCD:
; The minis' colours from the next frame on: DexGrid_VBlankHook sets the top
; row's, then LCDDexGrid the others'.
	ld hl, rIE
	res LCD_STAT, [hl]
	xor a
	ldh [hVBlankHookFunction], a
	ld a, BANK(wDexGridLCDLine)
	ldh [rSVBK], a
	ld a, DEXGRID_LCD_IDLE_LINE
	ld [wDexGridLCDLine], a
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ld a, LOW(FieldGuide_VBlankHook)
	ldh [hVBlankHookFunction + 1], a
	ld a, HIGH(FieldGuide_VBlankHook)
	ldh [hVBlankHookFunction + 2], a
	ld a, JP_INSTRUCTION
	ldh [hVBlankHookFunction], a
	ld a, LOW(LCDDexGrid)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDDexGrid)
	ldh [hFunctionTargetHi], a
	ld a, JP_INSTRUCTION
	ldh [hFunctionInstruction], a
	ld hl, rIE
	set LCD_STAT, [hl]
	ret
