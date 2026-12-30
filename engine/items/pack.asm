; Pack.Jumptable and BattlePack.Jumptable indexes
	const_def
	const PACKSTATE_INITGFX            ;  0
	const PACKSTATE_INITITEMSPOCKET    ;  1
	const PACKSTATE_ITEMSPOCKETMENU    ;  2
	const PACKSTATE_INITBALLSPOCKET    ;  3
	const PACKSTATE_BALLSPOCKETMENU    ;  4
	const PACKSTATE_INITKEYITEMSPOCKET ;  5
	const PACKSTATE_KEYITEMSPOCKETMENU ;  6
	const PACKSTATE_INITTMHMPOCKET     ;  7
	const PACKSTATE_TMHMPOCKETMENU     ;  8
	const PACKSTATE_INITFRUITPOCKET    ;  9
	const PACKSTATE_FRUITPOCKETMENU    ; 10
	const PACKSTATE_INITBATTLEPOCKET   ; 11
	const PACKSTATE_BATTLEPOCKETMENU   ; 12
	const PACKSTATE_QUITNOSCRIPT       ; 13
	const PACKSTATE_QUITRUNSCRIPT      ; 14

Pack:
	ld hl, wOptions
	set NO_TEXT_SCROLL, [hl]
	call InitPackBuffers
.loop
	ld a, [wJumptableIndex]
	bit 7, a
	jr nz, .done
	call .RunJumptable
	jr .loop

.done
	ld a, [wCurPocket]
	ld [wLastPocket], a
	ld hl, wOptions
	res NO_TEXT_SCROLL, [hl]
	ret

.RunJumptable:
	ld a, [wJumptableIndex]
	ld hl, .Jumptable
	call Pack_GetJumptablePointer
	jp hl

.Jumptable:
; entries correspond to PACKSTATE_* constants
	dw .InitGFX            ;  0
	dw .InitItemsPocket    ;  1
	dw .ItemsPocketMenu    ;  2
	dw .InitBallsPocket    ;  3
	dw .BallsPocketMenu    ;  4
	dw .InitKeyItemsPocket ;  5
	dw .KeyItemsPocketMenu ;  6
	dw .InitTMHMPocket     ;  7
	dw .TMHMPocketMenu     ;  8
	dw .InitFruitPocket    ;  9
	dw .FruitPocketMenu    ; 10
	dw .InitBattlePocket   ; 11
	dw .BattlePocketMenu   ; 12
	dw Pack_QuitNoScript   ; 13
	dw Pack_QuitRunScript  ; 14

.InitGFX:
	xor a
	ldh [hBGMapMode], a
	call Pack_InitGFX
	ld a, [wPackJumptableIndex]
	ld [wJumptableIndex], a
	jmp Pack_InitColors

.InitItemsPocket:
	xor a ; ITEM_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.ItemsPocketMenu:
	ld hl, ItemsPocketMenuHeader
	call CopyMenuHeader
	ld a, [wItemsPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wItemsPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wItemsPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wItemsPocketCursor], a
	lb bc, PACKSTATE_INITBATTLEPOCKET, PACKSTATE_INITFRUITPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	jmp .ItemBallsKey_LoadSubmenu

.InitKeyItemsPocket:
	ld a, KEY_ITEM_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.KeyItemsPocketMenu:
	ld hl, KeyItemsPocketMenuHeader
	call CopyMenuHeader
	ld a, [wKeyItemsPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wKeyItemsPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wKeyItemsPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wKeyItemsPocketCursor], a
	lb bc, PACKSTATE_INITFRUITPOCKET, PACKSTATE_INITBALLSPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	jmp .ItemBallsKey_LoadSubmenu

.InitTMHMPocket:
	ld a, TM_HM_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	xor a
	ldh [hBGMapMode], a
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.TMHMPocketMenu:
	farcall TMHMPocket
	lb bc, PACKSTATE_INITBALLSPOCKET, PACKSTATE_INITBATTLEPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	farcall AskTeachTMHM
	ret c
	farcall ChooseMonToLearnTMHM
	jr c, .declined
	ld hl, wOptions
	ld a, [hl]
	push af
	res NO_TEXT_SCROLL, [hl]
	farcall TeachTMHM
	pop af
	ld [wOptions], a
.declined
	xor a
	ldh [hBGMapMode], a
	call Pack_InitGFX
	call WaitBGMap_DrawPackGFX
	jmp Pack_InitColors

.InitBallsPocket:
	ld a, BALL_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.BallsPocketMenu:
	ld hl, BallsPocketMenuHeader
	call CopyMenuHeader
	ld a, [wBallsPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wBallsPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wBallsPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wBallsPocketCursor], a
	lb bc, PACKSTATE_INITKEYITEMSPOCKET, PACKSTATE_INITTMHMPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	jr .ItemBallsKey_LoadSubmenu

.InitFruitPocket:
	ld a, FRUIT_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.FruitPocketMenu:
	ld hl, FruitPocketMenuHeader
	call CopyMenuHeader
	ld a, [wFruitPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wFruitPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wFruitPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wFruitPocketCursor], a
	lb bc, PACKSTATE_INITITEMSPOCKET, PACKSTATE_INITKEYITEMSPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	jr .ItemBallsKey_LoadSubmenu
	
.InitBattlePocket:
	ld a, BATTLE_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.BattlePocketMenu:
	ld hl, BattlePocketMenuHeader
	call CopyMenuHeader
	ld a, [wBattlePocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wBattlePocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wBattlePocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wBattlePocketCursor], a
	lb bc, PACKSTATE_INITTMHMPOCKET, PACKSTATE_INITITEMSPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	; fallthrough

