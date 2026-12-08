; Pokégear cards
	const_def
	const POKEGEARCARD_CLOCK ; 0
	const POKEGEARCARD_MAP   ; 1
	const POKEGEARCARD_PHONE ; 2
	const POKEGEARCARD_RADIO ; 3
	const POKEGEARCARD_PAGER ; 4
	const POKEGEARCARD_MENU  ; 5
DEF NUM_POKEGEAR_CARDS EQU const_value

DEF PHONE_DISPLAY_HEIGHT EQU 4

; PokegearJumptable.Jumptable indexes
	const_def
	const POKEGEARSTATE_CLOCKINIT       ; 0
	const POKEGEARSTATE_CLOCKJOYPAD     ; 1
	const POKEGEARSTATE_MAPCHECKREGION  ; 2
	const POKEGEARSTATE_JOHTOMAPINIT    ; 3
	const POKEGEARSTATE_JOHTOMAPJOYPAD  ; 4
	const POKEGEARSTATE_PHONEINIT       ; 5
	const POKEGEARSTATE_PHONEJOYPAD     ; 6
	const POKEGEARSTATE_MAKEPHONECALL   ; 7
	const POKEGEARSTATE_FINISHPHONECALL ; 8
	const POKEGEARSTATE_RADIOINIT       ; 9
	const POKEGEARSTATE_RADIOJOYPAD     ; a
	const POKEGEARSTATE_PAGERINIT       ; b
	const POKEGEARSTATE_PAGERJOYPAD     ; c
	const POKEGEARSTATE_MENUINIT        ; d
	const POKEGEARSTATE_MENUJOYPAD      ; e

PokeGear:
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	ldh a, [hInMenu]
	push af
	ld a, $1
	ldh [hInMenu], a
	ld a, [wStateFlags]
	push af
	xor a
	ld [wStateFlags], a
	call .InitTilemap
	call DelayFrame
.loop
	call UpdateTime
	call JoyTextDelay
	ld a, [wJumptableIndex]
	bit 7, a
	jr nz, .done
	call PokegearJumptable
	farcall PlaySpriteAnimations
	call DelayFrame
	jr .loop

.done
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	call WaitSFX
	pop af
	ld [wStateFlags], a
	pop af
	ldh [hInMenu], a
	pop af
	ld [wOptions], a
	call ClearBGPalettes
	xor a ; LOW(vBGMap0)
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap0)
	ldh [hBGMapAddress + 1], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	jmp ExitPokegearRadio_HandleMusic

.InitTilemap:
	call .InitScreen
	xor a
	ld [wJumptableIndex], a
	ld [wPokegearCard], a
	ld [wPokegearMapRegion], a ; draw to vBGMap0 first
	ld [wUnusedPokegearByte], a
	ld [wPokegearPhoneScrollPosition], a
	ld [wPokegearPhoneCursorPosition], a
	ld [wPokegearPhoneSelectedPerson], a
	ld [wPokegearPagerSubmenuCursor], a
	ld [wPokegearRadioChannelBank], a
	ld [wPokegearRadioChannelAddr], a
	ld [wPokegearRadioChannelAddr + 1], a
	call Pokegear_InitJumptableIndices
	call InitPokegearTilemap
	; fallthrough

.InitPals:
	ld b, SCGB_POKEGEAR_PALS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	ldh a, [hCGB]
	and a
	ret z
	ld a, %11100100
	jmp DmgToCgbObjPal0

.RestorePager:
; Draw the PPS card again once, after the Fly map replaced the screen.
	call .InitScreen
	xor a
	ld [wPokegearMapRegion], a ; draw to vBGMap0 first
	ld a, POKEGEARCARD_PAGER
	ld [wPokegearCard], a
	ld a, POKEGEARSTATE_PAGERJOYPAD
	ld [wJumptableIndex], a
	call InitPokegearTilemap
	call .InitPals
	farcall InitPokegearPPSPal
	call PokegearPager_InitRowSprites
	call PokegearPager_PrintDescription
	jmp WaitBGMap

.InitScreen:
; The LCD goes off right away, so there's no need to wait for the
; white palettes and the blank tilemap to be sent first.
	call ClearPalettes
	hlcoord 0, 0
	ld a, " "
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call ByteFill
	call ClearSprites
	call DisableLCD
	xor a
	ldh [hSCY], a
	ldh [hSCX], a
	ld a, $7
	ldh [hWX], a
	call Pokegear_LoadGFX
	farcall ClearSpriteAnims
	call InitPokegearModeIndicatorArrow
	ld a, 8
	call SkipMusic
	ld a, LCDC_DEFAULT
	ldh [rLCDC], a
	jmp TownMap_InitCursorAndPlayerIconPositions

Pokegear_LoadGFX:
	call ClearVBank1
	ld hl, TownMapGFX
	ld de, vTiles2
	ld a, BANK(TownMapGFX)
	call FarDecompress
	ld hl, PokegearGFX
	ld de, vTiles2 tile $30
	ld a, BANK(PokegearGFX)
	call FarDecompress
	ld hl, PokegearSpritesGFX
	ld de, vTiles0
	ld a, BANK(PokegearSpritesGFX)
	call Decompress
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	cp LANDMARK_BATTLE_PLAZA
	jr z, .ssaqua
	farcall GetPlayerIcon
	push de
	ld h, d
	ld l, e
	ld a, b
	; standing sprite
	push af
	ld de, vTiles0 tile $10
	ld bc, 4 tiles
	call FarCopyBytes
	pop af
	pop hl
	; walking sprite
	ld de, 12 tiles
	add hl, de
	ld de, vTiles0 tile $14
	ld bc, 4 tiles
	jmp FarCopyBytes

.ssaqua
	ld hl, FastShipGFX
	ld de, vTiles0 tile $10
	ld bc, 8 tiles
	jmp CopyBytes

FastShipGFX:
INCBIN "gfx/pokegear/fast_ship.2bpp"

InitPokegearModeIndicatorArrow:
	depixel 4, 2, 4, 0
	ld a, SPRITE_ANIM_OBJ_POKEGEAR_ARROW
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], $0
	ret

AnimatePokegearModeIndicatorArrow:
	ld hl, wPokegearCard
	ld e, [hl]
	ld d, 0
	ld hl, .XCoords
	add hl, de
	ld a, [hl]
	ld hl, SPRITEANIMSTRUCT_XOFFSET
	add hl, bc
	ld [hl], a
	ret

.XCoords:
; icon strip order: Phone / PPS, Clock, Map, Radio
	db $10 ; POKEGEARCARD_CLOCK
	db $20 ; POKEGEARCARD_MAP
	db $00 ; POKEGEARCARD_PHONE
	db $30 ; POKEGEARCARD_RADIO
	db $00 ; POKEGEARCARD_PAGER
	db $00 ; POKEGEARCARD_MENU

TownMap_GetCurrentLandmark:
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	cp LANDMARK_SPECIAL
	ret nz
	ld a, [wBackupMapGroup]
	ld b, a
	ld a, [wBackupMapNumber]
	ld c, a
	jmp GetWorldMapLocation

TownMap_InitCursorAndPlayerIconPositions:
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	cp LANDMARK_SPECIAL
	jr nz, .LoadLandmark
	ld a, [wBackupMapGroup]
	ld b, a
	ld a, [wBackupMapNumber]
	ld c, a
	call GetWorldMapLocation
.LoadLandmark:
	ld [wPokegearMapPlayerIconLandmark], a
	ld [wPokegearMapCursorLandmark], a
	ret

Pokegear_InitJumptableIndices:
; Opens on Phone / PPS (the first icon), or on the Clock without the Phone card.
	ld a, [wPokegearFlags]
	bit POKEGEAR_PHONE_CARD_F, a
	ld a, POKEGEARSTATE_MENUINIT
	ld b, POKEGEARCARD_MENU
	jr nz, .got_card
	ld a, POKEGEARSTATE_CLOCKINIT
	ld b, POKEGEARCARD_CLOCK
.got_card
	ld [wJumptableIndex], a
	ld a, b
	ld [wPokegearCard], a
	ret

InitPokegearTilemap:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, $4f
	call ByteFill

	ld a, [wPokegearCard]
	maskbits NUM_POKEGEAR_CARDS
	add a
	ld e, a
	ld d, 0
	ld hl, .Jumptable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, .return_from_jumptable
	push de
	jp hl

.return_from_jumptable
	call Pokegear_FinishTilemap
	call TownMapPals
	ld a, [wPokegearCard]
	cp POKEGEARCARD_PAGER
	call z, PokegearPager_LogoPals
; Draw to vBGMap0 and vBGMap1 in turn (wPokegearMapRegion), showing the one
; just drawn, so the screen never shows a half-drawn card.
	ld a, [wPokegearMapRegion]
	and a
	jr nz, .bgmap1
	xor a ; LOW(vBGMap0)
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap0)
	ldh [hBGMapAddress + 1], a
	call .UpdateBGMap
	ld a, SCREEN_HEIGHT_PX
	jr .finish

.bgmap1
	xor a ; LOW(vBGMap1)
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap1)
	ldh [hBGMapAddress + 1], a
	call .UpdateBGMap
	xor a
.finish
	ldh [hWY], a
	; swap BG maps
	ld a, [wPokegearMapRegion]
	and 1
	xor 1
	ld [wPokegearMapRegion], a
	ret

