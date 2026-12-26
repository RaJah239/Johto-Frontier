LoadOverworldMonIcon:
	ld a, e
	ld [wCurIcon], a
	; fallthrough
_LoadOverworldMonIcon:
	ld de, IconPointers
	ld bc, 2
	call GetSpeciesIconEntry
	ld a, [hli]
	ld e, a
	ld d, [hl]
	jmp GetIconBank

SetMenuMonMiniColor:
; a = OBJ palette for the first mini (OAM sprites 0-3)
	push hl
	push de
	push bc
	push af
	ld hl, wShadowOAMSprite00Attributes
	jr _ApplyMenuMonIconColor

SetDexMonMiniColor_NoShiny:
; The mini of OAM sprite struct hObjectStructIndex uses OBJ palette
; hObjectStructIndex + 1, in the mon's normal colors.
	ldh a, [hObjectStructIndex]
	inc a
	ld e, a
	ld a, [wTempIconSpecies]
	newfarcall SetDexMiniPalette_NoShiny
	jr SetDexMonMiniOAMPalette

SetDexMonMiniColor_SpritePage:
; The same, in the colors of the shininess toggle.
	ldh a, [hObjectStructIndex]
	inc a
	ld e, a
	ld a, [wTempIconSpecies]
	newfarcall SetDexMiniPalette
	; fallthrough

SetDexMonMiniOAMPalette:
	push hl
	push de
	push bc
	push af
	ldh a, [hObjectStructIndex]
	swap a
	ld d, 0
	ld e, a
	ld hl, wShadowOAMSprite00Attributes
	add hl, de
	ldh a, [hObjectStructIndex]
	inc a
	jr _ApplyMenuMonIconColor

LoadPartyMenuMonIconColors:
	push hl
	push de
	push bc
	push af

	ld a, [wPartyCount]
	sub c
	ld [wCurPartyMon], a
	ld e, a
	ld d, 0

	ld a, [wCurPartyMon]
	swap a
	ld e, a
	ld hl, wShadowOAMSprite00Attributes
	add hl, de
	ld a, [wCurPartyMon]
	add 2 ; the minis use OBJ palette [wCurPartyMon] + 2 (InitPartyMenuMonPals)
	; fallthrough

_ApplyMenuMonIconColor:
	ld c, 4
	ld de, 4
.loop
	ld [hl], a
	add hl, de
	dec c
	jr nz, .loop
	jmp PopAFBCDEHL

GetMenuMonIconPalette:
	ld a, [wPidgeotCallFlight]
	and a
	jr z, .check_shininess
	; Pidgeot Call: Pidgeot is never shiny (and a clears the carry)
	jr GetMenuMonIconPalette_PredeterminedShininess

.check_shininess
	ld c, l
	ld b, h
	farcall CheckShininess
GetMenuMonIconPalette_PredeterminedShininess:
	push af
	ld a, [wCurPartySpecies]
	push de
	ld de, MonMenuIconPals
	ld bc, 1
	call GetSpeciesTableEntry ; by the species' 16-bit index
	pop de
	ld e, [hl]
	pop af
	ld a, e
	jr c, .shiny
	swap a
.shiny
	ld e, a
	and $f
	ret

LoadMenuMonIcon:
	push hl
	push de
	push bc
	call .LoadIcon
	jmp PopBCDEHL

.LoadIcon:
	ld d, 0
	ld hl, .Jumptable
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.Jumptable:
; entries correspond to MONICON_* constants
	dw PartyMenu_InitAnimatedMonIcon    ; MONICON_PARTYMENU
	dw NamingScreen_InitAnimatedMonIcon ; MONICON_NAMINGSCREEN
	dw MoveList_InitAnimatedMonIcon     ; MONICON_MOVES
	dw Trade_LoadMonIconGFX             ; MONICON_TRADE
	dw Pokedex_InitAnimatedMonIcon      ; MONICON_UNUSED

PartyMenu_InitAnimatedMonIcon:
	call InitPartyMenuIcon
	call SetPartyMonIconAnimSpeed
	ldh a, [hObjectStructIndex]
	inc a
	call PartyMonIconHoldsStill
	ret z
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_PARTY_MON_SELECTED ; still, but shifts right under the cursor
	ret

