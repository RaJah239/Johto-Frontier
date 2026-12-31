CopyBGGreenToOBPal7:
; Some overworld effects (Fly leaves, Cut leaves, Cut trees, Headbutt trees)
; have hard-coded OB palette 7 in their OAM data.
	ld a, PAL_OW_COPY_BG_GREEN
	ld c, a
	; fallthrough
CopySpritePalToOBPal7:
	ld a, c
	ld [wNeededPalIndex], a
	ld [wLoadedObjPal7], a
	ld de, wOBPals1 palette 7
	; fallthrough
CopySpritePal::
	push af
	push bc
	push hl
	push de
	; The follower starts from the time-of-day white (or the darkness
	; palette), then takes its species colours. While its ball is shown,
	; the slot has the overworld Poke Ball colours instead.
	ld a, [wNeededPalIndex]
	cp PAL_OW_FOLLOWER
	jr nz, .check_spawn
	ld a, [wFollowerBallTimer]
	and a
	ld a, PAL_OW_POKE_BALL
	jr nz, .got_index
	ld a, PAL_OW_FOLLOWER_WHITE
.got_index
	call GetSpritePalSource
	pop de
	push de
	push af
	ld bc, 1 palettes
	call FarCopyColorWRAM
	pop af
	; HL must point at the destination palette for ApplyWeatherTint; this is
	; the saved DE value popped back into HL.
	pop hl
	jr c, .weather_tint
	ld a, [wNeededPalIndex]
	cp PAL_OW_FOLLOWER
	jr nz, .not_follower
	ld a, [wFollowerBallTimer]
	and a
	jr nz, .weather_tint
	push hl
	call LoadFollowerSpeciesColors
	pop hl
	jr .weather_tint

.not_follower
	sub PAL_OW_SPAWN_1
	cp NUM_SPAWN_SPRITE_SLOTS
	jr nc, .not_spawn
	push hl
	call LoadSpawnSpeciesColors
	pop hl
	jr .weather_tint

.not_spawn
	ld a, [wNeededPalIndex]
	; Dynamic object palettes can be reloaded after the map's weather tint.
	; BG-copy palettes already contain that tint.
	cp FIRST_COPY_BG_PAL
	jr nc, .skip_weather_tint
.weather_tint
	ld c, 1
	farcall ApplyWeatherTint

.skip_weather_tint
	ld hl, wPalFlags
	bit NO_DYN_PAL_APPLY_F, [hl]
	jr nz, .skip_apply
	call ApplyOBPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
.skip_apply
	pop hl ; (de was taken off for ApplyWeatherTint)
	pop bc
	pop af
	ret

.check_spawn
; A wild spawn starts from the follower's white too (or the darkness palette).
	sub PAL_OW_SPAWN_1
	cp NUM_SPAWN_SPRITE_SLOTS
	ld a, [wNeededPalIndex]
	jr nc, .got_index
	ld a, PAL_OW_FOLLOWER_WHITE
	jr .got_index

; A wild spawn's sprite (LoadSpawnSprite) is drawn with its species' light
; and dark colours as colours 1 and 2, and black as colour 3. a = its sprite
; slot (SPRITE_SPAWN_1 + a), hl = the palette.
LoadSpawnSpeciesColors:
	push hl
	farcall GetSpawnSlotSpecies ; hl = 16-bit index, bit 15 for a shiny
	pop de ; destination
	ld a, h
	or l
	ret z ; no spawn uses the slot
	ld a, h
	push af
	res 7, h ; SPAWN_SHINY_F
	push de
	farcall GetMonPalettePointerByIndex ; preserves de
	pop de
	pop af
	bit 7, a
	jr z, .got_colors
rept 2 * PAL_COLOR_SIZE
	inc hl
endr
.got_colors
	inc de ; colour 1
	inc de
	call GetSpritePalDaytime
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1) ; also the bank of a palette override
	ldh [rSVBK], a
	push de
	ld b, 2 * PAL_COLOR_SIZE
.copy
	ld a, BANK(PokemonPalettes)
	call GetFarByte
	inc hl
	ld [de], a
	inc de
	dec b
	jr nz, .copy
	xor a ; black
	ld [de], a
	inc de
	ld [de], a
	pop hl
	ld a, c
	cp NITE_F
	call z, LoadFollowerSpeciesColors.Nite
	pop af
	ldh [rSVBK], a
	ret

; a = OW palette index; return its source palette in hl.
; Carry if it is a darkness palette.
GetSpritePalSource:
	ld c, a
	sub FIRST_COPY_BG_PAL
	jr c, .not_copy_bg
	ld hl, wBGPals1
	jr .add

