; More entries than fit scroll the menu: wMenuItemsList holds only the visible
; entries; these two bytes past them hold the scroll state while it's open.
DEF wStartMenuEntries EQUS "(wMenuItemsList + 14)" ; entries in total
DEF wStartMenuScroll  EQUS "(wMenuItemsList + 15)" ; entries hidden above
DEF START_MENU_ROWS         EQU 8
DEF START_MENU_CONTEST_ROWS EQU 7 ; the contest box starts lower
DEF START_MENU_X          EQU 10 ; the box's left border
DEF START_MENU_CURSOR_X   EQU START_MENU_X + 1

; StartMenu.Items indexes
	const_def
	const STARTMENUITEM_POKEDEX  ; 0
	const STARTMENUITEM_POKEMON  ; 1
	const STARTMENUITEM_PACK     ; 2
	const STARTMENUITEM_STATUS   ; 3
	const STARTMENUITEM_SAVE     ; 4
	const STARTMENUITEM_OPTION   ; 5
	const STARTMENUITEM_EXIT     ; 6
	const STARTMENUITEM_POKEGEAR ; 7
	const STARTMENUITEM_QUIT     ; 8
	const STARTMENUITEM_WARP     ; 9
	const STARTMENUITEM_GIVEUP   ; 10
	const STARTMENUITEM_MODS     ; 11
	const STARTMENUITEM_QUESTS   ; 12
if DEF(_DEBUG)
	const STARTMENUITEM_DEBUG    ; 13
endc

if DEF(_DEBUG)
StartMenu_Reopen::
; Reopen the start menu from a script (the Debug menu) without flashing the
; overworld, re-anchoring BGMap, or replaying SFX_MENU.
	xor a
	ldh [hBGMapMode], a
	call ClearWindowData
	call LoadOverworldTilemapAndAttrmapPals
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	ld hl, StartMenu.MenuHeader
	jr z, .got_header
	ld hl, StartMenu.ContestMenuHeader
.got_header
	call LoadMenuHeader
	call StartMenu.SetUpMenuItemsAtCursor
	call StartMenu.DrawBugContestStatusBox
	call StartMenu.DrawBugContestStatus
	jr StartMenu.Select
endc

StartMenu::
	newfarcall PrepareWeatherForFullScreen
	call ClearWindowData

	ld de, SFX_MENU
	call PlaySFX

	farcall ReanchorBGMap_NoOAMUpdate

	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	ld hl, .MenuHeader
	jr z, .GotMenuData
	ld hl, .ContestMenuHeader

.GotMenuData:
	call LoadMenuHeader
	call .SetUpMenuItemsAtCursor
	call .DrawDayTimeBox

	; Load the icons and draw the time now
	call .PrepareIcons
	call .PrintDayTime

	call DrawVariableLengthMenuBox
	call .PlaceVersion
	call .DrawBugContestStatusBox
	call SafeUpdateSprites
	call HDMATransferTilemapAndAttrmap_Menu
	farcall LoadFonts_NoOAMUpdate_KeepVersion
	call .DrawBugContestStatus
	call UpdateTimePals
	jr .Select

.Reopen:
	call UpdateSprites
	call UpdateTimePals
	call .SetUpMenuItemsAtCursor

.Select:
	call .GetInput
	jr c, .Exit
	call .DrawDayTimeBox
	ld a, [wStartMenuScroll]
	ld b, a
	ld a, [wMenuCursorPosition]
	add b
	ld [wBattleMenuCursorPosition], a
	call PlayClickSFX
	call PlaceHollowCursor
	call .OpenMenu

; Menu items have different return functions.
; For example, saving exits the menu.
	ld hl, .MenuReturns
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.MenuReturns:
	dw .Reopen
	dw .Exit
	dw .ExitMenuCallFuncCloseText
	dw .ExitMenuRunScriptCloseText
	dw .ExitMenuRunScript
	dw .ReturnEnd
	dw .ReturnRedraw

.Exit:
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	call LoadFontsExtra
	pop af
	ldh [hOAMUpdate], a
.ReturnEnd:
	call .ExitMenuRestore
.ReturnEnd2:
	call CloseText
	jmp UpdateTimePals

.ExitMenuRunScript:
	call .ExitMenuRestore
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	ret

.ExitMenuRunScriptCloseText:
	call .ExitMenuRestore
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	jr .ReturnEnd2

.ExitMenuCallFuncCloseText:
	call .ExitMenuRestore
	ld hl, wQueuedScriptAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wQueuedScriptBank]
	rst FarCall
	jr .ReturnEnd2

.GetInput:
; Return carry on exit, and no-carry on selection.
	xor a
	ldh [hBGMapMode], a
	call .DrawDayTimeBox

	call .PrepareIcons
.GetInputNoIcons:
	; Draw the time before SetUpMenu, which commits the tilemap: otherwise the
	; box is committed once without the time and it blinks in a frame later
	call .PrintDayTime

	call .SetUpMenu
	ld hl, wMenuJoypadFilter
	set SELECT_F, [hl]
	ld a, $ff
	ld [wMenuSelection], a
.loop
	call .PrintDayTime
	call GetScrollingMenuJoypad
	ld hl, w2DMenuFlags2
	bit 7, [hl] ; the cursor left the menu
	jr nz, .scroll
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .b
	cp A_BUTTON
	jr z, .a
	ldh a, [hJoyPressed]
	bit SELECT_F, a
	jr z, .loop
	jr .Carry

.a
	call PlayClickSFX
	and a
	ret
.b
	scf
	ret

