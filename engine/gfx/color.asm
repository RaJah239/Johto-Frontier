LoadPokemonPalette:
	ld a, [wCurPartySpecies]
	; hl = palette
	call GetMonPalettePointer
	; load palette into de (set by caller)
	ld bc, PAL_COLOR_SIZE * 2
	ld a, BANK(wBGPals1)
	jmp FarCopyWRAM

LoadPokepicPalette:
; LoadPokemonPalette, but in the shiny colours when asked for
; (wPokepicShiny, used up here) or for a wild mon whose pokepic DVs
; (PrerollWildPokepic) are shiny.
	ld hl, wPokepicShiny
	ld a, [hl]
	ld [hl], 0
	and a
	jr nz, .shiny
	ld a, [wCurPartySpecies]
	ld hl, wPokepicWildSpecies
	newfarcall CompareSpeciesIndex
	jr nz, LoadPokemonPalette
	push de
	ld bc, wPokepicWildDVs
	call GetMonNormalOrShinyPalettePointer
	pop de
	jr .copy

.shiny
	ld a, [wCurPartySpecies]
	push de
	call _GetMonPalettePointer
	pop de
rept 4
	inc hl
endr
.copy
	ld bc, PAL_COLOR_SIZE * 2
	ld a, BANK(wBGPals1)
	jmp FarCopyWRAM

PokepicPartyMonShiny::
; (callasm) The next pokepic is in shiny colours if party mon wCurPartyMon
; is shiny: the Cianwood photographer's picture.
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1DVs
	call GetPartyLocation
	ld b, h
	ld c, l
	call CheckShininess
	ret nc
	ld a, TRUE
	ld [wPokepicShiny], a
	ret

