GetEmote2bpp:
	ld a, $1
	ldh [rVBK], a
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

_UpdatePlayerSprite::
	call GetPlayerSprite
	ldh [hUsedSpriteIndex], a
	xor a
	ldh [hUsedSpriteTile], a
	ld a, [wSpriteFlags]
	res 5, a
	ld [wSpriteFlags], a
	jmp GetUsedSprite

RefreshSprites::
	push hl
	push de
	push bc
	call GetPlayerSprite
	xor a
	ldh [hUsedSpriteIndex], a
	call ReloadSpriteIndex
	newfarcall LoadPartyFollower
	call LoadMiscTiles
	pop bc
	pop de
	pop hl
	ret

ReloadSpriteIndex::
; Reloads sprites using hUsedSpriteIndex.
; Used to reload variable sprites
	ld hl, wObjectStructs
	ld de, OBJECT_LENGTH
	push bc
	ldh a, [hUsedSpriteIndex]
	ld b, a
	xor a
.loop
	ldh [hObjectStructIndex], a
	ld a, [hl]
	and a
	jr z, .done
	bit 7, b
	jr z, .continue
	cp b
	jr nz, .done
.continue
	push hl
	call GetSpriteVTile
	pop hl
	push hl
	inc hl
	inc hl
	ld [hl], a
	pop hl
.done
	add hl, de
	ldh a, [hObjectStructIndex]
	inc a
	cp NUM_OBJECT_STRUCTS
	jr nz, .loop
	pop bc
	ret

GetPlayerSprite:
; Get Chris or Kris's sprite.
	ld hl, ChrisStateSprites
	ld a, [wPlayerSpriteSetupFlags]
	bit PLAYERSPRITESETUP_FEMALE_TO_MALE_F, a
	jr nz, .go
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .go
	ld hl, KrisStateSprites

.go
	ld a, [wPlayerState]
	ld c, a
.loop
	ld a, [hli]
	cp c
	jr z, .good
	inc hl
	cp -1
	jr nz, .loop

; Any player state not in the array defaults to Chris's sprite.
	xor a ; ld a, PLAYER_NORMAL
	ld [wPlayerState], a
	ld a, SPRITE_CHRIS
	jr .finish

.good
	ld a, [hl]
	; Running (Polished Crystal): the normal on-foot sprite becomes the
	; running one while wPlayerRunning is set.
	ld c, a
	ld a, [wPlayerState]
	and a ; PLAYER_NORMAL?
	jr nz, .not_running
	ld a, [wPlayerRunning]
	and a
	jr z, .not_running
	ld a, c
	cp SPRITE_CHRIS
	ld c, SPRITE_CHRIS_RUN
	jr z, .not_running
	cp SPRITE_KRIS
	ld c, SPRITE_KRIS_RUN
	jr z, .not_running
	ld c, a
.not_running
	ld a, c

.finish
	ld [wUsedSprites + 0], a
	ld [wPlayerSprite], a
	ld [wPlayerObjectSprite], a
	ret

INCLUDE "data/sprites/player_sprites.asm"

LoadMiscTiles:
	ld c, EMOTE_SHADOW
	call LoadEmote
	call GetMapEnvironment
	call CheckOutdoorMap
	ld c, EMOTE_GRASS_RUSTLE
	jr z, .outdoor
	ld c, EMOTE_BOULDER_DUST
.outdoor
	call LoadEmote
	farjp LoadWeatherGraphics

SafeGetSprite:
	push hl
	call GetSprite
	pop hl
	ret

GetSprite::
	call GetMonSprite
	ret c

	ld hl, OverworldSprites + SPRITEDATA_ADDR
	dec a
	ld c, a
	ld b, 0
	ld a, NUM_SPRITEDATA_FIELDS
	call AddNTimes
	; load the address into de
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	; load the length into c
	ld a, [hli]
	swap a
	ld c, a
	; load the sprite bank into both b and h
	ld b, [hl]
	ld a, [hli]
	; load the sprite type into l
	ld l, [hl]
	ld h, a
	ret

GetMonSprite:
; Return carry if a monster sprite was loaded.

	cp SPRITE_POKEMON
	jr c, .Normal
	cp SPRITE_DAY_CARE_MON_1
	jr z, .BreedMon1
	cp SPRITE_DAY_CARE_MON_2
	jr z, .BreedMon2
	cp SPRITE_VARS
	jr nc, .Variable
	cp SPRITE_SPAWN_1
	jr c, .Icon
	; a wild spawn: GetUsedSprite loads it (LoadSpawnSprite)
	cp SPRITE_SPAWN_1 + NUM_SPAWN_SPRITE_SLOTS
	jr c, .LoadedMon
	jr .Icon

.Normal:
	and a
	ret

.Icon:
	sub SPRITE_POKEMON
	ld e, a
	ld d, 0
	ld hl, SpriteMons
	add hl, de
	add hl, de
	call GetSpeciesIDFromHL
	jr .Mon

.BreedMon1
	ld hl, wBreedMon1DVs
	ld a, [wBreedMon1Species]
	jr .BreedMon

.BreedMon2
	ld hl, wBreedMon2DVs
	ld a, [wBreedMon2Species]

.BreedMon:
	call IsUnown
	jr nz, .Mon
	ld [wCurIcon], a
	newfarcall GetUnownIcon
	jr .LoadedMon

.Mon:
	ld e, a
	and a
	jr z, .NoBreedmon

	farcall LoadOverworldMonIcon

.LoadedMon:
	lb hl, 0, WALKING_SPRITE
	scf
	ret