.scroll
; the cursor left the top or the bottom of a menu with more entries than fit
	res 7, [hl]
	call .GetMaxRows
	ld c, a
	ld a, [wStartMenuEntries]
	sub c
	ld b, a ; the largest scroll
	ld hl, wStartMenuScroll
	ldh a, [hJoyLast]
	bit D_UP_F, a
	jr nz, .scroll_up
	bit D_DOWN_F, a
	jr z, .loop
	ld a, [hl]
	cp b
	jr nc, .wrap_to_top
	inc [hl]
	ld a, c ; stay on the bottom row
	jr .scrolled

.wrap_to_top
	ld [hl], 0
	ld a, 1
	jr .scrolled

.scroll_up
	ld a, [hl]
	and a
	jr z, .wrap_to_bottom
	dec [hl]
	ld a, 1 ; stay on the top row
	jr .scrolled

.wrap_to_bottom
	ld [hl], b
	ld a, c
.scrolled
	ld [wMenuCursorPosition], a
	call .BuildMenuItems
	xor a
	ldh [hBGMapMode], a
	jr .GetInputNoIcons

.Carry:
; Select picked up the entry under the cursor: Up/Down move it past the
; unlocked entries, A or Select drops it (and keeps the order), B puts it back
	ld a, [wMenuSelection]
	cp -1
	jmp z, .GetInput
	ld [wStartMenuCarried], a
	call PlayClickSFX
.carry_redraw
	call .ShowCarried
	call .DrawCarrying
.carry_loop
	call JoyTextDelay
	call GetMenuJoypad
	bit A_BUTTON_F, a
	jr nz, .drop
	bit SELECT_F, a
	jr nz, .drop
	bit B_BUTTON_F, a
	jr nz, .cancel
	ld b, -1
	bit D_UP_F, a
	jr nz, .carry_move
	bit D_DOWN_F, a
	jr z, .carry_loop
	ld b, 1
.carry_move
	call .MoveCarried
	jr c, .carry_loop
	jr .carry_redraw

.drop
	call StartMenu_SaveOrder
	call PlayClickSFX
	jr .carry_done

.cancel
	call StartMenu_LoadOrder
.carry_done
	call .ShowCarried
	jmp .GetInput

.ShowCarried:
; scroll just enough to show the carried entry, put the cursor on it and
; rebuild the visible list
	ld hl, wStartMenuOrder
	ld c, 1
.find_carried
	ld a, [hl]
	push hl
	push bc
	call .GetSlotEntry
	pop bc
	pop hl
	ld b, a
	ld a, [wStartMenuCarried]
	cp b
	jr z, .found_carried
	inc hl
	ld a, b
	cp -1
	jr z, .find_carried
	inc c
	jr .find_carried

.found_carried
; c = its position in the whole list
	call .GetMaxRows
	ld b, a
	ld a, [wStartMenuScroll]
	cp c
	jr c, .not_above
	ld a, c
	dec a
	jr .got_scroll

.not_above
	add b
	cp c
	ld a, [wStartMenuScroll]
	jr nc, .got_scroll
	ld a, c
	sub b
.got_scroll
	ld [wStartMenuScroll], a
	ld b, a
	ld a, c
	sub b
	ld [wMenuCursorPosition], a
	jmp .BuildMenuItems

.MoveCarried:
; swap the carried entry's slot with the nearest unlocked slot in direction b
; (-1 up, 1 down); carry if there's none
	ld hl, wStartMenuOrder
	ld c, 0 ; the index of hl in the order
.find_slot
	ld a, [hl]
	push hl
	push bc
	call .GetSlotEntry
	pop bc
	pop hl
	ld d, a
	ld a, [wStartMenuCarried]
	cp d
	jr z, .found_slot
	inc hl
	inc c
	jr .find_slot

.found_slot
	ld d, h
	ld e, l
.next_slot
	ld a, c
	add b
	ld c, a
	cp NUM_START_MENU_SLOTS ; (-1 counts as too big)
	jr nc, .no_slot
	bit 7, b
	jr nz, .previous
	inc hl
	jr .check_slot
.previous
	dec hl
.check_slot
	ld a, [hl]
	push hl
	push de
	push bc
	call .GetSlotEntry
	pop bc
	pop de
	pop hl
	cp -1
	jr z, .next_slot
	ld a, [de]
	ld c, [hl]
	ld [hl], a
	ld a, c
	ld [de], a
	and a
	ret

.no_slot
	scf
	ret

.DrawCarrying:
; the menu with a hollow cursor on the carried entry and the move help
	xor a
	ldh [hBGMapMode], a
	call .DrawDayTimeBox
	call .SetUpMenu
	call PlaceHollowCursor
	hlcoord 1, 15
	ld de, .CarryingDesc
	call PlaceString
	hlcoord 1, 16
	ld de, .CarryingOK
	call PlaceString
	jmp ApplyTilemap

.CarryingDesc: db   "▲▼: Move@"
.CarryingOK: db   "A: OK@"

.ReturnRedraw:
; The palettes stay borrowed: the reload overwrites them anyway, and
; FinishExitMenu then puts back the version label and the Dex Tracker's box
; before the fade-in (StartMenu_ReloadBorrowed).
	farcall ClearSavedObjPals
	farcall DisableDynPalUpdates
	call ClearBGPalettes
	call Call_ExitMenu
	call ReloadTilesetAndPalettes
	call .DrawDayTimeBox
	call DrawVariableLengthMenuBox
	call .PlaceVersion
	call .DrawBugContestStatus
	call UpdateSprites
	call FinishExitMenu
	jmp .Reopen

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords START_MENU_X, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default selection

.ContestMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords START_MENU_X, 2, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default selection

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_ENABLE_START ; flags
	dn 0, 0 ; rows, columns
	dw wMenuItemsList
	dw .MenuString
	dw .Items

.Items:
; entries correspond to STARTMENUITEM_* constants
	dw StartMenu_Pokedex,  .PokedexString
	dw StartMenu_Pokemon,  .PartyString
	dw StartMenu_Pack,     .PackString
	dw StartMenu_Status,   .StatusString
	dw StartMenu_Save,     .SaveString
	dw StartMenu_Option,   .OptionString
	dw StartMenu_Exit,     .ExitString
	dw StartMenu_Pokegear, .PokegearString
	dw StartMenu_Quit,     .QuitString
	dw StartMenu_Warp,     .WarpString
	dw StartMenu_GiveUp,   .GiveUpString
	dw StartMenu_Mods,     .ModsString
	dw StartMenu_Quests,   .QuestsString
if DEF(_DEBUG)
	dw StartMenu_Debug,    .DebugString
endc

.PokedexString:  db "#dex@"
.PartyString:    db "#mon@"
.PackString:     db "Bag@"
.StatusString:   db "<PLAYER>@"
.SaveString:     db "Save@"
.OptionString:   db "Options@"
.ExitString:     db "Exit@"
.PokegearString: db "<POKE>Gear@"
.QuitString:     db "Quit@"
.WarpString:     db "Warp@"
.GiveUpString:   db "Give Up@"
.ModsString:     db "Mods@"
.QuestsString:   db "Quests@"
if DEF(_DEBUG)
.DebugString:    db "Debug@"
endc

.OpenMenu:
	ld a, [wMenuSelection]
	call .GetMenuItemEntry
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.MenuString:
	push de
	ld a, [wMenuSelection]
	call .GetMenuItemEntry
	inc hl
	inc hl
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop hl
	jmp PlaceString

.GetMenuItemEntry:
	ld e, a
	ld d, 0
	ld hl, wMenuDataPointerTableAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
rept 4 ; two pointers per menu item
	add hl, de
endr
	ret

.SetUpMenuItemsAtCursor:
; wBattleMenuCursorPosition is the entry's position in the whole list: scroll
; just enough to show it, on the bottom row if it's below the first page
	xor a
	ld [wStartMenuScroll], a
	call .SetUpMenuItems
	call .GetMaxRows
	ld c, a
	ld a, [wBattleMenuCursorPosition]
	ld b, a
	ld a, [wStartMenuEntries]
	cp b
	jr nc, .position_ok
	ld b, a ; fewer entries than before: the last one
.position_ok
	ld a, b
	sub c
	jr c, .first_page
	jr z, .first_page
	ld [wStartMenuScroll], a
	ld a, c
	ld [wMenuCursorPosition], a
	jr .SetUpMenuItems

.first_page
	ld a, b
	ld [wMenuCursorPosition], a
	ret

.SetUpMenuItems:
	call StartMenu_LoadOrder
.BuildMenuItems:
; the entries of wStartMenuOrder's unlocked slots, in that order
	xor a
	ld [wWhichIndexSet], a
	ld [wStartMenuEntries], a
	call .FillMenuList
	ld hl, wStartMenuOrder
.build_loop
	ld a, [hl]
	push hl
	push de
	push bc
	call .GetSlotEntry
	pop bc
	pop de
	cp -1
	call nz, .AppendMenuList
	pop hl
	inc hl
	ld a, l
	sub LOW(wStartMenuOrder + NUM_START_MENU_SLOTS)
	jr nz, .build_loop
	ld a, c
	ld [wMenuItemsList], a
	ret

.GetSlotEntry:
; a = the STARTMENUITEM_* that slot a shows, or -1 while it's locked
	ld e, a
	ld d, 0
	ld hl, .SlotEntries
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.SlotEntries:
; entries correspond to SMSLOT_* constants
if DEF(_DEBUG)
	dw .SlotDebug
endc
	dw .SlotPokemon
	dw .SlotPack
	dw .SlotPokegear
	dw .SlotPokedex
	dw .SlotStatus
	dw .SlotQuests
	dw .SlotMods
	dw .SlotSave
	dw .SlotOption
	dw .SlotExit
	assert @ - .SlotEntries == NUM_START_MENU_SLOTS * 2

.SlotPokedex:
	ld a, [wStatusFlags]
	bit STATUSFLAGS_POKEDEX_F, a
	jr z, .locked
	ld a, STARTMENUITEM_POKEDEX
	ret

.SlotPokemon:
	ld a, [wPartyCount]
	and a
	jr z, .locked
	ld a, STARTMENUITEM_POKEMON
	ret

.SlotPack:
	ld a, [wLinkMode]
	and a
	jr nz, .locked
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	jr nz, .locked
	ld a, STARTMENUITEM_PACK
	ret

.SlotPokegear:
	ld a, [wPokegearFlags]
	bit POKEGEAR_OBTAINED_F, a
	jr z, .locked
	ld a, STARTMENUITEM_POKEGEAR
	ret

.SlotStatus:
	ld a, STARTMENUITEM_STATUS
	ret

.SlotSave:
	ld a, [wLinkMode]
	and a
	jr nz, .locked
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	ld a, STARTMENUITEM_QUIT
	ret nz
	ld a, STARTMENUITEM_SAVE
	ret

.SlotOption:
	ld a, STARTMENUITEM_OPTION
	ret

.SlotMods:
	newfarcall AnyModOwned
	jr z, .locked
	ld a, STARTMENUITEM_MODS
	ret

