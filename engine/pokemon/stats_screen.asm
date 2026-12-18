	const_def
	const PINK_PAGE   ; 0
	const GREEN_PAGE  ; 1
	const BLUE_PAGE   ; 2
	const ORANGE_PAGE ; 3
DEF NUM_STAT_PAGES EQU const_value

DEF STAT_PAGE_MASK EQU %00000011

StatsScreenInit:
	ld hl, StatsScreenMain
	ldh a, [hMapAnims]
	push af
	xor a
	ldh [hMapAnims], a ; disable overworld tile animations
	ld a, [wBoxAlignment] ; whether sprite is to be mirrorred
	push af
	ld a, [wJumptableIndex]
	ld b, a
	ld a, [wStatsScreenFlags]
	ld c, a

	push bc
	push hl
	call ClearBGPalettes
	call ClearTilemap
	call UpdateSprites
	farcall StatsScreen_LoadFont
	pop hl
	call _hl_
	call ClearBGPalettes
	call ClearTilemap
	pop bc

	; restore old values
	ld a, b
	ld [wJumptableIndex], a
	ld a, c
	ld [wStatsScreenFlags], a
	pop af
	ld [wBoxAlignment], a
	pop af
	ldh [hMapAnims], a
	ret

StatsScreenMain:
	xor a
	ld [wAbilityPageMode], a
	ld [wJumptableIndex], a
	ld [wStatsScreenFlags], a ; PINK_PAGE
.loop
	ld a, [wJumptableIndex]
	and ~(1 << 7)
	ld hl, StatsScreenPointerTable
	rst JumpTable
	call StatsScreen_WaitAnim
	ld a, [wJumptableIndex]
	bit 7, a
	jr z, .loop
	ret

StatsScreenPointerTable:
	dw MonStatsInit       ; regular pokémon
	dw EggStatsInit       ; egg
	dw StatsScreenWaitCry
	dw EggStatsJoypad
	dw StatsScreen_LoadPage
	dw StatsScreenWaitCry
	dw MonStatsJoypad
	dw StatsScreen_Exit

StatsScreen_WaitAnim:
	ld hl, wStatsScreenFlags
	bit 6, [hl]
	jr nz, .try_anim
	bit 5, [hl]
	jr nz, .finish
	jmp DelayFrame

.try_anim
	farcall SetUpPokeAnim
	jr nc, .finish
	ld hl, wStatsScreenFlags
	res 6, [hl]
.finish
	ld hl, wStatsScreenFlags
	res 5, [hl]
	farjp HDMATransferTilemapToWRAMBank3

StatsScreen_Exit:
	ld hl, wJumptableIndex
	set 7, [hl]
	ret

MonStatsInit:
	ld hl, wStatsScreenFlags
	res 6, [hl]
	call ClearBGPalettes
	call ClearTilemap
	farcall HDMATransferTilemapToWRAMBank3
	call StatsScreen_CopyToTempMon
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	call StatsScreen_InitUpperHalf
	ld hl, wStatsScreenFlags
	set 4, [hl]
	ld h, 4
	jr StatsScreen_SetJumptableIndex

.egg
	ld h, 1
	; fallthrough

StatsScreen_SetJumptableIndex:
	ld a, h
	cp 4 ; page change: the pic keeps looping
	jr z, .set
	push hl
	call StatsScreen_StopIdleAnim
	pop hl
.set
	ld a, [wJumptableIndex]
	and $80
	or h
	ld [wJumptableIndex], a
	ret

; Stop a looping idle (ANIM_MON_MENU) before leaving the mon, so the
; frontpic is back to its base pic and the next page is not overwritten
StatsScreen_StopIdleAnim:
	ld hl, wStatsScreenFlags
	bit 6, [hl]
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokeAnimLoopStop)
	ldh [rSVBK], a
	ld a, TRUE
	ld [wPokeAnimLoopStop], a
	pop af
	ldh [rSVBK], a
.loop
	farcall SetUpPokeAnim
	jr nc, .loop
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokeAnimLoopStop)
	ldh [rSVBK], a
	xor a
	ld [wPokeAnimLoopStop], a
	pop af
	ldh [rSVBK], a
	ld hl, wStatsScreenFlags
	res 6, [hl]
	ret

EggStatsInit:
	call EggStatsScreen
	ld a, [wJumptableIndex]
	inc a
	ld [wJumptableIndex], a
	ret

EggStatsJoypad:
	call StatsScreen_GetJoypad
	bit A_BUTTON_F, a
	jr nz, .quit
if DEF(_DEBUG)
	cp START
	jr z, .hatch
endc
	and D_DOWN | D_UP | A_BUTTON | B_BUTTON
	jr StatsScreen_JoypadAction

.quit
	ld h, 7
	jr StatsScreen_SetJumptableIndex