.not_copy_bg
	; check darkness
	push bc
	call GetMapTimeOfDay
	pop bc
	or ~IN_DARKNESS
	inc a
	jr nz, .not_darkness
	ld a, [wStatusFlags]
	bit STATUSFLAGS_FLASH_F, a ; Flash
	jr nz, .not_darkness
	ld a, [wPalFlags]
	bit USE_DAYTIME_PAL_F, a
	jr nz, .not_darkness
	ld a, c
	cp NUM_OW_TIME_OF_DAY_PALS
	jr nc, .not_darkness
	ld hl, DarknessOBPalette
	call .add
	scf
	ret

.not_darkness
	ld a, c
	sub NUM_OW_TIME_OF_DAY_PALS
	jr c, .time_of_day_pal
	ld hl, SingleObjectPals
	jr .add

.time_of_day_pal
	push bc
	call GetSpritePalDaytime
	ld hl, MapObjectPals
	ld bc, NUM_OW_TIME_OF_DAY_PALS palettes
	rst AddNTimes
	pop bc
	ld a, c
.add
	ld bc, 1 palettes
	rst AddNTimes
	and a
	ret

GetSpritePalDaytime:
	ld a, [wPalFlags]
	bit USE_DAYTIME_PAL_F, a
	ld a, DAY_F
	ret nz
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ret

; Add the species' two colours, as for the party minis, after the white in
; the follower palette at hl. Its black is drawn with the player's palette.
LoadFollowerSpeciesColors:
	call GetSpritePalDaytime
	push af
	ld de, 2 * PAL_COLOR_SIZE
	add hl, de
	push hl ; destination
	; The party is in WRAM bank 1, but the palette allocator is in another.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPartyMon1)
	ldh [rSVBK], a
	farcall FindPartyFollower ; a = species, de = party struct
	jr z, .no_follower
	ld hl, MON_DVS
	add hl, de
	ld b, h
	ld c, l
	farcall GetMonNormalOrShinyPalettePointer
	; The colours are in the palette bank (wMonPalBuffer).
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	pop bc ; WRAM bank
	pop de ; destination
	push bc
	push de
	ld b, 2 * PAL_COLOR_SIZE
.copy_colors
	ld a, BANK(PokemonPalettes)
	call GetFarByte
	inc hl
	ld [de], a
	inc de
	dec b
	jr nz, .copy_colors
	pop hl
	pop bc ; WRAM bank
	pop af ; daytime
	push bc
	cp NITE_F
	call z, .Nite
	pop af
	ldh [rSVBK], a
	ret

.no_follower
	pop af ; WRAM bank
	ldh [rSVBK], a
	pop hl ; destination
	pop af ; daytime
	ret

.Nite:
; Darken the species' colours like the NPC palettes:
; red * 9/16, green * 7/16, blue * 7/8.
	ld b, 2
.nite_loop
	push bc
	ld a, [hli]
	ld e, a ; gggrrrrr
	ld a, [hld]
	ld d, a ; 0bbbbbgg
	; green
	and %11
	ld c, a
	ld a, e
	and %11100000
	or c
	rlca
	rlca
	rlca
	ld c, a
	add a
	add a
	add a
	sub c
	swap a
	and %1111
	ld b, a
	; red
	ld a, e
	and %11111
	ld c, a
	add a
	add a
	add a
	add c
	rra
	rrca
	rrca
	rrca
	and %11111
	ld e, a
	; blue
	ld a, d
	rrca
	rrca
	and %11111
	ld c, a
	add a
	add a
	add a
	sub c
	rrca
	and %01111100
	ld d, a
	; pack
	ld a, b
	swap a
	add a
	and %11100000
	or e
	ld [hli], a
	ld a, b
	rrca
	rrca
	rrca
	and %11
	or d
	ld [hli], a
	pop bc
	dec b
	jr nz, .nite_loop
	ret

ApplyOBPals:
	ld hl, wOBPals1
	ld de, wOBPals2
	ld bc, 8 palettes
	ld a, BANK(wGBCPalettes)
	jmp FarCopyColorWRAM

MapObjectPals:
	table_width 1 palettes, MapObjectPals
INCLUDE "gfx/overworld/npc_sprites.pal"
	assert_table_length NUM_OW_TIME_OF_DAY_PALS * NUM_DAYTIMES ; morn, day, nite, eve

SingleObjectPals:
	table_width 1 palettes, SingleObjectPals
INCLUDE "gfx/overworld/npc_single_object.pal"
	assert_table_length NUM_OW_INDIVIDUAL_PALS

DarknessOBPalette:
	table_width 1 palettes, DarknessOBPalette
INCLUDE "gfx/overworld/npc_sprites_darkness.pal"
	assert_table_length NUM_OW_TIME_OF_DAY_PALS + NUM_OW_INDIVIDUAL_PALS