PartyMonIconHoldsStill:
; a = party slot (1-based). Return nz if that mon is fainted, asleep or
; paralyzed: its party menu icon doesn't animate.
	push bc
	push hl
	dec a
	push af
	ld hl, wPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	jr z, .still
	pop af
	ld hl, wPartyMon1Status
	call GetPartyLocation
	ld a, [hl]
	and SLP_MASK | 1 << PAR
	jr .done

.still
	pop af
	or 1
.done
	pop hl
	pop bc
	ret

InitPartyMenuIcon:
	call LoadPartyMenuMonIconColors
	ld a, [wCurIconTile]
	push af
	ldh a, [hObjectStructIndex]
	ld hl, wPartySpecies
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ld [wCurIcon], a
	ld a, MON_DVS
	call GetPartyParamLocation
	ld a, [wCurIconTile]
	call GetMiniGFXWithDVs
	ldh a, [hObjectStructIndex]
; y coord
	add a
	add a
	add a
	add a
	add $1c
	ld d, a
; x coord
	ld e, $10
; type is partymon icon
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call _InitSpriteAnimStruct
	pop af
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], a
	ret

FactoryInitMonIcons::
; The Battle Factory exchange screen: your six rentals' minis as still sprites
; beside rows 1-12 (one tile right of the cursor column), the six offers' as
; background tiles (FactoryLoadOfferMini).
	xor a
	ld [wCurIconTile], a
	ldh [hObjectStructIndex], a
	ld c, PARTY_LENGTH
.loop
	push bc
	call InitPartyMenuIcon
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL ; no bounce: wMenuCursorY is the Yes/No menu's
	ld hl, SPRITEANIMSTRUCT_XOFFSET
	add hl, bc
	ld [hl], TILE_WIDTH
	ld hl, SPRITEANIMSTRUCT_YCOORD
	add hl, bc
	ld a, [hl]
	add TILE_WIDTH / 2 ; level with its row, like the offers' tiles
	ld [hl], a
	ldh a, [hObjectStructIndex]
	call FactoryLoadOfferMini
	ldh a, [hObjectStructIndex]
	inc a
	ldh [hObjectStructIndex], a
	pop bc
	dec c
	jr nz, .loop
	ret

FactoryLoadOfferMini::
; a = offer slot: both frames of its mini to background tiles
; FACTORY_BG_MINI_TILE + 8a, its colors to BG palette a + 1 (not applied).
	ld e, a
	ld d, 0
	ld hl, wOTPartySpecies
	add hl, de
	ld a, [hl]
	ld [wCurIcon], a
	ld a, e
	ld hl, wOTPartyMon1DVs
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	push hl
	ld b, h
	ld c, l
	push de
	inc e
	ld a, [wCurIcon]
	newfarcall LoadMiniBGPalette
	pop de
	ld a, e
	add a
	add a
	add a
	add FACTORY_BG_MINI_TILE
	ld l, a
	ld h, (vTiles2 - vTiles0) / LEN_2BPP_TILE / $100
	call GetIconVRAMAddress
	pop de ; DVs
	push hl
	ld a, [wCurIcon]
	call IsUnown
	jr z, .unown
	ld de, MiniIconPointers
	call GetMiniSpeciesEntry
	jr .copy
.unown
	ld h, d
	ld l, e
	call GetUnownMini
.copy
	; frame 1, then frame 2: top left, top right, bottom left, bottom right
	pop hl
	jmp CopyIconGFX

FactoryReloadMonIcon::
; a = your rental slot: reload its sprite's mini and colors after it changed.
	ld [wCurPartyMon], a
	ld c, a
	add a
	add a
	add c
	add a ; 10 tiles per mini (InitPartyMenuIcon)
	push af
	ld a, MON_DVS
	call GetPartyParamLocation
	ld b, h
	ld c, l
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	ld [wCurIcon], a
	inc e
	inc e ; OBJ palette slot + 2 (InitPartyMenuMonPals)
	push bc
	newfarcall SetMiniPalette
	pop hl
	pop af
	jmp GetMiniGFXWithDVs