.ItemBallsKey_LoadSubmenu:
	farcall _CheckTossableItem
	ld a, [wItemAttributeValue]
	and a
	jr nz, .tossable
	farcall CheckSelectableItem
	ld a, [wItemAttributeValue]
	and a
	jr nz, .selectable
	farcall CheckItemMenu
	ld a, [wItemAttributeValue]
	and a
	jr nz, .usable
	jr .unusable

.selectable
	farcall CheckItemMenu
	ld a, [wItemAttributeValue]
	and a
	jr nz, .selectable_usable
	jr .selectable_unusable

.tossable
	farcall CheckSelectableItem
	ld a, [wItemAttributeValue]
	and a
	jr nz, .tossable_selectable
	jr .tossable_unselectable

.usable
	ld hl, MenuHeader_UsableKeyItem
	ld de, Jumptable_UseGiveTossRegisterQuit
	jr .build_menu

.selectable_usable
	ld hl, MenuHeader_UsableItem
	ld de, Jumptable_UseGiveTossQuit
	jr .build_menu

.tossable_selectable
	ld hl, MenuHeader_UnusableItem
	ld de, Jumptable_UseQuit
	jr .build_menu

.tossable_unselectable
	ld hl, MenuHeader_UnusableKeyItem
	ld de, Jumptable_UseRegisterQuit
	jr .build_menu

.unusable
	ld hl, MenuHeader_HoldableKeyItem
	ld de, Jumptable_GiveTossRegisterQuit
	jr .build_menu

.selectable_unusable
	ld hl, MenuHeader_HoldableItem
	ld de, Jumptable_GiveTossQuit
.build_menu
	push de
	call LoadMenuHeader
	call VerticalMenu
	call ExitMenu
	pop hl
	ret c
	ld a, [wMenuCursorY]
	dec a
	call Pack_GetJumptablePointer
	jp hl

MenuHeader_UsableKeyItem:
	db MENU_BACKUP_TILES ; flags
	menu_coords 13, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_NO_TOP_SPACING ; flags
	db 5 ; items
	db "Use@"
	db "Give@"
	db "Toss@"
	db "SEL@"
	db "Quit@"

Jumptable_UseGiveTossRegisterQuit:
	dw UseItem
	dw GiveItem
	dw TossMenu
	dw RegisterItem
	dw QuitItemSubmenu

MenuHeader_UsableItem:
	db MENU_BACKUP_TILES ; flags
	menu_coords 13, 3, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING ; flags
	db 4 ; items
	db "Use@"
	db "Give@"
	db "Toss@"
	db "Quit@"

Jumptable_UseGiveTossQuit:
	dw UseItem
	dw GiveItem
	dw TossMenu
	dw QuitItemSubmenu

MenuHeader_UnusableItem:
	db MENU_BACKUP_TILES ; flags
	menu_coords 13, 7, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING ; flags
	db 2 ; items
	db "Use@"
	db "Quit@"

Jumptable_UseQuit:
	dw UseItem
	dw QuitItemSubmenu

MenuHeader_UnusableKeyItem:
	db MENU_BACKUP_TILES ; flags
	menu_coords 13, 5, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING ; flags
	db 3 ; items
	db "Use@"
	db "SEL@"
	db "Quit@"

Jumptable_UseRegisterQuit:
	dw UseItem
	dw RegisterItem
	dw QuitItemSubmenu

MenuHeader_HoldableKeyItem:
	db MENU_BACKUP_TILES ; flags
	menu_coords 13, 3, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING ; flags
	db 4 ; items
	db "Give@"
	db "Toss@"
	db "SEL@"
	db "Quit@"

Jumptable_GiveTossRegisterQuit:
	dw GiveItem
	dw TossMenu
	dw RegisterItem
	dw QuitItemSubmenu

MenuHeader_HoldableItem:
	db MENU_BACKUP_TILES ; flags
	menu_coords 13, 5, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING ; flags
	db 3 ; items
	db "Give@"
	db "Toss@"
	db "Quit@"

Jumptable_GiveTossQuit:
	dw GiveItem
	dw TossMenu
	dw QuitItemSubmenu

MenuHeader_SortItems:
	db MENU_BACKUP_TILES ; flags
	menu_coords 11, 7, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING ; flags
	db 2 ; items
	db "Custom@"
	db "Alpha@"

UseItem:
	farcall CheckItemMenu
	ld a, [wItemAttributeValue]
	ld hl, .dw
	call JumpTable
	xor a
	ld [wUsingHMItem], a
	ret

.dw
; entries correspond to ITEMMENU_* constants
	dw .Oak     ; ITEMMENU_NOUSE
	dw .Oak
	dw .Oak
	dw .Oak
	dw .Current ; ITEMMENU_CURRENT
	dw .Party   ; ITEMMENU_PARTY
	dw .Field   ; ITEMMENU_CLOSE

.Oak:
	ld a, [wUsingHMItem]
	and a
	ret nz
	ld hl, OakThisIsntTheTimeText
	jmp Pack_PrintTextNoScroll

.Current:
	jmp DoItemEffect

.Party:
	ld a, [wPartyCount]
	and a
	jr z, .NoPokemon
.party_loop
	xor a
	ldh [hItemTargetSelected], a
	; Some effects temporarily replace wCurItem while checking stats.
	ld a, [wCurItem]
	push af
	call DoItemEffect
	pop af
	ld [wCurItem], a
	ldh a, [hItemTargetSelected]
	and a
	jr z, .restore_pack
	ld a, [wItemEffectSucceeded]
	cp 1
	jr nz, .party_loop
	ld a, 1
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call CheckItem
	jr c, .party_loop