.SlotQuests:
	ld a, STARTMENUITEM_QUESTS
	ret

if DEF(_DEBUG)
.SlotDebug:
	ld a, STARTMENUITEM_DEBUG
	ret
endc

.SlotExit:
	; The Grand Gauntlet battle rooms have no warps of their own, so in
	; there Exit/Warp is swapped for Give Up: abandon the run and warp
	; back to the lobby stairs.
	; All 50 battle rooms share the same group, consecutive map numbers.
	ld a, [wMapGroup]
	cp GROUP_BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_1
	jr nz, .not_gauntlet_battle_room
	ld a, [wMapNumber]
	cp MAP_BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_1
	jr c, .not_gauntlet_battle_room
	cp MAP_BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_50 + 1
	jr nc, .not_gauntlet_battle_room
	ld a, STARTMENUITEM_GIVEUP
	ret

.not_gauntlet_battle_room
	; Bug Catching contest must always have the Exit Option
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	jr nz, .exit
	ld a, [wLinkMode]
	and a
	jr nz, .exit
	; check if end game fast travel has been obtained
	ld a, [wPokegearFlags]
	bit ENGINE_START_MENU_WARP_F, a
	jr z, .exit
	ld a, STARTMENUITEM_WARP
	ret

.exit
	ld a, STARTMENUITEM_EXIT
	ret

.locked
	ld a, -1
	ret

.FillMenuList:
	xor a
	ld hl, wMenuItemsList
	ld [hli], a
	ld a, -1
	ld bc, wStartMenuEntries - (wMenuItemsList + 1)
	call ByteFill
	ld de, wMenuItemsList + 1
	ld c, 0
	ret

.AppendMenuList:
; add entry a to the visible list if it falls within the scrolled window
	push hl
	ld b, a
	ld hl, wStartMenuEntries
	ld a, [hl]
	inc [hl]
	ld hl, wStartMenuScroll
	sub [hl]
	jr c, .hidden
	push bc
	ld b, a
	call .GetMaxRows
	cp b
	ld a, b
	pop bc
	jr c, .hidden
	jr z, .hidden
	ld a, b
	ld [de], a
	inc de
	inc c
.hidden
	pop hl
	ret

.GetMaxRows:
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	ld a, START_MENU_ROWS
	ret z
	ld a, START_MENU_CONTEST_ROWS
	ret

.CheckScrolling:
; carry if there are more entries than rows
	call .GetMaxRows
	ld c, a
	ld a, [wStartMenuEntries]
	ld b, a
	ld a, c
	cp b
	ret

.PlaceScrollArrows:
; arrows on the box's right border where entries are hidden
	call .CheckScrolling
	ret nc
	ld a, [wStartMenuScroll]
	and a
	jr z, .no_up_arrow
	ld a, [wMenuBorderTopCoord]
	call .BorderArrowCoord
	ld [hl], "▲"
.no_up_arrow
	call .GetMaxRows
	ld hl, wStartMenuScroll
	add [hl]
	ld hl, wStartMenuEntries
	cp [hl]
	ret nc
	ld a, [wMenuBorderBottomCoord]
	call .BorderArrowCoord
	ld [hl], "▼"
	ret

.BorderArrowCoord:
; hl = the tilemap at row a, the column inside the box's right border
	hlcoord SCREEN_WIDTH - 2, 0
	ld bc, SCREEN_WIDTH
	jmp AddNTimes

.DrawDayTimeBox:
	; place white box
	hlcoord 0, 14
	lb bc, 4, 10
	call ClearBox

	; text box: the day and weather on top, the time below
	hlcoord 0, 14
	lb bc, 2, 8
	call Textbox

	; the Dex Tracker's box above it
	farcall DexTracker_DrawBox

	ld de, ENGINE_BUG_CONTEST_TIMER
	ld b, CHECK_FLAG
	farcall EngineFlagAction
	ret nz

	ld a, [wOptions2]
	bit HARD_MODE, a
	ret z

	; place white box
	hlcoord 0, 0
	lb bc, 3, 10
	call ClearBox

	; hard mode's text box
	hlcoord 0, 0
	lb bc, 1, 9
	jmp Textbox

.PrintDayTime:
	call .DrawDayTimeBox
	ldh a, [hHours]
	ld b, a
	ldh a, [hMinutes]
	ld c, a
	decoord 1, 16
	farcall PrintHoursMins
	hlcoord 7, 16
	ld a, [hli]
	ld b, [hl]
	hlcoord 6, 16
	ld [hli], a
	ld [hl], b
	hlcoord 8, 16
	ld [hl], " "
	call .PlaceIcons
.done:
	ld a, [wOptions2]
	bit HARD_MODE, a
	ret z

	ld de, ENGINE_BUG_CONTEST_TIMER
	ld b, CHECK_FLAG
	farcall EngineFlagAction
	ret nz

	hlcoord 1, 1
	ld de, .HardModeString
	jmp PlaceString

.HardModeString:
	db "Hard Mode@"

; Day and weather icons: 24x8 badges (3 tiles), the day on the left
; weather on the right of the box's first line (the box is 8 tiles wide inside)
; They use the free tiles $79-$7e, like the move icons, and two BG
; palettes that no cell on screen uses (the same borrowing the Battle Plaza
; menus do; the palettes come back with UpdateTimePals when the menu closes).
DEF START_MENU_ICON_TILE EQU $79
DEF START_MENU_ICON_WIDTH EQU 3

