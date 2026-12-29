; Battle Factory exchange screen: your six rentals (left, sprites) beside the
; six offers (right, background tiles). A marks a Pokemon and A on one across
; swaps them at once; at most BATTLE_FACTORY_MAX_EXCHANGES offers may join per
; round. Select reorders your side, Start shows a summary, B asks "Finished?".
; BattleFactory_LoadExchange loads both teams; Yes saves them.

BattleFactory_Menu::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPartyCount)
	ldh [rSVBK], a
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	xor a
	ld [wFactoryCursor], a
	ld [wFactoryMessage], a
	ld [wFactoryMiniFrame], a
	dec a
	ld [wFactoryPending], a
	ld [wFactoryMoveSlot], a
	call FactoryMenu_LoadScreen
.loop
	call DelayFrame
	; first, before the sprites move on (OAM shows this frame now) and while
	; the beam is above the offers' first row (a busy VBlank leaves little time)
	call FactoryMenu_AnimateOffers
	call GetJoypad
	farcall PlaySpriteAnimations
	call FactoryMenu_UpdateHintPage
	ldh a, [hJoyPressed]
	call FactoryMenu_HandleInput
	jr nc, .loop
	call ClearSprites
	pop af
	ld [wOptions], a
	pop af
	ldh [rSVBK], a
	ret

FactoryMenu_HandleInput:
; Carry only when Yes to "Finished?" saved the teams.
	bit B_BUTTON_F, a
	jmp nz, FactoryMenu_Exit
	bit START_F, a
	jmp nz, FactoryMenu_Summary
	bit SELECT_F, a
	jmp nz, FactoryMenu_Select
	bit A_BUTTON_F, a
	jr nz, FactoryMenu_AButton
	ld hl, wFactoryCursor
	ld c, [hl]
	bit D_UP_F, a
	jr nz, .up
	bit D_DOWN_F, a
	jr nz, .down
	bit D_LEFT_F, a
	jr nz, .left
	bit D_RIGHT_F, a
	jr nz, .right
	and a
	ret
.up
	ld a, c
	call FactoryMenu_RowAndSide
	and a
	jr nz, .previous
	ld a, PARTY_LENGTH
.previous
	dec a
	jr .row
.down
	ld a, c
	call FactoryMenu_RowAndSide
	inc a
	cp PARTY_LENGTH
	jr c, .row
	xor a
.row
	add b
	jr .move
.left
	ld a, c
	sub PARTY_LENGTH
	jr c, .stay
	jr .move
.right
	ld a, [wFactoryMoveSlot]
	inc a
	jr nz, .stay ; a lifted rental stays on your side
	ld a, c
	cp PARTY_LENGTH
	jr nc, .stay
	add PARTY_LENGTH
.move
	ld [wFactoryCursor], a
	xor a
	ld [wFactoryMessage], a
	call FactoryMenu_DrawCursor
	call FactoryMenu_DrawInfo
	call FactoryMenu_Apply
.stay
	and a
	ret

FactoryMenu_RowAndSide:
; a = slot. Return a = its row and b = its side's first slot (0 or PARTY_LENGTH).
	ld b, 0
	cp PARTY_LENGTH
	ret c
	sub PARTY_LENGTH
	ld b, PARTY_LENGTH
	ret

FactoryMenu_AButton:
	ld a, [wFactoryMoveSlot]
	inc a
	jmp nz, FactoryMenu_Select ; A also drops a lifted rental
	xor a
	ld [wFactoryMessage], a
	ld a, [wFactoryCursor]
	ld c, a
	ld a, [wFactoryPending]
	cp -1
	jr z, .mark
	cp c
	jr z, .unmark
	ld b, a
	cp PARTY_LENGTH
	sbc a
	ld d, a
	ld a, c
	cp PARTY_LENGTH
	sbc a
	cp d
	jr z, .mark ; another on the same side takes the mark
	ld a, b
	cp c
	jr c, .ordered
	ld b, c
	ld c, a
.ordered
	; b = your rental, c = the offer's slot
	ld a, c
	sub PARTY_LENGTH
	ld c, a
	call FactoryMenu_Exchange
	jr c, .refused
	ld a, -1
	ld [wFactoryPending], a
	ld de, SFX_SWITCH_POKEMON
	call PlaySFX
	jr FactoryMenu_Redraw

.refused
	ld [wFactoryMessage], a
	ld de, SFX_WRONG
	call PlaySFX
	jr FactoryMenu_Redraw

.unmark
	ld a, -1
	ld [wFactoryPending], a
	jr FactoryMenu_Redraw

.mark
	ld a, c
	ld [wFactoryPending], a
	; the cursor crosses to the same row on the other side
	cp PARTY_LENGTH
	jr c, .to_offers
	sub PARTY_LENGTH * 2
.to_offers
	add PARTY_LENGTH
	ld [wFactoryCursor], a
	; fallthrough

FactoryMenu_Redraw:
	call FactoryMenu_DrawRows
	call FactoryMenu_DrawCursor
	call FactoryMenu_DrawInfo
	; fallthrough

FactoryMenu_Apply:
	farcall ApplyPartyMenuTilemap
	call FactoryMenu_ShowTypeIcons
	and a
	ret