CheckShininess:
; Check if the mon whose DVs are at bc is shiny: MON_SHINY_F of the Unown
; form byte just before the DVs (the DVs themselves don't matter).
; Return carry if shiny. Clobbers a, hl.
	ld h, b
	ld l, c
	dec hl
	ld a, [hl]
	add a ; carry = MON_SHINY_F
	ret
	assert MON_SHINY_F == 7

LoadMonBaseTypePal:
 	; destination address of Palette and Slot is passed in 'de'
 	; Type Index (already fixed/adjusted if a Special Type) is passed in 'c'
 	ld hl, TypeIconPals ; pointer to the Type Colors designated in gfx\types_cats_status_pals.asm
 	ld a, c ; c is the Type Index
 	add a
 	ld c, a
 	ld b, 0
 	add hl, bc
 	ld bc, 2
 	jmp FarCopyColorWRAM
 
LoadSingleWhitePal:
; Destination address of the colour is passed in 'de'
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	pop af
	ldh [rSVBK], a
	ret

InitPartyMenuPalettes:
	ld hl, PartyMenuPredefPals
	call CopyFourPalettes
	call InitPartyMenuOBPals
	call InitPartyMenuMonPals
	jmp WipeAttrmap

ApplyMonOrTrainerPals:
	call CheckCGB
	ret z
	ld a, e
	and a
	jr z, .get_trainer
	ld a, [wCurPartySpecies]
	call GetMonPalettePointer
	jr .load_palettes

.get_trainer
	ld a, [wTrainerClass]
	call GetTrainerPalettePointer

.load_palettes
	ld de, wBGPals1
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	call ApplyAttrmap
	jmp ApplyPals

ApplyHPBarPals:
	ld a, [wWhichHPBar]
	and a
	jr z, .Enemy
	cp $1
	jr z, .Player
	cp $2
	jr z, .PartyMenu
	ret

.Enemy:
	ld de, wBGPals2 palette PAL_BATTLE_BG_ENEMY_HP color 1
	jr .okay

.Player:
	ld de, wBGPals2 palette PAL_BATTLE_BG_PLAYER_HP color 1

.okay
	ld l, c
	ld h, $0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	ld bc, 4
	ld a, BANK(wBGPals2)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.PartyMenu:
	ld e, c
	inc e
	hlcoord 11, 1, wAttrmap
	ld bc, 2 * SCREEN_WIDTH
	ld a, [wCurPartyMon]
.loop
	and a
	jr z, .done
	add hl, bc
	dec a
	jr .loop

.done
	lb bc, 2, 8
	ld a, e
	jmp FillBoxCGB

LoadStatsScreenPals:
	call CheckCGB
	ret z
	ld hl, StatsScreenPals
	ld b, 0
	add hl, bc
	add hl, bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, [hli]
	ld [wBGPals1 palette 0], a
	ld [wBGPals1 palette 2], a
	ld a, [hl]
	ld [wBGPals1 palette 0 + 1], a
	ld [wBGPals1 palette 2 + 1], a
	pop af
	ldh [rSVBK], a
	call ApplyPals
	ld a, $1
	ret

LoadMailPalettes:
	ld l, e
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, .MailPals
	add hl, de
	call CheckCGB
	ret z
	ld de, wBGPals1
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call ApplyPals
	call WipeAttrmap
	jmp ApplyAttrmap

.MailPals:
INCLUDE "gfx/mail/mail.pal"

INCLUDE "engine/gfx/cgb_layouts.asm"

CopyFourPalettes:
	ld de, wBGPals1
	ld c, 4

CopyPalettes:
.loop
	push bc
	ld a, [hli]
	push hl
	call GetPredefPal
	call LoadHLPaletteIntoDE
	pop hl
	inc hl
	pop bc
	dec c
	jr nz, .loop
	ret

GetPredefPal:
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, PredefPals
	add hl, bc
	ret

LoadHLPaletteIntoDE:
	ld c, 1 palettes
LoadHLBytesIntoDE:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	pop af
	ldh [rSVBK], a
	ret

GetBattleTintIndex:
; a = the BattleTintColors entry in effect: white, the night tint, or one of
; the weather tints. Weather overrides the time of day, and nothing is tinted
; unless wBattleTint is set (it is clear outside battle, where wBattleWeather
; is not a weather).
	ld a, [wBattleTint]
	and a ; BATTLE_TINT_NONE
	ret z
	ld a, [wBattleWeather]
	and a ; WEATHER_NONE
	jr z, .time_of_day
	cp WEATHER_SNOW + 1
	jr nc, .time_of_day ; weather that has ended
	inc a ; BattleTintColors: white, night, then one per weather
	ret

.time_of_day
	ld a, [wBattleTint]
	dec a ; BATTLE_TINT_DAY = white, BATTLE_TINT_NIGHT = night
	ret

RefreshBattleTint::
; Reload the battle palettes if the weather changed their tint since they
; were last loaded.
	call GetBattleTintIndex
	ld hl, wBattleTintApplied
	cp [hl]
	ret z
	farjp FinishBattleAnim

WriteBattleColor0::
; Write color 0 of a battle palette to de, advancing de: white, or the tint
; of a night battle or of the weather in effect (GetBattleTintIndex).
	push hl
	call GetBattleTintIndex
	add a
	ld hl, BattleTintColors
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	inc de
	pop hl
	ret

BattleTintColors:
	dw PALRGB_WHITE
	dw PALRGB_NIGHT
	dw PALRGB_RAIN
	dw PALRGB_SUN
	dw PALRGB_SANDSTORM
	dw PALRGB_SNOW
	assert (@ - BattleTintColors) / 2 == WEATHER_SNOW + 2

LoadBattlePalette_Tint_Col1_Col2_Black:
; Like LoadPalette_White_Col1_Col2_Black, but color 0 is the battle's time of
; day / weather tint. Only for the battle screen's own palettes: menus and
; screens opened from battle (stats, moves, Pokedex...) stay white.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	call WriteBattleColor0
	jr LoadPalette_White_Col1_Col2_Black.colors

LoadPalette_White_Col1_Col2_Black:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de

.colors
	ld c, 2 * PAL_COLOR_SIZE
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop

	xor a
	ld [de], a
	inc de
	ld [de], a
	inc de

	pop af
	ldh [rSVBK], a
	ret

FillBoxCGB:
; (same code as FillBoxWithByte)
	jmp FillBoxWithByte

ResetBGPals:
	push af
	push bc
	push de
	push hl

	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

	ld hl, wBGPals1
	ld c, 1 palettes
.loop
	ld a, $ff
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	dec c
	jr nz, .loop

	pop af
	ldh [rSVBK], a

	pop hl
	pop de
	pop bc
	pop af
	ret

WipeAttrmap:
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	jmp ByteFill

ApplyPals:
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 16 palettes
	ld a, BANK(wGBCPalettes)
	jmp FarCopyWRAM

ApplyAttrmap:
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr z, .UpdateVBank1
	ldh a, [hBGMapMode]
	push af
	ld a, $2
	call WaitBGMapInMode
	pop af
	ldh [hBGMapMode], a
	ret

.UpdateVBank1:
	hlcoord 0, 0, wAttrmap
	debgcoord 0, 0
	ld b, SCREEN_HEIGHT
	ld a, $1
	ldh [rVBK], a
.row
	ld c, SCREEN_WIDTH
.col
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .col
	ld a, BG_MAP_WIDTH - SCREEN_WIDTH
	add e
	jr nc, .okay
	inc d
.okay
	ld e, a
	dec b
	jr nz, .row
	ld a, $0
	ldh [rVBK], a
	ret

; CGB layout for SCGB_PARTY_MENU_HP_BARS
CGB_ApplyPartyMenuHPPals:
	ld hl, wHPPals
	ld a, [wPartyHPBarIndex]
	ld e, a
	ld d, 0
	add hl, de
	ld e, l
	ld d, h
	ld a, [de]
	inc a
	ld e, a
	hlcoord 11, 2, wAttrmap
	ld bc, 2 * SCREEN_WIDTH
	ld a, [wPartyHPBarIndex]
.loop
	and a
	jr z, .done
	add hl, bc
	dec a
	jr .loop
.done
	lb bc, 2, 8
	ld a, e
	jmp FillBoxCGB

LoadPartyInfoHPPals::
; BG palettes 1-3 = HP green, yellow and red, for the battle info party bars.
; Palette 0 (the player's picture, tinted) is shown by the healthy mons'
; empty status icon cells: give it a white color 0 too.
	ld hl, .Pals
	ld de, wBGPals1
	ld c, 4
	jmp CopyPalettes

.Pals:
	dw PREDEFPAL_HP_GREEN, PREDEFPAL_HP_GREEN, PREDEFPAL_HP_YELLOW, PREDEFPAL_HP_RED

LoadDexGridMonPalette::
; Grid Pokedex: the normal palette of species a (white, 2 colours, black) at de.
	call _GetMonPalettePointer
	jmp LoadPalette_White_Col1_Col2_Black

InitPartyMenuOBPals:
	ld hl, PartyMenuOBPals
	ld de, wOBPals1
	ld bc, 8 palettes
	ld a, BANK(wOBPals1)
	jmp FarCopyWRAM

GetStorageMonPalInBCDE::
; Returns the normal or shiny (by DVs) colors of wBufferMon in bc and de.
	ld a, [wBufferMonAltSpecies]
	ld bc, wBufferMonDVs
	call GetMonNormalOrShinyPalettePointer
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1) ; wMonPalBuffer lives in this WRAM bank
	ldh [rSVBK], a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld e, a
	ld d, [hl]
	pop af
	ldh [rSVBK], a
	ret

InitPartyMenuMonPals::
; The minis use OBJ palette [party index] + 2: white, the mon's two colors, black.
	ld a, [wPartyCount]
	and a
	ret z
	ld a, [wCurPartyMon]
	push af
	xor a
	ld [wCurPartyMon], a
.loop
	ld a, MON_DVS
	call GetPartyParamLocation
	ld b, h
	ld c, l
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	inc e
	inc e
	ld a, [hl]
	call LoadMiniPalette
	ld a, [wCurPartyMon]
	inc a
	ld [wCurPartyMon], a
	ld hl, wPartyCount
	cp [hl]
	jr c, .loop
	pop af
	ld [wCurPartyMon], a
	ret

SetMiniPalette::
; a = species, bc = DV pointer, e = OBJ palette. Also applies it.
	call LoadMiniPalette
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	jmp ApplyPals

LoadMiniPalette::
; a = species, bc = DV pointer (for shininess), e = OBJ palette.
; Sets that palette in wOBPals1 to white, the mon's two colors, black.
	push de
	call GetMonNormalOrShinyPalettePointer
	pop de
LoadMiniPaletteFromPointer:
; hl = the mon's two colors, e = OBJ palette.
	push hl
	ld a, e
	add a
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, wOBPals1
	add hl, de
	ld e, l
	ld d, h
	pop hl
LoadMiniColors:
; hl = the mon's two colors, de = the palette in wBGPals1 or wOBPals1.
	push hl
	ld hl, .White
	ld bc, PAL_COLOR_SIZE
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	pop hl
	ld bc, 2 * PAL_COLOR_SIZE
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld hl, .Black
	ld bc, PAL_COLOR_SIZE
	ld a, BANK(wOBPals1)
	jmp FarCopyWRAM

.White: dw PALRGB_WHITE
.Black: dw 0

LoadMiniBGPalette::
; a = species, bc = DV pointer, e = BG palette. Like LoadMiniPalette, but sets
; that palette in wBGPals1, for a mini drawn as background tiles.
	push de
	call GetMonNormalOrShinyPalettePointer
	pop de
	ld a, e
	add a
	add a
	add a
	push hl
	ld e, a
	ld d, 0
	ld hl, wBGPals1
	add hl, de
	ld e, l
	ld d, h
	pop hl
	jr LoadMiniColors

SetDexMiniPalette::
; a = species, e = OBJ palette. Shiny if bit 0 of wPokedexShinyToggle is set.
; Also applies it.
	push de
	call GetMonPalettePointer
	pop de
	ld a, [wPokedexShinyToggle]
	bit 0, a
	jr z, ApplyDexMiniPalette
rept 4
	inc hl
endr
ApplyDexMiniPalette:
	call LoadMiniPaletteFromPointer
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	jmp ApplyPals

SetDexMiniPalette_NoShiny::
; a = species, e = OBJ palette. Also applies it.
	push de
	call GetMonPalettePointer
	pop de
	jr ApplyDexMiniPalette

LoadDexMiniPalette::
; hl = species index, e = OBJ palette. Sets it to white, the mon's normal
; colors, black, without applying it. Allocates no species ID.
	push de
	call GetMonPalettePointerByIndex
	pop de
	jr LoadMiniPaletteFromPointer

LoadDexTrackerPalette::
; a = species, c = BG palette: sets it in wBGPals1 and wBGPals2 to white, the
; mon's normal colors (its mini's), black, without applying it.
	push bc
	call GetMonPalettePointer ; ROM, or wBGPals1's WRAM bank
	pop bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	assert BANK(wMonPalOverrideEntries) == BANK(wBGPals1)
	ld a, c
	add a
	add a
	add a
	add LOW(wBGPals1)
	ld e, a
	adc HIGH(wBGPals1)
	sub e
	ld d, a
	call .Copy
	push hl
	ld hl, wBGPals2 - wBGPals1 - 1 palettes
	add hl, de
	ld d, h
	ld e, l
	pop hl
	call .Copy
	pop af
	ldh [rSVBK], a
	ret