.PlaceIcons:
	hlcoord 1, 15
	ld a, START_MENU_ICON_TILE
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord 6, 15
	ld a, START_MENU_ICON_TILE + START_MENU_ICON_WIDTH
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ret

.SetUpMenu:
; SetUpMenu, with the version label on the box before MenuWriteText commits
; the tilemap: otherwise the bare border shows for a frame. The scroll arrows
; and the cursor go on the box the same way: a cursor placed later blinks off
; for a few frames each time the menu is drawn again.
	call DrawVariableLengthMenuBox
	call .PlaceVersion
	call .PlaceScrollArrows
	call InitMenuCursorAndButtonPermissions
	farcall Place2DMenuCursor
	call MenuWriteText
	ld hl, w2DMenuFlags1
	set 7, [hl]
	call .CheckScrolling
	ret nc
; with more entries than fit: leave at the top and bottom instead of wrapping
	res 5, [hl] ; wrap up/down
	set 2, [hl] ; exit up
	set 3, [hl] ; exit down
	ret

.PlaceVersion:
; The version label, right-aligned on the menu box's bottom border, which
; moves with the number of entries. Call it after the box is drawn.
	ld a, [wMenuBorderBottomCoord]
	hlcoord SCREEN_WIDTH - 2 - START_MENU_VERSION_WIDTH, 0
	ld bc, SCREEN_WIDTH
.row_loop
	add hl, bc
	dec a
	jr nz, .row_loop
	ld a, START_MENU_VERSION_TILE
	ld c, START_MENU_VERSION_WIDTH
.version_loop
	ld [hli], a
	inc a
	dec c
	jr nz, .version_loop
	ret

.LoadVersionTiles:
; "ver. x.x" in the small font, drawn into 4 font slots the menu borrows.
; The menu's own font reload skips them; StartMenu_FadeToMenu restores the
; glyphs for a submenu, so they are drawn again on each return.
; The glyphs are drawn in wScratchTilemap (16-byte aligned, and the bank
; the GDMA reads while rSVBK stays on it) and sent straight to VRAM.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	ld hl, wScratchTilemap
	ld bc, START_MENU_VERSION_WIDTH tiles
	xor a
	call ByteFill
	ld hl, wScratchTilemap
	ld de, .VersionString
	ld c, 0
	call PlaceVWFString
	ld de, wScratchTilemap
	ld hl, vTiles1 tile (START_MENU_VERSION_TILE - $80)
	lb bc, BANK(@), START_MENU_VERSION_WIDTH
	call SafeHDMATransfer
	pop af
	ldh [rSVBK], a
	ret

.VersionString:
	db "ver. {GAME_VERSION}@"

.PrepareIcons:
; Load the badges for today's day and weather. They are drawn in the text
; palette, whose two spare colors are set to the day's and the weather's color,
; so no map palette is touched. The text palette is given back on exit.
; DexTracker_PrepareBox gives its own palette back when it needs to.
	call .RestoreTextPalette
	call .LoadIcons
	farcall DexTracker_PrepareBox ; .PrintDayTime draws it
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.LoadIcons:
; The version label, the badges, and their colors in the text palette
; (saved first), with the badges placed on the box.
	call .SaveTextPalette
	call .LoadVersionTiles
	call .WeatherBadgeIndex
	push af
	ld de, WeatherBadgeGFX
	ld hl, vTiles2 tile (START_MENU_ICON_TILE + START_MENU_ICON_WIDTH)
	call .LoadBadgeTiles
	call GetWeekday
	push af
	ld de, DayBadgeGFX
	ld hl, vTiles2 tile START_MENU_ICON_TILE
	call .LoadBadgeTiles
	pop af
	ld hl, DayColors
	ld de, wBGPals1 palette PAL_BG_TEXT color 1
	call .SetColor
	pop af
	ld hl, WeatherColors
	ld de, wBGPals1 palette PAL_BG_TEXT color 2
	call .SetColor
	jmp .PlaceIcons

.SetColor:
; Write color a of the table at hl to de in wBGPals1 and wBGPals2.
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, [hli]
	ld c, a
	ld b, [hl]
	ld a, c
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	dec de
	ld hl, wBGPals2 - wBGPals1
	add hl, de
	ld a, c
	ld [hli], a
	ld [hl], b
	pop af
	ldh [rSVBK], a
	ret

.ExitMenuRestore:
	call .RestoreIconPalettes
	jmp ExitMenu

.SaveTextPalette:
; Remember the text palette's own colors (the icons change two of them).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, TRUE
	ld [wStartMenuTextPaletteSaved], a
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wStartMenuSavedTextPalette
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

.RestoreIconPalettes:
; Give the text palette, and the palette the Dex Tracker's box borrowed, their
; colors back.
	farcall DexTracker_RestorePalette
.RestoreTextPalette:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, [wStartMenuTextPaletteSaved]
	and a
	jr z, .nothing_saved
	xor a
	ld [wStartMenuTextPaletteSaved], a
	ld hl, wStartMenuSavedTextPalette
	ld de, wBGPals1 palette PAL_BG_TEXT
	ld bc, 1 palettes
	call CopyBytes
	ld hl, wStartMenuSavedTextPalette
	ld de, wBGPals2 palette PAL_BG_TEXT
	ld bc, 1 palettes
	call CopyBytes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
.nothing_saved
	pop af
	ldh [rSVBK], a
	ret

.WeatherBadgeIndex:
; a = 0 rain, 1 sun, 2 sandstorm, 3 snow, 4 clear
	ld a, [wFieldWeather]
	ld c, 0
	cp WEATHER_RAIN
	jr z, .got_weather
	inc c
	cp WEATHER_SUN
	jr z, .got_weather
	inc c
	cp WEATHER_SANDSTORM
	jr z, .got_weather
	inc c
	cp WEATHER_SNOW
	jr z, .got_weather
	inc c