.restore_pack
	xor a
	ldh [hBGMapMode], a
	call Pack_InitGFX
	call WaitBGMap_DrawPackGFX
	jmp Pack_InitColors

.NoPokemon:
	ld hl, YouDontHaveAMonText
	jmp Pack_PrintTextNoScroll

.Field:
	ld a, [wCurItem]
	cp PIDGEOT_CALL
	jr nz, .use_field_item
	call GetMapEnvironment
	call CheckOutdoorMap
	jr z, .use_field_item
	xor a
	ld [wItemEffectSucceeded], a
	ld hl, .CantUseHereText
	jmp Pack_PrintTextNoScroll

.CantUseHereText:
	text_far _CantUseItemText
	text_end

.use_field_item
	call DoItemEffect
	ld a, [wItemEffectSucceeded]
	and a
	jr nz, .quit
	ld a, [wCurItem]
	cp PIDGEOT_CALL
	jr nz, .Oak
	; the Fly map replaced the pack's screen: draw the pack again
	xor a
	ldh [hBGMapMode], a
	call Pack_InitGFX
	call WaitBGMap_DrawPackGFX
	call Pack_InitColors
	jmp .Oak

.quit
	ld a, PACKSTATE_QUITRUNSCRIPT
	ld [wJumptableIndex], a
QuitItemSubmenu:
	ret

TossMenu:
	ld hl, AskThrowAwayText
	call Pack_PrintTextNoScroll
	farcall SelectQuantityToToss
	push af
	call ExitMenu
	pop af
	ret c
	call Pack_GetItemName
	ld hl, AskQuantityThrowAwayText
	call MenuTextbox
	call YesNoBox
	push af
	call ExitMenu
	pop af
	ret c
	ld hl, wNumItems
	ld a, [wCurItemQuantity]
	call TossItem
	call Pack_GetItemName
	ld hl, ThrewAwayText
	jmp Pack_PrintTextNoScroll

RegisterItem:
	farcall CheckSelectableItem
	ld a, [wItemAttributeValue]
	and a
	jr nz, .cant_register
	farcall PackRegisterItemWheel ; carry if canceled, z if registered
	ret c
	push af
	call Pack_RedrawRegisteredIcons
	pop af
	ld hl, RegisteredItemText
	jr z, .print_registration
	ld hl, UnregisteredItemText
.print_registration
	push hl
	call Pack_GetItemName
	ld de, SFX_FULL_HEAL
	call WaitPlaySFX
	pop hl
	jmp Pack_PrintTextNoScroll

.cant_register
	ld hl, CantRegisterText
	jmp Pack_PrintTextNoScroll

GiveItem:
	ld a, [wPartyCount]
	and a
	jr z, .NoPokemon
	ld a, [wOptions]
	push af
	res NO_TEXT_SCROLL, a
	ld [wOptions], a
	ld a, PARTYMENUACTION_GIVE_ITEM
	ld [wPartyMenuActionText], a
	call ClearBGPalettes
	farcall LoadPartyMenuGFX
	farcall InitPartyMenuWithCancel
	farcall InitPartyMenuGFX
.loop
	farcall WritePartyMenuTilemap
	farcall PlacePartyMenuText
	call WaitBGMap
	call SetDefaultBGPAndOBP
	farcall PartyMenuSelect
	jr c, .finish
	ld a, [wCurPartySpecies]
	cp EGG
	jr nz, .give
	ld hl, .AnEggCantHoldAnItemText
	call PrintText
	jr .loop

.give
	ld a, [wJumptableIndex]
	push af
	ld a, [wPackJumptableIndex]
	push af
	call GetCurNickname
	ld hl, wStringBuffer1
	ld de, wMonOrItemNameBuffer
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	call TryGiveItemToPartymon
	pop af
	ld [wPackJumptableIndex], a
	pop af
	ld [wJumptableIndex], a
.finish
	pop af
	ld [wOptions], a
	xor a
	ldh [hBGMapMode], a
	call Pack_InitGFX
	call WaitBGMap_DrawPackGFX
	jmp Pack_InitColors

.NoPokemon:
	ld hl, YouDontHaveAMonText
	jmp Pack_PrintTextNoScroll
.AnEggCantHoldAnItemText:
	text_far _AnEggCantHoldAnItemText
	text_end

BattlePack:
	ld hl, wOptions
	set NO_TEXT_SCROLL, [hl]
	call InitPackBuffers
.loop
	ld a, [wJumptableIndex]
	bit 7, a
	jr nz, .end
	call .RunJumptable
	jr .loop

.end
	ld a, [wCurPocket]
	ld [wLastPocket], a
	ld hl, wOptions
	res NO_TEXT_SCROLL, [hl]
	ret

.RunJumptable:
	ld a, [wJumptableIndex]
	ld hl, .Jumptable
	call Pack_GetJumptablePointer
	jp hl

.Jumptable:
; entries correspond to PACKSTATE_* constants
	dw .InitGFX            ;  0
	dw .InitItemsPocket    ;  1
	dw .ItemsPocketMenu    ;  2
	dw .InitBallsPocket    ;  3
	dw .BallsPocketMenu    ;  4
	dw .InitKeyItemsPocket ;  5
	dw .KeyItemsPocketMenu ;  6
	dw .InitTMHMPocket     ;  7
	dw .TMHMPocketMenu     ;  8
	dw .InitFruitPocket    ;  9
	dw .FruitPocketMenu    ; 10
	dw .InitBattlePocket   ; 11
	dw .BattlePocketMenu   ; 12
	dw Pack_QuitNoScript   ; 13
	dw Pack_QuitRunScript  ; 14