; The info row's scanlines; its type icons change wholly before or after them
DEF FACTORY_ICON_ROW_LY EQU 15 * TILE_WIDTH
DEF FACTORY_ICON_SEND_LINES EQU 6 ; 8 tiles at 3 per H-Blank, then the colors
DEF FACTORY_ICON_SCRATCH EQU 32 tiles ; in wScratchTilemap, past the text's drawing

FactoryMenu_ShowTypeIcons:
; Send the icons FactoryMenu_LoadTypeIcons drew and their colors so that one
; frame shows both: before the beam reaches their row, or after it passes.
; The tilemap copy (just done) lands in that frame too.
	ld hl, wFactoryIconsPending
	ld a, [hl]
	and a
	ret z
	ld [hl], 0
.wait
	ldh a, [rLY]
	cp FACTORY_ICON_ROW_LY - FACTORY_ICON_SEND_LINES
	jr c, .send
	cp FACTORY_ICON_ROW_LY + TILE_WIDTH
	jr c, .wait
.send
	ldh a, [rSVBK]
	push af
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles4 tile (FACTORY_TYPE_ICON_TILE - $80)
	ld de, wScratchTilemap + FACTORY_ICON_SCRATCH
	lb bc, BANK(@), FACTORY_TYPE_ICON_TILES
	call SafeHDMATransfer
	xor a
	ldh [rVBK], a
	; the colors: to wBGPals2, then the hardware in one H-Blank
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 palette 0 color 1
	ld de, wBGPals2 palette 0 color 1
	ld a, [hli]
	ld [de], a
	inc de
	ld b, a
	ld a, [hli]
	ld [de], a
	inc de
	ld c, a
	ld a, [hli]
	ld [de], a
	inc de
	ld e, [hl]
	ld d, a
	ld a, e
	ld [wBGPals2 palette 0 color 2 + 1], a
	di
	ldh a, [rLY]
	cp LY_VBLANK
	jr nc, .write
.wait_busy
	ldh a, [rSTAT]
	and rSTAT_MODE_2 ; until mode 2-3
	jr z, .wait_busy
.wait_free
	ldh a, [rSTAT]
	and rSTAT_MODE_2 ; until H-Blank
	jr nz, .wait_free
.write
	ld a, 1 << rBGPI_AUTO_INCREMENT | 1 * PAL_COLOR_SIZE ; palette 0 color 1
	ldh [rBGPI], a
	ld a, b
	ldh [rBGPD], a
	ld a, c
	ldh [rBGPD], a
	ld a, d
	ldh [rBGPD], a
	ld a, e
	ldh [rBGPD], a
	ei
	pop af
	ldh [rSVBK], a
	ret

; FactoryMenu_SwapRecord's two record indexes
DEF hFactorySwapA EQUS "hMathBuffer"
DEF hFactorySwapB EQUS "hMathBuffer + 1"

; the screen's variables share their union with the offers' header
	assert wFactoryVarsEnd <= wOTPartyCount

FactoryMenu_Exchange:
; Swap your rental b with offer c. On refusal return carry and a = FACTORYMSG_*.
	ld a, b
	call FactoryMenu_BitMask
	ld d, a
	ld a, c
	call FactoryMenu_BitMask
	ld e, a
	; your slot holds an offer afterwards unless your former rental returns
	ld a, [wFactoryGaveMask]
	and e
	ld a, [wFactoryNewMask]
	jr nz, .rental_returns
	or d
	jr .count
.rental_returns
	ld h, a
	ld a, d
	cpl
	and h
.count
	ld h, a
	call FactoryMenu_CountBits
	cp BATTLE_FACTORY_MAX_EXCHANGES + 1
	jr c, .room
	ld a, FACTORYMSG_NO_SWAPS_LEFT
	scf
	ret

.room
	push hl
	push de
	; the team keeps six different species
	ld hl, wOTPartySpecies
	ld e, c
	ld d, 0
	add hl, de
	ld d, [hl]
	ld hl, wPartySpecies
	ld e, 0
.species
	ld a, e
	cp b
	jr z, .next
	ld a, [hl]
	cp d
	jr z, .duplicate
.next
	inc hl
	inc e
	ld a, e
	cp PARTY_LENGTH
	jr c, .species
	pop de
	pop hl
	; the offer slot holds your rental afterwards unless an offer leaves
	ld a, [wFactoryNewMask]
	and d
	ld a, [wFactoryGaveMask]
	jr nz, .offer_leaves
	or e
	jr .gave
.offer_leaves
	ld l, a
	ld a, e
	cpl
	and l
.gave
	ld [wFactoryGaveMask], a
	ld a, h
	ld [wFactoryNewMask], a
	ld a, b
	ldh [hFactorySwapA], a
	ld a, c
	ldh [hFactorySwapB], a
	push bc
	ld de, wOTPartySpecies
	call FactoryMenu_SwapMons
	pop bc
	push bc
	ld a, c
	newfarcall FactoryLoadOfferMini
	pop bc
	push bc
	ld a, b
	newfarcall FactoryReloadMonIcon ; applies both palettes
	pop bc
	; their names and items go with them
	ld a, c
	add PARTY_LENGTH
	ld c, a
	jr FactoryMenu_SwapBlocks