.UpdateBGMap:
; Send the attrmap and tilemap to [hBGMapAddress] in one frame
; (newbox's tear-free copy) instead of 3 + 2 frames.
	ldh a, [hCGB]
	and a
	jmp z, WaitBGMap
	ld b, 3 ; keep any pending palette update
	farjp _SafeCopyTilemapAtOnce

.Jumptable:
; entries correspond to POKEGEARCARD_* constants
	dw .Clock
	dw .Map
	dw .Phone
	dw .Radio
	dw .Pager
	dw .Menu

.Clock:
	ld de, ClockTilemapRLE
	call Pokegear_LoadTilemapRLE
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	jmp Pokegear_UpdateClock

.Map:
	call PokegearMap
	ld a, $07
	ld bc, SCREEN_WIDTH - 2
	hlcoord 1, 2
	call ByteFill
	hlcoord 0, 2
	ld [hl], $06
	hlcoord 19, 2
	ld [hl], $17
	ld a, [wPokegearMapCursorLandmark]
	jmp PokegearMap_UpdateLandmarkName

.Menu:
	ld de, PhoneTilemapRLE
	call Pokegear_LoadTilemapRLE
	hlcoord 1, 3
	lb bc, 9, 18
	ld a, $4f
	call FillBoxWithByte ; black around the options box
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	jmp PokegearMenu_DrawBox

.Pager:
	ld de, PagerTilemapRLE
	call Pokegear_LoadTilemapRLE
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	jmp PokegearPager_UpdateDisplayList

.Radio:
	ld de, RadioTilemapRLE
	call Pokegear_LoadTilemapRLE
	hlcoord 0, 12
	lb bc, 4, 18
	jmp Textbox

.Phone:
	ld de, PhoneTilemapRLE
	call Pokegear_LoadTilemapRLE
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	call .PlacePhoneBars
	jmp PokegearPhone_UpdateDisplayList

.PlacePhoneBars:
	hlcoord 17, 1
	ld a, $3c
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord 17, 2
	inc a
	ld [hli], a
	call GetMapPhoneService
	and a
	ret nz
	hlcoord 18, 2
	ld [hl], $3f
	ret

Pokegear_FinishTilemap:
	hlcoord 0, 0
	ld bc, $8
	ld a, $4f
	call ByteFill
	hlcoord 0, 1
	ld bc, $8
	ld a, $4f
	call ByteFill
	ld de, wPokegearFlags
	ld a, [de]
	bit POKEGEAR_MAP_CARD_F, a
	call nz, .PlaceMapIcon
	ld a, [de]
	bit POKEGEAR_PHONE_CARD_F, a
	call nz, .PlacePhoneIcon
	ld a, [de]
	bit POKEGEAR_RADIO_CARD_F, a
	call nz, .PlaceRadioIcon
	hlcoord 2, 0
	ld a, $46
	jr .PlacePokegearCardIcon

.PlaceMapIcon:
	hlcoord 4, 0
	ld a, $40
	jr .PlacePokegearCardIcon

.PlacePhoneIcon:
	hlcoord 0, 0
	ld a, $44
	jr .PlacePokegearCardIcon

.PlaceRadioIcon:
	hlcoord 6, 0
	ld a, $42
.PlacePokegearCardIcon:
	ld [hli], a
	inc a
	ld [hld], a
	ld bc, $14
	add hl, bc
	add $f
	ld [hli], a
	inc a
	ld [hld], a
	ret

PokegearJumptable:
	jumptable .Jumptable, wJumptableIndex

.Jumptable:
; entries correspond to POKEGEARSTATE_* constants
	dw PokegearClock_Init
	dw PokegearClock_Joypad
	dw PokegearMap_CheckRegion
	dw PokegearMap_Init
	dw PokegearMap_JohtoMap
	dw PokegearPhone_Init
	dw PokegearPhone_Joypad
	dw PokegearPhone_MakePhoneCall
	dw PokegearPhone_FinishPhoneCall
	dw PokegearRadio_Init
	dw PokegearRadio_Joypad
	dw PokegearPager_Init
	dw PokegearPager_Joypad
	dw PokegearMenu_Init
	dw PokegearMenu_Joypad

PokegearClock_Init:
	call InitPokegearTilemap
	ld hl, PokegearPressButtonText
	call PrintText
	ld hl, wJumptableIndex
	inc [hl]
	jmp ExitPokegearRadio_HandleMusic

PokegearClock_Joypad:
	call .UpdateClock
	ld hl, hJoyLast
	ld a, [hl]
	and B_BUTTON ; Pressing B exits Pokégear
	jr nz, .quit

	ld a, [hl]
	and A_BUTTON
	jr nz, .clockreset

	ld a, [hl]
	and D_LEFT
	jr nz, .left
	ld a, [hl]
	and D_RIGHT
	ret z
; Right: Map, else Radio, else Phone / PPS (the first icon).
	ld a, [wPokegearFlags]
	bit POKEGEAR_MAP_CARD_F, a
	lb bc, POKEGEARCARD_MAP, POKEGEARSTATE_MAPCHECKREGION
	jr nz, .done
	bit POKEGEAR_RADIO_CARD_F, a
	lb bc, POKEGEARCARD_RADIO, POKEGEARSTATE_RADIOINIT
	jr nz, .done
	bit POKEGEAR_PHONE_CARD_F, a
	ret z
	lb bc, POKEGEARCARD_MENU, POKEGEARSTATE_MENUINIT
	jr .done

.left
; Left: Phone / PPS, else wrap to the last card there is.
	ld a, [wPokegearFlags]
	bit POKEGEAR_PHONE_CARD_F, a
	lb bc, POKEGEARCARD_MENU, POKEGEARSTATE_MENUINIT
	jr nz, .done
	bit POKEGEAR_RADIO_CARD_F, a
	lb bc, POKEGEARCARD_RADIO, POKEGEARSTATE_RADIOINIT
	jr nz, .done
	bit POKEGEAR_MAP_CARD_F, a
	ret z
	lb bc, POKEGEARCARD_MAP, POKEGEARSTATE_MAPCHECKREGION
	jr .done

.clockreset
	farcall RestartClock
	call Pokegear_CheckDailyReset ; a new day ends today's swarm etc.

	; If the radio is on Buena's Password, reset it so the new
	; day's password is generated and played.
	ld a, [wPokegearRadioChannelBank]
	and a
	jr z, .no_buena_radio_reset
	ld a, [wCurRadioLine]
	cp BUENAS_PASSWORD
	jr z, .reset_buena_radio
	cp BUENAS_PASSWORD_2
	jr c, .no_buena_radio_reset
	cp BUENAS_PASSWORD_21 + 1
	jr nc, .no_buena_radio_reset
.reset_buena_radio
	ld a, BUENAS_PASSWORD
	ld [wCurRadioLine], a
	xor a
	ld [wNumRadioLinesPrinted], a

.no_buena_radio_reset
	call InitPokegearTilemap ; needed incase exit without setting the time
	lb bc, POKEGEARCARD_CLOCK, POKEGEARSTATE_CLOCKINIT
.done
	jmp Pokegear_SwitchPage

.quit
	ld hl, wJumptableIndex
	set 7, [hl]
	ret

.UpdateClock:
	xor a
	ldh [hBGMapMode], a
	call Pokegear_UpdateClock
	ld a, $1
	ldh [hBGMapMode], a
	ret

GetMapName_hlcoord:
	; input: a:de = "@"-terminated string
	; output: adjusted hlcoord ;;;; c = length of string
	push de
	ld c, 0 ; str len
	ld h, d
	ld l, e
	ld d, a ; bank
.loop:
	ld a, d ; bank
	call GetFarByte
	cp "@"
	jr z, .get_hlcoord
	inc c
	inc hl
	jr .loop

 .get_hlcoord
	pop de
	hlcoord 1, 8
	ld a, c
	cp 18
	ret z
	hlcoord 2, 8
	ret

Pokegear_UpdateClock:
	; makes the grey colored box
	hlcoord 1, 5
	lb bc, 6, 18
	call ClearBox

	ldh a, [hHours]
	ld b, a
	ldh a, [hMinutes]
	ld c, a
	decoord 9, 1
    ld a, [wOptions]
    bit CLOCK_SECONDS, a
    jr z, .show_time
	decoord 11, 1
.show_time:
	push de
	farcall PrintHoursMins
 
	; show seconds
	pop hl
	ld de, 5
	add hl, de
	ld de, hSeconds
	lb bc, PRINTNUM_LEADINGZEROS | 1, 2
	ld [hl], ":" ; XXX update clock.tilemap.rle instead
	inc hl
	call PrintNum

    ; show AM/PM since we clobbered it
	ld a, [wOptions]
	bit CLOCK_SECONDS,a
	jr nz, .skip_ampm
	ldh a,[hHours]
	cp 12
	ld a, "p"
	jr nc, .place_ampm
	ld a, "a"
.place_ampm:
	inc hl
	ld [hli], a
	ld [hl], "m"

.skip_ampm:
	ld hl, .GearTodayText
	bccoord 2, 6
	call PrintTextboxTextAt ; PlaceHLTextAtBC bccoord 6, 6

	; draw border
	; ; Fix center Box since i cant find the func that originally drew this one
 	hlcoord 0, 4
	ld [hl], $06 ; left upper corner
	hlcoord 19, 4
 	ld [hl], $17 ; right upper corner
 	hlcoord 0, 11
	ld [hl], $26 ; left lower corner
	hlcoord 19, 11
	ld [hl], $27 ; right lower corner
	; draw horizontal bars
	hlcoord 1, 4
	ld a, $07
	ld bc, 18
	call ByteFill
	hlcoord 1, 11
	ld a, $07
	ld bc, 18
	call ByteFill
 	
	hlcoord 0, 5
	lb bc, 6, 1
	ld a, $16
	call FillBoxWithByte
 	
	hlcoord 19, 5
	lb bc, 6, 1
	ld a, $16
	call FillBoxWithByte

	; Map Location Name
	; d ; map num
	; e ; map group
	ld a, [wMapGroup]
	ld e, a
	ld a, [wMapNumber]
	ld d, a
	farcall GetMapGroupNum_Name

	; return string ptr in de
	ld a, BANK(MapGroupNum_Names)
	call GetMapName_hlcoord ; input a:de, output hlcoord 1 or 2 depending on length 
	ld a, BANK(MapGroupNum_Names)
	call PlaceFarString
	; Fishing group
	; d ; map num
	; e ; map group
	ld a, [wMapGroup]
	ld e, a
	ld a, [wMapNumber]
	ld d, a
	; given map info in 'de'
	; return: string ptr in 'de'
	; if 'de' is zero, no fishing group on map
	call GetMapsFishGroup
	ld a, d
	and a
	jr nz, .print_fish_group
	ld a, e
	and a
	jr z, .print_tod
.print_fish_group
	ld a, BANK(FishGroups_Names)
	hlcoord 8, 10
	call PlaceFarString
	hlcoord 3, 10
	ld de, .FishGrpStr
	call PlaceString
.print_tod
	hlcoord 10, 1 ; hlcoord 13, 6
	ld a, [wTimeOfDay]
	and a
	jr z, .Morn
	cp 1
	jr z, .Day
	cp 2
	jr z, .Nite
	ld de, .EveStr
.got_tod		
	hlcoord 12, 6
	call PlaceString

	hlcoord 9, 0 ; hlcoord 11, 0
 	ld [hl], $30 ; round edge
	inc hl
	ld a, $7f
	ld [hli], a
	ld [hli], a
	ld [hl], a
	hlcoord 9, 2 ; hlcoord 11, 2
 	ld [hl], $32
 	inc hl
	ld a, $7f
	ld [hli], a
 	ld [hli], a
 	ld [hl], a
 	ret

.Morn
	ld de, .MornStr
	jr .got_tod

.Day
	ld de, .DayStr
	jr .got_tod

.Nite
	ld de, .NiteStr
	jr .got_tod
 
.MornStr: db "Morning@"
.DayStr: db "Day@"
.NiteStr: db "Night@"
.EveStr: db "Evening@"
.FishGrpStr: db "Fish:@"

.GearTodayText:
	text_far _GearTodayText
	text_end

PokegearMap_CheckRegion:
	ld a, POKEGEARSTATE_JOHTOMAPINIT
	ld [wJumptableIndex], a
	jmp ExitPokegearRadio_HandleMusic

PokegearMap_Init:
	call InitPokegearTilemap
	ld a, [wPokegearMapPlayerIconLandmark]
	call PokegearMap_InitPlayerIcon
	call PokegearMap_InitSwarmIcon
	ld a, [wPokegearMapCursorLandmark]
	call PokegearMap_InitCursor
	ld a, c
	ld [wPokegearMapCursorObjectPointer], a
	ld a, b
	ld [wPokegearMapCursorObjectPointer + 1], a
	ld hl, wJumptableIndex
	inc [hl]
	ret

PokegearMap_JohtoMap:
	lb de, LANDMARK_INDIGO_PLATEAU, LANDMARK_NEW_BARK_TOWN
	ld hl, hJoyLast
	ld a, [hl]
	and B_BUTTON
	jr nz, .cancel
	ld a, [hl]
	and D_RIGHT
	jr nz, .right
	ld a, [hl]
	and D_LEFT
	jr nz, .left
	jr .DPad

.right
; Right: Radio, else wrap to Phone / PPS (the first icon), else the Clock.
	ld a, [wPokegearFlags]
	bit POKEGEAR_RADIO_CARD_F, a
	lb bc, POKEGEARCARD_RADIO, POKEGEARSTATE_RADIOINIT
	jr nz, .done
	bit POKEGEAR_PHONE_CARD_F, a
	lb bc, POKEGEARCARD_MENU, POKEGEARSTATE_MENUINIT
	jr nz, .done
.left
	lb bc, POKEGEARCARD_CLOCK, POKEGEARSTATE_CLOCKINIT
.done
	jmp Pokegear_SwitchPage

.cancel
	ld hl, wJumptableIndex
	set 7, [hl]
	ret

.DPad:
	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, .up
	ld a, [hl]
	and D_DOWN
	jr nz, .down
	ret

.up
	ld hl, wPokegearMapCursorLandmark
	ld a, [hl]
	cp d
	jr c, .wrap_around_up
	ld a, e
	dec a
	ld [hl], a
.wrap_around_up
	inc [hl]
	jr .done_dpad

.down
	ld hl, wPokegearMapCursorLandmark
	ld a, [hl]
	cp e
	jr nz, .wrap_around_down
	ld a, d
	inc a
	ld [hl], a
.wrap_around_down
	dec [hl]
.done_dpad
	ld a, [wPokegearMapCursorLandmark]
	call PokegearMap_UpdateLandmarkName
	call ApplyTilemap
	ld a, [wPokegearMapCursorObjectPointer]
	ld c, a
	ld a, [wPokegearMapCursorObjectPointer + 1]
	ld b, a
	ld a, [wPokegearMapCursorLandmark]
	; fallthrough

PokegearMap_UpdateCursorPosition:
	push bc
	ld e, a
	farcall GetLandmarkCoords
	pop bc
	ld hl, SPRITEANIMSTRUCT_XCOORD
	add hl, bc
	ld [hl], e
	ld hl, SPRITEANIMSTRUCT_YCOORD
	add hl, bc
	ld [hl], d
	ret

PokegearMap_InitPlayerIcon:
	push af
	depixel 0, 0
	ld b, SPRITE_ANIM_OBJ_RED_WALK
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .got_gender
	ld b, SPRITE_ANIM_OBJ_BLUE_WALK
.got_gender
	ld a, b
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], $10
	pop af
	ld e, a
	push bc
	farcall GetLandmarkCoords
	pop bc
	ld hl, SPRITEANIMSTRUCT_XCOORD
	add hl, bc
	ld [hl], e
	ld hl, SPRITEANIMSTRUCT_YCOORD
	add hl, bc
	ld [hl], d
	ret