.Copy:
; white, the two colors at hl, black to de (advanced). Preserves hl.
	push hl
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
	ld c, 2 * PAL_COLOR_SIZE
.color
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .color
	xor a
	ld [de], a
	inc de
	ld [de], a
	inc de
	pop hl
	ret

InitPokedexOBPals::
; Only OBJ palette 0: 1-5 hold the minis' colors (SetDexMiniPalette).
	ld hl, PartyMenuOBPals
	ld de, wOBPals1
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jmp FarCopyWRAM

SetMiniMaskPalette::
; e = OBJ palette. All white, for the masks behind the minis.
	ld a, e
	add a
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, wOBPals1
	add hl, de
	ld e, l
	ld d, h
	ld hl, .White
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	jmp ApplyPals

.White:
rept NUM_PAL_COLORS
	dw PALRGB_WHITE
endr

SetFirstOBJPalette::
; input: e must contain the offset of the selected palette from PartyMenuOBPals
	ld hl, PartyMenuOBPals
	ld d, 0
	add hl, de
	ld de, wOBPals1
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	jmp ApplyPals

SetSecondOBJPalette::
; input: e must contain the offset of the selected palette from PartyMenuOBPals
	ld hl, PartyMenuOBPals
	ld d, 0
	add hl, de
	ld de, wOBPals1 palette 1
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	jmp ApplyPals

