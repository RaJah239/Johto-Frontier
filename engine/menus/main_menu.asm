	; MainMenuItems indexes
	const_def
	const MAINMENU_NEW_GAME               ; 0
	const MAINMENU_CONTINUE               ; 1
	const MAINMENU_CONTINUE_NO_MUSIC_PLAYER ; 2

	; MainMenu.Strings and MainMenu.Jumptable indexes
	const_def
	const MAINMENUITEM_CONTINUE			; 0
	const MAINMENUITEM_NEW_GAME			; 1
	const MAINMENUITEM_SET_TIME			; 2
	const MAINMENUITEM_OPTIONS			; 3
	const MAINMENUITEM_MUSIC_PLAYER		; 4
	const MAINMENUITEM_ABOUT			; 5

MainMenu:
	farcall DeleteSavedMusic
.loop
	xor a
	ld [wDisableTextAcceleration], a
	call ClearTilemapEtc
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	ld hl, wGameTimerPaused
	res GAME_TIMER_COUNTING_F, [hl]
	call MainMenu_GetWhichMenu
	ld [wWhichIndexSet], a
	call MainMenu_PrintCurrentTimeAndDay
	ld hl, .MenuHeader
	call LoadMenuHeader
	call MainMenuJoypadLoop
	call CloseWindow
	ret c
	call ClearTilemap
	ld a, [wMenuSelection]
	ld hl, .Jumptable
	rst JumpTable
	jr .loop

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, 14, 7
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 0 ; items
	dw MainMenuItems
	dw PlaceMenuStrings
	dw .Strings

.Strings:
; entries correspond to MAINMENUITEM_* constants
	db "Continue@"
	db "New Game@"
	db "Set Time@"
	db "Options@"
	db "Music Player@"
	db "About@"

.Jumptable:
; entries correspond to MAINMENUITEM_* constants
	dw MainMenu_Continue
	dw MainMenu_NewGame
	dw MainMenu_SetTime
	dw MainMenu_Options
	dw MainMenu_MusicPlayer
	dw MainMenu_About

MainMenuItems:
; entries correspond to MAINMENU_* constants

	; MAINMENU_NEW_GAME
	db 3
	db MAINMENUITEM_NEW_GAME
	db MAINMENUITEM_OPTIONS
	db MAINMENUITEM_ABOUT
	db -1

	; MAINMENU_CONTINUE
	db 6
	db MAINMENUITEM_CONTINUE
	db MAINMENUITEM_NEW_GAME
	db MAINMENUITEM_SET_TIME
	db MAINMENUITEM_OPTIONS
	db MAINMENUITEM_MUSIC_PLAYER
	db MAINMENUITEM_ABOUT
	db -1

	; MAINMENU_CONTINUE_NO_MUSIC_PLAYER
	db 5
	db MAINMENUITEM_CONTINUE
	db MAINMENUITEM_NEW_GAME
	db MAINMENUITEM_SET_TIME
	db MAINMENUITEM_OPTIONS
	db MAINMENUITEM_ABOUT
	db -1

MainMenu_GetWhichMenu:
	ld a, [wSaveFileExists]
	and a
	jr nz, .next
	ld a, MAINMENU_NEW_GAME
	ret

.next
	ldh a, [hCGB]
	cp TRUE
	ld a, MUSIC_PLAYER
	ld [wCurItem], a
	ld a, 1
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call CheckItem
	ld a, MAINMENU_CONTINUE
	ret c
	ld a, MAINMENU_CONTINUE_NO_MUSIC_PLAYER
.done
	ret

MainMenuJoypadLoop:
	call SetUpMenu
	call MainMenu_PrintCurrentVersion
.loop
	ld a, [wSaveFileExists]
	and a
	jr z, .get_joypad
	call CheckRTCStatus
	and $80
	jr nz, .get_joypad
	call MainMenu_PrintCurrentTimeAndDay

.get_joypad
	ld a, [w2DMenuFlags1]
	set 5, a
	ld [w2DMenuFlags1], a
	call GetScrollingMenuJoypad
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .b_button
	cp A_BUTTON
	jr nz, .loop

.a_button
	call PlayClickSFX
	and a
	ret

.b_button
	scf
	ret

MainMenu_PrintCurrentVersion:
	lb bc, 2, 3
	ld a, [wSaveFileExists]
	and a
	jr nz, .has_save_file

	; no save file
	hlcoord 15, 14
	call Textbox
	hlcoord 16, 15
	jr .no_save_file

.time_unset_version_number
	; Keep the two-line version box above the unset-time textbox.
	hlcoord 15, 8
	call Textbox
	hlcoord 16, 9
	jr .no_save_file

.has_save_file
	; check if time is unset
	call CheckRTCStatus
	and $80
	jr nz, .time_unset_version_number

	; Keep the two-line version box above the time textbox.
	hlcoord 15, 10
	call Textbox
	hlcoord 16, 11
.no_save_file
	ld de, .VersionString
	jmp PlaceString

.VersionString
	db   "ver"
	feed "{GAME_VERSION}@"

MainMenu_PrintCurrentTimeAndDay:
	ld a, [wSaveFileExists]
	and a
	ret z
	xor a
	ldh [hBGMapMode], a
	call .PlaceBox
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	call .PlaceTime
	pop af
	ld [wOptions], a
	ld a, $1
	ldh [hBGMapMode], a
	ret

.PlaceBox:
	call CheckRTCStatus
	and %10000000 ; Day count exceeded 16383
	jr nz, .TimeFail
	hlcoord 0, 14
	lb bc, 2, 18
	jmp Textbox

.TimeFail:
	jmp SpeechTextbox

.PlaceTime:
	ld a, [wSaveFileExists]
	and a
	ret z
	call CheckRTCStatus
	and $80
	jr nz, .PrintSetTime
	call UpdateTime

	; day
	call GetWeekday
	ld b, a
	decoord 1, 15
	call .PrintDayOfWeek

    ; hour
    decoord 4, 16
	ldh a, [hHours]
	ld c, a
    farcall PrintHour

    ; minute(s)
    ld [hl], ":"
	inc hl
	ld de, hMinutes
	lb bc, PRINTNUM_LEADINGZEROS | 1, 2
	call PrintNum
    ; second
    ld [hl], ":"
	inc hl
	ld de, hSeconds
	lb bc, PRINTNUM_LEADINGZEROS | 1, 2
	jmp PrintNum

.PrintSetTime:
	hlcoord 1, 14
	ld de, .SetTimeString
	jmp PlaceString

.SetTimeString:
	db "Select Continue to"
	next "set the time.@"

.PrintDayOfWeek:
	push de
	ld hl, .Days
	ld a, b
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	call PlaceString
	ld h, b
	ld l, c
	ld de, .Day
	jmp PlaceString

.Days:
	db "Sun@"
	db "Mon@"
	db "Tues@"
	db "Wednes@"
	db "Thurs@"
	db "Fri@"
	db "Satur@"
.Day:
	db "day@"

ClearTilemapEtc:
	xor a
	ldh [hMapAnims], a
	call ClearTilemap
	call LoadFontsExtra
	call LoadStandardFont
	jmp ClearWindowData

MainMenu_NewGame:
	farjp NewGame
MainMenu_Options:
	farjp Option
MainMenu_MusicPlayer:
	farjp MusicPlayerFromMainMenu
MainMenu_Continue:
	farjp Continue
MainMenu_SetTime:
	farjp _SetTime
MainMenu_About:
	farjp AboutSpeech