DEF POKEGEAR_SWARM_ICON_TILE EQU $60
DEF POKEGEAR_SWARM_OBJ_PAL   EQU 6

PokegearMap_InitSwarmIcon:
; While a swarm is in progress, show the swarming species' icon on the
; town map at the swarm's location.
; The icon is the 4th sprite anim object: mode arrow (4 OAM entries) and
; player icon (4 OAM entries) come first, so it uses OAM entries 8-11.
	call GetActiveSwarmSpeciesAndMap
	ret nc
	push de ; d = species
	call GetWorldMapLocation
	pop de
	and a ; LANDMARK_SPECIAL
	ret z
	ld e, a ; e = landmark
	push de
; load the mini
	ld a, d
	ld [wCurIcon], a
	ld a, POKEGEAR_SWARM_ICON_TILE
	newfarcall GetMini_a
; create the sprite
	depixel 0, 0
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], POKEGEAR_SWARM_ICON_TILE
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	pop de
	push de
	push bc
	farcall GetLandmarkCoords
	pop bc
	ld hl, SPRITEANIMSTRUCT_XCOORD
	add hl, bc
	ld [hl], e
	ld hl, SPRITEANIMSTRUCT_YCOORD
	add hl, bc
	ld [hl], d
; the species' colors in OBJ palette POKEGEAR_SWARM_OBJ_PAL (the icon OAM data
; keeps attributes)
	pop de
	ld a, d
	ld e, POKEGEAR_SWARM_OBJ_PAL
	newfarcall SetDexMiniPalette_NoShiny
	ld a, POKEGEAR_SWARM_OBJ_PAL
	ld hl, wShadowOAMSprite08Attributes
	ld c, 4
	ld de, OBJ_SIZE
.loop
	ld [hl], a
	add hl, de
	dec c
	jr nz, .loop
	ret

Pokegear_CheckDailyReset:
; Run the daily reset now if the day changed (e.g. the clock was set to
; another day), instead of waiting for the next overworld step.
	call UpdateTime
	farjp CheckDailyResetTimer

GetActiveSwarmSpeciesAndMap:
; If a swarm is in progress, return carry with d = species and
; b, c = swarm map group, number. Otherwise return nc.
	call Pokegear_CheckDailyReset
	ld a, [wSwarmMapGroup]
	and a
	ret z
	ld hl, wSwarmFlags
	bit SWARMFLAGS_ALT_SWARM_F, [hl]
	ld hl, SwarmGrassWildMonsAlt
	jr nz, .grass
	ld hl, wDailyFlags1
	bit DAILYFLAGS1_SWARM_F, [hl]
	ret z
	ld hl, SwarmGrassWildMons
.grass
	lb de, BANK(SwarmGrassWildMons), 2 + 3 + 1
	ld bc, GRASS_WILDDATA_LENGTH
	call .Search
	ret c
	ld hl, wDailyFlags1
	bit DAILYFLAGS1_SWARM_F, [hl]
	ret z
	ld hl, SwarmWaterWildMons
	lb de, BANK(SwarmWaterWildMons), 2 + 1 + 1
	ld bc, WATER_WILDDATA_LENGTH
.Search:
; hl = table, bc = entry length, d = bank, e = species offset
.loop
	ld a, d
	call GetFarByte
	cp -1
	jr z, .not_found
	push bc
	ld b, a
	ld a, [wSwarmMapGroup]
	cp b
	jr nz, .next_pop
	inc hl
	ld a, d
	call GetFarByte
	dec hl
	ld c, a
	ld a, [wSwarmMapNumber]
	cp c
	jr nz, .next_pop
; found: fetch species
	pop bc
	ld a, e
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, d
	call_far_species_live ; the icon code takes a live species
	jr c, .not_found
	ld d, a
	ld a, [wSwarmMapGroup]
	ld b, a
	ld a, [wSwarmMapNumber]
	ld c, a
	scf
	ret

.next_pop
	pop bc
	add hl, bc
	jr .loop

.not_found
	and a
	ret

PokegearMap_InitCursor:
	push af
	depixel 0, 0
	ld a, SPRITE_ANIM_OBJ_POKEGEAR_ARROW
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], $04
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	pop af
	push bc
	call PokegearMap_UpdateCursorPosition
	pop bc
	ret

PokegearMap_UpdateLandmarkName:
	push af
	hlcoord 8, 0
	lb bc, 2, 12
	call ClearBox
	pop af
	ld e, a
	push de
	farcall GetLandmarkName
	pop de
	farcall TownMap_ConvertLineBreakCharacters
	hlcoord 8, 0
	ld [hl], $34
	ret

PokegearRadio_Init:
	call InitPokegearTilemap
	depixel 4, 10, 4, 4
	ld a, SPRITE_ANIM_OBJ_RADIO_TUNING_KNOB
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], $08
	call _UpdateRadioStation
	ld hl, wJumptableIndex
	inc [hl]
	ret

PokegearRadio_Joypad:
	ld hl, hJoyLast
	ld a, [hl]
	and B_BUTTON
	jr nz, .cancel
	ld a, [hl]
	and D_LEFT
	jr nz, .left
	ld a, [hl]
	and D_RIGHT
	jr nz, .right
	ld a, [wPokegearRadioChannelAddr]
	ld l, a
	ld a, [wPokegearRadioChannelAddr + 1]
	ld h, a
	ld a, [wPokegearRadioChannelBank]
	and a
	ret z
	rst FarCall
	ret

.left
; Left: Map, else the Clock.
	ld a, [wPokegearFlags]
	bit POKEGEAR_MAP_CARD_F, a
	lb bc, POKEGEARCARD_MAP, POKEGEARSTATE_MAPCHECKREGION
	jr nz, .switch_page
	jr .clock

.right
; Right wraps to Phone / PPS (the first icon), else the Clock.
	ld a, [wPokegearFlags]
	bit POKEGEAR_PHONE_CARD_F, a
	lb bc, POKEGEARCARD_MENU, POKEGEARSTATE_MENUINIT
	jr nz, .switch_page
.clock
	lb bc, POKEGEARCARD_CLOCK, POKEGEARSTATE_CLOCKINIT
.switch_page
	jmp Pokegear_SwitchPage

.cancel
	ld hl, wJumptableIndex
	set 7, [hl]
	ret

PokegearPhone_Init:
	ld hl, wJumptableIndex
	inc [hl]
	xor a
	ld [wPokegearPhoneScrollPosition], a
	ld [wPokegearPhoneCursorPosition], a
	ld [wPokegearPhoneSelectedPerson], a
	call InitPokegearTilemap
	call ExitPokegearRadio_HandleMusic
	ld hl, PokegearAskWhoCallText
	jmp PrintText

PokegearPhone_Joypad:
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jr nz, .b
	ld a, [hl]
	and A_BUTTON
	jr nz, .a
	ld hl, hJoyLast
	ld a, [hl]
	and D_LEFT
	jmp nz, PokegearFirstSlot_Left
	ld a, [hl]
	and D_RIGHT
	jmp nz, PokegearFirstSlot_Right
	jmp PokegearPhone_GetDPad

.b
	lb bc, POKEGEARCARD_MENU, POKEGEARSTATE_MENUINIT
	jmp Pokegear_SwitchPage