GetBattlemonBackpicPalettePointer:
	push de
	farcall GetPartyMonDVs
	ld c, l
	ld b, h
	ld a, [wTempBattleMonSpecies]
	call GetPlayerOrMonPalettePointer
	pop de
	ret

GetEnemyFrontpicPalettePointer:
	push de
	farcall GetEnemyMonDVs
	ld c, l
	ld b, h
	ld a, [wTempEnemyMonSpecies]
	call GetFrontpicPalettePointer
	pop de
	ret

GetPlayerOrMonPalettePointer:
	and a
	jmp nz, GetMonNormalOrShinyPalettePointer
	ld a, [wPlayerSpriteSetupFlags]
	bit PLAYERSPRITESETUP_FEMALE_TO_MALE_F, a
	jr nz, .male
	ld a, [wPlayerGender]
	and a
	jr z, .male
	ld hl, KrisPalette
	ret

.male
	ld hl, PlayerPalette
	ret

GetFrontpicPalettePointer:
	and a
	jmp nz, GetMonNormalOrShinyPalettePointer
	ld a, [wTrainerClass]

GetTrainerPalettePointer:
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, TrainerPalettes
	add hl, bc
	ret

GetMonPalettePointer:
	jr _GetMonPalettePointer

BattleObjectPals:
INCLUDE "gfx/battle_anims/battle_anims.pal"