SetPartyMonIconAnimSpeed:
	push bc
	ldh a, [hObjectStructIndex]
	ld b, a
	call .getspeed
	ld a, b
	pop bc
	ld hl, SPRITEANIMSTRUCT_DURATIONOFFSET
	add hl, bc
	ld [hl], a
	rlca
	rlca
	ld hl, SPRITEANIMSTRUCT_VAR2
	add hl, bc
	ld [hl], a
	ret

.getspeed
	farcall PlacePartymonHPBar
	call GetHPPal
	ld e, d
	ld d, 0
	ld hl, .speeds
	add hl, de
	ld b, [hl]
	ret

.speeds
	db $00 ; HP_GREEN
	db $40 ; HP_YELLOW
	db $80 ; HP_RED

NamingScreen_InitAnimatedMonIcon:
	ld bc, wTempMonDVs
	ld a, [wTempIconSpecies]
	ld e, 4 ; OBJ palette 4
	newfarcall SetMiniPalette
	ld a, 4
	call SetMenuMonMiniColor
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	ld hl, wTempMonDVs
	xor a
	call GetMiniGFXWithDVs
	depixel 4, 4, 4, 0
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call _InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	ret

MoveList_InitAnimatedMonIcon:
	ld a, MON_DVS
	call GetPartyParamLocation
	ld b, h
	ld c, l
	ld a, [wTempIconSpecies]
	ld e, 1 ; OBJ palette 1
	newfarcall SetMiniPalette
	ld a, 1
	call SetMenuMonMiniColor
	ld a, MON_DVS
	call GetPartyParamLocation
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	xor a
	call GetMiniGFXWithDVs
	ld d, 3 * TILE_WIDTH + 2 ; depixel 3, 4, 2, 4
	ld e, 4 * TILE_WIDTH + 4
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call _InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	ret

Pokedex_InitAnimatedMonIcon:
 	ld a, [wCurPartySpecies]
 	push af
 	ld a, [wTempSpecies]
 	ld [wCurPartySpecies], a
 	call SetDexMonMiniColor_NoShiny
 	
 	ld a, [wTempIconSpecies]
 	ld [wCurIcon], a
 	call GetMemMiniGFX
 
 	ld a, [wStatsScreenFlags]
 	cp 11
 	jr nz, .evo_page
 	ld a, -1
 	ld [wStatsScreenFlags], a
	lb de, $88, $20
 	jr .setxdone

.evo_page
 	ld a, [wStatsScreenFlags]
 	inc a
 ; y coord
 	ld c, 32
 	call SimpleMultiply
 	add $28 ;$20
 	ld d, a
 ; x coord
 	ld e, $19 ; $20

.setxdone
 ; type is partymon icon
 	ld a, SPRITE_ANIM_OBJ_PARTY_MON
 	call _InitSpriteAnimStruct
 
 	ld a, [wCurIconTile]
 	sub 10
 	ld hl, SPRITEANIMSTRUCT_TILE_ID
 	add hl, bc
 	ld [hl], a
 
 	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
 	add hl, bc
 	ld [hl], SPRITE_ANIM_FUNC_NULL
 	
 	pop af
 	ld [wCurPartySpecies], a
 	ret

Trade_LoadMonIconGFX:
	; bc = wPlayerTrademonDVs or wOTTrademonDVs
	ld a, [wTempIconSpecies]
	ld [wCurPartySpecies], a
	ld [wCurIcon], a
	push bc
	ld e, 1 ; OBJ palette 1
	newfarcall SetMiniPalette
	ld e, 6 ; the mask's palette: all white
	farcall SetMiniMaskPalette
	pop hl
	ld a, $62
	ld [wCurIconTile], a
	call GetMiniGFXWithDVs
	ld a, $78 ; the mask: 8 tiles after the mini and its item tiles
	jmp GetMiniMask_a