.Variable:
	sub SPRITE_VARS
	ld e, a
	ld d, 0
	ld hl, wVariableSprites
	add hl, de
	ld a, [hl]
	and a
	jr nz, GetMonSprite

.NoBreedmon:
	ld a, WALKING_SPRITE
	lb hl, 0, WALKING_SPRITE
	and a
	ret

_DoesSpriteHaveFacings::
; Checks to see whether we can apply a facing to a sprite.
; Returns carry unless the sprite is a Pokemon or a Still Sprite.
	cp SPRITE_POKEMON
	jr nc, .only_down

	push hl
	push bc
	ld hl, OverworldSprites + SPRITEDATA_TYPE
	dec a
	ld c, a
	ld b, 0
	ld a, NUM_SPRITEDATA_FIELDS
	call AddNTimes
	ld a, [hl]
	pop bc
	pop hl
	cp STILL_SPRITE
	jr nz, .only_down
	scf
	ret

.only_down
	and a
	ret

_GetSpritePalette::
	ld a, c
	cp SPRITE_DAY_CARE_MON_1
	jr z, .is_breedmon
	cp SPRITE_DAY_CARE_MON_2
	jr z, .is_breedmon
	sub SPRITE_SPAWN_1
	cp NUM_SPAWN_SPRITE_SLOTS
	jr nc, .not_spawn
	; a wild spawn: its own palette (CopySpritePal)
	add PAL_OW_SPAWN_1
	ld c, a
	ret

.not_spawn
	ld a, c
	call GetMonSprite
	jr c, .is_pokemon

	ld hl, OverworldSprites + SPRITEDATA_PALETTE
	dec a
	ld c, a
	ld b, 0
	ld a, NUM_SPRITEDATA_FIELDS
	call AddNTimes
	ld c, [hl]
	ret

.is_pokemon
	xor a
	ld c, a
	ret

.is_breedmon
	push de
	cp SPRITE_DAY_CARE_MON_1
	ld a, [wBreedMon1Species]
	jr z, .got_species
	ld a, [wBreedMon2Species]
.got_species
	push bc
	ld de, MonMenuIconPals
	ld bc, 1
	call GetSpeciesTableEntry ; by the species' 16-bit index
	pop bc
	ld a, BANK(MonMenuIconPals)
	call GetFarByte
	ld d, a
	ld a, c
	cp SPRITE_DAY_CARE_MON_1
	ld bc, wBreedMon1DVs
	jr z, .check_shiny
	ld bc, wBreedMon2DVs
.check_shiny
	farcall CheckShininess
	ld a, d
	pop de
	jr c, .shiny
	swap a
.shiny
	and $f
	push de
	ld de, MonMenuIconPalToNPCPalTable
	ld h, 0
	ld l, a
	add hl, de
	ld a, BANK(MonMenuIconPalToNPCPalTable)
	call GetFarByte
	pop de
	ld c, a
	ret

GetUsedSprite::
	ldh a, [hUsedSpriteIndex]
	sub SPRITE_SPAWN_1
	cp NUM_SPAWN_SPRITE_SLOTS
	jr nc, .not_spawn
	farjp LoadSpawnSprite

.not_spawn
	ldh a, [hUsedSpriteIndex]
	call SafeGetSprite
	ldh a, [hUsedSpriteTile]
	call .GetTileAddr
	push hl
	push de
	push bc
	call .CopyToVram
	pop bc
	ld l, c
	ld h, $0
rept 4
	add hl, hl
endr
	pop de
	add hl, de
	ld d, h
	ld e, l
	pop hl

	ld a, [wSpriteFlags]
	bit 5, a
	ret nz

	ldh a, [hUsedSpriteIndex]
	; Day Care sprites bounce using the two frames in the first copy.
	cp SPRITE_DAY_CARE_MON_1
	ret z
	cp SPRITE_DAY_CARE_MON_2
	ret z
	call _DoesSpriteHaveFacings
	ret c

	ld a, h
	add HIGH(vTiles1 - vTiles0)
	ld h, a
	call .CopyToVram

.done
	ret

.GetTileAddr:
; Return the address of tile (a) in (hl).
	and $7f
	ld l, a
	ld h, 0
rept 4
	add hl, hl
endr
	ld a, l
	add LOW(vTiles0)
	ld l, a
	ld a, h
	adc HIGH(vTiles0)
	ld h, a
	ret

.CopyToVram:
	ldh a, [rVBK]
	push af
	ld a, [wSpriteFlags]
	bit 5, a
	ld a, $1
	jr z, .bankswitch
	ld a, $0

.bankswitch
	ldh [rVBK], a
	call Get2bpp
	pop af
	ldh [rVBK], a
	;farcall CopySpritePal
	ret

LoadEmote::
; Get the address of the pointer to emote c.
	ld a, c
	ld bc, EMOTE_LENGTH
	ld hl, Emotes
	call AddNTimes
; Load the emote address into de
	ld e, [hl]
	inc hl
	ld d, [hl]
; load the length of the emote (in tiles) into c
	inc hl
	ld c, [hl]
	swap c
; load the emote pointer bank into b
	inc hl
	ld b, [hl]
; load the VRAM destination into hl
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
; if the emote has a length of 0, do not proceed (error handling)
	ld a, c
	and a
	ret z
	jmp GetEmote2bpp

INCLUDE "data/sprites/emotes.asm"

INCLUDE "data/sprites/sprite_mons.asm"

INCLUDE "data/sprites/sprites.asm"