.InitGFX:
	xor a
	ldh [hBGMapMode], a
	call Pack_InitGFX
	ld a, [wPackJumptableIndex]
	ld [wJumptableIndex], a
	jmp Pack_InitColors

.InitItemsPocket:
	xor a ; ITEM_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.ItemsPocketMenu:
	ld hl, ItemsPocketMenuHeader
	call CopyMenuHeader
	ld a, [wItemsPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wItemsPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wItemsPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wItemsPocketCursor], a
	lb bc, PACKSTATE_INITBATTLEPOCKET, PACKSTATE_INITFRUITPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	jmp ItemSubmenu

.InitKeyItemsPocket:
	ld a, KEY_ITEM_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.KeyItemsPocketMenu:
	ld hl, KeyItemsPocketMenuHeader
	call CopyMenuHeader
	ld a, [wKeyItemsPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wKeyItemsPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wKeyItemsPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wKeyItemsPocketCursor], a
	lb bc, PACKSTATE_INITFRUITPOCKET, PACKSTATE_INITBALLSPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	jmp ItemSubmenu

.InitTMHMPocket:
	ld a, TM_HM_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	xor a
	ldh [hBGMapMode], a
	call DrawPackGFX_NoWait
	ld hl, PackEmptyText
	call Pack_PrintTextNoScroll
	jmp Pack_JumptableNext

.TMHMPocketMenu:
	farcall TMHMPocket
	lb bc, PACKSTATE_INITBALLSPOCKET, PACKSTATE_INITBATTLEPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	xor a
	jmp TMHMSubmenu

.InitBallsPocket:
	ld a, BALL_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.BallsPocketMenu:
	ld hl, BallsPocketMenuHeader
	call CopyMenuHeader
	ld a, [wBallsPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wBallsPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wBallsPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wBallsPocketCursor], a
	lb bc, PACKSTATE_INITKEYITEMSPOCKET, PACKSTATE_INITTMHMPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	; a wild mon that is underground or flying can't be targeted: Quit only
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE?
	jr nz, ItemSubmenu
	ld a, [wEnemySubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jr z, ItemSubmenu
	xor a
	jr TMHMSubmenu

.InitFruitPocket:
	ld a, FRUIT_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.FruitPocketMenu:
	ld hl, FruitPocketMenuHeader
	call CopyMenuHeader
	ld a, [wFruitPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wFruitPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wFruitPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wFruitPocketCursor], a
	lb bc, PACKSTATE_INITITEMSPOCKET, PACKSTATE_INITKEYITEMSPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	jr ItemSubmenu

.InitBattlePocket:
	ld a, BATTLE_POCKET
	ld [wCurPocket], a
	call ClearPocketList
	call DrawPocketName
	call DrawPackGFX_NoWait
	jmp Pack_JumptableNext

.BattlePocketMenu:
	ld hl, BattlePocketMenuHeader
	call CopyMenuHeader
	ld a, [wBattlePocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wBattlePocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wBattlePocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wBattlePocketCursor], a
	lb bc, PACKSTATE_INITTMHMPOCKET, PACKSTATE_INITITEMSPOCKET ; left then right
	call Pack_InterpretJoypad
	ret c
	; fallthrough

ItemSubmenu:
	farcall CheckItemContext
	ld a, [wItemAttributeValue]
TMHMSubmenu:
	and a
	jr z, .NoUse
	ld hl, .UsableMenuHeader
	ld de, .UsableJumptable
	jr .proceed

.NoUse:
	ld hl, .UnusableMenuHeader
	ld de, .UnusableJumptable
.proceed
	push de
	call LoadMenuHeader
	call VerticalMenu
	call ExitMenu
	pop hl
	ret c
	ld a, [wMenuCursorY]
	dec a
	call Pack_GetJumptablePointer
	jp hl

.UsableMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 13, 7, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .UsableMenuData
	db 1 ; default option

.UsableMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING ; flags
	db 2 ; items
	db "Use@"
	db "Quit@"

.UsableJumptable:
	dw .Use
	dw .Quit

.UnusableMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 13, 9, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .UnusableMenuData
	db 1 ; default option

.UnusableMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING ; flags
	db 1 ; items
	db "Quit@"

.UnusableJumptable:
	dw .Quit

.Use:
	farcall CheckItemContext
	ld a, [wItemAttributeValue]
	ld hl, .ItemFunctionJumptable
	call JumpTable
	ret

.ItemFunctionJumptable:
; entries correspond to ITEMMENU_* constants
	dw .Oak         ; ITEMMENU_NOUSE
	dw .Oak
	dw .Oak
	dw .Oak
	dw .Unused      ; ITEMMENU_CURRENT
	dw .BattleField ; ITEMMENU_PARTY
	dw .BattleOnly  ; ITEMMENU_CLOSE

.Oak:
	ld hl, OakThisIsntTheTimeText
	jmp Pack_PrintTextNoScroll

.Unused:
	call DoItemEffect
	ld a, [wItemEffectSucceeded]
	and a
	jr nz, .ReturnToBattle
	ret

.BattleField:
	call DoItemEffect
	ld a, [wItemEffectSucceeded]
	and a
	jr nz, .quit_run_script
	xor a
	ldh [hBGMapMode], a
	call Pack_InitGFX
	call WaitBGMap_DrawPackGFX
	jmp Pack_InitColors

.ReturnToBattle:
	call ClearBGPalettes
	jr .quit_run_script

.BattleOnly:
	call DoItemEffect
	ld a, [wItemEffectSucceeded]
	and a
	jr z, .Oak
	cp $2
	jr z, .didnt_use_item
.quit_run_script
	ld a, PACKSTATE_QUITRUNSCRIPT
	ld [wJumptableIndex], a
	ret

.didnt_use_item
	xor a
	ld [wItemEffectSucceeded], a
.Quit:
	ret

InitPackBuffers:
	xor a
	ld [wJumptableIndex], a
	; pocket id -> jumptable index
	ld a, [wLastPocket]
	maskbits NUM_POCKETS
	ld [wCurPocket], a
	inc a
	add a
	dec a
	ld [wPackJumptableIndex], a
	xor a ; FALSE
	ld [wPackUsedItem], a
	xor a
	ld [wSwitchItem], a
	ret

DepositSellInitPackBuffers:
	xor a
	ldh [hBGMapMode], a
	ld [wJumptableIndex], a ; PACKSTATE_INITGFX
	ld [wPackJumptableIndex], a ; PACKSTATE_INITGFX
	ld [wCurPocket], a ; ITEM_POCKET
	ld [wPackUsedItem], a
	ld [wSwitchItem], a
	call Pack_InitGFX
	jmp Pack_InitColors

DepositSellPack:
.loop
	call .RunJumptable
	call DepositSellTutorial_InterpretJoypad
	jr c, .loop
	ret

.RunJumptable:
	ld a, [wJumptableIndex]
	ld hl, .Jumptable
	call Pack_GetJumptablePointer
	jp hl

.Jumptable:
; entries correspond to *_POCKET constants
	dw .ItemsPocket
	dw .FruitPocket
	dw .KeyItemsPocket
	dw .BallsPocket
	dw .TMHMPocket
	dw .BattlePocket

.ItemsPocket:
	xor a ; ITEM_POCKET
	call InitPocket
	ld hl, PC_Mart_ItemsPocketMenuHeader
	call CopyMenuHeader
	ld a, [wItemsPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wItemsPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wItemsPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wItemsPocketCursor], a
	ret

.KeyItemsPocket:
	ld a, KEY_ITEM_POCKET
	call InitPocket
	ld hl, PC_Mart_KeyItemsPocketMenuHeader
	call CopyMenuHeader
	ld a, [wKeyItemsPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wKeyItemsPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wKeyItemsPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wKeyItemsPocketCursor], a
	ret

.TMHMPocket:
	ld a, TM_HM_POCKET
	call InitPocket
	call DrawPackGFX_NoWait
	farcall TMHMPocket
	ld a, [wCurItem]
	ld [wCurItem], a
	ret

.BallsPocket:
	ld a, BALL_POCKET
	call InitPocket
	ld hl, PC_Mart_BallsPocketMenuHeader
	call CopyMenuHeader
	ld a, [wBallsPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wBallsPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wBallsPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wBallsPocketCursor], a
	ret

.FruitPocket:
	ld a, FRUIT_POCKET
	call InitPocket
	ld hl, PC_Mart_FruitPocketMenuHeader
	call CopyMenuHeader
	ld a, [wFruitPocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wFruitPocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wFruitPocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wFruitPocketCursor], a
	ret

.BattlePocket:
	ld a, BATTLE_POCKET
	call InitPocket
	ld hl, PC_Mart_BattlePocketMenuHeader
	call CopyMenuHeader
	ld a, [wBattlePocketCursor]
	ld [wMenuCursorPosition], a
	ld a, [wBattlePocketScrollPosition]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wBattlePocketScrollPosition], a
	ld a, [wMenuCursorY]
	ld [wBattlePocketCursor], a
	ret