FlyFunction_GetMonIcon:
; Load wTempIconSpecies's mini into VRAM at tile e and its mask 8 tiles on.
	push de
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	pop de
	ld a, e
	push af
	call GetMini_a
	pop af
	add 8
	call GetMiniMask_a
	; fallthrough

SetOWFlyMonColor:
; The flying mon's mini uses OBJ palette 0 in its colors (Pidgeot Call: never
; shiny), its mask OBJ palette 1, all white. FlyFunction_RestoreObjPals puts
; the objects' palettes back.
	ld a, [wPidgeotCallFlight]
	and a
	ld e, 0
	ld a, [wTempIconSpecies]
	jr z, .party_mon
	newfarcall SetDexMiniPalette_NoShiny
	jr .mask
.party_mon
	push af
	ld a, MON_DVS
	call GetPartyParamLocation
	ld c, l
	ld b, h
	pop af
	newfarcall SetMiniPalette
.mask
	ld e, 1
	farjp SetMiniMaskPalette

GetIconGFXWithDVs:
; a = destination tile, hl = DVs for the Pokémon in wCurIcon.
	ld e, a
	ld a, [wCurIcon]
	call IsUnown
	ld a, e
	jmp nz, GetIconGFX
	push af
	call GetUnownIcon
	pop af
	ld l, a
	ld h, 0
	call GetIconVRAMAddress
	call CopyIconGFX
	jmp LoadIconHeldItemGFX

GetMiniGFXWithDVs:
; a = destination tile, hl = DVs for the Pokémon in wCurIcon.
; Like GetIconGFXWithDVs, but loads its mini.
	ld e, a
	ld a, [wCurIcon]
	call IsUnown
	ld a, e
	jr nz, GetMiniGFX
	push af
	call GetUnownMini
	pop af
	ld l, a
	ld h, 0
	call GetIconVRAMAddress
	call CopyIconGFX
	jmp LoadIconHeldItemGFX

GetUnownMini:
; hl = Unown's DVs. Return the mini in b:de and the tile count in c.
; Sets wUnownLetter.
	predef GetUnownLetter
	ld a, [wUnownLetter]
	dec a
	ld de, MiniUnownPointers
	jr GetMiniEntry

GetMemMiniGFX:
	ld a, [wCurIconTile]
GetMiniGFX:
; Load the mini for wCurIcon into VRAM at tile a, then the held item tiles.
	call GetMini_a
	jr LoadIconHeldItemGFX

GetMini_a:
; Load the mini for wCurIcon into VRAM starting from tile a. Returns hl = its address.
	ld l, a
	ld h, 0
	call GetIconVRAMAddress
	push hl
	ld a, [wCurIcon]
	ld de, MiniIconPointers
	call GetMiniSpeciesEntry
	pop hl
	jmp CopyIconGFX

GetSpeciesIconEntry:
; a = species ID, de = a table with an entry per ID from 0 (0 and the
; reserved IDs such as EGG keep their own entries), bc = entry size.
; Returns hl = the species' entry, found by its 16-bit index. Clobbers de.
	ld h, d
	ld l, e
	and a
	ret z
	add hl, bc
	ld d, h
	ld e, l
	jmp GetSpeciesTableEntry

GetMiniSpeciesEntry:
; a = species ID, de = MiniIconPointers or MiniMaskPointers. As GetMiniEntry.
	ld bc, 3
	call GetSpeciesIconEntry
	jr GetMiniEntry.got_entry

GetMiniEntry:
; a = index, de = table of 3-byte (bank, pointer) entries.
; Returns b:de = the graphics and c = 8 tiles.
	ld l, a
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
	add hl, de
.got_entry
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld c, 8
	ret

GetMiniMask_a:
; Load the mask of wCurIcon's mini into VRAM starting from tile a.
; An Unown's letter must already be in wUnownLetter (see GetUnownMini).
	ld l, a
	ld h, 0
	call GetIconVRAMAddress
	push hl
	ld a, [wCurIcon]
	call IsUnown
	jr z, .unown
	ld de, MiniMaskPointers
	call GetMiniSpeciesEntry
	pop hl
	jr CopyIconGFX
