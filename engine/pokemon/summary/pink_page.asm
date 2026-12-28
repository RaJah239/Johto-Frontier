SummaryScreen_PinkPage:
; Info: dex number, nickname, species, types, caught ball, OT and ID on the
; right; exp at the bottom.
	ld a, SUMMARY_TILE_OAM_EXP_TITLE
	call SummaryScreen_UpdateTabTitle

	; Pokérus: infected, or cured (immune)
	ld a, [wTempMonPokerusStatus]
	ld b, a
	and $f ; days left
	ld e, SUMMARY_TILE_POKERUS
	jr nz, .place_pokerus
	ld a, b
	and $f0 ; strain
	jr z, .pokerus_done
	ld e, SUMMARY_TILE_POKERUS_CURED
.place_pokerus
	hlbgcoord 0, 5, wSummaryScreenWindowBuffer
	ld [hl], e
	hlbgcoord 16 + 0, 5, wSummaryScreenWindowBuffer
	ld [hl], SUMMARY_PAL_SHINY_POKERUS
.pokerus_done

	ld bc, wTempMonDVs
	farcall CheckShininess
	jr nc, .shiny_done
	hlbgcoord 10, 0, wSummaryScreenWindowBuffer
	ld [hl], SUMMARY_TILE_SHINY
	hlbgcoord 16 + 10, 0, wSummaryScreenWindowBuffer
	ld [hl], SUMMARY_PAL_SHINY_POKERUS
.shiny_done

	; dex number (the 16-bit index, not the 8-bit ID)
	ld a, [wBaseDexNo]
	call GetPokemonIndexFromID
	ld a, h
	ld [wNumSetBitsWord], a
	ld a, l
	ld [wNumSetBitsWord + 1], a
	hlbgcoord 0, 0, wSummaryScreenWindowBuffer
	ld a, "№"
	ld [hli], a
	ld a, "."
	ld [hli], a
	lb bc, PRINTNUM_LEADINGZEROS | 2, 3
	ld de, wNumSetBitsWord
	call PrintNum

	; nickname, then species
	ld hl, .NicknamePointers
	call SummaryScreen_GetNicknamePointer
	call SummaryScreen_CopyNickname
	hlbgcoord 0, 1, wSummaryScreenWindowBuffer
	call PlaceString
	ld a, [wCurPartySpecies]
	ld hl, LevitatePokemon
	call IsInSpeciesList
	jr nc, .no_float
	hlbgcoord 11, 1, wSummaryScreenWindowBuffer
	ld [hl], "<float>"
.no_float
	hlbgcoord 1, 2, wSummaryScreenWindowBuffer
	ld [hl], "/"
	ld a, [wBaseDexNo]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlbgcoord 2, 2, wSummaryScreenWindowBuffer
	call PlaceString

	; types: their icons are sprites over a BG tab each
	ld a, [wSummaryScreenTypes]
	lb bc, 8 + 8 * 8, 16 + 60 ; window row 3: lines 60-67
	ld d, VRAM_BANK_1 | 0
	ld hl, wSummaryScreenOAMSprite05
	call SummaryScreen_PlaceTypeOBJ
	debgcoord 0, 3, wSummaryScreenWindowBuffer
	call SummaryScreen_PlaceTypeBG
	ld a, [wBaseType1]
	ld b, a
	ld a, [wBaseType2]
	cp b
	jr z, .types_done
	ld a, [wSummaryScreenTypes + 1]
	lb bc, 8 + 12 * 8, 16 + 60
	ld d, VRAM_BANK_1 | 1
	ld hl, wSummaryScreenOAMSprite09
	call SummaryScreen_PlaceTypeOBJ
	debgcoord 4, 3, wSummaryScreenWindowBuffer
	call SummaryScreen_PlaceTypeBG