GetMonROMPalettePointer::
; a = species ID -> hl = its PokemonPalettes entry (normal, then shiny), found
; by the species' 16-bit index; preserves bc, de
; The table starts at entry 0, so it is indexed from its second entry.
	ld hl, PokemonPalettes
	and a
	ret z
	push de
	push bc
	ld de, PokemonPalettes + PAL_COLOR_SIZE * 2 * 2
	ld bc, PAL_COLOR_SIZE * 2 * 2
	call GetSpeciesTableEntry
	pop bc
	pop de
	ret

_GetMonPalettePointer::
	; Input: a = species. Output: hl = pointer to a 4-byte normal palette
	; followed immediately by a 4-byte shiny palette, plus a (species).
	; Preserves de. Clobbers bc, hl.
	ld c, a
	push de
	call GetMonROMPalettePointer
	push hl                  ; save the default ROM pointer
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMonPalOverrideEntries)
	ldh [rSVBK], a
	ld a, c
	call FindMonPalOverride
	jr c, .no_override
	inc hl ; skip the index and flags
	inc hl
	pop af
	ldh [rSVBK], a
	ld a, c
	pop bc                   ; discard the saved ROM pointer
	pop de
	ret
.no_override
	pop af
	ldh [rSVBK], a
	ld a, c
	pop hl
	pop de
	ret

FindMonPalOverride::
; in: a = species ID; WRAM bank BANK(wMonPalOverrideEntries) mapped
; out: nc and hl = its override entry, or carry if it has none (EGG never has)
; Compares 16-bit indexes; preserves bc. From other banks, call with newfarcall.
	push bc
	call GetPokemonIndexFromID
	pop bc
	ld d, h
	ld e, l
	; fallthrough

FindMonPalOverrideByIndex:
; As FindMonPalOverride, for 16-bit index de. Preserves bc, de.
	push bc
	ld a, [wMonPalOverrideCount]
	ld b, a
	inc b
	ld hl, wMonPalOverrideEntries
.loop
	dec b
	scf
	jr z, .done
	ld a, [hli]
	cp e
	jr nz, .next
	ld a, [hl]
	and MON_PAL_INDEX_HIGH_MASK
	rept MON_PAL_INDEX_HIGH_SHIFT
		rrca
	endr
	cp d
	jr z, .found
.next
	ld a, l
	add MON_PAL_OVERRIDE_SIZE - 1
	ld l, a
	adc h
	sub l
	ld h, a
	jr .loop

.found
	dec hl ; and a: carry is clear
.done
	pop bc
	ret

GetMonPalettePointerByIndex::
; hl = species index -> hl = its 4-byte normal palette, followed by the shiny
; one: its override, else its PokemonPalettes entry. Preserves de.
	push de
	ld d, h
	ld e, l
	push de
	ld de, PokemonPalettes + PAL_COLOR_SIZE * 2 * 2
	ld bc, PAL_COLOR_SIZE * 2 * 2
	call GetIndexedTableEntry
	pop de
	push hl ; the ROM entry
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMonPalOverrideEntries)
	ldh [rSVBK], a
	call FindMonPalOverrideByIndex
	jr c, .rom
	inc hl ; skip the index and flags
	inc hl
	pop af
	ldh [rSVBK], a
	pop bc ; drop the ROM entry
	pop de
	ret