.unown
	ld a, [wUnownLetter]
	dec a
	ld de, MiniUnownMaskPointers
	call GetMiniEntry
	pop hl
	jr CopyIconGFX

GetUnownIcon:
; hl = Unown's DVs. Return the graphics in b:de and the tile count in c.
	predef GetUnownLetter
	ld a, [wUnownLetter]
	dec a
	ld l, a
	ld h, 0
	add hl, hl
	ld de, UnownIconPointers
	add hl, de
	ld a, [hli]
	ld e, a
	ld d, [hl]
	lb bc, BANK("Unown Icons"), 8
	ret

GetIconGFX:
	call GetIcon_a
LoadIconHeldItemGFX:
	ld de, 8 tiles
	add hl, de
	ld de, HeldItemIcons
	lb bc, BANK(HeldItemIcons), 2
	call CopyMenuIconTiles
	ld a, [wCurIconTile]
	add 10
	ld [wCurIconTile], a
	ret

HeldItemIcons:
INCBIN "gfx/stats/mail.2bpp"
INCBIN "gfx/stats/item.2bpp"

GetIcon_de:
; Load icon graphics into VRAM starting from tile de.
	ld l, e
	ld h, d
	jr GetIcon

GetIcon_a:
; Load icon graphics into VRAM starting from tile a.
	ld l, a
	ld h, 0

GetIcon:
; Load icon graphics into VRAM starting from tile hl.
	call GetIconVRAMAddress
	push hl
	ld a, [wCurIcon]
	call _LoadOverworldMonIcon
	pop hl

CopyIconGFX:
	push hl
	call CopyMenuIconTiles
	pop hl
	ret

GetIconVRAMAddress:
; One tile is 16 bytes long.
rept 4
	add hl, hl
endr
	assert LOW(vTiles0) == 0
	ld a, h
	add HIGH(vTiles0)
	ld h, a
	ret

	assert LOW(wShadowOAM) == 0 ; LoadPagerMonIcon indexes the OAM within its page

LoadPagerMonIcon:
; PPS card rows: load wTempIconSpecies's mini into VRAM at tile e, and give
; the four OAM sprites from slot d (4, 8, 12, 16 for rows 0-3) OBJ palette
; 4-7 in its colors (never shiny).
	push de
	ld a, [wTempIconSpecies]
	ld [wCurIcon], a
	ld [wCurPartySpecies], a
	ld a, e
	call GetMini_a
	pop de
	ld a, d
	srl a
	srl a
	add 3 ; palette
	push de
	push af
	ld e, a
	ld a, [wTempIconSpecies]
	newfarcall SetDexMiniPalette_NoShiny
	pop af
	pop de
	ld e, a ; palette
	ld a, d
	add a
	add a
	add LOW(wShadowOAMSprite00Attributes)
	ld l, a
	ld h, HIGH(wShadowOAMSprite00Attributes)
	ld a, e
	ld c, 4
	ld de, 4
.loop
	ld [hl], a
	add hl, de
	dec c
	jr nz, .loop
	ret