InitPocket:
	ld [wCurPocket], a
	call ReInitBG_PackPocket
	call ClearPocketList
	call DrawPocketName
	jmp DrawPackGFX_NoWait

DepositSellTutorial_InterpretJoypad:
	ld hl, wMenuJoypad
	ld a, [hl]
	and A_BUTTON
	jr nz, .a_button
	ld a, [hl]
	and B_BUTTON
	jr nz, .b_button
	ld a, [hl]
	and D_LEFT
	jr nz, .d_left
	ld a, [hl]
	and D_RIGHT
	jr nz, .d_right
	scf
	ret

.a_button
	ld a, TRUE
	ld [wPackUsedItem], a
	and a
	ret

.b_button
	xor a ; FALSE
	ld [wPackUsedItem], a
	and a
	ret

.d_left
	ld a, [wJumptableIndex]
	dec a
	cp -1
	jr nz, .left_ok
	ld a, NUM_POCKETS - 1
.left_ok
	ld [wJumptableIndex], a
	push de
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	pop de
	scf
	ret

.d_right
	ld a, [wJumptableIndex]
	inc a
	cp NUM_POCKETS
	jr nz, .right_ok
	xor a
.right_ok
	ld [wJumptableIndex], a
	push de
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	pop de
	scf
	ret

TutorialPack:
	call DepositSellInitPackBuffers
	ld a, [wInputType]
	or a
	jr z, .loop
	farcall _DudeAutoInput_RightA
.loop
	call .RunJumptable
	call DepositSellTutorial_InterpretJoypad
	jr c, .loop
	xor a ; FALSE
	ld [wPackUsedItem], a
	ret

.RunJumptable:
	ld a, [wJumptableIndex]
	ld hl, .dw
	call Pack_GetJumptablePointer
	jp hl

.dw
; entries correspond to *_POCKET constants
	dw .Items
	dw .Fruits
	dw .KeyItems
	dw .Balls
	dw .TMHM
	dw .Battle

.Items:
	xor a ; ITEM_POCKET
	ld hl, .ItemsMenuHeader
	jmp .DisplayPocket

.ItemsMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .ItemsMenuData
	db 1 ; default option

.ItemsMenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wDudeNumItems
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

.KeyItems:
	ld a, KEY_ITEM_POCKET
	ld hl, .KeyItemsMenuHeader
	jmp .DisplayPocket

.KeyItemsMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .KeyItemsMenuData
	db 1 ; default option

.KeyItemsMenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wDudeNumKeyItems
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

.TMHM:
	ld a, TM_HM_POCKET
	call InitPocket
	call DrawPackGFX_NoWait
	farcall TMHMPocket
	ld a, [wCurItem]
	ld [wCurItem], a
	ret

.Fruits:
	ld a, FRUIT_POCKET
	ld hl, .FruitsMenuHeader
	jr .DisplayPocket

.FruitsMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .FruitsMenuData
	db 1 ; default option

.FruitsMenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db 2 ; horizontal spacing
	dbw 0, wDudeNumFruits
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

.Battle:
	ld a, BATTLE_POCKET
	ld hl, .BattleMenuHeader
	jr .DisplayPocket

.BattleMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .BattleMenuData
	db 1 ; default option

.BattleMenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db 2 ; horizontal spacing
	dbw 0, wDudeNumBattle
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

.Balls:
	ld a, BALL_POCKET
	ld hl, .BallsMenuHeader
	jr .DisplayPocket

.BallsMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .BallsMenuData
	db 1 ; default option

.BallsMenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wDudeNumBalls
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

.DisplayPocket:
	push hl
	call InitPocket
	pop hl
	call CopyMenuHeader
	jmp ScrollingMenu

Pack_JumptableNext:
	ld hl, wJumptableIndex
	inc [hl]
	ret

Pack_GetJumptablePointer:
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

Pack_QuitNoScript:
	ld hl, wJumptableIndex
	set 7, [hl]
	xor a ; FALSE
	ld [wPackUsedItem], a
	ret

Pack_QuitRunScript:
	ld hl, wJumptableIndex
	set 7, [hl]
	ld a, TRUE
	ld [wPackUsedItem], a
	ret

Pack_PrintTextNoScroll:
	ld a, [wOptions]
	push af
	set NO_TEXT_SCROLL, a
	ld [wOptions], a
	call PrintText
	pop af
	ld [wOptions], a
	ret

WaitBGMap_DrawPackGFX:
	call ApplyTilemapInVBlank
	jr DrawPackGFX

DrawPackGFX_NoWait:
; For pocket switches. The scrolling menu that follows pushes the whole
; screen in one go (ApplyTilemap), so skip WaitBGMap's 4 frames and its
; third-of-the-screen-per-frame redraw: keep VBlank off the BG map until then.
	xor a
	ldh [hBGMapMode], a
DrawPackGFX:
	ld a, [wCurPocket]
	maskbits NUM_POCKETS
	ld e, a
	ld d, 0
	ld a, [wBattleType]
	cp BATTLETYPE_TUTORIAL
	jr z, .male_dude
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr nz, .female
.male_dude
	ld hl, PackGFXPointers
	add hl, de
	add hl, de
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld b, BANK(PackGFX)
	jr LoadPackFrameGFX

.female
	farjp DrawKrisPackGFX

LoadPackFrameGFX::
; Load the 5x4 bag box at b:de (TimKun55's design):
; 15 tiles to PACK_FRAME_TILE_1, the rest to PACK_FRAME_TILE_2.
	push bc
	push de
	ld hl, vTiles2 tile PACK_FRAME_TILE_1
	ld c, PACK_FRAME_TILES_1
	call Get2bppViaHDMA
	pop hl
	ld de, PACK_FRAME_TILES_1 tiles
	add hl, de
	ld d, h
	ld e, l
	pop bc
	ld hl, vTiles2 tile PACK_FRAME_TILE_2
	ld c, PACK_FRAME_WIDTH * PACK_FRAME_HEIGHT - PACK_FRAME_TILES_1
	jmp Get2bppViaHDMA

PackGFXPointers:
	dw PackGFX + (PACK_FRAME_WIDTH * PACK_FRAME_HEIGHT tiles) * 1 ; ITEM_POCKET
	dw PackGFX + (PACK_FRAME_WIDTH * PACK_FRAME_HEIGHT tiles) * 4 ; BALL_POCKET
	dw PackGFX + (PACK_FRAME_WIDTH * PACK_FRAME_HEIGHT tiles) * 0 ; KEY_ITEM_POCKET
	dw PackGFX + (PACK_FRAME_WIDTH * PACK_FRAME_HEIGHT tiles) * 3 ; TM_HM_POCKET
	dw PackGFX + (PACK_FRAME_WIDTH * PACK_FRAME_HEIGHT tiles) * 5 ; FRUIT_POCKET
	dw PackGFX + (PACK_FRAME_WIDTH * PACK_FRAME_HEIGHT tiles) * 2 ; BATTLE_POCKET

Pack_InterpretJoypad:
	ld hl, wMenuJoypad
	ld a, [wSwitchItem]
	and a
	jr nz, .switching_item
	ld a, [hl]
	and A_BUTTON
	jr nz, .a_button
	ld a, [hl]
	and B_BUTTON
	jr nz, .b_button
	ld a, [hl]
	and D_LEFT
	jr nz, .d_left
	ld a, [hl]
	and D_RIGHT
	jr nz, .d_right
	ld a, [hl]
	and SELECT
	jr nz, .select
	ld a, [hl]
	and START
	jr nz, Pack_SortMenu
	scf
	ret

.a_button
	and a
	ret

.b_button
	ld a, PACKSTATE_QUITNOSCRIPT
	ld [wJumptableIndex], a
	scf
	ret

.d_left
	ld a, b
	ld [wJumptableIndex], a
	ld [wPackJumptableIndex], a
	push de
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	pop de
	scf
	ret

.d_right
	ld a, c
	ld [wJumptableIndex], a
	ld [wPackJumptableIndex], a
	push de
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	pop de
	scf
	ret

.select
	farcall SwitchItemsInBag
	ld hl, AskItemMoveText
	call Pack_PrintTextNoScroll
	scf
	ret

.switching_item
	ld a, [hl]
	and A_BUTTON | SELECT
	jr nz, .place_insert
	ld a, [hl]
	and B_BUTTON
	jr nz, .end_switch
	scf
	ret

.place_insert
	farcall SwitchItemsInBag
	ld de, SFX_SWITCH_POKEMON
	call WaitPlaySFX
	ld de, SFX_SWITCH_POKEMON
	call WaitPlaySFX
.end_switch
	xor a
	ld [wSwitchItem], a
	scf
	ret

Pack_SortMenu:
; Ask how to sort the bag, then sort it. Always returns with carry set, as
; Pack_InterpretJoypad expects; on B nothing is sorted.
; VerticalMenu's CopyMenuData clobbers all of wMenuData (it's a union),
; including the list pointer and item format that the sort reads through
; ItemSwitch_GetNthItem. Save the scrolling menu's data pointer and
; re-copy it afterwards, the same way ScrollingMenu does on entry.
	ld a, [wMenuDataPointer]
	ld c, a
	ld a, [wMenuDataPointer + 1]
	ld b, a
	push bc