.rom
	pop af
	ldh [rSVBK], a
	pop hl
	pop de
	ret

GetMonNormalOrShinyPalettePointer:
; a = species, bc = DVs -> hl = the normal or shiny colours, varied by the DVs,
; in the WRAM bank of wBGPals1. Preserves bc and de.
	farjp _GetMonNormalOrShinyPalettePointer

InitCGBPals::
	call CheckCGB
	ret z

	ld a, 1 << rBGPI_AUTO_INCREMENT
	ldh [rBGPI], a
	ld c, 4 * TILE_WIDTH
.bgpals_loop
	ld a, LOW(PALRGB_WHITE)
	ldh [rBGPD], a
	ld a, HIGH(PALRGB_WHITE)
	ldh [rBGPD], a
	dec c
	jr nz, .bgpals_loop
	ld a, 1 << rOBPI_AUTO_INCREMENT
	ldh [rOBPI], a
	ld c, 4 * TILE_WIDTH
.obpals_loop
	ld a, LOW(PALRGB_WHITE)
	ldh [rOBPD], a
	ld a, HIGH(PALRGB_WHITE)
	ldh [rOBPD], a
	dec c
	jr nz, .obpals_loop
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	call .LoadWhitePals
	ld hl, wBGPals2
	call .LoadWhitePals
	pop af
	ldh [rSVBK], a
	ret

.LoadWhitePals:
	ld c, 4 * 16
.loop
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	dec c
	jr nz, .loop
	ret

PartyMenuPredefPals:
	dw PREDEFPAL_PARTY_ICON, PREDEFPAL_HP_GREEN, PREDEFPAL_HP_YELLOW, PREDEFPAL_HP_RED

BattleGrayscalePredefPals:
	dw PREDEFPAL_BLACKOUT, PREDEFPAL_BLACKOUT, PREDEFPAL_BLACKOUT, PREDEFPAL_BLACKOUT

DiplomaPredefPals:
	dw PREDEFPAL_DIPLOMA, PREDEFPAL_ROUTES, PREDEFPAL_ROUTES, PREDEFPAL_ROUTES

UnownPuzzlePredefPals:
	dw PREDEFPAL_UNOWN_PUZZLE, PREDEFPAL_UNOWN_PUZZLE, PREDEFPAL_UNOWN_PUZZLE, PREDEFPAL_UNOWN_PUZZLE

TradeTubePredefPals:
	dw PREDEFPAL_TRADE_TUBE, PREDEFPAL_ROUTES, PREDEFPAL_ROUTES, PREDEFPAL_ROUTES

PredefPals:
	table_width PALETTE_SIZE, PredefPals
INCLUDE "gfx/sgb/predef.pal"
	assert_table_length NUM_PREDEF_PALS

HPBarPals:
INCLUDE "gfx/battle/hp_bar.pal"

ExpBarPalette:
INCLUDE "gfx/battle/exp_bar.pal"

BattleIconsPalette:
INCLUDE "gfx/battle/battle_icons.pal"

INCLUDE "data/pokemon/palettes.asm"

INCLUDE "data/trainers/palettes.asm"

LoadMapPals:
	; new map colors: the sunny shimmer's water copies are stale
	farcall SunShimmerResetWater
	farcall LoadSpecialMapPalette
	jr c, .got_pals

	; Which palette group is based on whether we're outside or inside
	ld a, [wEnvironment]
	maskbits NUM_ENVIRONMENTS + 1
	ld e, a
	ld d, 0
	ld hl, EnvironmentColorsPointers
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	; Futher refine by time of day
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	add a
	add a
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld e, l
	ld d, h
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	ld b, 8
.outer_loop
	ld a, [de] ; lookup index for TilesetBGPalette
	push de
	push hl
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, TilesetBGPalette
	add hl, de
	ld e, l
	ld d, h
	pop hl
	ld c, 1 palettes
.inner_loop
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .inner_loop
	pop de
	inc de
	dec b
	jr nz, .outer_loop
	pop af
	ldh [rSVBK], a