.duplicate
	pop de
	pop hl
	ld a, FACTORYMSG_ALREADY_ON_TEAM
	scf
	ret

FactoryMenu_SwapBlocks:
; Slots b and c trade their blocks of name and item tiles, which follow their
; Pokemon. Returns nc.
	ld hl, wFactoryBlocks
	ld e, b
	ld d, 0
	add hl, de
	ld d, h
	ld e, l
	ld hl, wFactoryBlocks
	ld a, c
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [de]
	ld b, [hl]
	ld [hl], a
	ld a, b
	ld [de], a
	and a
	ret

FactoryMenu_Select:
	ld a, [wFactoryCursor]
	cp PARTY_LENGTH
	jr c, .yours
	ld de, SFX_WRONG ; only your side can be reordered
	call PlaySFX
	and a
	ret

.yours
	ld c, a
	ld a, -1
	ld [wFactoryPending], a
	xor a
	ld [wFactoryMessage], a
	ld a, [wFactoryMoveSlot]
	cp -1
	jr z, .lift
	cp c
	jr z, .drop
	ld b, a
	ldh [hFactorySwapA], a
	ld a, c
	ldh [hFactorySwapB], a
	push bc
	ld de, wPartySpecies
	call FactoryMenu_SwapMons
	pop bc
	; the "New" marks move with their Pokemon
	ld a, b
	call FactoryMenu_BitMask
	ld d, a
	ld a, c
	call FactoryMenu_BitMask
	or d
	ld d, a
	ld a, [wFactoryNewMask]
	and d
	jr z, .marks_done
	cp d
	jr z, .marks_done
	ld a, [wFactoryNewMask]
	xor d
	ld [wFactoryNewMask], a
.marks_done
	push bc
	ld a, b
	newfarcall FactoryReloadMonIcon
	pop bc
	push bc
	ld a, c
	newfarcall FactoryReloadMonIcon
	pop bc
	call FactoryMenu_SwapBlocks
	ld de, SFX_SWITCH_POKEMON
	call PlaySFX
.drop
	ld a, -1
	ld [wFactoryMoveSlot], a
	jmp FactoryMenu_Redraw

.lift
	ld a, c
	ld [wFactoryMoveSlot], a
	jmp FactoryMenu_Redraw

FactoryMenu_SwapMons:
; Swap your rental [hFactorySwapA] with Pokemon [hFactorySwapB] of the party
; whose species list is at de (wPartySpecies or wOTPartySpecies): species,
; struct, OT and nickname.
	ld hl, wPartySpecies
	ld bc, 1
	push de
	call FactoryMenu_SwapRecord
	pop de
	ld hl, wPartyMons - wPartySpecies
	add hl, de
	ld d, h
	ld e, l
	push de
	ld hl, wPartyMons
	ld bc, PARTYMON_STRUCT_LENGTH
	call FactoryMenu_SwapRecord
	pop de
	ld hl, wPartyMonOTs - wPartyMons
	add hl, de
	ld d, h
	ld e, l
	push de
	ld hl, wPartyMonOTs
	ld bc, NAME_LENGTH
	call FactoryMenu_SwapRecord
	pop de
	ld hl, wPartyMonNicknames - wPartyMonOTs
	add hl, de
	ld d, h
	ld e, l
	ld hl, wPartyMonNicknames
	ld bc, MON_NAME_LENGTH
	; fallthrough

FactoryMenu_SwapRecord:
; Swap record [hFactorySwapA] of array hl with record [hFactorySwapB] of array
; de; bc = record length (under 256).
	push bc
	push de
	ldh a, [hFactorySwapA]
	call AddNTimes
	pop de
	push hl
	ld h, d
	ld l, e
	ldh a, [hFactorySwapB]
	call AddNTimes
	ld d, h
	ld e, l
	pop hl
	pop bc
.loop
	ld a, [de]
	ld b, [hl]
	ld [hli], a
	ld a, b
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	ret

assert wOTPartyMons - wOTPartySpecies == wPartyMons - wPartySpecies
assert wOTPartyMonOTs - wOTPartySpecies == wPartyMonOTs - wPartySpecies
assert wOTPartyMonNicknames - wOTPartySpecies == wPartyMonNicknames - wPartySpecies

FactoryMenu_Exit:
	ld a, -1
	ld [wFactoryPending], a
	ld [wFactoryMoveSlot], a
	xor a
	ld [wFactoryMessage], a
	call FactoryMenu_DrawRows
	call FactoryMenu_DrawCursor
	call FactoryMenu_ClearInfo
	hlcoord 1, 15
	ld de, FactoryMenu_FinishedText
	call PlaceString
	call FactoryMenu_Apply
	lb bc, SCREEN_WIDTH - 6, 13 ; over the right of the info box
	call PlaceYesNoBox
	jr c, .no
	farcall BattleFactory_SaveExchange
	scf
	ret

.no
	call FactoryMenu_DrawInfo
	jmp FactoryMenu_Apply