.a
	ld hl, wPhoneList
	ld a, [wPokegearPhoneScrollPosition]
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wPokegearPhoneCursorPosition]
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	and a
	ret z
	ld [wPokegearPhoneSelectedPerson], a
	hlcoord 1, 4
	ld a, [wPokegearPhoneCursorPosition]
	ld bc, SCREEN_WIDTH * 2
	call AddNTimes
	ld [hl], "▷"
	call PokegearPhoneContactSubmenu
	jr c, .quit_submenu
	ld hl, wJumptableIndex
	inc [hl]
	ret

.quit_submenu
	ld a, POKEGEARSTATE_PHONEJOYPAD
	ld [wJumptableIndex], a
	ret

PokegearPhone_MakePhoneCall:
	call GetMapPhoneService
	and a
	jr nz, .no_service
	ld hl, wOptions
	res NO_TEXT_SCROLL, [hl]
	xor a
	ldh [hInMenu], a
	ld de, SFX_CALL
	call PlaySFX
	ld hl, .GearEllipseText
	call PrintText
	call WaitSFX
	ld de, SFX_CALL
	call PlaySFX
	ld hl, .GearEllipseText
	call PrintText
	call WaitSFX
	ld a, [wPokegearPhoneSelectedPerson]
	ld b, a
	call MakePhoneCallFromPokegear
	ld c, 10
	call DelayFrames
	ld hl, wOptions
	set NO_TEXT_SCROLL, [hl]
	ld a, $1
	ldh [hInMenu], a
	call PokegearPhone_UpdateCursor
	ld hl, wJumptableIndex
	inc [hl]
	ret

.no_service
	call Phone_NoSignal
	ld hl, .GearOutOfServiceText
	call PrintText
	ld a, POKEGEARSTATE_PHONEJOYPAD
	ld [wJumptableIndex], a
	ld hl, PokegearAskWhoCallText
	jmp PrintText

.GearEllipseText:
	text_far _GearEllipseText
	text_end

.GearOutOfServiceText:
	text_far _GearOutOfServiceText
	text_end

PokegearPhone_FinishPhoneCall:
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	ret z
	call HangUp
	ld a, POKEGEARSTATE_PHONEJOYPAD
	ld [wJumptableIndex], a
	ld hl, PokegearAskWhoCallText
	jmp PrintText

PokegearPhone_GetDPad:
	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, .up
	ld a, [hl]
	and D_DOWN
	jr nz, .down
	ret

.up
	ld hl, wPokegearPhoneCursorPosition
	ld a, [hl]
	and a
	jr z, .scroll_page_up
	dec [hl]
	jr .done_joypad_same_page

.scroll_page_up
	ld hl, wPokegearPhoneScrollPosition
	ld a, [hl]
	and a
	ret z
	dec [hl]
	jr .done_joypad_update_page

.down
	ld hl, wPokegearPhoneCursorPosition
	ld a, [hl]
	cp PHONE_DISPLAY_HEIGHT - 1
	jr nc, .scroll_page_down
	inc [hl]
	jr .done_joypad_same_page

.scroll_page_down
	ld hl, wPokegearPhoneScrollPosition
	ld a, [hl]
	cp CONTACT_LIST_SIZE - PHONE_DISPLAY_HEIGHT
	ret nc
	inc [hl]
	jr .done_joypad_update_page

.done_joypad_same_page
	xor a
	ldh [hBGMapMode], a
	call PokegearPhone_UpdateCursor
	jmp WaitBGMap

.done_joypad_update_page
	xor a
	ldh [hBGMapMode], a
	call PokegearPhone_UpdateDisplayList
	jmp WaitBGMap

PokegearPhone_UpdateCursor:
	ld a, " "
for y, PHONE_DISPLAY_HEIGHT
	hlcoord 1, 4 + y * 2
	ld [hl], a
endr
	hlcoord 1, 4
	ld a, [wPokegearPhoneCursorPosition]
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	ld [hl], "▶"
	ret

PokegearPhone_UpdateDisplayList:
	hlcoord 1, 3
	ld b, PHONE_DISPLAY_HEIGHT * 2 + 1
	ld a, " "
.row
	ld c, SCREEN_WIDTH - 2
.col
	ld [hli], a
	dec c
	jr nz, .col
	inc hl
	inc hl
	dec b
	jr nz, .row
	ld a, [wPokegearPhoneScrollPosition]
	ld e, a
	ld d, 0
	ld hl, wPhoneList
	add hl, de
	xor a
	ld [wPokegearPhoneDisplayPosition], a
.loop
	ld a, [hli]
	push hl
	push af
	hlcoord 2, 4
	ld a, [wPokegearPhoneDisplayPosition]
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	ld d, h
	ld e, l
	pop af
	ld b, a
	call GetCallerClassAndName
	pop hl
	ld a, [wPokegearPhoneDisplayPosition]
	inc a
	ld [wPokegearPhoneDisplayPosition], a
	cp PHONE_DISPLAY_HEIGHT
	jr c, .loop
	jr PokegearPhone_UpdateCursor

PokegearPhone_DeletePhoneNumber:
	ld hl, wPhoneList
	ld a, [wPokegearPhoneScrollPosition]
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wPokegearPhoneCursorPosition]
	ld e, a
	ld d, 0
	add hl, de
	ld [hl], 0
	ld hl, wPhoneList
	ld c, CONTACT_LIST_SIZE
.loop
	ld a, [hli]
	and a
	jr nz, .skip
	ld a, [hld]
	ld [hli], a
	ld [hl], 0
.skip
	dec c
	jr nz, .loop
	ret

PokegearPhoneContactSubmenu:
	ld hl, wPhoneList
	ld a, [wPokegearPhoneScrollPosition]
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wPokegearPhoneCursorPosition]
	ld e, a
	ld d, 0
	add hl, de
	ld c, [hl]
	call CheckCanDeletePhoneNumber
	ld a, c
	and a
	jr z, .cant_delete
	ld hl, .CallDeleteCancelJumptable
	ld de, .CallDeleteCancelStrings
	jr .got_menu_data

.cant_delete
	ld hl, .CallCancelJumptable
	ld de, .CallCancelStrings
.got_menu_data
	xor a
	ldh [hBGMapMode], a
	push hl
	push de
	ld a, [de]
	ld l, a
	inc de
	ld a, [de]
	ld h, a
	inc de
	push hl
	bccoord -1, -2, 0
	add hl, bc
	ld a, [de]
	inc de
	add a
	ld b, a
	ld c, 8
	push de
	call Textbox
	pop de
	pop hl
	inc hl
	call PlaceString
	pop de
	xor a
	ld [wPokegearPhoneSubmenuCursor], a
	call .UpdateCursor
	call WaitBGMap
.loop
	push de
	call JoyTextDelay
	pop de
	ld hl, hJoyPressed
	ld a, [hl]
	and D_UP
	jr nz, .d_up
	ld a, [hl]
	and D_DOWN
	jr nz, .d_down
	ld a, [hl]
	and A_BUTTON | B_BUTTON
	jr nz, .a_b
	call DelayFrame
	jr .loop

.d_up
	ld hl, wPokegearPhoneSubmenuCursor
	ld a, [hl]
	and a
	jr z, .loop
	dec [hl]
	call .UpdateCursor
	jr .loop

.d_down
	ld hl, 2
	add hl, de
	ld a, [wPokegearPhoneSubmenuCursor]
	inc a
	cp [hl]
	jr nc, .loop
	ld [wPokegearPhoneSubmenuCursor], a
	call .UpdateCursor
	jr .loop

.a_b
	xor a
	ldh [hBGMapMode], a
	call PokegearPhone_UpdateDisplayList
	ld a, $1
	ldh [hBGMapMode], a
	pop hl
	ldh a, [hJoyPressed]
	and B_BUTTON
	jr nz, .Cancel
	ld a, [wPokegearPhoneSubmenuCursor]
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.Cancel:
	ld hl, PokegearAskWhoCallText
	call PrintText
	scf
	ret

.Delete:
	ld hl, PokegearAskDeleteText
	call MenuTextbox
	call YesNoBox
	call ExitMenu
	jr c, .CancelDelete
	call PokegearPhone_DeletePhoneNumber
	xor a
	ldh [hBGMapMode], a
	call PokegearPhone_UpdateDisplayList
	ld hl, PokegearAskWhoCallText
	call PrintText
	call WaitBGMap
.CancelDelete:
	scf
	ret

.Call:
	and a
	ret

.UpdateCursor:
	push de
	ld a, [de]
	inc de
	ld l, a
	ld a, [de]
	inc de
	ld h, a
	ld a, [de]
	ld c, a
	push hl
	ld a, " "
	ld de, SCREEN_WIDTH * 2
.clear_column
	ld [hl], a
	add hl, de
	dec c
	jr nz, .clear_column
	pop hl
	ld a, [wPokegearPhoneSubmenuCursor]
	ld bc, SCREEN_WIDTH  * 2
	call AddNTimes
	ld [hl], "▶"
	pop de
	ret

.CallDeleteCancelStrings:
	dwcoord 10, 6
	db 3
	db   "Call"
	next "Delete"
	next "Cancel"
	db   "@"

.CallDeleteCancelJumptable:
	dw .Call
	dw .Delete
	dw .Cancel

.CallCancelStrings:
	dwcoord 10, 8
	db 2
	db   "Call"
	next "Cancel"
	db   "@"

.CallCancelJumptable:
	dw .Call
	dw .Cancel

PokegearPager_Init:
	ld hl, wJumptableIndex
	inc [hl]
	xor a
	ld [wPokegearPagerScrollPosition], a
	ld [wPokegearPagerCursorPosition], a
	call InitPokegearTilemap
	call ExitPokegearRadio_HandleMusic
	farcall InitPokegearPPSPal
	call PokegearPager_InitRowSprites
	call PokegearPager_PrintDescription
	jmp WaitBGMap

PokegearPager_Joypad:
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jr nz, .back
	ld a, [hl]
	and A_BUTTON
	jr nz, .a
	jmp PokegearPager_GetDPad

.back
	lb bc, POKEGEARCARD_MENU, POKEGEARSTATE_MENUINIT
	jmp Pokegear_SwitchPage

.a
	ld a, [wPokegearPagerScrollPosition]
	ld hl, wPokegearPagerCursorPosition
	add [hl]
	ld e, a ; e = row
	call PokegearPager_IsRowUnlocked
	ret c ; still locked
	ld d, 0
	ld hl, PagerCallEffects
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	xor a
	ld [wFieldMoveSucceeded], a
	push de
	ld a, e
	and a
	jr nz, .call_effect
	call GetMapEnvironment
	call CheckOutdoorMap
	jr nz, .call_effect
	; the Fly map draws to vBGMap0 with the window hidden
	xor a
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap0)
	ldh [hBGMapAddress + 1], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