GetIconBank:
; by the 16-bit index of wCurIcon; clobbers hl
	ld a, [wCurIcon]
	call GetPokemonIndexFromID
	ld a, l
	sub LOW(WHIMSICOTT)
	ld a, h
	sbc HIGH(WHIMSICOTT) ; first species in "Mon Icons 2"
	lb bc, BANK("Mon Icons 1"), 8
	ret c
	ld a, l
	sub LOW(CHARMELEON)
	ld a, h
	sbc HIGH(CHARMELEON) ; first species in "Mon Icons 3"
	ld b, BANK("Mon Icons 2")
	ret c
	ld a, l
	sub LOW(EXEGGCUTE)
	ld a, h
	sbc HIGH(EXEGGCUTE) ; first species in "Mon Icons 4" (EGG's $fffe too)
	ld b, BANK("Mon Icons 3")
	ret c
	ld b, BANK("Mon Icons 4")
	ret

CopyMenuIconTiles:
; Send the icon tiles straight away with H-Blank DMA instead of
; requesting them for the next VBlank: a party of 6 used to take
; 6+ frames to load its icons, now it takes a few scanlines.
	jmp Get2bppViaHDMA


GetStorageIcon_a:
; Load frame 1 icon graphics into VRAM starting from tile a
	ld l, a ; no-optimize hl|bc|de = a * 16 (rept)
	ld h, 0
rept 4
	add hl, hl
endr
	ld de, vTiles0
	add hl, de
	; fallthrough
GetStorageIcon:
; Loads frame 1 of the mini of wCurIcon to hl (4 tiles).
	push hl
	ld a, [wCurIcon]
	call IsUnown
	jr z, .unown
	ld de, MiniIconPointers
	call GetMiniSpeciesEntry
	jr .got_gfx

.unown
	; storage minis use the Unown form encoded in its DVs
	ld hl, wBufferMonDVs
	call GetUnownMini

.got_gfx
	ld c, 4 ; PC only needs one frame of the animation
	pop hl
	farjp BillsPC_SafeGet2bpp

GetStorageMask::
; Loads frame 1 of the mask of wCurIcon's mini to hl (4 tiles).
; An Unown's letter is the one GetStorageIcon found.
	push hl
	ld a, [wCurIcon]
	call IsUnown
	jr z, .unown
	ld de, MiniMaskPointers
	call GetMiniSpeciesEntry
	jr .got_gfx
.unown
	ld a, [wUnownLetter]
	dec a
	ld de, MiniUnownMaskPointers
	call GetMiniEntry
.got_gfx
	ld c, 4
	pop hl
	farjp BillsPC_SafeGet2bpp

LoadDexTrackerMini::
; Frame 1 of species a's mini (4 tiles) to VRAM at hl.
	push hl
	ld de, MiniIconPointers
	call GetMiniSpeciesEntry
	ld c, 4
	pop hl
	jmp Get2bppViaHDMA

FreezeMonIcons:
	ld hl, wSpriteAnimationStructs
	ld e, PARTY_LENGTH
	ld a, [wMenuCursorY]
	ld d, a
.loop
	ld a, [hl]
	and a
	jr z, .next
	cp d
	jr z, .loadwithtwo
	ld a, SPRITE_ANIM_FUNC_NULL
	jr .ok

.loadwithtwo
	ld a, SPRITE_ANIM_FUNC_PARTY_MON_SWITCH

.ok
	push hl
	ld c, l
	ld b, h
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], a
	pop hl

.next
	ld bc, $10
	add hl, bc
	dec e
	jr nz, .loop
	ret

UnfreezeMonIcons:
	ld hl, wSpriteAnimationStructs
	ld e, PARTY_LENGTH
.loop
	ld a, [hl]
	and a
	jr z, .next
	push hl
	call PartyMonIconHoldsStill
	ld a, SPRITE_ANIM_FUNC_PARTY_MON
	jr z, .set
	ld a, SPRITE_ANIM_FUNC_PARTY_MON_SELECTED
.set
	ld c, l
	ld b, h
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], a
	pop hl
.next
	ld bc, $10
	add hl, bc
	dec e
	jr nz, .loop
	ret

HoldSwitchmonIcon:
	ld hl, wSpriteAnimationStructs
	ld e, PARTY_LENGTH
	ld a, [wSwitchMon]
	ld d, a
.loop
	ld a, [hl]
	and a
	jr z, .next
	cp d
	jr z, .is_switchmon
	ld a, SPRITE_ANIM_FUNC_PARTY_MON_SELECTED
	jr .join_back

.is_switchmon
	ld a, SPRITE_ANIM_FUNC_PARTY_MON_SWITCH
.join_back
	push hl
	ld c, l
	ld b, h
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], a
	pop hl
.next
	ld bc, $10
	add hl, bc
	dec e
	jr nz, .loop
	ret

INCLUDE "data/pokemon/menu_icon_pals.asm"

INCLUDE "data/pokemon/icon_pointers.asm"

INCLUDE "data/pokemon/unown_icon_pointers.asm"

INCLUDE "data/pokemon/mini_icon_pointers.asm"