.got_weather
	ld a, c
	ret

.LoadBadgeTiles:
; Copy 3 tiles of badge a from the table at de to VRAM at hl.
	push hl
	ld l, a
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
rept 4
	add hl, hl
endr
	add hl, de
	ld d, h
	ld e, l
	pop hl
	lb bc, BANK(DayBadgeGFX), START_MENU_ICON_WIDTH
	jmp Get2bppViaHDMA

.DrawBugContestStatusBox:
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	ret z
	farjp StartMenu_DrawBugContestStatusBox

.DrawBugContestStatus:
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	ret z
.contest
	farjp StartMenu_PrintBugContestStatus

StartMenu_ReloadBorrowed::
; FinishExitMenu, before the fade-in: a submenu's font and palette reloads
; took back the start menu's borrowed font slots and the Dex Tracker's palette.
; Put them back now, not a fade later when the menu asks for input.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStartMenuTextPaletteSaved)
	ldh [rSVBK], a
	ld a, [wStartMenuTextPaletteSaved] ; the start menu's icons are up
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	ret z
	; the submenu's tilemap backup kept the hollow cursor on the chosen entry:
	; make it solid, or it fades in hollow and blinks before the menu redraws it
	hlcoord START_MENU_CURSOR_X, 0
	ld de, SCREEN_WIDTH
	ld b, SCREEN_HEIGHT
.cursor
	ld a, [hl]
	cp "▷"
	jr nz, .next_row
	ld [hl], "▶"
.next_row
	add hl, de
	dec b
	jr nz, .cursor
	; the map's palettes were just reloaded: the text palette is the map's own
	; again, so save it afresh and put the day and weather colors back on it,
	; and draw the badges and the time, all before the fade-in shows the box
	call StartMenu.LoadIcons
	farcall DexTracker_ReloadBox
	call .WhitenBorrowedPalettes
	jmp StartMenu.PrintDayTime

.WhitenBorrowedPalettes:
; LoadIcons and DexTracker_ReloadBox set their colors in wBGPals2 as well as
; wBGPals1, which would show the badges and the mini on the white screen before
; the rest: make them white in wBGPals2 again (ClearBGPalettes left all of it
; white), so the fade-in brings them in with everything else.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	assert BANK(wStartMenuTrackerPalette) == BANK(wBGPals2)
	ld hl, wBGPals2 palette PAL_BG_TEXT
	call .white
	ld a, [wStartMenuTrackerPalette] ; 1 + the palette, or 0
	and a
	jr z, .whitened
	dec a
	add a
	add a
	add a
	add LOW(wBGPals2)
	ld l, a
	adc HIGH(wBGPals2)
	sub l
	ld h, a
	call .white
.whitened
	pop af
	ldh [rSVBK], a
	ret

.white
	ld bc, 1 palettes
	ld a, $ff
	jmp ByteFill

StartMenu_FadeToMenu:
; Submenus print with the font slots the menu borrowed (e.g. "<%>" behind the
; version label), and not all of them reload the font: put the glyphs back
; while the screen is faded out.
	call FadeToMenu
	farjp _LoadStandardFontKeptSlots

StartMenu_Mods:
	call StartMenu_FadeToMenu
	farcall StartMenu_ModsMenu
	; c = 6 (.ReturnRedraw) if the Dex Tracker's box came or went
	ld a, c
	and a
	jr z, .close
	; the mods menu's WRAM overlaps wMenuItemsList, which the redraw sizes the
	; menu box by
	push bc
	call StartMenu.SetUpMenuItemsAtCursor
	pop bc
	ld a, c
	ret

.close
	call CloseSubmenu
	xor a
	ret

StartMenu_Quests:
	call StartMenu_FadeToMenu
	farcall QuestsMenu
	call CloseSubmenu
	xor a
	ret

if DEF(_DEBUG)
StartMenu_Debug:
	ld a, BANK(DebugMenuScript)
	ld hl, DebugMenuScript
	call FarQueueScript
	ld a, 4 ; .ExitMenuRunScript
	ret
endc

StartMenu_Warp:
	call Fast_Travel_Warp
	; fallthrough

StartMenu_Exit:
; Exit the menu.
	ld a, 1
	ret

StartMenu_Quit:
; Retire from the bug catching contest.

	ld hl, .StartMenuContestEndText
	call StartMenuYesNo
	jr c, .DontEndContest
	ld a, BANK(BugCatchingContestReturnToGateScript)
	ld hl, BugCatchingContestReturnToGateScript
	call FarQueueScript
	ld a, 4
	ret

.DontEndContest:
	ld a, 0
	ret

.StartMenuContestEndText:
	text_far _StartMenuContestEndText
	text_end

StartMenu_GiveUp:
; abandon a grand gauntlet run from the battle room replaces the party
; with a single level-50 Ditto and warps back to the lobby stairs
	ld hl, .GiveUpConfirmText1
	call StartMenuNoYes
	jr c, .DontGiveUp
	ld hl, .GiveUpConfirmText2
	call StartMenuNoYes
	jr c, .DontGiveUp
	ld hl, .GiveUpConfirmText3
	call StartMenuNoYes
	jr c, .DontGiveUp
	ld a, BANK(GrandGauntletGiveUpScript)
	ld hl, GrandGauntletGiveUpScript
	call FarQueueScript
	ld a, 4 ; .ExitMenuRunScript
	ret