.call_effect
	ld a, BANK(ScytherCallEffect)
	rst FarCall
	pop de
	xor a
	ld [wUsingHMItem], a
	ld a, [wFieldMoveSucceeded]
	cp 1
	jr z, .used
	ld a, e
	and a ; Pidgeot Call is the first row
	ret nz
	; indoors it only said it can't be used: nothing to redraw
	call GetMapEnvironment
	call CheckOutdoorMap
	ret nz
	; the Fly map replaced the Pokégear screen: draw the card again
	jmp PokeGear.RestorePager

.used
	; leave the Pokégear and every menu, so the queued script runs
	ld a, 1
	ld [wPackUsedItem], a
	ld hl, wJumptableIndex
	set 7, [hl]
	ret

PokegearMenu_Init:
	ld hl, wJumptableIndex
	inc [hl]
	xor a
	ld [wPokegearPagerSubmenuCursor], a
	call InitPokegearTilemap
	jmp ExitPokegearRadio_HandleMusic

PokegearMenu_Joypad:
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jr nz, .quit
	ld a, [hl]
	and A_BUTTON
	jr nz, .a
	ld hl, hJoyLast
	ld a, [hl]
	and D_LEFT
	jr nz, .left
	ld a, [hl]
	and D_RIGHT
	jr nz, .right
	ld a, [hl]
	and D_UP | D_DOWN
	ret z
	ld hl, wPokegearPagerSubmenuCursor
	ld a, [hl]
	xor 1
	ld [hl], a
	xor a
	ldh [hBGMapMode], a
	call PokegearMenu_DrawBox
	jmp WaitBGMap

.left
	jr PokegearFirstSlot_Left

.right
	jr PokegearFirstSlot_Right

.a
	ld a, [wPokegearPagerSubmenuCursor]
	and a
	jr nz, .phone
	ld a, [wPokegearFlags]
	bit POKEGEAR_PAGER_CARD_F, a
	ret z
	lb bc, POKEGEARCARD_PAGER, POKEGEARSTATE_PAGERINIT
	jr .switch_page

.phone
	lb bc, POKEGEARCARD_PHONE, POKEGEARSTATE_PHONEINIT
.switch_page
	jmp Pokegear_SwitchPage

.quit
	ld hl, wJumptableIndex
	set 7, [hl]
	ret

PokegearFirstSlot_Left:
; Left of the first icon (Phone / PPS) wraps to the last card there is.
	ld a, [wPokegearFlags]
	bit POKEGEAR_RADIO_CARD_F, a
	lb bc, POKEGEARCARD_RADIO, POKEGEARSTATE_RADIOINIT
	jr nz, PokegearFirstSlot_Right.switch_page
	bit POKEGEAR_MAP_CARD_F, a
	lb bc, POKEGEARCARD_MAP, POKEGEARSTATE_MAPCHECKREGION
	jr nz, PokegearFirstSlot_Right.switch_page
	; fallthrough

PokegearFirstSlot_Right:
; Right of the first icon (Phone / PPS) is the Clock.
	lb bc, POKEGEARCARD_CLOCK, POKEGEARSTATE_CLOCKINIT
.switch_page
	jmp Pokegear_SwitchPage

PokegearMenu_DrawBox:
; A grey bordered box in the middle: "PPS" and "Phone", with a cursor.
	hlcoord 5, 4
	ld [hl], $06
	hlcoord 6, 4
	ld a, $07
	ld bc, 8
	call ByteFill
	hlcoord 14, 4
	ld [hl], $17
	hlcoord 5, 5
	lb bc, 5, 1
	ld a, $16
	call FillBoxWithByte
	hlcoord 14, 5
	lb bc, 5, 1
	ld a, $16
	call FillBoxWithByte
	hlcoord 6, 5
	lb bc, 5, 8
	ld a, $7f
	call FillBoxWithByte
	hlcoord 5, 10
	ld [hl], $26
	hlcoord 6, 10
	ld a, $07
	ld bc, 8
	call ByteFill
	hlcoord 14, 10
	ld [hl], $27
	hlcoord 8, 6
	ld de, .PPSString
	call PlaceString
	hlcoord 8, 8
	ld de, .PhoneString
	call PlaceString
	hlcoord 7, 6
	ld a, [wPokegearPagerSubmenuCursor]
	and a
	jr z, .got_cursor
	hlcoord 7, 8
.got_cursor
	ld [hl], "▶"
	; the description of the selected option
	hlcoord 1, 13
	lb bc, 4, 18
	call ClearBox
	ld de, .PPSText
	ld a, [wPokegearPagerSubmenuCursor]
	and a
	jr z, .got_text
	ld de, .PhoneText
.got_text
	hlcoord 1, 14
	jmp PlaceString

.PPSString: db "PPS@"
.PhoneString: db "Phone@"
.PPSText:
	db   "Call a #mon to"
	next "use a field move.@"
.PhoneText:
	db   "Call the people"
	next "in your phone.@"

PokegearPager_GetDPad:
	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, .up
	ld a, [hl]
	and D_DOWN
	jr nz, .down
	ret

.up
	ld hl, wPokegearPagerCursorPosition
	ld a, [hl]
	and a
	jr z, .scroll_page_up
	dec [hl]
	jr .done_joypad_same_page

.scroll_page_up
	ld hl, wPokegearPagerScrollPosition
	ld a, [hl]
	and a
	ret z
	dec [hl]
	jr .done_joypad_update_page

.down
	ld hl, wPokegearPagerCursorPosition
	ld a, [hl]
	cp PHONE_DISPLAY_HEIGHT - 1
	jr nc, .scroll_page_down
	inc [hl]
	jr .done_joypad_same_page

.scroll_page_down
	ld hl, wPokegearPagerScrollPosition
	ld a, [hl]
	cp NUM_PAGER_ROWS - PHONE_DISPLAY_HEIGHT
	ret nc
	inc [hl]
	jr .done_joypad_update_page

.done_joypad_same_page
	xor a
	ldh [hBGMapMode], a
	call PokegearPhone_UpdateCursor ; the cursor variable is shared
	call PokegearPager_PrintDescription
	jmp WaitBGMap

.done_joypad_update_page
	xor a
	ldh [hBGMapMode], a
	call PokegearPager_UpdateDisplayList
	call PokegearPager_UpdateRowIcons
	call PokegearPager_PrintDescription
	jmp WaitBGMap

PokegearPager_PrintDescription:
; Show the item description of the selected Call in the text box.
	hlcoord 1, 13
	lb bc, 4, 18
	call ClearBox
	ld a, [wPokegearPagerScrollPosition]
	ld hl, wPokegearPagerCursorPosition
	add [hl]
	ld e, a ; e = row
	call PokegearPager_IsRowUnlocked
	ret c ; still locked
	ld d, 0
	ld hl, PagerCallDescriptions
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 14
	jmp PlaceString

PokegearPager_IsRowUnlocked:
; e = row. Returns nc if that row's Call is unlocked. Keeps e.
	push de
	ld d, 0
	ld hl, PagerRowFlags
	add hl, de
	ld l, [hl]
	ld h, 0
	ld de, ENGINE_PAGER_CUT
	add hl, de
	ld d, h
	ld e, l
	farcall CheckEngineFlag
	pop de
	ret

PokegearPager_UpdateDisplayList:
	hlcoord 1, 3
	ld b, PHONE_DISPLAY_HEIGHT * 2 + 1
	ld a, " "
.clear_row
	ld c, SCREEN_WIDTH - 2
.clear_col
	ld [hli], a
	dec c
	jr nz, .clear_col
	inc hl
	inc hl
	dec b
	jr nz, .clear_row
	xor a
	ld [wPokegearPagerLoadNameBuffer], a
.loop
	ld a, [wPokegearPagerScrollPosition]
	ld hl, wPokegearPagerLoadNameBuffer
	add [hl]
	ld e, a ; e = row
	call PokegearPager_IsRowUnlocked
	jr c, .locked
	ld hl, PagerCardNames
	ld a, e
	call GetNthString
	jr .got_name

.locked
	ld hl, PagerMissingName
.got_name
	ld d, h
	ld e, l
	hlcoord 5, 4
	ld a, [wPokegearPagerLoadNameBuffer]
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	call PlaceString
	ld hl, wPokegearPagerLoadNameBuffer
	inc [hl]
	ld a, [hl]
	cp PHONE_DISPLAY_HEIGHT
	jr c, .loop
	jmp PokegearPhone_UpdateCursor ; the cursor variable is shared

PokegearPager_InitRowSprites:
; One sprite per visible row (the list scrolls, so the icons are reloaded
; into the same four slots). The first sprite is the mode arrow, which takes
; OAM slots 0-3; row sprites take 4 slots each from slot 4.
	xor a
.loop
	push af
	swap a ; row * 16
	add 52
	ld d, a
	ld e, 3 * 8 + 8
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	pop af
	push af
	add a
	add a
	add a
	add $20 ; the row's 8 icon tiles
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], a
	pop af
	inc a
	cp PHONE_DISPLAY_HEIGHT
	jr c, .loop
	; fallthrough

PokegearPager_UpdateRowIcons:
; Load the icon of each visible row and show its sprite, or hide the sprite
; if the Call is still locked.
	xor a
	ld [wPokegearPagerLoadNameBuffer], a
.loop
	ld a, [wPokegearPagerLoadNameBuffer]
	ld hl, wSpriteAnim2
	ld bc, SPRITEANIMSTRUCT_LENGTH
	call AddNTimes
	ld bc, SPRITEANIMSTRUCT_YCOORD
	add hl, bc
	push hl ; hl = the sprite's y coordinate
	ld a, [wPokegearPagerScrollPosition]
	ld hl, wPokegearPagerLoadNameBuffer
	add [hl]
	ld e, a ; e = row
	call PokegearPager_IsRowUnlocked
	jr c, .hide
	ld d, 0
	ld hl, PagerCardIconSpecies
	add hl, de
	ld a, [hl]
IF DEF(DYNAMIC_SPECIES)
	static_to_live SPECIES_OWNER_FIELD
	jr c, .hide
ENDC
	ld [wTempIconSpecies], a
	ld a, [wPokegearPagerLoadNameBuffer]
	push af
	add a
	add a
	add a
	add $20
	ld e, a ; VRAM tile
	pop af
	push af
	add a
	add a
	add 4
	ld d, a ; first OAM slot
	farcall LoadPagerMonIcon
	pop af
	swap a
	add 52
	jr .set_y

.hide
	xor a ; y = 0 is off screen
.set_y
	pop hl
	ld [hl], a
	ld hl, wPokegearPagerLoadNameBuffer
	inc [hl]
	ld a, [hl]
	cp PHONE_DISPLAY_HEIGHT
	jr c, .loop
	ret

PokegearPager_LogoPals:
; The PPS logo's tiles ($62-$6e) use BG palette 6.
	decoord 10, 1, wAttrmap
	ld b, 2
.row
	ld c, 8
	ld a, 6
.col
	ld [de], a
	inc de
	dec c
	jr nz, .col
	ld a, e
	add SCREEN_WIDTH - 8
	ld e, a
	jr nc, .next_row
	inc d