FactoryMenu_Summary:
	ld a, [wFactoryCursor]
	call FactoryMenu_RowAndSide
	ld [wCurPartyMon], a
	ld a, b
	and a
	jr z, .mon_type ; PARTYMON
	ld a, OTPARTYMON
.mon_type
	ld [wMonType], a
	push bc
	call ClearSprites
	farcall ClearSpriteAnims
	farcall SummaryScreenInit
	pop bc
	ld a, [wCurPartyMon] ; the summary can page to another Pokemon
	add b
	ld [wFactoryCursor], a
	call FactoryMenu_LoadScreen
	and a
	ret

FactoryMenu_LoadScreen:
	call ClearBGPalettes
	call ClearSprites
	call LoadStandardFont
	farcall LoadPartyMenuGFX
	farcall LoadPartyMenuPalsOnly
	xor a
	ld [wMenuCursorY], a
	newfarcall FactoryInitMonIcons
	farcall PlaySpriteAnimations
	call FactoryMenu_LoadNames
	call FactoryMenu_LoadStart
	call FactoryMenu_LoadDivider
	call FactoryMenu_LoadTags
	call FactoryMenu_DrawScreen
	call SetDefaultBGPAndOBP
	jmp FactoryMenu_Apply

FactoryMenu_DrawScreen:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, " "
	call ByteFill
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	call ByteFill
	hlcoord 1, 0
	ld de, FactoryMenu_YoursText
	call PlaceString
	ld hl, sFactoryOfferKind
	newfarcall BattleFactory_ReadByte
	and a
	ld de, FactoryMenu_RentalsText
	jr z, .offers_title
	ld de, FactoryMenu_TheirsText
.offers_title
	hlcoord SCREEN_WIDTH / 2 + 1, 0
	call PlaceString
	; the offers' minis: 2x2 tiles of the sprites' frame in BG palette slot + 1
	call FactoryMenu_SpriteFrame
	ld [wFactoryMiniFrame], a
	add a
	add a
	add FACTORY_BG_MINI_TILE
	ld b, a ; tile
	ld c, 1 ; palette
	hlcoord SCREEN_WIDTH / 2 + 1, 1
	ld de, SCREEN_WIDTH - 2
	ld a, PARTY_LENGTH
.minis
	push af
	call .pair
	add hl, de
	call .pair
	add hl, de
	ld a, b
	add 4 ; past the other frame
	ld b, a
	inc c
	pop af
	dec a
	jr nz, .minis
	hlcoord 0, 13
	lb bc, 3, SCREEN_WIDTH - 2
	call Textbox
	call FactoryMenu_DrawRows
	call FactoryMenu_DrawCursor
	jmp FactoryMenu_DrawInfo

.pair
; Place tiles b and b + 1 from hl onward in palette c.
	call .tile
.tile
	ld [hl], b
	inc b
	push hl
	push de
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], c
	pop de
	pop hl
	inc hl
	ret

FactoryMenu_DrawRows:
	xor a
.loop
	push af
	call FactoryMenu_DrawRow
	pop af
	inc a
	cp PARTY_LENGTH * 2
	jr c, .loop
	ret

FactoryMenu_DrawRow:
; a = slot: its name (its block's tiles, which FactoryMenu_LoadNames drew)
; and the tag under it, in the tags' own tiles: blue on your side, red on
; the offers'.
	push af
	call FactoryMenu_GetBlock
	ld c, a
	add a
	add a
	add a
	sub c ; * FACTORY_NAME_TILES
	assert FACTORY_NAME_TILES == 7
	add FACTORY_NAME_TILE
	ld b, a
	pop af
	push af
	call FactoryMenu_SlotTile
	inc hl
	inc hl
	inc hl
	push hl
	ld c, FACTORY_NAME_TILES
	call FactoryMenu_PlaceBank1Tiles
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	push hl
	lb bc, 1, FACTORY_NAME_TILES
	call ClearBox
	pop hl
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld bc, FACTORY_NAME_TILES
	xor a
	call ByteFill
	pop hl
	pop af
	call FactoryMenu_GetTag
	ret z
	ld b, d
	ld c, e
.tile
	ld [hl], b
	inc b
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], VRAM_BANK_1 | PAL_BG_TEXT
	pop hl
	inc hl
	dec c
	jr nz, .tile
	ret

; The tags' letters, each in one color of the text palette (_CGB_PartyMenuPals):
; your side's in blue (color 2), the offers' in red (color 1).
DEF FACTORY_TAG_OUT  EQU FACTORY_TAG_TILE
DEF FACTORY_TAG_NEW  EQU FACTORY_TAG_TILE + 3
DEF FACTORY_TAG_IN   EQU FACTORY_TAG_TILE + 6
DEF FACTORY_TAG_GAVE EQU FACTORY_TAG_TILE + 8

FactoryMenu_LoadTags:
	ldh a, [rSVBK]
	ld d, a
	ld e, FACTORY_TAG_TILES
	push de ; d = rSVBK, e = tile count
	ld b, FACTORY_TAG_TILE
	push bc
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	ld hl, FactoryMenu_TagGlyphs
	ld de, wScratchTilemap