; The scrolling menu may live in a different bank than this routine -- the
; PC item list is in bank 5, but this runs out of bank 4 -- and
; CopyMenuData reads wMenuDataPointer through the *current* bank. Save the
; data's bank as well, and copy it back out of the right one below.
	ld a, [wMenuDataBank]
	ld c, a
	ld b, 0
	push bc
	ld hl, MenuHeader_SortItems
	call LoadMenuHeader
	call VerticalMenu
	call ExitMenu
	pop bc
	ld a, c
	ld [wMenuDataBank], a
	pop bc
	ld a, c
	ld [wMenuDataPointer], a
	ld a, b
	ld [wMenuDataPointer + 1], a
; CopyMenuData dereferences wMenuDataPointer in whichever bank is mapped, so
; run it in the bank the menu data actually lives in.
	ld a, [wMenuDataBank]
	ld hl, CopyMenuData
	call FarCall_hl
	ret c ; B was pressed: don't sort anything
	; VerticalMenu leaves the chosen row in wMenuCursorY, and
	; GetSortingItemIndex reads it back to pick the sort order.
	farcall SortItemsInBag
	ld de, SFX_TALLY
	call WaitPlaySFX
	scf
	ret

Pack_InitGFX:
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	farcall TMHM_MoveIcons_Init ; reserve the fixed badge artwork once per pack
	ld hl, PackMenuGFX
	ld de, vTiles2
	ld bc, $60 tiles
	ld a, BANK(PackMenuGFX)
	call FarCopyBytes
	call ReInitBG_PackPocket
	call LoadRegisteredIconGFX ; LCD is off: copied now, not queued for VBlank
	farcall LoadItemIconPanelGFX
	jmp DrawPackGFX

ReInitBG_PackPocket:
; The TM pocket shares the normal row-12 description box, so switching
; pockets no longer needs to repair an extra border or upload its colors.
; Background (blue if male, pink if female)
	hlcoord 0, 1
	ld bc, 11 * SCREEN_WIDTH
	ld a, $24
	rst ByteFill
; This is where the items themselves will be listed.
	hlcoord 5, 1
	lb bc, 11, 15
	call ClearBox
; ◀▶ POCKET       ▼▲ ITEMS
	call DrawPocketName
	call PlacePackGFX
; Place the textbox for displaying the item description
	hlcoord 0, SCREEN_HEIGHT - 4 - 2
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	jmp EnableLCD

PlacePackGFX:
; The bag box fills rows 2-5 of the left column.
	farcall PlacePackItemIconTiles
	hlcoord 0, 2
	ld a, PACK_FRAME_TILE_1
	ld de, SCREEN_WIDTH - PACK_FRAME_WIDTH
	ld b, PACK_FRAME_HEIGHT
.row
	ld c, 5
.column
	ld [hli], a
	inc a
	cp PACK_FRAME_TILE_1 + PACK_FRAME_TILES_1
	jr nz, .next
	ld a, PACK_FRAME_TILE_2
.next
	dec c
	jr nz, .column
	add hl, de
	dec b
	jr nz, .row
	ret

DrawPocketName:
	; Draw the top line.
	ld a, [wCurPocket]
	ld e, a
	ld d, 0
	ld hl, .separator
	add hl, de
	ld b, [hl] ; Stores the X coord of the separator (arrow).
	ld a, SCREEN_WIDTH
	sub b
	ld b, a ; Stores the X coord of the separator (arrow).

	hlcoord 0, 0
	ld c, $29
	ld d, SCREEN_WIDTH
.loop
	ld a, d
	cp b
	jr nz, .regular_char

	ld a, $28
	jr .display_char

.regular_char
	ld a, c
	inc c
.display_char
	ld [hli], a
	dec d
	jr nz, .loop

	ret

; needs to be in this order
.separator:
	db 0 ; Items Pocket
	db 10; Balls Pocket
	db 6 ; Special Pocket
	db 13; TMs Pocket
	db 3 ; Fruits Pocket
	db 15; Battle Pocket

Pack_GetItemName:
	ld a, [wCurItem]
	ld [wNamedObjectIndex], a
	call GetItemName
	jmp CopyName1

