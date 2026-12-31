EvolutionAnimation:
	push hl
	push de
	push bc
	ld a, [wCurSpecies]
	push af
	ldh a, [rOBP0]
	push af
	ld a, [wBaseDexNo]
	push af

	call .EvolutionAnimation

	pop af
	ld [wBaseDexNo], a
	pop af
	ldh [rOBP0], a
	pop af
	ld [wCurSpecies], a
	pop bc
	pop de
	pop hl

	ld a, [wEvolutionCanceled]
	and a
	ret z

	scf
	ret

.EvolutionAnimation:
	ld a, %11100100
	ldh [rOBP0], a

	ld e, MUSIC_NONE
	call PlayMusic

	farcall ClearSpriteAnims

	ld de, .GFX
	ld hl, vTiles0
	lb bc, BANK(.GFX), 8
	call Request2bpp

	call LoadEvoSpotlight

	xor a
	ld [wLowHealthAlarm], a
	call WaitBGMap
	xor a
	ldh [hBGMapMode], a

	ld a, [wEvolutionOldSpecies]
	ld [wPlayerHPPal], a

	ld c, FALSE
	call .GetSGBLayout

	ld a, [wEvolutionOldSpecies]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a

	call GetBaseData
	hlcoord 7, 2
	call PrepMonFrontpic

	ld de, vTiles2
	ld hl, vTiles2 tile $31
	ld bc, 7 * 7
	call Request2bpp

	ld a, 7 * 7
	ld [wEvolutionPicOffset], a
	call .ReplaceFrontpic
	ld a, [wEvolutionNewSpecies]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a

	call GetBaseData
	ld a, $1
	ld [wBoxAlignment], a
	ld de, vTiles2
	farcall GetAnimatedFrontpic
	xor a
	ld [wBoxAlignment], a

	ld a, [wEvolutionOldSpecies]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a

	ld a, 1
	ldh [hBGMapMode], a

	call .check_statused
	jr c, .skip_cry
	ld a, [wEvolutionOldSpecies]
	call PlayMonCry
.skip_cry

	ld e, MUSIC_EVOLUTION
	call PlayMusic

	ld c, 80
	call DelayFrames

	ld c, TRUE
	call .GetSGBLayout

	call .AnimationSequence
	jr c, .cancel_evo

	ld a, -7 * 7
	ld [wEvolutionPicOffset], a
	call .ReplaceFrontpic

	xor a
	ld [wEvolutionCanceled], a

	ld a, [wEvolutionNewSpecies]
	ld [wPlayerHPPal], a

	ld c, FALSE
	call .GetSGBLayout

	call .PlayEvolvedSFX
	farcall ClearSpriteAnims
	call .check_statused
	ret c

	ld a, [wBoxAlignment]
	push af
	ld a, $1
	ld [wBoxAlignment], a
	ld a, [wCurPartySpecies]
	push af

	ld a, [wPlayerHPPal]
	ld [wCurPartySpecies], a
	hlcoord 7, 2
	lb de, $0, ANIM_MON_EVOLVE
	farcall AnimateFrontpic

	pop af
	ld [wCurPartySpecies], a
	pop af
	ld [wBoxAlignment], a
	ret

.cancel_evo
	ld a, TRUE
	ld [wEvolutionCanceled], a

	ld a, [wEvolutionOldSpecies]
	ld [wPlayerHPPal], a

	ld c, FALSE
	call .GetSGBLayout

	call .PlayEvolvedSFX
	farcall ClearSpriteAnims
	call .check_statused
	ret c

	ld a, [wPlayerHPPal]
	jmp PlayMonCry

.GetSGBLayout:
	ld b, SCGB_EVOLUTION
	jmp GetSGBLayout

.AnimationSequence:
	call ClearJoypad
	lb bc, 1, 2 * 7 ; flash b times, wait c frames in between
.loop
	push bc
	call .WaitFrames_CheckPressedB
	pop bc
	jr c, .exit_sequence
	push bc
	call .Flash
	pop bc
	inc b
	dec c
	dec c
	jr nz, .loop
	and a
	ret

.exit_sequence
	scf
	ret

.Flash:
	ld a, -7 * 7 ; new stage
	ld [wEvolutionPicOffset], a
	call .ReplaceFrontpic
	ld a, 7 * 7 ; previous stage
	ld [wEvolutionPicOffset], a
	call .ReplaceFrontpic
	dec b
	jr nz, .Flash
	ret

.ReplaceFrontpic:
	push bc
	xor a
	ldh [hBGMapMode], a
	hlcoord 7, 2
	lb bc, 7, 7
	ld de, SCREEN_WIDTH - 7
.loop1
	push bc
.loop2
	ld a, [wEvolutionPicOffset]
	add [hl]
	ld [hli], a
	dec c
	jr nz, .loop2
	pop bc
	add hl, de
	dec b
	jr nz, .loop1
	ld a, $1
	ldh [hBGMapMode], a
	call WaitBGMap
	pop bc
	ret