.next_row
	dec b
	jr nz, .row
	ret

Pokegear_SwitchPage:
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ld a, c
	ld [wJumptableIndex], a
	ld a, b
	ld [wPokegearCard], a
	; fallthrough

DeleteSpriteAnimStruct2ToEnd:
	ld hl, wSpriteAnim2
	ld bc, wSpriteAnimationStructsEnd - wSpriteAnim2
	xor a
	call ByteFill
	ld a, 2
	ld [wSpriteAnimCount], a
	ret

ExitPokegearRadio_HandleMusic:
	ld a, [wPokegearRadioMusicPlaying]
	cp RESTART_MAP_MUSIC
	jr z, .restart_map_music
	cp ENTER_MAP_MUSIC
	call z, PlayMapMusicBike
	xor a
	ld [wPokegearRadioMusicPlaying], a
	ret

.restart_map_music
	call RestartMapMusic
	xor a
	ld [wPokegearRadioMusicPlaying], a
	ret

Pokegear_LoadTilemapRLE:
	; Format: repeat count, tile ID
	; Terminated with -1
	hlcoord 0, 0
.loop
	ld a, [de]
	cp -1
	ret z
	ld b, a
	inc de
	ld a, [de]
	ld c, a
	inc de
	ld a, b
.load
	ld [hli], a
	dec c
	jr nz, .load
	jr .loop

PokegearAskWhoCallText:
	text_far _PokegearAskWhoCallText
	text_end

PokegearPressButtonText:
	text_far _PokegearPressButtonText
	text_end

PokegearAskDeleteText:
	text_far _PokegearAskDeleteText
	text_end

PokegearSpritesGFX:
INCBIN "gfx/pokegear/pokegear_sprites.2bpp.lz"

RadioTilemapRLE:
INCBIN "gfx/pokegear/radio.tilemap.rle"
PhoneTilemapRLE:
INCBIN "gfx/pokegear/phone.tilemap.rle"
ClockTilemapRLE:
INCBIN "gfx/pokegear/clock.tilemap.rle"
PagerTilemapRLE:
INCBIN "gfx/pokegear/pager.tilemap.rle"

_UpdateRadioStation:
	jr UpdateRadioStation

; called from engine/gfx/sprite_anims.asm

AnimateTuningKnob:
	push bc
	call .TuningKnob
	pop bc
	ld a, [wRadioTuningKnob]
	ld hl, SPRITEANIMSTRUCT_XOFFSET
	add hl, bc
	ld [hl], a
	ret

.TuningKnob:
	ld hl, hJoyLast
	ld a, [hl]
	and D_DOWN
	jr nz, .down
	ld a, [hl]
	and D_UP
	jr nz, .up
	ret

.down
	ld hl, wRadioTuningKnob
	ld a, [hl]
	and a
	ret z
	dec [hl]
	dec [hl]
	jr .update

.up
	ld hl, wRadioTuningKnob
	ld a, [hl]
	cp 80
	ret nc
	inc [hl]
	inc [hl]
.update
UpdateRadioStation:
	ld hl, wRadioTuningKnob
	ld d, [hl]
	ld hl, RadioChannels
.loop
	ld a, [hli]
	cp -1
	jr z, NoRadioStation
	cp d
	jr z, .foundstation
	inc hl
	inc hl
	jr .loop

.foundstation
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, .returnafterstation
	push de
	jp hl

.returnafterstation
	ld a, [wPokegearRadioChannelBank]
	and a
	ret z
	xor a
	ldh [hBGMapMode], a
	hlcoord 2, 9
	call PlaceString
	ld a, $1
	ldh [hBGMapMode], a
	ret

RadioChannels:
; entries correspond to constants/radio_constants.asm
; frequency value given here = 4 × ingame_frequency − 2
	dbw 0,  .BuenasPassword         ; 00.5
	dbw 16, .PKMNTalkAndPokedexShow ; 04.5
	dbw 28, .PokemonMusic           ; 07.5
	dbw 32, .LuckyChannel           ; 08.5
	dbw 52, .RuinsOfAlphRadio       ; 13.5
	dbw 58, .NationalPark           ; 15.0
	dbw 80, .EvolutionRadio         ; 20.5
	db -1

.PKMNTalkAndPokedexShow:
; Pokédex Show in the morning
; Oak's Pokémon Talk in the afternoon and evening
	ld a, [wTimeOfDay]
	and a
	jr z, LoadStation_PokedexShow
	jr LoadStation_OaksPokemonTalk

.PokemonMusic:
	jr LoadStation_PokemonMusic

.LuckyChannel:
	jr LoadStation_LuckyChannel

.BuenasPassword:
	jmp LoadStation_BuenasPassword

.RuinsOfAlphRadio:
	ld a, [wPokegearMapPlayerIconLandmark]
	cp LANDMARK_RUINS_OF_ALPH
	jr nz, NoRadioStation
	jmp LoadStation_UnownRadio

.NationalPark:
	jmp LoadStation_NationalPark

.EvolutionRadio:
; This station airs in the Lake of Rage area when Team Rocket is still in Mahogany.
	ld a, [wStatusFlags]
	bit STATUSFLAGS_ROCKET_SIGNAL_F, a
	jr z, NoRadioStation
	ld a, [wPokegearMapPlayerIconLandmark]
	cp LANDMARK_MAHOGANY_TOWN
	jr z, .ok
	cp LANDMARK_ROUTE_15
	jr z, .ok
	cp LANDMARK_LAKE_OF_RAGE
	jr nz, NoRadioStation
.ok
	jmp LoadStation_EvolutionRadio

NoRadioStation:
	call NoRadioMusic
	call NoRadioName
; no radio channel
	xor a
	ld [wPokegearRadioChannelBank], a
	ld [wPokegearRadioChannelAddr], a
	ld [wPokegearRadioChannelAddr + 1], a
	ld a, $1
	ldh [hBGMapMode], a
	ret

LoadStation_OaksPokemonTalk:
	xor a ; OAKS_POKEMON_TALK
	ld [wCurRadioLine], a
	ld [wNumRadioLinesPrinted], a
	ld a, BANK(PlayRadioShow)
	ld hl, PlayRadioShow
	call Radio_BackUpFarCallParams
	ld de, OaksPKMNTalkName
	ret

LoadStation_PokedexShow:
	ld a, POKEDEX_SHOW
	ld [wCurRadioLine], a
	xor a
	ld [wNumRadioLinesPrinted], a
	ld a, BANK(PlayRadioShow)
	ld hl, PlayRadioShow
	call Radio_BackUpFarCallParams
	ld de, PokedexShowName
	ret

LoadStation_PokemonMusic:
	ld a, POKEMON_MUSIC
	ld [wCurRadioLine], a
	xor a
	ld [wNumRadioLinesPrinted], a
	ld a, BANK(PlayRadioShow)
	ld hl, PlayRadioShow
	call Radio_BackUpFarCallParams
	ld de, PokemonMusicName
	ret

LoadStation_LuckyChannel:
	ld a, CASINO_BEATS
	ld [wCurRadioLine], a
	xor a
	ld [wNumRadioLinesPrinted], a
	ld a, BANK(PlayRadioShow)
	ld hl, PlayRadioShow
	call Radio_BackUpFarCallParams
	ld de, CasinoBeatslName
	ret

LoadStation_BuenasPassword:
	ld a, BUENAS_PASSWORD
	ld [wCurRadioLine], a
	xor a
	ld [wNumRadioLinesPrinted], a
	ld a, BANK(PlayRadioShow)
	ld hl, PlayRadioShow
	call Radio_BackUpFarCallParams
	ld de, NotBuenasPasswordName
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_ROCKETS_IN_RADIO_TOWER_F, a
	ret z
	ld de, BuenasPasswordName
	ret

BuenasPasswordName:    db "Buena's Password@"
NotBuenasPasswordName: db "@"

LoadStation_UnownRadio:
	ld a, UNOWN_RADIO
	ld [wCurRadioLine], a
	xor a
	ld [wNumRadioLinesPrinted], a
	ld a, BANK(PlayRadioShow)
	ld hl, PlayRadioShow
	call Radio_BackUpFarCallParams
	ld de, UnownStationName
	ret

LoadStation_NationalPark:
	ld a, NATIONAL_PARK_RADIO
	ld [wCurRadioLine], a
	xor a
	ld [wNumRadioLinesPrinted], a
	ld a, BANK(PlayRadioShow)
	ld hl, PlayRadioShow
	call Radio_BackUpFarCallParams
	ld de, NationalParkRadioName
	ret

LoadStation_EvolutionRadio:
	ld a, EVOLUTION_RADIO
	ld [wCurRadioLine], a
	xor a
	ld [wNumRadioLinesPrinted], a
	ld a, BANK(PlayRadioShow)
	ld hl, PlayRadioShow
	call Radio_BackUpFarCallParams
	ld de, UnownStationName
	ret

RadioMusicRestartDE:
	push de
	ld a, e
	ld [wPokegearRadioMusicPlaying], a
	ld e, MUSIC_NONE
	call PlayMusic
	pop de
	ld a, e
	ld [wMapMusic], a
	jmp PlayMusic

RadioMusicRestartPokemonChannel:
	push de
	ld a, RESTART_MAP_MUSIC
	ld [wPokegearRadioMusicPlaying], a
	ld e, MUSIC_NONE
	call PlayMusic
	pop de
	ld e, MUSIC_POKEMON_CHANNEL
	jmp PlayMusic

Radio_BackUpFarCallParams:
	ld [wPokegearRadioChannelBank], a
	ld a, l
	ld [wPokegearRadioChannelAddr], a
	ld a, h
	ld [wPokegearRadioChannelAddr + 1], a
	ret

NoRadioMusic:
	ld e, MUSIC_NONE
	call PlayMusic
	ld a, ENTER_MAP_MUSIC
	ld [wPokegearRadioMusicPlaying], a
	ret

NoRadioName:
	xor a
	ldh [hBGMapMode], a
	hlcoord 1, 8
	lb bc, 3, 18
	call ClearBox
	hlcoord 0, 12
	lb bc, 4, 18
	jmp Textbox

OaksPKMNTalkName:     db "Oak's <PK><MN> Talk@"
PokedexShowName:      db "#dex Show@"
PokemonMusicName:     db "#mon Music@"
CasinoBeatslName:     db "Casino Beats@"
UnownStationName:     db "?????@"
NationalParkRadioName: db "National Park@"