.glyph
	; the font's 1bpp glyph, after the tiles drawn so far
	ld a, [hli]
	push hl
	push de
	sub $80
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, Font
	add hl, bc
	ld de, wScratchTilemap + FACTORY_TAG_TILES tiles
	ld bc, LEN_1BPP_TILE
	ld a, BANK(Font)
	call FarCopyBytes
	pop de
	pop hl
	ld a, [hli] ; its color: 1 or 2
	push hl
	ld b, a
	ld hl, wScratchTilemap + FACTORY_TAG_TILES tiles
	ld c, LEN_1BPP_TILE
.row
	ld a, [hli]
	bit 0, b
	jr z, .color2
	ld [de], a ; color 1: the low bitplane alone
	inc de
	xor a
	ld [de], a
	jr .next_row

.color2
	inc de ; color 2: the high bitplane alone
	ld [de], a
	dec de
	xor a
	ld [de], a
	inc de
.next_row
	inc de
	dec c
	jr nz, .row
	pop hl
	ld a, [hl]
	cp "@"
	jr nz, .glyph
	pop af ; a = tile
	jmp FactoryMenu_DrawVWFTiles.send

FactoryMenu_TagGlyphs:
	db "O", 2, "u", 2, "t", 2 ; FACTORY_TAG_OUT
	db "N", 2, "e", 2, "w", 2 ; FACTORY_TAG_NEW
	db "I", 1, "n", 1         ; FACTORY_TAG_IN
	db "G", 1, "a", 1, "v", 1, "e", 1 ; FACTORY_TAG_GAVE
	db "@"
	assert @ - FactoryMenu_TagGlyphs == 2 * FACTORY_TAG_TILES + 1

FactoryMenu_GetBlock:
; a = slot. Return a = its block of name and item tiles. Preserves bc and de.
	ld hl, wFactoryBlocks
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ret

FactoryMenu_LoadNames:
; Every slot's name and held item, slot n in block n, drawn once: afterwards
; the blocks follow their Pokemon (FactoryMenu_SwapBlocks).
	xor a
.loop
	ld hl, wFactoryBlocks
	ld e, a
	ld d, 0
	add hl, de
	ld [hl], a
	push af
	call FactoryMenu_LoadName
	pop af
	push af
	call FactoryMenu_LoadItem
	pop af
	inc a
	cp 2 * PARTY_LENGTH
	jr c, .loop
	ret

FactoryMenu_GetItem:
; a = slot. Return a = its Pokemon's held item and z if none.
	ld hl, wPartyMon1Item
	cp PARTY_LENGTH
	jr c, .got_side
	sub PARTY_LENGTH
	ld hl, wOTPartyMon1Item
.got_side
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld a, [hl]
	and a
	ret

DEF FACTORY_ITEM_INDENT EQU 4 ; pixels clear of the type icons

FactoryMenu_LoadItem:
; a = slot: its held item's name, if any, to item block a.
	ld b, a
	push bc
	call FactoryMenu_GetItem
	pop bc
	ret z
	ld [wNamedObjectIndex], a
	push bc
	call GetItemName
	pop bc
	ld a, b
	add a
	add a
	add a ; * FACTORY_ITEM_TILES
	assert FACTORY_ITEM_TILES == 8
	add FACTORY_ITEM_TILE
	ld b, a
	ld c, FACTORY_ITEM_INDENT
	ld a, FACTORY_ITEM_TILES
	jr FactoryMenu_DrawVWFTiles

DEF FACTORY_NAME_DRAW_TILES EQU 11 ; room for the widest glyphs' overflow
DEF FACTORY_NAME_INDENT EQU 1 ; pixels clear of the icon

FactoryMenu_LoadDivider:
	ld hl, FactoryMenu_DividerGFX
	lb bc, FACTORY_DIVIDER_TILE, FACTORY_DIVIDER_TILES
	jr FactoryMenu_LoadTiles

FactoryMenu_LoadStart:
; The hint line's START button, beside the font's "<se><le><ct>".
	ld hl, FactoryMenu_StartButtonGFX
	lb bc, FACTORY_START_TILE, FACTORY_START_TILES
	; fallthrough

FactoryMenu_LoadTiles:
; Send c (under 16) tiles at hl in this bank to VRAM bank 1 from tile b.
	ldh a, [rSVBK]
	ld d, a
	ld e, c
	push de ; d = rSVBK, e = tile count
	push bc ; b = tile
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	ld de, wScratchTilemap
	ld a, c
	swap a ; tiles
	ld c, a
	ld b, 0
	call CopyBytes
	pop af ; a = tile
	jmp FactoryMenu_DrawVWFTiles.send