.got_pals
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, wOBPals1
	ld bc, 8 palettes
	ld a, $ff
	call ByteFill
	; Keep the displayed palettes intact until the whole set is ready.
	pop af
	ldh [rSVBK], a
	farcall ClearSavedObjPals

	ld a, [wEnvironment]
	cp TOWN
	jr z, .outside
	cp ROUTE
	jr nz, .finish
.outside
	ld a, [wMapGroup]
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, RoofPals
	add hl, de
	add hl, de
	add hl, de
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	ld de, 4
	jr z, .nite
	jr c, .morn_day
; eve
	add hl, de
.nite
	add hl, de
.morn_day
	ld de, wBGPals1 palette PAL_BG_ROOF color 1
	ld bc, 4
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
.finish
	farcall ApplyMapWeatherPalettes
	; Reload object palettes after the map tint, so each one is tinted once.
	farcall ReloadMapObjectPals

	; While dynamic updates are disabled (map setup, menu exit) the screen is
	; white and about to fade in. Applying here would show the tinted
	; placeholder OBJ palettes (gray sprite silhouettes in rain) for a frame.
	ld hl, wPalFlags
	bit DISABLE_DYN_PAL_F, [hl]
	jr nz, .skip_ob_apply
	farcall ApplyOBPals

.skip_ob_apply
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

LoadDexTypePals:
 	ldh a, [rSVBK]
 	push af
 	ld a, BANK(wBGPals1)
 	ldh [rSVBK], a
	; white (the dex entry screens have white panels)
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
 	pop af
 	ldh [rSVBK], a	
 
 	ld hl, TypeIconPals
 	ld a, b
 	add a
 	push bc
 	ld c, a
 	ld b, 0
 	add hl, bc
 	ld bc, 2
 	push de
 	call FarCopyColorWRAM
 	pop de
 
 	ld hl, TypeIconPals
 	pop bc
 	ld a, c
 	add a
 	ld c, a
 	ld b, 0
 	add hl, bc
 	inc de
 	inc de
 	ld bc, 2
 	push de
 	call FarCopyColorWRAM
 	pop de
 	inc de
 	inc de
 
 	ldh a, [rSVBK]
 	push af
 	ld a, BANK(wBGPals1)
 	ldh [rSVBK], a
	; white (the dex entry screens have white panels)
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
 	pop af
 	ldh [rSVBK], a
 	ret

INCLUDE "gfx/type_pals.asm"

INCLUDE "data/maps/environment_colors.asm"

PartyMenuBGPalette:
INCLUDE "gfx/stats/party_menu_bg.pal"

BillsPC_ThemePals:
	table_width PAL_COLOR_SIZE * 4, BillsPC_ThemePals
INCLUDE "gfx/pc/themes.pal"
	assert_table_length NUM_BILLS_PC_THEMES

BillsPC_CursorPalette:
	; middle colors are set dynamically
	RGB 31,31,31, 31,31,31, 00,00,00, 00,00,00
BillsPC_PackPalette:
	RGB 31,31,31, 31,31,31, 07,19,07, 00,00,00
BillsPC_WhitePalette:
	RGB 31,31,31, 31,31,31, 31,31,31, 31,31,31
BillsPC_ItemPalette:
	RGB 31,31,31, 31,19,10, 31,07,01, 00,00,00

TilesetBGPalette:
INCLUDE "gfx/tilesets/bg_tiles.pal"

RoofPals:
	table_width PAL_COLOR_SIZE * 3 * 2, RoofPals
INCLUDE "gfx/tilesets/roofs.pal"
	assert_table_length NUM_MAP_GROUPS + 1

DiplomaPalettes:
INCLUDE "gfx/diploma/diploma.pal"

PartyMenuOBPals:
INCLUDE "gfx/stats/party_menu_ob.pal"

MalePokegearPals:
INCLUDE "gfx/pokegear/pokegear.pal"

FemalePokegearPals:
INCLUDE "gfx/pokegear/pokegear_f.pal"

InitPokegearPPSPal:
; Load the PPS card's palette (the seventh Pokégear palette) into BG palette 6.
	ld hl, MalePokegearPals palette 6
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .got_pal
	ld hl, FemalePokegearPals palette 6
.got_pal
	ld de, wBGPals1 palette 6
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, wBGPals1 palette 6
	ld de, wBGPals2 palette 6
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

SlotMachinePals:
INCLUDE "gfx/slots/slots.pal"
