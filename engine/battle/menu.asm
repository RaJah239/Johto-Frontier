LoadBattleMenu:
	ld a, [wBattleMode]
	dec a
	ld hl, BattleMenuHeaderTrainer
	jr nz, .trainer
	ld hl, BattleMenuHeaderWild
	; fallthrough

.trainer
	call LoadMenuHeader
	ld a, [wBattleMenuCursorPosition]
	ld [wMenuCursorPosition], a
	call InterpretBattleMenu
	ld a, [wMenuCursorPosition]
	ld [wBattleMenuCursorPosition], a
	jmp ExitMenu

OpenTrainerBattleMenu:
; Draw the menu and return: the AI thinks while VBlank handles the cursor.
	ld hl, BattleMenuHeaderTrainer
	call LoadMenuHeader
	ld a, [wBattleMenuCursorPosition]
	ld [wMenuCursorPosition], a
	ld a, BANK(BattleMenuHeaderTrainer)
	ld [wMenuData_2DMenuItemStringsBank], a
	farjp _OpenBattleMenu

ResumeTrainerBattleMenu:
; The AI is done: LoadBattleMenu from here on, with the menu already open.
; If Fight opened the move list meanwhile, that is the choice.
	di ; (until VBlank has let go of the menu)
	ld a, [wBattleMenuThinking]
	bit BATTLE_MENU_LIST_F, a
	jr nz, .move_list
	xor a
	ld [wBattleMenuList], a
	farcall _ResumeBattleMenu
	jr CommonBattleMenu.picked

.move_list
	farcall MoveListThinkingDone
	ld a, 1 ; Fight
	ld [wBattleMenuCursorPosition], a
	jmp ExitMenu

SafariBattleMenu:
	ld hl, SafariBattleMenuHeader
	call LoadMenuHeader
	jr CommonBattleMenu

ContestBattleMenu:
	ld hl, ContestBattleMenuHeader
	call LoadMenuHeader
	; fallthrough

CommonBattleMenu:
	ld a, [wBattleMenuCursorPosition]
	ld [wMenuCursorPosition], a
	call InterpretBattleMenu
.picked
	ld a, [wMenuCursorPosition]
	ld [wBattleMenuCursorPosition], a
	jmp ExitMenu

BattleMenuHeaderWild:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 12, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_DISABLE_B ; flags
	dn 2, 2 ; rows, columns
	db 6 ; spacing
	dba .Text
	dbw BANK(@), NULL

.Text:
	db "Fight@"
	db "Pack@"
	db "<PKMN>@"
	db "Run@"

BattleMenuHeaderTrainer:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 12, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_DISABLE_B ; flags
	dn 2, 2 ; rows, columns
	db 6 ; spacing
	dba .Text
	dbw BANK(@), NULL

.Text:
	db "Fight@"
	db "Quit@"
	db "<PKMN>@"
	db "Info@"

ContestBattleMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 4, 12, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_DISABLE_B ; flags
	dn 2, 2 ; rows, columns
	db 6 ; spacing
	dba .Text
	dba .PrintParkBallsRemaining

.Text:
	db "Fight@"
	db "Ball×@"
	db "<PKMN>@"
	db "Run@"

.PrintParkBallsRemaining:
	hlcoord 17, 14
	ld de, wParkBallsRemaining
	lb bc, PRINTNUM_LEADINGZEROS | 1, 2
	jmp PrintNum

SafariBattleMenuHeader:
; the cursor positions SafariBattleTurn's BattleMenu reads: 1 Bait, 2 Ball,
; 3 Rock, 4 Run
	db MENU_BACKUP_TILES ; flags
	menu_coords 4, 12, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_DISABLE_B ; flags
	dn 2, 2 ; rows, columns
	db 6 ; spacing
	dba .Text
	dba ContestBattleMenuHeader.PrintParkBallsRemaining
	assert wSafariBallsRemaining == wParkBallsRemaining

.Text:
	db "Bait@"
	db "Ball×@"
	db "Rock@"
	db "Run@"