.DontGiveUp:
	ld a, 0 ; .Reopen
	ret

.GiveUpConfirmText1:
	text_far _GrandGauntletGiveUpConfirmText1
	text_end

.GiveUpConfirmText2:
	text_far _AreYouReallyReallySureText
	text_end

.GiveUpConfirmText3:
	text_far _GrandGauntletGiveUpConfirmText3
	text_end

StartMenu_Save:
; Save the game.

	call BufferScreen
	farcall SaveMenu
	jr nc, .saved
	ld a, 0
	ret

.saved
	ld a, 1
	ret

StartMenu_Option:
; Game options.

	call StartMenu_FadeToMenu
	farcall Option
	ld a, 6
	ret

StartMenu_Status:
; Player status.

	call StartMenu_FadeToMenu
	farcall TrainerCard
	call CloseSubmenu
	ld a, 0
	ret

StartMenu_Pokedex:
	ld a, [wPartyCount]
	and a
	jr z, .empty

	call StartMenu_FadeToMenu
	farcall Pokedex
	call CloseSubmenu

.empty
	ld a, 0
	ret

StartMenu_Pokegear:
	call StartMenu_FadeToMenu
	xor a
	ld [wPackUsedItem], a
	farcall PokeGear
	ld a, [wPackUsedItem]
	and a
	jr nz, .used_call
	call CloseSubmenu
	ld a, 0
	ret

.used_call
	; a PPS Call queued a script
	call ExitAllMenus
	ld a, 4
	ret

StartMenu_Pack:
	call StartMenu_FadeToMenu
	call Pack
	ld a, [wPackUsedItem]
	and a
	jr nz, .used_item
	call CloseSubmenu
	ld a, 0
	ret

.used_item
	call ExitAllMenus
	ld a, 4
	ret

StartMenu_Pokemon:
	ld a, [wPartyCount]
	and a
	jr z, .return

	call StartMenu_FadeToMenu

.choosemenu
	xor a
	ld [wPartyMenuActionText], a ; Choose a POKéMON.
	call ClearBGPalettes

.menu
	farcall LoadPartyMenuGFX
	farcall InitPartyMenuWithCancel
	farcall InitPartyMenuGFX

.menunoreload
	farcall WritePartyMenuTilemap
	farcall PlacePartyMenuText
	call WaitBGMap
	call SetDefaultBGPAndOBP
	call DelayFrame
	farcall PartyMenuSelect
	jr c, .return ; if cancelled or pressed B

	call PokemonActionSubmenu
	cp 3
	jr z, .menu
	and a
	jr z, .choosemenu
	cp 1
	jr z, .menunoreload
	cp 2
	jr z, .quit

.return
	call CloseSubmenu
	ld a, 0
	ret

.quit
	ld a, b
	push af
	call ExitAllMenus
	pop af
	ret

; map_constants.asm
Fast_Travel_Warp_Locations:
	table_width 2
	map_id BATTLE_PLAZA
	map_id NEW_BARK_TOWN
	map_id CHERRYGROVE_CITY
	map_id VIOLET_CITY
	map_id RUINS_OF_ALPH_OUTSIDE
	map_id ROUTE_4
	map_id AZALEA_TOWN
	map_id GOLDENROD_CITY
	map_id NATIONAL_PARK
	map_id ECRUTEAK_CITY
	map_id SILVER_CAVE_OUTSIDE
	map_id OLIVINE_CITY
	map_id POWER_PLANT_OUTSIDE
	map_id CIANWOOD_CITY
	map_id MT_MORTAR_SQUARE
	map_id MAHOGANY_TOWN
	map_id LAKE_OF_RAGE
	map_id BLACKTHORN_CITY
	map_id ROUTE_20
	map_id ROUTE_21
DEF NUM_FAST_TRAVEL_WARP_MAPS EQU (@ - {CURRENT_TABLE_START}) / CURRENT_TABLE_WIDTH

; map_names.asm
Fast_Travel_Warp_Strings:
	table_width 3
	dba Battle_Plaza_Name1
	dba New_Bark_Map_Name4
	dba Cherrygrove_Map_Name3
	dba Violet_Map_Name5
	dba Dungeons_Map_Name22
	dba Violet_Map_Name1
	dba Azalea_Map_Name7
	dba Goldenrod_Map_Name2
	dba Dungeons_Map_Name15
	dba Ecruteak_Map_Name9
	dba Silver_Map_Name1
	dba Olivine_Map_Name13
	dba Cianwood_Map_Name12
	dba Cianwood_Map_Name3
	dba Fast_Ship_Map_Name3
	dba Mahogany_Map_Name7
	dba Lake_of_Rage_Map_Name6
	dba Blackthorn_Map_Name10
	dba New_Bark_Map_Name1
	dba Indigo_Map_Name2
	assert_table_length NUM_FAST_TRAVEL_WARP_MAPS

Fast_Travel_Warp:
	xor a
	ld [wMenuScrollPosition], a
	ld a, $1
	ld [wMenuSelection], a
	call SetUpTextbox
.loop
	ld hl, wOptions
	set NO_TEXT_SCROLL, [hl]
	push hl
	ld hl, .WhereToText
	call PrintText
	pop hl
	res NO_TEXT_SCROLL, [hl]
	call UpdateSprites
	call Fast_Travel_LocationMenu
	ret z
	
	ld hl, Fast_Travel_Warp_Locations
	ld bc, 2
	dec a
	call AddNTimes
	push hl
	pop hl

	; Default warp number 
	; change if your maps use 0-based or a different default
	ld a, 1
	ld [wNextWarp], a
	ld a, [hli]
	ld [wNextMapGroup], a
	ld a, [hli]
	ld [wNextMapNumber], a
	ld a, MAPSETUP_DOOR
	ldh [hMapEntryMethod], a
	ld a, MAPSTATUS_ENTER
	call LoadMapStatus

	; play warping sound effect
    call WaitSFX
    ld de, SFX_WARP_TO
    jmp PlaySFX