FactoryMenu_LoadTypeIcons:
; Draw the icons of wBaseType1 (in BG palette 0's color 1) and, unless it is
; the same, wBaseType2 (color 2; else a blank) for FactoryMenu_ShowTypeIcons,
; their colors in wBGPals1.
	ld a, [wBaseType1]
	ld h, a
	ld a, [wBaseType2]
	ld l, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	push hl
	ld hl, wScratchTilemap + FACTORY_ICON_SCRATCH + FACTORY_TYPE_ICON_TILES / 2 tiles
	ld bc, FACTORY_TYPE_ICON_TILES / 2 tiles
	xor a
	call ByteFill
	pop hl
	ld de, wScratchTilemap + FACTORY_ICON_SCRATCH
	push hl
	ld a, h
	ld b, 1
	newfarcall FactoryLoadTypeIcon
	pop hl
	ld a, l
	cp h
	jr z, .done
	ld b, 2
	newfarcall FactoryLoadTypeIcon
.done
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ld [wFactoryIconsPending], a
	ret

FactoryMenu_LoadName:
; a = slot: its whole name in the variable-width font, straight to its own
; tiles (the tilemap never changes).
	ld c, a
	add a
	add a
	add a
	sub c ; * FACTORY_NAME_TILES
	assert FACTORY_NAME_TILES == 7
	add FACTORY_NAME_TILE
	ld b, a
	ld a, c
	ld hl, wPartyMonNicknames
	cp PARTY_LENGTH
	jr c, .got_list
	sub PARTY_LENGTH
	ld hl, wOTPartyMonNicknames
.got_list
	call GetNickname ; preserves bc
	ld c, FACTORY_NAME_INDENT
	ld a, FACTORY_NAME_TILES
	; fallthrough

FactoryMenu_DrawVWFTiles:
; Draw wStringBuffer1 in the variable-width font from x = c into a tiles from
; tile b of vTiles5 (VRAM bank 1). Drawn in wScratchTilemap, which the GDMA
; reads while rSVBK stays on its bank.
	ld e, a
	ldh a, [rSVBK]
	ld d, a
	push de ; d = rSVBK, e = tile count
	push bc ; b = tile, c = x
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	ld hl, wScratchTilemap
	ld bc, FACTORY_NAME_DRAW_TILES tiles
	xor a
	call ByteFill
	; PlaceVWFString reads the name in the same bank
	ld hl, wStringBuffer1
	ld de, wScratchTilemap + FACTORY_NAME_DRAW_TILES tiles
	ld c, ITEM_NAME_LENGTH ; the longest name drawn
	assert ITEM_NAME_LENGTH >= MON_NAME_LENGTH
.copy
	ld a, BANK(wStringBuffer1)
	ldh [rSVBK], a
	ld b, [hl]
	inc hl
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	pop bc
	push bc
	ld hl, wScratchTilemap
	ld de, wScratchTilemap + FACTORY_NAME_DRAW_TILES tiles
	call PlaceVWFString ; from x = c
	pop af ; a = tile
.send
; a = first tile; the stack holds rSVBK and the tile count (as de).
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, vTiles5
	add hl, de
	bit 7, a ; tiles $80-$ff are in vTiles4
	jr z, .got_address
	ld de, vTiles4 - (vTiles5 + $80 tiles)
	add hl, de
.got_address
	pop bc ; b = rSVBK, c = tile count
	push bc
	ld de, wScratchTilemap
	ld a, 1
	ldh [rVBK], a
	ld b, BANK(@)
	call SafeHDMATransfer
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	ret

FactoryMenu_GetTag:
; a = slot. Return nz with d = its tag's first tile and e = its length, or z
	ld b, a
	ld a, [wFactoryPending]
	cp b
	jr nz, .not_marked
	lb de, FACTORY_TAG_OUT, 3
	ld a, b
	cp PARTY_LENGTH
	jr c, .found
	lb de, FACTORY_TAG_IN, 2
	jr .found

.not_marked
	ld a, b
	cp PARTY_LENGTH
	jr nc, .offer
	call FactoryMenu_BitMask
	ld c, a
	ld a, [wFactoryNewMask]
	and c
	ret z
	lb de, FACTORY_TAG_NEW, 3
	jr .found

.offer
	sub PARTY_LENGTH
	call FactoryMenu_BitMask
	ld c, a
	ld a, [wFactoryGaveMask]
	and c
	ret z
	lb de, FACTORY_TAG_GAVE, 4
.found
	or 1
	ret

FactoryMenu_SlotTile:
; a = slot. Return hl = its cursor tile. Preserves bc and de.
	push bc
	ld c, 0
	cp PARTY_LENGTH
	jr c, .yours
	sub PARTY_LENGTH
	ld c, SCREEN_WIDTH / 2
.yours
	ld b, 0
	hlcoord 0, 1
	add hl, bc
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	pop bc
	ret

FactoryMenu_DrawCursor:
	hlcoord 0, 1
	lb bc, 2 * PARTY_LENGTH, 1
	call ClearBox
	; the offers' cursor column: the divider, in VRAM bank 1
	hlcoord SCREEN_WIDTH / 2, 1
	ld a, FACTORY_DIVIDER_TILE
	call .column
	hlcoord SCREEN_WIDTH / 2, 1, wAttrmap
	ld a, VRAM_BANK_1
	call .column
	ld a, [wFactoryMoveSlot]
	cp -1
	jr z, .cursor
	call FactoryMenu_SlotTile ; only yours are lifted
	ld [hl], "▷"
.cursor
	ld a, [wFactoryCursor]
	lb de, "▶", FACTORY_DIVIDER_TILE + 1
.place
; a = slot: d on your side, e (with the divider) on the offers'.
	cp PARTY_LENGTH
	push af
	call FactoryMenu_SlotTile
	pop af
	ld [hl], d
	ret c
	ld [hl], e
	ret

.column
	ld de, SCREEN_WIDTH
	ld c, 2 * PARTY_LENGTH
.column_loop
	ld [hl], a
	add hl, de
	dec c
	jr nz, .column_loop
	ret

FactoryMenu_PlaceBank1Tiles:
; Place c tiles from tile b of VRAM bank 1 (palette 0) from hl onward.
	ld [hl], b
	inc b
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], VRAM_BANK_1
	pop hl
	inc hl
	dec c
	jr nz, FactoryMenu_PlaceBank1Tiles
	ret