_TownMap:
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]

	ldh a, [hInMenu]
	push af
	ld a, $1
	ldh [hInMenu], a

	ld a, [wStateFlags]
	push af
	xor a
	ld [wStateFlags], a

	call ClearTilemap
	call ClearSprites
	call DisableLCD
	call Pokegear_LoadGFX
	farcall ClearSpriteAnims
	ld a, 8
	call SkipMusic
	ld a, LCDC_DEFAULT
	ldh [rLCDC], a
	call TownMap_GetCurrentLandmark
	ld [wTownMapPlayerIconLandmark], a
	ld [wTownMapCursorLandmark], a
	xor a
	ldh [hBGMapMode], a
	call .InitTilemap
	call WaitBGMap2
	ld a, [wTownMapPlayerIconLandmark]
	call PokegearMap_InitPlayerIcon
	ld a, [wTownMapCursorLandmark]
	call PokegearMap_InitCursor
	ld a, c
	ld [wTownMapCursorObjectPointer], a
	ld a, b
	ld [wTownMapCursorObjectPointer + 1], a
	ld b, SCGB_POKEGEAR_PALS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	ldh a, [hCGB]
	and a
	jr z, .dmg
	ld a, %11100100
	call DmgToCgbObjPal0
	call DelayFrame

.dmg
	lb de, NUM_LANDMARKS - 1, 1
	call .loop

	pop af
	ld [wStateFlags], a
	pop af
	ldh [hInMenu], a
	pop af
	ld [wOptions], a
	ret

.loop
	call JoyTextDelay
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	ret nz

	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, .pressed_up

	ld a, [hl]
	and D_DOWN
	jr nz, .pressed_down
.loop2
	push de
	farcall PlaySpriteAnimations
	pop de
	call DelayFrame
	jr .loop

.pressed_up
	ld hl, wTownMapCursorLandmark
	ld a, [hl]
	cp d
	jr c, .okay
	ld a, e
	dec a
	ld [hl], a

.okay
	inc [hl]
	jr .next

.pressed_down
	ld hl, wTownMapCursorLandmark
	ld a, [hl]
	cp e
	jr nz, .okay2
	ld a, d
	inc a
	ld [hl], a

.okay2
	dec [hl]

.next
	push de
	ld a, [wTownMapCursorLandmark]
	call PokegearMap_UpdateLandmarkName
	ld a, [wTownMapCursorObjectPointer]
	ld c, a
	ld a, [wTownMapCursorObjectPointer + 1]
	ld b, a
	ld a, [wTownMapCursorLandmark]
	call PokegearMap_UpdateCursorPosition
	pop de
	jr .loop2

.InitTilemap:
	call PokegearMap
	ld a, $07
	ld bc, 6
	hlcoord 1, 0
	call ByteFill
	hlcoord 0, 0
	ld [hl], $06
	hlcoord 7, 0
	ld [hl], $17
	hlcoord 7, 1
	ld [hl], $16
	hlcoord 7, 2
	ld [hl], $26
	ld a, $07
	ld bc, NAME_LENGTH
	hlcoord 8, 2
	call ByteFill
	hlcoord 19, 2
	ld [hl], $17
	ld a, [wTownMapCursorLandmark]
	call PokegearMap_UpdateLandmarkName
	jmp TownMapPals

PlayRadio:
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	call .PlayStation
	ld c, 100
	call DelayFrames
.loop
	call JoyTextDelay
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	jr nz, .stop
	ld a, [wPokegearRadioChannelAddr]
	ld l, a
	ld a, [wPokegearRadioChannelAddr + 1]
	ld h, a
	ld a, [wPokegearRadioChannelBank]
	and a
	jr z, .zero
	rst FarCall
.zero
	call DelayFrame
	jr .loop

.stop
	pop af
	ld [wOptions], a
	jmp ExitPokegearRadio_HandleMusic

.PlayStation:
	ld a, ENTER_MAP_MUSIC
	ld [wPokegearRadioMusicPlaying], a
	ld hl, PlayRadioStationPointers
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, .jump_return
	push de
	jp hl

.jump_return
	push de
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	hlcoord 1, 14
	ld [hl], "“"
	pop de
	hlcoord 2, 14
	call PlaceString
	ld h, b
	ld l, c
	ld [hl], "”"
	jmp WaitBGMap

PlayRadioStationPointers:
; entries correspond to MAPRADIO_* constants
	table_width 2, PlayRadioStationPointers
	dw LoadStation_PokemonChannel
	dw LoadStation_OaksPokemonTalk
	dw LoadStation_PokedexShow
	dw LoadStation_PokemonMusic
	dw LoadStation_LuckyChannel
	dw LoadStation_UnownRadio
	assert_table_length NUM_MAP_RADIO_STATIONS

LoadStation_PokemonChannel:
	call UpdateTime
	ld a, [wTimeOfDay]
	and a
	jmp z, LoadStation_PokedexShow
	jmp LoadStation_OaksPokemonTalk

PokegearMap:
	call LoadTownMapGFX
	jmp FillJohtoMap

_FlyMap:
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	ld hl, hInMenu
	ld a, [hl]
	push af
	ld [hl], $1
	xor a
	ldh [hBGMapMode], a
	farcall ClearSpriteAnims
	call LoadTownMapGFX
	ld de, FlyMapLabelBorderGFX
	ld hl, vTiles2 tile $30
	lb bc, BANK(FlyMapLabelBorderGFX), 6
	call Request1bpp
	call FlyMap
	ld b, SCGB_POKEGEAR_PALS
	call GetSGBLayout
	call FlyMap_SetMiniPalettes
	call SetDefaultBGPAndOBP
.loop
	call JoyTextDelay
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jr nz, .pressedB
	ld a, [hl]
	and A_BUTTON
	jr nz, .pressedA
	call .HandleDPad
	call GetMapCursorCoordinates
	farcall PlaySpriteAnimations
	call DelayFrame
	jr .loop

.pressedB
	ld a, -1
	jr .exit

.pressedA
	ld a, [wTownMapPlayerIconLandmark]
	ld l, a
	ld h, 0
	add hl, hl
	ld de, Flypoints + 1
	add hl, de
	ld a, [hl]
.exit
	ld [wTownMapPlayerIconLandmark], a
	pop af
	ldh [hInMenu], a
	call ClearBGPalettes
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	xor a ; LOW(vBGMap0)
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap0)
	ldh [hBGMapAddress + 1], a
	ld a, [wTownMapPlayerIconLandmark]
	ld e, a
	ret

.HandleDPad:
	ld a, [wStartFlypoint]
	ld e, a
	ld a, [wEndFlypoint]
	ld d, a
	ld hl, hJoyLast
	ld a, [hl]
	and D_UP
	jr nz, .ScrollNext
	ld a, [hl]
	and D_DOWN
	jr nz, .ScrollPrev
	ret

.ScrollNext:
	ld hl, wTownMapPlayerIconLandmark
	ld a, [hl]
	cp d
	jr nz, .NotAtEndYet
	ld a, e
	dec a
	ld [hl], a
.NotAtEndYet:
	inc [hl]
	call CheckIfVisitedFlypoint
	jr z, .ScrollNext
	jr .Finally

.ScrollPrev:
	ld hl, wTownMapPlayerIconLandmark
	ld a, [hl]
	cp e
	jr nz, .NotAtStartYet
	ld a, d
	inc a
	ld [hl], a
.NotAtStartYet:
	dec [hl]
	call CheckIfVisitedFlypoint
	jr z, .ScrollPrev
.Finally:
	call TownMapBubble
	call WaitBGMap
	xor a
	ldh [hBGMapMode], a
	ret

TownMapBubble:
; Draw the bubble containing the location text in the town map HUD

; Top-left corner
	hlcoord 1, 0
	ld a, $30
	ld [hli], a
; Top row
	ld bc, 16
	ld a, " "
	call ByteFill
; Top-right corner
	ld a, $31
	ld [hl], a
	hlcoord 1, 1

; Middle row
	ld bc, SCREEN_WIDTH - 2
	ld a, " "
	call ByteFill

; Bottom-left corner
	hlcoord 1, 2
	ld a, $32
	ld [hli], a
; Bottom row
	ld bc, 16
	ld a, " "
	call ByteFill
; Bottom-right corner
	ld a, $33
	ld [hl], a

; Print "Where?"
	hlcoord 2, 0
	ld de, .Where
	call PlaceString
; Print the name of the default flypoint
	call .Name
; Up/down arrows
	hlcoord 18, 1
	ld [hl], $34
	ret

.Where:
	db "Where?@"

.Name:
; We need the map location of the default flypoint
	ld a, [wTownMapPlayerIconLandmark]
	ld l, a
	ld h, 0
	add hl, hl ; two bytes per flypoint
	ld de, Flypoints
	add hl, de
	ld e, [hl]
	farcall GetLandmarkName
	hlcoord 2, 1
	ld de, wStringBuffer1
	jmp PlaceString

GetMapCursorCoordinates:
	ld a, [wTownMapPlayerIconLandmark]
	ld l, a
	ld h, 0
	add hl, hl
	ld de, Flypoints
	add hl, de
	ld e, [hl]
	farcall GetLandmarkCoords
	ld a, [wTownMapCursorCoordinates]
	ld c, a
	ld a, [wTownMapCursorCoordinates + 1]
	ld b, a
	ld hl, 4
	add hl, bc
	ld [hl], e
	ld hl, 5
	add hl, bc
	ld [hl], d
; the mask is the next struct
	ld hl, SPRITEANIMSTRUCT_LENGTH + 4
	add hl, bc
	ld [hl], e
	ld hl, SPRITEANIMSTRUCT_LENGTH + 5
	add hl, bc
	ld [hl], d
	ret

CheckIfVisitedFlypoint:
; Check if the flypoint loaded in [hl] has been visited yet.
	push bc
	push de
	push hl
	ld l, [hl]
	ld h, 0
	add hl, hl
	ld de, Flypoints + 1
	add hl, de
	ld c, [hl]
	call HasVisitedSpawn
	pop hl
	pop de
	pop bc
	and a
	ret

HasVisitedSpawn:
; Check if spawn point c has been visited.
	ld hl, wVisitedSpawns
	ld b, CHECK_FLAG
	ld d, 0
	predef SmallFarFlagAction
	ld a, c
	ret

INCLUDE "data/maps/flypoints.asm"

FlyMap:
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
; If we're not in a valid location, i.e. Pokecenter floor 2F,
; the backup map information is used.
	cp LANDMARK_SPECIAL
	jr nz, .got_landmark
	ld a, [wBackupMapGroup]
	ld b, a
	ld a, [wBackupMapNumber]
	ld c, a
	call GetWorldMapLocation
.got_landmark:
	push af
	ld a, FLY_NEW_BARK ; the first one is the default
	ld [wTownMapPlayerIconLandmark], a
	ld [wStartFlypoint], a
	ld a, NUM_FLYPOINTS - 1
	ld [wEndFlypoint], a
	call FillJohtoMap
	call .MapHud
	pop af
	jmp TownMapPlayerIcon

.MapHud:
	call TownMapBubble
	call TownMapPals
	hlbgcoord 0, 0 ; BG Map 0
	call TownMapBGUpdate
	call TownMapMon
	ld a, c
	ld [wTownMapCursorCoordinates], a
	ld a, b
	ld [wTownMapCursorCoordinates + 1], a
	ret