.WaitFrames_CheckPressedB:
	call DelayFrame
	push bc
	call JoyTextDelay
	ldh a, [hJoyDown]
	pop bc
	and B_BUTTON
	jr nz, .pressed_b
.loop3
	dec c
	jr nz, .WaitFrames_CheckPressedB
	and a
	ret

.pressed_b
	ld a, [wForceEvolution]
	and a
	jr nz, .loop3
	scf
	ret

.check_statused
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Species
	call GetPartyLocation
	ld b, h
	ld c, l
	jmp CheckFaintedFrzSlp

.PlayEvolvedSFX:
	ld a, [wEvolutionCanceled]
	and a
	ret nz
	ld de, SFX_EVOLVED
	call PlaySFX
	ld hl, wJumptableIndex
	ld a, [hl]
	push af
	ld [hl], $0
.loop4
	call .balls_of_light
	jr nc, .done
	call .AnimateBallsOfLight
	jr .loop4

.done
	ld c, 32
.loop5
	call .AnimateBallsOfLight
	dec c
	jr nz, .loop5
	pop af
	ld [wJumptableIndex], a
	ret

.balls_of_light
	ld hl, wJumptableIndex
	ld a, [hl]
	cp 32
	ret nc
	ld d, a
	inc [hl]
	and $1
	jr nz, .done_balls
	ld e, $0
	call .GenerateBallOfLight
	ld e, $10
	call .GenerateBallOfLight

.done_balls
	scf
	ret

.GenerateBallOfLight:
	push de
	depixel 9, 11
	ld a, SPRITE_ANIM_OBJ_EVOLUTION_BALL_OF_LIGHT
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_JUMPTABLE_INDEX
	add hl, bc
	ld a, [wJumptableIndex]
	and %1110
	add a
	pop de
	add e
	ld [hl], a
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], $0
	ld hl, SPRITEANIMSTRUCT_VAR1
	add hl, bc
	ld [hl], $10
	ret

.AnimateBallsOfLight:
	push bc
	farcall PlaySpriteAnimations
	; a = (([hVBlankCounter] + 4) / 2) % NUM_PALETTES
	ldh a, [hVBlankCounter]
	and %1110
	srl a
	inc a
	inc a
	and $7
	ld b, a
	ld hl, wShadowOAMSprite00Attributes
	ld c, NUM_SPRITE_OAM_STRUCTS
.loop6
	ld a, [hl]
	or b
	ld [hli], a ; attributes
rept SPRITEOAMSTRUCT_LENGTH - 1
	inc hl
endr
	dec c
	jr nz, .loop6
	pop bc
	jmp DelayFrame

.GFX:
INCBIN "gfx/evo/bubble.2bpp"

LoadEvoSpotlight::
; Load the spotlight's tiles to vTiles2 tile $62, then draw it.
	ld hl, EvoSpotlightGFX
	ld de, vTiles2 tile $62
	lb bc, BANK(EvoSpotlightGFX), 12
	call DecompressRequest2bpp
	; fallthrough

DrawEvoSpotlight::
; Draw a black backdrop on rows 0-11 of wTilemap, with a spotlight cone
; shining on the mon's 7x7 box at (7, 2). _CGB_Evolution sets its attributes.
	hlcoord 0, 0
	lb bc, 12, SCREEN_WIDTH
	ld a, "■"
	call FillBoxWithByte
	hlcoord 7, 0
	lb bc, 9, 7
	ld a, " "
	ldcoord_a 6, 6
	ldcoord_a 14, 6
	ldcoord_a 6, 7
	ldcoord_a 14, 7
	call FillBoxWithByte
	ld a, $62
	ldcoord_a 6, 2
	ldcoord_a 14, 2
	ldcoord_a 5, 6
	ldcoord_a 15, 6
	inc a ; $63
	ldcoord_a 6, 3
	ldcoord_a 14, 3
	ldcoord_a 5, 7
	ldcoord_a 15, 7
	inc a ; $64
	ldcoord_a 7, 0
	ldcoord_a 13, 0
	ldcoord_a 6, 4
	ldcoord_a 14, 4
	inc a ; $65
	ldcoord_a 7, 1
	ldcoord_a 13, 1
	ldcoord_a 6, 5
	ldcoord_a 14, 5
	inc a ; $66
	ldcoord_a 5, 8
	ldcoord_a 15, 8
	inc a ; $67
	ldcoord_a 6, 8
	ldcoord_a 14, 8
	inc a ; $68
	ldcoord_a 5, 9
	ldcoord_a 15, 9
	inc a ; $69
	ldcoord_a 6, 9
	ldcoord_a 14, 9
	inc a ; $6a
	ldcoord_a 7, 9
	ldcoord_a 13, 9
	inc a ; $6b
	ldcoord_a 8, 9
	ldcoord_a 12, 9
	inc a ; $6c
	ldcoord_a 9, 9
	ldcoord_a 11, 9
	inc a ; $6d
	ldcoord_a 10, 9
	ret