FactoryMenu_ClearInfo:
	hlcoord 1, 15, wAttrmap ; the types and item are in VRAM bank 1
	call FactoryMenu_ClearRowAttrs
	call FactoryMenu_ClearHintAttrs
	hlcoord 1, 14
	lb bc, 3, SCREEN_WIDTH - 2
	jmp ClearBox

FactoryMenu_DrawInfo:
; The cursor's Pokemon: whole name and types; swaps left; the hint line.
	call FactoryMenu_ClearInfo
	ld a, [wFactoryCursor]
	ld hl, wPartyMonNicknames
	ld de, wPartySpecies
	cp PARTY_LENGTH
	jr c, .got_side
	sub PARTY_LENGTH
	ld hl, wOTPartyMonNicknames
	ld de, wOTPartySpecies
.got_side
	push af
	push de
	call GetNickname
	hlcoord 1, 14
	call PlaceString
	pop hl
	pop af
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ld [wCurSpecies], a
	call GetBaseData
	; the type icons, in fixed cells (FactoryMenu_ShowTypeIcons)
	call FactoryMenu_LoadTypeIcons
	lb bc, FACTORY_TYPE_ICON_TILE, FACTORY_TYPE_ICON_TILES
	hlcoord 1, 15
	call FactoryMenu_PlaceBank1Tiles
	; the held item, if any, where a second type's icon ends
	ld a, [wFactoryCursor]
	push af
	call FactoryMenu_GetItem
	pop bc
	jr z, .swaps
	ld a, b
	call FactoryMenu_GetBlock
	add a
	add a
	add a ; * FACTORY_ITEM_TILES
	add FACTORY_ITEM_TILE
	ld b, a
	ld c, FACTORY_ITEM_TILES
	hlcoord 1 + FACTORY_TYPE_ICON_TILES, 15
	call FactoryMenu_PlaceBank1Tiles
.swaps
	hlcoord 12, 14
	ld de, FactoryMenu_SwapsText
	call PlaceString
	ld a, [wFactoryNewMask]
	call FactoryMenu_CountBits
	cpl
	add BATTLE_FACTORY_MAX_EXCHANGES + 1 + "0"
	ldcoord_a 18, 14
	; fallthrough

FactoryMenu_DrawHint:
	ldh a, [hVBlankCounter]
	rlca
	and 1
	ld [wFactoryHintPage], a
	call FactoryMenu_ClearHintAttrs
	hlcoord 1, 16
	lb bc, 1, SCREEN_WIDTH - 2
	call ClearBox
	ld a, [wFactoryMessage]
	ld de, FactoryMenu_NoSwapsText
	dec a
	jr z, .place
	ld de, FactoryMenu_OnTeamText
	dec a
	jr z, .place
	ld de, FactoryMenu_DropHint
	ld a, [wFactoryMoveSlot]
	inc a
	jr nz, .place
	ld de, FactoryMenu_PickHint
	ld a, [wFactoryPending]
	inc a
	jr nz, .place
	ld de, FactoryMenu_MainHint
	ld a, [wFactoryHintPage]
	and a
	jr z, .place
	hlcoord 1, 16
	ld de, FactoryMenu_MoreHint
	call PlaceString
	; "START" in its own tiles (FactoryMenu_LoadStart), then ":Info"
	hlcoord 1 + FactoryMenu_MoreHint.End - FactoryMenu_MoreHint - 1, 16
	lb bc, FACTORY_START_TILE, VRAM_BANK_1
	ld a, FACTORY_START_TILES
.start
	ld [hl], b
	inc b
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], c
	pop hl
	inc hl
	dec a
	jr nz, .start
	ld de, FactoryMenu_InfoHint
	jmp PlaceString

.place
	hlcoord 1, 16
	jmp PlaceString

FactoryMenu_ClearHintAttrs:
; Only the hint line's "START" is in VRAM bank 1.
	hlcoord 1, 16, wAttrmap
FactoryMenu_ClearRowAttrs:
	ld bc, SCREEN_WIDTH - 2
	xor a
	jmp ByteFill

FactoryMenu_SpriteFrame:
; Return a = the frame your rentals' sprites show (0 or 1). They start
; together (FactoryInitMonIcons) at one speed, so the first one speaks for all.
	ld a, [wSpriteAnimationStructs + SPRITEANIMSTRUCT_FRAME]
	and 1
	ret