Pokedex_GetArea:
; e: Current landmark
	ld a, [wTownMapPlayerIconLandmark]
	push af
	ld a, [wTownMapCursorLandmark]
	push af
	ld a, e
	ld [wTownMapPlayerIconLandmark], a
	call ClearSprites
	xor a
	ldh [hBGMapMode], a
	ld a, $1
	ldh [hInMenu], a
	ld de, PokedexNestIconGFX
	ld hl, vTiles0 tile $7f
	lb bc, BANK(PokedexNestIconGFX), 1
	call Request2bpp
	call .GetPlayerIcon
	ld hl, vTiles0 tile $78
	ld c, 4
	call Request2bpp
	call LoadTownMapGFX
	call Dex_FillJohtoMap
	call .PlaceString_MonsNest
	call TownMapPals
	hlbgcoord 0, 0
	call TownMapBGUpdate
	ld b, SCGB_POKEGEAR_PALS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	xor a
	ldh [hBGMapMode], a
	call .GetAndPlaceNest
.loop
	call JoyTextDelay
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
 	jr nz, .b
	ldh a, [hJoypadDown]
	and SELECT
	jr nz, .select
	call .BlinkNestIcons
	jr .next

.select
	call .HideNestsShowPlayer
.next
	call DelayFrame
	jr .loop

.b
	call ClearSprites
	pop af
	ld [wTownMapCursorLandmark], a
	pop af
	ld [wTownMapPlayerIconLandmark], a
	ret

.BlinkNestIcons:
	ldh a, [hVBlankCounter]
	ld e, a
	and $f
	ret nz
	ld a, e
	and $10
	jmp z, ClearSprites

.copy_sprites
	hlcoord 0, 0
	ld de, wShadowOAM
	ld bc, wShadowOAMEnd - wShadowOAM
	jmp CopyBytes

.PlaceString_MonsNest:
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	ld a, " "
	call ByteFill
	hlcoord 0, 1
	ld a, $06
	ld [hli], a
	ld bc, SCREEN_WIDTH - 2
	ld a, $07
	call ByteFill
	ld [hl], $17
	call GetPokemonName
	hlcoord 2, 0
	call PlaceString
	ld h, b
	ld l, c
	ld de, .String_SNest
	call PlaceString
; add blurb to let people know they can press select to see current location
 	hlcoord 1, 2
 	ld a, $48 ; part of SELECT >
 	ld [hli], a
 	ld a, $49 ; part of SELECT >
 	ld [hli], a
 	ld a, $4a ; part of SELECT >
 	ld [hli], a
 	ld a, $1d ; custom arrow cap + YOU
 	ld [hli], a ; $78
 	ld [hl], $1e
 
 ;	show player coords
 ;	show player
 ; 	lb de, $28, $34
	ret

.String_SNest:
	db "'s Nest@"

.GetAndPlaceNest:
	farcall FindNest ; load nest landmarks into wTilemap[0,0]
	decoord 0, 0
	ld hl, wShadowOAMSprite00
.nestloop
	ld a, [de]
	and a
	jr z, .done_nest
	push de
	ld e, a
	push hl
	farcall GetLandmarkCoords
	pop hl
	; load into OAM
	ld a, d
	sub 4
	ld [hli], a ; y
	ld a, e
	sub 4
	ld [hli], a ; x
	ld a, $7f ; nest icon
	ld [hli], a ; tile id
	xor a
	ld [hli], a ; attributes
	; next
	pop de
	inc de
	jr .nestloop

.done_nest
	ld hl, wShadowOAM
	decoord 0, 0
	ld bc, wShadowOAMEnd - wShadowOAM
	jmp CopyBytes

.HideNestsShowPlayer:
	ld a, [wTownMapPlayerIconLandmark]
	ld e, a
	farcall GetLandmarkCoords
	ld c, e
	ld b, d
	ld de, .PlayerOAM
	ld hl, wShadowOAMSprite00
.ShowPlayerLoop:
	ld a, [de]
	cp $80
	jr z, .clear_oam
	add b
	ld [hli], a ; y
	inc de
	ld a, [de]
	add c
	ld [hli], a ; x
	inc de
	ld a, [de]
	add $78 ; where the player's sprite is loaded
	ld [hli], a ; tile id
	inc de
	push bc
	ld c, PAL_OW_RED
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .male
	inc c ; PAL_OW_BLUE
.male
	ld a, c
	ld [hli], a ; attributes
	pop bc
	jr .ShowPlayerLoop

.clear_oam
	ld hl, wShadowOAMSprite04
	ld bc, wShadowOAMEnd - wShadowOAMSprite04
	xor a
	jmp ByteFill

.PlayerOAM:
	; y pxl, x pxl, tile offset
	db -1 * 8, -1 * 8, 0 ; top left
 	db -1 * 8,  0 * 8, 1 ; top right
 	db  0 * 8, -1 * 8, 2 ; bottom left
 	db  0 * 8,  0 * 8, 3 ; bottom right
	db $80 ; terminator

.GetPlayerIcon:
	farjp GetPlayerIcon

TownMapBGUpdate:
; Update BG Map tiles and attributes

; BG Map address
	ld a, l
	ldh [hBGMapAddress], a
	ld a, h
	ldh [hBGMapAddress + 1], a
; Only update palettes on CGB
	ldh a, [hCGB]
	and a
	jr z, .tiles
; BG Map mode 2 (palettes)
	ld a, 2
	ldh [hBGMapMode], a
; The BG Map is updated in thirds, so we wait

; 3 frames to update the whole screen's palettes.
	ld c, 3
	call DelayFrames
.tiles
; Update BG Map tiles
	call WaitBGMap
; Turn off BG Map update
	xor a
	ldh [hBGMapMode], a
	ret

FillJohtoMap:
	ld de, JohtoMap
	jr FillTownMap

Dex_FillJohtoMap:
 	ld de, DEX_JohtoMap
	; fallthrough

FillTownMap:
	hlcoord 0, 0
.loop
	ld a, [de]
	cp -1
	ret z
	ld a, [de]
	ld [hli], a
	inc de
	jr .loop

TownMapPals:
; Assign palettes based on tile ids
	hlcoord 0, 0
	decoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
.loop
; Current tile
	ld a, [hli]
	push hl
; The palette map covers tiles $00 to $67; $68 and above use palette 0
	cp $6d
 	jr z, .pal6
 	cp $6e
 	jr z, .pal6
 	cp $6f
 	jr z, .pal6
 	cp $68
	jr nc, .pal0

; The palette data is condensed to nybbles, least-significant first.
	ld hl, .PalMap
	srl a
	jr c, .odd
; Even-numbered tile ids take the bottom nybble...
	add l
	ld l, a
	ld a, h
	adc 0
	ld h, a
	ld a, [hl]
	and PALETTE_MASK
	jr .update

.odd
; ...and odd ids take the top.
	add l
	ld l, a
	ld a, h
	adc 0
	ld h, a
	ld a, [hl]
	swap a
	and PALETTE_MASK
	jr .update

.pal6
 	ld a, $6
 	jr .update
.pal0
	xor a
.update
	pop hl
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

.PalMap:
INCLUDE "gfx/pokegear/town_map_palette_map.asm"

TownMapMon:
; Draw the FlyMon mini at town map location, with its mask behind it.

; Get FlyMon species
	ld a, [wCurPartyMon]
	ld hl, wPartySpecies
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wPidgeotCallFlight]
	and a
	ld a, [hl]
	jr z, .got_species
	ld a, PIDGEOT
	static_to_live SPECIES_OWNER_FIELD

.got_species
	ld [wTempIconSpecies], a
	ld [wCurIcon], a
; Get FlyMon mini and mask
	ld a, MON_DVS
	call GetPartyParamLocation
	ld a, $08 ; starting tile in VRAM
	ld [wCurIconTile], a
	newfarcall GetMiniGFXWithDVs
	ld a, $18
	newfarcall GetMiniMask_a
; Animation: the mini, then the mask behind it
	depixel 0, 0
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], $08
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	push bc
	depixel 0, 0
	ld a, SPRITE_ANIM_OBJ_PARTY_MON
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], $18
	ld hl, SPRITEANIMSTRUCT_ANIM_SEQ_ID
	add hl, bc
	ld [hl], SPRITE_ANIM_FUNC_NULL
	pop bc
	ret

FlyMap_SetMiniPalettes:
; OBJ palette 4 for the mini and 5 (all white) for its mask, and their OAM attributes.
	ld a, [wTempIconSpecies]
	ld [wCurPartySpecies], a
	ld a, MON_DVS
	call GetPartyParamLocation
	ld c, l
	ld b, h
	ld a, [wTempIconSpecies]
	ld e, 4
	newfarcall SetMiniPalette
	ld e, 5
	farcall SetMiniMaskPalette
	ld hl, wShadowOAMSprite00Attributes
	ld de, 4
	ld c, 4
	ld a, 4
.mini
	ld [hl], a
	add hl, de
	dec c
	jr nz, .mini
	ld c, 4
	ld a, 5
.mask
	ld [hl], a
	add hl, de
	dec c
	jr nz, .mask
	ret

TownMapPlayerIcon:
; Draw the player icon at town map location in a
	push af
	farcall GetPlayerIcon
; Standing icon
	ld hl, vTiles0 tile $10
	ld c, 4 ; # tiles
	call Request2bpp
; Walking icon
	ld hl, 12 tiles
	add hl, de
	ld d, h
	ld e, l
	ld hl, vTiles0 tile $14
	ld c, 4 ; # tiles
	ld a, BANK(ChrisSpriteGFX) ; does nothing
	call Request2bpp
; Animation/palette
	depixel 0, 0
	ld b, SPRITE_ANIM_OBJ_RED_WALK ; Male
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .got_gender
	ld b, SPRITE_ANIM_OBJ_BLUE_WALK ; Female
.got_gender
	ld a, b
	call InitSpriteAnimStruct
	ld hl, SPRITEANIMSTRUCT_TILE_ID
	add hl, bc
	ld [hl], $10
	pop af
	ld e, a
	push bc
	farcall GetLandmarkCoords
	pop bc
	ld hl, SPRITEANIMSTRUCT_XCOORD
	add hl, bc
	ld [hl], e
	ld hl, SPRITEANIMSTRUCT_YCOORD
	add hl, bc
	ld [hl], d
	ret

LoadTownMapGFX:
	ld hl, TownMapGFX
	ld de, vTiles2
	lb bc, BANK(TownMapGFX), 48
	jmp DecompressRequest2bpp

JohtoMap:
INCBIN "gfx/pokegear/johto.bin"
DEX_JohtoMap:
INCBIN "gfx/pokegear/dex_johto.bin"
PokedexNestIconGFX:
INCBIN "gfx/pokegear/dexmap_nest_icon.2bpp"
FlyMapLabelBorderGFX:
INCBIN "gfx/pokegear/flymap_label_border.1bpp"

INCLUDE "data/pager_system.asm"