.WhereToText
	text "Where would you"
	line "like to be warped?"
	done

Fast_Travel_LocationMenu:
	ld hl, .MenuHeader
	call CopyMenuHeader
	ld a, [wMenuSelection]
	ld [wMenuCursorPosition], a
	xor a
	ld [wWhichIndexSet], a
	ldh [hBGMapMode], a
	call InitScrollingMenu
	call UpdateSprites
.input_loop
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .cancel
	cp A_BUTTON
	jr nz, .input_loop ; D_LEFT/D_RIGHT handed back by the menu: keep browsing
	ld a, [wMenuSelection]
	cp -1
	ret nz

.cancel
	xor a
	ret

.done
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, 18, 10
	dw .MenuData
	db 1 ; default option

	db 0

.MenuData:
	; ENABLE_LEFT | ENABLE_RIGHT are the pair ScrollingMenu_CanWrap
	; requires for the list to loop (plus ENABLE_FUNCTION3, whose bit
	; doubles as STATICMENU_WRAP). They also hand D_LEFT/D_RIGHT back to
	; the caller, which the input loop above ignores.
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT | SCROLLINGMENU_ENABLE_FUNCTION3 ; flags
	; if "columns" is > 0, a second menu function is expected,
	; and the game will crash if it does not exist!
	db 5, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dba .Maps
	dba .PrintMapNames
	dba NULL
	dba .NoOp ; function 3 runs on every redraw; keep it harmless

.Maps:
	db NUM_FAST_TRAVEL_WARP_MAPS
for x, NUM_FAST_TRAVEL_WARP_MAPS
	db x + 1
endr
	db -1

.PrintMapNames:
	push de
	ld a, [wMenuSelection]
	call Fast_Travel_GetName
	pop hl
	call FarPlaceString
.NoOp:
	ret

Fast_Travel_GetName:
	ld hl, Fast_Travel_Warp_Strings
	ld bc, 3
	dec a
	call AddNTimes
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ret

DayBadgeGFX:
INCBIN "gfx/start_menu/day_badges.2bpp"

WeatherBadgeGFX:
INCBIN "gfx/start_menu/weather_badges.2bpp"

DayColors:
	RGB 28, 06, 06 ; Sunday
	RGB 29, 15, 03 ; Monday
	RGB 23, 19, 00 ; Tuesday
	RGB 06, 21, 09 ; Wednesday
	RGB 08, 14, 28 ; Thursday
	RGB 18, 09, 26 ; Friday
	RGB 28, 10, 20 ; Saturday

WeatherColors:
; the dominant colour of each battle weather icon (gfx/battle/weather)
	RGB 03, 05, 21 ; rain      (battle dark blue)
	RGB 31, 16, 01 ; sun       (battle orange)
	RGB 20, 15, 03 ; sandstorm (battle brown)
	RGB 01, 04, 31 ; snow      (battle blue)
	RGB 08, 12, 31 ; clear     (battle sky blue)

StartMenu_LoadOrder:
; wStartMenuOrder = the saved slot order, or the default one if it isn't valid
	ldh a, [rSVBK]
	push af
	ld hl, wStartMenuOrderSaved
	ld de, wStartMenuOrder
	ld c, 0
.loop
	ld a, BANK(wStartMenuOrderSaved)
	ldh [rSVBK], a
	ld a, [hli]
	ld b, a
	ld a, BANK(wStartMenuOrder)
	ldh [rSVBK], a
	ld a, b
	call .Unpack
	jr z, .unpacked
	ld a, b
	swap a
	call .Unpack
	jr nz, .loop
.unpacked
	pop af
	ldh [rSVBK], a
; each slot must be there once
	ld b, 0
.check
	ld hl, wStartMenuOrder
	ld c, NUM_START_MENU_SLOTS
.search
	ld a, [hli]
	cp b
	jr z, .next
	dec c
	jr nz, .search
	ld hl, wStartMenuOrder
	xor a
.default
	ld [hli], a
	inc a
	cp NUM_START_MENU_SLOTS
	jr nz, .default
	ret

.next
	inc b
	ld a, b
	cp NUM_START_MENU_SLOTS
	jr nz, .check
	ret

.Unpack:
; [de++] = (a & $f) xor c, c++; z after the last slot
	and $f
	xor c
	ld [de], a
	inc de
	inc c
	ld a, c
	cp NUM_START_MENU_SLOTS
	ret

StartMenu_SaveOrder:
; wStartMenuOrderSaved = wStartMenuOrder, two slots per byte
	ldh a, [rSVBK]
	push af
	ld hl, wStartMenuOrder
	ld de, wStartMenuOrderSaved
	ld c, 0
.loop
	ld a, BANK(wStartMenuOrder)
	ldh [rSVBK], a
	ld a, [hli]
	xor c
	and $f
	ld b, a
	inc c
	ld a, [hli]
	xor c
	swap a
	and $f0
	or b
	ld b, a
	inc c
	ld a, BANK(wStartMenuOrderSaved)
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	inc de
	ld a, c
	cp NUM_START_MENU_SLOTS
	jr c, .loop
	pop af
	ldh [rSVBK], a
	ret