.types_done

	; caught ball (LoadSummaryCaughtBall's tiles), right of the types and OT
	ld hl, .BallSprites
	ld de, wSummaryScreenOAMSprite13
	ld bc, 4 * OBJ_SIZE
	call CopyBytes

	; OT and ID
	hlbgcoord 0, 4, wSummaryScreenWindowBuffer
	ld de, .OTString
	call PlaceString
	ld hl, .OTNamePointers
	call SummaryScreen_GetNicknamePointer
	call SummaryScreen_CopyNickname
	farcall CorrectNickErrors
	hlbgcoord 3, 4, wSummaryScreenWindowBuffer
	call PlaceString
	hlbgcoord 2, 5, wSummaryScreenWindowBuffer
	ld de, .IDString
	call PlaceString
	hlbgcoord 5, 5, wSummaryScreenWindowBuffer
	lb bc, PRINTNUM_LEADINGZEROS | 2, 5
	ld de, wTempMonID
	call PrintNum

	; exp
	ld de, .ExpPointString
	hlcoord 1, 13
	call PlaceString
	hlcoord 12, 13
	lb bc, 3, 7
	ld de, wTempMonExp
	call PrintNum
	call .CalcExpToNextLevel
	ld de, .LevelUpString
	hlcoord 1, 15
	call PlaceString
	hlcoord 12, 15
	lb bc, 3, 7
	ld de, wExpToNextLevel
	call PrintNum
	ld de, .ToString
	hlcoord 13, 17
	call PlaceString
	hlcoord 16, 17
	call .PrintNextLevel
	hlcoord 3, 17
	ld a, [wTempMonLevel]
	ld b, a
	ld de, wTempMonExp + 2
	predef FillInExpBar
	ld a, SUMMARY_TILE_EXP_LEFT
	ldcoord_a 2, 17
	ld a, SUMMARY_TILE_EXP_RIGHT
	ldcoord_a 11, 17

	ld hl, SummaryScreenPinkPals
	call SummaryScreen_LoadPanelPals
	ld de, wSummaryScreenPals palette SUMMARY_PAL_SHINY_POKERUS
	ld bc, 1 palettes
	jmp CopyBytes

.PrintNextLevel:
	push hl
	newfarcall GetLevelCap
	pop hl
	ld b, a
	ld a, [wTempMonLevel]
	push af
	cp b
	jr nc, .at_max_level
	inc a
	ld [wTempMonLevel], a
.at_max_level
	call PrintCondensedLevel
	pop af
	ld [wTempMonLevel], a
	ret

.CalcExpToNextLevel:
	newfarcall GetLevelCap
	ld b, a
	ld a, [wTempMonLevel]
	cp b
	jr nc, .already_at_max_level
	inc a
	ld d, a
	farcall CalcExpAtLevel
	ld hl, wTempMonExp + 2
	ldh a, [hQuotient + 3]
	sub [hl]
	dec hl
	ld [wExpToNextLevel + 2], a
	ldh a, [hQuotient + 2]
	sbc [hl]
	dec hl
	ld [wExpToNextLevel + 1], a
	ldh a, [hQuotient + 1]
	sbc [hl]
	ld [wExpToNextLevel], a
	ret

.already_at_max_level
	ld hl, wExpToNextLevel
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

.BallSprites:
; window cols 10-11, rows 3-4 (sprites, across the gap between the rows)
	db 16 + 60, 8 + 18 * 8, SUMMARY_TILE_OAM_BALL + 0, SUMMARY_PAL_OAM_BALL
	db 16 + 60, 8 + 19 * 8, SUMMARY_TILE_OAM_BALL + 1, SUMMARY_PAL_OAM_BALL
	db 16 + 68, 8 + 18 * 8, SUMMARY_TILE_OAM_BALL + 2, SUMMARY_PAL_OAM_BALL
	db 16 + 68, 8 + 19 * 8, SUMMARY_TILE_OAM_BALL + 3, SUMMARY_PAL_OAM_BALL

.NicknamePointers:
	dw wPartyMonNicknames
	dw wOTPartyMonNicknames
	dw wBufferMonNickname ; unused
	dw wBufferMonNickname ; unused
	dw wBufferMonNickname ; unused
	dw wBufferMonNickname

.OTNamePointers:
	dw wPartyMonOTs
	dw wOTPartyMonOTs
	dw wBufferMonOT ; unused
	dw wBufferMonOT ; unused
	dw wBufferMonOT ; unused
	dw wBufferMonOT

.OTString:
	db "OT/@"

.IDString:
	db "<ID>№.@"

.ExpPointString:
	db "Exp Points@"

.LevelUpString:
	db "Level Up@"

.ToString:
	db "To@"