FactoryMenu_AnimateOffers:
; The offers' minis show the frame your rentals' sprites show. Their 24 tile
; IDs go straight to the shown BG map, two per H-Blank: no whole-map copy, so
; input never waits on it.
	call FactoryMenu_SpriteFrame
	ld hl, wFactoryMiniFrame
	cp [hl]
	ret z
	ld [hl], a
	add a
	add a
	assert 1 << FACTORY_MINI_FRAME_F == 4
	ld b, a
	xor a
	ldh [rVBK], a
	ldh a, [hBGMapAddress]
	add BG_MAP_WIDTH + SCREEN_WIDTH / 2 + 1
	ld e, a
	ldh a, [hBGMapAddress + 1]
	adc 0
	ld d, a
	hlcoord SCREEN_WIDTH / 2 + 1, 1
	ld c, 2 * PARTY_LENGTH ; tile rows
.row
	ld a, [hl]
	res FACTORY_MINI_FRAME_F, a
	or b
	ld [hli], a
	ld a, [hl]
	res FACTORY_MINI_FRAME_F, a
	or b
	ld [hld], a
	di
.wait_busy
	ldh a, [rSTAT]
	and rSTAT_MODE_2 ; until mode 2-3
	jr z, .wait_busy
.wait_free
	ldh a, [rSTAT]
	and rSTAT_MODE_2 ; until H-Blank
	jr nz, .wait_free
.write
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ei
	push bc
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
	pop bc
	ld a, e
	add BG_MAP_WIDTH - 1
	ld e, a
	adc d
	sub e
	ld d, a
	dec c
	jr nz, .row
	ret

FactoryMenu_UpdateHintPage:
; The plain hint line alternates its two pages every 128 frames.
	ldh a, [hVBlankCounter]
	rlca
	and 1
	ld hl, wFactoryHintPage
	cp [hl]
	ret z
	ld [hl], a
	ld a, [wFactoryMessage]
	and a
	ret nz
	ld a, [wFactoryPending]
	ld hl, wFactoryMoveSlot
	and [hl]
	inc a
	ret nz
	call FactoryMenu_DrawHint
	jmp FactoryMenu_Apply

FactoryMenu_BitMask:
; Return a = 1 << a (a < 8). Preserves bc, de and hl.
	push bc
	inc a
	ld b, a
	ld a, $80
.loop
	rlca
	dec b
	jr nz, .loop
	pop bc
	ret

FactoryMenu_CountBits::
; Return a = the number of bits set in a. Preserves bc, de and hl.
	push bc
	ld b, a
	xor a
.loop
	srl b
	adc 0
	inc b
	dec b
	jr nz, .loop
	pop bc
	ret

FactoryMenu_YoursText:    db "Yours@"
FactoryMenu_RentalsText:  db "Rentals@"
FactoryMenu_TheirsText:   db "Theirs@"
FactoryMenu_SwapsText:    db "Swaps:@"
FactoryMenu_FinishedText: db "Finished?@"
FactoryMenu_MainHint:     db "A:Swap  B:Exit@"
FactoryMenu_MoreHint:     db "<se><le><ct>:Order @" ; then the START button and ":Info"
.End:
FactoryMenu_InfoHint:     db ":Info@"
.End:
	assert FactoryMenu_MoreHint.End - FactoryMenu_MoreHint - 1 + FACTORY_START_TILES \
		+ FactoryMenu_InfoHint.End - FactoryMenu_InfoHint - 1 <= SCREEN_WIDTH - 2

FactoryMenu_StartButtonGFX:
; "START" in the font's "<se><le><ct>" style: 3x5 letters on a rounded button.
	; ..####################..
	; .#...#...#...#..##...##.
	; ##.####.##.#.#.#.##.####
	; ##...##.##...#..###.####
	; ####.##.##.#.#.#.##.####
	; ##...##.##.#.#.#.##.####
	; .######################.
	; ..####################..
	dw `00333333
	dw `03000300
	dw `33033330
	dw `33000330
	dw `33330330
	dw `33000330
	dw `03333333
	dw `00333333

	dw `33333333
	dw `03000300
	dw `33030303
	dw `33000300
	dw `33030303
	dw `33030303
	dw `33333333
	dw `33333333

	dw `33333300
	dw `33000330
	dw `03303333
	dw `33303333
	dw `03303333
	dw `03303333
	dw `33333330
	dw `33333300
	assert @ - FactoryMenu_StartButtonGFX == FACTORY_START_TILES tiles

FactoryMenu_DividerGFX:
; A line down the left edge; the cursor one pixel right of the font's.
	rept 8
	dw `30000000
	endr

	dw `30330000
	dw `30333000
	dw `30333300
	dw `30333330
	dw `30333300
	dw `30333000
	dw `30330000
	dw `30000000
	assert @ - FactoryMenu_DividerGFX == FACTORY_DIVIDER_TILES tiles
FactoryMenu_PickHint:     db "Swap with?  B:Exit@"
FactoryMenu_DropHint:     db "<se><le><ct>:Drop  B:Exit@"
FactoryMenu_NoSwapsText:  db "No swaps left!@"
FactoryMenu_OnTeamText:   db "Already on team!@"