; Registered key items show the direction they are registered to on the
; Select wheel: an arrow badge next to the cursor column (column 6). BG
; palette 4 (the Key Item tab's: white and blue) colours that column, see
; _CGB_PackPals; tiles $73-$76 are free in the Pack.
DEF REGISTERED_ICON_TILE EQU $73 ; Up, Right, Down, Left
DEF REGISTERED_ICON_X    EQU 6
DEF PACK_LIST_TOP_Y      EQU 2
DEF PACK_LIST_ROWS       EQU 5

LoadRegisteredIconGFX:
	ld de, RegisteredIconGFX
	ld hl, vTiles2 tile REGISTERED_ICON_TILE
	lb bc, BANK(RegisteredIconGFX), NUM_REGISTERED_ITEMS
	jmp Get2bpp

PlaceKeyItemName:
; The Key Items pocket's row function: the item's name at de, plus its
; direction arrow if the item is registered.
	ld h, d
	ld l, e
	ld bc, REGISTERED_ICON_X - 8 ; the names start at column 8
	add hl, bc
	; The first row clears the icon column: scrolling moves the items, and
	; it's outside the menu box the scrolling menu clears.
	push hl
	ld bc, -(PACK_LIST_TOP_Y * SCREEN_WIDTH + REGISTERED_ICON_X + wTilemap) & $ffff
	add hl, bc
	ld a, h
	or l
	pop hl
	call z, .ClearIcons
	ld a, [wMenuSelection]
	call Pack_PlaceRegisteredIcon
	farjp PlaceMenuItemName

.ClearIcons:
	push hl
	ld bc, SCREEN_WIDTH
	ld a, PACK_LIST_ROWS * 2 ; rows 2-11
.clear
	ld [hl], " "
	add hl, bc
	dec a
	jr nz, .clear
	pop hl
	ret

Pack_RedrawRegisteredIcons:
; SEL: show the new arrows now, not once the list is redrawn after the text.
	ld a, [wCurPocket]
	cp KEY_ITEM_POCKET
	ret nz
	ld a, [wKeyItemsPocketScrollPosition]
	ld e, a
	ld d, 0
	ld hl, wKeyItems
	add hl, de
	ld d, h
	ld e, l
	hlcoord REGISTERED_ICON_X, PACK_LIST_TOP_Y
	ld b, PACK_LIST_ROWS
.row
	ld a, [de]
	cp -1
	jr z, .next ; the list's end: stay on it
	inc de
	call Pack_PlaceRegisteredIcon
.next
	ld a, l
	add 2 * SCREEN_WIDTH
	ld l, a
	adc h
	sub l
	ld h, a
	dec b
	jr nz, .row
	ret

Pack_PlaceRegisteredIcon:
; Place at hl the arrow of the direction item a is registered to, or a blank.
	push hl
	ld c, REGISTERED_ICON_TILE
	ld hl, wRegisteredItemSlot1
	cp [hl]
	jr z, .got_tile
	inc c
	inc hl ; wRegisteredItemSlot2
	cp [hl]
	jr z, .got_tile
	inc c
	ld hl, wRegisteredItemSlot3
	cp [hl]
	jr z, .got_tile
	inc c
	inc hl ; wRegisteredItemSlot4
	cp [hl]
	jr z, .got_tile
	ld c, " "
.got_tile
	pop hl
	ld [hl], c
	ret

ClearPocketList:
	hlcoord 5, 2
	lb bc, 10, SCREEN_WIDTH - 5
	jmp ClearBox

Pack_InitColors:
	call ApplyTilemapInVBlank
	ld b, SCGB_PACKPALS
	call GetSGBLayout
	jmp SetDefaultBGPAndOBP

ItemsPocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wNumItems
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

PC_Mart_ItemsPocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wNumItems
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

KeyItemsPocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wNumKeyItems
	dba PlaceKeyItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

PC_Mart_KeyItemsPocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wNumKeyItems
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

BallsPocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wNumBalls
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

PC_Mart_BallsPocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wNumBalls
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

FruitPocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wNumFruits
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

PC_Mart_FruitPocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wNumFruits
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

BattlePocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wNumBattles
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

PC_Mart_BattlePocketMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
; SCROLLINGMENU_ENABLE_START gets added since the function 'ScrollingMenuJoyAction'
; requires the 7th bit to be set.
	db STATICMENU_ENABLE_SELECT | STATICMENU_ENABLE_LEFT_RIGHT | STATICMENU_ENABLE_START | STATICMENU_WRAP | STATICMENU_CURSOR | SCROLLINGMENU_ENABLE_START ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wNumBattles
	dba PlaceMenuItemName
	dba PlaceMenuItemQuantity
	dba UpdateItemIconAndDescription

AskThrowAwayText:
	text_far _AskThrowAwayText
	text_end

AskQuantityThrowAwayText:
	text_far _AskQuantityThrowAwayText
	text_end

ThrewAwayText:
	text_far _ThrewAwayText
	text_end

OakThisIsntTheTimeText:
	text_far _OakThisIsntTheTimeText
	text_end

YouDontHaveAMonText:
	text_far _YouDontHaveAMonText
	text_end

RegisteredItemText:
	text_far _RegisteredItemText
	text_end

UnregisteredItemText:
	text_far _UnregisteredItemText
	text_end

CantRegisterText:
	text_far _CantRegisterText
	text_end

AskItemMoveText:
	text_far _AskItemMoveText
	text_end

PackEmptyText:
	text_far _PackEmptyText
	text_end

PackMenuGFX:
INCBIN "gfx/pack/pack_menu.2bpp"