if DEF(_DEBUG)
.hatch
	ld a, [wMonType]
	or a
	jr nz, .skip
	push bc
	push de
	push hl
	ld a, [wCurPartyMon]
	ld bc, PARTYMON_STRUCT_LENGTH
	ld hl, wPartyMon1Happiness
	call AddNTimes
	ld [hl], 1
	ld a, 1
	ld [wTempMonHappiness], a
	ld a, 127
	ld [wStepCount], a
	ld de, .HatchSoonString
	hlcoord 8, 17
	call PlaceString
	ld hl, wStatsScreenFlags
	set 5, [hl]
	pop hl
	pop de
	pop bc
.skip
	xor a
	jr StatsScreen_JoypadAction

.HatchSoonString:
	db "▶Hatch Soon!@"
endc

StatsScreen_LoadPage:
	call StatsScreen_LoadGFX
	ld hl, wStatsScreenFlags
	res 4, [hl]
	ld a, [wJumptableIndex]
	inc a
	ld [wJumptableIndex], a
	ret

MonStatsJoypad:
	call StatsScreen_GetJoypad
	jr nc, .next
	ld h, 0
if DEF(_DEBUG)
	jmp StatsScreen_SetJumptableIndex ; out of jr range with the debug code
else
	jr StatsScreen_SetJumptableIndex
endc

.next
	and D_DOWN | D_UP | D_LEFT | D_RIGHT | A_BUTTON | B_BUTTON | SELECT
	; fallthrough

StatsScreen_JoypadAction:
	push af
	ld a, [wStatsScreenFlags]
	maskbits NUM_STAT_PAGES
	ld c, a
	pop af
	bit B_BUTTON_F, a
	jmp nz, .b_button
	bit D_LEFT_F, a
	jmp nz, .d_left
	bit D_RIGHT_F, a
	jmp nz, .d_right
	bit A_BUTTON_F, a
	jr nz, .a_button
	bit D_UP_F, a
	jr nz, .d_up
	bit D_DOWN_F, a
	jr nz, .d_down
	bit SELECT_F, a
	ret z

.select
	ld a, c
	cp ORANGE_PAGE
	ret nz
	ld a, [wAbilityPageMode]
	and a
	jr nz, .show_more_details_page
	ld a, 1
	ld [wAbilityPageMode], a
	jr .refresh
.show_more_details_page
	xor a
	ld [wAbilityPageMode], a
.refresh
	ld c, ORANGE_PAGE ; last page
	; fallthrough

.set_page
	ld a, [wStatsScreenFlags]
	and ~STAT_PAGE_MASK
	or c
	ld [wStatsScreenFlags], a
	ld h, 4
	jmp StatsScreen_SetJumptableIndex

.d_down
	ld a, [wMonType]
	cp BUFFERMON
	jr z, .next_storage
	cp BOXMON
	ret nc
	and a
	ld a, [wPartyCount]
	jr z, .next_mon
	ld a, [wOTPartyCount]
.next_mon
	ld b, a
	ld a, [wCurPartyMon]
	inc a
	cp b
	ret z
	ld [wCurPartyMon], a
	ld b, a
	ld a, [wMonType]
	and a
	jr nz, .load_mon
	ld a, b
	inc a
	ld [wPartyMenuCursor], a
	jr .load_mon

.d_up
	ld a, [wMonType]
	cp BUFFERMON
	jr z, .prev_storage
	ld a, [wCurPartyMon]
	and a
	ret z
	dec a
	ld [wCurPartyMon], a
	ld b, a
	ld a, [wMonType]
	and a
	jr nz, .load_mon
	ld a, b
	inc a
	ld [wPartyMenuCursor], a
	jr .load_mon

.a_button
	ld a, c
	cp ORANGE_PAGE ; last page
	jr z, .b_button
.d_right
	inc c
	ld a, ORANGE_PAGE ; last page
	cp c
	jr nc, .set_page
	ld c, PINK_PAGE ; first page
	jr .set_page

.d_left
	ld a, c
	dec c
	and a ; cp PINK_PAGE ; first page
	jr nz, .set_page
	ld c, ORANGE_PAGE ; last page
	jr .set_page

.prev_storage
	newfarcall PrevStorageBoxMon
	jr nz, .load_storage_mon
	ret

.next_storage
	newfarcall NextStorageBoxMon
	ret z
.load_storage_mon
	ld a, [wBufferMonAltSpecies]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
.load_mon
	ld h, 0
	jmp StatsScreen_SetJumptableIndex

.b_button
	ld h, 7
	jmp StatsScreen_SetJumptableIndex

StatsScreenWaitCry:
	ld a, [wJumptableIndex]
	inc a
	ld [wJumptableIndex], a
	ret

StatsScreen_CopyToTempMon:
	ld a, [wMonType]
	cp BUFFERMON
	jr nz, .not_tempmon
	ld a, [wBufferMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld hl, wBufferMon
	ld de, wTempMon
	ld bc, PARTYMON_STRUCT_LENGTH
	call CopyBytes
	jr .done

.not_tempmon
	farcall CopyMonToTempMon
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .done
	ld a, [wMonType]
	cp BOXMON
	jr c, .done
	farcall CalcTempmonStats
.done
	and a
	ret

StatsScreen_GetJoypad:
	call GetJoypad
	ldh a, [hJoyPressed]
	and a
	ret

StatsScreen_InitUpperHalf:
	call .PlaceHPBar
	xor a
	ldh [hBGMapMode], a
	ld a, [wBaseDexNo]
	ld [wTextDecimalByte], a
	ld [wCurSpecies], a
	hlcoord 8, 0
	ld [hl], "№"
	inc hl
	ld [hl], "."
	inc hl
	hlcoord 10, 0
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	ld de, wTextDecimalByte
	call PrintNum
	hlcoord 14, 0
	call PrintLevel
	ld hl, .NicknamePointers
	call GetNicknamePointer
	call CopyNickname
	hlcoord 8, 2
	call PlaceString
	hlcoord 18, 0
	call .PlaceGenderChar
	hlcoord 9, 3
	ld a, "/"
	ld [hli], a
	ld a, [wBaseDexNo]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	call PlaceString
	call StatsScreen_PlaceHorizontalDivider
	call StatsScreen_PlacePageSwitchArrows
	call StatsScreen_PlaceShinyIcon
	farcall LoadStatsScreenCaughtBall

	; Place float icon if user levitates
	ld a, [wCurPartySpecies]
	ld hl, LevitatePokemon
	call IsInByteArray
	ret nc
	hlcoord 7, 2
	ld [hl], "<float>"
	ret

.PlaceHPBar:
	ld hl, wTempMonHP
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld hl, wTempMonMaxHP
	ld a, [hli]
	ld d, a
	ld e, [hl]
	farcall ComputeHPBarPixels
	ld hl, wCurHPPal
	call SetHPPal
	ld b, SCGB_STATS_SCREEN_HP_PALS
	call GetSGBLayout
	jmp DelayFrame

.PlaceGenderChar:
	push hl
	farcall GetGender
	pop hl
	ret c
	ld a, STATS_GENDER_TILE
	jr nz, .got_gender
	inc a ; female
.got_gender
	ld [hl], a
	ret

.NicknamePointers:
	dw wPartyMonNicknames
	dw wOTPartyMonNicknames
	dw wBufferMonNickname ; unused
	dw wBufferMonNickname ; unused
	dw wBufferMonNickname ; unused
	dw wBufferMonNickname

StatsScreen_PlaceHorizontalDivider:
	hlcoord 0, 7
	ld b, SCREEN_WIDTH
	ld a, $76 ; horizontal divider ()
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ret

StatsScreen_PlacePageSwitchArrows:
	hlcoord 10, 6
	ld [hl], "◀"
	hlcoord 19, 6
	ld [hl], "▶"
	ret

StatsScreen_PlaceShinyIcon:
	ld bc, wTempMonDVs
	farcall CheckShininess
	ret nc
	hlcoord 19, 0
	ld [hl], "⁂"
	ret

StatsScreen_LoadGFX:
	ld a, [wBaseDexNo]
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	xor a
	ldh [hBGMapMode], a
	call .ClearBox
	call .PageTilemap
	call .LoadPals
	ld hl, wStatsScreenFlags
	bit 4, [hl]
	jmp z, SetDefaultBGPAndOBP
	jmp StatsScreen_PlaceFrontpic

.ClearBox:
	ld a, [wStatsScreenFlags]
	maskbits NUM_STAT_PAGES
	ld c, a
	call StatsScreen_LoadPageIndicators
	hlcoord 0, 8
	lb bc, 10, 20
	jmp ClearBox

.LoadPals:
	ld a, [wStatsScreenFlags]
	maskbits NUM_STAT_PAGES
	ld c, a
	farcall LoadStatsScreenPals
	call DelayFrame
	ld hl, wStatsScreenFlags
	set 5, [hl]
	ret

.PageTilemap:
	ld a, [wStatsScreenFlags]
	maskbits NUM_STAT_PAGES
	ld hl, .Jumptable
	rst JumpTable
	ret

.Jumptable:
; entries correspond to *_PAGE constants
	table_width 2, StatsScreen_LoadGFX.Jumptable
	dw LoadPinkPage
	dw LoadGreenPage
	dw LoadBluePage
	dw LoadOrangePage
	assert_table_length NUM_STAT_PAGES

LoadPinkPage:
	hlcoord 0, 8
	ld b, $0
	predef DrawPlayerHP
	ld de, .Status_Type
	hlcoord 0, 10
	call PlaceString
	ld a, [wTempMonPokerusStatus]
	ld b, a
	and $f
	jr nz, .HasPokerus
	ld a, b
	and $f0
	jr z, .NotImmuneToPkrs
	hlcoord 8, 10
	ld [hl], "." ; Pokérus immunity dot
.NotImmuneToPkrs:
	ld a, [wMonType]
	cp BOXMON
	jr z, .StatusOK
	hlcoord 6, 11
	push hl
	ld de, wTempMonStatus
	predef PlaceStatusString
	pop hl
	jr nz, .done_status
	jr .StatusOK
.HasPokerus:
	ld de, .PkrsStr
	hlcoord 1, 11
	call PlaceString
	jr .done_status
.StatusOK:
	hlcoord 6, 11
	ld de, .OK_str
	call PlaceString
.done_status
	hlcoord 1, 13
	predef PrintMonTypes
	call StatsScreen_PrintAffection
	hlcoord 9, 8
	ld de, SCREEN_WIDTH
	ld b, 10
	ld a, $31 ; vertical divider
.vertical_divider
	ld [hl], a
	add hl, de
	dec b
	jr nz, .vertical_divider
	ld de, .ExpPointStr
	hlcoord 10, 9
	call PlaceString
	hlcoord 17, 14
	call .PrintNextLevel
	hlcoord 13, 10
	lb bc, 3, 7
	ld de, wTempMonExp
	call PrintNum
	call .CalcExpToNextLevel
	hlcoord 13, 13
	lb bc, 3, 7
	ld de, wExpToNextLevel
	call PrintNum
	ld de, .LevelUpStr
	hlcoord 10, 12
	call PlaceString
	ld de, .ToStr
	hlcoord 14, 14
	call PlaceString
	hlcoord 11, 16
	ld a, [wTempMonLevel]
	ld b, a
	ld de, wTempMonExp + 2
	predef FillInExpBar
	hlcoord 10, 16
	ld [hl], $40 ; left exp bar end cap
	hlcoord 19, 16
	ld [hl], $41 ; right exp bar end cap
	ret

.PrintNextLevel:
	ld a, [wTempMonLevel]
	push af
	cp MAX_LEVEL
	jr z, .AtMaxLevel
	inc a
	ld [wTempMonLevel], a
.AtMaxLevel:
	call PrintLevel
	pop af
	ld [wTempMonLevel], a
	ret

.CalcExpToNextLevel:
	ld a, [wTempMonLevel]
	cp MAX_LEVEL
	jr z, .AlreadyAtMaxLevel
	inc a
	ld d, a
	farcall CalcExpAtLevel
	ld hl, wTempMonExp + 2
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

.AlreadyAtMaxLevel:
	ld hl, wExpToNextLevel
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

.Status_Type:
	db   "Status/"
	next "Type/@"

.OK_str:
	db "OK @"

.ExpPointStr:
	db "Exp Points@"

.LevelUpStr:
	db "Level Up@"

.ToStr:
	db "To@"

.PkrsStr:
	db "#RUS@"

LoadGreenPage:
	ld de, .Item
	hlcoord 0, 8
	call PlaceString
	call .GetItemName
	hlcoord 8, 8
	call PlaceString
	ld de, .Move
	hlcoord 0, 10
	call PlaceString
	ld hl, wTempMonMoves
	ld de, wListMoves_MoveIndicesBuffer
	ld bc, NUM_MOVES
	call CopyBytes
	hlcoord 8, 10
	ld a, SCREEN_WIDTH * 2
	ld [wListMovesLineSpacing], a
	predef ListMoves
	hlcoord 12, 11
	ld a, SCREEN_WIDTH * 2
	ld [wListMovesLineSpacing], a
	predef_jump ListMovePP

.GetItemName:
	ld de, .ThreeDashes
	ld a, [wTempMonItem]
	and a
	ret z
	ld [wNamedObjectIndex], a
	jmp GetItemName

.Item:
	db "Item@"

.ThreeDashes:
	db "---@"

.Move:
	db "Move@"

LoadBluePage:
	call .PlaceOTInfo
	call StatsScreen_PrintNature
	hlcoord 10, 8
	ld de, SCREEN_WIDTH
	ld b, 10
	ld a, $31 ; vertical divider
.vertical_divider
	ld [hl], a
	add hl, de
	dec b
	jr nz, .vertical_divider
	hlcoord 12, 8
	ld bc, 5
	predef PrintTempMonStats
	jmp StatsScreen_PrintNatureArrows

.PlaceOTInfo:
	ld de, IDNoString
	hlcoord 0, 9
	call PlaceString
	ld de, OTString
	hlcoord 0, 12
	call PlaceString
	hlcoord 2, 10
	lb bc, PRINTNUM_LEADINGZEROS | 2, 5
	ld de, wTempMonID
	call PrintNum
	ld hl, .OTNamePointers
	call GetNicknamePointer
	call CopyNickname
	farcall CorrectNickErrors
	hlcoord 2, 13
	call PlaceString
	ld a, [wTempMonCaughtGender]
	and a
	ret z
	cp $7f
	ret z
	and CAUGHT_GENDER_MASK
	ld a, STATS_GENDER_TILE
	jr z, .got_gender
	inc a ; female
.got_gender
	hlcoord 9, 13
	ld [hl], a
	ret

.OTNamePointers:
	dw wPartyMonOTs
	dw wOTPartyMonOTs
	dw wBufferMonOT ; unused
	dw wBufferMonOT ; unused
	dw wBufferMonOT ; unused
	dw wBufferMonOT

IDNoString:
	db "<ID>№.@"

OTString:
	db "OT/@"

LoadOrangePage:
	ld a, [wAbilityPageMode]
	and a
	jr z, .print_default_screen
	ld de, SelectSwapToAbilitiesPageText
	hlcoord 11, 17
	call PlaceString

	; these need to be in order
	call StatsScreen_placeCaughtTime
	call StatsScreen_placeCaughtLocation
	call StatsScreen_placeCaughtLevel
	
	; Check if we've caught all the Unown
	ld de, EVENT_CAUGHT_ALL_UNOWN
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	call nz, StatsScreen_Print_HiddenPow_Info

	; TODOTEXT
	; Add sidequest to show Effort Values, presently this event is temporary
	ld de, EVENT_UNLOCK_STAT_SCREEN_EFFORT_VALUES
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	jmp nz, StatsScreen_PrintEVs
	ret

.print_default_screen:
	ld de, AbilityText
	hlcoord 1, 9
	call PlaceString
	farcall DisplayAbility
	ld de, SelectSwapToPreviousPageText
	hlcoord 11, 8
	jmp PlaceString

AbilityText: db "Ability:@"
SelectSwapToAbilitiesPageText: db "<se><le><ct>▶Back@"
SelectSwapToPreviousPageText: db "<se><le><ct>▶Next@"

StatsScreen_Print_HiddenPow_Info:
	ld de, HiddenPowerTypeString
	hlcoord 1, 16
	call PlaceString

	ld a, [wTempMonHiddenPowerType]
	ld [wNamedObjectIndex], a
	farcall GetTypeName
	; Only the current type's letters are needed. Tiles $42-$49 are free
	; between the page graphics ($31-$41) and EXP bar ($55-$5e).
	ld a, BANK(sScratch)
	call OpenSRAM
	ld hl, wStringBuffer1
	ld de, sScratch
	ld c, 0
.unown_letter
	ld a, [hl]
	cp "@"
	jr z, .load_font
	and %11011111 ; uppercase
	sub "A"
	push hl
	push bc
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, UnownFont
	add hl, bc
	ld bc, 1 tiles
	ld a, BANK(UnownFont)
	call FarCopyBytes
	pop bc
	pop hl
	ld a, c
	add $42
	ld [hli], a
	inc c
	jr .unown_letter

.load_font
	; Keep color 0 as the page background and color 3 as black ink.
	ld de, sScratch
	ld hl, vTiles2 tile $42
	ld b, BANK(StatsScreen_Print_HiddenPow_Info)
	call Request2bpp
	call CloseSRAM
	ld de, wStringBuffer1
	hlcoord 2, 17
	jmp PlaceTileString

HiddenPowerTypeString: db "Core Trait:@"

StatsScreen_PrintEVs:
	hlcoord 1, 11
	ld de, .EffortValuesString
	call PlaceString
	hlcoord 2, 12
	ld de, .EVstring1
	call PlaceString
	hlcoord 2, 13
	ld de, .EVstring2
	call PlaceString
	hlcoord 2, 14
	ld de, .EVstring3
	call PlaceString

	; each EV as a number, or three stars at MAX_EV
	ld a, [wTempMonHPEV]
	hlcoord 6, 12
	call .PrintEV
	ld a, [wTempMonAtkEV]
	hlcoord 6, 13
	call .PrintEV
	ld a, [wTempMonDefEV]
	hlcoord 6, 14
	call .PrintEV
	ld a, [wTempMonSpdEV]
	hlcoord 14, 12
	call .PrintEV
	ld a, [wTempMonSpclAtkEV]
	hlcoord 14, 13
	call .PrintEV
	ld a, [wTempMonSpclDefEV]
	hlcoord 14, 14
	; fallthrough

.PrintEV:
	cp MAX_EV
	jr z, .max_ev
	ld [wPokedexStatus], a
	ld de, wPokedexStatus
	lb bc, 1, 3 ; 1 byte, 3 digits
	jmp PrintNum

.max_ev
	ld de, .EVMaxThreeStars
	jmp PlaceString

.EffortValuesString:
	db "Effort Values:@"
.EVstring1:	
	db "HP      Spe@"
.EVstring2:
 	db "Atk     SpA@"
.EVstring3:
 	db "Def     SpD@"
.EVMaxThreeStars:
	db "<star><star><star>@" ;     252 EVs

StatsScreen_placeCaughtLocation:
	ld de, .MetAtMapString
	hlcoord 1, 8
	call PlaceString
	ld a, [wTempMonCaughtLocation]
	and CAUGHT_LOCATION_MASK
	jr z, .unknown_location
	cp LANDMARK_EVENT
	jr z, .unknown_location
	cp LANDMARK_GIFT
	jr z, .unknown_location
	ld e, a
	farcall GetLandmarkName
	ld de, wStringBuffer1
	hlcoord 2, 9
	jmp PlaceString

.unknown_location:
	ld de, .MetUnknownMapString
	hlcoord 2, 9
	jmp PlaceString

.MetAtMapString: db "Met:@"
.MetUnknownMapString: db "Trade@"

StatsScreen_placeCaughtTime:
	; caught level
	ld a, [wTempMonCaughtLevel]
	and CAUGHT_LEVEL_MASK	
	and a
	jr z, .unknown_time

	; caught level
	xor a
	ld a, [wTempMonCaughtLevel]
	and CAUGHT_LEVEL_MASK	
	and a
	jr z, .printnoneegg
	cp 1 ; egg level
	jr z, .printegginfo

.printnoneegg:
	ld a, [wTempMonCaughtTime]
	and CAUGHT_TIME_MASK
	rlca
	rlca
	dec a
	maskbits NUM_DAYTIMES
	ld hl, .times
	call GetNthString
	ld d, h
	ld e, l
	call CopyName1
	ld de, wStringBuffer2
	hlcoord 6, 8
	jmp PlaceString

.printegginfo:
	ld a, [wTempMonCaughtTime]
	and CAUGHT_TIME_MASK
	rlca
	rlca
	dec a
	maskbits NUM_DAYTIMES
	ld hl, .times
	call GetNthString
	ld d, h
	ld e, l
	call CopyName1
	ld de, wStringBuffer2
	hlcoord 10, 8
	jmp PlaceString

.unknown_time:
	ld de, .unknown_time_text
	hlcoord 6, 8
	jmp PlaceString

.times
	db "Morn@"
	db "Day@"
	db "Nite@"
	db "Eve@"
.unknown_time_text
	db "@"

StatsScreen_placeCaughtLevel:
	; caught level
	ld a, [wTempMonCaughtLevel]
	and CAUGHT_LEVEL_MASK	
	and a
	jr z, .unknown_level
	cp 1 ; egg level
	jr z, .printegg

	ld [wTextDecimalByte], a
	hlcoord 12, 8
	ld de, wTextDecimalByte
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	hlcoord 11, 8
	ld [hl], "<LV>"
	ret

.printegg:
	ld de, .HatchedString
	hlcoord 1, 8
	jmp PlaceString   

.unknown_level
	ld de, .MetUnknownLevelString
	hlcoord 11, 8
	jmp PlaceString

.HatchedString: db "Hatched:"
.MetUnknownLevelString: db "@"

StatsScreen_PrintAffection:
	ld de, AffectionString
	hlcoord 0, 16
	call PlaceString

	ld a, [wTempMonHappiness]
	ld de, MaxString
	cp 255
	jr z, .got_happiness
	ld de, PoorString
	cp 30
	jr c, .got_happiness
	ld de, LowString
	cp 70
	jr c, .got_happiness
	ld de, MidString
	cp 150
	jr c, .got_happiness
	ld de, GoodString
	cp 220
 	jr c, .got_happiness
	ld de, HighString
.got_happiness
	hlcoord 0, 17
	jmp PlaceString

AffectionString:
	db "Mood/@"
	
MaxString:  db "Overjoyed@"
HighString: db "Happy@"
GoodString: db "Content@"
MidString:  db "Average@"
LowString:  db "Unhappy@"
PoorString: db "Miserable@"

StatsScreen_PrintNature:
	ld de, NatureString
	hlcoord 0, 15
	call PlaceString
	ld a, [wTempMonAway]
	and MON_NATURE_MASK
	assert MON_NATURE_SHIFT == 1
	rra
	cp NUM_NATURES
	jr c, .valid
	xor a
.valid
	ld hl, NatureNamePointers
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 16
	jmp PlaceString

StatsScreen_PrintNatureArrows:
	ld a, [wTempMonAway]
	and MON_NATURE_MASK
	assert MON_NATURE_SHIFT == 1
	rra
	cp NUM_NATURES
	ret nc
	ld b, 0
.div5
	cp 5
	jr c, .got_mod5
	sub 5
	inc b
	jr .div5
.got_mod5
	cp b
	ret z ; neutral nature: no arrows
	push af ; lowered stat (0..4)
	ld a, b ; boosted stat (0..4)
	call .GetArrowCoord
	ld [hl], "▲"
	pop af
	call .GetArrowCoord
	ld [hl], "▼"
	ret

.GetArrowCoord:
	ld hl, .NatureArrowCoords
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

.NatureArrowCoords:
	dwcoord 11, 8  ; Attack
	dwcoord 11, 10 ; Defense
	dwcoord 11, 16 ; Speed
	dwcoord 11, 12 ; Spcl.Atk
	dwcoord 11, 14 ; Spcl.Def

NatureString:
	db "Nature/@"

CopyNatureName::
; Copy nature name (e = 0..NUM_NATURES-1) to wStringBuffer1.
	ld a, e
	cp NUM_NATURES
	jr c, .valid
	xor a
.valid
	ld hl, NatureNamePointers
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wStringBuffer1
	jmp CopyName2

NatureNamePointers:
	table_width 2
	dw .Hardy
	dw .Lonely
	dw .Brave
	dw .Adamant
	dw .Naughty
	dw .Bold
	dw .Docile
	dw .Relaxed
	dw .Impish
	dw .Lax
	dw .Timid
	dw .Hasty
	dw .Serious
	dw .Jolly
	dw .Naive
	dw .Modest
	dw .Mild
	dw .Quiet
	dw .Bashful
	dw .Rash
	dw .Calm
	dw .Gentle
	dw .Sassy
	dw .Careful
	dw .Quirky
	assert_table_length NUM_NATURES

.Hardy:   db "Hardy@"
.Lonely:  db "Lonely@"
.Brave:   db "Brave@"
.Adamant: db "Adamant@"
.Naughty: db "Naughty@"
.Bold:    db "Bold@"
.Docile:  db "Docile@"
.Relaxed: db "Relaxed@"
.Impish:  db "Impish@"
.Lax:     db "Lax@"
.Timid:   db "Timid@"
.Hasty:   db "Hasty@"
.Serious: db "Serious@"
.Jolly:   db "Jolly@"
.Naive:   db "Naive@"
.Modest:  db "Modest@"
.Mild:    db "Mild@"
.Quiet:   db "Quiet@"
.Bashful: db "Bashful@"
.Rash:    db "Rash@"
.Calm:    db "Calm@"
.Gentle:  db "Gentle@"
.Sassy:   db "Sassy@"
.Careful: db "Careful@"
.Quirky:  db "Quirky@"

StatsScreen_PlaceFrontpic:
	ld hl, wTempMonDVs
	predef GetUnownLetter
	call StatsScreen_GetAnimationParam
	jr c, .egg
	and a
	jr z, .no_cry
	; fallthrough

.cry
	call SetDefaultBGPAndOBP
	call .AnimateMon
	ld a, [wCurPartySpecies]
	jmp PlayMonCry2

.egg
	call .AnimateEgg
	jmp SetDefaultBGPAndOBP

.no_cry
	call .AnimateMon
	jmp SetDefaultBGPAndOBP

.AnimateMon:
	ld hl, wStatsScreenFlags
	set 5, [hl]
	ld a, [wCurPartySpecies]
	cp UNOWN
	jr z, .unown
	hlcoord 0, 0
	jmp PrepMonFrontpic

.unown
	xor a
	ld [wBoxAlignment], a
	hlcoord 0, 0
	jmp _PrepMonFrontpic

.AnimateEgg:
	ld a, [wCurPartySpecies]
	cp UNOWN
	jr z, .unownegg
	ld a, TRUE
	ld [wBoxAlignment], a
	; fallthrough

.get_animation
	ld a, [wCurPartySpecies]
	call IsAPokemon
	ret c
	call StatsScreen_LoadTextboxSpaceGFX
	ld de, vTiles2 tile $00
	predef GetAnimatedFrontpic
	hlcoord 0, 0
	lb de, $0, ANIM_MON_MENU
	predef LoadMonAnimation
	ld hl, wStatsScreenFlags
	set 6, [hl]
	ret

.unownegg
	xor a
	ld [wBoxAlignment], a
	jr .get_animation

StatsScreen_GetAnimationParam:
	ld a, [wMonType]
	ld hl, .Jumptable
	rst JumpTable
	ret

.Jumptable:
	dw .PartyMon
	dw .OTPartyMon
	dw .BoxMon ; unused
	dw .Tempmon ; unused
	dw .Wildmon
	dw .Buffermon

.PartyMon:
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld b, h
	ld c, l
	jr .CheckEggFaintedFrzSlp

.OTPartyMon:
	xor a
	ret

.BoxMon:
.Buffermon
.Tempmon:
	ld bc, wTempMonSpecies
	; fallthrough

.CheckEggFaintedFrzSlp:
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	call CheckFaintedFrzSlp
	jr c, .FaintedFrzSlp
.egg
	xor a
	scf
	ret

.Wildmon:
	ld a, $1
	and a
	ret

.FaintedFrzSlp:
	xor a
	ret

StatsScreen_LoadTextboxSpaceGFX:
	push hl
	push de
	push bc
	push af
	call DelayFrame
	ldh a, [rVBK]
	push af
	ld a, $1
	ldh [rVBK], a
	ld de, TextboxSpaceGFX
	lb bc, BANK(TextboxSpaceGFX), 1
	ld hl, vTiles2 tile " "
	call Get2bpp
	pop af
	ldh [rVBK], a
	jmp PopAFBCDEHL

EggStatsScreen:
	xor a
	ldh [hBGMapMode], a
	ld hl, wCurHPPal
	call SetHPPal
	ld b, SCGB_STATS_SCREEN_HP_PALS
	call GetSGBLayout
	call StatsScreen_PlaceHorizontalDivider
	ld de, EggString
	hlcoord 8, 1
	call PlaceString
	ld de, IDNoString
	hlcoord 8, 3
	call PlaceString
	ld de, OTString
	hlcoord 8, 5
	call PlaceString
	ld de, FiveQMarkString
	hlcoord 11, 3
	call PlaceString
	ld de, FiveQMarkString
	hlcoord 11, 5
	call PlaceString
if DEF(_DEBUG)
	ld de, .PushStartString
	hlcoord 8, 17
	call PlaceString
	jr .placed_push_start

.PushStartString:
	db "▶Push Start.@"

.placed_push_start
endc
	ld a, [wTempMonHappiness] ; egg status
	ld de, EggSoonString
	cp $6
	jr c, .picked
	ld de, EggCloseString
	cp $b
	jr c, .picked
	ld de, EggMoreTimeString
	cp $29
	jr c, .picked
	ld de, EggALotMoreTimeString
.picked
	hlcoord 1, 9
	call PlaceString
	ld hl, wStatsScreenFlags
	set 5, [hl]
	call SetDefaultBGPAndOBP
	call DelayFrame
	hlcoord 0, 0
	call PrepMonFrontpic
	farcall HDMATransferTilemapToWRAMBank3
	call StatsScreen_AnimateEgg

	ld a, [wTempMonHappiness]
	cp 6
	ret nc
	ld de, SFX_2_BOOPS
	jmp PlaySFX

EggString:
	db "Egg@"

FiveQMarkString:
	db "?????@"

EggSoonString:
	db   "It's making sounds"
	next "inside. It's going"
	next "to hatch soon!@"

EggCloseString:
	db   "It moves around"
	next "inside sometimes."
	next "It must be close"
	next "to hatching.@"

EggMoreTimeString:
	db   "Wonder what's"
	next "inside? It needs"
	next "more time, though.@"

EggALotMoreTimeString:
	db   "This Egg needs a"
	next "lot more time to"
	next "hatch.@"

StatsScreen_AnimateEgg:
	call StatsScreen_GetAnimationParam
	ret nc
	ld a, [wTempMonHappiness]
	ld e, $7
	cp 6
	jr c, .animate
	ld e, $8
	cp 11
	ret nc
.animate
	push de
	ld a, $1
	ld [wBoxAlignment], a
	call StatsScreen_LoadTextboxSpaceGFX
	ld de, vTiles2 tile $00
	predef GetAnimatedFrontpic
	pop de
	hlcoord 0, 0
	ld d, $0
	predef LoadMonAnimation
	ld hl, wStatsScreenFlags
	set 6, [hl]
	ret

StatsScreen_LoadPageIndicators:
	hlcoord 11, 5
	ld a, $36 ; " " " "
	call .load_square
	hlcoord 13, 5
	ld a, $36 ; first of 4 small square tiles
	call .load_square
	hlcoord 15, 5
	ld a, $36 ; " " " "
	call .load_square
	hlcoord 17, 5
	ld a, $36 ; " " " "
	call .load_square
	ld a, c
	cp PINK_PAGE
	hlcoord 11, 5
	jr z, .load_highlighted_square
	cp GREEN_PAGE
	hlcoord 13, 5
	jr z, .load_highlighted_square
	cp BLUE_PAGE
	hlcoord 15, 5
	jr z, .load_highlighted_square
	; must be ORANGE_PAGE
	hlcoord 17, 5
.load_highlighted_square
	ld a, $3a ; first of 4 large square tiles
.load_square
	push bc
	ld [hli], a
	inc a
	ld [hld], a
	ld bc, SCREEN_WIDTH
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	pop bc
	ret

CopyNickname:
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	push de
	call CopyBytes
	pop de
	ret

GetNicknamePointer:
	ld a, [wMonType]
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wMonType]
	cp BUFFERMON
	ret z
	ld a, [wCurPartyMon]
	jmp SkipNames

CheckFaintedFrzSlp:
	ld hl, MON_HP
	add hl, bc
	ld a, [hli]
	or [hl]
	jr z, .fainted_slp
	ld hl, MON_STATUS
	add hl, bc
	ld a, [hl]
	and SLP_MASK
	jr nz, .fainted_slp
	and a
	ret

.fainted_slp
	scf
	ret
